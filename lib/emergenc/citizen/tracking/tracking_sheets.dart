import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart' show ecSnack, showReasonSheet;
import 'tracking_models.dart';

class TrackSheetShell extends StatelessWidget {
  const TrackSheetShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .88,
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

class TrackSheetGrip extends StatelessWidget {
  const TrackSheetGrip({super.key});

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

Future<String?> showAddUpdateSheet(
  BuildContext context, {
  required EcReport report,
}) async {
  final controller = TextEditingController();
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: TrackSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TrackSheetGrip(),
            const SizedBox(height: 12),
            Text('Add an update', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              '${report.id} · ${report.type}',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: controller,
              minLines: 3,
              maxLines: 5,
              autofocus: true,
              maxLength: 280,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Example: Everyone is out of the building.',
                counterStyle: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 10.5,
                  color: EcColors.mutedSoft,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text('QUICK START', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final prompt in TrackingSample.updatePrompts)
                  EcPressable(
                    onTap: () {
                      controller.text = prompt;
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: EcColors.surface2,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: EcColors.hairline),
                      ),
                      child: Text(
                        prompt,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const EcNotice(
              message: 'This update stays on this phone in the demo. A real build would send it to the assigned desk.',
              icon: Icons.info_outline_rounded,
              color: EcColors.emerald800,
              soft: EcColors.mint,
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: EcSheenButton(
                    label: 'Cancel',
                    tone: EcButtonTone.ghost,
                    height: 42,
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  flex: 2,
                  child: EcSheenButton(
                    label: 'Save update',
                    icon: Icons.send_rounded,
                    height: 42,
                    onPressed: () {
                      final text = controller.text.trim();
                      Navigator.pop(sheetContext, text.isEmpty ? null : text);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
  controller.dispose();
  return result;
}

Future<void> showTrackShareSheet(
  BuildContext context, {
  required EcReport report,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => TrackSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TrackSheetGrip(),
          const SizedBox(height: 12),
          Text('Share this case', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            '${report.id} · ${report.type}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final entry in TrackingSample.shareChannels.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: EcPressable(
                onTap: () {
                  Navigator.pop(sheetContext);
                  ecSnack(
                    context,
                    'Demo only — ${entry.key.toLowerCase()} would open here.',
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: EcColors.surface2,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Row(
                    children: [
                      Icon(entry.value, size: 15, color: EcColors.emerald700),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          entry.key,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: EcColors.mutedSoft,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 3),
          Text(
            'No share link leaves this device in the demo.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<String?> showTrackCancelSheet(
  BuildContext context, {
  required EcReport report,
}) {
  return showReasonSheet(
    context,
    title: 'Cancel this report?',
    message:
        'Only cancel if the situation is resolved or you reported by mistake. '
        'The office keeps the record in this demo. Case ${report.id}.',
    actions: const [
      'Resolved already',
      'Reported by mistake',
      'Another report covers it',
      'Other',
    ],
    confirmLabel: 'Cancel report',
    danger: true,
  );
}

Future<void> showTrackOfficeSheet(
  BuildContext context, {
  required EcReport report,
  required List<String> offices,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => TrackSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TrackSheetGrip(),
            const SizedBox(height: 12),
            Text('Office handling', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Sample routing for ${report.cluster.label.toLowerCase()}.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < offices.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: i == 0 ? EcColors.mint : EcColors.surface2,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: EcTheme.number.copyWith(
                            fontSize: 10.5,
                            color: i == 0
                                ? EcColors.emerald700
                                : EcColors.muted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        offices[i],
                        style: EcTheme.smallStrong.copyWith(fontSize: 11),
                      ),
                    ),
                    if (i == 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: EcColors.mint,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'PRIMARY',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            letterSpacing: .4,
                            fontWeight: FontWeight.w800,
                            color: EcColors.emerald700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            const EcNotice(
              message: 'No real office receives this report. In an emergency, call 911.',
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
    ),
  );
}

Future<void> showTrackEvidenceSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => TrackSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TrackSheetGrip(),
            const SizedBox(height: 12),
            Text('What you shared', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'A short, plain-language record.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (final item in TrackingSample.evidence)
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
                            item.detail,
                            style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      item.available
                          ? Icons.check_circle_rounded
                          : Icons.lock_outline_rounded,
                      size: 12,
                      color: item.available
                          ? EcColors.emerald500
                          : EcColors.mutedSoft,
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

Future<void> showTrackSafetySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => TrackSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TrackSheetGrip(),
          const SizedBox(height: 12),
          Text('Safety while you wait', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Do not wait for an app status if life is at risk.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final tip in TrackingSample.safety)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EcIconTile(
                    icon: tip.icon,
                    color: tip.color,
                    soft: tip.soft,
                    size: 28,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tip.title,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                        Text(
                          tip.body,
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
