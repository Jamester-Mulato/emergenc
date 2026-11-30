import 'dart:async';

import 'package:flutter/material.dart';
import '../models/ec_saved_models.dart';
import '../data/healthcare_data.dart';
import '../data/repository.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_headers.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_lottie.dart';
import '../widgets/ec_widgets.dart' show ecSnack, showCall911Dialog;
import 'care/care_data.dart';
import 'care/care_models.dart';
import 'care/care_route_screen.dart';
import 'care/route_service.dart';
import 'assistance/assistance_screen.dart';
import 'facility_screen.dart';
import 'location/puck_engine.dart';
import '../widgets/ec_section_title.dart';

/// The Saved tab: the citizen's short list for a bad day.
///
/// It composes the same LGU-owned facility records as Home, Map and the
/// facility screen, adds live GPS route distances and keeps the personal
/// additions — aliases, a primary facility, pinned guides and personal
/// contacts — on the device so the list still works offline.
class CitizenSavedScreen extends StatefulWidget {
  const CitizenSavedScreen({super.key});

  @override
  State<CitizenSavedScreen> createState() => _CitizenSavedScreenState();
}

class _CitizenSavedScreenState extends State<CitizenSavedScreen> {
  String _tab = 'Facilities';
  String _filter = 'All';
  String _sort = 'Nearest';
  String? _openGuide;
  final ScrollController _scroll = ScrollController();
  final Map<String, CareRoutePath?> _routes = <String, CareRoutePath?>{};
  final Set<String> _routeLoading = <String>{};
  double? _deviceLat;
  double? _deviceLng;
  DateTime? _lastRouteAt;
  List<AssistanceProgramme> _programmes = const [];
  bool _programmesUsingCache = false;
  bool _programmesSample = false;
  int _seenDataVersion = -1;
  Timer? _clock;
  int _lastTab = 0;

  static const _filters = ['All', 'Open now', '24/7', 'ER'];

  @override
  void initState() {
    super.initState();
    PuckEngine.instance.point.addListener(_onPuck);
    PuckEngine.instance.start();
    _onPuck();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    _loadProgrammes();
  }

