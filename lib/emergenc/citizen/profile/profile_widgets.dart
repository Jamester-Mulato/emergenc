import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'profile_models.dart';
import 'profile_painters.dart';

class ProfileSectionTitle extends StatelessWidget {
  const ProfileSectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.top = 0,
    this.bottom = 9,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: bottom),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow.toUpperCase(), style: EcTheme.eyebrow),
                const SizedBox(height: 4),
                Text(title, style: EcTheme.h2.copyWith(fontSize: 22)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: EcTheme.caption),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class ProfilePanel extends StatelessWidget {
  const ProfilePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(13),
    this.radius = EcRadius.lg,
    this.color,
    this.border = false,
    this.onTap,
    this.shadow,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final bool border;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null ? EcGradients.surface : null,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: EcColors.hairline) : null,
        boxShadow: shadow ?? EcShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? panel : EcPressable(onTap: onTap, child: panel);
  }
}

class ProfileStatTile extends StatelessWidget {
  const ProfileStatTile({super.key, required this.stat, this.onTap});

  final ProfileStat stat;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcIconTile(
                icon: stat.icon,
                color: stat.color,
                soft: stat.soft,
                size: 26,
                radius: 9,
              ),
              const Spacer(),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: stat.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            stat.value,
            style: EcTheme.number.copyWith(fontSize: 18, color: EcColors.ink),
          ),
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
    return onTap == null ? tile : EcPressable(onTap: onTap, child: tile);
  }
}

class ProfileCheckRow extends StatelessWidget {
  const ProfileCheckRow({super.key, required this.item, required this.onTap});

