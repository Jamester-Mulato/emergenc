import '../../models/ec_models.dart';

/// Sample-only analytics for the reports surface. Nothing here is a live
/// figure, an SLA claim, or a real response time. The shapes exist so the
/// interface can show what an LGU-backed build would look like.
class ReportsSample {
  ReportsSample._();

  static const weeklyHeatmap = <List<double>>[
    [0.18, 0.32, 0.24, 0.46, 0.38, 0.22, 0.12],
    [0.22, 0.44, 0.38, 0.58, 0.52, 0.30, 0.16],
    [0.14, 0.28, 0.46, 0.62, 0.44, 0.26, 0.10],
    [0.20, 0.36, 0.52, 0.74, 0.58, 0.34, 0.18],
    [0.16, 0.30, 0.40, 0.56, 0.68, 0.42, 0.20],
    [0.10, 0.22, 0.34, 0.48, 0.54, 0.36, 0.14],
  ];

  static const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const responseByCluster = <String, double>{
    'Medical': 3.4,
    'Trauma': 2.8,
    'Safety': 6.1,
    'Casualty': 4.2,
    'Road crash': 8.3,
    'Mental health': 5.6,
  };

  static const statusMix = <String, double>{
    'Requested': 18,
    'Assigned': 24,
    'En route': 31,
    'Closed': 46,
    'Escalated': 7,
  };

  static const mediaMix = <String, int>{
    'Photos': 12,
    'Notes': 31,
    'Voice': 4,
    'None': 9,
  };

  static const savedViews = <ReportSavedView>[
    ReportSavedView(
      name: 'Needs follow-up',
      detail: 'Sent and escalated reports',
      icon: 'follow',
      count: 3,
    ),
    ReportSavedView(
      name: 'Mental health',
      detail: 'Crisis desk only',
      icon: 'restricted',
      count: 1,
    ),
    ReportSavedView(
      name: 'This month',
      detail: 'Everything sent in November',
      icon: 'calendar',
      count: 9,
    ),
    ReportSavedView(
      name: 'With EMS updates',
      detail: 'Requests with EMS replies',
      icon: 'updates',
      count: 4,
    ),
  ];

  static const officeLoads = <ReportOfficeLoad>[
    ReportOfficeLoad(
      name: 'Cabadbaran District Hospital · ER',
      cluster: EcCluster.medical,
      open: 4,
      medianAck: '3m 24s',
      load: 0.62,
      backup: 'RHU Cabadbaran',
    ),
    ReportOfficeLoad(
      name: 'Cabadbaran District Hospital · Trauma',
      cluster: EcCluster.fire,
      open: 3,
      medianAck: '2m 48s',
      load: 0.48,
      backup: 'Butuan Medical Center',
    ),
    ReportOfficeLoad(
      name: 'Cabadbaran District Hospital · ER',
      cluster: EcCluster.peace,
      open: 2,
      medianAck: '6m 12s',
      load: 0.36,
      backup: 'PNP WCPD · RHU',
    ),
    ReportOfficeLoad(
      name: 'CDRRMO EMS Command',
      cluster: EcCluster.disaster,
      open: 3,
      medianAck: '4m 05s',
      load: 0.54,
      backup: 'Provincial Hospital',
    ),
    ReportOfficeLoad(
      name: 'Cabadbaran District Hospital · Trauma',
      cluster: EcCluster.road,
      open: 1,
      medianAck: '8m 18s',
      load: 0.28,
      backup: 'Butuan Medical Center',
    ),
    ReportOfficeLoad(
      name: 'City Health Office · Mental Health',
      cluster: EcCluster.welfare,
      open: 1,
      medianAck: '5m 36s',
      load: 0.21,
      backup: 'CSWDO Cabadbaran',
    ),
  ];

  static const routingSteps = <ReportRouteStep>[
    ReportRouteStep(
      label: 'You',
      detail: 'Request drafted on this phone',
      icon: 'person',
      state: 'done',
    ),
    ReportRouteStep(
      label: 'EMS intake',
      detail: 'Symptom and severity triaged',
      icon: 'filter',
      state: 'done',
    ),
    ReportRouteStep(
      label: 'Nearest EMS',
      detail: 'Assigned by the sample dispatcher',
      icon: 'office',
      state: 'now',
    ),
    ReportRouteStep(
      label: 'Backup team',
      detail: 'Named if the first desk is down',
      icon: 'backup',
      state: 'next',
    ),
  ];