  Future<void> _loadProgrammes() async {
    try {
      final list = await healthcareRepository.programmes();
      if (!mounted) return;
      setState(() {
        _programmes = list
            .where((item) => item.publication == PublicationState.published)
            .toList(growable: false);
        _programmesUsingCache = healthcareRepository.usingCache;
        _programmesSample = healthcareRepository.isSampleData;
      });
    } catch (_) {
      // Saved facilities still work; the Assistance screen reports sync errors.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = EcScope.of(context);
    if (state.dataVersion != _seenDataVersion) {
      _seenDataVersion = state.dataVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadProgrammes();
      });
    }
    final tab = state.citizenTab;
    if (tab == 2 && _lastTab != 2) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    _lastTab = tab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshRoutes();
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    PuckEngine.instance.point.removeListener(_onPuck);
    _scroll.dispose();
    super.dispose();
  }

  void _onPuck() {
    final point = PuckEngine.instance.point.value;
    if (!mounted) return;
    if (point == null) return;
    final first = _deviceLat == null || _deviceLng == null;
    final moved =
        !first &&
        haversineKm(_deviceLat!, _deviceLng!, point.lat, point.lng) > .045;
    _deviceLat = point.lat;
    _deviceLng = point.lng;
    final due =
        _lastRouteAt == null ||
        DateTime.now().difference(_lastRouteAt!) > const Duration(seconds: 8);
    if (first || (moved && due)) {
      _lastRouteAt = DateTime.now();
      setState(() {});
      _refreshRoutes(force: moved);
    }
  }

  void _refreshRoutes({bool force = false}) {
    if (!mounted) return;
    if (_deviceLat == null || _deviceLng == null) return;
    for (final facility in CareData.facilities) {
      if (!EcScope.of(context).isFacilitySaved(facility.id)) continue;
      _ensureRoute(facility, force: force);
    }
  }

  void _ensureRoute(CareFacility facility, {bool force = false}) {
    final lat = _deviceLat;
    final lng = _deviceLng;
    if (lat == null || lng == null) return;
    if (_routeLoading.contains(facility.id)) return;
    if (!force && _routes.containsKey(facility.id)) return;
    _routeLoading.add(facility.id);
    unawaited(_loadRoute(facility, lat, lng));
  }

  Future<void> _loadRoute(
    CareFacility facility,
    double fromLat,
    double fromLng,
  ) async {
    final path = await CareRouteService.fetch(
      fromLat: fromLat,
      fromLng: fromLng,
      toLat: facility.routeLat,
      toLng: facility.routeLng,
    );
    if (!mounted) return;
    final latMoved = _deviceLat != null && (_deviceLat! - fromLat).abs() > .002;
    final lngMoved = _deviceLng != null && (_deviceLng! - fromLng).abs() > .002;
    if (latMoved || lngMoved) {
      _routeLoading.remove(facility.id);
      return;
    }
    setState(() {
      _routes[facility.id] = path;
      _routeLoading.remove(facility.id);
    });
  }

  List<_SavedItem> _items(EcAppState state, {bool applyFilter = true}) {
    var items = CareData.facilities
        .where((facility) => state.isFacilitySaved(facility.id))
        .map(
          (facility) => _SavedItem(
            facility: facility,
            route: _routes[facility.id],
            alias: state.aliasFor(facility.id),
            savedAt: state.savedFacilityAt[facility.id],
            primary: state.primaryFacilityId == facility.id,
          ),
        )
        .toList();

    if (applyFilter) {
      items = items.where((item) {
        return switch (_filter) {
          'Open now' => item.facility.isOpenNow,
          '24/7' => item.facility.open24,
          'ER' => _isEmergency(item.facility),
          _ => true,
        };
      }).toList();
    }

    if (_sort == 'Recently saved') {
      items.sort((a, b) {
        final aAt = a.savedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bAt = b.savedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bAt.compareTo(aAt);
      });
    } else {
      items.sort((a, b) => a.rankKm.compareTo(b.rankKm));
    }

    String? nearestId;
    double? nearestKm;
    for (final item in items) {
      final km = item.route?.distanceKm;
      if (km == null) continue;
      if (nearestKm == null || km < nearestKm) {
        nearestKm = km;
        nearestId = item.facility.id;
      }
    }
    return [
      for (final item in items)
        item.copyWith(nearest: item.facility.id == nearestId),
    ];
  }

  static bool _isEmergency(CareFacility facility) =>
      facility.kind == FacilityKind.hospital ||
      facility.services.any((service) {
        final value = service.toLowerCase();
        return value.contains('emergency') || value.contains('trauma');
      });

  int get _contactCount =>
      _contacts.length + EcScope.of(context).personalContacts.length;

  void _openFacility(_SavedItem item) {
    EcScope.of(context).selectFacility(item.facility.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareFacilityScreen(facility: item.facility),
      ),
    );
  }

  void _openRoute(_SavedItem item) {
    EcScope.of(context).selectFacility(item.facility.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CareRouteScreen(facility: item.facility, route: item.route),
      ),
    );
  }

  void _callFacility(_SavedItem item) {
    if (!item.facility.hasPhone) {
      ecSnack(context, 'No verified phone number is listed for this facility.');
      return;
    }
    ecSnack(
      context,
      'Calling ${item.facility.name} · ${item.facility.phone} (sample).',
    );
  }

  Future<void> _saveOfflinePack(EcAppState state) async {
    await state.refreshCitizenData();
    if (!mounted) return;
    setState(() {});
    ecSnack(
      context,
      CareData.cached
          ? 'Offline. ${CareData.dataLabel}. Existing cached records were kept.'
          : 'Published facilities and assistance refreshed. ${CareData.dataLabel}.',
    );
  }

  void _removeSaved(EcAppState state, _SavedItem item) {
    state.toggleFacilitySaved(item.facility.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${item.facility.name} removed from saved.',
          style: EcTheme.small.copyWith(color: Colors.white, fontSize: 13),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: EcColors.emerald900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 104,
        ),
        action: SnackBarAction(
          label: 'Undo',
          textColor: EcColors.lime,
          onPressed: () => state.toggleFacilitySaved(item.facility.id),
        ),
      ),
    );
  }

  Future<void> _editAlias(EcAppState state, _SavedItem item) async {
    final controller = TextEditingController(text: item.alias);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _BottomSheet(
        title: 'Label this facility',
        subtitle: 'A private label for your short list. Only you see it on this phone.',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 32,
              style: EcTheme.small.copyWith(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'e.g. Lola’s ER or nearest night pharmacy',
                hintStyle: EcTheme.small.copyWith(
                  fontSize: 13,
                  color: EcColors.mutedSoft,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: EcSheenButton(
                label: 'Save label',
                height: 44,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(controller.text.trim()),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || result == null) return;
    state.setFacilityAlias(item.facility.id, result);
    ecSnack(context, result.isEmpty ? 'Label cleared.' : 'Label saved.');
  }

  void _togglePrimary(EcAppState state, _SavedItem item) {
    final already = state.primaryFacilityId == item.facility.id;
    state.setPrimaryFacility(already ? null : item.facility.id);
    ecSnack(
      context,
      already
          ? 'Primary saved facility cleared.'
          : '${item.facility.name} set as your primary saved facility.',
    );
  }

  Future<void> _addOrEditContact(
    EcAppState state, {
    EcPersonalContact? existing,
  }) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final phone = TextEditingController(text: existing?.phone ?? '');
    final relation = TextEditingController(text: existing?.relation ?? '');
    final contact = await showModalBottomSheet<EcPersonalContact>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _BottomSheet(
        title: existing == null ? 'Add personal contact' : 'Edit contact',
        subtitle: 'Personal contacts stay on this phone. They are separate from the LGU-verified hotlines.',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetField(controller: name, label: 'Name'),
            const SizedBox(height: 8),
            _SheetField(
              controller: phone,
              label: 'Phone number',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 8),
            _SheetField(
              controller: relation,
              label: 'Relationship',
              hint: 'e.g. Family, neighbor, caregiver',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: EcSheenButton(
                label: existing == null ? 'Add contact' : 'Save contact',
                height: 44,
                onPressed: () {
                  if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
                    ecSnack(sheetContext, 'Add a name and phone number.');
                    return;
                  }
                  Navigator.of(sheetContext).pop(
                    EcPersonalContact(
                      id:
                          existing?.id ??
                          DateTime.now().microsecondsSinceEpoch.toString(),
                      name: name.text.trim(),
                      phone: phone.text.trim(),
                      relation: relation.text.trim().isEmpty
                          ? 'Personal'
                          : relation.text.trim(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || contact == null) return;
    if (existing == null) {
      state.addPersonalContact(contact);
      ecSnack(context, '${contact.name} added to saved contacts.');
    } else {
      state.updatePersonalContact(contact);
      ecSnack(context, '${contact.name} updated.');
    }
  }

  void _deleteContact(EcAppState state, EcPersonalContact contact) {
    state.removePersonalContact(contact.id);
    ecSnack(context, '${contact.name} removed from saved contacts.');
  }

  void _callContact(_SavedContact contact) {
    if (contact.is911) {
      showCall911Dialog(context);
      return;
    }
    ecSnack(context, 'Calling ${contact.name} · ${contact.phone} (sample).');
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final allItems = _items(state, applyFilter: false);
    final visibleItems = _items(state, applyFilter: true);
    final savedProgrammes = _programmes
        .where((programme) => state.savedProgrammeIds.contains(programme.id))
        .toList(growable: false);
    final nearestOpen = _nearestOpen(allItems, onlyOpen: true);
    final nearestAny = nearestOpen ?? _nearestOpen(allItems, onlyOpen: false);

    return ListView(
      controller: _scroll,
      primary: false,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 14,
        20,
        152,
      ),
      children: [
        _Header(),
        const SizedBox(height: 14),
        _SavedIdentityHero(
          facilities: allItems.length,
          guides: _guides.length,
          contacts: _contactCount,
          onManage: () => _saveOfflinePack(state),
        ),
        const SizedBox(height: 18),
        EcSectionTitle(
          eyebrow: switch (_tab) {
            'Assistance' => 'Benefits kept close',
            'Guides' => 'Kept handy',
            'Contacts' => 'In an emergency',
            _ => 'Your facilities',
          },
          title: switch (_tab) {
            'Assistance' => 'Saved assistance',
            'Guides' => 'Guides kept handy',
            'Contacts' => 'People to call',
            _ => 'Care within reach',
          },
          subtitle: switch (_tab) {
            'Assistance' =>
              'Programmes you saved from the Assistance tab, with official sources.',
            'Guides' => 'First aid reads that work without a signal.',
            'Contacts' =>
              'Verified desks and the people you trust, kept close.',
            _ => 'Verified LGU records with live route distance and offline access.',
          },
          trailing: _tab == 'Facilities'
              ? EcPressable(
                  onTap: () {
                    EcHaptics.tap();
                    Navigator.of(context).maybePop();
                    state.setCitizenTab(1);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Map',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: EcColors.emerald700,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: EcColors.emerald700,
                      ),
                    ],
                  ),
                )
              : null,
        ),
        const SizedBox(height: 10),
        _Tabs(
          current: _tab,
          counts: {
            'Facilities': allItems.length,
            'Assistance': savedProgrammes.length,
            'Guides': _guides.length,
            'Contacts': _contactCount,
          },
          onChanged: (value) {
            EcHaptics.tap();
            setState(() => _tab = value);
          },
        ),
        if (_tab == 'Facilities') ...[
          const SizedBox(height: 12),
          _ReadinessStrip(
            nearest: nearestAny,
            openNow: nearestOpen != null,
            onCall911: () => showCall911Dialog(context),
          ),
        ],
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: EcCurves.enter,
          switchOutCurve: EcCurves.exit,
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              'Assistance' => _assistanceTab(
                state,
                savedProgrammes,
                onTab: (index) {
                  Navigator.of(context).maybePop();
                  state.setCitizenTab(index);
                },
              ),
              'Guides' => _guidesTab(state),
              'Contacts' => _contactsTab(state),
              _ => _facilitiesTab(
                state,
                allItems: allItems,
                visibleItems: visibleItems,
                onFindCare: () {
                  Navigator.of(context).maybePop();
                  state.setCitizenTab(0);
                },
              ),
            },
          ),
        ),
        const SizedBox(height: 14),
        const AssistanceEntryCard(),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: EcColors.mint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EcColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 15,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Saved facilities, guides and personal contacts stay on this '
                  'phone and work offline. LGU records refresh when connected; '
                  'nothing is shared with the LGU automatically.',
                  style: EcTheme.tiny.copyWith(fontSize: 11, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  _SavedItem? _nearestOpen(List<_SavedItem> items, {required bool onlyOpen}) {
    final eligible = onlyOpen
        ? items.where((item) => item.facility.isOpenNow).toList()
        : items;
    if (eligible.isEmpty) return null;
    eligible.sort((a, b) => a.rankKm.compareTo(b.rankKm));
    return eligible.first;
  }

  Widget _facilitiesTab(
    EcAppState state, {
    required List<_SavedItem> allItems,
    required List<_SavedItem> visibleItems,
    required VoidCallback onFindCare,
  }) {
    if (allItems.isEmpty) {
      return _EmptySaved(
        title: 'No saved facilities yet',
        message:
            'Tap the bookmark on a care result to keep it here for a bad day.',
        actionLabel: 'Find care',
        onAction: onFindCare,
      );
    }
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in _filters) ...[
                _FilterPill(
                  label: filter,
                  selected: _filter == filter,
                  onTap: () => setState(() => _filter = filter),
                ),
                const SizedBox(width: 5),
              ],
            ],
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Text(
              '${visibleItems.length} shown',
              style: EcTheme.tiny.copyWith(fontSize: 11),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text('Sort', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                    const SizedBox(width: 4),
                    for (final sort in const ['Nearest', 'Recently saved']) ...[
                      _SortPill(
                        label: sort,
                        selected: _sort == sort,
                        onTap: () => setState(() => _sort = sort),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (visibleItems.isEmpty)
          _EmptySaved(
            title: 'No saved facility matches this filter',
            message: 'Clear the filter to see every saved facility again.',
            actionLabel: 'Show all',
            onAction: () => setState(() => _filter = 'All'),
          )
        else
          for (var i = 0; i < visibleItems.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == visibleItems.length - 1 ? 0 : 9,
              ),
              child: _SavedFacilityCard(
                item: visibleItems[i],
                selected: false,
                onTap: () => _openFacility(visibleItems[i]),
                onCall: () => _callFacility(visibleItems[i]),
                onRoute: () => _openRoute(visibleItems[i]),
                onLabel: () => _editAlias(state, visibleItems[i]),
                onPrimary: () => _togglePrimary(state, visibleItems[i]),
                onRemove: () => _removeSaved(state, visibleItems[i]),
              ),
            ),
      ],
    );
  }

  Widget _assistanceTab(
    EcAppState state,
    List<AssistanceProgramme> programmes, {
    required void Function(int) onTab,
  }) {
    if (programmes.isEmpty) {
      return _EmptySaved(
        title: 'No saved programmes yet',
        message:
            'Save an assistance programme from the Assistance tab to keep it here.',
        actionLabel: 'Find assistance',
        onAction: () => onTab(2),
      );
    }
    return Column(
      children: [
        if (_programmesSample || _programmesUsingCache)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EcColors.amberSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _programmesSample
                    ? 'Sample programmes. These are demo records, not live LGU publications.'
                    : 'Offline. Showing saved programmes from the last sync.',
                style: EcTheme.tiny.copyWith(
                  fontSize: 9.5,
                  height: 1.4,
                  color: EcColors.amber800,
                ),
              ),
            ),
          ),
        for (final programme in programmes)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: EcPressable(
              onTap: () => onTab(2),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(EcRadius.md),
                  border: Border.all(color: EcColors.hairline),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: EcColors.emerald50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        size: 18,
                        color: EcColors.emerald700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            programme.name,
                            style: EcTheme.smallStrong.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${programme.agency} · ${programme.category}',
                            style: EcTheme.tiny.copyWith(fontSize: 9.5),
                          ),
                          if (programme.benefit.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(
                              programme.benefit,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.body.copyWith(
                                fontSize: 10.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove saved programme',
                      onPressed: () {
                        state.toggleProgrammeSaved(programme.id);
                        setState(() {});
                      },
                      icon: const Icon(
                        Icons.bookmark_remove_rounded,
                        size: 18,
                        color: EcColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => onTab(2),
            icon: const Icon(Icons.arrow_forward_rounded, size: 15),
            label: const Text('Open Assistance'),
          ),
        ),
      ],
    );
  }

  Widget _guidesTab(EcAppState state) {
    final guides = [..._guides]
      ..sort((a, b) {
        final aPinned = state.pinnedGuideTitles.contains(a.title);
        final bPinned = state.pinnedGuideTitles.contains(b.title);
        if (aPinned != bPinned) return aPinned ? -1 : 1;
        return 0;
      });
    return Column(
      children: [
        for (var i = 0; i < guides.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == guides.length - 1 ? 0 : 9),
            child: _GuideCard(
              guide: guides[i],
              open: _openGuide == guides[i].title,
              pinned: state.pinnedGuideTitles.contains(guides[i].title),
              onPin: () => state.toggleGuidePinned(guides[i].title),
              onTap: () => setState(
                () => _openGuide = _openGuide == guides[i].title
                    ? null
                    : guides[i].title,
              ),
            ),
          ),
      ],
    );
  }

  Widget _contactsTab(EcAppState state) {
    final contacts = <_SavedContact>[
      ..._contacts,
      for (final contact in state.personalContacts)
        _SavedContact(
          id: contact.id,
          name: contact.name,
          detail: '${contact.relation} · ${contact.phone}',
          phone: contact.phone,
          tag: 'PERSONAL',
          color: EcColors.blue800,
          soft: EcColors.blueSoft,
          icon: Icons.person_rounded,
          personal: contact,
        ),
    ];
    return Column(
      children: [
        EcPressable(
          onTap: () => _addOrEditContact(state),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: EcColors.mint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: EcColors.emerald200),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 16,
                    color: EcColors.emerald700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add a personal contact',
                        style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                      ),
                      Text(
                        'Family, neighbor or caregiver · stored only on this phone',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: EcColors.emerald700,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 9),
        for (var i = 0; i < contacts.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == contacts.length - 1 ? 0 : 9),
            child: _ContactCard(
              contact: contacts[i],
              onCall: () => _callContact(contacts[i]),
              onEdit: contacts[i].personal == null
                  ? null
                  : () => _addOrEditContact(
                      state,
                      existing: contacts[i].personal,
                    ),
              onDelete: contacts[i].personal == null
                  ? null
                  : () => _deleteContact(state, contacts[i].personal!),
            ),
          ),
      ],
    );
  }
}

