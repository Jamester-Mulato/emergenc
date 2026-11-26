import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';

// ---------------------------------------------------------------------------
// Timeline
// ---------------------------------------------------------------------------

enum DetailEventState { done, current, pending, alert, missed }

extension DetailEventStateX on DetailEventState {
  String get label => switch (this) {
    DetailEventState.done => 'Completed',
    DetailEventState.current => 'In progress',
    DetailEventState.pending => 'Expected',
    DetailEventState.alert => 'Attention',
    DetailEventState.missed => 'Missed',
  };

  Color get color => switch (this) {
    DetailEventState.done => EcColors.emerald700,
    DetailEventState.current => EcColors.blue,
    DetailEventState.pending => EcColors.mutedSoft,
    DetailEventState.alert => EcColors.amber800,
    DetailEventState.missed => EcColors.red700,
  };

  Color get soft => switch (this) {
    DetailEventState.done => EcColors.mint,
    DetailEventState.current => EcColors.blueSoft,
    DetailEventState.pending => EcColors.surface2,
    DetailEventState.alert => EcColors.amberSoft,
    DetailEventState.missed => EcColors.redSoft,
  };
}

enum DetailEventKind {
  report,
  triage,
  routing,
  acknowledgement,
  dispatch,
  arrival,
  update,
  note,
  escalation,
  privacy,
  resolution,
  system,
}

extension DetailEventKindX on DetailEventKind {
  String get label => switch (this) {
    DetailEventKind.report => 'Report',
    DetailEventKind.triage => 'Triage',
    DetailEventKind.routing => 'Routing',
    DetailEventKind.acknowledgement => 'Acknowledgment',
    DetailEventKind.dispatch => 'Dispatch',
    DetailEventKind.arrival => 'Arrival',
    DetailEventKind.update => 'Update',
    DetailEventKind.note => 'Note',
    DetailEventKind.escalation => 'Escalation',
    DetailEventKind.privacy => 'Privacy',
    DetailEventKind.resolution => 'Resolution',
    DetailEventKind.system => 'System',
  };

  IconData get icon => switch (this) {
    DetailEventKind.report => Icons.send_rounded,
    DetailEventKind.triage => Icons.tune_rounded,
    DetailEventKind.routing => Icons.alt_route_rounded,
    DetailEventKind.acknowledgement => Icons.mark_email_read_rounded,
    DetailEventKind.dispatch => Icons.local_shipping_rounded,
    DetailEventKind.arrival => Icons.pin_drop_rounded,
    DetailEventKind.update => Icons.forum_rounded,
    DetailEventKind.note => Icons.edit_note_rounded,
    DetailEventKind.escalation => Icons.sync_problem_rounded,
    DetailEventKind.privacy => Icons.lock_outline_rounded,
    DetailEventKind.resolution => Icons.check_circle_rounded,
    DetailEventKind.system => Icons.memory_rounded,
  };

  Color get color => switch (this) {
    DetailEventKind.report => EcColors.emerald700,
    DetailEventKind.triage => EcColors.violet,
    DetailEventKind.routing => EcColors.emerald700,
    DetailEventKind.acknowledgement => EcColors.blue800,
    DetailEventKind.dispatch => EcColors.blue800,
    DetailEventKind.arrival => EcColors.med,
    DetailEventKind.update => EcColors.inkSoft,
    DetailEventKind.note => EcColors.road,
    DetailEventKind.escalation => EcColors.red700,
    DetailEventKind.privacy => EcColors.violet,
    DetailEventKind.resolution => EcColors.emerald700,
    DetailEventKind.system => EcColors.muted,
  };

  Color get soft => switch (this) {
    DetailEventKind.report => EcColors.mint,
    DetailEventKind.triage => EcColors.violetSoft,
    DetailEventKind.routing => EcColors.mint,
    DetailEventKind.acknowledgement => EcColors.blueSoft,
    DetailEventKind.dispatch => EcColors.blueSoft,
    DetailEventKind.arrival => EcColors.medSoft,
    DetailEventKind.update => EcColors.surface2,
    DetailEventKind.note => EcColors.roadSoft,
    DetailEventKind.escalation => EcColors.redSoft,
    DetailEventKind.privacy => EcColors.violetSoft,
    DetailEventKind.resolution => EcColors.emerald100,
    DetailEventKind.system => EcColors.surface2,
  };
}

class DetailEvent {
  const DetailEvent({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.actor,
    required this.kind,
    this.state = DetailEventState.done,
    this.demo = false,
    this.meta = '',
    this.mediaCount = 0,
    this.pinned = false,
  });

  final String id;
  final DateTime at;
  final String title;
  final String body;
  final String actor;
  final DetailEventKind kind;
  final DetailEventState state;
  final bool demo;
  final String meta;
  final int mediaCount;
  final bool pinned;
}

// ---------------------------------------------------------------------------
// Routing
// ---------------------------------------------------------------------------

enum DetailOfficeRole { primary, support, backup, command }

extension DetailOfficeRoleX on DetailOfficeRole {
  String get label => switch (this) {
    DetailOfficeRole.primary => 'Primary',
    DetailOfficeRole.support => 'Support',
    DetailOfficeRole.backup => 'Backup',
    DetailOfficeRole.command => 'Command',
  };

  String get sentence => switch (this) {
    DetailOfficeRole.primary => 'Owns the case and writes the final status.',
    DetailOfficeRole.support =>
      'Copied for coordination. Cannot close the case.',
    DetailOfficeRole.backup =>
      'Takes over only if the acknowledgment window is missed.',
    DetailOfficeRole.command =>
      'Monitors the incident and can escalate across offices.',
  };

  Color get color => switch (this) {
    DetailOfficeRole.primary => EcColors.emerald700,
    DetailOfficeRole.support => EcColors.blue800,
    DetailOfficeRole.backup => EcColors.amber800,
    DetailOfficeRole.command => EcColors.violet,
  };

  Color get soft => switch (this) {
    DetailOfficeRole.primary => EcColors.mint,
    DetailOfficeRole.support => EcColors.blueSoft,
    DetailOfficeRole.backup => EcColors.amberSoft,
    DetailOfficeRole.command => EcColors.violetSoft,
  };

