import 'dart:async';

import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';
import '../../../theme/ec_tokens.dart';
import 'inbox_kit.dart';
import 'inbox_models.dart';

// ---------------------------------------------------------------------------
// Inbox actions
//
// Acknowledgment, escalation, assignment and closure all happen in small,
// deliberate surfaces. Each action returns a typed result so the queue state
// stays in one place. Demo labels are always visible.
// ---------------------------------------------------------------------------

enum InboxToastTone { success, info, warning, danger, violet }

class InboxToastData {
  const InboxToastData({
    required this.title,
    required this.message,
    this.tone = InboxToastTone.success,
    this.icon = Icons.check_circle_rounded,
  });

  final String title;
  final String message;
  final InboxToastTone tone;
  final IconData icon;
}

void showInboxToast(BuildContext context, InboxToastData data) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => _InboxToastOverlay(data: data, onDone: remove),
  );
  overlay.insert(entry);
}

class _InboxToastOverlay extends StatefulWidget {
  const _InboxToastOverlay({required this.data, required this.onDone});

  final InboxToastData data;
  final VoidCallback onDone;

  @override
  State<_InboxToastOverlay> createState() => _InboxToastOverlayState();
}

class _InboxToastOverlayState extends State<_InboxToastOverlay> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _timer = Timer(const Duration(milliseconds: 3400), () {
      if (!mounted) return;
      setState(() => _visible = false);
      Timer(const Duration(milliseconds: 220), () {
        if (mounted) widget.onDone();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (color, soft, icon) = switch (widget.data.tone) {
      InboxToastTone.success => (
        EcColors.emerald700,
        EcColors.mint,
        widget.data.icon,
      ),
      InboxToastTone.info => (
        EcColors.blue800,
        EcColors.blueSoft,
        widget.data.icon,
      ),
      InboxToastTone.warning => (
        EcColors.amber800,
        EcColors.amberSoft,
        widget.data.icon,
      ),
      InboxToastTone.danger => (
        EcColors.red700,
        EcColors.redSoft,
        widget.data.icon,
      ),
      InboxToastTone.violet => (
        EcColors.violet,
        EcColors.violetSoft,
        widget.data.icon,
      ),
    };
    return Positioned(
      left: 16,
      right: 16,
      bottom: 18,
      child: SafeArea(
        top: false,
        child: IgnorePointer(
          ignoring: true,
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: AnimatedSlide(
              offset: _visible ? Offset.zero : const Offset(0, .08),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(11, 10, 13, 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: EcColors.border),
                      boxShadow: InboxShadows.floating,
                    ),
                    child: Row(
                      children: [
                        InboxIconTile(
                          icon: icon,
                          size: 34,
                          color: color,
                          soft: soft,
                          radius: 10,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.data.title,
                                style: InboxText.bodyStrong.copyWith(
                                  fontSize: 11.5,
                                  color: color,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                widget.data.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: InboxText.tiny.copyWith(fontSize: 9.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: EcColors.canvasAlt,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: EcColors.hairline),
                          ),
                          child: Text(
                            'DEMO',
                            style: InboxText.label.copyWith(
                              fontSize: 9,
                              letterSpacing: .6,
                              color: EcColors.muted2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Typed action results
// ---------------------------------------------------------------------------

class InboxEscalation {
  const InboxEscalation({
    required this.office,
    required this.reason,
    required this.note,
  });

  final String office;
  final String reason;
  final String note;
}

class InboxResolution {
  const InboxResolution({required this.outcome, required this.note});

  final String outcome;
  final String note;
}

enum InboxMoreAction { assign, copyId, privacy, call911, merge, mute }

extension InboxMoreActionX on InboxMoreAction {
  String get label => switch (this) {
    InboxMoreAction.assign => 'Assign another desk',
    InboxMoreAction.copyId => 'Copy report ID',
    InboxMoreAction.privacy => 'Review privacy access',
    InboxMoreAction.call911 => '911 first reminder',
    InboxMoreAction.merge => 'Merge duplicate reports',
    InboxMoreAction.mute => 'Mute this thread',
  };

  IconData get icon => switch (this) {
    InboxMoreAction.assign => Icons.alt_route_rounded,
    InboxMoreAction.copyId => Icons.content_copy_rounded,
    InboxMoreAction.privacy => Icons.lock_outline_rounded,
    InboxMoreAction.call911 => Icons.emergency_share_rounded,
    InboxMoreAction.merge => Icons.merge_rounded,
    InboxMoreAction.mute => Icons.notifications_off_outlined,
  };

  Color get color => switch (this) {
    InboxMoreAction.assign => EcColors.blue800,
    InboxMoreAction.copyId => EcColors.emerald700,
    InboxMoreAction.privacy => EcColors.violet,
    InboxMoreAction.call911 => EcColors.red700,
    InboxMoreAction.merge => EcColors.amber800,
    InboxMoreAction.mute => EcColors.muted,
  };
}

// ---------------------------------------------------------------------------
// Action bar
// ---------------------------------------------------------------------------

class InboxActionBar extends StatelessWidget {
  const InboxActionBar({
    super.key,
    required this.report,
    required this.onAcknowledge,
    required this.onEscalate,
    required this.onResolve,
    required this.onAssign,
    required this.onMore,
    this.compact = false,
  });

  final WebInboxReport report;
  final VoidCallback onAcknowledge;
  final VoidCallback onEscalate;
  final VoidCallback onResolve;
  final VoidCallback onAssign;
  final ValueChanged<InboxMoreAction> onMore;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final canAcknowledge = report.isFresh;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 390;
        final primary = InboxButton(
          label: canAcknowledge
              ? 'Acknowledge & claim'
              : 'Already acknowledged',
          icon: canAcknowledge
              ? Icons.check_circle_outline_rounded
              : Icons.verified_rounded,
          tone: canAcknowledge ? InboxButtonTone.primary : InboxButtonTone.soft,
          expand: true,
          height: compact ? 36 : 40,
          fontSize: compact ? 10.5 : 11.5,
          onPressed: onAcknowledge,
        );
        final escalate = InboxButton(
          label: 'Escalate',
          icon: Icons.escalator_warning_rounded,
          tone: InboxButtonTone.danger,
          expand: stack,
          height: compact ? 36 : 40,
          fontSize: compact ? 10.5 : 11.5,
          onPressed: onEscalate,
        );
        final resolve = InboxButton(
          label: 'Resolve',
          icon: Icons.task_alt_rounded,
          tone: InboxButtonTone.soft,
          expand: stack,
          height: compact ? 36 : 40,
          fontSize: compact ? 10.5 : 11.5,
          onPressed: onResolve,
        );
        final more = InboxMenuButton<InboxMoreAction>(
          entries: [
            for (final action in InboxMoreAction.values)
              InboxMenuEntry(
                value: action,
                label: action.label,
                icon: action.icon,
                color: action.color,
              ),
          ],
          onSelected: onMore,
          tooltip: 'More actions',
          child: InboxIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'More actions',
            size: compact ? 36 : 40,
            iconSize: 17,
            onPressed: () {},
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (stack) ...[
              primary,
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: escalate),
                  const SizedBox(width: 6),
                  Expanded(child: resolve),
                  const SizedBox(width: 6),
                  InboxIconButton(
                    icon: Icons.person_add_alt_1_rounded,
                    tooltip: 'Assign another desk',
                    size: 34,
                    iconSize: 15,
                    onPressed: onAssign,
                  ),
                  const SizedBox(width: 4),
                  more,
                ],
              ),
            ] else
              Row(
                children: [
                  Expanded(flex: 5, child: primary),
                  const SizedBox(width: 6),
                  escalate,
                  const SizedBox(width: 6),
                  resolve,
                  const SizedBox(width: 6),
                  InboxIconButton(
                    icon: Icons.person_add_alt_1_rounded,
                    tooltip: 'Assign another desk',
                    size: compact ? 36 : 40,
                    iconSize: 16,
                    onPressed: onAssign,
                  ),
                  const SizedBox(width: 6),
                  more,
                ],
              ),
            if (report.isFresh) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 11,
                    color: EcColors.amber800,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Resident would see an acknowledgment immediately. ${report.ackLabel} on the desk clock.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InboxText.tiny.copyWith(
                        fontSize: 9.5,
                        color: EcColors.amber800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Dialog chrome
// ---------------------------------------------------------------------------

class InboxDialogSurface extends StatelessWidget {
  const InboxDialogSurface({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.actions,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
    this.width = 470,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget actions;
  final Color color;
  final Color soft;
  final double width;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: EcColors.hairline),
            boxShadow: InboxShadows.floating,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [soft.withValues(alpha: .75), Colors.white],
                  ),
                  border: const Border(
                    bottom: BorderSide(color: EcColors.hairline),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InboxIconTile(
                      icon: icon,
                      size: 40,
                      color: color,
                      soft: soft,
                      radius: 12,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow.toUpperCase(),
                            style: InboxText.eyebrow.copyWith(color: color),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            title,
                            style: InboxText.heading.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: InboxText.tiny.copyWith(
                              fontSize: 10,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    InboxIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      size: 30,
                      iconSize: 15,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                  child: child,
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 11, 18, 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFFBFEFC),
                  border: Border(top: BorderSide(color: EcColors.hairline)),
                ),
                child: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.icon,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
  });

  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return InboxPressable(
      onTap: onTap,
      scale: .99,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
        decoration: BoxDecoration(
          color: selected ? soft.withValues(alpha: .7) : Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? color.withValues(alpha: .4) : EcColors.border,
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : EcColors.canvasAlt,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: InboxText.bodyStrong.copyWith(
                      fontSize: 11,
                      color: selected ? color : EcColors.ink2,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: InboxText.tiny.copyWith(fontSize: 9),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : Colors.transparent,
                border: Border.all(
                  color: selected ? color : EcColors.borderStrong,
                  width: 1.4,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escalation
// ---------------------------------------------------------------------------

const List<String> _escalationReasons = [
  'No acknowledgment inside the desk clock',
  'Needs a specialised asset this desk does not have',
  'The backup desk has clearer jurisdiction',
  'The resident asked for another office',
  'Responder safety risk on this route',
];

Future<InboxEscalation?> showInboxEscalateDialog(
  BuildContext context, {
  required WebInboxReport report,
}) async {
  final note = TextEditingController();
  var selected = _escalationReasons.first;
  String? office;
  final result = await showDialog<InboxEscalation>(
    context: context,
    barrierColor: EcColors.deepOverlay.withValues(alpha: .32),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          office ??= report.backupOffice;
          final targets = <String>{
            report.backupOffice,
            ...report.supportOffices,
            report.primaryOffice,
          }.toList();
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: InboxDialogSurface(
              icon: Icons.escalator_warning_rounded,
              eyebrow: 'Escalate · demo action',
              title: 'Hand this report to a backup desk',
              subtitle:
                  '${report.id} · ${report.title} · ${report.place}. The resident sees the new owner and the reason you pick.',
              color: EcColors.red700,
              soft: EcColors.redSoft,
              actions: Row(
                children: [
                  InboxButton(
                    label: 'Cancel',
                    tone: InboxButtonTone.ghost,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  InboxButton(
                    label: 'Escalate report',
                    icon: Icons.arrow_forward_rounded,
                    tone: InboxButtonTone.primary,
                    onPressed: () {
                      Navigator.of(context).pop(
                        InboxEscalation(
                          office: office ?? report.backupOffice,
                          reason: selected,
                          note: note.text.trim(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WHY ESCALATE',
                    style: InboxText.label.copyWith(
                      fontSize: 9,
                      letterSpacing: .7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final reason in _escalationReasons)
                    _ChoiceRow(
                      label: reason,
                      subtitle: reason == _escalationReasons.first
                          ? 'The clock is the clearest reason; no judgment needed.'
                          : 'Recorded in the timeline with your action.',
                      selected: selected == reason,
                      onTap: () => setState(() => selected = reason),
                      icon: Icons.radio_button_checked_rounded,
                      color: EcColors.red700,
                      soft: EcColors.redSoft,
                    ),
                  const SizedBox(height: 5),
                  Text(
                    'HAND TO',
                    style: InboxText.label.copyWith(
                      fontSize: 9,
                      letterSpacing: .7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final target in targets)
                        InboxPressable(
                          onTap: () => setState(() => office = target),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: office == target
                                  ? EcColors.emerald50
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: office == target
                                    ? EcColors.emerald200
                                    : EcColors.border,
                              ),
                            ),
                            child: Text(
                              target,
                              style: InboxText.labelStrong.copyWith(
                                fontSize: 9.5,
                                color: office == target
                                    ? EcColors.emerald700
                                    : EcColors.ink2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Text(
                    'NOTE FOR THE BACKUP DESK',
                    style: InboxText.label.copyWith(
                      fontSize: 9,
                      letterSpacing: .7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InboxTextField(
                    controller: note,
                    hint: 'Optional: what the backup desk needs to know.',
                    minLines: 2,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  InboxNotice(
                    title: 'Escalation is a demo action.',
                    message: 'No real office is notified. In production the backup desk would receive the full timeline and the resident would see the new owner.',
                    icon: Icons.science_outlined,
                    color: EcColors.amber800,
                    soft: EcColors.amberSoft,
                    border: EcColors.amberLine,
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  note.dispose();
  return result;
}

// ---------------------------------------------------------------------------
// Resolution
// ---------------------------------------------------------------------------

const List<String> _resolutionOutcomes = [
  'Resolved on scene',
  'Referred to another desk',
  'Duplicate · merged with another report',
  'No action needed after verification',
  'Unable to locate the reported place',
];

Future<InboxResolution?> showInboxResolveDialog(
  BuildContext context, {
  required WebInboxReport report,
}) async {
  final note = TextEditingController();
  var outcome = _resolutionOutcomes.first;
  final result = await showDialog<InboxResolution>(
    context: context,
    barrierColor: EcColors.deepOverlay.withValues(alpha: .32),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: InboxDialogSurface(
              icon: Icons.task_alt_rounded,
              eyebrow: 'Close the loop · demo action',
              title: 'Resolve this report',
              subtitle:
                  '${report.id} · ${report.title}. A closure is visible to the resident, so write one plain sentence about what happened.',
              color: EcColors.emerald700,
              soft: EcColors.mint,
              actions: Row(
                children: [
                  InboxButton(
                    label: 'Cancel',
                    tone: InboxButtonTone.ghost,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  InboxButton(
                    label: 'Resolve report',
                    icon: Icons.check_rounded,
                    tone: InboxButtonTone.primary,
                    onPressed: () {
                      Navigator.of(context).pop(
                        InboxResolution(
                          outcome: outcome,
                          note: note.text.trim(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OUTCOME',
                    style: InboxText.label.copyWith(
                      fontSize: 9,
                      letterSpacing: .7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final item in _resolutionOutcomes)
                    _ChoiceRow(
                      label: item,
                      subtitle: item == _resolutionOutcomes.first
                          ? 'The common, honest closure.'
                          : 'Adds a matching tag to the resident-visible record.',
                      selected: outcome == item,
                      onTap: () => setState(() => outcome = item),
                      icon: Icons.task_alt_rounded,
                    ),
                  const SizedBox(height: 9),
                  Text(
                    'CLOSURE NOTE',
                    style: InboxText.label.copyWith(
                      fontSize: 9,
                      letterSpacing: .7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InboxTextField(
                    controller: note,
                    hint: 'What happened, in one sentence a neighbor can read.',
                    minLines: 2,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  InboxNotice(
                    title: 'Closures are public to the reporter.',
                    message: 'Keep names, phone numbers and restricted welfare details out of this note unless the case is already restricted to the right desk.',
                    icon: Icons.visibility_outlined,
                    color: EcColors.violet,
                    soft: EcColors.violetSoft,
                    border: EcColors.violetLine,
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  note.dispose();
  return result;
}

// ---------------------------------------------------------------------------
// Assignment sheet
// ---------------------------------------------------------------------------

Future<String?> showInboxAssignSheet(
  BuildContext context, {
  required WebInboxReport report,
}) {
  final offices = <String>{
    report.primaryOffice,
    report.backupOffice,
    ...report.supportOffices,
  }.toList();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: EcColors.deepOverlay.withValues(alpha: .28),
    builder: (context) {
      return Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: EcColors.hairline),
          boxShadow: InboxShadows.floating,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EcColors.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  InboxIconTile(
                    icon: Icons.person_add_alt_1_rounded,
                    size: 38,
                    color: EcColors.blue800,
                    soft: EcColors.blueSoft,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assign another desk',
                          style: InboxText.heading.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${report.id} · the chosen desk becomes the owner of the next step.',
                          style: InboxText.tiny.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              for (final office in offices)
                InboxPressable(
                  onTap: () => Navigator.of(context).pop(office),
                  scale: .99,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                    decoration: BoxDecoration(
                      color: office == report.office
                          ? EcColors.emerald50
                          : Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: office == report.office
                            ? EcColors.emerald200
                            : EcColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        InboxAvatar(
                          label: webInitials(office),
                          size: 30,
                          color: EcColors.emerald700,
                          soft: EcColors.mint,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                office,
                                style: InboxText.bodyStrong.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                office == report.primaryOffice
                                    ? 'Primary desk'
                                    : office == report.backupOffice
                                    ? 'Backup desk'
                                    : 'Supporting desk',
                                style: InboxText.tiny.copyWith(fontSize: 9),
                              ),
                            ],
                          ),
                        ),
                        if (office == report.office)
                          const InboxPill(
                            label: 'Current',
                            color: EcColors.emerald700,
                            soft: EcColors.mint,
                            fontSize: 9,
                          )
                        else
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: EcColors.muted2,
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 3),
              Text(
                'Demo only. Assigning does not notify a real office.',
                style: InboxText.tiny.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// 911 dialog
// ---------------------------------------------------------------------------

Future<void> showInbox911Dialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierColor: EcColors.deepOverlay.withValues(alpha: .36),
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: EcColors.sosLine),
              boxShadow: InboxShadows.floating,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: EcGradients.sos,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.emergency_share_rounded,
                        size: 21,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '911 stays the first line',
                            style: InboxText.heading.copyWith(fontSize: 18),
                          ),
                          Text(
                            'Life-threatening danger, fire, or a crime in progress.',
                            style: InboxText.tiny.copyWith(fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: EcColors.sosSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EcColors.sosLine),
                  ),
                  child: Text(
                    'This office inbox is the LGU record. It does not dispatch 911. '
                    'If someone is in immediate danger, call 911 now, then log the '
                    'report here so the right desk has a paper trail.',
                    style: InboxText.tiny.copyWith(
                      fontSize: 10,
                      height: 1.5,
                      color: EcColors.sosDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Demo dialog. No call is placed.',
                  style: InboxText.tiny.copyWith(fontSize: 9.5),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InboxButton(
                        label: 'Back to the queue',
                        tone: InboxButtonTone.soft,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InboxButton(
                      label: 'I understand',
                      icon: Icons.check_rounded,
                      tone: InboxButtonTone.primary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Reply composer
// ---------------------------------------------------------------------------

class InboxReplyComposer extends StatefulWidget {
  const InboxReplyComposer({
    super.key,
    required this.report,
    required this.onSend,
    this.compact = false,
  });

  final WebInboxReport report;
  final ValueChanged<String> onSend;
  final bool compact;

  @override
  State<InboxReplyComposer> createState() => _InboxReplyComposerState();
}

class _InboxReplyComposerState extends State<InboxReplyComposer> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    setState(() {});
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final reply in widget.report.quickReplies.take(3))
              InboxPressable(
                onTap: () {
                  _controller.text = reply;
                  setState(() {});
                  _focus.requestFocus();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: EcColors.mint,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: EcColors.emerald100),
                  ),
                  child: Text(
                    reply,
                    style: InboxText.label.copyWith(
                      fontSize: 9.5,
                      color: EcColors.emerald700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 7, 7),
          decoration: BoxDecoration(
            color: EcColors.canvasAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EcColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                focusNode: _focus,
                minLines: 1,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                cursorColor: EcColors.emerald600,
                style: InboxText.body.copyWith(
                  fontSize: 12,
                  color: EcColors.ink,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: widget.report.isRestricted
                      ? 'Reply privately to the authorized desk…'
                      : 'Write a resident-visible update…',
                  hintStyle: InboxText.tiny.copyWith(
                    fontSize: 10,
                    color: EcColors.muted2,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.visibility_outlined,
                    size: 11,
                    color: EcColors.muted2,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.report.isRestricted
                          ? 'Restricted thread · authorized users only'
                          : 'Visible to the reporter · demo update',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InboxText.tiny.copyWith(fontSize: 9),
                    ),
                  ),
                  InboxButton(
                    label: 'Send',
                    icon: Icons.arrow_upward_rounded,
                    tone: _controller.text.trim().isEmpty
                        ? InboxButtonTone.ghost
                        : InboxButtonTone.primary,
                    height: 29,
                    fontSize: 9.5,
                    onPressed: _controller.text.trim().isEmpty ? null : _send,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Simple inset text field
// ---------------------------------------------------------------------------

class InboxTextField extends StatelessWidget {
  const InboxTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 3,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      onChanged: onChanged,
      cursorColor: EcColors.emerald600,
      style: InboxText.body.copyWith(fontSize: 12, color: EcColors.ink),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: EcColors.canvasAlt,
        hintText: hint,
        hintStyle: InboxText.tiny.copyWith(
          fontSize: 10,
          color: EcColors.muted2,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EcColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EcColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EcColors.emerald500, width: 1.4),
        ),
      ),
    );
  }
}
