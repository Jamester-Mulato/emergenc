import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'report_flow_models.dart';
import 'report_flow_widgets.dart';

class FlowSheetShell extends StatelessWidget {
  const FlowSheetShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class FlowSheetGrip extends StatelessWidget {
  const FlowSheetGrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: EcColors.borderStrong,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

Future<void> showFlowSafetySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => FlowSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FlowSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                const EcLottie('shield', size: 48),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Report safely', style: EcTheme.h3),
                      const SizedBox(height: 2),
                      Text(
                        'A few rules before you send anything.',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            for (final tip in ReportFlowSample.safetyTips)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: FlowSafetyTipCard(tip: tip),
              ),
            const SizedBox(height: 3),
            const EcNotice(
              message: 'This is a sample app. In immediate danger, call 911 or your local hotline.',
              icon: Icons.phone_in_talk_rounded,
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
            const SizedBox(height: 9),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 42,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showFlowPrivacySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => FlowSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FlowSheetGrip(),
          const SizedBox(height: 12),
          Text('Why area only?', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'A barangay and a landmark are enough to start routing.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final row in const [
            (
              Icons.location_on_rounded,
              'Approximate area',
              'The desk sees the barangay and your landmark. Neighbors never see an exact address.',
              EcColors.emerald700,
              EcColors.mint,
            ),
            (
              Icons.my_location_rounded,
              'Live location is optional',
              'If you turn it on, it is shared only while the case is open.',
              EcColors.blue800,
              EcColors.blueSoft,
            ),
            (
              Icons.visibility_off_rounded,
              'No names on the map',
              'Nearby reports are merged. They do not show who sent them.',
              EcColors.violet,
              EcColors.violetSoft,
            ),
            (
              Icons.timer_rounded,
              'Short memory',
              'Sample nearby areas age out after three hours.',
              EcColors.amber800,
              EcColors.amberSoft,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EcIconTile(
                    icon: row.$1,
                    color: row.$4,
                    soft: row.$5,
                    size: 30,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.$2,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          row.$3,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 3),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 42,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<void> showFlowRoutingSheet(
  BuildContext context, {
  required String primary,
  required String backup,
  required String support,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => FlowSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FlowSheetGrip(),
          const SizedBox(height: 12),
          Text('Sample routing', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'How this report would travel in a real deployment.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          _RoutingStep(
            number: '1',
            title: 'Primary desk',
            detail: primary,
            color: EcColors.emerald700,
            soft: EcColors.mint,
            last: false,
          ),
          _RoutingStep(
            number: '2',
            title: 'Backup desk',
            detail: backup,
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            last: false,
          ),
          _RoutingStep(
            number: '3',
            title: 'Support offices',
            detail: support,
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            last: true,
          ),
          const SizedBox(height: 8),
          const EcNotice(
            message: 'This is sample routing, not a promise of response. 911 remains the first line.',
            icon: Icons.info_outline_rounded,
            color: EcColors.emerald800,
            soft: EcColors.mint,
          ),
          const SizedBox(height: 9),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 42,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

class _RoutingStep extends StatelessWidget {
  const _RoutingStep({
    required this.number,
    required this.title,
    required this.detail,
    required this.color,
    required this.soft,
    required this.last,
  });

  final String number;
  final String title;
  final String detail;
  final Color color;
  final Color soft;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  number,
                  style: EcTheme.number.copyWith(fontSize: 10.5, color: color),
                ),
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 26, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 11)),
                Text(
                  detail,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> showFlowWritingTipsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => FlowSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FlowSheetGrip(),
            const SizedBox(height: 12),
            Text('Write a useful note', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Short, factual, and safe to share.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (final prompt in ReportFlowSample.prompts)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcIconTile(
                      icon: prompt.icon,
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                      size: 28,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prompt.label,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                          Text(
                            prompt.hint,
                            style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 3),
            const EcNotice(
              message: 'Do not include names, plates, phone numbers or medical details in a public note.',
              icon: Icons.visibility_off_rounded,
              color: EcColors.violet,
              soft: EcColors.violetSoft,
            ),
            const SizedBox(height: 9),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 42,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showFlowMediaSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => FlowSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FlowSheetGrip(),
          const SizedBox(height: 12),
          Text('Photo guidance', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'One photo from a safe distance is enough.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 9),
          for (final tip in ReportFlowSample.mediaGuidance)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 11,
                    color: EcColors.emerald500,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      tip,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 42,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<bool?> showFlowDiscardDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.edit_off_rounded, color: EcColors.amber800),
      title: const Text('Discard this report?'),
      content: const Text(
        'Your draft is only on this phone and will be lost. '
        'If this is a real emergency, call 911 first.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Keep editing'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: EcColors.sos),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Discard'),
        ),
      ],
    ),
  );
}
