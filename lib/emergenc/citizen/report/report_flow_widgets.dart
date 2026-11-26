import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'report_flow_models.dart';

class FlowSectionHeading extends StatelessWidget {
  const FlowSectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.top = 0,
    this.bottom = 8,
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
                Text(title, style: EcTheme.h2.copyWith(fontSize: 21)),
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

class FlowPanel extends StatelessWidget {
  const FlowPanel({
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

class FlowStepRail extends StatelessWidget {
  const FlowStepRail({super.key, required this.step, required this.labels});

  final int step;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: EcMotion.standard,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? EcColors.emerald600 : EcColors.mintDeep,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    AnimatedContainer(
                      duration: EcMotion.standard,
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= step
                            ? EcColors.emerald600
                            : EcColors.mintDeep,
                      ),
                      child: i < step
                          ? const Icon(
                              Icons.check_rounded,
                              size: 9,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: i <= step
                              ? EcColors.emerald700
                              : EcColors.mutedSoft,
                          fontWeight: i == step
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (i != labels.length - 1) const SizedBox(width: 5),
        ],
      ],
    );
  }
}

class FlowClusterCard extends StatelessWidget {
  const FlowClusterCard({
    super.key,
    required this.cluster,
    required this.selected,
    required this.onTap,
  });

  final EcCluster cluster;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.standard,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? cluster.soft : EcColors.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(
            color: selected ? cluster.color : EcColors.hairline,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: EcShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                EcIconTile(
                  icon: cluster.icon,
                  color: cluster.color,
                  soft: selected ? Colors.white : cluster.soft,
                  size: 31,
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_off_rounded,
                  size: 16,
                  color: selected ? cluster.color : EcColors.mutedSoft,
                ),
              ],
            ),
            const Spacer(),
            Text(
              cluster.cardLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.title.copyWith(fontSize: 12.5),
            ),
            Text(
              cluster.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

class FlowSeverityCard extends StatelessWidget {
  const FlowSeverityCard({
    super.key,
    required this.severity,
    required this.selected,
    required this.onTap,
  });

  final EcSeverity severity;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = switch (severity) {
      EcSeverity.critical => 'Life is at risk right now',
      EcSeverity.major => 'Serious, but not immediately life-threatening',
      EcSeverity.minor => 'Small or precautionary concern',
    };
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.standard,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? severity.soft : EcColors.surface,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(
            color: selected ? severity.color : EcColors.hairline,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: severity.color.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                severity == EcSeverity.critical
                    ? Icons.warning_rounded
                    : severity == EcSeverity.major
                    ? Icons.error_outline_rounded
                    : Icons.info_outline_rounded,
                size: 15,
                color: severity.color,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    severity.label,
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 12,
                      color: selected ? severity.color : EcColors.ink,
                    ),
                  ),
                  Text(
                    description,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 16, color: severity.color),
          ],
        ),
      ),
    );
  }
}

class FlowLandmarkTile extends StatelessWidget {
  const FlowLandmarkTile({
    super.key,
    required this.landmark,
    required this.selected,
    required this.onTap,
  });

  final ReportLandmarkSuggestion landmark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : EcColors.surface2,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? EcColors.emerald300 : EcColors.hairline,
          ),
        ),
        child: Row(
          children: [
            Icon(
              landmark.icon,
              size: 14,
              color: selected ? EcColors.emerald700 : EcColors.muted,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    landmark.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                  ),
                  Text(
                    '${landmark.barangay} · ${landmark.detail}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_rounded,
                size: 12,
                color: EcColors.emerald700,
              ),
          ],
        ),
      ),
    );
  }
}

class FlowPromptChip extends StatelessWidget {
  const FlowPromptChip({super.key, required this.prompt, required this.onTap});