// ── Data helpers ─────────────────────────────────────────────────────────────

class _SavedItem {
  const _SavedItem({
    required this.facility,
    required this.route,
    required this.alias,
    required this.savedAt,
    required this.primary,
    this.nearest = false,
  });

  final CareFacility facility;
  final CareRoutePath? route;
  final String alias;
  final DateTime? savedAt;
  final bool primary;
  final bool nearest;

  bool get open => facility.isOpenNow;

  double get rankKm {
    final km = route?.distanceKm;
    if (km != null) return km;
    return facility.distanceKm;
  }

  String get distanceLabel {
    final km = route?.distanceKm;
    if (km == null) return '—';
    return km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';
  }

  String get driveLabel {
    final minutes = route?.minutes;
    return minutes == null ? '—' : '$minutes min';
  }

  String get savedLabel {
    final at = savedAt;
    if (at == null) return 'saved';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);
    final days = today.difference(day).inDays;
    return switch (days) {
      0 => 'saved today',
      1 => 'saved yesterday',
      _ => 'saved $days days ago',
    };
  }

  _SavedItem copyWith({bool? nearest}) => _SavedItem(
    facility: facility,
    route: route,
    alias: alias,
    savedAt: savedAt,
    primary: primary,
    nearest: nearest ?? this.nearest,
  );
}

