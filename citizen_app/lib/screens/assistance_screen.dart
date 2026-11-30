import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_icons.dart';
import '../design/ec_motion.dart';
import '../design/ec_tokens.dart';

class AssistanceScreen extends StatefulWidget {
  const AssistanceScreen({super.key, required this.onOpenProgramme});

  final ValueChanged<Programme> onOpenProgramme;

  @override
  State<AssistanceScreen> createState() => _AssistanceScreenState();
}

class _AssistanceScreenState extends State<AssistanceScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Programme> get _visible {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return CareData.publicProgrammes;
    return CareData.publicProgrammes.where((programme) {
      return '${programme.name} ${programme.agency} ${programme.category}'
          .toLowerCase()
          .contains(q);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final list = _visible;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 126),
      child: EcReveal(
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
                      Text(CareData.city.toUpperCase(), style: EcTheme.eyebrow),
                      const SizedBox(height: 4),
                      Text('Assistance', style: EcTheme.display),
                      const SizedBox(height: 4),
                      Text(
                        'Official programmes, with the source attached.',
                        style: EcTheme.small,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: EcColors.emeraldSoft,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.volunteer_activism_rounded,
                    size: 18,
                    color: EcColors.emerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: EcColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: EcColors.line),
                boxShadow: EcShadows.soft,
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, size: 18, color: EcColors.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (value) => setState(() => _query = value),
                      style: EcTheme.body.copyWith(fontSize: 11),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Search programme or agency…',
                        hintStyle: EcTheme.small.copyWith(color: const Color(0xFF8A9C91)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _AssistChip(label: 'All', active: true),
                  SizedBox(width: 6),
                  _AssistChip(label: 'Medical bills'),
                  SizedBox(width: 6),
                  _AssistChip(label: 'Financial aid'),
                  SizedBox(width: 6),
                  _AssistChip(label: 'Dialysis'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            EcSectionHeader(title: '${list.length} published programmes'),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey(_query),
                children: [
                  for (final programme in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ProgrammeCard(
                        programme: programme,
                        onTap: () => widget.onOpenProgramme(programme),
                      ),
                    ),
                  if (list.isEmpty)
                    EcCard(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'No published programme matches that search.',
                        style: EcTheme.small,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _DisclaimerCard(),
          ],
        ),
      ),
    );
  }
}

class _AssistChip extends StatelessWidget {
  const _AssistChip({required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: active ? EcColors.forest : const Color(0xB3FFFFFF),
        borderRadius: BorderRadius.circular(EcRadius.pill),
        border: Border.all(color: active ? EcColors.forest : EcColors.line),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: EcTheme.smallStrong.copyWith(
          fontSize: 8.5,
          color: active ? const Color(0xFFEAF6EE) : EcColors.ink2,
        ),
      ),
    );
  }
}

class _ProgrammeCard extends StatelessWidget {
  const _ProgrammeCard({required this.programme, required this.onTap});

  final Programme programme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          EcIconBubble(
            icon: ecProgrammeIcon(programme.category),
            tone: programme.categoryTone,
            size: 38,
            iconSize: 18,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  programme.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.h3.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  '${programme.agency} · ${programme.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.small.copyWith(fontSize: 8.5),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    EcPill(
                      label: programme.deadlineLabel,
                      tone: programme.deadline == null ? EcTone.gray : EcTone.amber,
                      icon: Icons.event_rounded,
                    ),
                    EcPill(
                      label: programme.verification == 'Verified' ? 'Verified' : programme.verification,
                      tone: programme.verification == 'Verified' ? EcTone.lime : EcTone.amber,
                      icon: programme.verification == 'Verified' ? Icons.verified_rounded : Icons.pending_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFFA7B7AD)),
        ],
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.amberSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 14, color: EcColors.amber),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'A published programme is not an approval. Eligibility and '
              'amounts are assessed by the issuing agency.',
              style: EcTheme.small.copyWith(fontSize: 8, color: EcColors.amber),
            ),
          ),
        ],
      ),
    );
  }
}

