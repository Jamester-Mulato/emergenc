import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/healthcare_data.dart';
import '../../data/repository.dart';
import '../../data/supabase_healthcare_repository.dart';
import '../../state/ec_app_state.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;

/// Assistance discovery: credible programmes, what they cover, who may qualify,
/// what to bring and where to apply. The citizen applies through the agency;
/// EmergenC never processes or tracks an application.
class CitizenAssistanceScreen extends StatefulWidget {
  const CitizenAssistanceScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CitizenAssistanceScreen> createState() =>
      _CitizenAssistanceScreenState();
}

class _CitizenAssistanceScreenState extends State<CitizenAssistanceScreen> {
  List<AssistanceProgramme> _all = const [];
  String? _error;
  String _query = '';
  String _category = 'All';
  bool _loading = true;
  bool _usingCache = false;
  bool _sample = false;
  DateTime? _lastSync;
  bool _loadedCache = false;
  int _seenDataVersion = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loadedCache) {
      _loadedCache = true;
      final cached = await healthcareRepository.programmes(preferCache: true);
      if (cached.isNotEmpty && mounted) {
        final repository = healthcareRepository;
        setState(() {
          _all = cached
              .where((p) => p.publication == PublicationState.published)
              .toList();
          _usingCache = true;
          _lastSync = repository is SupabaseHealthcareRepository
              ? repository.programmesSyncedAt
              : repository.lastSyncedAt;
          _loading = false;
        });
      }
    }
    try {
      final list = await healthcareRepository.programmes();
      if (!mounted) return;
      setState(() {
        _all = list
            .where((p) => p.publication == PublicationState.published)
            .toList();
        final repository = healthcareRepository;
        _usingCache = repository is SupabaseHealthcareRepository
            ? repository.programmesUsingCache
            : repository.usingCache;
        _sample = repository.isSampleData;
        _lastSync = repository is SupabaseHealthcareRepository
            ? repository.programmesSyncedAt
            : repository.lastSyncedAt;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  List<String> get _categories {
    final categories = <String>{'All'};
    for (final programme in _all) {
      if (programme.category.trim().isNotEmpty) {
        categories.add(programme.category.trim());
      }
    }
    return categories.toList();
  }

  List<AssistanceProgramme> _visibleProgrammes(Set<String> savedIds) {
    final q = _query.trim().toLowerCase();
    return _all.where((p) {
      final categoryOk = _category == 'All' ||
          (_category == 'Saved'
              ? savedIds.contains(p.id)
              : p.category == _category);
      final queryOk =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.agency.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.eligibility.toLowerCase().contains(q);
      return categoryOk && queryOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = EcScope.of(context);
    if (appState.dataVersion != _seenDataVersion) {
      _seenDataVersion = appState.dataVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
    final savedIds = appState.savedProgrammeIds;
    final categories = [
      ..._categories,
      if (savedIds.isNotEmpty) 'Saved',
    ];
    final visible = _visibleProgrammes(savedIds);
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 34),
              children: [
                Row(
                  children: [
                    if (!widget.embedded) ...[
                      EcIconCircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      'Assistance',
                      style: EcTheme.h3.copyWith(fontSize: 16),
                    ),
                    const Spacer(),
                    EcPill(
                      label: _sample
                          ? 'SAMPLE'
                          : _usingCache
                              ? 'OFFLINE'
                              : 'GUIDANCE',
                      color: _usingCache ? EcColors.amber800 : EcColors.blue800,
                      soft: _usingCache ? EcColors.amberSoft : EcColors.blueSoft,
                      fontSize: 10.5,
                    ),
                    const SizedBox(width: 6),
                    EcPressable(
                      onTap: _load,
                      child: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: EcColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Help with the cost of care',
                  style: EcTheme.h1.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 4),
                Text(
                  'Programmes that may help with hospital bills, medicines, '
                  'dialysis, treatment or transport. Eligibility is decided by '
                  'the agency, not by EmergenC.',
                  style: EcTheme.caption.copyWith(height: 1.45),
                ),
                if (_usingCache || _sample) ...[
                  const SizedBox(height: 10),
                  _Notice(
                    icon: _sample
                        ? Icons.science_outlined
                        : Icons.cloud_off_rounded,
                    color: _sample ? EcColors.blue800 : EcColors.amber800,
                    soft: _sample ? EcColors.blueSoft : EcColors.amberSoft,
                    body: _sample
                        ? 'Sample catalogue. These programmes are demo records, not live LGU publications.'
                        : 'Offline. Showing assistance last synced ${_syncLabel(_lastSync)}. Refresh when connected.',
                  ),
                ],
                const SizedBox(height: 14),
                _SearchField(
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in categories) ...[
                        GestureDetector(
                          onTap: () => setState(() => _category = category),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _category == category
                                  ? EcColors.emerald700
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: _category == category
                                    ? EcColors.emerald700
                                    : EcColors.border,
                              ),
                            ),
                            child: Text(
                              category,
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: _category == category
                                    ? Colors.white
                                    : EcColors.inkSoft,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  _Notice(
                    icon: Icons.cloud_off_rounded,
                    color: EcColors.red700,
                    soft: EcColors.redSoft,
                    body:
                        'The assistance catalogue is unavailable right now. '
                        '$_error',
                  )
                else if (visible.isEmpty)
                  _Notice(
                    icon: Icons.search_off_rounded,
                    color: EcColors.inkSoft,
                    soft: EcColors.surface2,
                    body: _all.isEmpty
                        ? 'No programmes are published yet.'
                        : 'No programme matches this search.',
                  )
                else
                  for (final programme in visible)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ProgrammeCard(
                        programme: programme,
                        onOpen: () => _open(context, programme),
                      ),
                    ),
                const SizedBox(height: 6),
                Text(
                  'EmergenC explains what exists and who to approach. It does '
                  'not accept applications, decide eligibility, or track a '
                  'benefit claim.',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, AssistanceProgramme programme) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProgrammeSheet(programme: programme),
    );
  }
}

class AssistanceEntryCard extends StatelessWidget {
  const AssistanceEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const CitizenAssistanceScreen(),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B3D5C), Color(0xFF0E5A73)],
          ),
          borderRadius: BorderRadius.circular(EcRadius.lg),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                size: 19,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assistance programmes',
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hospital bills, medicines, dialysis, transport',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: .78),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 17,
              color: Colors.white70,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.border),
      ),
      child: Row(
        children: [
          const SizedBox(width: 11),
          const Icon(Icons.search_rounded, size: 17, color: EcColors.muted),
          const SizedBox(width: 7),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: EcTheme.body.copyWith(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Search programme, agency or need',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgrammeCard extends StatelessWidget {
  const _ProgrammeCard({required this.programme, required this.onOpen});

  final AssistanceProgramme programme;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tone = _trustTone(programme.trust);
    return EcPressable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    programme.name,
                    style: EcTheme.smallStrong.copyWith(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 6),
                EcPill(
                  label: tone.$3,
                  color: tone.$1,
                  soft: tone.$2,
                  fontSize: 9,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${programme.agency} · ${programme.category}',
              style: EcTheme.tiny.copyWith(fontSize: 10),
            ),
            if (programme.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                programme.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.body.copyWith(fontSize: 11, height: 1.4),
              ),
            ],
            const SizedBox(height: 7),
            Row(
              children: [
                Icon(
                  programme.isStale
                      ? Icons.schedule_rounded
                      : Icons.verified_outlined,
                  size: 11,
                  color: programme.isStale
                      ? EcColors.amber800
                      : EcColors.emerald700,
                ),
                const SizedBox(width: 4),
                Text(
                  programme.isStale
                      ? 'Check the agency before relying on this'
                      : 'Checked ${_ago(programme.lastCheckedAt)}',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9.5,
                    color: programme.isStale
                        ? EcColors.amber800
                        : EcColors.emerald700,
                  ),
                ),
                const Spacer(),
                Text(
                  'Details',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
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
          ],
        ),
      ),
    );
  }
}

