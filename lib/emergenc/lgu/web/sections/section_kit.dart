import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import '../../../widgets/ec_kit.dart';
import '../../../widgets/ec_lottie.dart';
import '../lgu_web_kit.dart';

// ---------------------------------------------------------------------------
// Shared chrome for the LGU website's secondary screens.
//
// The Command Center, Inbox, Analytics and Report Detail each carry their own
// heavier language. Everything else on the website is composed from this kit so
// the remaining sections feel like the same product without turning into admin
// tables.
// ---------------------------------------------------------------------------

class WebPageHero extends StatelessWidget {
  const WebPageHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.chips = const [],
    this.actions = const [],
    this.metric,
    this.metricLabel,
    this.metricCaption,
    this.lottie = 'aurora',
    this.colors = const [
      Color(0xFF042416),
      Color(0xFF073A24),
      Color(0xFF0E6B40),
    ],
    this.accent = EcColors.lime,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> chips;
  final List<Widget> actions;
  final String? metric;
  final String? metricLabel;
  final String? metricCaption;
  final String lottie;
  final List<Color> colors;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: .22),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _WebHeroGridPainter()),
          ),
          Positioned(
            right: -46,
            top: -58,
            child: IgnorePointer(
              child: SizedBox(
                width: 240,
                height: 240,
                child: Opacity(
                  opacity: .18,
                  child: EcLottie(lottie, fill: true),
                ),
              ),
            ),
          ),
          Positioned(
            right: 176,
            bottom: -60,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: .16),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 22, 20),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 5,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            LguWebChip(
                              label: eyebrow.toUpperCase(),
                              color: EcColors.emerald900,
                              soft: accent,
                              fontSize: 8.5,
                            ),
                            ...chips,
                            if (metric != null && constraints.maxWidth < 620)
                              LguWebChip(
                                label: '$metric · ${metricLabel ?? ''}'
                                    .toUpperCase(),
                                color: EcColors.emerald900,
                                soft: Colors.white,
                                fontSize: 8,
                              ),
                          ],
                        ),
                        const SizedBox(height: 11),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.heroTitle.copyWith(
                            fontSize: 30,
                            height: 1.06,
                            letterSpacing: -1.1,
                          ),
                        ),
                        const SizedBox(height: 7),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 660),
                          child: Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.heroSub.copyWith(
                              fontSize: 11.5,
                              height: 1.5,
                            ),
                          ),
                        ),
                        if (actions.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Wrap(spacing: 8, runSpacing: 8, children: actions),
                        ],
                      ],
                    ),
                  ),
                  if (metric != null && constraints.maxWidth >= 620) ...[
                    const SizedBox(width: 18),
                    _HeroDial(
                      value: metric!,
                      label: metricLabel ?? '',
                      caption: metricCaption ?? '',
                      accent: accent,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroDial extends StatelessWidget {
  const _HeroDial({
    required this.value,
    required this.label,
    required this.caption,
    required this.accent,
  });

  final String value;
  final String label;
  final String caption;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 158,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .13)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: EcTheme.number.copyWith(fontSize: 34, color: Colors.white),
          ),
          const SizedBox(height: 1),
          Text(
            label.toUpperCase(),
            style: EcTheme.eyebrow.copyWith(fontSize: 8, color: accent),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 8.5,
              color: EcColors.heroMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class WebHeroAction extends StatelessWidget {
  const WebHeroAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.lime = false,
    this.danger = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool lime;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = lime ? EcColors.emerald900 : Colors.white;
    final bg = lime
        ? EcColors.lime
        : danger
        ? EcColors.sos.withValues(alpha: .92)
        : Colors.white.withValues(alpha: .09);
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: lime ? EcColors.lime : Colors.white.withValues(alpha: .16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.button.copyWith(fontSize: 11, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WebPanel extends StatelessWidget {
  const WebPanel({
    super.key,
    required this.title,
    this.meta,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  final String title;
  final String? meta;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1F14),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x100B1F14),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = trailing != null && constraints.maxWidth < 560;
              final titleBlock = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 12),
                  ),
                  if (meta != null) ...[
                    const SizedBox(height: 1),
                    Text(meta!, style: EcTheme.tiny.copyWith(fontSize: 8.5)),
                  ],
                ],
              );
              return Padding(
                padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          titleBlock,
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: trailing!,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: titleBlock),
                          if (trailing != null) ...[
                            const SizedBox(width: 8),
                            trailing!,
                          ],
                        ],
                      ),
              );
            },
          ),
          const Divider(height: 1, color: EcColors.hairline),
          Padding(padding: padding, child: child),
        ],
      ),
    );
    return onTap == null ? body : EcPressable(onTap: onTap, child: body);
  }
}

class WebMetric extends StatelessWidget {
  const WebMetric({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.spark,
    this.delta,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? caption;
  final Color color;
  final Color soft;
  final List<double>? spark;
  final String? delta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1F14),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const Spacer(),
              if (spark != null)
                SizedBox(
                  width: 50,
                  height: 22,
                  child: CustomPaint(
                    painter: WebSparkPainter(values: spark!, color: color),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: EcTheme.number.copyWith(
                  fontSize: 27,
                  color: EcColors.ink,
                ),
              ),
              if (delta != null) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: WebTag(label: delta!, color: color, soft: soft),
                ),
              ],
            ],
          ),
          Text(label, style: EcTheme.caption.copyWith(fontSize: 11)),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ],
        ],
      ),
    );
  }
}

class WebMetricRow extends StatelessWidget {
  const WebMetricRow({super.key, required this.metrics, this.minWidth = 980});