  IconData get icon => switch (this) {
    DetailOfficeRole.primary => Icons.account_balance_rounded,
    DetailOfficeRole.support => Icons.groups_rounded,
    DetailOfficeRole.backup => Icons.sync_rounded,
    DetailOfficeRole.command => Icons.radar_rounded,
  };
}

enum DetailOfficeState { acknowledged, notified, waiting, standby, missed }

extension DetailOfficeStateX on DetailOfficeState {
  String get label => switch (this) {
    DetailOfficeState.acknowledged => 'Acknowledged',
    DetailOfficeState.notified => 'Notified',
    DetailOfficeState.waiting => 'Waiting',
    DetailOfficeState.standby => 'Standby',
    DetailOfficeState.missed => 'Missed',
  };

  Color get color => switch (this) {
    DetailOfficeState.acknowledged => EcColors.emerald700,
    DetailOfficeState.notified => EcColors.blue800,
    DetailOfficeState.waiting => EcColors.amber800,
    DetailOfficeState.standby => EcColors.muted,
    DetailOfficeState.missed => EcColors.red700,
  };

  Color get soft => switch (this) {
    DetailOfficeState.acknowledged => EcColors.mint,
    DetailOfficeState.notified => EcColors.blueSoft,
    DetailOfficeState.waiting => EcColors.amberSoft,
    DetailOfficeState.standby => EcColors.surface2,
    DetailOfficeState.missed => EcColors.redSoft,
  };

  IconData get icon => switch (this) {
    DetailOfficeState.acknowledged => Icons.check_circle_rounded,
    DetailOfficeState.notified => Icons.mark_email_read_rounded,
    DetailOfficeState.waiting => Icons.schedule_rounded,
    DetailOfficeState.standby => Icons.pause_circle_filled_rounded,
    DetailOfficeState.missed => Icons.error_rounded,
  };
}

class DetailOffice {
  const DetailOffice({
    required this.name,
    required this.role,
    required this.desk,
    required this.state,
    this.ackIn = '',
    this.phone = '[set by LGU]',
    this.coverage = '24/7 duty desk',
    this.note = '',
    this.lead = '',
  });

  final String name;
  final DetailOfficeRole role;
  final String desk;
  final DetailOfficeState state;
  final String ackIn;
  final String phone;
  final String coverage;
  final String note;
  final String lead;
}

// ---------------------------------------------------------------------------
// Risk, duplicates, audit
// ---------------------------------------------------------------------------

enum DetailRiskLevel { watch, elevated, urgent }

extension DetailRiskLevelX on DetailRiskLevel {
  String get label => switch (this) {
    DetailRiskLevel.watch => 'Watch',
    DetailRiskLevel.elevated => 'Elevated',
    DetailRiskLevel.urgent => 'Urgent',
  };

  Color get color => switch (this) {
    DetailRiskLevel.watch => EcColors.blue800,
    DetailRiskLevel.elevated => EcColors.amber800,
    DetailRiskLevel.urgent => EcColors.red700,
  };

  Color get soft => switch (this) {
    DetailRiskLevel.watch => EcColors.blueSoft,
    DetailRiskLevel.elevated => EcColors.amberSoft,
    DetailRiskLevel.urgent => EcColors.redSoft,
  };
}

class DetailRiskFlag {
  const DetailRiskFlag({
    required this.id,
    required this.title,
    required this.detail,
    required this.level,
    required this.icon,
    required this.source,
    this.open = true,
  });

  final String id;
  final String title;
  final String detail;
  final DetailRiskLevel level;
  final IconData icon;
  final String source;
  final bool open;
}

enum DetailDuplicateState { candidate, linked, dismissed }

extension DetailDuplicateStateX on DetailDuplicateState {
  String get label => switch (this) {
    DetailDuplicateState.candidate => 'Possible duplicate',
    DetailDuplicateState.linked => 'Linked case',
    DetailDuplicateState.dismissed => 'Dismissed',
  };

  Color get color => switch (this) {
    DetailDuplicateState.candidate => EcColors.amber800,
    DetailDuplicateState.linked => EcColors.blue800,
    DetailDuplicateState.dismissed => EcColors.muted,
  };

  Color get soft => switch (this) {
    DetailDuplicateState.candidate => EcColors.amberSoft,
    DetailDuplicateState.linked => EcColors.blueSoft,
    DetailDuplicateState.dismissed => EcColors.surface2,
  };
}

class DetailDuplicate {
  const DetailDuplicate({
    required this.id,
    required this.type,
    required this.place,
    required this.age,
    required this.confidence,
    required this.state,
    required this.reason,
    this.distance = '',
    this.offices = 0,
  });

  final String id;
  final String type;
  final String place;
  final String age;
  final double confidence;
  final DetailDuplicateState state;
  final String reason;
  final String distance;
  final int offices;
}

enum DetailAuditKind { access, action, edit, system, export }

extension DetailAuditKindX on DetailAuditKind {
  String get label => switch (this) {
    DetailAuditKind.access => 'Access',
    DetailAuditKind.action => 'Action',
    DetailAuditKind.edit => 'Edit',
    DetailAuditKind.system => 'System',
    DetailAuditKind.export => 'Export',
  };

  Color get color => switch (this) {
    DetailAuditKind.access => EcColors.violet,
    DetailAuditKind.action => EcColors.emerald700,
    DetailAuditKind.edit => EcColors.road,
    DetailAuditKind.system => EcColors.muted,
    DetailAuditKind.export => EcColors.blue800,
  };

  Color get soft => switch (this) {
    DetailAuditKind.access => EcColors.violetSoft,
    DetailAuditKind.action => EcColors.mint,
    DetailAuditKind.edit => EcColors.roadSoft,
    DetailAuditKind.system => EcColors.surface2,
    DetailAuditKind.export => EcColors.blueSoft,
  };

  IconData get icon => switch (this) {
    DetailAuditKind.access => Icons.visibility_rounded,
    DetailAuditKind.action => Icons.bolt_rounded,
    DetailAuditKind.edit => Icons.edit_rounded,
    DetailAuditKind.system => Icons.memory_rounded,
    DetailAuditKind.export => Icons.download_rounded,
  };
}

class DetailAuditEntry {
  const DetailAuditEntry({
    required this.at,
    required this.actor,
    required this.role,
    required this.action,
    required this.detail,
    required this.kind,
    required this.hash,
    this.ip = '10.0.â€¢.â€¢',
  });

