import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_lottie.dart';
import '../../widgets/ec_widgets.dart' show ecSnack;
import 'reports_models.dart';
import 'reports_samples.dart';
import 'reports_widgets.dart';

Future<ReportFilters?> showReportsFilterSheet(
  BuildContext context, {
  required ReportFilters filters,
}) {
  return showModalBottomSheet<ReportFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .86,
    ),
    builder: (context) => _ReportsFilterSheet(initial: filters),
  );
}

class _ReportsFilterSheet extends StatefulWidget {
  const _ReportsFilterSheet({required this.initial});

  final ReportFilters initial;

  @override
  State<_ReportsFilterSheet> createState() => _ReportsFilterSheetState();
}

class _ReportsFilterSheetState extends State<_ReportsFilterSheet> {
  late ReportFilters _draft = widget.initial;

  void _set(ReportFilters next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) {
    const statuses = <(String, IconData, ReportStatusFilter)>[
      ('All reports', Icons.apps_rounded, ReportStatusFilter.all),
      ('Active only', Icons.bolt_rounded, ReportStatusFilter.active),
      (
        'Waiting for acknowledgment',
        Icons.schedule_rounded,
        ReportStatusFilter.sent,
      ),
      (
        'Resolved',
        Icons.check_circle_outline_rounded,
        ReportStatusFilter.resolved,
      ),
      ('Sent by SMS', Icons.sms_rounded, ReportStatusFilter.sms),
    ];
    return ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              const EcIconTile(
                icon: Icons.tune_rounded,
                color: EcColors.emerald700,
                soft: EcColors.mint,
                size: 40,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter reports', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Filtering happens on this phone. Nothing is uploaded.',
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (_draft.activeCount > 0)
                ReportsMetaChip(
                  label: '${_draft.activeCount} active',
                  color: EcColors.emerald700,
                  soft: EcColors.mint,
                  fontSize: 10.5,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 4),
              children: [
                for (final option in statuses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: _FilterOption(
                      title: option.$1,
                      icon: option.$2,
                      selected: _draft.status == option.$3,
                      onTap: () => _set(_draft.copyWith(status: option.$3)),
                    ),
                  ),
                const SizedBox(height: 6),
                const ReportsDividerLabel(label: 'Severity', top: 2),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ReportsChoicePill(
                      label: 'Any',
                      selected: _draft.severity == null,
                      onTap: () => _set(_draft.copyWith(clearSeverity: true)),
                    ),
                    for (final severity in EcSeverity.values)
                      ReportsChoicePill(
                        label: severity.label,
                        selected: _draft.severity == severity,
                        color: severity.color,
                        soft: severity.soft,
                        onTap: () => _set(_draft.copyWith(severity: severity)),
                      ),
                  ],
                ),
                const ReportsDividerLabel(label: 'Cluster'),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ReportsChoicePill(
                      label: 'Any',
                      selected: _draft.cluster == null,
                      onTap: () => _set(_draft.copyWith(clearCluster: true)),
                    ),
                    for (final cluster in EcCluster.values)
                      ReportsChoicePill(
                        label: cluster.shortLabel,
                        selected: _draft.cluster == cluster,
                        color: cluster.color,
                        soft: cluster.soft,
                        onTap: () => _set(_draft.copyWith(cluster: cluster)),
                      ),
                  ],
                ),
                const ReportsDividerLabel(label: 'Only show'),
                _FilterToggle(
                  title: 'Reports that used a backup desk',
                  subtitle: 'Escalated cases only',
                  value: _draft.onlyEscalated,
                  onChanged: (v) => _set(_draft.copyWith(onlyEscalated: v)),
                ),
                _FilterToggle(
                  title: 'Reports with office updates',
                  subtitle: 'Any reply or demo update',
                  value: _draft.onlyWithUpdates,
                  onChanged: (v) => _set(_draft.copyWith(onlyWithUpdates: v)),
                ),
                const SizedBox(height: 4),
                EcNotice(
                  message: 'Demo filters never contact an office. They only narrow the local sample list.',
                  icon: Icons.lock_outline_rounded,
                  color: EcColors.emerald800,
                  soft: EcColors.mint,
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: EcSheenButton(
                  label: 'Reset',
                  tone: EcButtonTone.ghost,
                  height: 46,
                  onPressed: () => _set(_draft.cleared()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: EcSheenButton(
                  label: _draft.activeCount == 0
                      ? 'Show all reports'
                      : 'Apply ${_draft.activeCount} filter${_draft.activeCount == 1 ? '' : 's'}',
                  icon: Icons.check_rounded,
                  height: 46,
                  onPressed: () => Navigator.pop(context, _draft),
                ),
              ),
            ],
          ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}

