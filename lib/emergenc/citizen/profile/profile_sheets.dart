import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;
import 'profile_header.dart';
import 'profile_models.dart';
import 'profile_painters.dart';
import 'profile_widgets.dart';

class ProfileSheetShell extends StatelessWidget {
  const ProfileSheetShell({
    super.key,
    required this.child,
    this.maxHeightFactor = .9,
  });

  final Widget child;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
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

class ProfileSheetGrip extends StatelessWidget {
  const ProfileSheetGrip({super.key});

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

// ---------------------------------------------------------------------------
// Privacy
// ---------------------------------------------------------------------------

Future<void> showProfilePrivacySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                const EcLottie('shield', size: 50),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('What EMS can see', style: EcTheme.h3),
                      const SizedBox(height: 2),
                      Text(
                        'Plain language, no fine print.',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            for (final row in const [
              (
                Icons.check_rounded,
                EcColors.emerald700,
                EcColors.mint,
                'What happened',
                'Cluster, type, severity, your note and photos.',
              ),
              (
                Icons.check_rounded,
                EcColors.emerald700,
                EcColors.mint,
                'Where it happened',
                'Barangay and a nearby landmark. Exact coordinates only if you allow it.',
              ),
              (
                Icons.close_rounded,
                EcColors.sos,
                EcColors.sosSoft,
                'Your name by default',
                'Hidden. You can choose to share it for follow-up.',
              ),
              (
                Icons.close_rounded,
                EcColors.sos,
                EcColors.sosSoft,
                'Your whole address',
                'Never shown to neighbors. Restricted desks only see the barangay in this demo.',
              ),
              (
                Icons.visibility_off_rounded,
                EcColors.violet,
                EcColors.violetSoft,
                'Restricted case details',
                'Limited to CSWDO and the PNP Women & Children Desk.',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcIconTile(
                      icon: row.$1,
                      color: row.$2,
                      soft: row.$3,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.$4,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            row.$5,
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

// ---------------------------------------------------------------------------
// Language
// ---------------------------------------------------------------------------

Future<void> showProfileLanguageSheet(
  BuildContext context, {
  required String language,
  required ValueChanged<String> onChanged,
}) {
  const options = ['English', 'Filipino', 'Bisaya'];
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => ProfileSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Language', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Sample strings only. The demo does not translate yet.',
              style: EcTheme.caption,
            ),
            const SizedBox(height: 10),
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: EcPressable(
                  onTap: () {
                    onChanged(option);
                    setSheetState(() {});
                    Navigator.pop(sheetContext);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: language == option
                          ? EcColors.mint
                          : EcColors.surface2,
                      borderRadius: BorderRadius.circular(EcRadius.sm),
                      border: Border.all(
                        color: language == option
                            ? EcColors.emerald500
                            : EcColors.hairline,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: EcTheme.smallStrong.copyWith(fontSize: 12),
                          ),
                        ),
                        Icon(
                          language == option
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 17,
                          color: language == option
                              ? EcColors.emerald700
                              : EcColors.mutedSoft,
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

// ---------------------------------------------------------------------------
// Household
// ---------------------------------------------------------------------------

Future<void> showHouseholdSheet(
  BuildContext context, {
  required ValueChanged<ProfileHouseholdMember> onMember,
  required VoidCallback onAdd,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                const EcLottie('shield', size: 44),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Household', style: EcTheme.h3),
                      const SizedBox(height: 2),
                      Text(
                        'Used for care and evacuation planning only.',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                EcPressable(
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onAdd();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: EcColors.mint,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 12,
                          color: EcColors.emerald700,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'Add',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.emerald700,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < ProfileSample.household.length; i++)
              ProfileMemberRow(
                member: ProfileSample.household[i],
                last: i == ProfileSample.household.length - 1,
                onTap: () => onMember(ProfileSample.household[i]),
              ),
            const SizedBox(height: 8),
            const EcSoftDivider(),
            const SizedBox(height: 7),
            Text(
              'Sample members. Names and medical notes are placeholders.',
              style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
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
    ),
  );
}

Future<void> showMemberSheet(
  BuildContext context, {
  required ProfileHouseholdMember member,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: member.color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: 18,
                  color: member.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: EcTheme.h3.copyWith(fontSize: 15)),
                    Text(
                      '${member.relation} · ${member.age}',
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ProfileSheetInfo(
            icon: Icons.notes_rounded,
            label: 'Note',
            value: member.note,
          ),
          const SizedBox(height: 6),
          ProfileSheetInfo(
            icon: Icons.medical_information_outlined,
            label: 'Medical',
            value: member.medical,
          ),
          const SizedBox(height: 9),
          const EcNotice(
            message:
                'Medical notes are sample-only and visible only to you in this demo. '
                'A real build would need explicit consent and encryption.',
            icon: Icons.lock_outline_rounded,
            color: EcColors.emerald800,
            soft: EcColors.mint,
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

Future<void> showAddMemberSheet(BuildContext context) {
  final name = TextEditingController();
  final note = TextEditingController();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: ProfileSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Add household member', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Demo only. This does not create a real resident record.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: name,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(hintText: 'Name or nickname'),
            ),
            const SizedBox(height: 7),
            TextField(
              controller: note,
              maxLines: 2,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Optional note (medical, age, needs)',
              ),
            ),
            const SizedBox(height: 10),
            EcSheenButton(
              label: 'Add sample member',
              icon: Icons.person_add_alt_1_rounded,
              height: 44,
              onPressed: () {
                Navigator.pop(sheetContext);
                ecSnack(context, 'Demo only — no household member was added.');
              },
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Contacts
// ---------------------------------------------------------------------------

Future<void> showContactSheet(
  BuildContext context, {
  required ProfileContact contact,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: contact.primary ? EcColors.mint : EcColors.surface2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  contact.primary
                      ? Icons.star_rounded
                      : Icons.contact_phone_rounded,
                  size: 18,
                  color: contact.primary ? EcColors.emerald700 : EcColors.muted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: EcTheme.h3.copyWith(fontSize: 15),
                    ),
                    Text(
                      '${contact.relation} · ${contact.number}',
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              if (contact.verified)
                const Icon(
                  Icons.verified_rounded,
                  size: 17,
                  color: EcColors.emerald500,
                ),
            ],
          ),
          const SizedBox(height: 10),
          ProfileSheetInfo(
            icon: Icons.call_rounded,
            label: 'Number',
            value: contact.number,
          ),
          const SizedBox(height: 6),
          ProfileSheetInfo(
            icon: Icons.star_rounded,
            label: 'Priority',
            value: contact.primary ? 'Primary contact' : 'Backup contact',
          ),
          const SizedBox(height: 9),
          const EcNotice(
            message:
                'Sample number only. In a real build this would be a verified contact '
                'the assigned desk could call during an active report.',
            icon: Icons.info_outline_rounded,
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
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

Future<void> showAddContactSheet(BuildContext context) {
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
      child: ProfileSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Add emergency contact', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Demo only. Nothing is saved to a server.',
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

// ---------------------------------------------------------------------------
// Settings hub
// ---------------------------------------------------------------------------

Future<void> showProfileSettingsSheet(
  BuildContext context, {
  required VoidCallback onNotifications,
  required VoidCallback onAccessibility,
  required VoidCallback onDevices,
  required VoidCallback onLanguage,
  required VoidCallback onPrivacy,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Text('Quick settings', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'The controls used most often, in one place.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 8),
          for (final row in [
            (
              Icons.notifications_active_rounded,
              'Notifications',
              'Advisories, nearby reports, quiet hours',
              EcColors.amber800,
              EcColors.amberSoft,
              onNotifications,
            ),
            (
              Icons.accessibility_new_rounded,
              'Accessibility',
              'Text size, contrast and motion',
              EcColors.violet,
              EcColors.violetSoft,
              onAccessibility,
            ),
            (
              Icons.phonelink_lock_rounded,
              'Devices & security',
              'Sessions and device lock',
              EcColors.blue800,
              EcColors.blueSoft,
              onDevices,
            ),
            (
              Icons.translate_rounded,
              'Language',
              'Sample strings only',
              EcColors.teal,
              EcColors.medSoft,
              onLanguage,
            ),
            (
              Icons.privacy_tip_outlined,
              'Privacy summary',
              'What EMS can see',
              EcColors.emerald700,
              EcColors.mint,
              onPrivacy,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: EcPressable(
                onTap: () {
                  Navigator.pop(sheetContext);
                  row.$6();
                },
                child: Row(
                  children: [
                    EcIconTile(
                      icon: row.$1,
                      color: row.$4,
                      soft: row.$5,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.$2,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                          ),
                          Text(
                            row.$3,
                            style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: EcColors.mutedSoft,
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Accessibility
// ---------------------------------------------------------------------------

Future<void> showAccessibilitySheet(
  BuildContext context, {
  required bool highContrast,
  required bool largeText,
  required bool reduceMotion,
  required ValueChanged<bool> onContrast,
  required ValueChanged<bool> onLargeText,
  required ValueChanged<bool> onReduceMotion,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => ProfileSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Accessibility', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Demo switches. They do not change the system settings.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 8),
            ProfileToggleSheetRow(
              title: 'High contrast labels',
              subtitle: 'Stronger text on pale surfaces',
              value: highContrast,
              onChanged: (value) {
                onContrast(value);
                setSheetState(() {});
              },
            ),
            ProfileToggleSheetRow(
              title: 'Larger text',
              subtitle: 'One step up from the system size',
              value: largeText,
              onChanged: (value) {
                onLargeText(value);
                setSheetState(() {});
              },
            ),
            ProfileToggleSheetRow(
              title: 'Reduce motion',
              subtitle: 'Fewer ambient animations',
              value: reduceMotion,
              onChanged: (value) {
                onReduceMotion(value);
                setSheetState(() {});
              },
            ),
            const SizedBox(height: 5),
            EcNotice(
              message: 'The app follows the system text size and reduce-motion setting by default.',
              icon: Icons.accessibility_new_rounded,
              color: EcColors.violet,
              soft: EcColors.violetSoft,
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
    ),
  );
}

class ProfileToggleSheetRow extends StatelessWidget {
  const ProfileToggleSheetRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          Transform.scale(
            scale: .82,
            child: Switch(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Access log + devices
// ---------------------------------------------------------------------------

Future<void> showAccessLogSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Access log', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'A local record of what happened on this phone.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < ProfileSample.accessLog.length; i++)
              ProfileAccessRow(
                entry: ProfileSample.accessLog[i],
                last: i == ProfileSample.accessLog.length - 1,
              ),
            const SizedBox(height: 8),
            const EcNotice(
              message:
                  'This log is sample content. A real build would keep an auditable local trail '
                  'without collecting data you did not agree to share.',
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
    ),
  );
}

Future<void> showDevicesSheet(
  BuildContext context, {
  required ValueChanged<ProfileDevice> onDevice,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Devices & sessions', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Sample sessions. Only this phone is trusted.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 9),
            for (var i = 0; i < ProfileSample.devices.length; i++)
              ProfileDeviceRow(
                device: ProfileSample.devices[i],
                last: i == ProfileSample.devices.length - 1,
                onTap: () => onDevice(ProfileSample.devices[i]),
              ),
            const SizedBox(height: 8),
            const EcNotice(
              message: 'Removing a session is a demo action. No real device is signed out.',
              icon: Icons.lock_outline_rounded,
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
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

Future<void> showDeviceSheet(
  BuildContext context, {
  required ProfileDevice device,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: device.current ? EcColors.mint : EcColors.surface2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(device.icon, size: 18, color: EcColors.inkSoft),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.name, style: EcTheme.h3.copyWith(fontSize: 15)),
                    Text(
                      device.detail,
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ProfileSheetInfo(
            icon: Icons.schedule_rounded,
            label: 'Last seen',
            value: device.lastSeen,
          ),
          const SizedBox(height: 6),
          ProfileSheetInfo(
            icon: Icons.verified_user_outlined,
            label: 'Trust',
            value: device.trusted ? 'Trusted device' : 'Not trusted',
          ),
          const SizedBox(height: 9),
          EcSheenButton(
            label: device.current ? 'Close' : 'Sign out this session',
            tone: device.current ? EcButtonTone.ghost : EcButtonTone.danger,
            height: 42,
            onPressed: () {
              Navigator.pop(sheetContext);
              if (!device.current) {
                ecSnack(context, 'Demo only — session would be signed out.');
              }
            },
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Export / about / notifications
// ---------------------------------------------------------------------------

Future<void> showProfileExportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              const EcLottie('flow', size: 44),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Export my data', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Demo only. A real build would create a local file.',
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final option in const [
            (
              Icons.picture_as_pdf_rounded,
              'Report history PDF',
              'Statuses, offices and updates',
              EcColors.sos,
              EcColors.sosSoft,
            ),
            (
              Icons.table_chart_rounded,
              'Spreadsheet summary',
              'One row per report, no personal notes',
              EcColors.emerald700,
              EcColors.mint,
            ),
            (
              Icons.contact_page_rounded,
              'Profile and household',
              'Names are masked in the demo',
              EcColors.blue800,
              EcColors.blueSoft,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: EcPressable(
                onTap: () {
                  Navigator.pop(sheetContext);
                  ecSnack(context, 'Demo only — no file is created.');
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
                      EcIconTile(
                        icon: option.$1,
                        color: option.$4,
                        soft: option.$5,
                        size: 30,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.$2,
                              style: EcTheme.smallStrong.copyWith(fontSize: 11),
                            ),
                            Text(
                              option.$3,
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
  );
}

Future<void> showProfileAboutLinkSheet(
  BuildContext context, {
  required ProfileAboutLink link,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                EcIconTile(
                  icon: link.icon,
                  color: link.color,
                  soft: link.soft,
                  size: 38,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        link.title,
                        style: EcTheme.h3.copyWith(fontSize: 15),
                      ),
                      Text(
                        link.subtitle,
                        style: EcTheme.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _aboutBody(link.title),
              style: EcTheme.body.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 10),
            const EcNotice(
              message: 'This is sample copy for a design preview. It is not legal advice.',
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

String _aboutBody(String title) {
  switch (title) {
    case 'Privacy policy':
      return 'EmergenC keeps reports on this phone in the demo. '
          'Anonymous reporting is on by default. Names, exact coordinates and restricted details '
          'are limited to the desks that need them. You can delete local history at any time. '
          'A real deployment would publish a full retention policy and a contact for data requests.';
    case 'Terms of use':
      return 'This is a design preview, not an official LGU service. '
          'Sample reports, statuses and office names are fictional. '
          'Do not rely on this build for a real emergency. Call 911 or your local hotline.';
    case 'Open-source licenses':
      return 'This build uses Flutter, fl_chart, smooth_page_indicator, lottie, shimmer '
          'and the bundled Inter and Plus Jakarta Sans fonts. '
          'Full license texts would be listed in a production build.';
    case 'Emergency disclaimer':
      return 'EmergenC supports 911 but never replaces it. '
          'Alerts, maps and statuses may be delayed. '
          'If you or someone else is in immediate danger, call 911 first. '
          'Follow official instructions from the LGU, PAGASA and NDRRMC.';
    default:
      return 'Sample information for the EmergenC design preview.';
  }
}

Future<void> showNotificationPreviewSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Text('Notification preview', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'This is what a sample advisory looks like.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: EcColors.emerald900,
              borderRadius: BorderRadius.circular(EcRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        gradient: EcGradients.hero,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Icon(
                        Icons.add_location_alt_rounded,
                        size: 10,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'EmergenC',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'now',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        color: EcColors.heroMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Road clearing along Brgy. Sanghan',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'One lane closed near the barangay hall until 11:00 AM. Sample advisory.',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    height: 1.35,
                    color: EcColors.heroMuted,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'DEMO PREVIEW · no notification is sent',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    letterSpacing: .5,
                    fontWeight: FontWeight.w800,
                    color: EcColors.lime.withValues(alpha: .8),
                  ),
                ),
              ],
            ),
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

// ---------------------------------------------------------------------------
// Confirmations / edit profile
// ---------------------------------------------------------------------------

Future<void> showDeleteHistoryDialog(
  BuildContext context, {
  required VoidCallback onDelete,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.delete_outline_rounded, color: EcColors.sos),
      title: const Text('Delete local history?'),
      content: const Text(
        'This removes every report from this phone in the demo. It cannot be undone. '
        'A real LGU may still hold its own case record under its retention policy.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Keep'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: EcColors.sos),
          onPressed: () {
            Navigator.pop(dialogContext);
            onDelete();
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

Future<void> showResetDataDialog(
  BuildContext context, {
  required VoidCallback onReset,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.restart_alt_rounded, color: EcColors.emerald700),
      title: const Text('Reset sample data?'),
      content: const Text(
        'Restores the four demo reports that shipped with this build.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            onReset();
          },
          child: const Text('Reset'),
        ),
      ],
    ),
  );
}

Future<void> showEditProfileSheet(BuildContext context) {
  final name = TextEditingController(text: 'Ka-barangay');
  final barangay = TextEditingController(text: 'Sanghan');
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: ProfileSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileSheetGrip(),
            const SizedBox(height: 12),
            Text('Edit profile', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Demo only. A real build would verify identity with the LGU.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: name,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(hintText: 'Display name'),
            ),
            const SizedBox(height: 7),
            TextField(
              controller: barangay,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(hintText: 'Barangay'),
            ),
            const SizedBox(height: 10),
            EcSheenButton(
              label: 'Save changes',
              icon: Icons.check_rounded,
              height: 44,
              onPressed: () {
                Navigator.pop(sheetContext);
                ecSnack(context, 'Demo only — no profile change was saved.');
              },
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showShareProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProfileSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileSheetGrip(),
          const SizedBox(height: 12),
          Text('Share your safety card', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Demo only. A safety card would list your barangay and emergency contact, '
            'never your exact address.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: EcGradients.mint,
              borderRadius: BorderRadius.circular(EcRadius.md),
              border: Border.all(color: EcColors.border),
            ),
            child: Row(
              children: [
                const ProfileMiniShield(),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ka-barangay · Sanghan',
                        style: EcTheme.smallStrong.copyWith(fontSize: 11),
                      ),
                      Text(
                        'Emergency contact: Contact A',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                      Text(
                        'No medical details shared',
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          EcSheenButton(
            label: 'Share sample card',
            icon: Icons.ios_share_rounded,
            height: 44,
            onPressed: () {
              Navigator.pop(sheetContext);
              ecSnack(context, 'Demo only — nothing is shared.');
            },
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

class ProfileMiniShield extends StatelessWidget {
  const ProfileMiniShield({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 42,
      child: CustomPaint(
        painter: ProfileShieldPainter(value: .74),
        child: const Icon(
          Icons.health_and_safety_rounded,
          size: 17,
          color: EcColors.emerald700,
        ),
      ),
    );
  }
}

class ProfileSheetInfo extends StatelessWidget {
  const ProfileSheetInfo({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: EcColors.mutedSoft),
        const SizedBox(width: 5),
        SizedBox(
          width: 62,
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
