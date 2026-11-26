import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'welfare_models.dart';
import 'welfare_widgets.dart';

class WelfareSheetShell extends StatelessWidget {
  const WelfareSheetShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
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

class WelfareSheetGrip extends StatelessWidget {
  const WelfareSheetGrip({super.key});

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

Future<void> showWelfareSafetyPlanSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => WelfareSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WelfareSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                const EcLottie('shield', size: 46),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('A small safety plan', style: EcTheme.h3),
                      const SizedBox(height: 2),
                      Text(
                        'Simple steps that can help before a caseworker replies.',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final item in WelfareSample.safetyPlan)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcIconTile(
                      icon: item.icon,
                      color: item.color,
                      soft: item.soft,
                      size: 28,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                          Text(
                            item.body,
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
            const EcNotice(
              message: 'If you are in immediate danger, call 911. This plan is general safety guidance, not legal advice.',
              icon: Icons.warning_amber_rounded,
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

Future<void> showWelfareRightsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => WelfareSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WelfareSheetGrip(),
            const SizedBox(height: 12),
            Text('Your rights here', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Plain language. No fine print.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (final right in WelfareSample.rights)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 12,
                      color: EcColors.welfare,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            right.title,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            right.body,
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
    ),
  );
}

Future<void> showWelfareResourcesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => WelfareSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WelfareSheetGrip(),
          const SizedBox(height: 12),
          Text('Restricted support desks', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Sample routing. Only authorized staff see the details.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < WelfareSample.resources.length; i++)
            WelfareResourceRow(
              resource: WelfareSample.resources[i],
              last: i == WelfareSample.resources.length - 1,
            ),
          const SizedBox(height: 9),
          const EcNotice(
            message: 'This is a demo. No real caseworker is contacted and no public alert is created.',
            icon: Icons.lock_outline_rounded,
            color: EcColors.welfare,
            soft: EcColors.welfareSoft,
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

Future<void> showWelfareQuickExitSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => WelfareSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WelfareSheetGrip(),
          const SizedBox(height: 12),
          Text('A quiet way out', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'If someone can see your phone, use the exit control.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final row in const [
            (
              Icons.close_rounded,
              'Exit keeps no draft',
              'The screen closes without saving anything.',
              EcColors.sos,
              EcColors.sosSoft,
            ),
            (
              Icons.home_rounded,
              'You return to Home',
              'The app opens on the regular citizen home.',
              EcColors.emerald700,
              EcColors.mint,
            ),
            (
              Icons.history_rounded,
              'Nothing is added to the feed',
              'Welfare reports never appear publicly.',
              EcColors.welfare,
              EcColors.welfareSoft,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EcIconTile(
                    icon: row.$1,
                    color: row.$4,
                    soft: row.$5,
                    size: 28,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.$2,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                        Text(
                          row.$3,
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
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

Future<void> showWelfareSendSheet(
  BuildContext context, {
  required VoidCallback onSend,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => WelfareSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WelfareSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: EcColors.welfareSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  size: 19,
                  color: EcColors.welfare,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Send discreetly?', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Restricted desks receive it. No public alert is created.',
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const EcNotice(
            message:
                'Your name is not included. A safe contact method is enough. '
                'You can leave this screen without a draft at any time.',
            icon: Icons.visibility_off_rounded,
            color: EcColors.welfare,
            soft: EcColors.welfareSoft,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: EcSheenButton(
                  label: 'Not yet',
                  tone: EcButtonTone.ghost,
                  height: 42,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                flex: 2,
                child: EcSheenButton(
                  label: 'Send report',
                  icon: Icons.lock_rounded,
                  height: 42,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    onSend();
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}