class _Guide {
  const _Guide({
    required this.title,
    required this.tag,
    required this.color,
    required this.soft,
    required this.icon,
    required this.steps,
  });

  final String title;
  final String tag;
  final Color color;
  final Color soft;
  final IconData icon;
  final List<String> steps;
}

class _SavedContact {
  const _SavedContact({
    required this.id,
    required this.name,
    required this.detail,
    required this.phone,
    required this.tag,
    required this.color,
    required this.soft,
    required this.icon,
    this.is911 = false,
    this.personal,
  });

  final String id;
  final String name;
  final String detail;
  final String phone;
  final String tag;
  final Color color;
  final Color soft;
  final IconData icon;
  final bool is911;
  final EcPersonalContact? personal;
}

// ── Static content ───────────────────────────────────────────────────────────

const _savedTabs = ['Facilities', 'Assistance', 'Guides', 'Contacts'];

const _guides = <_Guide>[
  _Guide(
    title: 'Severe bleeding',
    tag: 'First aid',
    color: EcColors.sos,
    soft: EcColors.sosSoft,
    icon: Icons.healing_rounded,
    steps: [
      'Press hard on the wound with a clean cloth.',
      'Keep pressing. Do not lift to check.',
      'Call 911 and keep the person warm.',
    ],
  ),
  _Guide(
    title: 'Chest pain',
    tag: 'First aid',
    color: EcColors.amber800,
    soft: EcColors.amberSoft,
    icon: Icons.favorite_rounded,
    steps: [
      'Sit the person down and loosen tight clothing.',
      'Ask if they have a prescribed heart medicine.',
      'Call 911. Do not drive them yourself.',
    ],
  ),
  _Guide(
    title: 'Stroke signs',
    tag: 'First aid',
    color: EcColors.violet,
    soft: EcColors.violetSoft,
    icon: Icons.psychology_rounded,
    steps: [
      'Check face droop, arm weakness and speech.',
      'Note the time the symptoms started.',
      'Call 911. Do not give food or water.',
    ],
  ),
];

