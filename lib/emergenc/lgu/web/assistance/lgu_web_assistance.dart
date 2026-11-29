import 'package:flutter/material.dart';

import '../../../data/healthcare_data.dart';
import '../../../data/repository.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_widgets.dart' show ecSnack;
import '../lgu_web_kit.dart';

/// The City Health Office assistance workspace: published programmes,
/// discovered candidates waiting for review, and the health of the sources the
/// discovery pipeline reads.
class LguWebAssistanceScreen extends StatefulWidget {
  const LguWebAssistanceScreen({super.key});

  @override
  State<LguWebAssistanceScreen> createState() => _LguWebAssistanceScreenState();
}

class _LguWebAssistanceScreenState extends State<LguWebAssistanceScreen> {
  static const _tabs = ['Published', 'Candidates', 'Sources'];

  final _repo = sampleHealthcareRepository;
  String? _error;
  List<AssistanceProgramme> _programmes = const [];
  List<AssistanceSource> _sources = const [];
  int _tab = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final programmes = await _repo.programmes();
      final sources = await _repo.assistanceSources();
      if (!mounted) return;
      setState(() {
        _programmes = programmes;
        _sources = sources;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _programmes = const [];
        _sources = const [];
        _error = '$error';
      });
    }
  }

  List<AssistanceProgramme> get _visible {
    final q = _query.trim().toLowerCase();
    return _programmes.where((p) {
      final matches = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.agency.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      if (!matches) return false;
      return switch (_tab) {
        0 => p.publication == PublicationState.published,
        1 => p.publication != PublicationState.published,
        _ => true,
      };
    }).toList();
  }

  Future<bool> _update(AssistanceProgramme programme) async {
    try {
      await _repo.saveProgramme(programme);
      await _load();
      return true;
    } catch (error) {
      if (mounted) ecSnack(context, '$error');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final published = _programmes
        .where((p) => p.publication == PublicationState.published)
        .length;
    final candidates = _programmes
        .where((p) => p.publication != PublicationState.published)
        .length;
    final stale = _programmes.where((p) => p.isStale).length;
    final conflicts = _programmes.where((p) => p.conflict.isNotEmpty).length;
    final failing = _sources
        .where((s) => s.health == SourceHealth.failing)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        LguWebSectionTitle(
          eyebrow: 'LGU · verifier',
          title: 'Assistance',
          subtitle:
              'Credible medical and financial programmes, their sources, and '
              'what the discovery pipeline found since the last review.',
          trailing: LguWebAction(
            label: 'Review next candidate',
            icon: Icons.arrow_forward_rounded,
            primary: true,
            onPressed: () {
              setState(() => _tab = 1);
            },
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
              caption: 'Live in the citizen app',
            ),
            LguWebStat(
              value: '$candidates',
              label: 'Awaiting review',
              icon: Icons.rule_rounded,
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
              caption: 'Discovered but unpublished',
            ),
            LguWebStat(
              value: '$stale',
              label: 'Stale',
              icon: Icons.schedule_rounded,
              color: EcColors.red700,
              soft: EcColors.redSoft,
              caption: 'Not checked in 180 days',
            ),
            LguWebStat(
              value: '$conflicts',
              label: 'Conflicts',
              icon: Icons.compare_arrows_rounded,
              color: EcColors.violet,
              soft: EcColors.violetSoft,
              caption: 'Sources disagree',
            ),
            LguWebStat(
              value: '$failing',
              label: 'Failing sources',
              icon: Icons.cloud_off_rounded,
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
              caption: 'Extractor needs attention',
            ),
          ],
        ),
        const SizedBox(height: 16),
        LguWebSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                        soft: _tab == i
                            ? EcColors.emerald700
                            : EcColors.surface2,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_tab != 2)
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
                      const Icon(
                        Icons.search_rounded,
                        size: 16,
                        color: EcColors.muted,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: TextField(
                          onChanged: (value) => setState(() => _query = value),
                          style: EcTheme.body.copyWith(fontSize: 11.5),
                          decoration: const InputDecoration(
                            hintText: 'Search programme, agency or category',
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              if (_tab == 2)
                _SourceTable(sources: _sources)
              else if (_visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      _tab == 0
                          ? 'No published programmes yet.'
                          : 'No candidates waiting for review.',
                      style: EcTheme.caption,
                    ),
                  ),
                )
              else
                for (final programme in _visible)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ProgrammeRow(
                      programme: programme,
                      onOpen: () => _openProgramme(programme),
                      onPublish: () => _publish(programme),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _publish(AssistanceProgramme programme) async {
    // Verification changes trust and publication. It does not invent a source
    // check date and does not silently clear a known conflict.
    final verified = programme.copyWith(
      publication: PublicationState.published,
      trust: TrustState.lguVerified,
    );
    final ok = await _update(verified);
    if (ok && mounted) {
      ecSnack(
        context,
        programme.conflict.isEmpty
            ? 'Published as LGU verified.'
            : 'Published with the conflict still flagged for follow-up.',
      );
    }
  }

  void _openProgramme(AssistanceProgramme programme) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 700),
          child: _ProgrammeDetail(
            programme: programme,
            onPublish: () async {
              await _publish(programme);
              if (context.mounted) Navigator.of(context).pop();
            },
            onArchive: () async {
              await _update(
                programme.copyWith(publication: PublicationState.archived),
              );
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }
}

class _ProgrammeRow extends StatelessWidget {
  const _ProgrammeRow({
    required this.programme,
    required this.onOpen,
    required this.onPublish,
  });

  final AssistanceProgramme programme;
  final VoidCallback onOpen;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final stale = programme.isStale;
    return EcPressable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EcColors.hairline),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: EcColors.mint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                size: 17,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${programme.agency} · ${programme.category} · '
                    '${programme.coverage}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 9.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            LguWebChip(
              label: programme.trust.label,
              color: _trustTone(programme.trust).$1,
              soft: _trustTone(programme.trust).$2,
              fontSize: 8,
            ),
            const SizedBox(width: 6),
            LguWebChip(
              label: stale
                  ? 'Checked ${_ago(programme.lastCheckedAt)}'
                  : _ago(programme.lastCheckedAt),
              color: stale ? EcColors.red700 : EcColors.muted,
              soft: stale ? EcColors.redSoft : EcColors.surface2,
              fontSize: 8,
            ),
            if (programme.conflict.isNotEmpty) ...[
              const SizedBox(width: 6),
              const Tooltip(
                message: 'Sources disagree',
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 14,
                  color: EcColors.amber800,
                ),
              ),
            ],
            if (programme.publication != PublicationState.published) ...[
              const SizedBox(width: 8),
              LguWebAction(
                label: 'Publish',
                primary: true,
                onPressed: onPublish,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgrammeDetail extends StatelessWidget {
  const _ProgrammeDetail({
    required this.programme,
    required this.onPublish,
    required this.onArchive,
  });

  final AssistanceProgramme programme;
  final Future<void> Function() onPublish;
  final Future<void> Function() onArchive;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(programme.name, style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      '${programme.agency} · ${programme.category}',
                      style: EcTheme.caption,
                    ),
                  ],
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
              Row(
                children: [
                  LguWebChip(
                    label: programme.trust.label,
                    color: _trustTone(programme.trust).$1,
                    soft: _trustTone(programme.trust).$2,
                  ),
                  const SizedBox(width: 6),
                  LguWebChip(
                    label: programme.publication.label,
                    color: EcColors.blue800,
                    soft: EcColors.blueSoft,
                  ),
                  const SizedBox(width: 6),
                  LguWebChip(
                    label: 'Checked ${_ago(programme.lastCheckedAt)}',
                    color: programme.isStale
                        ? EcColors.red700
                        : EcColors.muted,
                    soft: programme.isStale
                        ? EcColors.redSoft
                        : EcColors.surface2,
                  ),
                ],
              ),
              if (programme.conflict.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: EcColors.amberSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: EcColors.amber800,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          programme.conflict,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10,
                            color: EcColors.amber800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _block('Description', programme.description),
              _block('Benefit', programme.benefit),
              _block('Eligibility', programme.eligibility),
              _block(
                'Requirements',
                programme.requirements.isEmpty
                    ? 'Not captured yet.'
                    : programme.requirements
                        .map((item) => '• $item')
                        .join('\n'),
              ),
              _block('Coverage', programme.coverage),
              _block('Where to apply', programme.applicationAt),
              _block('Official contact', programme.contact),
              _block('Official source', programme.sourceUrl),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: EcColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'EmergenC explains the programme and who to approach. The '
                  'citizen applies through the responsible agency; EmergenC '
                  'does not process or track applications.',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              LguWebAction(label: 'Archive', danger: true, onPressed: onArchive),
              const SizedBox(width: 8),
              LguWebAction(
                label: 'Verify & publish as LGU',
                icon: Icons.verified_rounded,
                primary: true,
                onPressed: onPublish,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _block(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: EcTheme.eyebrow.copyWith(fontSize: 8)),
          const SizedBox(height: 3),
          Text(
            value.isEmpty ? '—' : value,
            style: EcTheme.body.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _SourceTable extends StatelessWidget {
  const _SourceTable({required this.sources});

  final List<AssistanceSource> sources;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: EcColors.surface2,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'The discovery pipeline reads only permitted public sources. A '
            'discovered item is never labelled LGU verified until an officer '
            'reviews it.',
            style: EcTheme.tiny.copyWith(fontSize: 9.5),
          ),
        ),
        const SizedBox(height: 10),
        for (final source in sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EcColors.hairline),
              ),
              child: Row(
                children: [
                  Icon(
                    switch (source.health) {
                      SourceHealth.ok => Icons.check_circle_rounded,
                      SourceHealth.delayed => Icons.schedule_rounded,
                      SourceHealth.failing => Icons.error_rounded,
                      SourceHealth.disabled => Icons.block_rounded,
                    },
                    size: 16,
                    color: switch (source.health) {
                      SourceHealth.ok => EcColors.emerald700,
                      SourceHealth.delayed => EcColors.amber800,
                      SourceHealth.failing => EcColors.red700,
                      SourceHealth.disabled => EcColors.muted,
                    },
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          source.name,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                        Text(
                          '${source.type} · ${source.cadence} · '
                          'last success ${_ago(source.lastSuccessAt)}'
                          '${source.note.isEmpty ? '' : ' · ${source.note}'}',
                          maxLines: 2,
                          style: EcTheme.tiny.copyWith(fontSize: 9.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  LguWebChip(
                    label: source.health.label,
                    color: source.health == SourceHealth.ok
                        ? EcColors.emerald700
                        : source.health == SourceHealth.failing
                        ? EcColors.red700
                        : EcColors.amber800,
                    soft: source.health == SourceHealth.ok
                        ? EcColors.mint
                        : source.health == SourceHealth.failing
                        ? EcColors.redSoft
                        : EcColors.amberSoft,
                    fontSize: 8,
                  ),
                  const SizedBox(width: 6),
                  LguWebAction(
                    label: 'Run now',
                    onPressed: () => ecSnack(
                      context,
                      'Discovery run queued (sample).',
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

(Color, Color) _trustTone(TrustState trust) => switch (trust) {
  TrustState.lguVerified => (EcColors.emerald700, EcColors.mint),
  TrustState.sourceVerified => (EcColors.blue800, EcColors.blueSoft),
  TrustState.discovered => (EcColors.amber800, EcColors.amberSoft),
  TrustState.stale => (EcColors.red700, EcColors.redSoft),
  TrustState.archived => (EcColors.muted, EcColors.surface2),
};

String _ago(DateTime? value) {
  if (value == null) return 'never';
  final diff = DateTime.now().difference(value);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