  final ReportWritingPrompt prompt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: EcColors.surface2,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: EcColors.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(prompt.icon, size: 10, color: EcColors.emerald600),
            const SizedBox(width: 4),
            Text(
              prompt.label,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: EcColors.inkSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlowSafetyTipCard extends StatelessWidget {
  const FlowSafetyTipCard({super.key, required this.tip});

  final ReportSafetyTip tip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tip.soft,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: tip.color.withValues(alpha: .12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(tip.icon, size: 16, color: tip.color),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: EcTheme.smallStrong.copyWith(
                    fontSize: 11,
                    color: tip.color,
                  ),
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

class FlowMediaPreview extends StatelessWidget {
  const FlowMediaPreview({super.key, required this.attached});

  final bool attached;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: attached ? EcColors.mint : EcColors.surface2,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(
          color: attached ? EcColors.emerald300 : EcColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: EcGradients.mint,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: EcColors.border),
                ),
                child: Icon(
                  attached
                      ? Icons.photo_library_rounded
                      : Icons.add_a_photo_rounded,
                  size: 20,
                  color: EcColors.emerald700,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attached ? '2 sample photos attached' : 'Attach a photo',
                      style: EcTheme.smallStrong.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      attached
                          ? 'Demo thumbnails only. Nothing is uploaded.'
                          : 'Never photograph people in danger. Stay back.',
                      style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                    ),
                  ],
                ),
              ),
              Icon(
                attached
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                size: 18,
                color: attached ? EcColors.emerald700 : EcColors.mutedSoft,
              ),
            ],
          ),
          if (attached) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  Expanded(
                    child: Container(
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: i == 0
                              ? const [Color(0xFFD7F0E1), Color(0xFFBCE4CC)]
                              : const [Color(0xFFDDEBFA), Color(0xFFC6DCF6)],
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Center(
                        child: Icon(
                          i == 0 ? Icons.home_rounded : Icons.landscape_rounded,
                          size: 22,
                          color: EcColors.emerald700.withValues(alpha: .55),
                        ),
                      ),
                    ),
                  ),
                  if (i == 0) const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Sample placeholders. Real photos stay on this phone in the demo.',
              style: EcTheme.tiny.copyWith(fontSize: 10.5),
            ),
          ],
        ],
      ),
    );
  }
}

class FlowReviewCard extends StatelessWidget {
  const FlowReviewCard({super.key, required this.report, required this.onEdit});

  final EcReport report;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.hero,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -18,
            child: SizedBox(
              width: 120,
              height: 120,
              child: Opacity(opacity: .24, child: EcLottie('halo', fill: true)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EcPill(
                      label: 'REVIEW',
                      color: EcColors.emerald900,
                      soft: EcColors.lime,
                      fontSize: 10.5,
                    ),
                    const Spacer(),
                    EcPressable(
                      onTap: onEdit,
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
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_rounded,
                              size: 9,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'Edit',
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
                const SizedBox(height: 9),
                Row(
                  children: [
                    EcIconTile(
                      icon: report.cluster.icon,
                      color: report.cluster.color,
                      soft: report.cluster.soft,
                      size: 40,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.type,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.h3.copyWith(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${report.barangay} · ${report.landmark}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    EcSeverityPill(report.severity, fontSize: 10.5),
                  ],
                ),
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_rounded,
                        size: 13,
                        color: EcColors.lime,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          report.primary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        'Backup: ${report.backup}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10.5,
                          color: EcColors.heroMuted,
                        ),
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

class FlowReviewRow extends StatelessWidget {
  const FlowReviewRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool last;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: accent ?? EcColors.muted),
          const SizedBox(width: 7),
          SizedBox(
            width: 76,
            child: Text(label, style: EcTheme.caption.copyWith(fontSize: 11)),
          ),
          Expanded(
            child: Text(
              value,
              style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}

class FlowSafetyBanner extends StatelessWidget {
  const FlowSafetyBanner({super.key, required this.onCall});

  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onCall,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: EcColors.sosSoft,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.sosLine),
        ),
        child: Row(
          children: [
            const EcSosPulse(size: 36),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Life at risk? Call 911 now.',
                    style: EcTheme.smallStrong.copyWith(
                      fontSize: 11,
                      color: EcColors.sosDeep,
                    ),
                  ),
                  Text(
                    'Finish this report after you are safe.',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      color: EcColors.sosDeep.withValues(alpha: .85),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.call_rounded, size: 18, color: EcColors.sosDeep),
          ],
        ),
      ),
    );
  }
}

class FlowDemoNote extends StatelessWidget {
  const FlowDemoNote({
    super.key,
    this.message =
        'Sample routing only. No message reaches a real office in this demo.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.science_outlined, size: 11, color: EcColors.mutedSoft),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.mutedSoft,
            ),
          ),
        ),
      ],
    );
  }
}
