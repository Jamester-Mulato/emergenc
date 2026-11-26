import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;
import 'alerts_models.dart';
import 'alerts_painters.dart';
import 'alerts_panels.dart';
import 'alerts_widgets.dart';

class AlertsSheetShell extends StatelessWidget {
  const AlertsSheetShell({
    super.key,
    required this.child,
    this.maxHeightFactor = .88,
  });

  final Widget child;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
      ),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class AlertsSheetGrip extends StatelessWidget {
  const AlertsSheetGrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: EcColors.borderStrong,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

Future<void> showAdvisorySheet(
  BuildContext context, {
  required AlertItem alert,
  required VoidCallback onSave,
  required VoidCallback onShare,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                EcIconTile(
                  icon: alert.kind.icon,
                  color: alert.kind.color,
                  soft: alert.kind.soft,
                  size: 42,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.official ? 'OFFICIAL ADVISORY' : 'CITIZEN ALERT',
                        style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        alert.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.h3.copyWith(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 5,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AlertsLevelPill(level: alert.level, fontSize: 10.5),
                AlertsSourceBadge(source: alert.source, fontSize: 10.5),
                if (alert.official)
                  const AlertsSheetTag(
                    icon: Icons.verified_rounded,
                    label: 'Verified source',
                  ),
                AlertsSheetTag(icon: Icons.schedule_rounded, label: alert.time),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: alert.level.soft,
                borderRadius: BorderRadius.circular(EcRadius.md),
                border: Border.all(
                  color: alert.level.color.withValues(alpha: .14),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(alert.level.icon, size: 16, color: alert.level.color),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.level.instruction,
                          style: EcTheme.smallStrong.copyWith(
                            fontSize: 11,
                            color: alert.level.color,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          alert.summary,
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            color: alert.level.color.withValues(alpha: .92),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 11),
            Text(alert.body, style: EcTheme.body.copyWith(fontSize: 12.5)),
            const SizedBox(height: 12),
            AlertsSheetInfoRow(
              icon: Icons.location_on_rounded,
              label: 'Area',
              value: alert.location,
            ),
            const SizedBox(height: 6),
            AlertsSheetInfoRow(
              icon: Icons.account_balance_rounded,
              label: 'Source',
              value: alert.source.label,
            ),
            if (alert.issuedAt != null) ...[
              const SizedBox(height: 6),
              AlertsSheetInfoRow(
                icon: Icons.campaign_rounded,
                label: 'Issued',
                value: alert.issuedAt!,
              ),
            ],
            if (alert.validUntil != null) ...[
              const SizedBox(height: 6),
              AlertsSheetInfoRow(
                icon: Icons.schedule_rounded,
                label: 'Valid until',
                value: alert.validUntil!,
              ),
            ],
            const SizedBox(height: 11),
            const EcSoftDivider(),
            const SizedBox(height: 9),
            Text('WHAT TO DO', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
            const SizedBox(height: 5),
            for (final step in const [
              'Check the original source when possible.',
              'Avoid the area if you can. Do not move barricades.',
              'Help neighbors who may need assistance.',
              'Call 911 if anyone is in immediate danger.',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: const BoxDecoration(
                        color: EcColors.emerald500,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        step,
                        style: EcTheme.tiny.copyWith(fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: EcSheenButton(
                    label: alert.saved ? 'Saved' : 'Save',
                    icon: alert.saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    tone: EcButtonTone.ghost,
                    height: 42,
                    onPressed: () {
                      onSave();
                      Navigator.pop(sheetContext);
                    },
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: EcSheenButton(
                    label: 'Share',
                    icon: Icons.ios_share_rounded,
                    height: 42,
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      onShare();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 40,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

class AlertsSheetTag extends StatelessWidget {
  const AlertsSheetTag({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: EcColors.muted),
          const SizedBox(width: 3),
          Text(
            label,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class AlertsSheetInfoRow extends StatelessWidget {
  const AlertsSheetInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: EcColors.mutedSoft),
        const SizedBox(width: 5),
        SizedBox(
          width: 62,
          child: Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        ),
        Expanded(
          child: Text(
            value,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              color: EcColors.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Alert filters
// ---------------------------------------------------------------------------

class AlertFilterDraft {
  AlertFilterDraft({
    this.levels = const {},
    this.sources = const {},
    this.officialOnly = false,
    this.savedOnly = false,
    this.unreadOnly = false,
  });

  final Set<AlertLevel> levels;
  final Set<AlertSource> sources;
  final bool officialOnly;
  final bool savedOnly;
  final bool unreadOnly;

  int get activeCount =>
      levels.length +
      sources.length +
      (officialOnly ? 1 : 0) +
      (savedOnly ? 1 : 0) +
      (unreadOnly ? 1 : 0);

  AlertFilterDraft copyWith({
    Set<AlertLevel>? levels,
    Set<AlertSource>? sources,
    bool? officialOnly,
    bool? savedOnly,
    bool? unreadOnly,
  }) {
    return AlertFilterDraft(
      levels: levels ?? this.levels,
      sources: sources ?? this.sources,
      officialOnly: officialOnly ?? this.officialOnly,
      savedOnly: savedOnly ?? this.savedOnly,
      unreadOnly: unreadOnly ?? this.unreadOnly,
    );
  }
}

Future<AlertFilterDraft?> showAlertFilterSheet(
  BuildContext context, {
  required AlertFilterDraft draft,
}) {
  return showModalBottomSheet<AlertFilterDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AlertFilterSheet(initial: draft),
  );
}

class _AlertFilterSheet extends StatefulWidget {
  const _AlertFilterSheet({required this.initial});

  final AlertFilterDraft initial;

  @override
  State<_AlertFilterSheet> createState() => _AlertFilterSheetState();
}

class _AlertFilterSheetState extends State<_AlertFilterSheet> {
  late AlertFilterDraft _draft = widget.initial;

  void _toggleLevel(AlertLevel level) {
    final levels = Set<AlertLevel>.of(_draft.levels);
    if (!levels.remove(level)) levels.add(level);
    setState(() => _draft = _draft.copyWith(levels: levels));
  }

  void _toggleSource(AlertSource source) {
    final sources = Set<AlertSource>.of(_draft.sources);
    if (!sources.remove(source)) sources.add(source);
    setState(() => _draft = _draft.copyWith(sources: sources));
  }

  @override
  Widget build(BuildContext context) {
    return AlertsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AlertsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              const EcIconTile(
                icon: Icons.tune_rounded,
                color: EcColors.emerald700,
                soft: EcColors.mint,
                size: 38,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter alerts', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Narrow the sample feed. Nothing is uploaded.',
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 4),
              children: [
                Text('LEVEL', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final level in AlertLevel.values)
                      AlertFilterChip(
                        label: level.short,
                        selected: _draft.levels.contains(level),
                        color: level.color,
                        soft: level.soft,
                        onTap: () => _toggleLevel(level),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('SOURCE', style: EcTheme.eyebrow.copyWith(fontSize: 10.5)),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final source in AlertSource.values)
                      AlertFilterChip(
                        label: source.short,
                        selected: _draft.sources.contains(source),
                        color: source.color,
                        soft: source.color.withValues(alpha: .10),
                        onTap: () => _toggleSource(source),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                AlertFilterSwitch(
                  title: 'Official sources only',
                  subtitle: 'Hide citizen reports',
                  value: _draft.officialOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(officialOnly: value),
                  ),
                ),
                AlertFilterSwitch(
                  title: 'Saved only',
                  subtitle: 'Alerts you kept',
                  value: _draft.savedOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(savedOnly: value),
                  ),
                ),
                AlertFilterSwitch(
                  title: 'Unread only',
                  subtitle: 'Still needs a look',
                  value: _draft.unreadOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(unreadOnly: value),
                  ),
                ),
                const SizedBox(height: 4),
                EcNotice(
                  message:
                      'Filters are demo-only and reset when the app restarts.',
                  icon: Icons.info_outline_rounded,
                  color: EcColors.emerald800,
                  soft: EcColors.mint,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: EcSheenButton(
                  label: 'Reset',
                  tone: EcButtonTone.ghost,
                  height: 44,
                  onPressed: () => setState(() => _draft = AlertFilterDraft()),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                flex: 2,
                child: EcSheenButton(
                  label: _draft.activeCount == 0
                      ? 'Show everything'
                      : 'Apply ${_draft.activeCount} filter${_draft.activeCount == 1 ? '' : 's'}',
                  icon: Icons.check_rounded,
                  height: 44,
                  onPressed: () => Navigator.pop(context, _draft),
                ),
              ),
            ],
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}

class AlertFilterChip extends StatelessWidget {
  const AlertFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? color : EcColors.border),
        ),
        child: Text(
          label,
          style: EcTheme.label.copyWith(
            fontSize: 10.5,
            color: selected ? Colors.white : EcColors.inkSoft,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class AlertFilterSwitch extends StatelessWidget {
  const AlertFilterSwitch({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 11)),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          Transform.scale(
            scale: .82,
            child: Switch(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notification settings
// ---------------------------------------------------------------------------

Future<void> showAlertNotificationSheet(
  BuildContext context, {
  required bool official,
  required bool nearby,
  required bool quiet,
  required bool critical,
  required bool sound,
  required ValueChanged<bool> onOfficial,
  required ValueChanged<bool> onNearby,
  required ValueChanged<bool> onQuiet,
  required ValueChanged<bool> onCritical,
  required ValueChanged<bool> onSound,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        void update(VoidCallback change) {
          setSheetState(change);
        }

        return AlertsSheetShell(
          maxHeightFactor: .9,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AlertsSheetGrip(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const EcLottie('halo', size: 46),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notification settings', style: EcTheme.h3),
                          const SizedBox(height: 2),
                          Text(
                            'Demo only. Nothing leaves this device.',
                            style: EcTheme.caption.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const AlertsNotificationPreview(),
                const SizedBox(height: 11),
                AlertsPreferencesPanel(
                  officialPush: official,
                  nearbyPush: nearby,
                  quietHours: quiet,
                  criticalAlways: critical,
                  sound: sound,
                  onOfficial: (value) {
                    onOfficial(value);
                    update(() {});
                  },
                  onNearby: (value) {
                    onNearby(value);
                    update(() {});
                  },
                  onQuiet: (value) {
                    onQuiet(value);
                    update(() {});
                  },
                  onCritical: (value) {
                    onCritical(value);
                    update(() {});
                  },
                  onSound: (value) {
                    onSound(value);
                    update(() {});
                  },
                  onMore: () => showQuietHoursSheet(sheetContext),
                ),
                const SizedBox(height: 9),
                EcNotice(
                  message: 'In a real deployment, critical warnings should also reach you by SMS or barangay megaphone.',
                  color: EcColors.amber800,
                  soft: EcColors.amberSoft,
                  icon: Icons.campaign_rounded,
                ),
                const SizedBox(height: 9),
                EcSheenButton(
                  label: 'Done',
                  height: 42,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
                SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> showQuietHoursSheet(BuildContext context) {
  String start = '10:00 PM';
  String end = '6:00 AM';
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => AlertsSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Text('Quiet hours', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'Critical alerts always arrive. Everything else waits.',
              style: EcTheme.caption,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AlertTimeBox(
                    label: 'Starts',
                    value: start,
                    onTap: () => setSheetState(() {
                      start = start == '10:00 PM' ? '9:00 PM' : '10:00 PM';
                    }),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: EcColors.mutedSoft,
                  ),
                ),
                Expanded(
                  child: AlertTimeBox(
                    label: 'Ends',
                    value: end,
                    onTap: () => setSheetState(() {
                      end = end == '6:00 AM' ? '7:00 AM' : '6:00 AM';
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const AlertsNotificationPreview(),
            const SizedBox(height: 10),
            EcSheenButton(
              label: 'Save quiet hours',
              height: 42,
              onPressed: () {
                Navigator.pop(sheetContext);
                ecSnack(context, 'Quiet hours saved for the demo.');
              },
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

class AlertTimeBox extends StatelessWidget {
  const AlertTimeBox({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: EcColors.surface2,
          borderRadius: BorderRadius.circular(EcRadius.md),
          border: Border.all(color: EcColors.hairline),
        ),
        child: Column(
          children: [
            Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
            const SizedBox(height: 3),
            Text(value, style: EcTheme.smallStrong.copyWith(fontSize: 13)),
            const SizedBox(height: 2),
            Text('tap to change', style: EcTheme.tiny.copyWith(fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sources, nearby, history, share, safety
// ---------------------------------------------------------------------------

Future<void> showAlertSourcesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Text('Alert sources', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'What this sample feed relays, and what it does not.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < AlertsSample.desks.length; i++)
              AlertsDeskRow(
                desk: AlertsSample.desks[i],
                last: i == AlertsSample.desks.length - 1,
              ),
            const SizedBox(height: 9),
            const EcNotice(
              title: 'Weather warnings are national',
              message:
                  'PAGASA and NDRRMC issue official warnings. The city desk relays them. '
                  'Always verify the original bulletin.',
              icon: Icons.public_rounded,
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
            const SizedBox(height: 10),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 42,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showNearbyAlertSheet(
  BuildContext context, {
  required NearbyAlert alert,
  required VoidCallback onReport,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                EcIconTile(
                  icon: alert.cluster.icon,
                  color: alert.cluster.color,
                  soft: alert.cluster.soft,
                  size: 42,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.title,
                        style: EcTheme.h3.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${alert.barangay} · ${alert.distance} · ${alert.time}',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                AlertsLevelPill(level: alert.level, fontSize: 10.5),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 120,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(EcRadius.md),
                border: Border.all(color: EcColors.border),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const CustomPaint(painter: AlertMapPainter()),
                  CustomPaint(
                    painter: AlertRadarPainter(
                      sweep: .3,
                      color: EcColors.emerald700,
                      points: [Offset(alert.x, alert.y)],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 120 * alert.y - 12,
                    child: Align(
                      alignment: Alignment(alert.x * 2 - 1, 0),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: alert.cluster.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          alert.cluster.icon,
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: AlertsSheetStat(
                    label: 'Reports',
                    value: '${alert.reports}',
                    icon: Icons.groups_rounded,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: AlertsSheetStat(
                    label: 'Status',
                    value: alert.status,
                    icon: Icons.sync_rounded,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: AlertsSheetStat(
                    label: 'Privacy',
                    value: 'Area only',
                    icon: Icons.visibility_off_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'This pin is an approximate merged area. It is not an exact address, '
              'and it does not show who reported it.',
              style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
            ),
            const SizedBox(height: 11),
            EcSheenButton(
              label: 'Report something nearby',
              icon: Icons.add_rounded,
              height: 44,
              onPressed: () {
                Navigator.pop(sheetContext);
                onReport();
              },
            ),
            const SizedBox(height: 6),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 40,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

class AlertsSheetStat extends StatelessWidget {
  const AlertsSheetStat({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Column(
        children: [
          Icon(icon, size: 12, color: EcColors.emerald600),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: EcColors.ink,
            ),
          ),
          Text(label, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}

Future<void> showAlertHistorySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AlertsSheetGrip(),
          const SizedBox(height: 12),
          Text('Alert history', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Sample notices from the last few days.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < AlertsSample.history.length; i++)
            AlertsHistoryRow(
              entry: AlertsSample.history[i],
              last: i == AlertsSample.history.length - 1,
            ),
          const SizedBox(height: 10),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 42,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<void> showAlertShareSheet(
  BuildContext context, {
  required AlertItem alert,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AlertsSheetGrip(),
          const SizedBox(height: 12),
          Text('Share advisory', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            alert.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 11),
          for (final option in const [
            ('Copy text', Icons.content_copy_rounded, EcColors.emerald700),
            ('SMS', Icons.sms_rounded, EcColors.amber800),
            ('Messenger', Icons.chat_bubble_rounded, EcColors.peace),
            ('Barangay group', Icons.groups_rounded, EcColors.violet),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: EcPressable(
                onTap: () {
                  Navigator.pop(sheetContext);
                  ecSnack(
                    context,
                    'Demo only — ${option.$1.toLowerCase()} would open here.',
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: EcColors.surface2,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: EcColors.hairline),
                  ),
                  child: Row(
                    children: [
                      Icon(option.$2, size: 16, color: option.$3),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          option.$1,
                          style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: EcColors.mutedSoft,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            'Demo only — no message is sent.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<void> showAlertSafetySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Row(
              children: [
                const EcLottie('shield', size: 50),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Safety in plain language', style: EcTheme.h3),
                      const SizedBox(height: 2),
                      Text(
                        'When an alert arrives, do these first.',
                        style: EcTheme.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            for (final item in const [
              (
                Icons.verified_rounded,
                'Verify the source',
                'Check the LGU, PAGASA or NDRRMC. Screenshots can be edited.',
                EcColors.emerald700,
                EcColors.mint,
              ),
              (
                Icons.night_shelter_rounded,
                'Know two exits',
                'Identify two safe routes before you need them.',
                EcColors.blue800,
                EcColors.blueSoft,
              ),
              (
                Icons.phone_in_talk_rounded,
                'Call 911 first',
                'EmergenC is a second line, never the first.',
                EcColors.sos,
                EcColors.sosSoft,
              ),
              (
                Icons.groups_rounded,
                'Check on neighbors',
                'Elders, children and persons with disabilities first.',
                EcColors.amber800,
                EcColors.amberSoft,
              ),
              (
                Icons.backpack_rounded,
                'Keep a go-bag',
                'Water, medicine, flashlight, documents, power bank.',
                EcColors.violet,
                EcColors.violetSoft,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcIconTile(
                      icon: item.$1,
                      color: item.$4,
                      soft: item.$5,
                      size: 30,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$2,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            item.$3,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 42,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAlertAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AlertsSheetGrip(),
            const SizedBox(height: 12),
            Text('About this feed', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              'What EmergenC does, and what it does not do.',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 11),
            const EcNotice(
              title: 'It relays. It does not issue warnings.',
              message:
                  'Official weather warnings come from PAGASA and NDRRMC. '
                  'The city desk relays them. EmergenC also carries citizen reports and LGU advisories.',
              icon: Icons.public_rounded,
              color: EcColors.blue800,
              soft: EcColors.blueSoft,
            ),
            const SizedBox(height: 9),
            for (final row in const [
              (
                'Sample feed',
                'Everything here is fictional. There is no live connection.',
                Icons.science_outlined,
                EcColors.amber800,
                EcColors.amberSoft,
              ),
              (
                'No silent tracking',
                'Nearby alerts use a rough area, not exact coordinates.',
                Icons.visibility_off_rounded,
                EcColors.emerald700,
                EcColors.mint,
              ),
              (
                '911 remains first',
                'In immediate danger, call 911 instead of waiting for an alert.',
                Icons.phone_in_talk_rounded,
                EcColors.sos,
                EcColors.sosSoft,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcIconTile(
                      icon: row.$3,
                      color: row.$4,
                      soft: row.$5,
                      size: 30,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.$1,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            row.$2,
                            style: EcTheme.tiny.copyWith(
                              fontSize: 10.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            EcSheenButton(
              label: 'Close',
              tone: EcButtonTone.ghost,
              height: 42,
              onPressed: () => Navigator.pop(sheetContext),
            ),
            SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAlertSourceDetailSheet(
  BuildContext context, {
  required AlertSourceDesk desk,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => AlertsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AlertsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              EcIconTile(
                icon: desk.source.icon,
                color: desk.source.color,
                soft: desk.source.color.withValues(alpha: .10),
                size: 40,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      desk.source.label,
                      style: EcTheme.h3.copyWith(fontSize: 15),
                    ),
                    Text(
                      desk.detail,
                      style: EcTheme.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              AlertsSheetTag(
                icon: desk.active
                    ? Icons.check_circle_rounded
                    : Icons.pause_circle_rounded,
                label: desk.active ? 'Active' : 'Paused',
              ),
            ],
          ),
          const SizedBox(height: 10),
          AlertsSheetInfoRow(
            icon: Icons.rss_feed_rounded,
            label: 'Cadence',
            value: desk.cadence,
          ),
          const SizedBox(height: 6),
          AlertsSheetInfoRow(
            icon: Icons.alt_route_rounded,
            label: 'Relay',
            value: desk.relay,
          ),
          const SizedBox(height: 9),
          Text(
            'This is a sample source card. In a real deployment, the LGU would '
            'publish contact details and a verification policy.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
          ),
          const SizedBox(height: 10),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 42,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 4 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}
