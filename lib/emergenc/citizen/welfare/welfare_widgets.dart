import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'welfare_models.dart';

class WelfareSectionTitle extends StatelessWidget {
  const WelfareSectionTitle({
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

class WelfarePanel extends StatelessWidget {
  const WelfarePanel({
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

class WelfareHero extends StatelessWidget {
  const WelfareHero({super.key, required this.onExit});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A1148), Color(0xFF4C1D95), Color(0xFF7E22CE)],
        ),
        borderRadius: BorderRadius.circular(EcRadius.hero),
        boxShadow: [
          BoxShadow(
            color: EcColors.welfare.withValues(alpha: .28),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: .22,
                child: EcLottie('shield', fill: true),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EcPill(
                      label: 'PRIVATE BY DEFAULT',
                      color: EcColors.welfare,
                      soft: Colors.white.withValues(alpha: .92),
                      fontSize: 10.5,
                      icon: Icons.lock_rounded,
                    ),
                    const Spacer(),
                    EcPressable(
                      onTap: onExit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .16),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.close_rounded,
                              size: 10,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'Quick exit',
                              style: EcTheme.tiny.copyWith(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'You are in\nthe right place.',
                  style: EcTheme.heroTitle.copyWith(
                    fontSize: 27,
                    height: 1.04,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  width: 270,
                  child: Text(
                    'Reports here go to trained welfare desks — not to neighbors, '
                    'not to the public feed.',
                    style: EcTheme.heroSub.copyWith(fontSize: 11, height: 1.45),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const _HeroNote(
                      icon: Icons.visibility_off_rounded,
                      label: 'Anonymous',
                    ),
                    const SizedBox(width: 8),
                    const _HeroNote(
                      icon: Icons.delete_outline_rounded,
                      label: 'No draft kept',
                    ),
                    const Spacer(),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .10),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        size: 12,
                        color: Colors.white,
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

class _HeroNote extends StatelessWidget {
  const _HeroNote({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 10, color: EcColors.heroMuted),
        const SizedBox(width: 3),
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

class WelfarePathCard extends StatelessWidget {
  const WelfarePathCard({super.key, required this.path, required this.onTap});

  final WelfarePath path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: EcColors.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            EcIconTile(
              icon: path.icon,
              color: path.color,
              soft: path.soft,
              size: 38,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          path.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 12),
                        ),
                      ),
                      if (path.twoDesks)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: EcColors.sosSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '2 DESKS',
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              letterSpacing: .4,
                              fontWeight: FontWeight.w800,
                              color: EcColors.sosDeep,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    path.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    path.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: path.color,
                      height: 1.35,
                    ),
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
      ),
    );
  }
}

class WelfareStepRow extends StatelessWidget {
  const WelfareStepRow({super.key, required this.step, this.last = false});

  final WelfareStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: EcColors.welfareSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  step.number,
                  style: EcTheme.number.copyWith(
                    fontSize: 10.5,
                    color: EcColors.welfare,
                  ),
                ),
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 26, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 1),
                Text(
                  step.body,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class WelfareSafetyPlanPanel extends StatelessWidget {
  const WelfareSafetyPlanPanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return WelfarePanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.health_and_safety_rounded,
                size: 14,
                color: EcColors.welfare,
              ),
              const SizedBox(width: 4),
              Text(
                'A small safety plan',
                style: EcTheme.smallStrong.copyWith(fontSize: 11),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in WelfareSample.safetyPlan.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.icon, size: 10, color: item.color),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${item.title} — ${item.body}',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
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

class WelfareContactMethodPanel extends StatelessWidget {
  const WelfareContactMethodPanel({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return WelfarePanel(
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
      child: Column(
        children: [
          for (var i = 0; i < WelfareSample.contactMethods.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: EcPressable(
                onTap: () => onSelect(i),
                child: Row(
                  children: [
                    Icon(
                      WelfareSample.contactMethods[i].icon,
                      size: 14,
                      color: selected == i ? EcColors.welfare : EcColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            WelfareSample.contactMethods[i].title,
                            style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                          ),
                          Text(
                            WelfareSample.contactMethods[i].detail,
                            style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected == i
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 15,
                      color: selected == i
                          ? EcColors.welfare
                          : EcColors.mutedSoft,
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

class WelfareResourceRow extends StatelessWidget {
  const WelfareResourceRow({
    super.key,
    required this.resource,
    this.last = false,
  });

  final WelfareResource resource;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 7),
      child: Row(
        children: [
          EcIconTile(
            icon: resource.icon,
            color: resource.color,
            soft: resource.soft,
            size: 28,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                ),
                Text(
                  resource.detail,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          Icon(
            Icons.lock_rounded,
            size: 10,
            color: resource.color.withValues(alpha: .55),
          ),
        ],
      ),
    );
  }
}

class WelfareRightsPanel extends StatelessWidget {
  const WelfareRightsPanel({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return WelfarePanel(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 13,
                color: EcColors.welfare,
              ),
              const SizedBox(width: 4),
              Text(
                'Your rights here',
                style: EcTheme.smallStrong.copyWith(fontSize: 11),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: EcColors.mutedSoft,
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final right in WelfareSample.rights.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 9,
                    color: EcColors.welfare,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${right.title} — ${right.body}',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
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

class WelfareOfficeRow extends StatelessWidget {
  const WelfareOfficeRow({
    super.key,
    required this.name,
    required this.role,
    required this.color,
    required this.soft,
    this.last = false,
  });

  final String name;
  final String role;
  final Color color;
  final Color soft;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 7),
      child: Row(
        children: [
          EcIconTile(
            icon: Icons.account_balance_rounded,
            color: color,
            soft: soft,
            size: 32,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: EcTheme.smallStrong.copyWith(fontSize: 11)),
                Text(role, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          Icon(
            Icons.lock_rounded,
            size: 12,
            color: color.withValues(alpha: .55),
          ),
        ],
      ),
    );
  }
}

class WelfareFooter extends StatelessWidget {
  const WelfareFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Demo only. No real caseworker is contacted. '
      'In an emergency, call 911.',
      textAlign: TextAlign.center,
      style: EcTheme.tiny.copyWith(
        fontSize: 10.5,
        color: EcColors.mutedSoft,
        height: 1.55,
      ),
    );
  }
}

class WelfareSendBar extends StatelessWidget {
  const WelfareSendBar({
    super.key,
    required this.sending,
    required this.onSend,
  });

  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .96),
        border: const Border(top: BorderSide(color: EcColors.hairline)),
        boxShadow: EcShadows.floatNav,
      ),
      child: EcSheenButton(
        label: sending ? 'Sending…' : 'Send discreetly',
        icon: Icons.lock_rounded,
        onPressed: sending ? null : onSend,
        tone: EcButtonTone.primary,
        height: 52,
      ),
    );
  }
}
