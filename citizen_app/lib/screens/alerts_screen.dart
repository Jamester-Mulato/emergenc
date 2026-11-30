import 'package:flutter/material.dart';

import '../data/care_data.dart';
import '../core/ec_tone.dart';
import '../design/ec_components.dart';
import '../design/ec_tokens.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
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
                  Text('ALERTS', style: EcTheme.eyebrow),
                  const Spacer(),
                  const SizedBox(width: 32),
                ],
              ),
              const SizedBox(height: 14),
              Text('Verified updates', style: EcTheme.title),
              const SizedBox(height: 4),
              Text(
                'Only records the City Health Office has published.',
                style: EcTheme.small.copyWith(fontSize: 8.5),
              ),
              const SizedBox(height: 12),
              EcCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    for (final activity in CareData.activity)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: activity.tone == EcTone.amber
                                    ? EcColors.amber
                                    : EcColors.emerald,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${activity.action} · ${activity.detail}',
                                    style: EcTheme.smallStrong.copyWith(fontSize: 9),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    activity.when,
                                    style: EcTheme.small.copyWith(fontSize: 7.5),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

