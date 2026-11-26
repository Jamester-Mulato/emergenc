import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';

enum CmdTab { overview, response, escalation, map }

extension CmdTabX on CmdTab {
  String get label => switch (this) {
    CmdTab.overview => 'Overview',
    CmdTab.response => 'Response',
    CmdTab.escalation => 'Escalation',
    CmdTab.map => 'City map',
  };

  String get eyebrow => switch (this) {
    CmdTab.overview => 'LIVE OPERATIONS',
    CmdTab.response => 'RESPONSE HEALTH',
    CmdTab.escalation => 'ESCALATION DESK',
    CmdTab.map => 'INCIDENT MAP',
  };

  IconData get icon => switch (this) {
    CmdTab.overview => Icons.grid_view_rounded,
    CmdTab.response => Icons.insights_rounded,
    CmdTab.escalation => Icons.alt_route_rounded,
    CmdTab.map => Icons.map_rounded,
  };
}

class CmdMetric {
  const CmdMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
    required this.delta,
    required this.caption,
    required this.spark,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
  final String delta;
  final String caption;
  final List<double> spark;
}

class CmdClusterLoad {
  const CmdClusterLoad({
    required this.cluster,
    required this.total,
    required this.unack,
    required this.median,
    required this.load,
  });

  final EcCluster cluster;
  final int total;
  final int unack;
  final String median;
  final double load;
}

class CmdIncident {
  const CmdIncident({
    required this.cluster,
    required this.title,
    required this.place,
    required this.time,
    required this.age,
    required this.severity,
    required this.status,
    required this.primary,
    required this.backup,
    required this.priority,
    required this.reports,
  });

  final EcCluster cluster;
  final String title;
  final String place;
  final String time;
  final String age;
  final EcSeverity severity;
  final String status;
  final String primary;
  final String backup;
  final int priority;
  final int reports;
}

class CmdEscalation {
  const CmdEscalation({
    required this.cluster,
    required this.title,
    required this.place,
    required this.missed,
    required this.nextDesk,
    required this.timer,
    required this.critical,
  });

  final EcCluster cluster;
  final String title;
  final String place;
  final String missed;
  final String nextDesk;
  final String timer;
  final bool critical;
}

class CmdMerge {
  const CmdMerge({
    required this.title,
    required this.place,
    required this.reports,
    required this.window,
    required this.confidence,
  });

  final String title;
  final String place;
  final int reports;
  final String window;
  final String confidence;
}

class CmdActivity {
  const CmdActivity({
    required this.title,
    required this.detail,
    required this.time,
    required this.icon,
    required this.color,
    required this.soft,
    required this.demo,
  });

  final String title;
  final String detail;
  final String time;
  final IconData icon;
  final Color color;
  final Color soft;
  final bool demo;
}

class CmdShift {
  const CmdShift({
    required this.title,
    required this.detail,
    required this.time,
    required this.done,
    required this.color,
  });

  final String title;
  final String detail;
  final String time;
  final bool done;
  final Color color;
}

class CmdAudit {
  const CmdAudit({
    required this.actor,
    required this.action,
    required this.target,
    required this.time,
  });

  final String actor;
  final String action;
  final String target;
  final String time;
}

class CmdTrendPoint {
  const CmdTrendPoint({
    required this.label,
    required this.reports,
    required this.resolved,
    required this.escalated,
  });

  final String label;
  final double reports;
  final double resolved;
  final double escalated;
}

