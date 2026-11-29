import 'package:flutter/material.dart';

import '../../../data/healthcare_data.dart';
import '../../../data/repository.dart';
import '../../../state/ec_app_state.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';

/// One authorized operator per facility. It can change only its own facility's
/// operational facts; identity, location, services, accreditation and
/// verification stay with the City Health Office.
class LguOperatorScreen extends StatefulWidget {
  const LguOperatorScreen({super.key});

  @override
  State<LguOperatorScreen> createState() => _LguOperatorScreenState();
}

class _LguOperatorScreenState extends State<LguOperatorScreen> {
  final _repo = sampleHealthcareRepository;
  FacilityRecord? _facility;
  int _tab = 0;
  bool _missing = false;
  ErStatus _er = ErStatus.unknown;
  AdmissionStatus _admission = AdmissionStatus.unknown;
  AmbulanceStatus _ambulance = AmbulanceStatus.unknown;
  final _note = TextEditingController();

  static const _tabs = ['Status', 'Hours & exceptions', 'History', 'Account'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = EcScope.of(context);
    final list = await _repo.facilities();
    final id = state.operatorFacilityId;
    FacilityRecord? facility;
    for (final item in list) {
      if (item.id == id) {
        facility = item;
        break;
      }
    }
    if (!mounted) return;
    if (facility == null) {
      setState(() => _missing = true);
      return;
    }
    setState(() {
      _missing = false;
      _facility = facility;
      _er = facility!.erStatus;
      _admission = facility.admission;
      _ambulance = facility.ambulance;
      _note.text = facility.operationalNote;
    });
  }

