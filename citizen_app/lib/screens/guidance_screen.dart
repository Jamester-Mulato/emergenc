import 'package:flutter/material.dart';

import '../core/ec_emergency.dart';
import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_tokens.dart';

class GuidanceScreen extends StatelessWidget {
  const GuidanceScreen({super.key, required this.guidance});

  final Guidance guidance;

  @override
  Widget build(BuildContext context) {
    final cpr = CareData.cpr;
    final isCpr = guidance.isCpr;
    final sections = isCpr
        ? cpr.sections
        : const [
            CprSection(
              letter: 'A',
              title: 'Recognize the emergency',
              body: 'Look for the signs described by the City Health Office and '
                  'call 911 if the person is in danger.',
            ),
            CprSection(
              letter: 'B',
              title: 'What to do',
              body: 'Keep the person safe, stay with them, and follow the '
                  'dispatcher’s instructions.',
            ),
            CprSection(
              letter: 'C',
              title: 'What NOT to do',
              body: 'Do not give food or drink to an unresponsive person. Do not '
                  'move them unless they are in immediate danger.',
            ),
            CprSection(
              letter: 'D',
              title: 'What to tell emergency responders',
              body: 'Your exact location, landmark, floor or room, and what you observe.',
            ),
            CprSection(
              letter: 'E',
              title: 'Visual demonstration',
              body: 'No approved visual is published yet. This is a text cue, '
                  'not a demonstration.',
            ),
            CprSection(
              letter: 'F',
              title: 'Emergency call shortcut',
              body: 'Call 911 now. EmergenC does not dispatch or track.',
            ),
          ];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                EcRoundButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(),
                  semanticLabel: 'Back to SOS',
                ),
                const Spacer(),
                Text(isCpr ? 'CPR GUIDANCE' : 'FIRST AID', style: EcTheme.eyebrow),
                const Spacer(),
                EcRoundButton(
                  icon: Icons.call_rounded,
                  onTap: () => confirmAndCall911(context),
                  semanticLabel: 'Call 911',
                ),
              ],
            ),
            const SizedBox(height: 14),
            EcPill(
              label: '${isCpr ? cpr.review : 'REVIEWED'} · ${isCpr ? cpr.version : '1.0'}',
              tone: EcTone.green,
              icon: Icons.verified_rounded,
            ),
            const SizedBox(height: 7),
            Text(isCpr ? cpr.title : guidance.title, style: EcTheme.title),
            const SizedBox(height: 4),
            Text(
              isCpr
                  ? 'Adult, child, infant, and AED. Call 911 first.'
                  : '${guidance.sub}. Call 911 first.',
              style: EcTheme.small.copyWith(fontSize: 8.5),
            ),
            if (isCpr) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final age in cpr.ages)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 5),
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: EcColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(age.name, style: EcTheme.smallStrong.copyWith(fontSize: 8)),
                            const SizedBox(height: 2),
                            Text(age.detail, style: EcTheme.small.copyWith(fontSize: 6.8, height: 1.3)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            for (final section in sections)
              _GuidanceSection(section: section),
            if (isCpr) ...[
              const SizedBox(height: 10),
              _CprBranch(title: 'Adult CPR', steps: cpr.adult),
              _CprBranch(title: 'Child CPR', steps: cpr.child),
              _CprBranch(title: 'Infant CPR', steps: cpr.infant),
              _CprBranch(title: 'Untrained rescuer (hands-only)', steps: cpr.untrained, danger: true),
              _CprBranch(title: 'Trained rescuer (30:2)', steps: cpr.trained),
            ],
            const SizedBox(height: 12),
            EcPrimaryButton(
              label: 'Call 911 now',
              icon: Icons.call_rounded,
              tone: EcTone.red,
              onTap: () => confirmAndCall911(context),
            ),
            const SizedBox(height: 10),
            EcCard(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sources', style: EcTheme.h3.copyWith(fontSize: 11)),
                  const SizedBox(height: 6),
                  const _SourceRow(label: 'Philippine Red Cross', detail: 'First aid guidance · retrieved 2026-11-30'),
                  const _SourceRow(label: 'DOH Philippines', detail: 'Emergency care guidance · retrieved 2026-11-30'),
                  const _SourceRow(label: 'ILCOR / American Red Cross', detail: 'CPR and AED guidance · retrieved 2026-11-30'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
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
                      'Reviewed by the City Health Officer. This is not a '
                      'substitute for practical training.',
                      style: EcTheme.small.copyWith(fontSize: 8, color: EcColors.amber),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidanceSection extends StatelessWidget {
  const _GuidanceSection({required this.section});

  final CprSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: EcColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: EcColors.forest,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              section.letter,
              style: EcTheme.smallStrong.copyWith(
                fontSize: 9,
                color: EcColors.lime,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${section.letter}. ${section.title}',
                  style: EcTheme.h3.copyWith(fontSize: 10.5),
                ),
                const SizedBox(height: 3),
                Text(
                  section.body,
                  style: EcTheme.body.copyWith(fontSize: 8.5, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CprBranch extends StatelessWidget {
  const _CprBranch({required this.title, required this.steps, this.danger = false});

  final String title;
  final List<String> steps;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: danger ? EcColors.amberSoft : EcColors.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: EcTheme.smallStrong.copyWith(
              fontSize: 9,
              color: danger ? EcColors.amber : EcColors.ink2,
            ),
          ),
          const SizedBox(height: 4),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(top: 5, right: 5),
                    decoration: BoxDecoration(
                      color: danger ? EcColors.amber : EcColors.emerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      step,
                      style: EcTheme.small.copyWith(
                        fontSize: 8,
                        height: 1.4,
                        color: danger ? EcColors.amber : EcColors.ink2,
                      ),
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

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.label, required this.detail});

  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.link_rounded, size: 14, color: EcColors.emerald),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: EcTheme.smallStrong.copyWith(fontSize: 8.5)),
                Text(detail, style: EcTheme.small.copyWith(fontSize: 7.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

