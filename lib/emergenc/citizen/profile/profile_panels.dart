import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'profile_header.dart';
import 'profile_models.dart';
import 'profile_widgets.dart';

class ProfileSafetyPanel extends StatelessWidget {
  const ProfileSafetyPanel({
    super.key,
    required this.anonymous,
    required this.location,
    required this.notifications,
    required this.quiet,
    required this.onAnonymous,
    required this.onLocation,
    required this.onNotifications,
    required this.onQuiet,
    required this.onPrivacy,
  });

  final bool anonymous;
  final bool location;
  final bool notifications;
  final bool quiet;
  final ValueChanged<bool> onAnonymous;
  final ValueChanged<bool> onLocation;
  final ValueChanged<bool> onNotifications;
  final ValueChanged<bool> onQuiet;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 4, 13, 4),
      child: Column(
        children: [
          ProfileToggleRow(
            icon: Icons.visibility_off_rounded,
            title: 'Anonymous by default',
            subtitle: 'Hide your name from EMS',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            value: anonymous,
            onChanged: onAnonymous,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.my_location_rounded,
            title: 'Share live location',
            subtitle: 'Only while a report is active',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            value: location,
            onChanged: onLocation,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.notifications_active_rounded,
            title: 'Advisory notifications',
            subtitle: 'Health alerts and nearby responses',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            value: notifications,
            onChanged: onNotifications,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.bedtime_rounded,
            title: 'Quiet hours',
            subtitle: 'Mute non-critical alerts overnight',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            value: quiet,
            onChanged: onQuiet,
          ),
          const EcSoftDivider(),
          ProfileSettingRow(
            icon: Icons.lock_outline_rounded,
            title: 'What EMS can see',
            subtitle: 'A short, plain-language explanation',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            showChevron: true,
            onTap: onPrivacy,
          ),
        ],
      ),
    );
  }
}

class ProfileHouseholdPanel extends StatelessWidget {
  const ProfileHouseholdPanel({
    super.key,
    required this.onOpen,
    required this.onMember,
  });

