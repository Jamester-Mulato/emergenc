import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import 'detail_kit.dart';
import 'detail_models.dart';

// ---------------------------------------------------------------------------
// Reporter + privacy panel
// ---------------------------------------------------------------------------

class DetailPrivacyPanel extends StatefulWidget {
  const DetailPrivacyPanel({
    super.key,
    required this.report,
    this.onUnlock,
    this.onCopyCaseId,
    this.onOpenAccessLog,
    this.onRequestRedaction,
  });

  final EcReport report;
  final VoidCallback? onUnlock;
  final VoidCallback? onCopyCaseId;
  final VoidCallback? onOpenAccessLog;
  final VoidCallback? onRequestRedaction;

  @override
  State<DetailPrivacyPanel> createState() => _DetailPrivacyPanelState();
}

class _DetailPrivacyPanelState extends State<DetailPrivacyPanel> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final restricted = report.cluster == EcCluster.welfare;
    return DetailPanel(
      icon: restricted ? Icons.lock_rounded : Icons.shield_rounded,
      eyebrow: 'Privacy',
      title: 'Reporter & privacy',
      subtitle: restricted
          ? 'Restricted identity and access scope.'
          : 'What the desk can see, and what stays hidden.',
      accent: restricted ? EcColors.violet : EcColors.emerald700,
      soft: restricted ? EcColors.violetSoft : EcColors.mint,
      badge: DetailChip(
        label: restricted ? 'RESTRICTED' : 'CONTROLLED',
        color: restricted ? EcColors.violet : EcColors.emerald700,
        soft: restricted ? EcColors.violetSoft : EcColors.mint,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.receipt_long_rounded,
        tooltip: 'Open access log',
        onPressed: widget.onOpenAccessLog,
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      footer: _footer(context, restricted),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _reporterCard(context, restricted),
          const SizedBox(height: 11),
          _consentGrid(report),
          const SizedBox(height: 12),
          Row(
            children: [
              const DetailMicroLabel('Privacy controls'),
              const Spacer(),
              DetailChip(
                label: '${DetailSample.privacyRows(report).length} checks',
                color: EcColors.muted,
                soft: EcColors.surface2,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 7),
          for (var i = 0; i < DetailSample.privacyRows(report).length; i++) ...[
            _privacyRow(DetailSample.privacyRows(report)[i]),
            if (i != DetailSample.privacyRows(report).length - 1)
              const SizedBox(height: 5),
          ],
          const SizedBox(height: 12),
          _accessScope(context, restricted),
          if (restricted) ...[
            const SizedBox(height: 10),
            DetailBanner(
              tone: DetailBannerTone.restricted,
              icon: Icons.gavel_rounded,
              title: 'Restricted case material',
              message: 'Identity, safe location and narrative are limited to CSWDO and PNP WCPD. Every open, note and export is audited.',
            ),
          ],
          const SizedBox(height: 10),
          _retentionNote(),
        ],
      ),
    );
  }

  Widget _reporterCard(BuildContext context, bool restricted) {
    final report = widget.report;
    final identity = report.anonymous
        ? 'Anonymous reporter'
        : (report.reporterName?.trim().isNotEmpty == true
              ? report.reporterName!
              : 'Reporter identity held');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7FCF9), Color(0xFFEDF8F1)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: EcColors.emerald100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DetailAvatar(
                label: report.anonymous
                    ? 'AN'
                    : detailInitials(report.reporterName ?? 'Reporter'),
                size: 40,
                color: restricted ? EcColors.violet : EcColors.emerald700,
                background: restricted
                    ? EcColors.violetSoft
                    : EcColors.emerald50,
                badge: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: restricted ? EcColors.violet : EcColors.emerald600,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    restricted
                        ? Icons.lock_rounded
                        : Icons.verified_user_rounded,
                    size: 7,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      identity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.smallStrong.copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      report.anonymous
                          ? 'No name, number or device shown to the desk'
                          : 'Visible only to authorized offices',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9.5, height: 1.35),
                    ),
                  ],
                ),
              ),
              DetailChip(
                label: report.channel.label.toUpperCase(),
                color: report.channel.color,
                soft: report.channel.color.withValues(alpha: .08),
                icon: report.channel.icon,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: EcColors.emerald100),
          const SizedBox(height: 9),
          _contactRow(context),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 11,
                color: EcColors.mutedSoft,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Received ${detailDateTime(report.sentAt)} · ${detailAgo(report.sentAt)}',
                  style: EcTheme.tiny.copyWith(fontSize: 9.5),
                ),
              ),
              DetailTap(
                onTap: widget.onCopyCaseId,
                child: Row(
                  children: [
                    const Icon(
                      Icons.copy_rounded,
                      size: 11,
                      color: EcColors.emerald700,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Copy case ID',
                      style: EcTheme.tiny.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: EcColors.emerald700,
                      ),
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

  Widget _contactRow(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          Icon(
            _unlocked
                ? Icons.phone_in_talk_rounded
                : Icons.phone_locked_rounded,
            size: 15,
            color: _unlocked ? EcColors.emerald700 : EcColors.muted,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DetailMicroLabel(
                  _unlocked ? 'Sample contact revealed' : 'Contact withheld',
                  fontSize: 9,
                  color: _unlocked ? EcColors.emerald700 : EcColors.muted2,
                ),
                const SizedBox(height: 1),
                Text(
                  _unlocked ? '+63 9•• ••• 0000 · sample' : '+63 9•• ••• ••••',
                  style: EcTheme.smallStrong.copyWith(
                    fontSize: 11,
                    letterSpacing: _unlocked ? 0 : 1.1,
                    color: _unlocked ? EcColors.ink : EcColors.muted,
                  ),
                ),
              ],
            ),
          ),
          DetailButton(
            label: _unlocked ? 'Hide' : 'Unlock',
            icon: _unlocked
                ? Icons.visibility_off_rounded
                : Icons.lock_open_rounded,
            tone: _unlocked
                ? DetailButtonTone.secondary
                : DetailButtonTone.soft,
            size: DetailButtonSize.small,
            onPressed: () {
              setState(() => _unlocked = !_unlocked);
              widget.onUnlock?.call();
            },
          ),
        ],
      ),
    );
  }

  Widget _consentGrid(EcReport report) {
    final items = <(IconData, String, String, Color, Color)>[
      (
        report.anonymous ? Icons.visibility_off_rounded : Icons.badge_rounded,
        'Identity',
        report.anonymous ? 'Anonymous' : 'Shared',
        report.anonymous ? EcColors.emerald700 : EcColors.amber800,
        report.anonymous ? EcColors.mint : EcColors.amberSoft,
      ),
      (
        Icons.public_off_rounded,
        'Public map',
        'Hidden',
        EcColors.emerald700,
        EcColors.mint,
      ),
      (
        Icons.photo_camera_back_rounded,
        'Media EXIF',
        'Stripped',
        EcColors.blue800,
        EcColors.blueSoft,
      ),
      (
        Icons.lock_clock_rounded,
        'Retention',
        '90 days',
        EcColors.violet,
        EcColors.violetSoft,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 6) / 2;
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
                  decoration: BoxDecoration(
                    color: item.$5,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: item.$4.withValues(alpha: .12)),
                  ),
                  child: Row(
                    children: [
                      Icon(item.$1, size: 12, color: item.$4),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$2.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: EcTheme.buttonFamily,
                                fontSize: 9,
                                height: 1.15,
                                letterSpacing: .45,
                                fontWeight: FontWeight.w700,
                                color: item.$4.withValues(alpha: .72),
                              ),
                            ),
                            Text(
                              item.$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EcTheme.tiny.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: item.$4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _privacyRow(DetailPrivacyRow row) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: row.tone.soft,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(row.icon, size: 12, color: row.tone.color),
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
                        row.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: EcColors.inkSoft,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    DetailChip(
                      label: row.value,
                      color: row.tone.color,
                      soft: row.tone.soft,
                      fontSize: 9,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  row.detail,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9,
                    height: 1.35,
                    color: EcColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _accessScope(BuildContext context, bool restricted) {
    final labels = restricted
        ? const ['JC', 'MP', 'RL']
        : const ['RS', 'JC', 'ML', 'AD'];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          DetailAvatarStack(labels: labels, size: 26, limit: 4),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restricted ? '3 authorized users' : '4 desks can open this',
                  style: EcTheme.smallStrong.copyWith(fontSize: 10.5),
                ),
                const SizedBox(height: 1),
                Text(
                  restricted
                      ? 'CSWDO supervisor, WCPD desk, auditor'
                      : 'Primary, support, backup and command',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9),
                ),
              ],
            ),
          ),
          DetailIconButton(
            icon: Icons.arrow_forward_rounded,
            size: 26,
            soft: Colors.white,
            border: EcColors.border,
            color: EcColors.emerald700,
            tooltip: 'View access log',
            onPressed: widget.onOpenAccessLog,
          ),
        ],
      ),
    );
  }

  Widget _retentionNote() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 12,
          color: EcColors.mutedSoft,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            'Privacy behaviour is sample data. In production, access, retention and redaction follow the city privacy policy and the Data Privacy Act.',
            style: EcTheme.tiny.copyWith(fontSize: 9, height: 1.45),
          ),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, bool restricted) {
    return Row(
      children: [
        const Expanded(
          child: DetailMeta(
            icon: Icons.visibility_rounded,
            label: 'Opening this record is logged',
            fontSize: 9,
          ),
        ),
        const SizedBox(width: 6),
        DetailButton(
          label: restricted ? 'Request redaction' : 'Privacy review',
          icon: restricted ? Icons.auto_fix_high_rounded : Icons.policy_rounded,
          tone: restricted
              ? DetailButtonTone.danger
              : DetailButtonTone.secondary,
          size: DetailButtonSize.small,
          onPressed: widget.onRequestRedaction,
        ),
      ],
    );
  }
}
