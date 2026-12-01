import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';

/// One header hierarchy for every citizen tab and detail record.
///
/// [eyebrow] is the small uppercase context, [title] is the screen title, and
/// [subtitle] is the one-line explanation. Leading controls and actions keep
/// the same size and spacing on Home, Saved, Profile and facility records.
class EcScreenHeader extends StatelessWidget {
  const EcScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.titleSize = 22,
    this.maxTitleLines = 1,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double titleSize;
  final int maxTitleLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 11),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                maxLines: maxTitleLines,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.h2.copyWith(
                  fontSize: titleSize,
                  letterSpacing: -.6,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.caption.copyWith(
                    fontSize: 11.5,
                    color: EcColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                actions[i],
              ],
            ],
          ),
        ],
      ],
    );
  }
}
