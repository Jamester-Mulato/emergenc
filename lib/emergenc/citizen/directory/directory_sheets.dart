import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;
import 'directory_models.dart';

class DirectorySheetShell extends StatelessWidget {
  const DirectorySheetShell({super.key, required this.child});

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

class DirectorySheetGrip extends StatelessWidget {
  const DirectorySheetGrip({super.key});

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

Future<void> showDirectoryContactSheet(
  BuildContext context, {
  required DirectoryContact contact,
  required VoidCallback onCall,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => DirectorySheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DirectorySheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                EcIconTile(
                  icon: contact.cluster.icon,
                  color: contact.cluster.color,
                  soft: contact.cluster.soft,
                  size: 42,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.h3.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        contact.duty,
                        style: EcTheme.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                if (contact.verified)
                  const Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: EcColors.emerald500,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.call_rounded,
              label: 'Number',
              value: contact.number,
              color: contact.cluster.color,
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Hours',
              value: contact.hours,
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.location_on_rounded,
              label: 'Where',
              value: contact.address,
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.room_service_rounded,
              label: 'Services',
              value: contact.services.join(' · '),
            ),
            if (contact.note.isNotEmpty) ...[
              const SizedBox(height: 9),
              EcNotice(
                message: contact.note,
                icon: Icons.info_outline_rounded,
                color: contact.cluster.color,
                soft: contact.cluster.soft,
              ),
            ],
            const SizedBox(height: 9),
            const EcNotice(
              message:
                  'This is sample directory data. No call is placed from the demo. '
                  'In an emergency, call 911.',
              icon: Icons.science_outlined,
              color: EcColors.amber800,
              soft: EcColors.amberSoft,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: EcSheenButton(
                    label: 'Close',
                    tone: EcButtonTone.ghost,
                    height: 42,
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  flex: 2,
                  child: EcSheenButton(
                    label: contact.emergency ? 'Call 911' : 'Call desk',
                    icon: Icons.call_rounded,
                    tone: contact.emergency
                        ? EcButtonTone.danger
                        : EcButtonTone.primary,
                    height: 42,
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      onCall();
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
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.color = EcColors.mutedSoft,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        SizedBox(
          width: 56,
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        ),
        Expanded(
          child: Text(
            value,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> showDirectoryGroupSheet(
  BuildContext context, {
  required DirectoryGroup group,
  required ValueChanged<DirectoryContact> onContact,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => DirectorySheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DirectorySheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                EcIconTile(
                  icon: group.icon,
                  color: group.cluster.color,
                  soft: group.cluster.soft,
                  size: 38,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.title,
                        style: EcTheme.h3.copyWith(fontSize: 15),
                      ),
                      Text(
                        group.description,
                        style: EcTheme.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < group.contacts.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: EcPressable(
                  onTap: () => onContact(group.contacts[i]),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: EcColors.surface2,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: EcColors.hairline),
                    ),
                    child: Row(
                      children: [
                        EcIconTile(
                          icon: Icons.call_rounded,
                          color: group.cluster.color,
                          soft: group.cluster.soft,
                          size: 28,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.contacts[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcTheme.smallStrong.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '${group.contacts[i].number} · ${group.contacts[i].hours}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcTheme.tiny.copyWith(fontSize: 10.5),
                              ),
                            ],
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
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showDirectoryOfflineSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => DirectorySheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DirectorySheetGrip(),
          const SizedBox(height: 12),
          Text('Works offline', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'The sample directory is stored on this phone.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final row in const [
            (
              Icons.download_done_rounded,
              'Stored locally',
              'No signal is needed to read the sample offices.',
              EcColors.emerald700,
              EcColors.mint,
            ),
            (
              Icons.update_rounded,
              'Set by the LGU',
              'Local numbers are placeholders until the LGU publishes them.',
              EcColors.amber800,
              EcColors.amberSoft,
            ),
            (
              Icons.public_rounded,
              'National lines',
              '911 and 132 are public lines. The demo never dials.',
              EcColors.blue800,
              EcColors.blueSoft,
            ),
            (
              Icons.lock_rounded,
              'No tracking',
              'Reading the directory does not share your location.',
              EcColors.violet,
              EcColors.violetSoft,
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
          const SizedBox(height: 4),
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

Future<void> showDirectoryAddSheet(BuildContext context) {
  final name = TextEditingController();
  final number = TextEditingController();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: DirectorySheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DirectorySheetGrip(),
            const SizedBox(height: 12),
            Text('Add a trusted contact', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Demo only. Nothing is stored or shared.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: name,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(hintText: 'Name'),
            ),
            const SizedBox(height: 7),
            TextField(
              controller: number,
              keyboardType: TextInputType.phone,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(hintText: 'Mobile number'),
            ),
            const SizedBox(height: 10),
            EcSheenButton(
              label: 'Save sample contact',
              icon: Icons.person_add_alt_1_rounded,
              height: 44,
              onPressed: () {
                Navigator.pop(sheetContext);
                ecSnack(context, 'Demo only — no contact was saved.');
              },
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showDirectoryCallSheet(
  BuildContext context, {
  required String name,
  required String number,
  required VoidCallback onConfirm,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.call_rounded, color: EcColors.emerald700),
      title: Text('Call $name?'),
      content: Text(
        number == '[set by LGU]'
            ? 'This number is a placeholder. The LGU sets it before launch. No call is placed in this demo.'
            : 'This is a demo button. $number would be dialed on your phone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            onConfirm();
          },
          child: const Text('Open dialer'),
        ),
      ],
    ),
  );
}

Future<void> showHotlineSheet(
  BuildContext context, {
  required DirectoryHotline hotline,
  required VoidCallback onCall,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => DirectorySheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DirectorySheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              EcIconTile(
                icon: hotline.icon,
                color: hotline.color,
                soft: hotline.soft,
                size: 38,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hotline.label,
                      style: EcTheme.h3.copyWith(fontSize: 15),
                    ),
                    Text(
                      hotline.detail,
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: Icons.call_rounded,
            label: 'Number',
            value: hotline.number,
            color: hotline.color,
          ),
          const SizedBox(height: 9),
          const EcNotice(
            message:
                'National lines are public, but this demo never places a call. '
                'In immediate danger, use your phone dialer.',
            icon: Icons.info_outline_rounded,
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
          ),
          const SizedBox(height: 10),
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

Future<void> showDirectoryPrivacySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => DirectorySheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DirectorySheetGrip(),
          const SizedBox(height: 12),
          Text('What the directory stores', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'A sample list, stored on this phone.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final row in const [
            'Office names, categories and placeholder numbers.',
            'Hours and service labels from the sample build.',
            'No contacts from your phone are read.',
            'No location is collected by opening this screen.',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 10,
                    color: EcColors.emerald500,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      row,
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
