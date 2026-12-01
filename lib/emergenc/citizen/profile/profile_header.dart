import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_headers.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'profile_models.dart';
import 'profile_painters.dart';
import 'profile_widgets.dart';

class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({
    super.key,
    required this.onSettings,
    required this.onShare,
    this.initials = 'KA',
    this.subtitle = 'Emergency identity & preferences',
  });

  final VoidCallback onSettings;
  final VoidCallback onShare;
  final String initials;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return EcScreenHeader(
      leading: EcAvatar(
        label: initials,
        size: 46,
        badge: Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: EcColors.emerald500,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 8,
            color: Colors.white,
          ),
        ),
      ),
      eyebrow: 'Your account',
      title: 'Profile',
      subtitle: subtitle,
      actions: [
        EcIconCircleButton(icon: Icons.ios_share_rounded, onTap: onShare),
        EcIconCircleButton(icon: Icons.settings_outlined, onTap: onSettings),
      ],
    );
  }
}

class ProfileIdentityHero extends StatelessWidget {
  const ProfileIdentityHero({
    super.key,
    required this.progress,
    required this.name,
    required this.initials,
    required this.phone,
    required this.savedCount,
    required this.iceCount,
    required this.onEdit,
  });

  final double progress;
  final String name;
  final String initials;
  final String phone;
  final int savedCount;
  final int iceCount;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.heroDeep,
        borderRadius: BorderRadius.circular(EcRadius.hero),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: const ProfilePatternPainter()),
          ),
          Positioned.fill(
            child: CustomPaint(painter: const ProfileContourPainter()),
          ),
          Positioned(
            right: -30,
            top: -24,
            child: SizedBox(
              width: 130,
              height: 130,
              child: Opacity(opacity: .25, child: EcLottie('halo', fill: true)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcPressable(
                      onTap: onEdit,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 66,
                            height: 66,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  EcColors.emerald500,
                                  EcColors.emerald900,
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: .20),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontFamily: EcTheme.headingFamily,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: EcColors.lime,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.verified_rounded,
                                size: 11,
                                color: EcColors.emerald900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.h2.copyWith(
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.call_rounded,
                                size: 11,
                                color: EcColors.heroMuted,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  phone.isEmpty ? 'Add emergency phone' : phone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EcTheme.heroSub.copyWith(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            runSpacing: 4,
                            children: [
                              EcPill(
                                label: 'VERIFIED',
                                color: EcColors.emerald900,
                                soft: EcColors.lime,
                                icon: Icons.badge_rounded,
                                fontSize: 10.5,
                              ),
                              EcPill(
                                label: 'DEMO',
                                color: EcColors.amber800,
                                soft: EcColors.amberSoft,
                                fontSize: 10.5,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    _HeroCompleteness(progress: progress),
                  ],
                ),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  child: Row(
                    children: [
                      _HeroStat(value: '$savedCount', label: 'Saved'),
                      _divider(),
                      _HeroStat(value: '$iceCount', label: 'ICE'),
                      _divider(),
                      _HeroStat(
                        value: '${(progress * 100).round()}%',
                        label: 'ID',
                      ),
                      const Spacer(),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: EcColors.lime.withValues(alpha: .14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          size: 15,
                          color: EcColors.lime,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 11,
                      color: EcColors.lime,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Stored on this device. Shared only when you confirm.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          height: 1.35,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 24,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    color: Colors.white.withValues(alpha: .14),
  );
}

class _HeroCompleteness extends StatelessWidget {
  const _HeroCompleteness({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 64,
      child: CustomPaint(
        painter: ProfileCompletenessPainter(
          value: progress,
          color: EcColors.lime,
          track: Colors.white.withValues(alpha: .14),
          stroke: 6,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(progress * 100).round()}%',
                style: EcTheme.number.copyWith(
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
              Text(
                'ready',
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  color: EcColors.heroMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: EcTheme.number.copyWith(fontSize: 17, color: Colors.white),
        ),
        Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            color: EcColors.heroMuted,
          ),
        ),
      ],
    );
  }
}

class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({super.key, this.onStat});

  final ValueChanged<ProfileStat>? onStat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 2; i++) ...[
              Expanded(
                child: ProfileStatTile(
                  stat: ProfileSample.stats[i],
                  onTap: onStat == null
                      ? null
                      : () => onStat!(ProfileSample.stats[i]),
                ),
              ),
              if (i == 0) const SizedBox(width: 7),
            ],
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (var i = 2; i < 4; i++) ...[
              Expanded(
                child: ProfileStatTile(
                  stat: ProfileSample.stats[i],
                  onTap: onStat == null
                      ? null
                      : () => onStat!(ProfileSample.stats[i]),
                ),
              ),
              if (i == 2) const SizedBox(width: 7),
            ],
          ],
        ),
      ],
    );
  }
}

