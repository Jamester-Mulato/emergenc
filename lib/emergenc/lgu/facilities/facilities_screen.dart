import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart';
import '../duplicates.dart';
import '../lgu_controller.dart';
import '../lgu_ui.dart';
import '../models/lgu_models.dart';
import 'facility_deepsearch.dart';
import 'facility_detail.dart';
import 'facility_form.dart';

class FacilitiesScreen extends StatefulWidget {
  const FacilitiesScreen({super.key, this.operatorMode = false});

  final bool operatorMode;

  @override
  State<FacilitiesScreen> createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  final _search = TextEditingController();
  String _type = 'all';
  String _ownership = 'all';
  String _verification = 'all';
  String _publication = 'all';
  String? _selectedId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final all = controller.facilities;
    final visible = _filter(all);
    final selected = visible.isEmpty
        ? null
        : visible.firstWhere(
            (facility) => facility.id == _selectedId,
            orElse: () => visible.first,
          );

    if (widget.operatorMode) {
      return selected == null
          ? const EcEmptyState(
              icon: Icons.local_hospital_rounded,
              title: 'No facility assigned',
              message: 'Ask the City Health Office to assign your facility.',
            )
          : FacilityDetailPanel(facility: selected, operatorMode: true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1120;
        return Column(
          children: [
            _header(controller, all.length, visible.length),
            _filters(),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _list(visible, selected),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          flex: 5,
                          child: selected == null
                              ? const EcEmptyState(
                                  icon: Icons.touch_app_rounded,
                                  title: 'Select a facility',
                                  message:
                                      'Open a record to inspect sources, history, and review actions.',
                                )
                              : FacilityDetailPanel(facility: selected),
                        ),
                      ],
                    )
                  : _list(visible, selected, narrow: true,
                      onSelected: (facility) {
                        setState(() => _selectedId = facility.id);
                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) {
                            final latest =
                                LguScope.of(dialogContext).facility(facility.id) ??
                                    facility;
                            return Dialog(
                              insetPadding: const EdgeInsets.all(12),
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 760),
                                child: SizedBox(
                                  height:
                                      MediaQuery.sizeOf(dialogContext).height *
                                          .86,
                                  child: FacilityDetailPanel(facility: latest),
                                ),
                              ),
                            );
                          },
                        );
                      }),
            ),
          ],
        );
      },
    );
  }

  Widget _header(LguController controller, int total, int visible) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Facilities', style: EcTheme.h2),
                    const SizedBox(height: 2),
                    Text(
                      '$visible of $total healthcare facilities · Cabadbaran City',
                      style: EcTheme.small,
                    ),
                  ],
                ),
              ),
              EcButton(
                label: 'Add facility',
                icon: Icons.add_rounded,
                height: 42,
                expanded: false,
                fontSize: 11.5,
                onPressed: controller.busy
                    ? null
                    : () async {
                        final result = await showDialog<LguFacility>(
                          context: context,
                          builder: (_) => const FacilityFormDialog(),
                        );
                        if (result == null) return;
                        try {
                          var matches = const <DuplicateMatch>[];
                          try {
                            matches =
                                await controller.findFacilityDuplicates(result);
                          } catch (_) {
                            matches = const <DuplicateMatch>[];
                          }
                          if (matches.isNotEmpty) {
                            if (!mounted) return;
                            final choice = await showDuplicateDialog(
                              context,
                              recordLabel: 'facility',
                              matches: matches,
                            );
                            if (choice == null ||
                                choice.decision == DuplicateDecision.cancel) {
                              return;
                            }
                            if (choice.decision ==
                                DuplicateDecision.openExisting) {
                              setState(
                                () => _selectedId = choice.match!.id,
                              );
                              return;
                            }
                            if (choice.decision == DuplicateDecision.merge) {
                              await controller.saveFacility(result);
                              await controller.mergeFacility(
                                result.id,
                                choice.match!.id,
                              );
                              if (mounted) {
                                setState(
                                  () => _selectedId = choice.match!.id,
                                );
                              }
                              return;
                            }
                          }
                          await controller.saveFacility(result);
                          if (mounted) setState(() => _selectedId = result.id);
                        } catch (_) {
                          if (mounted) {
                            _snack(controller.error ?? 'Save failed.');
                          }
                        }
                      },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              EcButton(
                label: 'Facility DeepSearch',
                icon: Icons.travel_explore_rounded,
                style: EcButtonStyle.secondary,
                height: 42,
                expanded: false,
                fontSize: 11.5,
                onPressed: controller.busy
                    ? null
                    : () => showFacilityDeepSearch(context),
              ),
              EcButton(
                label: 'Assistance DeepSearch',
                icon: Icons.volunteer_activism_rounded,
                style: EcButtonStyle.soft,
                height: 42,
                expanded: false,
                fontSize: 11.5,
                onPressed: controller.busy
                    ? null
                    : () => showAssistanceDeepSearch(context),
              ),
              if (controller.assistanceDiscovery != null)
                TextButton.icon(
                  onPressed: () =>
                      controller.setSection(LguSection.assistance),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(
                    'Open Assistance (${controller.assistanceDiscovery!.artifacts.length} discovered)',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 290,
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              style: EcTheme.body.copyWith(fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'Search name, address, or service',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(color: EcColors.hairline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(color: EcColors.hairline),
                ),
              ),
            ),
          ),
          _dropdown(
            value: _type,
            items: {
              'all': 'All types',
              for (final entry in facilityTypes.entries) entry.key: entry.value,
            },
            onChanged: (value) => setState(() => _type = value),
          ),
          _dropdown(
            value: _ownership,
            items: {
              'all': 'All ownership',
              for (final entry in ownershipTypes.entries)
                entry.key: entry.value,
            },
            onChanged: (value) => setState(() => _ownership = value),
          ),
          _dropdown(
            value: _verification,
            items: {
              'all': 'All verification',
              for (final status in VerificationStatus.values)
                status.code: status.label,
            },
            onChanged: (value) => setState(() => _verification = value),
          ),
          _dropdown(
            value: _publication,
            items: {
              'all': 'All publication',
              for (final status in PublicationStatus.values)
                status.code: status.label,
            },
            onChanged: (value) => setState(() => _publication = value),
          ),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required Map<String, String> items,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 168,
      child: DropdownButtonFormField<String>(
        key: ValueKey(value),
        initialValue: value,
        isExpanded: true,
        onChanged: (next) => onChanged(next ?? value),
        style: EcTheme.body.copyWith(fontSize: 11.5),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: EcColors.hairline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: EcColors.hairline),
          ),
        ),
        items: [
          for (final entry in items.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
      ),
    );
  }

  Widget _list(
    List<LguFacility> visible,
    LguFacility? selected, {
    bool narrow = false,
    ValueChanged<LguFacility>? onSelected,
  }) {
    if (visible.isEmpty) {
      return const EcEmptyState(
        icon: Icons.local_hospital_outlined,
        title: 'No facilities match',
        message: 'Adjust the search or filters, or add a facility.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final facility = visible[index];
        return _FacilityRow(
          facility: facility,
          selected: !narrow && selected?.id == facility.id,
          onTap: () {
            if (narrow) {
              onSelected?.call(facility);
            } else {
              setState(() => _selectedId = facility.id);
            }
          },
        );
      },
    );
  }

  List<LguFacility> _filter(List<LguFacility> source) {
    final needle = _search.text.trim().toLowerCase();
    return source.where((facility) {
      if (_type != 'all' && facility.facilityType != _type) return false;
      if (_ownership != 'all' && facility.ownership != _ownership) return false;
      if (_verification != 'all' &&
          facility.verificationStatus.code != _verification) {
        return false;
      }
      if (_publication != 'all' &&
          facility.publicationStatus.code != _publication) {
        return false;
      }
      if (needle.isEmpty) return true;
      final haystack = [
        facility.officialName,
        facility.commonName,
        facility.address,
        facility.facilityDescription,
        facility.availableServices.map((service) => service.name).join(' '),
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList(growable: false);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _FacilityRow extends StatelessWidget {
  const _FacilityRow({
    required this.facility,
    required this.selected,
    required this.onTap,
  });

  final LguFacility facility;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? EcColors.emerald50 : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? EcColors.emerald300 : EcColors.hairline,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? EcColors.mint : EcColors.canvasAlt,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.local_hospital_rounded,
                  size: 19,
                  color: EcColors.emerald700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      facility.officialName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.h3.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        facilityTypes[facility.facilityType] ??
                            facility.facilityType,
                        ownershipTypes[facility.ownership] ?? facility.ownership,
                        facility.address.isEmpty
                            ? 'Address not published'
                            : facility.address,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        verificationPill(facility.verificationStatus),
                        publicationPill(facility.publicationStatus),
                        freshnessPill(facility.freshness),
                        if (facility.missingFields.isNotEmpty)
                          EcPill(
                            label: '${facility.missingFields.length} missing',
                            color: EcColors.amber800,
                            soft: EcColors.amberSoft,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatDate(facility.lastUpdatedAt),
                    style: EcTheme.tiny.copyWith(fontSize: 8.5),
                  ),
                  const SizedBox(height: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: EcColors.muted2,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
