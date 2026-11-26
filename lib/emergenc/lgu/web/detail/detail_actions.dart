import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_kit.dart';
import 'detail_models.dart';

// ---------------------------------------------------------------------------
// Action rail
// ---------------------------------------------------------------------------

class DetailActionRail extends StatelessWidget {
  const DetailActionRail({
    super.key,
    required this.report,
    required this.acknowledged,
    required this.escalated,
    required this.resolved,
    this.onAcknowledge,
    this.onEnRoute,
    this.onScene,
    this.onResolve,
    this.onEscalate,
    this.onDuplicate,
    this.onFalseReport,
    this.onShare,
    this.onCall911,
    this.onRequestAssistance,
    this.onMessageOffice,
  });

  final EcReport report;
  final bool acknowledged;
  final bool escalated;
  final bool resolved;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onEnRoute;
  final VoidCallback? onScene;
  final VoidCallback? onResolve;
  final VoidCallback? onEscalate;
  final VoidCallback? onDuplicate;
  final VoidCallback? onFalseReport;
  final VoidCallback? onShare;
  final VoidCallback? onCall911;
  final VoidCallback? onRequestAssistance;
  final VoidCallback? onMessageOffice;

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      icon: Icons.bolt_rounded,
      eyebrow: 'Desk actions',
      title: resolved ? 'Case closed' : 'Next case action',
      subtitle: resolved
          ? 'The record is closed but remains fully auditable.'
          : 'Every action below is a demo. No dispatch is sent.',
      accent: resolved ? EcColors.emerald700 : EcColors.emerald700,
      soft: EcColors.mint,
      badge: DetailChip(
        label: resolved
            ? 'CLOSED'
            : escalated
            ? 'ESCALATED'
            : 'DEMO',
        color: resolved
            ? EcColors.emerald700
            : escalated
            ? EcColors.red700
            : EcColors.amber800,
        soft: resolved
            ? EcColors.mint
            : escalated
            ? EcColors.redSoft
            : EcColors.amberSoft,
        fontSize: 9,
        dense: true,
      ),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      footer: _footer(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ActionHero(
            report: report,
            acknowledged: acknowledged,
            escalated: escalated,
            resolved: resolved,
            onAcknowledge: onAcknowledge,
            onEnRoute: onEnRoute,
            onResolve: onResolve,
          ),
          const SizedBox(height: 9),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 6) / 2;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  SizedBox(
                    width: width,
                    child: _MiniAction(
                      icon: Icons.local_shipping_rounded,
                      label: 'En route',
                      detail: 'Record a responding unit',
                      color: EcColors.blue800,
                      soft: EcColors.blueSoft,
                      enabled: !resolved,
                      onTap: onEnRoute,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MiniAction(
                      icon: Icons.pin_drop_rounded,
                      label: 'On scene',
                      detail: 'Confirm field arrival',
                      color: EcColors.med,
                      soft: EcColors.medSoft,
                      enabled: !resolved,
                      onTap: onScene,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MiniAction(
                      icon: Icons.sync_rounded,
                      label: escalated ? 'Backup active' : 'Escalate',
                      detail: escalated
                          ? 'Handed to backup'
                          : 'Missed ack window',
                      color: EcColors.red700,
                      soft: EcColors.redSoft,
                      enabled: !escalated && !resolved,
                      onTap: onEscalate,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MiniAction(
                      icon: Icons.copy_all_rounded,
                      label: 'Duplicate',
                      detail: 'Link a matching case',
                      color: EcColors.amber800,
                      soft: EcColors.amberSoft,
                      enabled: !resolved,
                      onTap: onDuplicate,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: EcColors.surface2,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: EcColors.hairline),
            ),
            child: Column(
              children: [
                _LinkRow(
                  icon: Icons.phone_in_talk_rounded,
                  label: 'Call handling desk',
                  value: '[set by LGU]',
                  color: EcColors.inkSoft,
                  onTap: onMessageOffice,
                ),
                const SizedBox(height: 7),
                _LinkRow(
                  icon: Icons.campaign_rounded,
                  label: 'Request provincial help',
                  value: 'Design placeholder',
                  color: EcColors.violet,
                  onTap: onRequestAssistance,
                ),
                const SizedBox(height: 7),
                _LinkRow(
                  icon: Icons.flag_rounded,
                  label: 'Flag as false report',
                  value: 'Opens a reason',
                  color: EcColors.red700,
                  onTap: onFalseReport,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DetailButton(
                  label: 'Share case',
                  icon: Icons.ios_share_rounded,
                  tone: DetailButtonTone.secondary,
                  size: DetailButtonSize.small,
                  onPressed: onShare,
                  expand: true,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: DetailButton(
                  label: '911 first',
                  icon: Icons.call_rounded,
                  tone: DetailButtonTone.danger,
                  size: DetailButtonSize.small,
                  onPressed: onCall911,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.lock_outline_rounded, size: 11, color: EcColors.mutedSoft),
        SizedBox(width: 5),
        Expanded(
          child: Text(
            'Actions are labeled Demo and written to the audit trail in production.',
            style: TextStyle(
              fontFamily: EcTheme.bodyFamily,
              fontSize: 9,
              height: 1.4,
              color: EcColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Action hero
// ---------------------------------------------------------------------------

class _ActionHero extends StatelessWidget {
  const _ActionHero({
    required this.report,
    required this.acknowledged,
    required this.escalated,
    required this.resolved,
    this.onAcknowledge,
    this.onEnRoute,
    this.onResolve,
  });

  final EcReport report;
  final bool acknowledged;
  final bool escalated;
  final bool resolved;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onEnRoute;
  final VoidCallback? onResolve;

  @override
  Widget build(BuildContext context) {
    final (title, body, icon, color, soft, label, action) = resolved
        ? (
            'Case resolved',
            'The closing action is recorded. You can still add notes or request a reopen.',
            Icons.check_circle_rounded,
            EcColors.emerald700,
            EcColors.mint,
            'View resolution',
            onResolve,
          )
        : escalated
        ? (
            'Backup is handling it',
            '${report.backup} took over after the primary missed its window. Keep the record current.',
            Icons.sync_rounded,
            EcColors.red700,
            EcColors.redSoft,
            'Add case update',
            onEnRoute,
          )
        : acknowledged
        ? (
            'Record the next step',
            'The case is acknowledged. Add the responding unit or mark the team on scene.',
            Icons.local_shipping_rounded,
            EcColors.blue800,
            EcColors.blueSoft,
            'Mark en route',
            onEnRoute,
          )
        : (
            'Acknowledge this case',
            'The primary desk has not marked it received. The ack window is ${DetailSample.ackTargetLabel(report)}.',
            Icons.mark_email_read_rounded,
            EcColors.emerald700,
            EcColors.mint,
            'Acknowledge now',
            onAcknowledge,
          );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: resolved
              ? const [Color(0xFFF1FBF4), Color(0xFFE4F6EA)]
              : escalated
              ? const [Color(0xFFFFF5F4), Color(0xFFFDE8E7)]
              : acknowledged
              ? const [Color(0xFFF3F8FF), Color(0xFFE9F1FF)]
              : const [Color(0xFFF2FBF5), Color(0xFFE7F7EC)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailIconTile(
                icon: icon,
                color: color,
                soft: Colors.white,
                size: 38,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailMicroLabel(
                      resolved ? 'CLOSED' : 'RECOMMENDED',
                      fontSize: 9,
                      color: color,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: EcTheme.h3.copyWith(fontSize: 15, color: color),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 10,
                        height: 1.42,
                        color: EcColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (!acknowledged && !resolved) ...[
            Row(
              children: [
                DetailChip(
                  label: DetailSample.ackWindowLabel(report),
                  color: DetailSample.ackRemaining(report) < 0
                      ? EcColors.red700
                      : EcColors.amber800,
                  soft: DetailSample.ackRemaining(report) < 0
                      ? EcColors.redSoft
                      : EcColors.amberSoft,
                  icon: Icons.timer_outlined,
                  fontSize: 9,
                  dense: true,
                ),
                const Spacer(),
                const DetailMeta(
                  icon: Icons.science_rounded,
                  label: 'Demo action',
                  fontSize: 9,
                ),
              ],
            ),
            const SizedBox(height: 7),
          ],
          DetailButton(
            label: label,
            icon: resolved ? Icons.fact_check_rounded : Icons.bolt_rounded,
            tone: resolved
                ? DetailButtonTone.secondary
                : DetailButtonTone.primary,
            size: DetailButtonSize.medium,
            expand: true,
            onPressed: action,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mini actions and link rows
// ---------------------------------------------------------------------------

class _MiniAction extends StatefulWidget {
  const _MiniAction({
    required this.icon,
    required this.label,
    required this.detail,
    required this.color,
    required this.soft,
    required this.enabled,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String detail;
  final Color color;
  final Color soft;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  State<_MiniAction> createState() => _MiniActionState();
}

class _MiniActionState extends State<_MiniAction> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    return MouseRegion(
      cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: active ? widget.onTap : null,
        child: AnimatedContainer(
          duration: EcMotion.fast,
          padding: const EdgeInsets.fromLTRB(9, 8, 8, 8),
          decoration: BoxDecoration(
            color: _hover && active
                ? widget.soft
                : Colors.white.withValues(alpha: .74),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: _hover && active
                  ? widget.color.withValues(alpha: .25)
                  : EcColors.hairline,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: widget.soft,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(widget.icon, size: 13, color: widget.color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(
                        fontSize: 10,
                        color: active ? EcColors.inkSoft : EcColors.mutedSoft,
                      ),
                    ),
                    Text(
                      widget.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DetailTap(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: EcColors.inkSoft,
              ),
            ),
          ),
          Text(value, style: EcTheme.tiny.copyWith(fontSize: 9, color: color)),
          const SizedBox(width: 2),
          Icon(
            Icons.chevron_right_rounded,
            size: 13,
            color: color.withValues(alpha: .55),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Resolution gate
// ---------------------------------------------------------------------------

class DetailResolutionCard extends StatefulWidget {
  const DetailResolutionCard({
    super.key,
    required this.report,
    required this.acknowledged,
    required this.resolved,
    this.onResolve,
    this.onSaveDraft,
    this.onReopen,
    this.onDownload,
    this.onAttachEvidence,
  });

  final EcReport report;
  final bool acknowledged;
  final bool resolved;
  final void Function(String disposition, String summary)? onResolve;
  final VoidCallback? onSaveDraft;
  final VoidCallback? onReopen;
  final VoidCallback? onDownload;
  final VoidCallback? onAttachEvidence;

  @override
  State<DetailResolutionCard> createState() => _DetailResolutionCardState();
}

class _DetailResolutionCardState extends State<DetailResolutionCard> {
  late final Set<String> _done = {
    for (final item in DetailSample.checklist(widget.report))
      if (item.preDone) item.id,
  };
  late String _disposition = DetailSample.resolutionDispositions(widget.report)
      .first;
  final TextEditingController _summary = TextEditingController();
  bool _attempted = false;
  bool _draftSaved = false;

  @override
  void dispose() {
    _summary.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final checklist = DetailSample.checklist(widget.report);
    final required = checklist.where((item) => item.required).toList();
    final complete = required.every((item) => _done.contains(item.id));
    final progress = required.isEmpty
        ? 1.0
        : _done.where((id) => required.any((item) => item.id == id)).length /
              required.length;

    return DetailPanel(
      icon: Icons.fact_check_rounded,
      eyebrow: 'Resolution',
      title: widget.resolved ? 'Resolution recorded' : 'Resolution gate',
      subtitle: widget.resolved
          ? 'Closed case summary and disposition.'
          : 'Close only after the required checks are complete.',
      badge: DetailChip(
        label: widget.resolved ? 'CLOSED' : '${(progress * 100).round()}%',
        color: widget.resolved
            ? EcColors.emerald700
            : complete
            ? EcColors.emerald700
            : EcColors.amber800,
        soft: widget.resolved
            ? EcColors.mint
            : complete
            ? EcColors.mint
            : EcColors.amberSoft,
        fontSize: 9,
        dense: true,
      ),
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
      child: widget.resolved
          ? _closed(context)
          : _open(context, checklist, complete, progress, required),
    );
  }

  Widget _open(
    BuildContext context,
    List<DetailChecklistItem> checklist,
    bool complete,
    double progress,
    List<DetailChecklistItem> required,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${_done.where((id) => required.any((item) => item.id == id)).length} of ${required.length} required checks',
                style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
              ),
            ),
            DetailChip(
              label: complete ? 'READY' : 'BLOCKED',
              color: complete ? EcColors.emerald700 : EcColors.amber800,
              soft: complete ? EcColors.mint : EcColors.amberSoft,
              fontSize: 9,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 6),
        DetailMeter(
          value: progress,
          color: complete ? EcColors.emerald600 : EcColors.amber,
          track: EcColors.mint,
          height: 6,
        ),
        const SizedBox(height: 9),
        for (final item in checklist)
          DetailCheckRow(
            label: item.label,
            detail: item.detail,
            checked: _done.contains(item.id),
            onTap: widget.resolved
                ? null
                : () {
                    setState(() {
                      if (_done.contains(item.id)) {
                        _done.remove(item.id);
                      } else {
                        _done.add(item.id);
                      }
                      _attempted = false;
                    });
                  },
          ),
        const SizedBox(height: 8),
        const DetailDivider(label: 'Disposition'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final option in DetailSample.resolutionDispositions(
              widget.report,
            ))
              DetailChip(
                label: option,
                color: _disposition == option ? Colors.white : EcColors.inkSoft,
                soft: _disposition == option
                    ? EcColors.emerald700
                    : Colors.white,
                fontSize: 9,
                dense: true,
                onTap: () => setState(() => _disposition = option),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _summary,
          maxLines: 2,
          maxLength: 180,
          style: EcTheme.small.copyWith(
            fontSize: 10.5,
            height: 1.45,
            color: EcColors.ink,
          ),
          decoration: InputDecoration(
            hintText: 'Resolution summary for the record…',
            hintStyle: EcTheme.tiny.copyWith(
              fontSize: 10,
              color: EcColors.mutedSoft,
            ),
            filled: true,
            fillColor: EcColors.surface2,
            counterText: '',
            contentPadding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: EcColors.hairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: EcColors.hairline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: EcColors.emerald500),
            ),
          ),
        ),
        if (_attempted && !complete) ...[
          const SizedBox(height: 3),
          const DetailBanner(
            tone: DetailBannerTone.warn,
            icon: Icons.checklist_rounded,
            message: 'Complete the required checks before closing the case.',
            compact: true,
          ),
        ],
        if (_attempted && complete && _summary.text.trim().isEmpty) ...[
          const SizedBox(height: 3),
          const DetailBanner(
            tone: DetailBannerTone.warn,
            icon: Icons.notes_rounded,
            message: 'Add a short resolution summary for the record.',
            compact: true,
          ),
        ],
        const SizedBox(height: 8),
        DetailButton(
          label: 'Resolve & close case',
          icon: Icons.check_circle_rounded,
          tone: DetailButtonTone.primary,
          size: DetailButtonSize.medium,
          expand: true,
          onPressed: () => _attemptClose(complete),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: DetailButton(
                label: _draftSaved ? 'Draft saved' : 'Save draft',
                icon: _draftSaved ? Icons.check_rounded : Icons.save_rounded,
                tone: DetailButtonTone.secondary,
                size: DetailButtonSize.small,
                onPressed: () {
                  setState(() => _draftSaved = true);
                  widget.onSaveDraft?.call();
                },
                expand: true,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: DetailButton(
                label: 'Attach evidence',
                icon: Icons.attach_file_rounded,
                tone: DetailButtonTone.ghost,
                size: DetailButtonSize.small,
                onPressed: widget.onAttachEvidence,
                expand: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Closing is a demo in this preview. In production, the desk confirms the disposition and the audit trail records the actor.',
          style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.4),
        ),
      ],
    );
  }

  Widget _closed(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: EcColors.mint,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: EcColors.emerald100),
          ),
          child: Row(
            children: [
              const DetailIconTile(
                icon: Icons.check_circle_rounded,
                color: EcColors.emerald700,
                soft: Colors.white,
                size: 36,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Disposition · sample',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 9,
                        color: EcColors.emerald700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      _disposition,
                      style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Closed ${detailAgo(widget.report.sentAt.add(const Duration(minutes: 18)))} · ${widget.report.primary}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _summary.text.trim().isEmpty
              ? 'The sample closing note confirms the scene was cleared and the case was closed in this preview.'
              : _summary.text.trim(),
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            height: 1.5,
            color: EcColors.inkSoft,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DetailButton(
                label: 'Download summary',
                icon: Icons.download_rounded,
                tone: DetailButtonTone.secondary,
                size: DetailButtonSize.small,
                onPressed: widget.onDownload,
                expand: true,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: DetailButton(
                label: 'Request reopen',
                icon: Icons.restart_alt_rounded,
                tone: DetailButtonTone.ghost,
                size: DetailButtonSize.small,
                onPressed: widget.onReopen,
                expand: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _attemptClose(bool complete) {
    setState(() => _attempted = true);
    if (!complete || _summary.text.trim().isEmpty) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            !complete
                ? 'Complete the required checklist first.'
                : 'Add a short resolution summary first.',
          ),
        ),
      );
      return;
    }
    widget.onResolve?.call(_disposition, _summary.text.trim());
  }
}
