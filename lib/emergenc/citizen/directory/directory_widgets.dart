import 'package:flutter/material.dart';

import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import 'directory_models.dart';

class DirectorySectionTitle extends StatelessWidget {
  const DirectorySectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.bottom = 9,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow.toUpperCase(), style: EcTheme.eyebrow),
                const SizedBox(height: 3),
                Text(title, style: EcTheme.h2.copyWith(fontSize: 21)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: EcTheme.caption.copyWith(fontSize: 11),
                  ),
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

class DirectoryPanel extends StatelessWidget {
  const DirectoryPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(13),
    this.onTap,
    this.color,
    this.border = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null ? EcGradients.surface : null,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: border ? Border.all(color: EcColors.hairline) : null,
        boxShadow: EcShadows.soft,
      ),
      child: child,
    );
    return onTap == null ? panel : EcPressable(onTap: onTap, child: panel);
  }
}

class DirectoryHero extends StatelessWidget {
  const DirectoryHero({
    super.key,
    required this.onCall911,
    required this.onOffline,
  });

  final VoidCallback onCall911;
  final VoidCallback onOffline;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A0D0A), Color(0xFF7A1712), Color(0xFFB42318)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.sosGlow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -30,
            child: SizedBox(
              width: 130,
              height: 130,
              child: Opacity(
                opacity: .26,
                child: EcLottie('aurora', fill: true),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const EcSosPulse(size: 46),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Call 911 first',
                            style: EcTheme.h2.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'National emergency line · free · 24/7',
                            style: EcTheme.heroSub.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    EcSheenButton(
                      label: '911',
                      icon: Icons.call_rounded,
                      tone: EcButtonTone.lime,
                      expand: false,
                      height: 42,
                      onPressed: onCall911,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.download_done_rounded,
                      size: 11,
                      color: EcColors.lime,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'The sample directory works offline. Local numbers are set by the LGU.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          height: 1.35,
                          color: EcColors.heroMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    EcPressable(
                      onTap: onOffline,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .14),
                          ),
                        ),
                        child: Text(
                          'How?',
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DirectoryHotlineGrid extends StatelessWidget {
  const DirectoryHotlineGrid({super.key, required this.onCall});

  final ValueChanged<DirectoryHotline> onCall;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 2; i++) ...[
              Expanded(
                child: _HotlineTile(
                  hotline: DirectorySample.hotlines[i],
                  onTap: () => onCall(DirectorySample.hotlines[i]),
                ),
              ),
              if (i == 0) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 2; i < 4; i++) ...[
              Expanded(
                child: _HotlineTile(
                  hotline: DirectorySample.hotlines[i],
                  onTap: () => onCall(DirectorySample.hotlines[i]),
                ),
              ),
              if (i == 2) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }
}

class _HotlineTile extends StatelessWidget {
  const _HotlineTile({required this.hotline, required this.onTap});

  final DirectoryHotline hotline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: hotline.soft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(hotline.icon, size: 14, color: hotline.color),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotline.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                  ),
                  Text(
                    hotline.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            Text(
              hotline.number,
              style: EcTheme.number.copyWith(
                fontSize: 12,
                color: hotline.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DirectoryFilterChips extends StatelessWidget {
  const DirectoryFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final EcCluster? selected;
  final ValueChanged<EcCluster?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            selected: selected == null,
            color: EcColors.emerald700,
            onTap: () => onChanged(null),
          ),
          for (final cluster in EcCluster.values) ...[
            const SizedBox(width: 5),
            _FilterChip(
              label: cluster.shortLabel,
              selected: selected == cluster,
              color: cluster.color,
              icon: cluster.icon,
              onTap: () => onChanged(cluster),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white.withValues(alpha: .84),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? color : EcColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 10, color: selected ? Colors.white : color),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: EcTheme.label.copyWith(
                fontSize: 10.5,
                color: selected ? Colors.white : EcColors.inkSoft,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DirectoryGroupCard extends StatelessWidget {
  const DirectoryGroupCard({
    super.key,
    required this.group,
    required this.contacts,
    required this.onContact,
    required this.onGroup,
  });

  final DirectoryGroup group;
  final List<DirectoryContact> contacts;
  final ValueChanged<DirectoryContact> onContact;
  final VoidCallback onGroup;

  @override
  Widget build(BuildContext context) {
    if (contacts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EcIconTile(
                icon: group.icon,
                color: group.cluster.color,
                soft: group.cluster.soft,
                size: 34,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.title, style: EcTheme.h3.copyWith(fontSize: 14)),
                    Text(
                      group.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              EcPressable(
                onTap: onGroup,
                child: const Icon(
                  Icons.more_horiz_rounded,
                  size: 16,
                  color: EcColors.mutedSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          DirectoryPanel(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
            child: Column(
              children: [
                for (var i = 0; i < contacts.length; i++) ...[
                  DirectoryContactTile(
                    contact: contacts[i],
                    onTap: () => onContact(contacts[i]),
                  ),
                  if (i != contacts.length - 1) const EcSoftDivider(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DirectoryContactTile extends StatelessWidget {
  const DirectoryContactTile({
    super.key,
    required this.contact,
    required this.onTap,
  });

  final DirectoryContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: contact.cluster.soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                contact.emergency
                    ? Icons.sos_rounded
                    : Icons.account_balance_rounded,
                size: 15,
                color: contact.cluster.color,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          contact.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11),
                        ),
                      ),
                      if (contact.verified) ...[
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.verified_rounded,
                          size: 10,
                          color: EcColors.emerald500,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${contact.number} · ${contact.hours}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: contact.cluster.color.withValues(alpha: .10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.call_rounded,
                size: 13,
                color: contact.cluster.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DirectoryTipCard extends StatelessWidget {
  const DirectoryTipCard({super.key, required this.tip});

  final DirectoryTip tip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EcIconTile(
            icon: tip.icon,
            color: tip.color,
            soft: tip.soft,
            size: 27,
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
                const SizedBox(height: 1),
                Text(
                  tip.body,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DirectoryTrustPanel extends StatelessWidget {
  const DirectoryTrustPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return DirectoryPanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 13,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 4),
              Text(
                'How to read this directory',
                style: EcTheme.smallStrong.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final row in DirectorySample.trustRows)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 9,
                    color: EcColors.emerald500,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(row, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class DirectoryFooter extends StatelessWidget {
  const DirectoryFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'No real contact numbers are shown. All local fields are placeholders set by the LGU. '
          'In an emergency, call 911.',
          textAlign: TextAlign.center,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            color: EcColors.mutedSoft,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Sample directory · stored locally · demo build',
          textAlign: TextAlign.center,
          style: EcTheme.tiny.copyWith(fontSize: 10.5, color: EcColors.mutedSoft),
        ),
      ],
    );
  }
}