  Future<void> _publishStatus() async {
    final facility = _facility;
    if (facility == null) return;
    final updated = facility.copyWith(
      erStatus: _er,
      admission: _admission,
      ambulance: _ambulance,
      operationalNote: _note.text.trim(),
      operationalUpdatedAt: DateTime.now(),
      operationalSource: 'Facility operator — ${facility.operatorName ?? 'you'}',
    );
    try {
      await _repo.saveFacility(updated);
      if (mounted) {
        setState(() => _facility = updated);
        ecSnack(context, 'Operational status published.');
      }
    } catch (error) {
      if (mounted) ecSnack(context, '$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final facility = _facility;
    if (_missing) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 30,
                color: EcColors.muted,
              ),
              const SizedBox(height: 10),
              Text(
                'This account is not linked to an active facility. Ask the City '
                'Health Office to assign or restore access.',
                textAlign: TextAlign.center,
                style: EcTheme.small,
              ),
            ],
          ),
        ),
      );
    }
    if (facility == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        LguWebSectionTitle(
          eyebrow: 'Facility operator',
          title: facility.name,
          subtitle:
              'You can update this facility only. Identity, location, services '
              'and verification are owned by the City Health Office.',
          trailing: LguWebChip(
            label: 'Operator · one facility',
            color: EcColors.emerald700,
            soft: EcColors.mint,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (var i = 0; i < _tabs.length; i++)
              GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: LguWebChip(
                  label: _tabs[i],
                  color: _tab == i ? Colors.white : EcColors.inkSoft,
                  soft: _tab == i ? EcColors.emerald700 : EcColors.surface2,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_tab == 0) _statusTab(facility),
        if (_tab == 1) _hoursTab(facility),
        if (_tab == 2) _historyTab(facility),
        if (_tab == 3) _accountTab(context, facility),
      ],
    );
  }

  Widget _statusTab(FacilityRecord facility) {
    final fresh = facility.operationalIsFresh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LguWebSurface(
          padding: const EdgeInsets.all(16),
          header: Row(
            children: [
              Expanded(
                child: Text(
                  'Emergency room status',
                  style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                ),
              ),
              LguWebChip(
                label: fresh ? 'Updated just now' : 'Last update is stale',
                color: fresh ? EcColors.emerald700 : EcColors.amber800,
                soft: fresh ? EcColors.mint : EcColors.amberSoft,
                fontSize: 9,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final value in ErStatus.values)
                    GestureDetector(
                      onTap: () => setState(() => _er = value),
                      child: LguWebChip(
                        label: value.label,
                        color: _er == value ? Colors.white : EcColors.inkSoft,
                        soft: _er == value
                            ? EcColors.emerald700
                            : EcColors.surface2,
                        fontSize: 10.5,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Admissions', style: EcTheme.smallStrong.copyWith(fontSize: 11)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 7,
                children: [
                  for (final value in AdmissionStatus.values)
                    GestureDetector(
                      onTap: () => setState(() => _admission = value),
                      child: LguWebChip(
                        label: value.label,
                        color: _admission == value
                            ? Colors.white
                            : EcColors.inkSoft,
                        soft: _admission == value
                            ? EcColors.blue800
                            : EcColors.surface2,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Ambulance', style: EcTheme.smallStrong.copyWith(fontSize: 11)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 7,
                children: [
                  for (final value in AmbulanceStatus.values)
                    GestureDetector(
                      onTap: () => setState(() => _ambulance = value),
                      child: LguWebChip(
                        label: value.label,
                        color: _ambulance == value
                            ? Colors.white
                            : EcColors.inkSoft,
                        soft: _ambulance == value
                            ? EcColors.emerald700
                            : EcColors.surface2,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Availability of your own facility ambulance. This is not a '
                'dispatch system.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _note,
                maxLines: 3,
                style: EcTheme.body.copyWith(fontSize: 11.5),
                decoration: InputDecoration(
                  labelText: 'Public operational note',
                  helperText:
                      'Short, citizen-facing, no patient information. Example: '
                      '"Dialysis at capacity today."',
                  helperMaxLines: 2,
                  labelStyle: EcTheme.tiny.copyWith(fontSize: 10),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      facility.operationalSource.isEmpty
                          ? 'Not reported yet.'
                          : 'Last reported by ${facility.operationalSource}.',
                      style: EcTheme.tiny.copyWith(fontSize: 9.5),
                    ),
                  ),
                  LguWebAction(
                    label: 'Publish status',
                    icon: Icons.publish_rounded,
                    primary: true,
                    onPressed: _publishStatus,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LguWebSurface(
          padding: const EdgeInsets.all(15),
          header: Text(
            'What citizens see',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LguWebChip(
                label: 'ER · ${_er.label}',
                color: EcColors.emerald700,
                soft: EcColors.mint,
              ),
              const SizedBox(height: 6),
              Text(
                'If this update is more than 60 minutes old, the citizen app '
                'shows "not confirmed — call the facility" instead of the value.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
              const SizedBox(height: 6),
              Text(
                'ER status never hides the facility or its navigation route.',
                style: EcTheme.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hoursTab(FacilityRecord facility) {
    return LguWebSurface(
      padding: const EdgeInsets.all(15),
      header: Row(
        children: [
          Expanded(
            child: Text(
              'Temporary exceptions',
              style: EcTheme.smallStrong.copyWith(fontSize: 12),
            ),
          ),
          LguWebAction(
            label: 'Add exception',
            icon: Icons.add_rounded,
            onPressed: () => ecSnack(
              context,
              'Exception form opened (sample).',
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Regular hours: ${facility.hoursSummary}',
              style: EcTheme.body.copyWith(fontSize: 11)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_busy_rounded, size: 16, color: EcColors.amber800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No exceptions recorded. Add a closure, holiday schedule or '
                    'service disruption with a start and end time.',
                    style: EcTheme.tiny.copyWith(fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Temporary exceptions do not change the LGU-verified regular hours. '
            'They expire automatically at the end time.',
            style: EcTheme.tiny.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Widget _historyTab(FacilityRecord facility) {
    return LguWebSurface(
      padding: const EdgeInsets.all(15),
      header: Text(
        'Status history',
        style: EcTheme.smallStrong.copyWith(fontSize: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _historyRow(
            'ER · ${facility.erStatus.label}',
            facility.operationalUpdatedAt,
            facility.operationalSource,
          ),
          _historyRow(
            'Record verified by ${facility.verifiedBy ?? '—'}',
            facility.verifiedAt,
            'City Health Office',
          ),
          _historyRow(
            'Record published',
            facility.verifiedAt,
            'City Health Office',
          ),
          const SizedBox(height: 6),
          Text(
            'Every update keeps its source and timestamp. Old values are never '
            'shown to citizens as current.',
            style: EcTheme.tiny.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Widget _historyRow(String label, DateTime? at, String source) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, size: 5, color: EcColors.emerald500),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: EcTheme.small.copyWith(fontSize: 11)),
          ),
          Text(
            '${at == null ? '—' : _date(at)} · $source',
            style: EcTheme.tiny.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Widget _accountTab(BuildContext context, FacilityRecord facility) {
    final state = EcScope.of(context);
    return LguWebSurface(
      padding: const EdgeInsets.all(15),
      header: Text(
        'Operator account',
        style: EcTheme.smallStrong.copyWith(fontSize: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _kv('Name', facility.operatorName ?? '—'),
          _kv('Mobile', facility.operatorPhone ?? '—'),
          _kv('Facility scope', facility.name),
          _kv('Can update', 'ER status, admissions, ambulance, hours, note'),
          _kv(
            'Cannot update',
            'Identity, ownership, location, services, accreditation, publication',
          ),
          const SizedBox(height: 10),
          LguWebAction(
            label: 'Sign out',
            icon: Icons.logout_rounded,
            danger: true,
            onPressed: state.signOutLgu,
          ),
        ],
      ),
    );
  }

  Widget _kv(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(key, style: EcTheme.tiny.copyWith(fontSize: 10)),
          ),
          Expanded(
            child: Text(value, style: EcTheme.body.copyWith(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')} '
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';