class _FilterOption extends StatelessWidget {
  const _FilterOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : EcColors.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? EcColors.emerald500 : EcColors.hairline,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? EcColors.emerald700 : EcColors.muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.smallStrong.copyWith(
                  fontSize: 12.5,
                  color: selected ? EcColors.emerald900 : EcColors.inkSoft,
                ),
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 17,
              color: selected ? EcColors.emerald700 : EcColors.mutedSoft,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterToggle extends StatelessWidget {
  const _FilterToggle({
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
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                ),
                Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class ReportsChoicePill extends StatelessWidget {
  const ReportsChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color = EcColors.emerald700,
    this.soft = EcColors.mint,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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

// ---------------------------------------------------------------------------
// Sort
// ---------------------------------------------------------------------------

Future<ReportSort?> showReportsSortSheet(
  BuildContext context, {
  required ReportSort sort,
}) {
  return showModalBottomSheet<ReportSort>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Text('Sort reports', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text('Choose how the local list is ordered.', style: EcTheme.caption),
          const SizedBox(height: 10),
          for (final option in ReportSort.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: _FilterOption(
                title: option.label,
                icon: switch (option) {
                  ReportSort.newest => Icons.arrow_downward_rounded,
                  ReportSort.oldest => Icons.arrow_upward_rounded,
                  ReportSort.severity => Icons.priority_high_rounded,
                  ReportSort.office => Icons.account_balance_rounded,
                },
                selected: sort == option,
                onTap: () => Navigator.pop(context, option),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            'Severity order: Critical, Major, Minor.',
            style: EcTheme.tiny.copyWith(fontSize: 10.5),
          ),
          SizedBox(height: 8 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Export
// ---------------------------------------------------------------------------

Future<void> showReportsExportSheet(
  BuildContext context, {
  required int total,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              const EcLottie('flow', size: 48),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Export your record', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Demo only — a real build would create a local PDF.',
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ExportRow(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Report history PDF',
            subtitle: '$total records with statuses and offices',
            color: EcColors.sos,
            soft: EcColors.sosSoft,
            onTap: () {
              Navigator.pop(context);
              ecSnack(
                context,
                'Demo only — a real export would save a PDF on this phone.',
              );
            },
          ),
          const SizedBox(height: 6),
          _ExportRow(
            icon: Icons.table_chart_rounded,
            title: 'Spreadsheet summary',
            subtitle: 'One row per report, no personal notes',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            onTap: () {
              Navigator.pop(context);
              ecSnack(context, 'Demo only — no file is created.');
            },
          ),
          const SizedBox(height: 6),
          _ExportRow(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy check',
            subtitle: 'Names and exact coordinates are excluded',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            onTap: () {
              Navigator.pop(context);
              showReportPrivacySheet(context);
            },
          ),
          const SizedBox(height: 12),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 46,
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

class _ExportRow extends StatelessWidget {
  const _ExportRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: EcColors.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EcColors.hairline),
        ),
        child: Row(
          children: [
            EcIconTile(icon: icon, color: color, soft: soft, size: 34),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(height: 1),
                  Text(subtitle, style: EcTheme.tiny.copyWith(fontSize: 10.5)),
                ],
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
    );
  }
}

// ---------------------------------------------------------------------------
// Report actions
// ---------------------------------------------------------------------------

Future<void> showReportMenuSheet(
  BuildContext context, {
  required EcReport report,
  required VoidCallback onTrack,
  required VoidCallback onUpdate,
  VoidCallback? onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              EcIconTile(
                icon: report.cluster.icon,
                color: report.cluster.color,
                soft: report.cluster.soft,
                size: 42,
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
                      style: EcTheme.h3.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${report.id} · ${report.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              EcStatusPill(report.status, fontSize: 10.5),
            ],
          ),
          const SizedBox(height: 12),
          _ActionRow(
            icon: Icons.near_me_rounded,
            title: report.status == EcReportStatus.resolved
                ? 'View the full record'
                : 'Track this report',
            subtitle: 'Timeline, offices and updates',
            color: EcColors.emerald700,
            soft: EcColors.mint,
            onTap: () {
              Navigator.pop(sheetContext);
              onTrack();
            },
          ),
          _ActionRow(
            icon: Icons.add_comment_rounded,
            title: 'Add an update',
            subtitle: 'Keep the same case number',
            color: EcColors.blue800,
            soft: EcColors.blueSoft,
            onTap: () {
              Navigator.pop(sheetContext);
              onUpdate();
            },
          ),
          _ActionRow(
            icon: Icons.content_copy_rounded,
            title: 'Copy case number',
            subtitle: report.id,
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            onTap: () {
              Navigator.pop(sheetContext);
              ecSnack(context, 'Demo only — ${report.id} would be copied.');
            },
          ),
          if (onDelete != null)
            _ActionRow(
              icon: Icons.delete_outline_rounded,
              title: 'Remove from this phone',
              subtitle: 'Does not cancel a real case',
              color: EcColors.sos,
              soft: EcColors.sosSoft,
              onTap: () {
                Navigator.pop(sheetContext);
                onDelete();
              },
            ),
          const SizedBox(height: 6),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 44,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            EcIconTile(icon: icon, color: color, soft: soft, size: 34),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: EcTheme.smallStrong.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 17,
              color: EcColors.mutedSoft,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Update
// ---------------------------------------------------------------------------

Future<String?> showReportUpdateSheet(
  BuildContext context, {
  required EcReport report,
}) {
  final controller = TextEditingController();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: ReportsSheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReportsSheetGrip(),
            const SizedBox(height: 12),
            Text('Add an update', style: EcTheme.h3),
            const SizedBox(height: 3),
            Text(
              '${report.id} · ${report.type}',
              style: EcTheme.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 4,
              minLines: 3,
              maxLength: 280,
              style: EcTheme.body.copyWith(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'What changed? Keep it short and factual.',
                counterStyle: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 10.5,
                  color: EcColors.mutedSoft,
                ),
              ),
            ),
            const SizedBox(height: 4),
            EcNotice(
              message: 'This update stays on this phone in the demo. A real build would send it to the assigned desk.',
              icon: Icons.info_outline_rounded,
              color: EcColors.emerald800,
              soft: EcColors.mint,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: EcSheenButton(
                    label: 'Cancel',
                    tone: EcButtonTone.ghost,
                    height: 44,
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: EcSheenButton(
                    label: 'Save update',
                    icon: Icons.send_rounded,
                    height: 44,
                    onPressed: () {
                      final text = controller.text.trim();
                      Navigator.pop(sheetContext, text.isEmpty ? null : text);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Archive + saved views
// ---------------------------------------------------------------------------

Future<void> showReportsArchiveSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              const EcLottie('flow', size: 48),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monthly archive', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Sample history. Nothing is stored in the cloud.',
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final month in ReportsSample.monthArchive)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: EcColors.surface2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EcColors.hairline),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: EcColors.mint,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(
                        child: Text(
                          month.month.substring(0, 3).toUpperCase(),
                          style: EcTheme.tiny.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: EcColors.emerald700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            month.month,
                            style: EcTheme.smallStrong.copyWith(fontSize: 12),
                          ),
                          Text(
                            '${month.total} reports · ${month.resolved} resolved · ${month.active} active',
                            style: EcTheme.tiny.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    ReportsScoreBadge(
                      label: 'closed',
                      value: month.total == 0
                          ? '—'
                          : '${((month.resolved / month.total) * 100).round()}%',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 44,
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<void> showSavedViewsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Text('Saved views', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Demo views. Real saved filters would follow your account.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final view in ReportsSample.savedViews)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _ActionRow(
                icon: Icons.bookmark_rounded,
                title: view.name,
                subtitle: '${view.detail} · ${view.count} reports',
                color: EcColors.emerald700,
                soft: EcColors.mint,
                onTap: () => Navigator.pop(context),
              ),
            ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Privacy + office
// ---------------------------------------------------------------------------

Future<void> showReportPrivacySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Row(
            children: [
              const EcLottie('shield', size: 52),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('What this record holds', style: EcTheme.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Plain language, no fine print.',
                      style: EcTheme.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final check in ReportsSample.integrityChecks)
            ReportsIntegrityRow(check: check),
          const SizedBox(height: 4),
          const EcNotice(
            title: 'Welfare cases are restricted',
            message:
                'Welfare and protection reports route to CSWDO and the PNP Women & Children Desk. '
                'Details stay limited to those desks.',
            icon: Icons.lock_rounded,
            color: EcColors.emerald800,
            soft: EcColors.mint,
          ),
          const SizedBox(height: 12),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 44,
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

Future<void> showOfficeLoadSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ReportsSheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReportsSheetGrip(),
          const SizedBox(height: 12),
          Text('Sample office load', style: EcTheme.h3),
          const SizedBox(height: 3),
          Text(
            'Illustrative only. No live queue data is shown.',
            style: EcTheme.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < ReportsSample.officeLoads.length; i++)
            ReportsOfficeRow(
              office: ReportsSample.officeLoads[i],
              last: i == ReportsSample.officeLoads.length - 1,
            ),
          const SizedBox(height: 10),
          EcSheenButton(
            label: 'Close',
            tone: EcButtonTone.ghost,
            height: 44,
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(height: 6 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Shared sheet shell
// ---------------------------------------------------------------------------

class ReportsSheetShell extends StatelessWidget {
  const ReportsSheetShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class ReportsSheetGrip extends StatelessWidget {
  const ReportsSheetGrip({super.key});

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
