import 'package:flutter/material.dart';

import '../../../data/healthcare_data.dart';
import '../../../data/repository.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';

/// The City Health Office facility workspace: the directory, the record, the
/// verification evidence, the publication state and the single operator
/// account for each facility.
class LguWebFacilitiesScreen extends StatefulWidget {
  const LguWebFacilitiesScreen({super.key});

  @override
  State<LguWebFacilitiesScreen> createState() => _LguWebFacilitiesScreenState();
}

class _LguWebFacilitiesScreenState extends State<LguWebFacilitiesScreen> {
  final _repo = sampleHealthcareRepository;
  String? _error;
  List<FacilityRecord> _all = const [];
  String _query = '';
  String? _selectedId;
  _FacilityFilter _filter = _FacilityFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _repo.facilities();
      if (!mounted) return;
      setState(() {
        _all = list;
        _error = null;
        _selectedId ??= list.isNotEmpty ? list.first.id : null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _all = const [];
        _error = '$error';
      });
    }
  }

  List<FacilityRecord> get _visible {
    final q = _query.trim().toLowerCase();
    return _all.where((f) {
      final matchesQuery =
          q.isEmpty ||
          f.name.toLowerCase().contains(q) ||
          f.barangay.toLowerCase().contains(q) ||
          f.services.any((s) => s.name.toLowerCase().contains(q));
      final matchesFilter = switch (_filter) {
        _FacilityFilter.all => true,
        _FacilityFilter.published => f.publication == PublicationState.published,
        _FacilityFilter.review => f.needsReview,
        _FacilityFilter.draft => f.publication == PublicationState.draft,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  FacilityRecord? get _selected {
    if (_selectedId == null) return null;
    for (final f in _all) {
      if (f.id == _selectedId) return f;
    }
    return null;
  }

  Future<bool> _save(FacilityRecord record) async {
    try {
      await _repo.saveFacility(record);
      await _load();
      if (!mounted) return false;
      setState(() => _selectedId = record.id);
      return true;
    } catch (error) {
      if (mounted) ecSnack(context, '$error');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final published = _all
        .where((f) => f.publication == PublicationState.published)
        .length;
    final review = _all.where((f) => f.needsReview).length;
    final operators = _all.where((f) => f.operatorActive).length;
    final stale = _all
        .where(
          (f) =>
              f.operationalUpdatedAt != null && !f.operationalIsFresh,
        )
        .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1100;
        final list = _FacilityList(
          facilities: _visible,
          selectedId: _selectedId,
          filter: _filter,
          query: _query,
          onQuery: (value) => setState(() => _query = value),
          onFilter: (value) => setState(() => _filter = value),
          onSelect: (id) => setState(() => _selectedId = id),
          onOpen: (id) => _openDetail(context, id),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            LguWebSectionTitle(
              eyebrow: 'LGU · verifier',
              title: 'Facilities',
              subtitle:
                  'Verified healthcare facilities, their services, entrances and publication state.',
              trailing: LguWebAction(
                label: 'Add facility',
                icon: Icons.add_rounded,
                primary: true,
                onPressed: () => _openEditor(context, null),
              ),
            ),
            const SizedBox(height: 6),
            if (_error != null) LguWebErrorNotice(message: _error!),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                LguWebStat(
                  value: '$published',
                  label: 'Published',
                  icon: Icons.verified_rounded,
                  caption: 'Visible in the citizen app',
                ),
                LguWebStat(
                  value: '$review',
                  label: 'Needs review',
                  icon: Icons.fact_check_outlined,
                  color: EcColors.amber800,
                  soft: EcColors.amberSoft,
                  caption: 'Verification due',
                ),
                LguWebStat(
                  value: '$operators',
                  label: 'Operator accounts',
                  icon: Icons.badge_outlined,
                  color: EcColors.blue800,
                  soft: EcColors.blueSoft,
                  caption: 'One per facility',
                ),
                LguWebStat(
                  value: '$stale',
                  label: 'Stale status',
                  icon: Icons.schedule_rounded,
                  color: EcColors.red700,
                  soft: EcColors.redSoft,
                  caption: 'Reported over an hour ago',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 380, child: list),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _selected == null
                        ? const _EmptyDetail()
                        : _FacilityDetail(
                            key: ValueKey(_selected!.id),
                            facility: _selected!,
                            onSave: _save,
                            onEdit: () =>
                                _openEditor(context, _selected),
                            onPreview: () =>
                                _preview(context, _selected!),
                          ),
                  ),
                ],
              )
            else
              list,
          ],
        );
      },
    );
  }

  void _openDetail(BuildContext context, String id) {
    setState(() => _selectedId = id);
    final facility = _all.firstWhere((f) => f.id == id);
    if (MediaQuery.sizeOf(context).width >= 1100) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: EcColors.bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _FacilityDetail(
                  facility: facility,
                  onSave: _save,
                  onEdit: () => _openEditor(context, facility),
                  onPreview: () => _preview(context, facility),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _preview(BuildContext context, FacilityRecord facility) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 640),
          child: _CitizenPreview(facility: facility),
        ),
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    FacilityRecord? existing,
  ) async {
    final result = await showDialog<FacilityRecord>(
      context: context,
      builder: (context) => _FacilityEditor(existing: existing),
    );
    if (result == null) return;
    final ok = await _save(result);
    if (ok && context.mounted) {
      ecSnack(
        context,
        existing == null
            ? 'Facility saved as a draft.'
            : 'Facility record updated.',
      );
    }
  }
}