class ProfileQuickActions extends StatelessWidget {
  const ProfileQuickActions({
    super.key,
    required this.onDirectory,
    required this.onSaved,
    required this.onWelfare,
    required this.onAlerts,
  });

  final VoidCallback onDirectory;
  final VoidCallback onSaved;
  final VoidCallback onWelfare;
  final VoidCallback onAlerts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileSectionTitle(
          eyebrow: 'Shortcuts',
          title: 'Your tools',
          bottom: 8,
        ),
        Row(
          children: [
            Expanded(
              child: _ProfileQuickTile(
                icon: Icons.contact_phone_rounded,
                title: 'Directory',
                subtitle: 'Hospitals & hotlines',
                color: EcColors.blue800,
                soft: EcColors.blueSoft,
                onTap: onDirectory,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: _ProfileQuickTile(
                icon: Icons.bookmark_rounded,
                title: 'Saved care',
                subtitle: 'Your shortlist',
                color: EcColors.emerald700,
                soft: EcColors.mint,
                onTap: onSaved,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: _ProfileQuickTile(
                icon: Icons.volunteer_activism_rounded,
                title: 'Mental health',
                subtitle: 'Restricted',
                color: EcColors.violet,
                soft: EcColors.violetSoft,
                onTap: onWelfare,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: _ProfileQuickTile(
                icon: Icons.notifications_active_rounded,
                title: 'Alerts',
                subtitle: 'Health advisories',
                color: EcColors.fire,
                soft: EcColors.fireSoft,
                onTap: onAlerts,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileQuickTile extends StatelessWidget {
  const _ProfileQuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            EcIconTile(icon: icon, color: color, soft: soft, size: 30),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileBadgesStrip extends StatelessWidget {
  const ProfileBadgesStrip({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ProfileSectionTitle(
                eyebrow: 'Milestones',
                title: 'Small wins',
                bottom: 0,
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
                'See all',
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
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: ProfileSample.badges.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) => ProfileBadgeTile(
              badge: ProfileSample.badges[index],
              onTap: onOpen,
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileStorageCard extends StatelessWidget {
  const ProfileStorageCard({
    super.key,
    required this.used,
    required this.onOpen,
  });

  final double used;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final slices = [
      for (final slice in ProfileSample.dataSlices)
        ProfileStorageSlice(amount: slice.amount, color: slice.color),
    ];
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      onTap: onOpen,
      child: Row(
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: CustomPaint(
              painter: ProfileStoragePainter(slices: slices, thickness: 11),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(used * 100).round()}%',
                      style: EcTheme.number.copyWith(
                        fontSize: 13,
                        color: EcColors.ink,
                      ),
                    ),
                    Text('demo', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(child: ProfileDataLegend()),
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

class ProfileIdentityChecklist extends StatelessWidget {
  const ProfileIdentityChecklist({
    super.key,
    required this.onToggle,
    required this.onOpen,
  });

  final ValueChanged<ProfileChecklistItem> onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final done = ProfileSample.checklist.where((item) => item.done).length;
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
                      'SETUP CHECKLIST',
                      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$done of ${ProfileSample.checklist.length} done',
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
                  'Review',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          for (final item in ProfileSample.checklist)
            ProfileCheckRow(item: item, onTap: () => onToggle(item)),
        ],
      ),
    );
  }
}

class ProfileTipStrip extends StatelessWidget {
  const ProfileTipStrip({super.key, required this.index, required this.onNext});

  final int index;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return ProfileTipCard(
      tip: ProfileSample.tips[index % ProfileSample.tips.length],
      index: index % ProfileSample.tips.length,
      count: ProfileSample.tips.length,
      onNext: onNext,
    );
  }
}

class ProfileDeviceRow extends StatelessWidget {
  const ProfileDeviceRow({
    super.key,
    required this.device,
    this.last = false,
    this.onTap,
  });

  final ProfileDevice device;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 8),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: device.current ? EcColors.mint : EcColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                device.icon,
                size: 15,
                color: device.current ? EcColors.emerald700 : EcColors.muted,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          device.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                      ),
                      if (device.current)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: EcColors.mint,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'THIS DEVICE',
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
                  Text(
                    '${device.detail} · ${device.lastSeen}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            Icon(
              device.trusted
                  ? Icons.verified_user_rounded
                  : Icons.help_outline_rounded,
              size: 13,
              color: device.trusted ? EcColors.emerald500 : EcColors.mutedSoft,
            ),
          ],
        ),
      ),
    );
  }
}