  final ProfileChecklistItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: item.done ? EcColors.mint : EcColors.surface2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: item.done ? EcColors.emerald200 : EcColors.border,
                ),
              ),
              child: Icon(
                item.done ? Icons.check_rounded : item.icon,
                size: 14,
                color: item.done ? EcColors.emerald700 : EcColors.muted,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 11.5,
                      color: item.done ? EcColors.muted : EcColors.inkSoft,
                      decoration: item.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    item.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            Text(
              item.done ? 'Done' : 'Add',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: item.done ? EcColors.emerald600 : EcColors.amber800,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              item.done
                  ? Icons.check_circle_rounded
                  : Icons.arrow_forward_rounded,
              size: 13,
              color: item.done ? EcColors.emerald500 : EcColors.amber800,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileMemberRow extends StatelessWidget {
  const ProfileMemberRow({
    super.key,
    required this.member,
    this.last = false,
    this.onTap,
  });

  final ProfileHouseholdMember member;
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
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: member.color.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  member.relation == 'You'
                      ? 'KA'
                      : (member.name.isNotEmpty
                            ? member.name.substring(0, 1)
                            : '?'),
                  style: TextStyle(
                    fontFamily: EcTheme.headingFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: member.color,
                  ),
                ),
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
                          member.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                        ),
                      ),
                      Text(
                        member.age,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${member.relation} · ${member.note}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.medical_information_outlined,
                        size: 9,
                        color: EcColors.mutedSoft,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          member.medical,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileContactRow extends StatelessWidget {
  const ProfileContactRow({
    super.key,
    required this.contact,
    this.last = false,
    this.onTap,
  });

  final ProfileContact contact;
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
                color: contact.primary ? EcColors.mint : EcColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                contact.primary
                    ? Icons.star_rounded
                    : Icons.contact_phone_rounded,
                size: 15,
                color: contact.primary ? EcColors.emerald700 : EcColors.muted,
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
                          contact.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                        ),
                      ),
                      if (contact.verified)
                        const Icon(
                          Icons.verified_rounded,
                          size: 11,
                          color: EcColors.emerald500,
                        ),
                    ],
                  ),
                  Text(
                    '${contact.relation} · ${contact.number}',
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            if (contact.primary)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: EcColors.mint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'Primary',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.emerald700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileSettingRow extends StatelessWidget {
  const ProfileSettingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.soft,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color soft;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            if (trailing != null)
              trailing!
            else if (showChevron)
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: EcColors.mutedSoft,
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileToggleRow extends StatelessWidget {
  const ProfileToggleRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.soft,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color soft;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class ProfileAccessRow extends StatelessWidget {
  const ProfileAccessRow({super.key, required this.entry, this.last = false});

  final ProfileAccessEntry entry;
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
              decoration: BoxDecoration(
                color: entry.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(entry.icon, size: 12, color: entry.color),
            ),
            if (!last)
              Container(width: 1.4, height: 22, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 11),
                      ),
                    ),
                    Text(
                      entry.time,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  entry.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileBadgeTile extends StatelessWidget {
  const ProfileBadgeTile({super.key, required this.badge, this.onTap});

  final ProfileBadgeItem badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        decoration: BoxDecoration(
          color: badge.earned
              ? Colors.white.withValues(alpha: .86)
              : Colors.white.withValues(alpha: .48),
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(
            color: badge.earned ? EcColors.hairline : EcColors.border,
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: CustomPaint(
                painter: ProfileBadgePainter(
                  earned: badge.earned,
                  color: badge.color,
                ),
                child: Center(
                  child: Icon(
                    badge.icon,
                    size: 19,
                    color: badge.earned ? badge.color : EcColors.mutedSoft,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              badge.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: EcTheme.smallStrong.copyWith(
                fontSize: 10.5,
                color: badge.earned ? EcColors.ink : EcColors.mutedSoft,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              badge.earned ? 'Earned' : 'Locked',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: badge.earned ? badge.color : EcColors.mutedSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileDataLegend extends StatelessWidget {
  const ProfileDataLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final slice in ProfileSample.dataSlices)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: slice.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    slice.label,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ),
                Text(
                  slice.value,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    color: EcColors.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ProfileTipCard extends StatelessWidget {
  const ProfileTipCard({
    super.key,
    required this.tip,
    required this.index,
    required this.count,
    required this.onNext,
  });

  final ProfileTip tip;
  final int index;
  final int count;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: tip.soft,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: tip.color.withValues(alpha: .12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(tip.icon, size: 19, color: tip.color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'GOOD TO KNOW',
                      style: EcTheme.eyebrow.copyWith(
                        fontSize: 10.5,
                        color: tip.color,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${index + 1} / $count',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                AnimatedSwitcher(
                  duration: EcMotion.standard,
                  child: Column(
                    key: ValueKey(tip.title),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.title,
                        style: EcTheme.smallStrong.copyWith(
                          fontSize: 11.5,
                          color: tip.color,
                        ),
                      ),
                      const SizedBox(height: 1),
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
                const SizedBox(height: 5),
                EcPressable(
                  onTap: onNext,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Next tip',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: tip.color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 11,
                        color: tip.color,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileLinkRow extends StatelessWidget {
  const ProfileLinkRow({
    super.key,
    required this.link,
    this.last = false,
    this.onTap,
  });

  final ProfileAboutLink link;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 7),
        child: Row(
          children: [
            EcIconTile(
              icon: link.icon,
              color: link.color,
              soft: link.soft,
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    link.title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11),
                  ),
                  Text(
                    link.subtitle,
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
    );
  }
}

class ProfileSecurityCard extends StatelessWidget {
  const ProfileSecurityCard({
    super.key,
    required this.score,
    required this.onOpen,
  });

  final double score;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pct = (score * 100).round();
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      onTap: onOpen,
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 58,
            child: CustomPaint(
              painter: ProfileShieldPainter(value: score),
              child: Center(
                child: Text(
                  '$pct',
                  style: EcTheme.number.copyWith(
                    fontSize: 13.5,
                    color: EcColors.emerald800,
                  ),
                ),
              ),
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
                      'Privacy shield',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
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
                        'LOCAL',
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          letterSpacing: .5,
                          fontWeight: FontWeight.w800,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  score >= .75
                      ? 'Your defaults are conservative. Keep the device lock on.'
                      : 'A few protections are still off. Review them.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _MiniCheck(label: 'Anonymous', on: true),
                    const SizedBox(width: 5),
                    _MiniCheck(label: 'Location', on: false),
                    const SizedBox(width: 5),
                    _MiniCheck(label: 'Lock', on: false),
                  ],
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

class _MiniCheck extends StatelessWidget {
  const _MiniCheck({required this.label, required this.on});

  final String label;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          on ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 9,
          color: on ? EcColors.emerald500 : EcColors.mutedSoft,
        ),
        const SizedBox(width: 2),
        Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

class ProfileCompletionCard extends StatelessWidget {
  const ProfileCompletionCard({
    super.key,
    required this.progress,
    required this.onOpen,
  });

  final double progress;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return ProfilePanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      onTap: onOpen,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(
              painter: ProfileCompletenessPainter(
                value: progress,
                color: EcColors.emerald600,
                track: EcColors.mint,
                stroke: 6,
              ),
              child: Center(
                child: Text(
                  '$pct%',
                  style: EcTheme.number.copyWith(
                    fontSize: 12,
                    color: EcColors.ink,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile completeness',
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(
                  pct >= 90
                      ? 'Everything important is ready.'
                      : 'Add household members and a device lock.',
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

class ProfileFooter extends StatelessWidget {
  const ProfileFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfilePanel(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EcLottie('shield', size: 38),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sample data for design preview',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'This build uses fictional reports, offices and contacts. '
                      'Statuses marked Demo are illustrations, not LGU acknowledgments. '
                      'In a real emergency, call 911.',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'EmergenC Citizen · 1.0.0 · demo build',
          textAlign: TextAlign.center,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            color: EcColors.mutedSoft,
          ),
        ),
      ],
    );
  }
}