enum _FacilityFilter { all, published, review, draft }

class _FacilityList extends StatelessWidget {
  const _FacilityList({
    required this.facilities,
    required this.selectedId,
    required this.filter,
    required this.query,
    required this.onQuery,
    required this.onFilter,
    required this.onSelect,
    required this.onOpen,
  });

  final List<FacilityRecord> facilities;
  final String? selectedId;
  final _FacilityFilter filter;
  final String query;
  final ValueChanged<String> onQuery;
  final ValueChanged<_FacilityFilter> onFilter;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                const Icon(Icons.search_rounded, size: 16, color: EcColors.muted),
                const SizedBox(width: 7),
                Expanded(
                  child: TextField(
                    onChanged: onQuery,
                    style: EcTheme.body.copyWith(fontSize: 11.5),
                    decoration: const InputDecoration(
                      hintText: 'Search name, barangay or service',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final entry in const {
                _FacilityFilter.all: 'All',
                _FacilityFilter.published: 'Published',
                _FacilityFilter.review: 'Needs review',
                _FacilityFilter.draft: 'Draft',
              }.entries)
                GestureDetector(
                  onTap: () => onFilter(entry.key),
                  child: LguWebChip(
                    label: entry.value,
                    color: filter == entry.key
                        ? Colors.white
                        : EcColors.inkSoft,
                    soft: filter == entry.key
                        ? EcColors.emerald700
                        : EcColors.surface2,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (facilities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  const Icon(
                    Icons.local_hospital_outlined,
                    size: 30,
                    color: EcColors.muted,
                  ),
                  const SizedBox(height: 8),
                  Text('No facilities match.', style: EcTheme.caption),
                ],
              ),
            ),
          for (final facility in facilities)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: _FacilityRow(
                facility: facility,
                selected: facility.id == selectedId,
                onTap: () => onSelect(facility.id),
                onOpen: () => onOpen(facility.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _FacilityRow extends StatelessWidget {
  const _FacilityRow({
    required this.facility,
    required this.selected,
    required this.onTap,
    required this.onOpen,
  });

  final FacilityRecord facility;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final (color, soft) = _publicationTone(facility.publication);
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? EcColors.emerald300 : EcColors.hairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    facility.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                  ),
                ),
                const SizedBox(width: 6),
                LguWebChip(
                  label: facility.publication.label,
                  color: color,
                  soft: soft,
                  fontSize: 8,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${facility.type} · ${facility.barangay}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 10),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(
                  facility.hasEntrance
                      ? Icons.pin_drop_rounded
                      : Icons.location_off_rounded,
                  size: 11,
                  color: facility.hasEntrance
                      ? EcColors.emerald700
                      : EcColors.red700,
                ),
                const SizedBox(width: 3),
                Text(
                  facility.hasEntrance ? 'Entrance pin set' : 'No entrance pin',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9.5,
                    color: facility.hasEntrance
                        ? EcColors.emerald700
                        : EcColors.red700,
                  ),
                ),
                const Spacer(),
                if (facility.needsReview)
                  Text(
                    'Review due',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: EcColors.amber800,
                    ),
                  ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onOpen,
                  child: const Icon(
                    Icons.open_in_new_rounded,
                    size: 12,
                    color: EcColors.muted,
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

class _EmptyDetail extends StatelessWidget {
  const _EmptyDetail();

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 24),
      child: Column(
        children: [
          const Icon(
            Icons.touch_app_rounded,
            size: 34,
            color: EcColors.emerald300,
          ),
          const SizedBox(height: 10),
          Text('Select a facility to inspect its record.',
              style: EcTheme.caption),
        ],
      ),
    );
  }
}

class _FacilityDetail extends StatelessWidget {
  const _FacilityDetail({
    super.key,
    required this.facility,
    required this.onSave,
    required this.onEdit,
    required this.onPreview,
  });

