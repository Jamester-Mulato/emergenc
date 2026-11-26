import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import 'sms_models.dart';

class SmsSectionTitle extends StatelessWidget {
  const SmsSectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.bottom = 8,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow.toUpperCase(), style: EcTheme.eyebrow),
          const SizedBox(height: 3),
          Text(title, style: EcTheme.h2.copyWith(fontSize: 21)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: EcTheme.caption.copyWith(fontSize: 11)),
          ],
        ],
      ),
    );
  }
}

class SmsHero extends StatelessWidget {
  const SmsHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: EcGradients.heroDeep,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(opacity: .24, child: EcLottie('flow', fill: true)),
            ),
          ),
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .16),
                  ),
                ),
                child: const Icon(
                  Icons.sms_rounded,
                  color: EcColors.lime,
                  size: 25,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'When the bars disappear',
                      style: EcTheme.h3.copyWith(
                        color: Colors.white,
                        fontSize: 16.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Copy this message and send it to the LGU number. '
                      'No account, no data, no app connection.',
                      style: EcTheme.heroSub.copyWith(
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 10,
                          color: EcColors.lime,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Works on a basic phone',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.heroMuted,
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 10,
                          color: EcColors.lime,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'No upload',
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: EcColors.heroMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SmsTemplateGrid extends StatelessWidget {
  const SmsTemplateGrid({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final String selected;
  final ValueChanged<SmsTemplate> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 2; i++) ...[
              Expanded(
                child: _TemplateCard(
                  template: SmsSample.templates[i],
                  selected: selected == SmsSample.templates[i].label,
                  onTap: () => onSelect(SmsSample.templates[i]),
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
                child: _TemplateCard(
                  template: SmsSample.templates[i],
                  selected: selected == SmsSample.templates[i].label,
                  onTap: () => onSelect(SmsSample.templates[i]),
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

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final SmsTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? EcColors.emerald300 : EcColors.hairline,
          ),
          boxShadow: EcShadows.soft,
        ),
        child: Row(
          children: [
            Icon(
              template.icon,
              size: 15,
              color: selected ? EcColors.emerald700 : EcColors.muted,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                  ),
                  Text(
                    template.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                size: 12,
                color: EcColors.emerald700,
              ),
          ],
        ),
      ),
    );
  }
}

class SmsMessagePreview extends StatelessWidget {
  const SmsMessagePreview({
    super.key,
    required this.message,
    required this.clusterLabel,
    required this.onCopy,
    required this.onMarkSent,
    required this.sent,
  });

  final String message;
  final String clusterLabel;
  final VoidCallback onCopy;
  final VoidCallback onMarkSent;
  final bool sent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcColors.emerald950,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        boxShadow: EcShadows.floating,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: EcColors.lime,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'MESSAGE PREVIEW',
                style: EcTheme.eyebrow.copyWith(
                  color: EcColors.lime,
                  fontSize: 10.5,
                ),
              ),
              const Spacer(),
              EcPill(
                label: clusterLabel.toUpperCase(),
                color: EcColors.emerald900,
                soft: EcColors.mint,
                fontSize: 10.5,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.6,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: .92),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: EcSheenButton(
                  label: 'Copy message',
                  icon: Icons.copy_rounded,
                  tone: EcButtonTone.lime,
                  height: 42,
                  onPressed: onCopy,
                ),
              ),
              const SizedBox(width: 7),
              EcPressable(
                onTap: onMarkSent,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: sent
                        ? EcColors.emerald600
                        : Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(EcRadius.sm),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .16),
                    ),
                  ),
                  child: Icon(
                    sent ? Icons.check_rounded : Icons.send_rounded,
                    size: 18,
                    color: sent ? Colors.white : EcColors.heroMuted,
                  ),
                ),
              ),
            ],
          ),
          if (sent) ...[
            const SizedBox(height: 5),
            Text(
              'Marked as sent in this demo. No SMS leaves the phone.',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: EcColors.lime.withValues(alpha: .8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SmsStepRow extends StatelessWidget {
  const SmsStepRow({super.key, required this.step, this.last = false});

  final SmsStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EcIconTile(
            icon: step.icon,
            color: step.color,
            soft: step.soft,
            size: 30,
          ),
          const SizedBox(width: 8),
          Expanded(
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
        ],
      ),
    );
  }
}

class SmsTipCard extends StatelessWidget {
  const SmsTipCard({super.key, required this.tip});

  final SmsTip tip;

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

class SmsNumberRow extends StatelessWidget {
  const SmsNumberRow({
    super.key,
    required this.name,
    required this.number,
    required this.detail,
    this.last = false,
    this.onTap,
  });

  final String name;
  final String number;
  final String detail;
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
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: EcColors.mint,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.sms_rounded,
                size: 13,
                color: EcColors.emerald700,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                  ),
                  Text(detail, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                ],
              ),
            ),
            Text(
              number,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: EcColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SmsRulesPanel extends StatelessWidget {
  const SmsRulesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: EcColors.mint,
        borderRadius: BorderRadius.circular(EcRadius.md),
        border: Border.all(color: EcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.rule_rounded,
                size: 13,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 4),
              Text(
                'A useful SMS',
                style: EcTheme.smallStrong.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 5),
          for (final rule in SmsSample.messageRules)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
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
                    child: Text(
                      rule,
                      style: EcTheme.tiny.copyWith(fontSize: 10.5),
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

class SmsReplyExample extends StatelessWidget {
  const SmsReplyExample({super.key, required this.from, required this.text});

  final String from;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.sms_rounded,
              size: 12,
              color: EcColors.muted,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: EcColors.surface2,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(11),
                  bottomLeft: Radius.circular(11),
                  bottomRight: Radius.circular(11),
                ),
                border: Border.all(color: EcColors.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    from,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: EcColors.emerald700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    text,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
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

class SmsFooter extends StatelessWidget {
  const SmsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'SMS report is a fallback. It is not a substitute for 911 or a live LGU hotline.',
      textAlign: TextAlign.center,
      style: EcTheme.tiny.copyWith(
        fontSize: 10.5,
        color: EcColors.mutedSoft,
        height: 1.55,
      ),
    );
  }
}
