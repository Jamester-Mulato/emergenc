import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/ec_models.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show ecSnack;
import 'sms/sms_models.dart';
import 'sms/sms_sheets.dart';
import 'sms/sms_widgets.dart';

class SmsFallbackScreen extends StatefulWidget {
  const SmsFallbackScreen({super.key});

  @override
  State<SmsFallbackScreen> createState() => _SmsFallbackScreenState();
}

class _SmsFallbackScreenState extends State<SmsFallbackScreen> {
  EcCluster _cluster = EcCluster.medical;
  final TextEditingController _place = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  String get _message {
    final place = _place.text.trim().isEmpty
        ? '[barangay / landmark]'
        : _place.text.trim();
    return 'EMERGENC\n'
        'Type: ${_cluster.label}\n'
        'Where: $place\n'
        'Need: help\n'
        'Reply STOP to opt out.';
  }

  @override
  Widget build(BuildContext context) {
    return EcPageScaffold(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 16,
          20,
          30,
        ),
        children: [
          EcTopBar(
            eyebrow: 'No data needed',
            title: 'SMS fallback',
            subtitle: 'Report without mobile data.',
            showBack: true,
            actions: [
              EcIconCircleButton(
                icon: Icons.help_outline_rounded,
                onTap: () => showSmsSafetySheet(context),
              ),
            ],
          ),
          EcReveal(child: const SmsHero()),
          const SizedBox(height: 16),
          SmsSectionTitle(
            eyebrow: 'Step 1',
            title: 'What is it about?',
            bottom: 7,
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final cluster in EcCluster.values)
                EcChoiceChip(
                  label: cluster.shortLabel,
                  icon: cluster.icon,
                  selected: _cluster == cluster,
                  onTap: () => setState(() => _cluster = cluster),
                ),
            ],
          ),
          const SizedBox(height: 15),
          SmsSectionTitle(
            eyebrow: 'Step 2',
            title: 'Where should they go?',
            subtitle: 'Barangay and a nearby landmark.',
            bottom: 7,
          ),
          TextField(
            controller: _place,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'Barangay or nearest landmark',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 15),
          SmsSectionTitle(
            eyebrow: 'Step 3',
            title: 'Copy and send',
            subtitle: 'Paste it into your messaging app.',
            bottom: 7,
          ),
          SmsMessagePreview(
            message: _message,
            clusterLabel: _cluster.shortLabel,
            sent: _sent,
            onCopy: () => showSmsCopySheet(
              context,
              message: _message,
              onCopy: () => _copy(context),
            ),
            onMarkSent: () {
              if (_sent) {
                setState(() => _sent = false);
                return;
              }
              setState(() => _sent = true);
              showSmsSentSheet(context);
            },
          ),
          const SizedBox(height: 9),
          EcPressable(
            onTap: () => showSmsNumbersSheet(context),
            child: Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: EcColors.amberSoft.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(EcRadius.md),
                border: Border.all(color: EcColors.amberLine),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: EcColors.amber800,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Send to the LGU number',
                          style: EcTheme.smallStrong.copyWith(
                            fontSize: 10.5,
                            color: EcColors.amber800,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'The local SMS number is [set by LGU]. In this demo nothing is sent. '
                          'For immediate danger, call 911 instead of waiting for a reply.',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            height: 1.45,
                            color: EcColors.amber800.withValues(alpha: .92),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 15,
                    color: EcColors.amber800,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          SmsSectionTitle(eyebrow: 'How it works', title: 'What happens next'),
          SmsPanel(
            child: Column(
              children: [
                for (var i = 0; i < SmsSample.steps.length; i++)
                  SmsStepRow(
                    step: SmsSample.steps[i],
                    last: i == SmsSample.steps.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SmsFooter(),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _message));
    if (!context.mounted) return;
    EcHaptics.success();
    ecSnack(context, 'Message copied.');
  }
}

class SmsPanel extends StatelessWidget {
  const SmsPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: EcGradients.surface,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: child,
    );
  }
}