const _contacts = <_SavedContact>[
  _SavedContact(
    id: '911',
    name: '911',
    detail: 'National emergency line',
    phone: '911',
    tag: 'EMERGENCY',
    color: EcColors.sos,
    soft: EcColors.sosSoft,
    icon: Icons.emergency_rounded,
    is911: true,
  ),
  _SavedContact(
    id: 'ems',
    name: 'City Health Office / EMS',
    detail: 'Ambulance desk · sample',
    phone: '+63 85 343 1000',
    tag: 'EMS',
    color: EcColors.emerald700,
    soft: EcColors.mint,
    icon: Icons.emergency_share_rounded,
  ),
  _SavedContact(
    id: 'mental',
    name: 'Mental health desk',
    detail: 'Crisis line · sample',
    phone: '+63 85 343 2000',
    tag: 'CRISIS',
    color: EcColors.violet,
    soft: EcColors.violetSoft,
    icon: Icons.support_agent_rounded,
  ),
];

// ── Widgets ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return EcScreenHeader(
      eyebrow: 'Your short list',
      title: 'Saved',
      subtitle: 'Care, guides & contacts.',
      actions: [const EcLottie('shield', size: 48)],
    );
  }
}

class _SavedIdentityHero extends StatelessWidget {
  const _SavedIdentityHero({
    required this.facilities,
    required this.guides,
    required this.contacts,
    required this.onManage,
  });