  final VoidCallback onOpen;
  final ValueChanged<ProfileHouseholdMember> onMember;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOUSEHOLD',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${ProfileSample.household.length} people · 1 medical note',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Manage',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < ProfileSample.household.length; i++)
            ProfileMemberRow(
              member: ProfileSample.household[i],
              last: i == ProfileSample.household.length - 1,
              onTap: () => onMember(ProfileSample.household[i]),
            ),
          const SizedBox(height: 5),
          const EcSoftDivider(),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 11,
                color: EcColors.mutedSoft,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Household details help care and evacuation planning. They are never shown to neighbors.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProfileContactsPanel extends StatelessWidget {
  const ProfileContactsPanel({
    super.key,
    required this.onOpen,
    required this.onContact,
    required this.onAdd,
  });

  final VoidCallback onOpen;
  final ValueChanged<ProfileContact> onContact;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EMERGENCY CONTACTS',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${ProfileSample.contacts.length} saved · names withheld in preview',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              EcPressable(
                onTap: onAdd,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 15,
                    color: EcColors.emerald700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < ProfileSample.contacts.length; i++)
            ProfileContactRow(
              contact: ProfileSample.contacts[i],
              last: i == ProfileSample.contacts.length - 1,
              onTap: () => onContact(ProfileSample.contacts[i]),
            ),
          const SizedBox(height: 5),
          const EcSoftDivider(),
          const SizedBox(height: 6),
          EcPressable(
            onTap: onOpen,
            child: Row(
              children: [
                const Icon(
                  Icons.shield_rounded,
                  size: 11,
                  color: EcColors.emerald600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Contacts are only used for follow-up on an active report.',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 13,
                  color: EcColors.mutedSoft,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePreferencesPanel extends StatelessWidget {
  const ProfilePreferencesPanel({
    super.key,
    required this.language,
    required this.haptics,
    required this.sound,
    required this.highContrast,
    required this.largeText,
    required this.onLanguage,
    required this.onHaptics,
    required this.onSound,
    required this.onContrast,
    required this.onLargeText,
    required this.onAccessibility,
  });

  final String language;
  final bool haptics;
  final bool sound;
  final bool highContrast;
  final bool largeText;
  final VoidCallback onLanguage;
  final ValueChanged<bool> onHaptics;
  final ValueChanged<bool> onSound;
  final ValueChanged<bool> onContrast;
  final ValueChanged<bool> onLargeText;
  final VoidCallback onAccessibility;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 4, 13, 4),
      child: Column(
        children: [
          ProfileSettingRow(
            icon: Icons.translate_rounded,
            title: 'Language',
            subtitle: language,
            color: EcColors.teal,
            soft: EcColors.medSoft,
            showChevron: true,
            onTap: onLanguage,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.vibration_rounded,
            title: 'Haptics',
            subtitle: 'A short tap on important actions',
            color: EcColors.med,
            soft: EcColors.medSoft,
            value: haptics,
            onChanged: onHaptics,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.volume_up_rounded,
            title: 'Sound',
            subtitle: 'Tone for new advisories',
            color: EcColors.road,
            soft: EcColors.roadSoft,
            value: sound,
            onChanged: onSound,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.contrast_rounded,
            title: 'High contrast labels',
            subtitle: 'Stronger text on pale surfaces',
            color: EcColors.peace,
            soft: EcColors.peaceSoft,
            value: highContrast,
            onChanged: onContrast,
          ),
          const EcSoftDivider(),
          ProfileToggleRow(
            icon: Icons.format_size_rounded,
            title: 'Larger text',
            subtitle: 'One step up from the system size',
            color: EcColors.fire,
            soft: EcColors.fireSoft,
            value: largeText,
            onChanged: onLargeText,
          ),
          const EcSoftDivider(),
          ProfileSettingRow(
            icon: Icons.accessibility_new_rounded,
            title: 'Accessibility options',
            subtitle: 'Screen reader, motion and contrast notes',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            showChevron: true,
            onTap: onAccessibility,
          ),
        ],
      ),
    );
  }
}

class ProfileDataControlsPanel extends StatelessWidget {
  const ProfileDataControlsPanel({
    super.key,
    required this.offline,
    required this.onOffline,
    required this.onExport,
    required this.onDelete,
    required this.onReset,
    required this.onLog,
  });

  final bool offline;
  final ValueChanged<bool> onOffline;
  final VoidCallback onExport;
  final VoidCallback onDelete;
  final VoidCallback onReset;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 4, 13, 4),
      child: Column(
        children: [
          ProfileToggleRow(
            icon: Icons.wifi_off_rounded,
            title: 'Offline mode (demo)',
            subtitle: 'Preview what a no-signal report looks like',
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
            value: offline,
            onChanged: onOffline,
          ),
          const EcSoftDivider(),
          ProfileSettingRow(
            icon: Icons.ios_share_rounded,
            title: 'Export my data',
            subtitle: 'Demo PDF or spreadsheet summary',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            showChevron: true,
            onTap: onExport,
          ),
          const EcSoftDivider(),
          ProfileSettingRow(
            icon: Icons.history_rounded,
            title: 'Access log',
            subtitle: 'What happened on this phone',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            showChevron: true,
            onTap: onLog,
          ),
          const EcSoftDivider(),
          ProfileSettingRow(
            icon: Icons.restart_alt_rounded,
            title: 'Reset sample data',
            subtitle: 'Restore the four demo reports',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            showChevron: true,
            onTap: onReset,
          ),
          const EcSoftDivider(),
          ProfileSettingRow(
            icon: Icons.delete_outline_rounded,
            title: 'Delete local history',
            subtitle: 'Removes reports from this phone',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            showChevron: true,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

class ProfileDevicesPanel extends StatelessWidget {
  const ProfileDevicesPanel({
    super.key,
    required this.biometric,
    required this.onBiometric,
    required this.onOpen,
    required this.onDevice,
  });

  final bool biometric;
  final ValueChanged<bool> onBiometric;
  final VoidCallback onOpen;
  final ValueChanged<ProfileDevice> onDevice;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 4, 13, 4),
      child: Column(
        children: [
          ProfileToggleRow(
            icon: Icons.fingerprint_rounded,
            title: 'Device lock',
            subtitle: 'Ask for biometrics when opening Profile',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            value: biometric,
            onChanged: onBiometric,
          ),
          const EcSoftDivider(),
          const SizedBox(height: 7),
          for (var i = 0; i < ProfileSample.devices.length; i++)
            ProfileDeviceRow(
              device: ProfileSample.devices[i],
              last: i == ProfileSample.devices.length - 1,
              onTap: () => onDevice(ProfileSample.devices[i]),
            ),
          const SizedBox(height: 6),
          const EcSoftDivider(),
          const SizedBox(height: 4),
          ProfileSettingRow(
            icon: Icons.phonelink_lock_rounded,
            title: 'Manage devices',
            subtitle: 'Review sessions and remove access',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            showChevron: true,
            onTap: onOpen,
          ),
        ],
      ),
    );
  }
}

class ProfileAccessLogPanel extends StatelessWidget {
  const ProfileAccessLogPanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECENT ACCESS',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'On this phone only',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Open all',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < ProfileSample.accessLog.length; i++)
            ProfileAccessRow(
              entry: ProfileSample.accessLog[i],
              last: i == ProfileSample.accessLog.length - 1,
            ),
        ],
      ),
    );
  }
}

class ProfileAboutPanel extends StatelessWidget {
  const ProfileAboutPanel({
    super.key,
    required this.onLink,
    required this.onVersion,
  });