  static const milestones = <ReportMilestone>[
    ReportMilestone(
      title: 'First report sent',
      detail: 'EMC-2381 · fallen tree',
      time: '3 days ago',
      icon: 'send',
      done: true,
    ),
    ReportMilestone(
      title: 'First acknowledgment',
      detail: 'City Engineering Office',
      time: '2 days ago',
      icon: 'check',
      done: true,
    ),
    ReportMilestone(
      title: 'First resolved case',
      detail: 'Road cleared safely',
      time: 'Yesterday',
      icon: 'shield',
      done: true,
    ),
    ReportMilestone(
      title: 'Five reports shared',
      detail: '2 more to go',
      time: 'Next milestone',
      icon: 'star',
      done: false,
    ),
  ];

  static const tips = <String>[
    'A nearby landmark helps responders more than a street name. Use the covered court, school, or bridge.',
    'One photo from a safe distance is enough. Never step closer to fire, water, or traffic to take a picture.',
    'Anonymous reports still route to the right desk. Your name stays hidden unless you choose to share it.',
    'If a report stays on Sent, the sample router shows the named backup desk. Real builds would escalate automatically.',
    'You can add an update without opening a new report. The same case number keeps the timeline together.',
  ];

  static const monthArchive = <ReportArchiveMonth>[
    ReportArchiveMonth(month: 'November', total: 9, resolved: 6, active: 3),
    ReportArchiveMonth(month: 'October', total: 14, resolved: 12, active: 2),
    ReportArchiveMonth(month: 'September', total: 7, resolved: 7, active: 0),
    ReportArchiveMonth(month: 'August', total: 11, resolved: 9, active: 2),
  ];

  static const responseBuckets = <ReportResponseBucket>[
    ReportResponseBucket(label: 'Under 3m', value: 38, color: 'emerald'),
    ReportResponseBucket(label: '3–6m', value: 31, color: 'blue'),
    ReportResponseBucket(label: '6–12m', value: 21, color: 'amber'),
    ReportResponseBucket(label: 'Over 12m', value: 10, color: 'red'),
  ];

  static const integrityChecks = <ReportIntegrityCheck>[
    ReportIntegrityCheck(
      label: 'Local-first storage',
      detail: 'Drafts stay on this phone until you send.',
      icon: 'lock',
      ok: true,
    ),
    ReportIntegrityCheck(
      label: 'No silent location',
      detail: 'Coordinates are shared only while a case is open.',
      icon: 'location',
      ok: true,
    ),
    ReportIntegrityCheck(
      label: 'Named backup team',
      detail: 'Every cluster has a second office in the sample router.',
      icon: 'backup',
      ok: true,
    ),
    ReportIntegrityCheck(
      label: 'Visible demo labels',
      detail: 'Sample replies are marked so they cannot be mistaken for an LGU reply.',
      icon: 'tag',
      ok: true,
    ),
  ];
}

class ReportSavedView {
  const ReportSavedView({
    required this.name,
    required this.detail,
    required this.icon,
    required this.count,
  });

  final String name;
  final String detail;
  final String icon;
  final int count;
}

class ReportOfficeLoad {
  const ReportOfficeLoad({
    required this.name,
    required this.cluster,
    required this.open,
    required this.medianAck,
    required this.load,
    required this.backup,
  });

  final String name;
  final EcCluster cluster;
  final int open;
  final String medianAck;
  final double load;
  final String backup;
}

class ReportRouteStep {
  const ReportRouteStep({
    required this.label,
    required this.detail,
    required this.icon,
    required this.state,
  });

  final String label;
  final String detail;
  final String icon;
  final String state;
}

class ReportMilestone {
  const ReportMilestone({
    required this.title,
    required this.detail,
    required this.time,
    required this.icon,
    required this.done,
  });

  final String title;
  final String detail;
  final String time;
  final String icon;
  final bool done;
}

class ReportArchiveMonth {
  const ReportArchiveMonth({
    required this.month,
    required this.total,
    required this.resolved,
    required this.active,
  });

  final String month;
  final int total;
  final int resolved;
  final int active;
}

class ReportResponseBucket {
  const ReportResponseBucket({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final String color;
}

class ReportIntegrityCheck {
  const ReportIntegrityCheck({
    required this.label,
    required this.detail,
    required this.icon,
    required this.ok,
  });

  final String label;
  final String detail;
  final String icon;
  final bool ok;
}