  final int facilities;
  final int guides;
  final int contacts;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final total = facilities + guides + contacts;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF052F1C), Color(0xFF084326), Color(0xFF0A5B2F)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -90,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: EcColors.lime.withValues(alpha: .16),
                ),
              ),
            ),
          ),
          Positioned(
            right: -115,
            top: -135,
            child: Container(
              width: 335,
              height: 335,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .06),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'SAVED CARE',
                      style: EcTheme.eyebrow.copyWith(
                        fontSize: 10.5,
                        color: EcColors.lime,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: EcColors.lime,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            CareData.cached
                                ? 'OFFLINE DATA'
                                : CareData.live
                                    ? 'PUBLISHED DATA'
                                    : 'SAMPLE DATA',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .5,
                              color: const Color(0xFFEAFFDC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$total',
                            style: EcTheme.h1.copyWith(
                              fontSize: 46,
                              height: .94,
                              letterSpacing: -2.4,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'places & people ready\nwhen you need them.',
                            style: EcTheme.caption.copyWith(
                              fontSize: 11.5,
                              height: 1.4,
                              color: EcColors.heroMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const _ReadyRing(),
                  ],
                ),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .075),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .10),
                    ),
                  ),
                  child: Row(
                    children: [
                      _HeroMetric(value: '$facilities', label: 'Facilities'),
                      const _HeroDivider(),
                      _HeroMetric(value: '$guides', label: 'Guides'),
                      const _HeroDivider(),
                      _HeroMetric(value: '$contacts', label: 'Contacts'),
                    ],
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 12,
                      color: EcColors.lime,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Stored on this phone',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    EcPressable(
                      onTap: onManage,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Manage pack',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: EcColors.lime,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 14,
                            color: EcColors.lime,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyRing extends StatelessWidget {
  const _ReadyRing();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CircularProgressIndicator(
            value: 1,
            strokeWidth: 6,
            color: EcColors.lime,
            backgroundColor: Color(0x26FFFFFF),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '100%',
                  style: EcTheme.h3.copyWith(
                    fontSize: 16,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                Text(
                  'on device',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9,
                    color: EcColors.heroMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 20, color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 10,
              color: EcColors.heroMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroDivider extends StatelessWidget {
  const _HeroDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      color: Colors.white.withValues(alpha: .13),
    );
  }
}

class _ReadinessStrip extends StatelessWidget {
  const _ReadinessStrip({
    required this.nearest,
    required this.openNow,
    required this.onCall911,
  });

  final _SavedItem? nearest;
  final bool openNow;
  final VoidCallback onCall911;

  @override
  Widget build(BuildContext context) {
    final item = nearest;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.emerald200),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.near_me_rounded,
              size: 16,
              color: EcColors.emerald700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item == null
                      ? 'No saved care yet'
                      : openNow
                      ? 'Nearest open saved care'
                      : 'Nearest saved care · closed now',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .45,
                    color: EcColors.emerald700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  item == null
                      ? 'Save a facility to keep it here for a bad day.'
                      : '${item.alias.isEmpty ? item.facility.name : item.alias} · ${item.distanceLabel} · ${item.driveLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          EcPressable(
            onTap: onCall911,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              decoration: BoxDecoration(
                color: EcColors.sos,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emergency_rounded,
                    size: 12,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '911',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.current,
    required this.counts,
    required this.onChanged,
  });

  final String current;
  final Map<String, int> counts;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .80),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EcColors.border),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          for (final tab in _savedTabs)
            Expanded(
              child: EcPressable(
                onTap: () => onChanged(tab),
                child: AnimatedContainer(
                  duration: EcMotion.fast,
                  height: 56,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: current == tab
                        ? EcColors.emerald800
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: current == tab
                        ? [
                            BoxShadow(
                              color: EcColors.emerald700.withValues(alpha: .20),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _iconForTab(tab),
                            size: 14,
                            color: current == tab
                                ? EcColors.lime
                                : EcColors.emerald700,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              tab,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.smallStrong.copyWith(
                                fontSize: 11.5,
                                fontWeight: current == tab
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: current == tab
                                    ? Colors.white
                                    : EcColors.inkSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${counts[tab] ?? 0} saved',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: current == tab
                              ? EcColors.lime
                              : EcColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static IconData _iconForTab(String tab) => switch (tab) {
    'Guides' => Icons.menu_book_rounded,
    'Contacts' => Icons.contact_phone_rounded,
    _ => Icons.local_hospital_rounded,
  };
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        height: 34,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? Colors.white : EcColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _SortPill extends StatelessWidget {
  const _SortPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? EcColors.emerald700 : EcColors.muted,
          ),
        ),
      ),
    );
  }
}

class _SavedFacilityCard extends StatelessWidget {
  const _SavedFacilityCard({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.onCall,
    required this.onRoute,
    required this.onLabel,
    required this.onPrimary,
    required this.onRemove,
  });

  final _SavedItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onCall;
  final VoidCallback onRoute;
  final VoidCallback onLabel;
  final VoidCallback onPrimary;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final facility = item.facility;
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF2FCF6)],
                )
              : EcGradients.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(
            color: selected ? EcColors.emerald500 : EcColors.hairline,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected ? EcShadows.floating : EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: facility.kind.soft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    facility.kind.icon,
                    size: 19,
                    color: facility.kind.color,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              facility.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.smallStrong.copyWith(
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          if (item.primary) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: EcColors.amber800,
                            ),
                          ],
                        ],
                      ),
                      if (item.alias.isNotEmpty)
                        Text(
                          '“${item.alias}”',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: EcColors.emerald700,
                          ),
                        ),
                      Text(
                        '${facility.kind.label} · ${item.savedLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                if (item.nearest)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: EcColors.lime,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'NEAREST',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .3,
                        color: EcColors.emerald900,
                      ),
                    ),
                  ),
                const SizedBox(width: 3),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: EcColors.muted,
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'label':
                        onLabel();
                      case 'primary':
                        onPrimary();
                      case 'remove':
                        onRemove();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'label',
                      child: Text('Label facility'),
                    ),
                    PopupMenuItem(
                      value: 'primary',
                      child: Text(
                        item.primary
                            ? 'Clear primary facility'
                            : 'Set as primary facility',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'remove',
                      child: Text('Remove from saved'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                _StatusPill(open: item.open, open24: facility.open24),
                const SizedBox(width: 6),
                _DistanceStat(value: item.distanceLabel, label: 'route'),
                const SizedBox(width: 10),
                _DistanceStat(value: item.driveLabel, label: 'drive'),
                const Spacer(),
                if (facility.hasPhone)
                  const Icon(
                    Icons.verified_rounded,
                    size: 11,
                    color: EcColors.emerald500,
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              facility.services.take(3).join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 11,
                color: EcColors.inkSoft,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MiniButton(
                    label: 'Call',
                    icon: Icons.call_rounded,
                    onTap: onCall,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _MiniButton(
                    label: 'Route',
                    icon: Icons.alt_route_rounded,
                    onTap: onRoute,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _MiniButton(
                    label: 'Open',
                    icon: Icons.open_in_new_rounded,
                    primary: true,
                    onTap: onTap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.open, required this.open24});

  final bool open;
  final bool open24;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: open ? EcColors.mint : EcColors.amberSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        open ? (open24 ? 'OPEN 24/7' : 'OPEN NOW') : 'CLOSED',
        style: EcTheme.tiny.copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: open ? EcColors.emerald700 : EcColors.amber800,
        ),
      ),
    );
  }
}

