import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../lgu_web_kit.dart';
import 'command_models.dart';

class CmdActivityFeed extends StatelessWidget {
  const CmdActivityFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Operations activity',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          Text(
            'A quiet audit of the sample workspace',
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
      trailing: const LguWebChip(
        label: 'LIVE SAMPLE',
        color: EcColors.emerald700,
        soft: EcColors.mint,
        fontSize: 8,
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.activity.length; i++)
            CmdActivityRow(
              entry: CmdSample.activity[i],
              last: i == CmdSample.activity.length - 1,
            ),
        ],
      ),
    );
  }
}

class CmdActivityRow extends StatelessWidget {
  const CmdActivityRow({super.key, required this.entry, this.last = false});

  final CmdActivity entry;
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
                color: entry.soft,
                shape: BoxShape.circle,
                border: Border.all(color: entry.color.withValues(alpha: .14)),
              ),
              child: Icon(entry.icon, size: 14, color: entry.color),
            ),
            if (!last)
              Container(width: 1.5, height: 28, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 9),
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
                        style: EcTheme.smallStrong.copyWith(fontSize: 10),
                      ),
                    ),
                    if (entry.demo)
                      const LguWebChip(
                        label: 'DEMO',
                        color: EcColors.amber800,
                        soft: EcColors.amberSoft,
                        fontSize: 7,
                      ),
                    const SizedBox(width: 5),
                    Text(entry.time, style: EcTheme.tiny.copyWith(fontSize: 8)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 8.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CmdShiftCard extends StatelessWidget {
  const CmdShiftCard({super.key});

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shift handover',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          Text(
            'Day shift · sample checklist',
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
      trailing: const LguWebChip(
        label: '06:00',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        fontSize: 8,
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        children: [
          for (var i = 0; i < CmdSample.shift.length; i++)
            _ShiftRow(
              item: CmdSample.shift[i],
              last: i == CmdSample.shift.length - 1,
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: LguWebAction(
              label: 'Add handover note',
              icon: Icons.edit_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  const _ShiftRow({required this.item, required this.last});

  final CmdShift item;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: item.done
                    ? item.color.withValues(alpha: .10)
                    : EcColors.surface2,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.done ? Icons.check_rounded : Icons.circle_outlined,
                size: 12,
                color: item.done ? item.color : EcColors.mutedSoft,
              ),
            ),
            if (!last)
              Container(width: 1.5, height: 20, color: EcColors.hairline),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.smallStrong.copyWith(fontSize: 9.5),
                      ),
                    ),
                    Text(
                      item.time,
                      style: EcTheme.tiny.copyWith(fontSize: 7.5),
                    ),
                  ],
                ),
                Text(
                  item.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 8, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CmdAuditCard extends StatelessWidget {
  const CmdAuditCard({super.key});

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Audit trail',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          Text(
            'Recent sample actions',
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
      trailing: const Icon(
        Icons.assignment_rounded,
        size: 16,
        color: EcColors.emerald700,
      ),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        children: [
          for (final entry in CmdSample.audit)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: EcColors.mint,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Center(
                      child: Text(
                        entry.actor.characters.first,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          color: EcColors.emerald700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: entry.actor,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: EcColors.inkSoft,
                        ),
                        children: [
                          TextSpan(
                            text: ' ${entry.action} ',
                            style: EcTheme.tiny.copyWith(fontSize: 8.5),
                          ),
                          TextSpan(
                            text: entry.target,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 8.5,
                              color: EcColors.emerald700,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(entry.time, style: EcTheme.tiny.copyWith(fontSize: 7.5)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CmdAdvisoryCard extends StatelessWidget {
  const CmdAdvisoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return LguWebSurface(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Desk advisory',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          Text(
            'A note from the sample EOC',
            style: EcTheme.tiny.copyWith(fontSize: 8.5),
          ),
        ],
      ),
      trailing: const LguWebChip(
        label: 'EOC',
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        fontSize: 8,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: EcColors.mint,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: EcColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.campaign_rounded,
                  size: 18,
                  color: EcColors.emerald700,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Keep acknowledgment timers visible during handover. '
                    'The oldest sample case is still inside the first window.',
                    style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sample advisory · CDRRMO Cabadbaran',
            style: EcTheme.tiny.copyWith(fontSize: 7.5),
          ),
        ],
      ),
    );
  }
}