  final DateTime at;
  final String actor;
  final String role;
  final String action;
  final String detail;
  final DetailAuditKind kind;
  final String hash;
  final String ip;
}

// ---------------------------------------------------------------------------
// Notes
// ---------------------------------------------------------------------------

class DetailNote {
  const DetailNote({
    required this.id,
    required this.author,
    required this.role,
    required this.at,
    required this.text,
    this.pinned = false,
    this.restricted = false,
    this.demo = false,
    this.mentions = const [],
    this.attachments = 0,
  });

  final String id;
  final String author;
  final String role;
  final DateTime at;
  final String text;
  final bool pinned;
  final bool restricted;
  final bool demo;
  final List<String> mentions;
  final int attachments;

  DetailNote copyWith({bool? pinned, bool? restricted}) {
    return DetailNote(
      id: id,
      author: author,
      role: role,
      at: at,
      text: text,
      pinned: pinned ?? this.pinned,
      restricted: restricted ?? this.restricted,
      demo: demo,
      mentions: mentions,
      attachments: attachments,
    );
  }
}

// ---------------------------------------------------------------------------
// Evidence
// ---------------------------------------------------------------------------

enum DetailEvidenceKind { photo, video, voice, note, location, transcript }

extension DetailEvidenceKindX on DetailEvidenceKind {
  String get label => switch (this) {
    DetailEvidenceKind.photo => 'Photo',
    DetailEvidenceKind.video => 'Video',
    DetailEvidenceKind.voice => 'Voice note',
    DetailEvidenceKind.note => 'Written note',
    DetailEvidenceKind.location => 'Location',
    DetailEvidenceKind.transcript => 'Text intake',
  };

  IconData get icon => switch (this) {
    DetailEvidenceKind.photo => Icons.photo_camera_rounded,
    DetailEvidenceKind.video => Icons.videocam_rounded,
    DetailEvidenceKind.voice => Icons.graphic_eq_rounded,
    DetailEvidenceKind.note => Icons.notes_rounded,
    DetailEvidenceKind.location => Icons.pin_drop_rounded,
    DetailEvidenceKind.transcript => Icons.sms_rounded,
  };

  Color get color => switch (this) {
    DetailEvidenceKind.photo => EcColors.road,
    DetailEvidenceKind.video => EcColors.violet,
    DetailEvidenceKind.voice => EcColors.blue800,
    DetailEvidenceKind.note => EcColors.emerald700,
    DetailEvidenceKind.location => EcColors.med,
    DetailEvidenceKind.transcript => EcColors.amber800,
  };

  Color get soft => switch (this) {
    DetailEvidenceKind.photo => EcColors.roadSoft,
    DetailEvidenceKind.video => EcColors.violetSoft,
    DetailEvidenceKind.voice => EcColors.blueSoft,
    DetailEvidenceKind.note => EcColors.mint,
    DetailEvidenceKind.location => EcColors.medSoft,
    DetailEvidenceKind.transcript => EcColors.amberSoft,
  };
}

class DetailEvidenceItem {
  const DetailEvidenceItem({
    required this.id,
    required this.title,
    required this.caption,
    required this.kind,
    required this.detail,
    required this.size,
    this.available = true,
    this.restricted = false,
    this.duration = '',
    this.colors = const [Color(0xFF6B5A50), Color(0xFF2F2520)],
    this.meta = '',
  });

  final String id;
  final String title;
  final String caption;
  final DetailEvidenceKind kind;
  final String detail;
  final String size;
  final bool available;
  final bool restricted;
  final String duration;
  final List<Color> colors;
  final String meta;
}

// ---------------------------------------------------------------------------
// Privacy and checklist
// ---------------------------------------------------------------------------

enum DetailPrivacyTone { good, neutral, warn, restricted }

extension DetailPrivacyToneX on DetailPrivacyTone {
  Color get color => switch (this) {
    DetailPrivacyTone.good => EcColors.emerald700,
    DetailPrivacyTone.neutral => EcColors.inkSoft,
    DetailPrivacyTone.warn => EcColors.amber800,
    DetailPrivacyTone.restricted => EcColors.violet,
  };

  Color get soft => switch (this) {
    DetailPrivacyTone.good => EcColors.mint,
    DetailPrivacyTone.neutral => EcColors.surface2,
    DetailPrivacyTone.warn => EcColors.amberSoft,
    DetailPrivacyTone.restricted => EcColors.violetSoft,
  };
}

class DetailPrivacyRow {
  const DetailPrivacyRow({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    this.tone = DetailPrivacyTone.neutral,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final DetailPrivacyTone tone;
}

class DetailChecklistItem {
  const DetailChecklistItem({
    required this.id,
    required this.label,
    required this.detail,
    this.required = true,
    this.preDone = false,
  });

  final String id;
  final String label;
  final String detail;
  final bool required;
  final bool preDone;
}

class DetailMetric {
  const DetailMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
    this.caption = '',
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
  final String caption;
}

// ---------------------------------------------------------------------------
// Formatters
// ---------------------------------------------------------------------------

String detailClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String detailDay(DateTime time) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[time.month - 1]} ${time.day}';
}

String detailDateTime(DateTime time) =>
    '${detailDay(time)} Â· ${detailClock(time)}';

String detailAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 45) return 'just now';
  if (diff.inMinutes < 1) return '${diff.inSeconds}s ago';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'yesterday';
  return '${diff.inDays}d ago';
}

String detailElapsed(DateTime since) {
  final diff = DateTime.now().difference(since);
  final hours = diff.inHours;
  final minutes = diff.inMinutes % 60;
  final seconds = diff.inSeconds % 60;
  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

String detailDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${rest.toString().padLeft(2, '0')}';
}

