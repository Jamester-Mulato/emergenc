import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'sms_models.dart';
import 'sms_widgets.dart';

class SmsSheetShell extends StatelessWidget {
  const SmsSheetShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .86,
      ),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class SmsSheetGrip extends StatelessWidget {
  const SmsSheetGrip({super.key});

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

Future<void> showSmsNumbersSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SmsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SmsSheetGrip(),
          const SizedBox(height: 12),
          Text('Send to the LGU number', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Local numbers are placeholders until the LGU sets them.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < SmsSample.savedNumbers.length; i++)
            SmsNumberRow(
              name: SmsSample.savedNumbers[i]['name'] ?? 'Desk',
              number: SmsSample.savedNumbers[i]['number'] ?? '[set by LGU]',
              detail: SmsSample.savedNumbers[i]['detail'] ?? '',
              last: i == SmsSample.savedNumbers.length - 1,
            ),
          const SizedBox(height: 9),
          const EcNotice(
            message: 'This demo never sends an SMS. Copy the message and use your own messaging app.',
            icon: Icons.info_outline_rounded,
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
  );
}

Future<void> showSmsRulesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SmsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SmsSheetGrip(),
          const SizedBox(height: 12),
          const SmsRulesPanel(),
          const SizedBox(height: 8),
          Text(
            'Example replies',
            style: EcTheme.smallStrong.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 5),
          for (final reply in SmsSample.replyExamples)
            SmsReplyExample(
              from: reply['from'] ?? 'Desk',
              text: reply['text'] ?? '',
            ),
          const SizedBox(height: 7),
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

Future<void> showSmsSafetySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SmsSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SmsSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                const EcLottie('shield', size: 44),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SMS safety', style: EcTheme.h3),
                      const SizedBox(height: 2),
                      Text(
                        'A fallback, not a first line.',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final tip in SmsSample.tips) SmsTipCard(tip: tip),
            const SizedBox(height: 3),
            const EcNotice(
              message: 'Do not wait for a reply if life is at risk. Call 911 or your local hotline.',
              icon: Icons.phone_in_talk_rounded,
              color: EcColors.sosDeep,
              soft: EcColors.sosSoft,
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

Future<void> showSmsCopySheet(
  BuildContext context, {
  required String message,
  required VoidCallback onCopy,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SmsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SmsSheetGrip(),
          const SizedBox(height: 12),
          Text('Copy this message', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Paste it into your messaging app and send it to the LGU number.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                height: 1.55,
                color: EcColors.inkSoft,
              ),
            ),
          ),
          const SizedBox(height: 9),
          EcSheenButton(
            label: 'Copy message',
            icon: Icons.copy_rounded,
            height: 42,
            onPressed: () {
              Navigator.pop(sheetContext);
              onCopy();
            },
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<void> showSmsSentSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SmsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SmsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: EcColors.emerald600,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Marked as sent', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Demo only — no SMS left this phone.',
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const EcNotice(
            message:
                'In a real deployment, the LGU would reply with a reference number. '
                'If life is at risk, call 911 instead of waiting.',
            icon: Icons.info_outline_rounded,
            color: EcColors.emerald800,
            soft: EcColors.mint,
          ),
          const SizedBox(height: 9),
          EcSheenButton(
            label: 'Done',
            height: 42,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}