  final FacilityRecord facility;
  final Future<bool> Function(FacilityRecord) onSave;
  final VoidCallback onEdit;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LguWebSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          facility.name,
                          style: EcTheme.h2.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${facility.type} · ${facility.ownership}',
                          style: EcTheme.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _PublicationChip(state: facility.publication),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  LguWebAction(
                    label: 'Edit record',
                    icon: Icons.edit_rounded,
                    onPressed: onEdit,
                  ),
                  LguWebAction(
                    label: 'Preview citizen page',
                    icon: Icons.phone_iphone_rounded,
                    onPressed: onPreview,
                  ),
                  if (facility.publication == PublicationState.draft)
                    LguWebAction(
                      label: 'Verify',
                      icon: Icons.fact_check_rounded,
                      primary: true,
                      onPressed: () => _setState(
                        context,
                        PublicationState.verified,
                        'Record marked verified.',
                      ),
                    ),
                  if (facility.publication == PublicationState.verified)
                    LguWebAction(
                      label: 'Publish',
                      icon: Icons.publish_rounded,
                      primary: true,
                      onPressed: () => _setState(
                        context,
                        PublicationState.published,
                        'Facility published to the citizen app.',
                      ),
                    ),
                  if (facility.publication == PublicationState.published)
                    LguWebAction(
                      label: 'Unpublish',
                      icon: Icons.visibility_off_rounded,
                      danger: true,
                      onPressed: () => _setState(
                        context,
                        PublicationState.verified,
                        'Facility unpublished; citizens no longer see it.',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Identity',
          icon: Icons.badge_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _kv('Official name', facility.name),
              if (facility.commonName.isNotEmpty)
                _kv('Common name', facility.commonName),
              _kv('Type', facility.type),
              _kv('Ownership', facility.ownership),
              if (facility.description.isNotEmpty)
                _kv('Description', facility.description),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Location & entrance',
          icon: Icons.pin_drop_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _kv('Barangay', facility.barangay),
              _kv('Address', facility.address),
              if (facility.landmark.isNotEmpty)
                _kv('Landmark', facility.landmark),
              _kv(
                'Building coordinate',
                '${facility.latitude.toStringAsFixed(5)}, '
                    '${facility.longitude.toStringAsFixed(5)}',
              ),
              _kv(
                'Entrance coordinate',
                facility.hasEntrance
                    ? '${facility.entranceLatitude!.toStringAsFixed(5)}, '
                          '${facility.entranceLongitude!.toStringAsFixed(5)}'
                    : 'Not set — routing falls back to the building pin and '
                          'the citizen is told the entrance is unconfirmed.',
                emphasise: !facility.hasEntrance,
              ),
              if (facility.entranceNote.isNotEmpty)
                _kv('Access note', facility.entranceNote),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Contacts',
          icon: Icons.call_outlined,
          child: facility.contacts.isEmpty
              ? Text('No verified contacts yet.', style: EcTheme.caption)
              : Column(
                  children: [
                    for (final contact in facility.contacts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                contact.purpose,
                                style: EcTheme.smallStrong.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Text(
                              contact.number,
                              style: EcTheme.body.copyWith(fontSize: 11),
                            ),
                            const SizedBox(width: 8),
                            LguWebChip(
                              label: contact.verifiedAt == null
                                  ? 'Unverified'
                                  : 'Verified',
                              color: contact.verifiedAt == null
                                  ? EcColors.amber800
                                  : EcColors.emerald700,
                              soft: contact.verifiedAt == null
                                  ? EcColors.amberSoft
                                  : EcColors.mint,
                              fontSize: 8,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Hours & services',
          icon: Icons.schedule_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _kv('Hours', facility.hoursSummary),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final service in facility.services)
                    LguWebChip(
                      label:
                          '${service.name} · ${service.availability.label}',
                      color: _serviceTone(service.availability).$1,
                      soft: _serviceTone(service.availability).$2,
                      fontSize: 9,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Accreditation & verification',
          icon: Icons.workspace_premium_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (facility.accreditations.isEmpty)
                Text('No accreditation recorded.', style: EcTheme.caption),
              for (final item in facility.accreditations)
                _kv(item.kind, '${item.value} · ${item.source}'),
              const Divider(height: 22),
              _kv('Verified by', facility.verifiedBy ?? 'Not yet verified'),
              _kv('Verification date', _date(facility.verifiedAt)),
              _kv('Next review', _date(facility.nextReviewAt)),
              _kv('Provenance', facility.provenance),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Facility operator',
          icon: Icons.person_outline_rounded,
          child: facility.operatorActive
              ? Row(
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 18,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            facility.operatorName ?? 'Operator',
                            style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                          ),
                          Text(
                            facility.operatorPhone ?? '',
                            style: EcTheme.tiny.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    LguWebChip(
                      label: 'Active · this facility only',
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                      fontSize: 8,
                    ),
                    const SizedBox(width: 6),
                    LguWebAction(
                      label: 'Revoke',
                      danger: true,
                      onPressed: () => ecSnack(
                        context,
                        'Operator access revoked (sample).',
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        'No operator account. Operational status will show as unknown.',
                        style: EcTheme.caption,
                      ),
                    ),
                    LguWebAction(
                      label: 'Invite operator',
                      icon: Icons.person_add_alt_1_rounded,
                      primary: true,
                      onPressed: () => ecSnack(
                        context,
                        'Invitation link prepared (sample).',
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        _Section(
          title: 'Operational status',
          icon: Icons.monitor_heart_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reported by the facility operator, not by the City Health Office.',
                style: EcTheme.tiny.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  LguWebChip(
                    label: 'ER · ${facility.erStatus.label}',
                    color: facility.operationalIsFresh
                        ? EcColors.emerald700
                        : EcColors.amber800,
                    soft: facility.operationalIsFresh
                        ? EcColors.mint
                        : EcColors.amberSoft,
                  ),
                  LguWebChip(
                    label: 'Admissions · ${facility.admission.label}',
                    color: EcColors.blue800,
                    soft: EcColors.blueSoft,
                  ),
                  LguWebChip(
                    label: 'Ambulance · ${facility.ambulance.label}',
                    color: EcColors.inkSoft,
                    soft: EcColors.surface2,
                  ),
                  LguWebChip(
                    label: facility.operationalIsFresh
                        ? 'Fresh · ${_ago(facility.operationalUpdatedAt)}'
                        : 'Stale · ${_ago(facility.operationalUpdatedAt)}',
                    color: facility.operationalIsFresh
                        ? EcColors.emerald700
                        : EcColors.red700,
                    soft: facility.operationalIsFresh
                        ? EcColors.mint
                        : EcColors.redSoft,
                  ),
                ],
              ),
              if (facility.operationalNote.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(facility.operationalNote, style: EcTheme.body),
              ],
              if (facility.operationalSource.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Source: ${facility.operationalSource}',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _setState(
    BuildContext context,
    PublicationState next,
    String message,
  ) async {
    final updated = facility.copyWith(publication: next);
    final ok = await onSave(updated);
    if (ok && context.mounted) ecSnack(context, message);
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      padding: const EdgeInsets.all(15),
      header: Row(
        children: [
          Icon(icon, size: 15, color: EcColors.emerald700),
          const SizedBox(width: 7),
          Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 12)),
        ],
      ),
      child: child,
    );
  }
}

class _PublicationChip extends StatelessWidget {
  const _PublicationChip({required this.state});
  final PublicationState state;

  @override
  Widget build(BuildContext context) {
    final (color, soft) = _publicationTone(state);
    return LguWebChip(label: state.label, color: color, soft: soft);
  }
}

(Color, Color) _publicationTone(PublicationState state) => switch (state) {
  PublicationState.published => (EcColors.emerald700, EcColors.mint),
  PublicationState.verified => (EcColors.blue800, EcColors.blueSoft),
  PublicationState.draft => (EcColors.amber800, EcColors.amberSoft),
  PublicationState.archived => (EcColors.muted, EcColors.surface2),
};

(Color, Color) _serviceTone(ServiceAvailability state) => switch (state) {
  ServiceAvailability.available => (EcColors.emerald700, EcColors.mint),
  ServiceAvailability.limited => (EcColors.amber800, EcColors.amberSoft),
  ServiceAvailability.unavailable => (EcColors.red700, EcColors.redSoft),
  ServiceAvailability.unknown => (EcColors.muted, EcColors.surface2),
};

Widget _kv(String key, String value, {bool emphasise = false}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(key, style: EcTheme.tiny.copyWith(fontSize: 10)),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: EcTheme.small.copyWith(
              fontSize: 11,
              color: emphasise ? EcColors.amber800 : EcColors.ink2,
              fontWeight: emphasise ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    ),
  );
}

String _date(DateTime? value) {
  if (value == null) return 'Not set';
  return '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}

String _ago(DateTime? value) {
  if (value == null) return 'no timestamp';
  final diff = DateTime.now().difference(value);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

class _CitizenPreview extends StatelessWidget {
  const _CitizenPreview({required this.facility});
  final FacilityRecord facility;

  @override
  Widget build(BuildContext context) {
    final fresh = facility.operationalIsFresh;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(facility.name, style: EcTheme.h3),
              ),
              const Icon(Icons.close_rounded, size: 18, color: EcColors.muted),
            ],
          ),
          const SizedBox(height: 2),
          Text('${facility.type} · ${facility.barangay}', style: EcTheme.caption),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: EcColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 17,
                  color: EcColors.emerald700,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    facility.publication == PublicationState.published
                        ? 'Verified by the City Health Office · '
                              '${_date(facility.verifiedAt)}'
                        : 'Not published — citizens cannot see this record yet.',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10,
                      color: EcColors.emerald800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Emergency room', style: EcTheme.smallStrong),
          const SizedBox(height: 3),
          Text(
            fresh
                ? '${facility.erStatus.label} · reported ${_ago(facility.erUpdatedAt)}'
                : 'Not confirmed. Call the facility before travelling.',
            style: EcTheme.caption.copyWith(
              color: fresh ? EcColors.ink2 : EcColors.amber800,
              fontWeight: fresh ? FontWeight.w400 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text('Services', style: EcTheme.smallStrong),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final service in facility.services)
                LguWebChip(
                  label: service.availability == ServiceAvailability.unknown
                      ? '${service.name} · unknown'
                      : service.name,
                  color: _serviceTone(service.availability).$1,
                  soft: _serviceTone(service.availability).$2,
                  fontSize: 9,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Contact', style: EcTheme.smallStrong),
          const SizedBox(height: 3),
          if (facility.contacts.isEmpty)
            Text('No verified number yet.', style: EcTheme.caption)
          else
            for (final contact in facility.contacts)
              Text(
                '${contact.purpose}: ${contact.number}',
                style: EcTheme.caption.copyWith(fontSize: 10.5),
              ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'This is the citizen-facing layout. EmergenC does not receive '
              'requests or dispatch responders; 911 remains the emergency line.',
              style: EcTheme.tiny.copyWith(fontSize: 9.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityEditor extends StatefulWidget {
  const _FacilityEditor({this.existing});
  final FacilityRecord? existing;

  @override
  State<_FacilityEditor> createState() => _FacilityEditorState();
}

class _FacilityEditorState extends State<_FacilityEditor> {
  late final TextEditingController _name;
  late final TextEditingController _common;
  late final TextEditingController _type;
  late final TextEditingController _ownership;
  late final TextEditingController _address;
  late final TextEditingController _barangay;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late final TextEditingController _entranceLat;
  late final TextEditingController _entranceLng;
  late final TextEditingController _entranceNote;
  late final TextEditingController _hours;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final f = widget.existing;
    _name = TextEditingController(text: f?.name ?? '');
    _common = TextEditingController(text: f?.commonName ?? '');
    _type = TextEditingController(text: f?.type ?? 'Hospital');
    _ownership = TextEditingController(text: f?.ownership ?? '');
    _address = TextEditingController(text: f?.address ?? '');
    _barangay = TextEditingController(text: f?.barangay ?? '');
    _lat = TextEditingController(text: f?.latitude.toString() ?? '');
    _lng = TextEditingController(text: f?.longitude.toString() ?? '');
    _entranceLat = TextEditingController(
      text: f?.entranceLatitude?.toString() ?? '',
    );
    _entranceLng = TextEditingController(
      text: f?.entranceLongitude?.toString() ?? '',
    );
    _entranceNote = TextEditingController(text: f?.entranceNote ?? '');
    _hours = TextEditingController(text: f?.hoursSummary ?? '');
    _phone = TextEditingController(
      text: f?.contacts.isNotEmpty == true ? f!.contacts.first.number : '',
    );
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _common,
      _type,
      _ownership,
      _address,
      _barangay,
      _lat,
      _lng,
      _entranceLat,
      _entranceLng,
      _entranceNote,
      _hours,
      _phone,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ecSnack(context, 'A facility name is required.');
      return;
    }
    final lat = double.tryParse(_lat.text.trim());
    final lng = double.tryParse(_lng.text.trim());
    final entranceLat = double.tryParse(_entranceLat.text.trim());
    final entranceLng = double.tryParse(_entranceLng.text.trim());
    final base = widget.existing;
    final contacts = _phone.text.trim().isEmpty
        ? (base?.contacts ?? const <FacilityContact>[])
        : [
            FacilityContact(
              purpose: 'Main line',
              number: _phone.text.trim(),
              verifiedAt: DateTime.now(),
            ),
            if (base != null)
              ...base.contacts.where(
                (c) => c.purpose != 'Main line',
              ),
          ];
    Navigator.of(context).pop(
      FacilityRecord(
        id: base?.id ??
            'facility-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        commonName: _common.text.trim(),
        type: _type.text.trim(),
        ownership: _ownership.text.trim(),
        description: base?.description ?? '',
        address: _address.text.trim(),
        barangay: _barangay.text.trim(),
        latitude: lat ?? base?.latitude ?? 0,
        longitude: lng ?? base?.longitude ?? 0,
        entranceLatitude: entranceLat ?? base?.entranceLatitude,
        entranceLongitude: entranceLng ?? base?.entranceLongitude,
        entranceNote: _entranceNote.text.trim(),
        landmark: base?.landmark ?? '',
        contacts: contacts,
        hoursSummary: _hours.text.trim(),
        services: base?.services ?? const [],
        accreditations: base?.accreditations ?? const [],
        publication: base?.publication ?? PublicationState.draft,
        verifiedBy: base?.verifiedBy,
        verifiedAt: base?.verifiedAt,
        nextReviewAt: base?.nextReviewAt,
        operatorName: base?.operatorName,
        operatorPhone: base?.operatorPhone,
        operatorActive: base?.operatorActive ?? false,
        erStatus: base?.erStatus ?? ErStatus.unknown,
        erUpdatedAt: base?.erUpdatedAt,
        admission: base?.admission ?? AdmissionStatus.unknown,
        ambulance: base?.ambulance ?? AmbulanceStatus.unknown,
        operationalNote: base?.operationalNote ?? '',
        operationalUpdatedAt: base?.operationalUpdatedAt,
        operationalSource: base?.operationalSource ?? '',
        provenance: base?.provenance ?? 'Entered by CHO officer',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? 'Add facility'
                          : 'Edit facility record',
                      style: EcTheme.h3,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  _field('Official name', _name),
                  _field('Common name', _common),
                  _field('Type', _type),
                  _field('Ownership', _ownership),
                  _field('Address', _address),
                  _field('Barangay', _barangay),
                  Row(
                    children: [
                      Expanded(child: _field('Latitude', _lat)),
                      const SizedBox(width: 10),
                      Expanded(child: _field('Longitude', _lng)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _field('Entrance latitude', _entranceLat)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field('Entrance longitude', _entranceLng),
                      ),
                    ],
                  ),
                  _field('Entrance access note', _entranceNote),
                  _field('Hours summary', _hours),
                  _field('Main contact number', _phone),
                  const SizedBox(height: 6),
                  Text(
                    'Coordinates are verified before publication. A missing '
                    'entrance pin is shown to citizens as unconfirmed.',
                    style: EcTheme.tiny.copyWith(fontSize: 9.5),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  LguWebAction(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  LguWebAction(
                    label: 'Save',
                    icon: Icons.check_rounded,
                    primary: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        style: EcTheme.body.copyWith(fontSize: 12),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: EcTheme.tiny.copyWith(fontSize: 10),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