class CmdAckBucket {
  const CmdAckBucket({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class CmdOfficeLoad {
  const CmdOfficeLoad({
    required this.name,
    required this.cluster,
    required this.open,
    required this.median,
    required this.load,
    required this.backup,
  });

  final String name;
  final EcCluster cluster;
  final int open;
  final String median;
  final double load;
  final String backup;
}

class CmdSample {
  CmdSample._();

  static const totalReports = 46;
  static const unack = 8;
  static const escalations = 2;
  static const resolvedToday = 17;
  static const medianAck = '4m';

  static const metrics = <CmdMetric>[
    CmdMetric(
      value: '46',
      label: 'Active reports',
      icon: Icons.description_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
      delta: '+6 today',
      caption: '6 clusters · sample city',
      spark: [22, 26, 24, 31, 29, 38, 46],
    ),
    CmdMetric(
      value: '8',
      label: 'Unacknowledged',
      icon: Icons.schedule_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      delta: 'oldest 04:01',
      caption: '2 near escalation',
      spark: [4, 6, 5, 9, 7, 8, 8],
    ),
    CmdMetric(
      value: '2',
      label: 'Escalations',
      icon: Icons.alt_route_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
      delta: 'next desk named',
      caption: 'none unassigned',
      spark: [1, 2, 1, 3, 2, 3, 2],
    ),
    CmdMetric(
      value: '4m',
      label: 'Median ack',
      icon: Icons.timer_outlined,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
      delta: '-18% vs target',
      caption: 'sample timer',
      spark: [7, 6, 6, 5, 5, 4, 4],
    ),
    CmdMetric(
      value: '17',
      label: 'Resolved today',
      icon: Icons.check_circle_rounded,
      color: EcColors.teal,
      soft: EcColors.medSoft,
      delta: '92% within window',
      caption: 'sample closure',
      spark: [4, 6, 8, 9, 12, 14, 17],
    ),
  ];

  static const clusters = <CmdClusterLoad>[
    CmdClusterLoad(
      cluster: EcCluster.medical,
      total: 12,
      unack: 3,
      median: '3m 24s',
      load: .62,
    ),
    CmdClusterLoad(
      cluster: EcCluster.fire,
      total: 8,
      unack: 2,
      median: '2m 48s',
      load: .48,
    ),
    CmdClusterLoad(
      cluster: EcCluster.peace,
      total: 5,
      unack: 0,
      median: '6m 12s',
      load: .36,
    ),
    CmdClusterLoad(
      cluster: EcCluster.disaster,
      total: 11,
      unack: 2,
      median: '4m 05s',
      load: .54,
    ),
    CmdClusterLoad(
      cluster: EcCluster.road,
      total: 7,
      unack: 1,
      median: '8m 18s',
      load: .28,
    ),
    CmdClusterLoad(
      cluster: EcCluster.welfare,
      total: 3,
      unack: 0,
      median: '5m 36s',
      load: .21,
    ),
  ];

  static const incidents = <CmdIncident>[
    CmdIncident(
      cluster: EcCluster.fire,
      title: 'Building fire',
      place: 'Poblacion 2 · covered court',
      time: '04:02',
      age: '4 min',
      severity: EcSeverity.critical,
      status: 'Sent',
      primary: 'BFP Cabadbaran',
      backup: 'CDRRMO',
      priority: 1,
      reports: 3,
    ),
    CmdIncident(
      cluster: EcCluster.road,
      title: 'Vehicular crash',
      place: 'Sanghan · national highway',
      time: '07:02',
      age: '7 min',
      severity: EcSeverity.critical,
      status: 'Sent',
      primary: 'City Engineering',
      backup: 'PNP Cabadbaran',
      priority: 2,
      reports: 2,
    ),
    CmdIncident(
      cluster: EcCluster.medical,
      title: 'Medical emergency',
      place: 'Poblacion 9 · city gym',
      time: '10:02',
      age: '10 min',
      severity: EcSeverity.major,
      status: 'Sent',
      primary: 'City Health Office',
      backup: 'RHU Cabadbaran',
      priority: 3,
      reports: 1,
    ),
    CmdIncident(
      cluster: EcCluster.fire,
      title: 'Grass fire',
      place: 'Comagascas · school road',
      time: '18 min',
      age: '18 min',
      severity: EcSeverity.major,
      status: 'Acknowledged',
      primary: 'BFP Cabadbaran',
      backup: 'CDRRMO',
      priority: 4,
      reports: 1,
    ),
    CmdIncident(
      cluster: EcCluster.disaster,
      title: 'Flooding',
      place: 'Bay-ang · riverside',
      time: '32 min',
      age: '32 min',
      severity: EcSeverity.critical,
      status: 'In progress',
      primary: 'CDRRMO Cabadbaran',
      backup: 'Barangay DRRM',
      priority: 5,
      reports: 4,
    ),
  ];

  static const escalationQueue = <CmdEscalation>[
    CmdEscalation(
      cluster: EcCluster.fire,
      title: 'Building fire',
      place: 'Poblacion 2',
      missed: 'BFP missed 04:00 window',
      nextDesk: 'CDRRMO Cabadbaran',
      timer: '12:48',
      critical: true,
    ),
    CmdEscalation(
      cluster: EcCluster.disaster,
      title: 'Flooding',
      place: 'Bay-ang',
      missed: 'CDRRMO missed 08:00 window',
      nextDesk: 'Barangay DRRM',
      timer: '04:16',
      critical: false,
    ),
  ];

  static const merges = <CmdMerge>[
    CmdMerge(
      title: 'Building fire',
      place: 'Poblacion 2',
      reports: 3,
      window: 'within 180 m',
      confidence: 'same cluster · high',
    ),
    CmdMerge(
      title: 'Power line down',
      place: 'Sanghan',
      reports: 2,
      window: 'same landmark',
      confidence: 'same office · high',
    ),
  ];

  static const activity = <CmdActivity>[
    CmdActivity(
      title: 'BFP acknowledged EMC-2408',
      detail: 'A responding unit was named in the sample timeline.',
      time: '2 min ago',
      icon: Icons.check_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
      demo: true,
    ),
    CmdActivity(
      title: 'Escalation window missed',
      detail: 'Building fire · Poblacion 2 moved to the CDRRMO backup desk.',
      time: '6 min ago',
      icon: Icons.alt_route_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
      demo: true,
    ),
    CmdActivity(
      title: 'Duplicate merge suggested',
      detail: 'Three building-fire reports share the same 180 m sample area.',
      time: '9 min ago',
      icon: Icons.copy_all_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
      demo: true,
    ),
    CmdActivity(
      title: 'Medical desk load warning',
      detail: 'City Health Office is carrying 62% of the sample open queue.',
      time: '12 min ago',
      icon: Icons.speed_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
      demo: true,
    ),
  ];

  static const shift = <CmdShift>[
    CmdShift(
      title: 'Counters checked',
      detail: 'Unacknowledged queue matches the handover note.',
      time: '06:00',
      done: true,
      color: EcColors.emerald700,
    ),
    CmdShift(
      title: 'Escalation desk briefed',
      detail: 'Two open escalations handed to the next duty officer.',
      time: '06:10',
      done: true,
      color: EcColors.blue800,
    ),
    CmdShift(
      title: 'Radio check',
      detail: 'BFP, CDRRMO and City Health acknowledged in the demo.',
      time: '06:20',
      done: true,
      color: EcColors.amber800,
    ),
    CmdShift(
      title: 'End-of-shift note',
      detail: 'Add a short note before the next officer takes over.',
      time: 'Next',
      done: false,
      color: EcColors.violet,
    ),
  ];

  static const audit = <CmdAudit>[
    CmdAudit(
      actor: 'M. Lim',
      action: 'acknowledged',
      target: 'EMC-2408 · Building fire',
      time: '08:42',
    ),
    CmdAudit(
      actor: 'System',
      action: 'suggested merge',
      target: '3 reports · Poblacion 2',
      time: '08:39',
    ),
    CmdAudit(
      actor: 'R. Santos',
      action: 'escalated',
      target: 'EMC-2408 · CDRRMO',
      time: '08:31',
    ),
    CmdAudit(
      actor: 'J. Cruz',
      action: 'opened restricted case',
      target: 'EMC-2411 · Welfare',
      time: '08:22',
    ),
  ];

  static const trend = <CmdTrendPoint>[
    CmdTrendPoint(label: 'Mon', reports: 24, resolved: 19, escalated: 2),
    CmdTrendPoint(label: 'Tue', reports: 31, resolved: 25, escalated: 1),
    CmdTrendPoint(label: 'Wed', reports: 28, resolved: 27, escalated: 3),
    CmdTrendPoint(label: 'Thu', reports: 39, resolved: 31, escalated: 2),
    CmdTrendPoint(label: 'Fri', reports: 34, resolved: 32, escalated: 1),
    CmdTrendPoint(label: 'Sat', reports: 22, resolved: 19, escalated: 2),
    CmdTrendPoint(label: 'Sun', reports: 18, resolved: 17, escalated: 1),
  ];

  static const ackBuckets = <CmdAckBucket>[
    CmdAckBucket(label: '< 3m', value: 42, color: EcColors.emerald600),
    CmdAckBucket(label: '3–6m', value: 31, color: EcColors.blue),
    CmdAckBucket(label: '6–12m', value: 18, color: EcColors.amber),
    CmdAckBucket(label: '> 12m', value: 9, color: EcColors.sos),
  ];

  static const officeLoads = <CmdOfficeLoad>[
    CmdOfficeLoad(
      name: 'City Health Office',
      cluster: EcCluster.medical,
      open: 4,
      median: '3m 24s',
      load: .62,
      backup: 'RHU Cabadbaran',
    ),
    CmdOfficeLoad(
      name: 'BFP Cabadbaran',
      cluster: EcCluster.fire,
      open: 3,
      median: '2m 48s',
      load: .48,
      backup: 'CDRRMO',
    ),
    CmdOfficeLoad(
      name: 'CDRRMO Cabadbaran',
      cluster: EcCluster.disaster,
      open: 3,
      median: '4m 05s',
      load: .54,
      backup: 'Barangay DRRM',
    ),
    CmdOfficeLoad(
      name: 'City Engineering',
      cluster: EcCluster.road,
      open: 2,
      median: '8m 18s',
      load: .28,
      backup: 'Traffic Management',
    ),
  ];

  static const weekHeat = <List<double>>[
    [.12, .20, .32, .44, .38, .22, .10],
    [.18, .26, .38, .52, .46, .28, .12],
    [.14, .30, .46, .64, .52, .32, .14],
    [.20, .36, .52, .72, .60, .38, .18],
    [.16, .32, .44, .58, .70, .42, .20],
    [.10, .24, .34, .48, .54, .36, .14],
  ];

  static const heatDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const filters = <String>[
    'All clusters',
    'Medical',
    'Fire',
    'Peace',
    'Disaster',
    'Road',
    'Welfare',
  ];

  static const mapPins = <CmdMapPin>[
    CmdMapPin(
      cluster: EcCluster.fire,
      label: 'Building fire',
      x: .30,
      y: .34,
      count: 3,
      critical: true,
    ),
    CmdMapPin(
      cluster: EcCluster.road,
      label: 'Vehicular crash',
      x: .62,
      y: .52,
      count: 2,
      critical: true,
    ),
    CmdMapPin(
      cluster: EcCluster.disaster,
      label: 'Flooding',
      x: .42,
      y: .72,
      count: 4,
      critical: false,
    ),
    CmdMapPin(
      cluster: EcCluster.medical,
      label: 'Medical',
      x: .78,
      y: .28,
      count: 1,
      critical: false,
    ),
    CmdMapPin(
      cluster: EcCluster.peace,
      label: 'Peace desk',
      x: .56,
      y: .62,
      count: 1,
      critical: false,
    ),
    CmdMapPin(
      cluster: EcCluster.welfare,
      label: 'Restricted',
      x: .20,
      y: .58,
      count: 1,
      critical: false,
    ),
  ];

  static const areas = <String>[
    'Poblacion 2',
    'Sanghan',
    'Bay-ang',
    'Comagascas',
    'Del Pilar',
    'Katugasan',
  ];
}

class CmdMapPin {
  const CmdMapPin({
    required this.cluster,
    required this.label,
    required this.x,
    required this.y,
    required this.count,
    required this.critical,
  });

  final EcCluster cluster;
  final String label;
  final double x;
  final double y;
  final int count;
  final bool critical;
}