  final ValueChanged<ProfileAboutLink> onLink;
  final VoidCallback onVersion;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfilePanel(
          padding: const EdgeInsets.all(12),
          onTap: onVersion,
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: EcGradients.hero,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: EcShadows.greenGlow,
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'EmergenC Citizen',
                          style: EcTheme.smallStrong.copyWith(fontSize: 12),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: EcColors.amberSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'DEMO',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              letterSpacing: .5,
                              fontWeight: FontWeight.w800,
                              color: EcColors.amber800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Version 1.0.0 · sample build',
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
        const SizedBox(height: 8),
        ProfilePanel(
          padding: const EdgeInsets.fromLTRB(13, 8, 13, 8),
          child: Column(
            children: [
              for (var i = 0; i < ProfileSample.aboutLinks.length; i++)
                ProfileLinkRow(
                  link: ProfileSample.aboutLinks[i],
                  last: i == ProfileSample.aboutLinks.length - 1,
                  onTap: () => onLink(ProfileSample.aboutLinks[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileNotificationsPanel extends StatelessWidget {
  const ProfileNotificationsPanel({
    super.key,
    required this.onOpen,
    required this.onTest,
  });

  final VoidCallback onOpen;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.all(11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: EcColors.amberSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              size: 17,
              color: EcColors.amber800,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notification check',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                Text(
                  'A sample preview of what an alert looks like.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTest,
            child: Text(
              'Preview',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: EcColors.emerald700,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          EcPressable(
            onTap: onOpen,
            child: const Padding(
              padding: EdgeInsets.all(3),
              child: Icon(
                Icons.tune_rounded,
                size: 15,
                color: EcColors.mutedSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileEmergencyCard extends StatelessWidget {
  const ProfileEmergencyCard({super.key, required this.onCall});

  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onCall,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4A0D0A), Color(0xFF7A1712), Color(0xFFB42318)],
          ),
          borderRadius: BorderRadius.circular(EcRadius.lg),
          boxShadow: EcShadows.sosGlow,
        ),
        child: Row(
          children: [
            const EcSosPulse(size: 42),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency? Call 911.',
                    style: EcTheme.smallStrong.copyWith(
                      color: Colors.white,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'EmergenC is a second line, never the first.',
                    style: EcTheme.tiny.copyWith(
                      color: Colors.white.withValues(alpha: .78),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.call_rounded, size: 19, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class ProfileStorageDetails extends StatelessWidget {
  const ProfileStorageDetails({
    super.key,
    required this.used,
    required this.onOpen,
  });

  final double used;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'LOCAL STORAGE',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              Text(
                '${(used * 100).round()}% used',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: EcColors.emerald700,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: used,
              minHeight: 7,
              backgroundColor: EcColors.mint,
              valueColor: const AlwaysStoppedAnimation(EcColors.emerald600),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final slice in ProfileSample.dataSlices) ...[
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: slice.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 2),
                Text(slice.label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class ProfileHeadlinePanel extends StatelessWidget {
  const ProfileHeadlinePanel({
    super.key,
    required this.title,
    required this.body,
    required this.color,
    required this.soft,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String body;
  final Color color;
  final Color soft;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EcIconTile(icon: icon, color: color, soft: soft, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(
                    fontSize: 11,
                    color: color,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  body,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              size: 15,
              color: EcColors.mutedSoft,
            ),
        ],
      ),
    );
  }
}

class ProfileSecurityScore extends StatelessWidget {
  const ProfileSecurityScore({
    super.key,
    required this.score,
    required this.onOpen,
  });

  final double score;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('SECURITY', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
              const Spacer(),
              Text(
                '${(score * 100).round()} / 100',
                style: EcTheme.number.copyWith(
                  fontSize: 12,
                  color: EcColors.emerald700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: score,
              minHeight: 8,
              backgroundColor: EcColors.mint,
              valueColor: const AlwaysStoppedAnimation(EcColors.emerald600),
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.lock_rounded,
                size: 11,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Device lock is the missing step. It keeps local reports private.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ),
              Text(
                'Review',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: EcColors.emerald700,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProfileAboutHero extends StatelessWidget {
  const ProfileAboutHero({super.key, required this.onLicenses});

  final VoidCallback onLicenses;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: EcGradients.hero,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Row(
        children: [
          const EcLottie('shield', size: 44),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Built for the first five minutes',
                  style: EcTheme.smallStrong.copyWith(
                    color: Colors.white,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'A sample command center for citizens. Not an official LGU app.',
                  style: EcTheme.tiny.copyWith(
                    color: EcColors.heroMuted,
                    fontSize: 10.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          EcPressable(
            onTap: onLicenses,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.white.withValues(alpha: .14)),
              ),
              child: Text(
                'Licenses',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