class _ProgrammeSheet extends StatelessWidget {
  const _ProgrammeSheet({required this.programme});
  final AssistanceProgramme programme;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    final saved = state.savedProgrammeIds.contains(programme.id);
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      programme.name,
                      style: EcTheme.h3.copyWith(fontSize: 18),
                    ),
                  ),
                  EcPressable(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: EcColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${programme.agency} · ${programme.category}',
                style: EcTheme.caption,
              ),
              const SizedBox(height: 10),
              _block('What it covers', programme.benefit.isEmpty
                  ? programme.description
                  : programme.benefit),
              _block('Who may qualify', programme.eligibility),
              _block(
                'Requirements',
                programme.requirements.isEmpty
                    ? 'Not listed yet. Ask the agency what to bring.'
                    : programme.requirements.map((r) => '• $r').join('\n'),
              ),
              _block('Coverage', programme.coverage),
              _block('Where to apply', programme.applicationAt),
              _block('Official contact', programme.contact),
              _block(
                'Application deadline',
                programme.applicationDeadline == null
                    ? 'Not published'
                    : _dateLabel(programme.applicationDeadline!),
              ),
              if (programme.lastVerifiedAt != null)
                _block(
                  'Last verified',
                  _dateLabel(programme.lastVerifiedAt!),
                ),
              if (programme.sources.isNotEmpty) ...[
                Text(
                  'OFFICIAL SOURCES',
                  style: EcTheme.eyebrow.copyWith(fontSize: 8),
                ),
                const SizedBox(height: 3),
                for (final source in programme.sources)
                  InkWell(
                    onTap: () => _openSource(context, source.url),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.open_in_new_rounded,
                            size: 13,
                            color: EcColors.emerald700,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${source.title} · ${source.url}',
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10,
                                color: EcColors.emerald700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: EcColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Apply through the agency using its own process. EmergenC does '
                  'not submit the application and cannot see its status. A '
                  'published programme does not guarantee approval. '
                  '${programme.isStale ? 'This record is old; confirm details with the agency first.' : ''}',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5, height: 1.45),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: EcSheenButton(
                      label: saved ? 'Saved' : 'Save programme',
                      icon: saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tone: EcButtonTone.ghost,
                      height: 44,
                      onPressed: () {
                        state.toggleProgrammeSaved(programme.id);
                        Navigator.pop(context);
                        ecSnack(
                          context,
                          saved
                              ? 'Removed from saved programmes.'
                              : 'Programme saved.',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: EcSheenButton(
                      label: 'Call agency',
                      icon: Icons.call_rounded,
                      height: 44,
                      onPressed: programme.contact.isEmpty
                          ? null
                          : () async {
                              final uri = Uri(
                                scheme: 'tel',
                                path: programme.contact,
                              );
                              final opened = await launchUrl(uri);
                              if (!opened && context.mounted) {
                                ecSnack(
                                  context,
                                  'Could not open the phone dialer.',
                                );
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSource(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ecSnack(context, 'Could not open the official source.');
    }
  }

  Widget _block(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: EcTheme.eyebrow.copyWith(fontSize: 8)),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? 'Not listed yet — ask the agency.' : value,
            style: EcTheme.body.copyWith(fontSize: 11.5, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.color,
    required this.soft,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              body,
              style: EcTheme.tiny.copyWith(fontSize: 10, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

(Color, Color, String) _trustTone(TrustState trust) => switch (trust) {
  TrustState.lguVerified => (
    EcColors.emerald700,
    EcColors.mint,
    'LGU verified',
  ),
  TrustState.sourceVerified => (
    EcColors.blue800,
    EcColors.blueSoft,
    'Source verified',
  ),
  TrustState.discovered => (EcColors.amber800, EcColors.amberSoft, 'Discovered'),
  TrustState.stale => (EcColors.red700, EcColors.redSoft, 'May be outdated'),
  TrustState.archived => (EcColors.muted, EcColors.surface2, 'Archived'),
};

String _ago(DateTime? value) {
  if (value == null) return 'at an unknown date';
  final diff = DateTime.now().difference(value);
  if (diff.inDays < 1) return 'today';
  if (diff.inDays == 1) return 'yesterday';
  if (diff.inDays < 30) return '${diff.inDays} days ago';
  final months = (diff.inDays / 30).floor();
  return '$months month${months == 1 ? '' : 's'} ago';
}

String _dateLabel(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

String _syncLabel(DateTime? value) {
  if (value == null) return 'an unknown date';
  final local = value.toLocal();
  final now = DateTime.now();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return 'today $hour:$minute';
  }
  return _dateLabel(local);
}
