import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_kit.dart';
import 'detail_models.dart';
import 'detail_painters.dart';

// ---------------------------------------------------------------------------
// Risk flags
// ---------------------------------------------------------------------------

class DetailRiskPanel extends StatefulWidget {
  const DetailRiskPanel({
    super.key,
    required this.report,
    this.onAddFlag,
    this.onOpenPolicy,
    this.onFlagAction,
  });

  final EcReport report;
  final VoidCallback? onAddFlag;
  final VoidCallback? onOpenPolicy;
  final ValueChanged<DetailRiskFlag>? onFlagAction;

  @override
  State<DetailRiskPanel> createState() => _DetailRiskPanelState();
}

class _DetailRiskPanelState extends State<DetailRiskPanel> {
  final Set<String> _reviewed = {};
  String _filter = 'Open';
  String? _expanded;

  @override
  Widget build(BuildContext context) {
    final flags = DetailSample.riskFlags(widget.report);
    final open = flags.where((flag) => flag.open).toList();
    final urgent = flags
        .where(
          (flag) =>
              flag.level == DetailRiskLevel.urgent &&
              !_reviewed.contains(flag.id),
        )
        .length;
    final elevated = flags
        .where(
          (flag) =>
              flag.level == DetailRiskLevel.elevated &&
              !_reviewed.contains(flag.id),
        )
        .length;
    final visible = switch (_filter) {
      'Open' => flags.where((flag) => !_reviewed.contains(flag.id)).toList(),
      'Reviewed' => flags.where((flag) => _reviewed.contains(flag.id)).toList(),
      _ => flags,
    };
    final score = (urgent * .26 + elevated * .13 + open.length * .035)
        .clamp(0.0, 1.0)
        .toDouble();
    final posture = urgent > 0
        ? DetailRiskLevel.urgent
        : elevated > 0
        ? DetailRiskLevel.elevated
        : DetailRiskLevel.watch;

    return DetailPanel(
      icon: Icons.gpp_maybe_rounded,
      eyebrow: 'Risk',
      title: 'Risk flags',
      subtitle: 'What could make this case go wrong.',
      accent: EcColors.red700,
      soft: EcColors.redSoft,
      badge: DetailChip(
        label: '${open.length} OPEN',
        color: open.isEmpty ? EcColors.emerald700 : EcColors.red700,
        soft: open.isEmpty ? EcColors.mint : EcColors.redSoft,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.add_rounded,
        tooltip: 'Add a risk flag',
        onPressed: widget.onAddFlag,
      ),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      footer: _footer(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RiskPosture(
            score: score,
            posture: posture,
            urgent: urgent,
            elevated: elevated,
            open: open.length,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DetailSegmented(
                  options: const ['Open', 'All', 'Reviewed'],
                  selected: _filter,
                  compact: true,
                  onChanged: (value) => setState(() => _filter = value),
                ),
              ),
              const SizedBox(width: 6),
              DetailChip(
                label: '${visible.length}',
                color: EcColors.inkSoft,
                soft: EcColors.surface2,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (visible.isEmpty)
            const DetailEmpty(
              icon: Icons.verified_user_rounded,
              title: 'No flags in this view',
              message: 'Every visible risk has been reviewed in this demo.',
            )
          else
            for (var i = 0; i < visible.length; i++) ...[
              _RiskRow(
                flag: visible[i],
                reviewed: _reviewed.contains(visible[i].id),
                expanded: _expanded == visible[i].id,
                onTap: () => setState(
                  () => _expanded = _expanded == visible[i].id
                      ? null
                      : visible[i].id,
                ),
                onReview: () {
                  setState(() {
                    if (_reviewed.contains(visible[i].id)) {
                      _reviewed.remove(visible[i].id);
                    } else {
                      _reviewed.add(visible[i].id);
                    }
                  });
                  widget.onFlagAction?.call(visible[i]);
                },
              ),
              if (i != visible.length - 1) const SizedBox(height: 6),
            ],
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Row(
              children: [
                const Icon(Icons.rule_rounded, size: 12, color: EcColors.muted),
                const SizedBox(width: 5),
                const Expanded(
                  child: Text(
                    'Flags are advisory. They never block 911 or a field response.',
                    style: TextStyle(
                      fontFamily: EcTheme.bodyFamily,
                      fontSize: 9,
                      height: 1.4,
                      color: EcColors.muted,
                    ),
                  ),
                ),
                DetailTap(
                  onTap: widget.onOpenPolicy,
                  child: Text(
                    'Policy',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: EcColors.emerald700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: DetailMeta(
            icon: Icons.visibility_rounded,
            label: 'Risk review is audit-logged',
            fontSize: 9,
          ),
        ),
        DetailButton(
          label: 'Add flag',
          icon: Icons.flag_rounded,
          tone: DetailButtonTone.secondary,
          size: DetailButtonSize.small,
          onPressed: widget.onAddFlag,
        ),
      ],
    );
  }
}

class _RiskPosture extends StatelessWidget {
  const _RiskPosture({
    required this.score,
    required this.posture,
    required this.urgent,
    required this.elevated,
    required this.open,
  });

  final double score;
  final DetailRiskLevel posture;
  final int urgent;
  final int elevated;
  final int open;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8FBF9), Color(0xFFF2F8F4)],
        ),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size.square(56),
                  painter: DetailRingPainter(
                    value: score,
                    color: posture.color,
                    track: EcColors.border,
                    stroke: 5,
                    ticks: 10,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(score * 100).round()}',
                      style: EcTheme.number.copyWith(
                        fontSize: 15,
                        color: posture.color,
                      ),
                    ),
                    Text(
                      'SCORE',
                      style: TextStyle(
                        fontFamily: EcTheme.buttonFamily,
                        fontSize: 9,
                        height: 1,
                        letterSpacing: .4,
                        color: EcColors.mutedSoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Risk posture',
                      style: EcTheme.smallStrong.copyWith(fontSize: 11),
                    ),
                    const SizedBox(width: 5),
                    DetailChip(
                      label: posture.label,
                      color: posture.color,
                      soft: posture.soft,
                      fontSize: 9,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 3,
                  children: [
                    _postureMeta('$urgent urgent', EcColors.red700),
                    _postureMeta('$elevated elevated', EcColors.amber800),
                    _postureMeta('$open open', EcColors.inkSoft),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  urgent > 0
                      ? 'Watch the ack timer and confirm the scene before any handoff.'
                      : 'No urgent flag is open. Keep the case record current.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _postureMeta(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _RiskRow extends StatelessWidget {
  const _RiskRow({
    required this.flag,
    required this.reviewed,
    required this.expanded,
    required this.onTap,
    required this.onReview,
  });

  final DetailRiskFlag flag;
  final bool reviewed;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    return DetailTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.fromLTRB(9, 8, 8, 8),
        decoration: BoxDecoration(
          color: reviewed
              ? EcColors.surface2
              : flag.level.soft.withValues(alpha: .42),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: reviewed
                ? EcColors.hairline
                : flag.level.color.withValues(alpha: .14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .8),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    reviewed ? Icons.check_rounded : flag.icon,
                    size: 13,
                    color: reviewed ? EcColors.emerald700 : flag.level.color,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              flag.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.smallStrong.copyWith(
                                fontSize: 10.5,
                                color: reviewed
                                    ? EcColors.muted
                                    : EcColors.inkSoft,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          DetailChip(
                            label: reviewed ? 'REVIEWED' : flag.level.label,
                            color: reviewed ? EcColors.muted : flag.level.color,
                            soft: reviewed
                                ? EcColors.surface2
                                : Colors.white.withValues(alpha: .75),
                            fontSize: 9,
                            dense: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        flag.detail,
                        maxLines: expanded ? 4 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 9,
                          height: 1.4,
                          color: EcColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 3),
                AnimatedRotation(
                  turns: expanded ? .5 : 0,
                  duration: EcMotion.fast,
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 14,
                    color: EcColors.mutedSoft,
                  ),
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 7),
              Row(
                children: [
                  DetailMeta(
                    icon: Icons.rule_rounded,
                    label: flag.source,
                    fontSize: 9,
                  ),
                  const Spacer(),
                  DetailButton(
                    label: reviewed ? 'Reopen' : 'Mark reviewed',
                    icon: reviewed
                        ? Icons.restart_alt_rounded
                        : Icons.check_rounded,
                    tone: DetailButtonTone.secondary,
                    size: DetailButtonSize.small,
                    onPressed: onReview,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Duplicate links
// ---------------------------------------------------------------------------

class DetailDuplicatesPanel extends StatefulWidget {
  const DetailDuplicatesPanel({
    super.key,
    required this.report,
    this.onOpenCase,
    this.onSearch,
  });

  final EcReport report;
  final ValueChanged<DetailDuplicate>? onOpenCase;
  final VoidCallback? onSearch;

  @override
  State<DetailDuplicatesPanel> createState() => _DetailDuplicatesPanelState();
}

class _DetailDuplicatesPanelState extends State<DetailDuplicatesPanel> {
  final Map<String, DetailDuplicateState> _states = {};
  bool _showDismissed = false;

  @override
  Widget build(BuildContext context) {
    final duplicates = DetailSample.duplicates(widget.report);
    final candidates = duplicates
        .where(
          (item) =>
              (_states[item.id] ?? item.state) !=
              DetailDuplicateState.dismissed,
        )
        .toList();
    final dismissed = duplicates
        .where(
          (item) =>
              (_states[item.id] ?? item.state) ==
              DetailDuplicateState.dismissed,
        )
        .toList();
    final linked = candidates
        .where(
          (item) =>
              (_states[item.id] ?? item.state) == DetailDuplicateState.linked,
        )
        .length;

    return DetailPanel(
      icon: Icons.copy_all_rounded,
      eyebrow: 'Related cases',
      title: 'Duplicate links',
      subtitle: 'Possible matches by address, type and time window.',
      accent: EcColors.amber800,
      soft: EcColors.amberSoft,
      badge: DetailChip(
        label:
            '${candidates.length} CANDIDATE${candidates.length == 1 ? '' : 'S'}',
        color: EcColors.amber800,
        soft: EcColors.amberSoft,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.search_rounded,
        tooltip: 'Search related cases',
        onPressed: widget.onSearch,
      ),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      footer: _footer(context, dismissed),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (linked > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DetailBanner(
                tone: DetailBannerTone.success,
                icon: Icons.link_rounded,
                title: '$linked case${linked == 1 ? '' : 's'} linked',
                message:
                    'Linked cases share the same response record in this demo.',
                compact: true,
              ),
            ),
          if (candidates.isEmpty)
            const DetailEmpty(
              icon: Icons.check_circle_outline_rounded,
              title: 'No open candidates',
              message:
                  'Every possible duplicate has been dismissed in this demo.',
            )
          else
            for (var i = 0; i < candidates.length; i++) ...[
              _DuplicateCard(
                duplicate: candidates[i],
                state: _states[candidates[i].id] ?? candidates[i].state,
                onOpen: () => widget.onOpenCase?.call(candidates[i]),
                onLink: () {
                  setState(
                    () =>
                        _states[candidates[i].id] = DetailDuplicateState.linked,
                  );
                  _snack('${candidates[i].id} linked (demo).');
                },
                onDismiss: () {
                  setState(
                    () => _states[candidates[i].id] =
                        DetailDuplicateState.dismissed,
                  );
                  _snack('${candidates[i].id} dismissed (demo).');
                },
              ),
              if (i != candidates.length - 1) const SizedBox(height: 7),
            ],
          if (dismissed.isNotEmpty) ...[
            const SizedBox(height: 7),
            DetailTap(
              onTap: () => setState(() => _showDismissed = !_showDismissed),
              child: Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 12,
                    color: EcColors.mutedSoft,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _showDismissed
                        ? 'Hide dismissed matches'
                        : '${dismissed.length} dismissed match${dismissed.length == 1 ? '' : 'es'}',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: EcColors.muted,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _showDismissed
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 14,
                    color: EcColors.mutedSoft,
                  ),
                ],
              ),
            ),
            if (_showDismissed)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Column(
                  children: [
                    for (final item in dismissed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.do_not_disturb_on_outlined,
                              size: 11,
                              color: EcColors.mutedSoft,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${item.id} · ${item.type} · ${item.age}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EcTheme.tiny.copyWith(fontSize: 9),
                              ),
                            ),
                            DetailButton(
                              label: 'Restore',
                              tone: DetailButtonTone.ghost,
                              size: DetailButtonSize.small,
                              onPressed: () =>
                                  setState(() => _states.remove(item.id)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, List<DetailDuplicate> dismissed) {
    return Row(
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 11,
          color: EcColors.mutedSoft,
        ),
        const SizedBox(width: 5),
        const Expanded(
          child: Text(
            'Matches are suggestions. A person decides what to link.',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 9,
              height: 1.4,
              color: EcColors.muted,
            ),
          ),
        ),
        if (dismissed.isNotEmpty)
          DetailChip(
            label: '${dismissed.length} dismissed',
            color: EcColors.muted,
            soft: EcColors.surface2,
            fontSize: 9,
            dense: true,
          ),
      ],
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DuplicateCard extends StatelessWidget {
  const _DuplicateCard({
    required this.duplicate,
    required this.state,
    required this.onOpen,
    required this.onLink,
    required this.onDismiss,
  });

  final DetailDuplicate duplicate;
  final DetailDuplicateState state;
  final VoidCallback onOpen;
  final VoidCallback onLink;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final linked = state == DetailDuplicateState.linked;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 9, 9),
      decoration: BoxDecoration(
        color: linked ? EcColors.blueSoft.withValues(alpha: .42) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: linked ? EcColors.blueLine : EcColors.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: linked ? EcColors.blueSoft : EcColors.amberSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  linked ? Icons.link_rounded : Icons.content_copy_rounded,
                  size: 14,
                  color: linked ? EcColors.blue800 : EcColors.amber800,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            duplicate.id,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 4),
                        DetailChip(
                          label: state.label,
                          color: state.color,
                          soft: state.soft,
                          fontSize: 9,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${duplicate.type} · ${duplicate.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 8,
                      runSpacing: 3,
                      children: [
                        DetailMeta(
                          icon: Icons.schedule_rounded,
                          label: duplicate.age,
                          fontSize: 9,
                        ),
                        DetailMeta(
                          icon: Icons.near_me_rounded,
                          label: duplicate.distance,
                          fontSize: 9,
                        ),
                        DetailMeta(
                          icon: Icons.account_balance_rounded,
                          label: '${duplicate.offices} offices',
                          fontSize: 9,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const DetailMicroLabel('Match', fontSize: 9),
              const SizedBox(width: 6),
              Expanded(
                child: DetailMeter(
                  value: duplicate.confidence,
                  color: duplicate.confidence > .75
                      ? EcColors.amber
                      : EcColors.emerald600,
                  track: EcColors.mint,
                  segments: 10,
                  height: 5,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                detailPercent(duplicate.confidence),
                style: EcTheme.tiny.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: duplicate.confidence > .75
                      ? EcColors.amber800
                      : EcColors.emerald700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            duplicate.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.35),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              DetailButton(
                label: 'Review',
                icon: Icons.open_in_new_rounded,
                tone: DetailButtonTone.ghost,
                size: DetailButtonSize.small,
                onPressed: onOpen,
              ),
              const Spacer(),
              if (linked)
                DetailButton(
                  label: 'Linked',
                  icon: Icons.link_rounded,
                  tone: DetailButtonTone.soft,
                  size: DetailButtonSize.small,
                  enabled: false,
                  onPressed: () {},
                )
              else ...[
                DetailButton(
                  label: 'Dismiss',
                  tone: DetailButtonTone.ghost,
                  size: DetailButtonSize.small,
                  onPressed: onDismiss,
                ),
                const SizedBox(width: 4),
                DetailButton(
                  label: 'Link',
                  icon: Icons.link_rounded,
                  tone: DetailButtonTone.primary,
                  size: DetailButtonSize.small,
                  onPressed: onLink,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
