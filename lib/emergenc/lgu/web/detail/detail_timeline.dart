import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_kit.dart';
import 'detail_models.dart';

// ---------------------------------------------------------------------------
// Timeline panel
// ---------------------------------------------------------------------------

class DetailTimelinePanel extends StatefulWidget {
  const DetailTimelinePanel({
    super.key,
    required this.report,
    this.onAddUpdate,
    this.onOpenAudit,
    this.onAttach,
    this.onEventAction,
  });

  final EcReport report;
  final ValueChanged<String>? onAddUpdate;
  final VoidCallback? onOpenAudit;
  final VoidCallback? onAttach;
  final ValueChanged<DetailEvent>? onEventAction;

  @override
  State<DetailTimelinePanel> createState() => _DetailTimelinePanelState();
}

class _DetailTimelinePanelState extends State<DetailTimelinePanel> {
  late List<DetailEvent> _events = DetailSample.timeline(widget.report);
  final TextEditingController _controller = TextEditingController();
  String _filter = 'All';
  String? _expanded;
  bool _showAll = false;
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (_charCount != _controller.text.length) {
        setState(() => _charCount = _controller.text.length);
      }
    });
  }

  @override
  void didUpdateWidget(covariant DetailTimelinePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report.id != widget.report.id) {
      setState(() {
        _events = DetailSample.timeline(widget.report);
        _controller.clear();
        _charCount = 0;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{
      'All': _events.length,
      'Actions': _events
          .where(
            (event) =>
                event.kind == DetailEventKind.acknowledgement ||
                event.kind == DetailEventKind.dispatch ||
                event.kind == DetailEventKind.arrival ||
                event.kind == DetailEventKind.resolution,
          )
          .length,
      'Updates': _events
          .where(
            (event) =>
                event.kind == DetailEventKind.update ||
                event.kind == DetailEventKind.note,
          )
          .length,
      'System': _events
          .where(
            (event) =>
                event.kind == DetailEventKind.system ||
                event.kind == DetailEventKind.triage ||
                event.kind == DetailEventKind.routing ||
                event.kind == DetailEventKind.privacy,
          )
          .length,
    };
    final filtered = _filtered(_filter);
    final visible = _showAll ? filtered : filtered.take(7).toList();
    final closed = widget.report.status == EcReportStatus.resolved;

    return DetailPanel(
      icon: Icons.timeline_rounded,
      eyebrow: 'Activity',
      title: 'Timeline & updates',
      subtitle: 'Every acknowledgment, action and note, in order.',
      badge: closed
          ? const DetailChip(
              label: 'CLOSED',
              color: EcColors.emerald700,
              soft: EcColors.mint,
              fontSize: 9,
              dense: true,
            )
          : DetailChip(
              label: 'LIVE',
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
              dot: true,
              fontSize: 9,
              dense: true,
            ),
      trailing: DetailIconButton(
        icon: Icons.receipt_long_rounded,
        tooltip: 'Open audit trail',
        onPressed: widget.onOpenAudit,
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      footer: _footer(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TimelineSummary(
            report: widget.report,
            events: _events,
            closed: closed,
          ),
          const SizedBox(height: 12),
          _filterRow(counts),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            const DetailEmpty(
              icon: Icons.filter_alt_off_rounded,
              title: 'Nothing in this filter',
              message: 'Choose another category to see the case activity.',
            )
          else
            _TimelineList(
              events: visible,
              expanded: _expanded,
              onExpand: (event) => setState(
                () => _expanded = _expanded == event.id ? null : event.id,
              ),
              onAction: widget.onEventAction,
            ),
          if (filtered.length > 7) ...[
            const SizedBox(height: 4),
            Center(
              child: DetailButton(
                label: _showAll
                    ? 'Show fewer events'
                    : 'Show ${filtered.length - 7} earlier events',
                icon: _showAll
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                tone: DetailButtonTone.ghost,
                size: DetailButtonSize.small,
                onPressed: () => setState(() => _showAll = !_showAll),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _Composer(
            controller: _controller,
            charCount: _charCount,
            prompts: _prompts(),
            onPrompt: (prompt) {
              _controller.text = prompt;
              _controller.selection = TextSelection.collapsed(
                offset: _controller.text.length,
              );
            },
            onAttach: widget.onAttach,
            onPost: _post,
          ),
        ],
      ),
    );
  }

  List<DetailEvent> _filtered(String filter) {
    return switch (filter) {
      'Actions' =>
        _events
            .where(
              (event) =>
                  event.kind == DetailEventKind.acknowledgement ||
                  event.kind == DetailEventKind.dispatch ||
                  event.kind == DetailEventKind.arrival ||
                  event.kind == DetailEventKind.resolution,
            )
            .toList(),
      'Updates' =>
        _events
            .where(
              (event) =>
                  event.kind == DetailEventKind.update ||
                  event.kind == DetailEventKind.note,
            )
            .toList(),
      'System' =>
        _events
            .where(
              (event) =>
                  event.kind == DetailEventKind.system ||
                  event.kind == DetailEventKind.triage ||
                  event.kind == DetailEventKind.routing ||
                  event.kind == DetailEventKind.privacy,
            )
            .toList(),
      _ => _events,
    };
  }

  List<String> _prompts() {
    return switch (widget.report.cluster) {
      EcCluster.fire => const [
        'Access lane is clear',
        'Second floor checked',
        'Unit is on scene',
      ],
      EcCluster.welfare => const [
        'Identity protected',
        'Safe location confirmed',
        'CSWDO notified',
      ],
      EcCluster.medical => const [
        'Ambulance en route',
        'Patient assessed',
        'Scene is safe',
      ],
      _ => const ['Responder assigned', 'Scene confirmed', 'Area is clear'],
    };
  }

  void _post() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Write a short update first.')),
      );
      return;
    }
    final event = DetailEvent(
      id: 'evt-local-${DateTime.now().microsecondsSinceEpoch}',
      at: DateTime.now(),
      title: 'Update added by front desk',
      body: text,
      actor: 'You',
      kind: DetailEventKind.update,
      state: DetailEventState.current,
      demo: true,
    );
    setState(() {
      _events.insert(0, event);
      _expanded = event.id;
      _filter = 'All';
    });
    _controller.clear();
    widget.onAddUpdate?.call(text);
  }

  Widget _filterRow(Map<String, int> counts) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final entry in counts.entries)
          DetailChip(
            label: '${entry.key} · ${entry.value}',
            color: _filter == entry.key ? Colors.white : EcColors.inkSoft,
            soft: _filter == entry.key ? EcColors.emerald700 : Colors.white,
            fontSize: 9.5,
            dense: true,
            onTap: () => setState(() => _filter = entry.key),
          ),
      ],
    );
  }

  Widget _footer(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: DetailMeta(
            icon: Icons.info_outline_rounded,
            label: 'Times and acknowledgments are sample data',
            fontSize: 9,
          ),
        ),
        const SizedBox(width: 6),
        DetailChip(
          label: 'DEMO',
          color: EcColors.amber800,
          soft: EcColors.amberSoft,
          fontSize: 9,
          dense: true,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Timeline summary
// ---------------------------------------------------------------------------

class _TimelineSummary extends StatelessWidget {
  const _TimelineSummary({
    required this.report,
    required this.events,
    required this.closed,
  });

  final EcReport report;
  final List<DetailEvent> events;
  final bool closed;

  @override
  Widget build(BuildContext context) {
    final last = events.isNotEmpty ? events.first : null;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: closed
              ? const [Color(0xFFF0FAF3), Color(0xFFE5F6EA)]
              : const [Color(0xFFF3F8FF), Color(0xFFE9F1FF)],
        ),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: closed ? EcColors.emerald100 : EcColors.blueLine,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailIconTile(
            icon: closed ? Icons.check_circle_rounded : Icons.bolt_rounded,
            color: closed ? EcColors.emerald700 : EcColors.blue800,
            soft: Colors.white.withValues(alpha: .74),
            size: 34,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DetailChip(
                      label: closed ? 'Case closed' : 'Live case',
                      color: closed ? EcColors.emerald700 : EcColors.blue800,
                      soft: Colors.white.withValues(alpha: .75),
                      fontSize: 9,
                      dense: true,
                    ),
                    DetailChip(
                      label: '${events.length} events',
                      color: EcColors.muted,
                      soft: Colors.white.withValues(alpha: .65),
                      fontSize: 9,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  last == null ? 'No activity yet' : last.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                if (last != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    '${last.actor} · ${detailClock(last.at)} · ${detailAgo(last.at)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 9.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DetailMicroLabel(
                closed ? 'Closed' : 'Open',
                fontSize: 9,
                color: closed ? EcColors.emerald700 : EcColors.blue800,
              ),
              const SizedBox(height: 2),
              Text(
                detailElapsed(report.sentAt),
                style: EcTheme.number.copyWith(
                  fontSize: 14,
                  color: closed ? EcColors.emerald700 : EcColors.blue800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Timeline list
// ---------------------------------------------------------------------------

class _TimelineList extends StatelessWidget {
  const _TimelineList({
    required this.events,
    required this.expanded,
    required this.onExpand,
    this.onAction,
  });

  final List<DetailEvent> events;
  final String? expanded;
  final ValueChanged<DetailEvent> onExpand;
  final ValueChanged<DetailEvent>? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          _TimelineRow(
            event: events[i],
            last: i == events.length - 1,
            expanded: expanded == events[i].id,
            onExpand: () => onExpand(events[i]),
            onAction: onAction,
            first: i == 0,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.last,
    required this.expanded,
    required this.onExpand,
    required this.first,
    this.onAction,
  });

  final DetailEvent event;
  final bool last;
  final bool expanded;
  final bool first;
  final VoidCallback onExpand;
  final ValueChanged<DetailEvent>? onAction;

  @override
  Widget build(BuildContext context) {
    final pending = event.state == DetailEventState.pending;
    final alert =
        event.state == DetailEventState.alert ||
        event.state == DetailEventState.missed;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 56,
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    detailClock(event.at),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: pending ? EcColors.mutedSoft : EcColors.inkSoft,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (first)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        detailDay(event.at),
                        style: EcTheme.tiny.copyWith(fontSize: 9),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 7),
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: pending ? Colors.white : event.state.soft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: pending
                          ? EcColors.borderStrong
                          : alert
                          ? EcColors.redLine
                          : event.state.color.withValues(alpha: .2),
                    ),
                    boxShadow: event.state == DetailEventState.current
                        ? [
                            BoxShadow(
                              color: EcColors.blue.withValues(alpha: .18),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    event.state == DetailEventState.done
                        ? Icons.check_rounded
                        : event.kind.icon,
                    size: 13,
                    color: pending ? EcColors.mutedSoft : event.state.color,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: pending ? EcColors.hairline : EcColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 8),
              child: _EventCard(
                event: event,
                expanded: expanded,
                onExpand: onExpand,
                onAction: onAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatefulWidget {
  const _EventCard({
    required this.event,
    required this.expanded,
    required this.onExpand,
    this.onAction,
  });

  final DetailEvent event;
  final bool expanded;
  final VoidCallback onExpand;
  final ValueChanged<DetailEvent>? onAction;

  @override
  State<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<_EventCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final pending = event.state == DetailEventState.pending;
    final alert =
        event.state == DetailEventState.alert ||
        event.state == DetailEventState.missed;
    final highlighted = event.state == DetailEventState.current;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onExpand,
        child: AnimatedContainer(
          duration: EcMotion.fast,
          padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
          decoration: BoxDecoration(
            color: pending
                ? EcColors.surface2
                : alert
                ? EcColors.redSoft.withValues(alpha: .44)
                : highlighted
                ? EcColors.blueSoft.withValues(alpha: .52)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: highlighted
                  ? EcColors.blueLine
                  : alert
                  ? EcColors.redLine
                  : _hover
                  ? EcColors.borderStrong
                  : EcColors.hairline,
            ),
            boxShadow: _hover && !pending ? DetailShadows.soft : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          event.title,
                          style: EcTheme.smallStrong.copyWith(
                            fontSize: 11.5,
                            color: pending
                                ? EcColors.mutedSoft
                                : EcColors.inkSoft,
                          ),
                        ),
                        if (event.demo)
                          const DetailChip(
                            label: 'DEMO',
                            color: EcColors.amber800,
                            soft: EcColors.amberSoft,
                            fontSize: 9,
                            dense: true,
                          ),
                        DetailChip(
                          label: event.state.label,
                          color: event.state.color,
                          soft: event.state.soft,
                          fontSize: 9,
                          dense: true,
                        ),
                        if (event.pinned)
                          const DetailChip(
                            label: 'PINNED',
                            color: EcColors.emerald700,
                            soft: EcColors.mint,
                            fontSize: 9,
                            dense: true,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  AnimatedRotation(
                    turns: widget.expanded ? .5 : 0,
                    duration: EcMotion.fast,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 15,
                      color: EcColors.mutedSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                event.body,
                maxLines: widget.expanded ? 6 : 2,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  height: 1.45,
                  color: pending ? EcColors.mutedSoft : EcColors.muted,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    event.kind.icon,
                    size: 10,
                    color: pending ? EcColors.mutedSoft : event.kind.color,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      '${event.actor}${event.meta.isEmpty ? '' : ' · ${event.meta}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(
                        fontSize: 9.5,
                        color: pending ? EcColors.mutedSoft : EcColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (event.mediaCount > 0)
                    DetailMeta(
                      icon: Icons.attach_file_rounded,
                      label: '${event.mediaCount}',
                      fontSize: 9,
                    ),
                  if (widget.expanded) ...[
                    const SizedBox(width: 4),
                    DetailMeta(
                      icon: Icons.schedule_rounded,
                      label: detailAgo(event.at),
                      fontSize: 9,
                    ),
                  ],
                ],
              ),
              if (widget.expanded) ...[
                const SizedBox(height: 8),
                Container(height: 1, color: EcColors.hairline),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DetailButton(
                            label: 'Add footnote',
                            icon: Icons.add_comment_rounded,
                            tone: DetailButtonTone.ghost,
                            size: DetailButtonSize.small,
                            onPressed: () => widget.onAction?.call(event),
                          ),
                          DetailButton(
                            label: 'Open at time',
                            icon: Icons.open_in_new_rounded,
                            tone: DetailButtonTone.ghost,
                            size: DetailButtonSize.small,
                            onPressed: () => widget.onAction?.call(event),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      detailDateTime(event.at),
                      style: EcTheme.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Composer
// ---------------------------------------------------------------------------

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.charCount,
    required this.prompts,
    required this.onPrompt,
    required this.onAttach,
    required this.onPost,
  });

  final TextEditingController controller;
  final int charCount;
  final List<String> prompts;
  final ValueChanged<String> onPrompt;
  final VoidCallback? onAttach;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const DetailIconTile(
                icon: Icons.edit_note_rounded,
                color: EcColors.emerald700,
                soft: EcColors.mint,
                size: 28,
              ),
              const SizedBox(width: 7),
              const Expanded(child: DetailMicroLabel('Add a case update')),
              DetailChip(
                label: 'INTERNAL',
                color: EcColors.violet,
                soft: EcColors.violetSoft,
                icon: Icons.lock_outline_rounded,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextField(
            controller: controller,
            maxLines: 3,
            maxLength: 240,
            style: EcTheme.small.copyWith(
              fontSize: 11.5,
              height: 1.45,
              color: EcColors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'What changed? Keep it factual and safe to share with handling offices…',
              hintStyle: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                height: 1.45,
                color: EcColors.mutedSoft,
              ),
              filled: true,
              fillColor: Colors.white,
              counterText: '$charCount / 240',
              counterStyle: EcTheme.tiny.copyWith(fontSize: 9),
              contentPadding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.emerald500),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final prompt in prompts)
                DetailChip(
                  label: prompt,
                  color: EcColors.muted,
                  soft: Colors.white,
                  fontSize: 9,
                  dense: true,
                  onTap: () => onPrompt(prompt),
                ),
            ],
          ),
          const SizedBox(height: 7),
          LayoutBuilder(
            builder: (context, constraints) {
              final tight = constraints.maxWidth < 360;
              if (tight) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const DetailMeta(
                          icon: Icons.visibility_off_rounded,
                          label: 'Not public',
                          fontSize: 9,
                        ),
                        const Spacer(),
                        DetailButton(
                          label: 'Post update',
                          icon: Icons.send_rounded,
                          tone: DetailButtonTone.primary,
                          size: DetailButtonSize.small,
                          onPressed: onPost,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: DetailButton(
                        label: 'Attach',
                        icon: Icons.attach_file_rounded,
                        tone: DetailButtonTone.ghost,
                        size: DetailButtonSize.small,
                        onPressed: onAttach,
                      ),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  DetailButton(
                    label: 'Attach',
                    icon: Icons.attach_file_rounded,
                    tone: DetailButtonTone.ghost,
                    size: DetailButtonSize.small,
                    onPressed: onAttach,
                  ),
                  const Spacer(),
                  const DetailMeta(
                    icon: Icons.visibility_off_rounded,
                    label: 'Not public',
                    fontSize: 9,
                  ),
                  const SizedBox(width: 7),
                  DetailButton(
                    label: 'Post update',
                    icon: Icons.send_rounded,
                    tone: DetailButtonTone.primary,
                    size: DetailButtonSize.small,
                    onPressed: onPost,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
