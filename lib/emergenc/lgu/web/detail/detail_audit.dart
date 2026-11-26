import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_kit.dart';
import 'detail_models.dart';
import 'detail_painters.dart';

// ---------------------------------------------------------------------------
// Audit trail
// ---------------------------------------------------------------------------

class DetailAuditPanel extends StatefulWidget {
  const DetailAuditPanel({
    super.key,
    required this.report,
    this.onExport,
    this.onVerify,
    this.onOpenEntry,
  });

  final EcReport report;
  final VoidCallback? onExport;
  final VoidCallback? onVerify;
  final ValueChanged<DetailAuditEntry>? onOpenEntry;

  @override
  State<DetailAuditPanel> createState() => _DetailAuditPanelState();
}

class _DetailAuditPanelState extends State<DetailAuditPanel> {
  String _filter = 'All';
  String? _expanded;
  bool _verified = false;

  @override
  Widget build(BuildContext context) {
    final entries = DetailSample.audit(widget.report);
    final filtered = switch (_filter) {
      'Access' =>
        entries.where((entry) => entry.kind == DetailAuditKind.access).toList(),
      'Actions' =>
        entries
            .where(
              (entry) =>
                  entry.kind == DetailAuditKind.action ||
                  entry.kind == DetailAuditKind.edit,
            )
            .toList(),
      'System' =>
        entries
            .where(
              (entry) =>
                  entry.kind == DetailAuditKind.system ||
                  entry.kind == DetailAuditKind.export,
            )
            .toList(),
      _ => entries,
    };

    return DetailPanel(
      icon: Icons.receipt_long_rounded,
      eyebrow: 'Audit',
      title: 'Audit trail',
      subtitle: 'Who opened, changed or exported this case.',
      accent: EcColors.violet,
      soft: EcColors.violetSoft,
      badge: const DetailChip(
        label: 'IMMUTABLE',
        color: EcColors.violet,
        soft: EcColors.violetSoft,
        icon: Icons.lock_rounded,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.download_rounded,
        tooltip: 'Export audit log',
        onPressed: widget.onExport,
      ),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      footer: _footer(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _integrityStrip(entries.length),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: DetailSegmented(
                  options: const ['All', 'Access', 'Actions', 'System'],
                  selected: _filter,
                  compact: true,
                  onChanged: (value) => setState(() => _filter = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < filtered.length; i++) ...[
            _AuditRow(
              entry: filtered[i],
              last: i == filtered.length - 1,
              expanded: _expanded == filtered[i].hash,
              onTap: () {
                setState(
                  () => _expanded = _expanded == filtered[i].hash
                      ? null
                      : filtered[i].hash,
                );
                widget.onOpenEntry?.call(filtered[i]);
              },
            ),
            if (i != filtered.length - 1) const SizedBox(height: 3),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.shield_rounded,
                size: 11,
                color: EcColors.violet,
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  'Audit records are read-only in this preview.',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 9,
                    height: 1.4,
                    color: EcColors.muted,
                  ),
                ),
              ),
              DetailTap(
                onTap: () {
                  setState(() => _verified = true);
                  widget.onVerify?.call();
                },
                child: Text(
                  _verified ? 'Verified' : 'Verify chain',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: EcColors.violet,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _integrityStrip(int count) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8F4FF), Color(0xFFF1EAFC)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.violetLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .75),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  size: 14,
                  color: EcColors.violet,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _verified
                          ? 'Chain verified · demo'
                          : 'Chain intact · sample',
                      style: EcTheme.smallStrong.copyWith(
                        fontSize: 10.5,
                        color: EcColors.violet,
                      ),
                    ),
                    Text(
                      '$count events · last check just now',
                      style: EcTheme.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
              DetailChip(
                label: 'SHA · DEMO',
                color: EcColors.violet,
                soft: Colors.white.withValues(alpha: .72),
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 17,
            child: CustomPaint(
              painter: const DetailHashPainter(
                seed: 17,
                color: EcColors.violet,
              ),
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
            label: 'Opening this case is also an audit event',
            fontSize: 9,
          ),
        ),
        DetailButton(
          label: 'Export log',
          icon: Icons.download_rounded,
          tone: DetailButtonTone.secondary,
          size: DetailButtonSize.small,
          onPressed: widget.onExport,
        ),
      ],
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({
    required this.entry,
    required this.last,
    required this.expanded,
    required this.onTap,
  });

  final DetailAuditEntry entry;
  final bool last;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DetailTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
        decoration: BoxDecoration(
          color: expanded ? EcColors.surface2 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: expanded ? EcColors.borderStrong : EcColors.hairline,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: entry.kind.soft,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    entry.kind.icon,
                    size: 12,
                    color: entry.kind.color,
                  ),
                ),
                if (!last)
                  Container(
                    width: 1,
                    height: expanded ? 34 : 13,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: EcColors.hairline,
                  ),
              ],
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.action,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EcTheme.smallStrong.copyWith(fontSize: 10),
                        ),
                      ),
                      DetailChip(
                        label: entry.kind.label.toUpperCase(),
                        color: entry.kind.color,
                        soft: entry.kind.soft,
                        fontSize: 9,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${entry.actor} · ${entry.role}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(
                      fontSize: 9,
                      color: EcColors.inkSoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    entry.detail,
                    maxLines: expanded ? 4 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.35),
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 7,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DetailMeta(
                        icon: Icons.schedule_rounded,
                        label:
                            '${detailClock(entry.at)} · ${detailAgo(entry.at)}',
                        fontSize: 9,
                      ),
                      DetailMeta(
                        icon: Icons.computer_rounded,
                        label: entry.ip,
                        fontSize: 9,
                      ),
                      Text(
                        entry.hash,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: EcColors.violet,
                          letterSpacing: .5,
                        ),
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 10,
                          color: EcColors.mutedSoft,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            'Immutable entry · sample hash · no export',
                            style: EcTheme.tiny.copyWith(fontSize: 9),
                          ),
                        ),
                        DetailChip(
                          label: 'COPY HASH',
                          color: EcColors.violet,
                          soft: EcColors.violetSoft,
                          fontSize: 9,
                          dense: true,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Demo disclosure
// ---------------------------------------------------------------------------

class DetailDemoDisclosure extends StatelessWidget {
  const DetailDemoDisclosure({
    super.key,
    this.onOpenDisclosure,
    this.onReportProblem,
  });

  final VoidCallback? onOpenDisclosure;
  final VoidCallback? onReportProblem;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF072A1A), Color(0xFF06351F), Color(0xFF0A4B30)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: DetailShadows.raised,
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: DetailHeroPatternPainter(opacity: .09),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: EcColors.lime.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: EcColors.lime.withValues(alpha: .22),
                        ),
                      ),
                      child: const Icon(
                        Icons.science_rounded,
                        size: 17,
                        color: EcColors.lime,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DEMO DISCLOSURE',
                            style: TextStyle(
                              fontFamily: EcTheme.buttonFamily,
                              fontSize: 9,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: EcColors.lime,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            'Sample case · design preview only',
                            style: TextStyle(
                              fontFamily: EcTheme.bodyFamily,
                              fontSize: 10,
                              height: 1.3,
                              color: EcColors.heroMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DetailChip(
                      label: '911 FIRST',
                      color: EcColors.emerald900,
                      soft: EcColors.lime,
                      icon: Icons.call_rounded,
                      fontSize: 9,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'This screen is a design preview. It does not call 911, dispatch a responder, send an SMS, or notify a real office. In an emergency, call 911 immediately.',
                  style: EcTheme.heroSub.copyWith(
                    fontSize: 11,
                    height: 1.55,
                    color: Colors.white.withValues(alpha: .78),
                  ),
                ),
                const SizedBox(height: 10),
                const _DisclosureLine(
                  icon: Icons.people_outline_rounded,
                  text:
                      'People, offices, phone numbers and timers are samples.',
                ),
                const _DisclosureLine(
                  icon: Icons.photo_library_outlined,
                  text: 'Media tiles and maps are placeholders, not resident photos.',
                ),
                const _DisclosureLine(
                  icon: Icons.bolt_rounded,
                  text: 'Acknowledgment, escalation and resolution actions are inert.',
                ),
                const _DisclosureLine(
                  icon: Icons.lock_outline_rounded,
                  text: 'Privacy behaviour is illustrative; it is not a legal control.',
                  last: true,
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    DetailButton(
                      label: 'Read disclosure',
                      icon: Icons.open_in_new_rounded,
                      tone: DetailButtonTone.secondary,
                      size: DetailButtonSize.small,
                      onPressed: onOpenDisclosure,
                    ),
                    DetailButton(
                      label: 'Report a problem',
                      icon: Icons.flag_outlined,
                      tone: DetailButtonTone.ghost,
                      size: DetailButtonSize.small,
                      onPressed: onReportProblem,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclosureLine extends StatelessWidget {
  const _DisclosureLine({
    required this.icon,
    required this.text,
    this.last = false,
  });

  final IconData icon;
  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: EcColors.lime),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: EcTheme.tiny.copyWith(
                fontSize: 9.5,
                height: 1.4,
                color: EcColors.heroMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