  final List<Widget> metrics;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < minWidth) {
          if (constraints.maxWidth >= 320) {
            final width = (constraints.maxWidth - 9) / 2;
            return Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final metric in metrics)
                  SizedBox(width: width, child: metric),
              ],
            );
          }
          return Column(
            children: [
              for (var i = 0; i < metrics.length; i++) ...[
                if (i > 0) const SizedBox(height: 9),
                metrics[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              if (i > 0) const SizedBox(width: 9),
              Expanded(child: metrics[i]),
            ],
          ],
        );
      },
    );
  }
}

class WebSegmented extends StatelessWidget {
  const WebSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.fontSize = 9,
  });

  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.hairline),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              EcPressable(
                onTap: () => onChanged(option),
                child: AnimatedContainer(
                  duration: EcMotion.fast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: option == value ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: option == value
                        ? const [
                            BoxShadow(
                              color: Color(0x140B1F14),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    option,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: fontSize,
                      fontWeight: option == value
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: option == value
                          ? EcColors.emerald800
                          : EcColors.inkSoft,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WebRowTile extends StatelessWidget {
  const WebRowTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.onTap,
    this.dense = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Color color;
  final Color soft;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Container(
          width: dense ? 30 : 34,
          height: dense ? 30 : 34,
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: dense ? 14 : 16, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.smallStrong.copyWith(
                  fontSize: dense ? 9.5 : 10.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(fontSize: dense ? 8 : 8.5),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
    return onTap == null ? row : EcPressable(onTap: onTap, child: row);
  }
}

class WebMeter extends StatelessWidget {
  const WebMeter({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.color = EcColors.emerald600,
    this.track = EcColors.mint,
    this.height = 6,
  });

  final String label;
  final double value;
  final String? caption;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: EcTheme.number.copyWith(fontSize: 10.5, color: color),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: value,
            minHeight: height,
            backgroundColor: track,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 3),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(caption!, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
          ),
        ],
      ],
    );
  }
}

class WebNote extends StatelessWidget {
  const WebNote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.action,
  });

  final String text;
  final IconData icon;
  final Color color;
  final Color soft;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: .12)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: EcTheme.tiny.copyWith(fontSize: 8.5, height: 1.45),
            ),
          ),
          if (action != null) ...[const SizedBox(width: 6), action!],
        ],
      ),
    );
  }
}

class WebTag extends StatelessWidget {
  const WebTag({
    super.key,
    required this.label,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.fontSize = 7,
  });

  final String label;
  final Color color;
  final Color soft;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: EcTheme.tiny.copyWith(
          fontSize: fontSize,
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class WebDot extends StatelessWidget {
  const WebDot({super.key, this.color = EcColors.emerald600, this.size = 6});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class WebFlowStrip extends StatelessWidget {
  const WebFlowStrip({
    super.key,
    required this.steps,
    this.active = 0,
    this.color = EcColors.emerald600,
  });

  final List<String> steps;
  final int active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                color: i <= active
                    ? color.withValues(alpha: .55)
                    : EcColors.hairline,
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= active ? color : EcColors.surface2,
                  border: Border.all(
                    color: i <= active ? color : EcColors.borderStrong,
                  ),
                ),
                child: i < active
                    ? const Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: Colors.white,
                      )
                    : Center(
                        child: Text(
                          '${i + 1}',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 7.5,
                            fontWeight: FontWeight.w800,
                            color: i <= active ? Colors.white : EcColors.muted,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 3),
              Text(
                steps[i],
                style: EcTheme.tiny.copyWith(
                  fontSize: 7.5,
                  fontWeight: i == active ? FontWeight.w800 : FontWeight.w600,
                  color: i <= active ? EcColors.emerald800 : EcColors.muted,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class WebEmpty extends StatelessWidget {
  const WebEmpty({
    super.key,
    required this.title,
    required this.body,
    this.action,
    this.lottie = 'check',
  });

  final String title;
  final String body;
  final Widget? action;
  final String lottie;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          EcLottie(lottie, size: 64),
          const SizedBox(height: 6),
          Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            body,
            textAlign: TextAlign.center,
            style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.45),
          ),
          if (action != null) ...[const SizedBox(height: 10), action!],
        ],
      ),
    );
  }
}

class WebSearchField extends StatelessWidget {
  const WebSearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.trailing,
  });

  final String hint;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 16, color: EcColors.muted),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: EcTheme.small.copyWith(fontSize: 10.5),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: EcTheme.small.copyWith(
                  fontSize: 10.5,
                  color: EcColors.mutedSoft,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class WebLegend extends StatelessWidget {
  const WebLegend({super.key, required this.items});

  final List<({Color color, String label})> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 4,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WebDot(color: item.color, size: 6),
              const SizedBox(width: 4),
              Text(item.label, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
            ],
          ),
      ],
    );
  }
}

class WebHeroGridPainter extends CustomPainter {
  const WebHeroGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .045)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final arc = Path()
      ..moveTo(size.width * .45, size.height)
      ..cubicTo(
        size.width * .62,
        size.height * .55,
        size.width * .82,
        size.height * .85,
        size.width,
        size.height * .58,
      );
    canvas.drawPath(
      arc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: .12),
    );
  }

  @override
  bool shouldRepaint(covariant WebHeroGridPainter oldDelegate) => false;
}

class _WebHeroGridPainter extends WebHeroGridPainter {
  const _WebHeroGridPainter();
}

class WebSparkPainter extends CustomPainter {
  const WebSparkPainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final min = values.reduce(math.min);
    final max = values.reduce(math.max);
    final span = (max - min).abs() < .01 ? 1.0 : max - min;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y =
          size.height - ((values[i] - min) / span) * (size.height - 2) - 1;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant WebSparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class WebRingPainter extends CustomPainter {
  const WebRingPainter({
    required this.value,
    required this.color,
    this.track = EcColors.mint,
    this.stroke = 8,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant WebRingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}