class _DistanceStat extends StatelessWidget {
  const _DistanceStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(
            fontSize: 13,
            color: value == '—' ? EcColors.mutedSoft : EcColors.ink,
          ),
        ),
        const SizedBox(width: 2),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: primary ? EcGradients.hero : null,
          color: primary ? null : EcColors.bg,
          borderRadius: BorderRadius.circular(9),
          border: primary ? null : Border.all(color: EcColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 12,
              color: primary ? EcColors.lime : EcColors.inkSoft,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: primary ? Colors.white : EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.guide,
    required this.open,
    required this.pinned,
    required this.onPin,
    required this.onTap,
  });

  final _Guide guide;
  final bool open;
  final bool pinned;
  final VoidCallback onPin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(
            color: open
                ? guide.color.withValues(alpha: .28)
                : EcColors.hairline,
          ),
          boxShadow: EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: guide.soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(guide.icon, size: 16, color: guide.color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    guide.title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 13),
                  ),
                ),
                EcPressable(
                  onTap: onPin,
                  child: Icon(
                    pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                    size: 15,
                    color: pinned ? EcColors.emerald700 : EcColors.mutedSoft,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: guide.soft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    guide.tag.toUpperCase(),
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: guide.color,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: 16,
                  color: EcColors.muted,
                ),
              ],
            ),
            if (open) ...[
              const SizedBox(height: 9),
              for (var i = 0; i < guide.steps.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == guide.steps.length - 1 ? 0 : 6,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: guide.soft,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: guide.color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          guide.steps[i],
                          style: EcTheme.small.copyWith(
                            fontSize: 11.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 7),
              Text(
                'If the person is unstable or not breathing, call 911.',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: EcColors.sos,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.onCall,
    this.onEdit,
    this.onDelete,
  });

  final _SavedContact contact;
  final VoidCallback onCall;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(
          color: contact.is911 ? EcColors.sosLine : EcColors.hairline,
        ),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: contact.soft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(contact.icon, size: 17, color: contact.color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: contact.soft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        contact.tag,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: contact.color,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  contact.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          if (contact.personal != null)
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.more_vert_rounded,
                size: 16,
                color: EcColors.mutedSoft,
              ),
              onSelected: (value) {
                if (value == 'edit') onEdit?.call();
                if (value == 'delete') onDelete?.call();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit contact')),
                PopupMenuItem(value: 'delete', child: Text('Remove contact')),
              ],
            ),
          const SizedBox(width: 4),
          EcPressable(
            onTap: onCall,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: contact.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.call_rounded, size: 15, color: contact.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySaved extends StatelessWidget {
  const _EmptySaved({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.bookmark_border_rounded,
            size: 32,
            color: EcColors.mutedSoft,
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: EcTheme.smallStrong.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            message,
            textAlign: TextAlign.center,
            style: EcTheme.tiny.copyWith(fontSize: 11, height: 1.45),
          ),
          const SizedBox(height: 10),
          EcSheenButton(label: actionLabel, height: 40, onPressed: onAction),
        ],
      ),
    );
  }
}

class _BottomSheet extends StatelessWidget {
  const _BottomSheet({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EcColors.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(title, style: EcTheme.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: EcTheme.small.copyWith(fontSize: 12, height: 1.45),
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: EcTheme.small.copyWith(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
      ),
    );
  }
}
