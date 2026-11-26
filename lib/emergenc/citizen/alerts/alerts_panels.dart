import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'alerts_models.dart';
import 'alerts_widgets.dart';

class AlertsPreferencesPanel extends StatelessWidget {
  const AlertsPreferencesPanel({
    super.key,
    required this.officialPush,
    required this.nearbyPush,
    required this.quietHours,
    required this.criticalAlways,
    required this.sound,
    required this.onOfficial,
    required this.onNearby,
    required this.onQuiet,
    required this.onCritical,
    required this.onSound,
    required this.onMore,
  });

  final bool officialPush;
  final bool nearbyPush;
  final bool quietHours;
  final bool criticalAlways;
  final bool sound;
  final ValueChanged<bool> onOfficial;
  final ValueChanged<bool> onNearby;
  final ValueChanged<bool> onQuiet;
  final ValueChanged<bool> onCritical;
  final ValueChanged<bool> onSound;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 4, 13, 4),
      child: Column(
        children: [
          AlertsToggleRow(
            icon: Icons.verified_rounded,
            title: 'Official advisories',
            subtitle: 'LGU and CDRRMO broadcasts',
            value: officialPush,
            onChanged: onOfficial,
          ),
          const EcSoftDivider(),
          AlertsToggleRow(
            icon: Icons.radar_rounded,
            title: 'Nearby incidents',
            subtitle: 'Anonymized reports within your city',
            value: nearbyPush,
            onChanged: onNearby,
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
          ),
          const EcSoftDivider(),
          AlertsToggleRow(
            icon: Icons.crisis_alert_rounded,
            title: 'Critical alerts always',
            subtitle: 'Even during quiet hours',
            value: criticalAlways,
            onChanged: onCritical,
            color: EcColors.sos,
            soft: EcColors.sosSoft,
          ),
          const EcSoftDivider(),
          AlertsToggleRow(
            icon: Icons.bedtime_outlined,
            title: 'Quiet hours',
            subtitle: 'Mute non-critical alerts overnight',
            value: quietHours,
            onChanged: onQuiet,
            color: EcColors.violet,
            soft: EcColors.violetSoft,
          ),
          const EcSoftDivider(),
          AlertsToggleRow(
            icon: Icons.volume_up_rounded,
            title: 'Sound',
            subtitle: 'A short tone for new advisories',
            value: sound,
            onChanged: onSound,
            color: EcColors.amber800,
            soft: EcColors.amberSoft,
          ),
          const SizedBox(height: 4),
          EcPressable(
            onTap: onMore,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'More notification settings',
                    style: EcTheme.label.copyWith(
                      fontSize: 10.5,
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 12,
                    color: EcColors.emerald700,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsToggleRow extends StatelessWidget {
  const AlertsToggleRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          EcIconTile(icon: icon, color: color, soft: soft, size: 30),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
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

class AlertsChecklistPanel extends StatelessWidget {
  const AlertsChecklistPanel({super.key, required this.onToggle});

  final ValueChanged<AlertChecklistItem> onToggle;

  @override
  Widget build(BuildContext context) {
    final done = AlertsSample.checklist.where((item) => item.done).length;
    final progress = done / AlertsSample.checklist.length;
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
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
                      'HOUSEHOLD CHECK',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$done of ${AlertsSample.checklist.length} ready',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              EcPill(
                label: '${(progress * 100).round()}%',
                color: progress >= .75
                    ? EcColors.emerald700
                    : EcColors.amber800,
                soft: progress >= .75 ? EcColors.mint : EcColors.amberSoft,
                fontSize: 10.5,
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: EcColors.mint,
              valueColor: AlwaysStoppedAnimation(
                progress >= .75 ? EcColors.emerald600 : EcColors.amber,
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (final item in AlertsSample.checklist)
            AlertsCheckRow(item: item, onTap: () => onToggle(item)),
          const SizedBox(height: 2),
          Text(
            'A sample checklist. Your barangay may publish a different one.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class AlertsTimelinePanel extends StatelessWidget {
  const AlertsTimelinePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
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
                      'LATEST ADVISORY',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Road clearing · Sanghan',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const AlertsLevelPill(level: AlertLevel.watch, fontSize: 10.5),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < AlertsSample.timeline.length; i++)
            AlertsTimelineRow(
              entry: AlertsSample.timeline[i],
              last: i == AlertsSample.timeline.length - 1,
            ),
          const SizedBox(height: 3),
          Text(
            'Times are illustrative. Follow the LGU for the real schedule.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class AlertsSourcesPanel extends StatelessWidget {
  const AlertsSourcesPanel({
    super.key,
    required this.onOpen,
    required this.onSource,
  });

  final VoidCallback onOpen;
  final ValueChanged<AlertSourceDesk> onSource;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SAMPLE SOURCES',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Who this feed relays',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 26),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'See all',
                  style: EcTheme.label.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          for (var i = 0; i < AlertsSample.desks.length; i++)
            if (i < 4)
              EcPressable(
                onTap: () => onSource(AlertsSample.desks[i]),
                child: AlertsDeskRow(desk: AlertsSample.desks[i], last: i == 3),
              ),
          const SizedBox(height: 5),
          const EcSoftDivider(),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 12,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Official sources carry a verified mark. Citizen reports do not.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AlertsHistoryPanel extends StatelessWidget {
  const AlertsHistoryPanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECENT HISTORY',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'What already passed',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 26),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Open all',
                  style: EcTheme.label.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < AlertsSample.history.length; i++)
            AlertsHistoryRow(
              entry: AlertsSample.history[i],
              last: i == AlertsSample.history.length - 1,
            ),
        ],
      ),
    );
  }
}

class AlertsContactsPanel extends StatelessWidget {
  const AlertsContactsPanel({super.key, required this.onCall});

  final ValueChanged<Map<String, String>> onCall;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'EMERGENCY CONTACTS',
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const Spacer(),
              Text(
                'sample numbers',
                style: EcTheme.tiny.copyWith(fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < AlertsSample.contacts.length; i++)
            if (i < 4)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: EcPressable(
                  onTap: () => onCall(AlertsSample.contacts[i]),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: _contactColor(
                            AlertsSample.contacts[i]['kind'] ?? '',
                          ).withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          _contactIcon(AlertsSample.contacts[i]['kind'] ?? ''),
                          size: 14,
                          color: _contactColor(
                            AlertsSample.contacts[i]['kind'] ?? '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AlertsSample.contacts[i]['name'] ?? 'Desk',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.smallStrong.copyWith(fontSize: 11),
                            ),
                            Text(
                              AlertsSample.contacts[i]['detail'] ?? '',
                              style: EcTheme.tiny.copyWith(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: EcColors.mint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          AlertsSample.contacts[i]['number'] ?? '',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: EcColors.emerald700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          Text(
            'Numbers are placeholders unless set by the LGU.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  IconData _contactIcon(String kind) => switch (kind) {
    'fire' => Icons.local_fire_department_rounded,
    'peace' => Icons.shield_rounded,
    'medical' => Icons.medical_services_rounded,
    'disaster' => Icons.thunderstorm_rounded,
    _ => Icons.call_rounded,
  };

  Color _contactColor(String kind) => switch (kind) {
    'fire' => EcColors.fire,
    'peace' => EcColors.peace,
    'medical' => EcColors.med,
    'disaster' => EcColors.disaster,
    _ => EcColors.sos,
  };
}

class AlertsSafetyPanel extends StatelessWidget {
  const AlertsSafetyPanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EcLottie('shield', size: 42),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safety in plain language',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Four things to remember when an alert arrives.',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: const [
              AlertsSafetyChip(
                icon: Icons.verified_rounded,
                label: 'Verify the source',
                color: EcColors.emerald700,
                soft: EcColors.mint,
              ),
              AlertsSafetyChip(
                icon: Icons.night_shelter_rounded,
                label: 'Know two exits',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
              ),
              AlertsSafetyChip(
                icon: Icons.phone_in_talk_rounded,
                label: 'Call 911 first',
                color: EcColors.sos,
                soft: EcColors.sosSoft,
              ),
              AlertsSafetyChip(
                icon: Icons.groups_rounded,
                label: 'Check on neighbors',
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AlertsSafetyChip extends StatelessWidget {
  const AlertsSafetyChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: .12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsNotificationPreview extends StatelessWidget {
  const AlertsNotificationPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: EcColors.emerald900,
        borderRadius: BorderRadius.circular(EcRadius.md),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  gradient: EcGradients.hero,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.add_location_alt_rounded,
                  size: 11,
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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
    );
  }
}

class AlertsQuietHoursPanel extends StatelessWidget {
  const AlertsQuietHoursPanel({
    super.key,
    required this.start,
    required this.end,
    required this.onEdit,
  });

  final String start;
  final String end;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      onTap: onEdit,
      child: Row(
        children: [
          const Icon(Icons.bedtime_rounded, size: 17, color: EcColors.violet),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quiet hours',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                Text(
                  '$start to $end · critical alerts still arrive',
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
    );
  }
}

class AlertsAboutCard extends StatelessWidget {
  const AlertsAboutCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AlertsPanel(
      padding: const EdgeInsets.all(11),
      onTap: onOpen,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: EcGradients.hero,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.health_and_safety_rounded,
              size: 17,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About this feed',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                Text(
                  'Sources, limits and how to verify.',
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          Text(
            'DEMO',
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              letterSpacing: .6,
              fontWeight: FontWeight.w800,
              color: EcColors.amber800,
            ),
          ),
        ],
      ),
    );
  }
}