String detailInitials(String name) {
  final parts = name
      .replaceAll(RegExp(r'[^A-Za-z ]'), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'LG';
  if (parts.length == 1) {
    return parts.first
        .substring(0, parts.first.length >= 2 ? 2 : 1)
        .toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

String detailPercent(double value) => '${(value * 100).round()}%';

String detailCaseCode(String id) {
  final clean = id.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  if (clean.length <= 3) return clean;
  return '${clean.substring(clean.length - 4)}-${clean.substring(0, 2)}';
}

// ---------------------------------------------------------------------------
// Sample data
// ---------------------------------------------------------------------------

class DetailSample {
  DetailSample._();

  static String summary(EcReport report) {
    final note = report.note.trim();
    if (note.isNotEmpty) return note;
    return 'No reporter note was attached. The case was opened from the '
        '${report.channel.label} channel with the details below.';
  }

  static String routingRule(EcReport report) {
    return '${report.type} reports are routed to ${report.primary} as primary, '
        'with ${report.cluster.supportOffices.take(2).join(' and ')} copied for '
        'coordination. ${report.backup} is the named backup.';
  }

  static String ackTargetLabel(EcReport report) {
    return switch (report.severity) {
      EcSeverity.critical => '02:00',
      EcSeverity.major => '03:00',
      EcSeverity.minor => '05:00',
    };
  }

  static int ackTargetSeconds(EcReport report) {
    return switch (report.severity) {
      EcSeverity.critical => 120,
      EcSeverity.major => 180,
      EcSeverity.minor => 300,
    };
  }

  static DateTime ackDue(EcReport report) {
    return report.sentAt.add(Duration(seconds: ackTargetSeconds(report)));
  }

  static int ackRemaining(EcReport report) {
    return ackDue(report).difference(DateTime.now()).inSeconds;
  }

  static double ackProgress(EcReport report) {
    final total = ackTargetSeconds(report);
    final elapsed = DateTime.now().difference(report.sentAt).inSeconds;
    if (total <= 0) return 1;
    return (elapsed / total).clamp(0, 1);
  }

  static String ackWindowLabel(EcReport report) {
    if (report.acknowledged) {
      return 'Acknowledged - ${ackTargetLabel(report)} SLA met';
    }
    final remaining = ackRemaining(report);
    if (remaining < 0) return 'Overdue by ${detailDuration(remaining.abs())}';
    return '${detailDuration(remaining)} remaining';
  }

  static List<DetailMetric> heroMetrics(EcReport report) {
    return [
      DetailMetric(
        value: detailElapsed(report.sentAt),
        label: 'Case age',
        icon: Icons.timer_outlined,
        color: EcColors.blue800,
        soft: EcColors.blueSoft,
        caption: 'Live sample clock',
      ),
      DetailMetric(
        value: ackTargetLabel(report),
        label: 'Ack target',
        icon: Icons.mark_email_read_rounded,
        color: EcColors.emerald700,
        soft: EcColors.mint,
        caption: report.acknowledged ? 'Met Â· demo' : 'LGU-set window',
      ),
      DetailMetric(
        value:
            '${offices(report).where((o) => o.role != DetailOfficeRole.command).length}',
        label: 'Offices',
        icon: Icons.account_balance_rounded,
        color: EcColors.violet,
        soft: EcColors.violetSoft,
        caption: 'Plus command',
      ),
      DetailMetric(
        value: '${evidence(report).where((e) => e.available).length}',
        label: 'Evidence',
        icon: Icons.inventory_2_rounded,
        color: EcColors.road,
        soft: EcColors.roadSoft,
        caption: 'Sample items',
      ),
    ];
  }

  static List<DetailOffice> offices(EcReport report) {
    final acked =
        report.acknowledged ||
        report.status == EcReportStatus.inProgress ||
        report.status == EcReportStatus.resolved;
    final missed = report.status == EcReportStatus.escalated;
    final primaryState = missed
        ? DetailOfficeState.missed
        : acked
        ? DetailOfficeState.acknowledged
        : DetailOfficeState.waiting;
    final offices = <DetailOffice>[
      DetailOffice(
        name: report.primary,
        role: DetailOfficeRole.primary,
        desk: 'Duty officer Â· dispatch desk',
        state: primaryState,
        ackIn: report.acknowledged ? '00:42' : '',
        phone: '[set by LGU]',
        coverage: report.cluster == EcCluster.fire
            ? '24/7 Â· two shifts'
            : '24/7 duty desk',
        note: missed
            ? 'Acknowledgment window missed. Backup has taken over.'
            : report.acknowledged
            ? 'Acknowledged by the duty officer and handling the case.'
            : 'Waiting for the first acknowledgment from this desk.',
        lead: report.cluster == EcCluster.welfare
            ? 'Restricted desk lead'
            : 'Duty officer',
      ),
    ];

    final support = report.cluster.supportOffices;
    for (var i = 0; i < support.take(2).length; i++) {
      offices.add(
        DetailOffice(
          name: support[i],
          role: DetailOfficeRole.support,
          desk: i == 0 ? 'Coordination desk' : 'Field liaison',
          state: missed
              ? DetailOfficeState.notified
              : i == 0 && report.acknowledged
              ? DetailOfficeState.notified
              : DetailOfficeState.waiting,
          ackIn: i == 0 && report.acknowledged ? '01:18' : '',
          coverage: i == 0 ? 'On-call Â· sample' : 'Barangay duty',
          note: i == 0
              ? 'Copied on the report. Can add updates but cannot close it.'
              : 'Field liaison is copied for coordination only.',
          lead: 'Duty supervisor',
        ),
      );
    }

    offices.add(
      DetailOffice(
        name: report.backup,
        role: DetailOfficeRole.backup,
        desk: 'Backup desk',
        state: missed
            ? DetailOfficeState.acknowledged
            : DetailOfficeState.standby,
        ackIn: missed ? '02:07' : '',
        coverage: 'Standby Â· activates after SLA',
        phone: '[set by LGU]',
        note: missed ? 'Backup is now the handling office for this case.' : 'Activates automatically if the primary office misses its window.',
        lead: 'Backup supervisor',
      ),
    );

    if (report.severity == EcSeverity.critical ||
        report.cluster == EcCluster.disaster) {
      offices.add(
        const DetailOffice(
          name: 'CDRRMO Cabadbaran Â· EOC',
          role: DetailOfficeRole.command,
          desk: 'Emergency operations center',
          state: DetailOfficeState.notified,
          ackIn: '00:19',
          coverage: 'Command watch Â· sample',
          note: 'Monitors critical incidents across offices. All actions are logged.',
          lead: 'EOC watch officer',
        ),
      );
    }

    return offices;
  }

  static List<DetailEvent> timeline(EcReport report) {
    final base = report.sentAt;
    final acked =
        report.acknowledged ||
        report.status == EcReportStatus.inProgress ||
        report.status == EcReportStatus.resolved;
    final active = report.status == EcReportStatus.inProgress;
    final resolved = report.status == EcReportStatus.resolved;
    final escalated = report.status == EcReportStatus.escalated;

    final events = <DetailEvent>[
      DetailEvent(
        id: 'evt-report',
        at: base,
        title: 'Report received from ${report.channel.label}',
        body:
            '${report.type} reported at ${report.place}. '
            '${report.anonymous ? 'Reporter chose to stay anonymous.' : 'Reporter name attached.'}',
        actor: report.channel.label,
        kind: DetailEventKind.report,
        meta: report.id,
      ),
      DetailEvent(
        id: 'evt-triage',
        at: base.add(const Duration(seconds: 24)),
        title: 'Automatic triage completed',
        body:
            'Classified as ${report.cluster.label} Â· ${report.severity.label}. '
            'No manual override is recorded in this demo.',
        actor: 'Intake rules',
        kind: DetailEventKind.triage,
        demo: true,
      ),
      DetailEvent(
        id: 'evt-routing',
        at: base.add(const Duration(seconds: 48)),
        title: 'Routed to ${report.primary}',
        body:
            'Supporting offices were copied and ${report.backup} was placed on standby.',
        actor: 'Routing matrix',
        kind: DetailEventKind.routing,
        demo: true,
      ),
    ];

    if (escalated) {
      events.add(
        DetailEvent(
          id: 'evt-escalation',
          at: base.add(const Duration(minutes: 3)),
          title: 'Acknowledgment window missed',
          body:
              'The case escalated to ${report.backup}. The primary office remains visible for context.',
          actor: 'Escalation rules',
          kind: DetailEventKind.escalation,
          state: DetailEventState.alert,
          demo: true,
        ),
      );
    }

    if (acked) {
      events.add(
        DetailEvent(
          id: 'evt-ack',
          at: base.add(const Duration(minutes: 1)),
          title: 'Acknowledged by ${report.primary}',
          body:
              'Duty officer marked the report received. '
              'Response window started in this sample timeline.',
          actor: report.primary,
          kind: DetailEventKind.acknowledgement,
          demo: true,
          meta: '00:42 ack',
        ),
      );
    }

    if (active || resolved || escalated) {
      events.add(
        DetailEvent(
          id: 'evt-dispatch',
          at: base.add(const Duration(minutes: 4)),
          title: 'Responding unit assigned',
          body: escalated
              ? '${report.backup} assigned a backup unit after escalation.'
              : 'A field unit was assigned to the case. Unit names are sample data.',
          actor: escalated ? report.backup : report.primary,
          kind: DetailEventKind.dispatch,
          state: resolved ? DetailEventState.done : DetailEventState.current,
          demo: true,
        ),
      );
    }

    if (resolved) {
      events.add(
        DetailEvent(
          id: 'evt-arrival',
          at: base.add(const Duration(minutes: 8)),
          title: 'Unit arrived on scene',
          body: 'The desk confirmed arrival. Location details remain approximate in this preview.',
          actor: report.primary,
          kind: DetailEventKind.arrival,
          demo: true,
        ),
      );
    }

    for (var i = 0; i < report.updates.length; i++) {
      final update = report.updates[i];
      events.add(
        DetailEvent(
          id: 'evt-update-$i',
          at: update.at,
          title: update.demo
              ? 'Office update Â· ${update.by}'
              : 'Reporter update',
          body: update.text,
          actor: update.by,
          kind: update.demo ? DetailEventKind.update : DetailEventKind.note,
          state: DetailEventState.done,
          demo: update.demo,
        ),
      );
    }

    if (report.cluster == EcCluster.welfare) {
      events.add(
        DetailEvent(
          id: 'evt-privacy',
          at: base.add(const Duration(minutes: 2)),
          title: 'Restricted access applied',
          body:
              'Case details are limited to CSWDO and the PNP Women & Children Desk. '
              'Every opening is written to the audit trail.',
          actor: 'Privacy rules',
          kind: DetailEventKind.privacy,
          demo: true,
        ),
      );
    }

    if (resolved) {
      events.add(
        DetailEvent(
          id: 'evt-resolution',
          at: base.add(const Duration(minutes: 18)),
          title: 'Case resolved and closed',
          body:
              'The handling office recorded a resolution summary. '
              'This is sample data for the design preview.',
          actor: report.primary,
          kind: DetailEventKind.resolution,
          demo: true,
        ),
      );
    }

    events.sort((a, b) => b.at.compareTo(a.at));

    if (report.status == EcReportStatus.sent) {
      events.insert(
        0,
        DetailEvent(
          id: 'evt-waiting',
          at: base.add(const Duration(seconds: 70)),
          title: 'Waiting for acknowledgment',
          body:
              '${report.primary} has not marked the report received yet. '
              'The LGU-set window is ${ackTargetLabel(report)}.',
          actor: 'Case monitor',
          kind: DetailEventKind.system,
          state: DetailEventState.current,
          demo: true,
          meta: ackWindowLabel(report),
        ),
      );
    }

    if (!resolved) {
      events.add(
        DetailEvent(
          id: 'evt-next-scene',
          at: base.add(const Duration(minutes: 12)),
          title: 'On-scene confirmation',
          body: 'The handling office would confirm arrival and record what responders found.',
          actor: report.primary,
          kind: DetailEventKind.arrival,
          state: DetailEventState.pending,
        ),
      );
      events.add(
        DetailEvent(
          id: 'evt-next-close',
          at: base.add(const Duration(minutes: 24)),
          title: 'Resolution summary',
          body: 'A closing note, disposition and safety check are required before the case can close.',
          actor: report.primary,
          kind: DetailEventKind.resolution,
          state: DetailEventState.pending,
        ),
      );
    }

    return events;
  }

  static List<DetailEvidenceItem> evidence(EcReport report) {
    final items = <DetailEvidenceItem>[];
    if (report.mediaCount > 0) {
      items.add(
        const DetailEvidenceItem(
          id: 'ev-photo-1',
          title: 'Scene photo 01',
          caption: 'Wide view sent with the report',
          kind: DetailEvidenceKind.photo,
          detail:
              'Placeholder media. No resident photo is used in this preview.',
          size: '1.8 MB',
          colors: [Color(0xFF7A5844), Color(0xFF3A2921)],
          meta: 'EXIF stripped',
        ),
      );
      if (report.mediaCount > 1) {
        items.add(
          const DetailEvidenceItem(
            id: 'ev-photo-2',
            title: 'Scene photo 02',
            caption: 'Closer view Â· sample frame',
            kind: DetailEvidenceKind.photo,
            detail: 'Sample frame only. Location is approximate.',
            size: '1.2 MB',
            colors: [Color(0xFF6B6154), Color(0xFF2C2924)],
            meta: 'EXIF stripped',
          ),
        );
      }
    }
    if (report.channel == EcChannel.phone) {
      items.add(
        const DetailEvidenceItem(
          id: 'ev-voice',
          title: 'Caller background audio',
          caption: 'Sample waveform Â· 14 seconds',
          kind: DetailEvidenceKind.voice,
          detail: 'Recorded by the operator intake demo. Not a real call.',
          size: '184 KB',
          duration: '00:14',
          colors: [Color(0xFF1E3A8A), Color(0xFF0F1E45)],
          meta: 'Restricted playback',
        ),
      );
    }
    items.add(
      DetailEvidenceItem(
        id: 'ev-note',
        title: 'Reporter note',
        caption: 'What the resident shared in their own words',
        kind: DetailEvidenceKind.note,
        detail: summary(report),
        size: '${summary(report).length} chars',
        colors: const [Color(0xFF0A5B2F), Color(0xFF052F1C)],
        meta: report.anonymous ? 'Anonymous' : 'Name attached',
      ),
    );
    items.add(
      DetailEvidenceItem(
        id: 'ev-location',
        title: 'Approximate location',
        caption: report.place,
        kind: DetailEvidenceKind.location,
        detail: 'Pin is approximate in this preview. Exact coordinates are access-controlled.',
        size: 'GPS Â± 18 m',
        colors: const [Color(0xFF0F766E), Color(0xFF073C38)],
        meta: 'Barangay boundary',
      ),
    );
    if (report.channel == EcChannel.sms ||
        report.channel == EcChannel.messenger) {
      items.add(
        const DetailEvidenceItem(
          id: 'ev-transcript',
          title: 'Channel transcript',
          caption: 'Raw intake text Â· sample',
          kind: DetailEvidenceKind.transcript,
          detail: 'Transcript is sample data and has not been verified by the desk.',
          size: '3 messages',
          colors: [Color(0xFF8A4B06), Color(0xFF3F2303)],
          meta: 'Read-only',
        ),
      );
    }
    return items;
  }

  static List<DetailRiskFlag> riskFlags(EcReport report) {
    final flags = <DetailRiskFlag>[
      DetailRiskFlag(
        id: 'risk-verify',
        title: 'Location needs verification',
        detail: 'The pin is approximate. Confirm the landmark before a unit is released.',
        level: report.severity == EcSeverity.critical
            ? DetailRiskLevel.urgent
            : DetailRiskLevel.elevated,
        icon: Icons.location_off_rounded,
        source: 'Location rules',
      ),
      DetailRiskFlag(
        id: 'risk-reporter',
        title: report.anonymous
            ? 'Anonymous reporter'
            : 'Reporter contact available',
        detail: report.anonymous
            ? 'No callback number is shared with the desk. Use the channel transcript for context.'
            : 'A reporter callback is available to authorized offices only.',
        level: report.anonymous ? DetailRiskLevel.watch : DetailRiskLevel.watch,
        icon: report.anonymous
            ? Icons.visibility_off_rounded
            : Icons.contact_phone_rounded,
        source: 'Privacy rules',
      ),
    ];

    if (report.severity == EcSeverity.critical) {
      flags.add(
        const DetailRiskFlag(
          id: 'risk-life',
          title: 'Life-safety exposure',
          detail: 'A critical incident is open. The acknowledgment window is shorter and 911 remains the first action.',
          level: DetailRiskLevel.urgent,
          icon: Icons.priority_high_rounded,
          source: 'Severity rules',
        ),
      );
    }

    if (report.cluster == EcCluster.fire) {
      flags.add(
        const DetailRiskFlag(
          id: 'risk-access',
          title: 'Structural access unknown',
          detail: 'Occupancy, floor layout and gas shutoff are not confirmed in the sample intake.',
          level: DetailRiskLevel.elevated,
          icon: Icons.domain_disabled_rounded,
          source: 'Fire triage',
        ),
      );
    }

    if (report.cluster == EcCluster.welfare) {
      flags.add(
        const DetailRiskFlag(
          id: 'risk-restricted',
          title: 'Restricted case material',
          detail: 'Identity, address and narrative are limited to CSWDO and PNP WCPD. Opening the record is audited.',
          level: DetailRiskLevel.urgent,
          icon: Icons.lock_rounded,
          source: 'Privacy rules',
        ),
      );
    }

    if (report.mediaCount == 0) {
      flags.add(
        const DetailRiskFlag(
          id: 'risk-evidence',
          title: 'No visual evidence',
          detail: 'The report has no photo or video. Rely on the note, channel metadata and field confirmation.',
          level: DetailRiskLevel.watch,
          icon: Icons.no_photography_rounded,
          source: 'Evidence rules',
        ),
      );
    }

    if (report.status == EcReportStatus.sent) {
      flags.add(
        DetailRiskFlag(
          id: 'risk-sla',
          title: 'Acknowledgment window open',
          detail: ackRemaining(report) < 0
              ? 'The window is overdue. Escalate to the named backup before the next check-in.'
              : 'The primary office has not acknowledged yet. Watch the timer and escalate if it expires.',
          level: ackRemaining(report) < 0
              ? DetailRiskLevel.urgent
              : DetailRiskLevel.elevated,
          icon: Icons.timer_off_rounded,
          source: 'SLA rules',
        ),
      );
    }

    flags.add(
      const DetailRiskFlag(
        id: 'risk-demo',
        title: 'Preview-only record',
        detail: 'All people, times, offices and media are samples. No dispatch or call occurs from this screen.',
        level: DetailRiskLevel.watch,
        icon: Icons.science_rounded,
        source: 'Demo mode',
      ),
    );

    return flags;
  }

  static List<DetailDuplicate> duplicates(EcReport report) {
    final candidates = switch (report.cluster) {
      EcCluster.fire => const [
        [
          'EMC-2399',
          'Building fire',
          'Poblacion 2 Â· near covered court',
          '11 min ago',
          '3 offices',
          'Same address and incident type',
        ],
        [
          'EMC-2388',
          'Smoke reported',
          'Poblacion 2 Â· commercial row',
          '38 min ago',
          '2 offices',
          'Nearby smoke report, different caller',
        ],
        [
          'EMC-2361',
          'Alarm activation',
          'Poblacion 2 Â· commercial row',
          '2 hr ago',
          '1 office',
          'Same building cluster',
        ],
      ],
      EcCluster.medical => const [
        [
          'EMC-2394',
          'Medical emergency',
          'Sanghan Â· barangay hall',
          '9 min ago',
          '2 offices',
          'Same landmark and help needed',
        ],
        [
          'EMC-2377',
          'Ambulance needed',
          'Sanghan Â· national road',
          '1 hr ago',
          '2 offices',
          'Nearby medical request',
        ],
        [
          'EMC-2351',
          'Injury / accident',
          'Sanghan Â· market',
          '3 hr ago',
          '1 office',
          'Repeat caller area',
        ],
      ],
      EcCluster.road => const [
        [
          'EMC-2393',
          'Vehicular crash',
          'Sanghan Â· national highway',
          '6 min ago',
          '3 offices',
          'Same highway segment',
        ],
        [
          'EMC-2380',
          'Road blocked',
          'Sanghan Â· highway shoulder',
          '44 min ago',
          '1 office',
          'Related obstruction report',
        ],
        [
          'EMC-2356',
          'Fallen tree',
          'Sanghan Â· farm road',
          '2 hr ago',
          '1 office',
          'Same barangay, different road',
        ],
      ],
      EcCluster.disaster => const [
        [
          'EMC-2400',
          'Flooding',
          'Bay-ang Â· riverside',
          '8 min ago',
          '4 offices',
          'Same riverbank cluster',
        ],
        [
          'EMC-2391',
          'Water rising',
          'Bay-ang Â· riverside homes',
          '27 min ago',
          '2 offices',
          'Same hazard, different reporter',
        ],
        [
          'EMC-2368',
          'Evacuation request',
          'Bay-ang Â· barangay hall',
          '1 hr ago',
          '2 offices',
          'Related evacuation request',
        ],
      ],
      EcCluster.peace => const [
        [
          'EMC-2396',
          'Violence / fight',
          'Poblacion 3 Â· market lane',
          '12 min ago',
          '3 offices',
          'Same lane and time window',
        ],
        [
          'EMC-2379',
          'Threat / harassment',
          'Poblacion 3 Â· market',
          '50 min ago',
          '2 offices',
          'Repeat caller area',
        ],
        [
          'EMC-2348',
          'Suspicious activity',
          'Poblacion 3 Â· plaza',
          '3 hr ago',
          '1 office',
          'Same barangay watch',
        ],
      ],
      EcCluster.welfare => const [
        [
          'EMC-2392',
          'Welfare concern',
          'Restricted location',
          '15 min ago',
          '2 offices',
          'Restricted match Â· identity protected',
        ],
        [
          'EMC-2371',
          'Elder concern',
          'Restricted location',
          '1 hr ago',
          '2 offices',
          'Same protected desk',
        ],
        [
          'EMC-2344',
          'Welfare follow-up',
          'Restricted location',
          '1 day ago',
          '2 offices',
          'Prior closed case, restricted',
        ],
      ],
    };

    final results = <DetailDuplicate>[];
    for (var i = 0; i < candidates.length; i++) {
      final row = candidates[i];
      if (row[0] == report.id) continue;
      results.add(
        DetailDuplicate(
          id: row[0],
          type: row[1],
          place: row[2],
          age: row[3],
          offices: int.tryParse(row[4].split(' ').first) ?? 1,
          reason: row[5],
          confidence: i == 0
              ? .82
              : i == 1
              ? .57
              : .31,
          state: i == 0
              ? DetailDuplicateState.candidate
              : DetailDuplicateState.dismissed,
          distance: i == 0
              ? '80 m'
              : i == 1
              ? '210 m'
              : '1.2 km',
        ),
      );
    }
    return results;
  }

  static List<DetailNote> notes(EcReport report) {
    final base = report.sentAt;
    return [
      DetailNote(
        id: 'note-pinned',
        author: 'R. Santos',
        role: 'Duty officer Â· ${report.cluster.shortLabel}',
        at: base.add(const Duration(minutes: 2)),
        text: report.cluster == EcCluster.fire
            ? 'Confirm if the second floor is clear before releasing the rescue team. Keep the covered court access lane open for the engine.'
            : 'Confirm the landmark with the barangay liaison before releasing this to a field unit.',
        pinned: true,
        demo: true,
        mentions: const ['Field team', 'Barangay liaison'],
      ),
      DetailNote(
        id: 'note-1',
        author: 'M. Lim',
        role: 'EOC watch officer',
        at: base.add(const Duration(minutes: 3)),
        text: 'The case is copied to the EOC watch. Sample escalation path is armed; no real dispatch occurs in this preview.',
        demo: true,
      ),
      DetailNote(
        id: 'note-2',
        author: 'J. Cruz',
        role: report.cluster == EcCluster.welfare
            ? 'CSWDO Â· restricted desk'
            : 'Supporting desk',
        at: base.add(const Duration(minutes: 1)),
        text: report.cluster == EcCluster.welfare
            ? 'Restricted narrative reviewed. Do not quote the address in the coordination thread. Use the case number only.'
            : 'Desk monitoring the timer. Reply here if the primary office needs a backup handoff.',
        restricted: report.cluster == EcCluster.welfare,
        demo: true,
      ),
    ];
  }

  static List<DetailAuditEntry> audit(EcReport report) {
    final base = report.sentAt;
    final entries = <DetailAuditEntry>[
      DetailAuditEntry(
        at: DateTime.now().subtract(const Duration(minutes: 1)),
        actor: 'R. Santos',
        role: 'BFP duty officer',
        action: 'Viewed case detail',
        detail: 'Opened from Office Inbox Â· desktop web',
        kind: DetailAuditKind.access,
        hash: '#A7F2',
        ip: '10.0.â€¢.24',
      ),
      DetailAuditEntry(
        at: base.add(const Duration(minutes: 1)),
        actor: 'Case monitor',
        role: 'System rule',
        action: 'Acknowledgment recorded',
        detail: 'Desk acknowledged within the sample window',
        kind: DetailAuditKind.action,
        hash: '#91BC',
        ip: 'service',
      ),
      DetailAuditEntry(
        at: base.add(const Duration(seconds: 48)),
        actor: 'Routing matrix',
        role: 'System rule',
        action: 'Case routed',
        detail: '${report.primary} primary Â· ${report.backup} backup',
        kind: DetailAuditKind.system,
        hash: '#44E1',
        ip: 'service',
      ),
      DetailAuditEntry(
        at: base.add(const Duration(seconds: 12)),
        actor: 'Intake service',
        role: 'System rule',
        action: 'Report created',
        detail:
            '${report.channel.label} channel Â· ${report.anonymous ? 'anonymous' : 'identified'}',
        kind: DetailAuditKind.system,
        hash: '#08C4',
        ip: 'service',
      ),
      DetailAuditEntry(
        at: base.add(const Duration(minutes: 2)),
        actor: 'J. Cruz',
        role: 'Supporting desk',
        action: 'Internal note added',
        detail: 'Visible to handling offices only',
        kind: DetailAuditKind.edit,
        hash: '#72D0',
        ip: '10.0.â€¢.31',
      ),
      DetailAuditEntry(
        at: base.add(const Duration(minutes: 4)),
        actor: 'M. Lim',
        role: 'EOC watch officer',
        action: 'Export blocked',
        detail: 'Restricted case Â· export requires supervisor approval',
        kind: DetailAuditKind.export,
        hash: '#B3A9',
        ip: '10.0.â€¢.18',
      ),
    ];
    entries.sort((a, b) => b.at.compareTo(a.at));
    return entries;
  }

  static List<DetailPrivacyRow> privacyRows(EcReport report) {
    return [
      DetailPrivacyRow(
        label: 'Public map',
        value: 'Hidden',
        detail: 'This case is not published to the public alerts map.',
        icon: Icons.public_off_rounded,
        tone: DetailPrivacyTone.good,
      ),
      DetailPrivacyRow(
        label: 'Reporter identity',
        value: report.anonymous ? 'Anonymous' : 'Shared with desk',
        detail: report.anonymous
            ? 'No name or number is attached to the case view.'
            : 'Name is visible only to authorized handling offices.',
        icon: report.anonymous
            ? Icons.visibility_off_rounded
            : Icons.badge_rounded,
        tone: report.anonymous
            ? DetailPrivacyTone.good
            : DetailPrivacyTone.warn,
      ),
      DetailPrivacyRow(
        label: 'Location precision',
        value: 'Approximate',
        detail: 'Exact coordinates are withheld in this preview and audit-logged in production.',
        icon: Icons.my_location_rounded,
        tone: DetailPrivacyTone.warn,
      ),
      DetailPrivacyRow(
        label: 'Media metadata',
        value: 'Stripped',
        detail:
            'Photo EXIF and device identifiers are removed before desk review.',
        icon: Icons.photo_camera_back_rounded,
        tone: DetailPrivacyTone.good,
      ),
      DetailPrivacyRow(
        label: 'Access scope',
        value: report.cluster == EcCluster.welfare
            ? 'Restricted'
            : 'Cluster offices',
        detail: report.cluster == EcCluster.welfare
            ? 'CSWDO and PNP WCPD only. Every opening is logged.'
            : 'Primary, support, backup and command desks for this cluster.',
        icon: Icons.lock_outline_rounded,
        tone: report.cluster == EcCluster.welfare
            ? DetailPrivacyTone.restricted
            : DetailPrivacyTone.neutral,
      ),
      DetailPrivacyRow(
        label: 'Retention',
        value: '90 days Â· sample',
        detail: 'Retention clock and legal hold are illustrative in this prototype.',
        icon: Icons.schedule_rounded,
        tone: DetailPrivacyTone.neutral,
      ),
    ];
  }

  static List<DetailChecklistItem> checklist(EcReport report) {
    final acked = report.acknowledged || report.status != EcReportStatus.sent;
    final resolved = report.status == EcReportStatus.resolved;
    return [
      DetailChecklistItem(
        id: 'check-ack',
        label: 'Acknowledgment logged',
        detail: 'The primary office has marked the case received.',
        preDone: acked,
      ),
      const DetailChecklistItem(
        id: 'check-safety',
        label: 'Scene safety confirmed',
        detail: 'Confirm the area is safe for the responding team.',
      ),
      const DetailChecklistItem(
        id: 'check-unit',
        label: 'Responding unit recorded',
        detail: 'Name the unit and its sample dispatch time.',
      ),
      DetailChecklistItem(
        id: 'check-summary',
        label: 'Resolution summary written',
        detail: 'A short, factual closing note is required.',
        preDone: resolved,
      ),
      const DetailChecklistItem(
        id: 'check-privacy',
        label: 'Privacy review completed',
        detail: 'Check the access scope and redaction before closing.',
      ),
      const DetailChecklistItem(
        id: 'check-demo',
        label: 'Demo disclosure acknowledged',
        detail: 'This case remains labeled as sample data.',
        required: false,
      ),
    ];
  }

  static List<String> noteTemplates(EcReport report) {
    if (report.cluster == EcCluster.welfare) {
      return const [
        'Identity protected Â· use case number only',
        'Requested CSWDO supervisor review',
        'Safe-location confirmation pending',
        'No address in coordination thread',
      ];
    }
    if (report.cluster == EcCluster.fire) {
      return const [
        'Access lane kept clear',
        'Second floor occupancy unknown',
        'Backup engine requested',
        'Scene safety confirmation pending',
      ];
    }
    return const [
      'Confirm landmark with barangay',
      'Callback privacy check',
      'Responder unit assigned',
      'Scene safety confirmation pending',
    ];
  }

  static List<String> resolutionDispositions(EcReport report) {
    if (report.cluster == EcCluster.welfare) {
      return const [
        'Referred to CSWDO case worker',
        'Safe location confirmed',
        'Restricted follow-up scheduled',
        'No further field action',
      ];
    }
    if (report.cluster == EcCluster.fire) {
      return const [
        'Fire out Â· area cleared',
        'False alarm Â· device reset',
        'Referred to BFP investigation',
        'No further action required',
      ];
    }
    return const [
      'Responder confirmed safe',
      'Resolved on scene',
      'Referred to another office',
      'No further action required',
    ];
  }
}
