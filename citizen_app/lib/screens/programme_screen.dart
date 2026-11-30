// ignore_for_file: use_null_aware_elements
import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_tokens.dart';

class ProgrammeScreen extends StatelessWidget {
  const ProgrammeScreen({super.key, required this.programme});

  final Programme programme;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, top + 8, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                EcRoundButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(),
                  semanticLabel: 'Back',
                ),
                const Spacer(),
                Text('ASSISTANCE DETAIL', style: EcTheme.eyebrow),
                const Spacer(),
                EcRoundButton(
                  icon: Icons.ios_share_rounded,
                  onTap: () {},
                  semanticLabel: 'Share',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(programme.agency.toUpperCase(), style: EcTheme.eyebrow),
            const SizedBox(height: 5),
            Text(programme.name, style: EcTheme.title),
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                EcPill(label: programme.category, tone: programme.categoryTone, icon: Icons.sell_rounded),
                EcPill(
                  label: programme.verification == 'Verified' ? 'Verified' : programme.verification,
                  tone: programme.verification == 'Verified' ? EcTone.lime : EcTone.amber,
                  icon: Icons.verified_rounded,
                ),
                EcPill(
                  label: programme.deadlineLabel,
                  tone: programme.deadline == null ? EcTone.gray : EcTone.amber,
                  icon: Icons.event_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Info(title: 'Benefit', body: programme.benefit),
            _Info(title: 'Who can apply', body: programme.eligibility),
            _Info(
              title: 'Requirements',
              child: Column(
                children: [
                  for (final requirement in programme.requirements)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              requirement,
                              style: EcTheme.smallStrong.copyWith(fontSize: 9),
                            ),
                          ),
                          const Icon(Icons.check_circle_rounded, size: 15, color: EcColors.muted),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            _Info(
              title: 'Coverage',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(programme.coverage, style: EcTheme.small.copyWith(fontSize: 8.5)),
                  const SizedBox(height: 6),
                  _row('Application', programme.contact),
                  _row('Last verified', programme.verified),
                ],
              ),
            ),
            _Info(
              title: 'Official source',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.link_rounded, size: 15, color: EcColors.emerald),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(programme.source, style: EcTheme.smallStrong.copyWith(fontSize: 9)),
                        Text(
                          '${programme.sourceUrl} · retrieved ${programme.verified}',
                          style: EcTheme.small.copyWith(fontSize: 7.5),
                        ),
                      ],
                    ),
                  ),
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
                      programme.nonApprovalNote,
                      style: EcTheme.small.copyWith(fontSize: 8, color: EcColors.amber),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            EcPrimaryButton(
              label: 'Open official source',
              icon: Icons.open_in_new_rounded,
              tone: EcTone.forest,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('The official source would open in your browser.', style: EcTheme.small.copyWith(color: Colors.white)),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: EcColors.forest,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: EcTheme.small.copyWith(fontSize: 8.5))),
          Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 8.5)),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.title, this.body, this.child});

  final String title;
  final String? body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.line),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: EcTheme.h3.copyWith(fontSize: 11)),
          const SizedBox(height: 6),
          if (body != null)
            Text(body!, style: EcTheme.small.copyWith(fontSize: 8.5, height: 1.55)),
          if (child != null) child!,
        ],
      ),
    );
  }
}

