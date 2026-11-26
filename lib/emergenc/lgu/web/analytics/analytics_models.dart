import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';

// ---------------------------------------------------------------------------
// Reporting period
// ---------------------------------------------------------------------------

/// The three reporting windows used across the analytics workspace. Every
/// module reads from the selected period so the headline, charts and notes
/// always agree with one another.
enum AnalyticsPeriod { week, month, quarter }

extension AnalyticsPeriodX on AnalyticsPeriod {
  String get chipLabel => switch (this) {
    AnalyticsPeriod.week => '7 days',
    AnalyticsPeriod.month => '20 days',
    AnalyticsPeriod.quarter => '90 days',
  };

  String get label => switch (this) {
    AnalyticsPeriod.week => 'Nov 14 – Nov 20, 2026',
    AnalyticsPeriod.month => 'Nov 1 – Nov 20, 2026',
    AnalyticsPeriod.quarter => 'Aug 23 – Nov 20, 2026',
  };

  String get compactLabel => switch (this) {
    AnalyticsPeriod.week => 'Nov 14–20',
    AnalyticsPeriod.month => 'Nov 1–20',
    AnalyticsPeriod.quarter => 'Aug 23–Nov 20',
  };

  String get comparisonLabel => switch (this) {
    AnalyticsPeriod.week => 'vs. Nov 7–13',
    AnalyticsPeriod.month => 'vs. Oct 12–31',
    AnalyticsPeriod.quarter => 'vs. May 25–Aug 22',
  };

  String get windowNoun => switch (this) {
    AnalyticsPeriod.week => 'past seven days',
    AnalyticsPeriod.month => 'first twenty days of November',
    AnalyticsPeriod.quarter => 'rolling ninety-day quarter',
  };

  String get generatedLabel => switch (this) {
    AnalyticsPeriod.week => 'Window closes Nov 20 · 11:59 PM',
    AnalyticsPeriod.month => 'Window closes Nov 20 · 11:59 PM',
    AnalyticsPeriod.quarter => 'Quarter closes Nov 20 · 11:59 PM',
  };

  int get days => switch (this) {
    AnalyticsPeriod.week => 7,
    AnalyticsPeriod.month => 20,
    AnalyticsPeriod.quarter => 90,
  };

  /// Rough multiplier for illustrative sample counts. The month window is the
  /// design baseline and is the period used in the docs and screenshots.
  double get scale => switch (this) {
    AnalyticsPeriod.week => 0.36,
    AnalyticsPeriod.month => 1.0,
    AnalyticsPeriod.quarter => 3.90,
  };

  String get reportingCaveat => switch (this) {
    AnalyticsPeriod.week => 'Short windows swing quickly. Read the seven-day view as a pulse, not a verdict.',
    AnalyticsPeriod.month =>
      'The twenty-day window is the LGU reporting baseline for November.',
    AnalyticsPeriod.quarter => 'Quarterly totals smooth out weekends and paydays, but hide single-day spikes.',
  };
}

// ---------------------------------------------------------------------------
// Trend configuration
// ---------------------------------------------------------------------------

enum TrendMode { daily, weekly }

extension TrendModeX on TrendMode {
  String get label => switch (this) {
    TrendMode.daily => 'Daily',
    TrendMode.weekly => 'Weekly',
  };

  String get caption => switch (this) {
    TrendMode.daily => 'one point per reporting day',
    TrendMode.weekly => 'one point per seven-day block',
  };
}

/// A single point in the volume trend.
class TrendPoint {
  const TrendPoint({
    required this.label,
    required this.fullLabel,
    required this.reports,
    required this.resolved,
    required this.ackMinutes,
    this.weekend = false,
  });

  final String label;
  final String fullLabel;
  final int reports;
  final int resolved;
  final double ackMinutes;
  final bool weekend;

  int get open => math.max(0, reports - resolved);
  double get resolutionRate => reports == 0 ? 0 : resolved / reports;
}

// ---------------------------------------------------------------------------
// Cluster metrics
// ---------------------------------------------------------------------------

class ClusterMetric {
  const ClusterMetric({
    required this.cluster,
    required this.reports,
    required this.resolved,
    required this.flagged,
    required this.unacknowledged,
    required this.medianAckMinutes,
    required this.changePercent,
    required this.targetMinutes,
    required this.spark,
    required this.escalations,
    required this.note,
  });

  final EcCluster cluster;
  final int reports;
  final int resolved;
  final int flagged;
  final int unacknowledged;
  final double medianAckMinutes;
  final double changePercent;
  final int targetMinutes;
  final List<double> spark;
  final int escalations;
  final String note;

  int get open => math.max(0, reports - resolved - flagged);

  double shareOf(int total) => total == 0 ? 0 : reports / total;

  double get resolutionRate => reports == 0 ? 0 : resolved / reports;

  bool get withinTarget => medianAckMinutes <= targetMinutes;

  bool get improving => changePercent >= 0;
}

// ---------------------------------------------------------------------------
// Barangay metrics
// ---------------------------------------------------------------------------

class BarangayMetric {
  const BarangayMetric({
    required this.name,
    required this.reports,
    required this.resolved,
    required this.medianAckMinutes,
    required this.changePercent,
    required this.note,
  });

  final String name;
  final int reports;
  final int resolved;
  final double medianAckMinutes;
  final double changePercent;
  final String note;

  double shareOf(int total) => total == 0 ? 0 : reports / total;

  double get resolutionRate => reports == 0 ? 0 : resolved / reports;
}

// ---------------------------------------------------------------------------
// Acknowledgment distribution
// ---------------------------------------------------------------------------

enum AckTone { fast, onTarget, watch, late }

extension AckToneX on AckTone {
  Color get color => switch (this) {
    AckTone.fast => EcColors.emerald600,
    AckTone.onTarget => EcColors.emerald500,
    AckTone.watch => EcColors.amber,
    AckTone.late => EcColors.red700,
  };

  Color get soft => switch (this) {
    AckTone.fast => EcColors.emerald50,
    AckTone.onTarget => EcColors.mint,
    AckTone.watch => EcColors.amberSoft,
    AckTone.late => EcColors.redSoft,
  };

  String get label => switch (this) {
    AckTone.fast => 'Fast',
    AckTone.onTarget => 'On target',
    AckTone.watch => 'Watch',
    AckTone.late => 'Late',
  };
}

class AckBucket {
  const AckBucket({
    required this.label,
    required this.hint,
    required this.lowerMinutes,
    required this.upperMinutes,
    required this.count,
    required this.tone,
  });

  final String label;
  final String hint;
  final double lowerMinutes;
  final double upperMinutes;
  final int count;
  final AckTone tone;

  double shareOf(int total) => total == 0 ? 0 : count / total;
}

// ---------------------------------------------------------------------------
// Outcomes and false-report reasons
// ---------------------------------------------------------------------------

class OutcomePart {
  const OutcomePart({
    required this.label,
    required this.count,
    required this.color,
    required this.soft,
    required this.icon,
    required this.note,
  });

  final String label;
  final int count;
  final Color color;
  final Color soft;
  final IconData icon;
  final String note;

  double shareOf(int total) => total == 0 ? 0 : count / total;
}

class FalseReason {
  const FalseReason({
    required this.label,
    required this.count,
    required this.note,
    required this.color,
  });

  final String label;
  final int count;
  final String note;
  final Color color;
}

// ---------------------------------------------------------------------------
// Response heatmap
// ---------------------------------------------------------------------------

class HeatCell {
  const HeatCell({
    required this.dayIndex,
    required this.blockIndex,
    required this.count,
    required this.ackMinutes,
    required this.topCluster,
  });

  final int dayIndex;
  final int blockIndex;
  final int count;
  final double ackMinutes;
  final EcCluster topCluster;

  String get dayLabel => AnalyticsSample.weekdays[dayIndex];

  String get blockLabel => AnalyticsSample.timeBlocks[blockIndex];

  String get windowLabel => '$dayLabel · $blockLabel';
}

// ---------------------------------------------------------------------------
// Channels
// ---------------------------------------------------------------------------

class ChannelMetric {
  const ChannelMetric({
    required this.channel,
    required this.count,
    required this.changePercent,
    required this.note,
  });

  final EcChannel channel;
  final int count;
  final double changePercent;
  final String note;

  double shareOf(int total) => total == 0 ? 0 : count / total;

  bool get growing => changePercent >= 0;
}

// ---------------------------------------------------------------------------
// Offices
// ---------------------------------------------------------------------------

enum OfficeState { withinTarget, watch, breach }

extension OfficeStateX on OfficeState {
  String get label => switch (this) {
    OfficeState.withinTarget => 'Within target',
    OfficeState.watch => 'Watch',
    OfficeState.breach => 'Needs attention',
  };

  Color get color => switch (this) {
    OfficeState.withinTarget => EcColors.emerald700,
    OfficeState.watch => EcColors.amber800,
    OfficeState.breach => EcColors.red700,
  };

  Color get soft => switch (this) {
    OfficeState.withinTarget => EcColors.emerald50,
    OfficeState.watch => EcColors.amberSoft,
    OfficeState.breach => EcColors.redSoft,
  };

  IconData get icon => switch (this) {
    OfficeState.withinTarget => Icons.verified_rounded,
    OfficeState.watch => Icons.visibility_rounded,
    OfficeState.breach => Icons.priority_high_rounded,
  };
}

class OfficeMetric {
  const OfficeMetric({
    required this.name,
    required this.shortName,
    required this.cluster,
    required this.handled,
    required this.capacity,
    required this.medianAckMinutes,
    required this.targetMinutes,
    required this.resolutionRate,
    required this.escalations,
    required this.spark,
    required this.note,
    required this.focus,
  });

  final String name;
  final String shortName;
  final EcCluster cluster;
  final int handled;
  final int capacity;
  final double medianAckMinutes;
  final int targetMinutes;
  final double resolutionRate;
  final int escalations;
  final List<double> spark;
  final String note;
  final String focus;

  double get load => capacity == 0 ? 0 : handled / capacity;

  double get ackRatio =>
      targetMinutes == 0 ? 1 : medianAckMinutes / targetMinutes;

  OfficeState get state {
    if (medianAckMinutes > targetMinutes * 1.15 || resolutionRate < .80) {
      return OfficeState.breach;
    }
    if (medianAckMinutes > targetMinutes || resolutionRate < .88) {
      return OfficeState.watch;
    }
    return OfficeState.withinTarget;
  }

  String get ackLabel {
    final minutes = medianAckMinutes;
    if (minutes < 1) return '< 1 min';
    if (minutes == minutes.roundToDouble()) {
      return '${minutes.toStringAsFixed(0)} min';
    }
    return '${minutes.toStringAsFixed(1)} min';
  }
}

// ---------------------------------------------------------------------------
// After-action highlights & insight callouts
// ---------------------------------------------------------------------------

class AfterActionNote {
  const AfterActionNote({
    required this.title,
    required this.summary,
    required this.dateLabel,
    required this.owner,
    required this.metricLabel,
    required this.metricValue,
    required this.cluster,
    required this.stage,
  });

  final String title;
  final String summary;
  final String dateLabel;
  final String owner;
  final String metricLabel;
  final String metricValue;
  final EcCluster cluster;
  final String stage;
}

enum InsightTone { positive, caution, neutral }

extension InsightToneX on InsightTone {
  Color get color => switch (this) {
    InsightTone.positive => EcColors.emerald700,
    InsightTone.caution => EcColors.amber800,
    InsightTone.neutral => EcColors.blue800,
  };

  Color get soft => switch (this) {
    InsightTone.positive => EcColors.emerald50,
    InsightTone.caution => EcColors.amberSoft,
    InsightTone.neutral => EcColors.blueSoft,
  };

  IconData get icon => switch (this) {
    InsightTone.positive => Icons.trending_up_rounded,
    InsightTone.caution => Icons.error_outline_rounded,
    InsightTone.neutral => Icons.info_outline_rounded,
  };
}

class InsightNote {
  const InsightNote({
    required this.tone,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.metric,
    required this.footnote,
  });

  final InsightTone tone;
  final String eyebrow;
  final String title;
  final String body;
  final String metric;
  final String footnote;
}

// ---------------------------------------------------------------------------
// Snapshot
// ---------------------------------------------------------------------------

/// A complete, internally consistent sample snapshot for one period.
///
/// The numbers are illustrative only. They are generated by distributing a
/// known period total across clusters, barangays, days, channels and offices,
/// which keeps every panel in agreement (a demo requirement, not a claim).
class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.period,
    required this.totalReports,
    required this.previousTotal,
    required this.resolved,
    required this.open,
    required this.falseReports,
    required this.unacknowledged,
    required this.acknowledged,
    required this.medianAckMinutes,
    required this.medianResolveHours,
    required this.ackTargetMinutes,
    required this.resolutionTarget,
    required this.clusters,
    required this.barangays,
    required this.otherBarangayReports,
    required this.ackBuckets,
    required this.outcomes,
    required this.falseReasons,
    required this.heatCells,
    required this.trend,
    required this.channels,
    required this.offices,
    required this.afterActions,
    required this.insights,
    required this.barangaysReached,
    required this.activeOffices,
    required this.coveragePercent,
    required this.comparisonPercent,
    required this.freshnessLabel,
  });

  final AnalyticsPeriod period;
  final int totalReports;
  final int previousTotal;
  final int resolved;
  final int open;
  final int falseReports;
  final int unacknowledged;
  final int acknowledged;
  final double medianAckMinutes;
  final double medianResolveHours;
  final double ackTargetMinutes;
  final double resolutionTarget;
  final List<ClusterMetric> clusters;
  final List<BarangayMetric> barangays;
  final int otherBarangayReports;
  final List<AckBucket> ackBuckets;
  final List<OutcomePart> outcomes;
  final List<FalseReason> falseReasons;
  final List<HeatCell> heatCells;
  final List<TrendPoint> trend;
  final List<ChannelMetric> channels;
  final List<OfficeMetric> offices;
  final List<AfterActionNote> afterActions;
  final List<InsightNote> insights;
  final int barangaysReached;
  final int activeOffices;
  final double coveragePercent;
  final double comparisonPercent;
  final String freshnessLabel;

  double get resolutionRate => totalReports == 0 ? 0 : resolved / totalReports;

  double get falseRate => totalReports == 0 ? 0 : falseReports / totalReports;

  double get openRate => totalReports == 0 ? 0 : open / totalReports;

  int get withinAckTarget {
    var value = 0;
    for (final bucket in ackBuckets) {
      if (bucket.upperMinutes <= 15) value += bucket.count;
    }
    return value;
  }

  double get withinAckTargetRate =>
      acknowledged == 0 ? 0 : withinAckTarget / acknowledged;

  double get reportsPerDay => period.days == 0 ? 0 : totalReports / period.days;

  double get previousChange {
    if (previousTotal == 0) return 0;
    return (totalReports - previousTotal) / previousTotal;
  }

  ClusterMetric get topCluster {
    var best = clusters.first;
    for (final cluster in clusters) {
      if (cluster.reports > best.reports) best = cluster;
    }
    return best;
  }

  BarangayMetric get busiestBarangay {
    var best = barangays.first;
    for (final barangay in barangays) {
      if (barangay.reports > best.reports) best = barangay;
    }
    return best;
  }

  HeatCell get peakCell {
    var best = heatCells.first;
    for (final cell in heatCells) {
      if (cell.count > best.count) best = cell;
    }
    return best;
  }

  HeatCell get quietestCell {
    var best = heatCells.first;
    for (final cell in heatCells) {
      if (cell.count < best.count) best = cell;
    }
    return best;
  }

  int get peakCount => peakCell.count;

  List<double> get reportSpark =>
      trend.map((point) => point.reports.toDouble()).toList(growable: false);

  List<double> get resolvedSpark =>
      trend.map((point) => point.resolved.toDouble()).toList(growable: false);

  List<double> get ackSpark =>
      trend.map((point) => point.ackMinutes).toList(growable: false);

  TrendPoint get peakTrendPoint {
    var best = trend.first;
    for (final point in trend) {
      if (point.reports > best.reports) best = point;
    }
    return best;
  }

  String get medianAckLabel {
    final whole = medianAckMinutes.floor();
    final seconds = ((medianAckMinutes - whole) * 60).round();
    if (seconds == 0) return '$whole min';
    return '$whole min ${seconds.toString().padLeft(2, '0')}s';
  }

  String get windowLabel => period.label;

  String get comparisonLabel => period.comparisonLabel;

  static final Map<AnalyticsPeriod, AnalyticsSnapshot> _cache = {};

  static AnalyticsSnapshot forPeriod(AnalyticsPeriod period) {
    return _cache.putIfAbsent(period, () => AnalyticsSample.build(period));
  }
}

// ---------------------------------------------------------------------------
// Sample content
// ---------------------------------------------------------------------------

class AnalyticsSample {
  AnalyticsSample._();

  static const weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const shortWeekdays = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const timeBlocks = <String>[
    '00–03',
    '03–06',
    '06–09',
    '09–12',
    '12–15',
    '15–18',
    '18–21',
    '21–24',
  ];

  static const _clusterReports = <int>[72, 48, 31, 24, 18, 9];
  static const _clusterResolved = <int>[66, 43, 25, 19, 14, 7];
  static const _clusterFlagged = <int>[2, 1, 1, 1, 1, 0];
  static const _clusterUnack = <int>[0, 0, 1, 1, 1, 1];
  static const _clusterAck = <double>[4.2, 6.1, 9.4, 8.2, 12.6, 15.4];
  static const _clusterTarget = <int>[8, 10, 8, 12, 12, 15];
  static const _clusterChange = <double>[14.2, 9.6, -3.1, 18.4, 2.5, -7.8];
  static const _clusterEscalations = <int>[6, 4, 3, 2, 2, 1];

  static const _clusterSparks = <List<double>>[
    [3, 4, 3, 5, 6, 5, 7, 6, 8],
    [2, 2, 3, 3, 4, 3, 4, 5, 5],
    [2, 3, 2, 2, 3, 2, 3, 3, 2],
    [1, 2, 2, 3, 2, 4, 3, 4, 5],
    [1, 1, 2, 2, 2, 3, 2, 2, 3],
    [1, 0, 1, 1, 2, 1, 1, 2, 1],
  ];

  static const _barangayNames = <String>[
    'Poblacion 2',
    'Sanghan',
    'Bay-ang',
    'Comagascas',
    'Del Pilar',
    'La Union',
    'Mahaba',
    'Tolosa',
  ];

  static const _barangayReports = <int>[31, 24, 19, 16, 13, 10, 8, 7];
  static const _barangayResolved = <int>[28, 22, 17, 14, 11, 8, 7, 6];
  static const _barangayAck = <double>[
    4.1,
    3.8,
    6.2,
    7.4,
    8.1,
    9.6,
    11.2,
    10.4,
  ];
  static const _barangayChange = <double>[
    12.4,
    8.1,
    -3.2,
    6.7,
    1.2,
    -6.5,
    4.4,
    -1.8,
  ];

  static const _barangayNotes = <String>[
    'Highest volume; two weekend events inflated the count.',
    'Fastest first touch among the top eight barangays.',
    'Coastal cluster reports arrive mostly after 18:00.',
    'Road incidents cluster around the national highway.',
    'Steady volume with a small rise in welfare referrals.',
    'Mostly medical transports; low escalation rate.',
    'Rural roads produce slower responder travel, not slower acks.',
    'Small volume; one duplicate report was merged.',
  ];

  static const _officeNames = <String>[
    'City Health Office · EMS',
    'BFP Cabadbaran Fire Station',
    'PNP Cabadbaran City Station',
    'CDRRMO Cabadbaran',
    'City Engineering Office',
    'CSWDO Cabadbaran',
  ];

  static const _officeShort = <String>[
    'CHO · EMS',
    'BFP',
    'PNP',
    'CDRRMO',
    'Engineering',
    'CSWDO',
  ];

  static const _officeReports = <int>[72, 48, 31, 24, 18, 9];
  static const _officeCapacity = <int>[92, 74, 64, 66, 60, 52];
  static const _officeAck = <double>[4.2, 6.1, 9.4, 8.2, 12.6, 15.4];
  static const _officeTargets = <int>[8, 10, 8, 12, 12, 15];
  static const _officeResolution = <double>[.91, .89, .83, .86, .78, .81];
  static const _officeEscalations = <int>[6, 4, 3, 2, 2, 1];
  static const _officeSparks = <List<double>>[
    [4, 5, 6, 5, 7, 8, 6, 7, 9],
    [3, 2, 4, 3, 4, 5, 4, 5, 4],
    [2, 3, 2, 4, 3, 3, 4, 3, 3],
    [1, 2, 2, 2, 3, 2, 3, 4, 3],
    [1, 1, 2, 1, 2, 3, 2, 3, 2],
    [1, 0, 1, 1, 1, 2, 1, 1, 2],
  ];

  static const _officeNotes = <String>[
    'Ambulance dispatch remains the highest-volume pathway. Two ack breaches on Nov 18 were traced to a handover gap.',
    'Fire response is inside target. Grass-fire calls rose on the dry weekend.',
    'Volume is above the office’s baseline. Night-shift acknowledgment is the main drag.',
    'Flood watch and coastal advisories account for the rise in disaster reports.',
    'Road-clearing requests are being resolved faster than last period, but first touch is late.',
    'Case conferences absorb staff time; welfare handoffs need a dedicated queue.',
  ];

  static const _officeFocus = <String>[
    'Ambulance dispatch · triage',
    'Structural fire · rescue',
    'Night patrol · case intake',
    'Weather watch · evacuation',
    'Road clearing · traffic',
    'Child protection · referrals',
  ];

  static const _officeClusters = <EcCluster>[
    EcCluster.medical,
    EcCluster.fire,
    EcCluster.peace,
    EcCluster.disaster,
    EcCluster.road,
    EcCluster.welfare,
  ];

  static const _afterActions = <AfterActionNote>[
    AfterActionNote(
      title: 'Saturday night flood watch, Bay-ang',
      summary: 'Six coastal reports arrived within eleven minutes. The barangay DRRM team pre-positioned two boats before the peak, and every report received a first touch inside the twelve-minute target.',
      dateLabel: 'Nov 16, 2026',
      owner: 'CDRRMO · Barangay Bay-ang',
      metricLabel: 'First touch',
      metricValue: '7m 40s',
      cluster: EcCluster.disaster,
      stage: 'Closed',
    ),
    AfterActionNote(
      title: 'Poblacion 2 medical handover gap',
      summary: 'Two ambulance requests waited 19 minutes for acknowledgment while the night desk changed shifts. A shared handover checklist and a second acknowledgment device are now in place.',
      dateLabel: 'Nov 18, 2026',
      owner: 'CHO · EMS',
      metricLabel: 'Ack gap',
      metricValue: '−11m',
      cluster: EcCluster.medical,
      stage: 'Action tracked',
    ),
    AfterActionNote(
      title: 'Sanghan road-clearing rehearsal',
      summary: 'Engineering and traffic marshals rehearsed a one-lane closure near the barangay hall. The drill cut the simulated dispatch-to-arrival time by four minutes without adding reports.',
      dateLabel: 'Nov 12, 2026',
      owner: 'City Engineering · Traffic',
      metricLabel: 'Drill gain',
      metricValue: '4m faster',
      cluster: EcCluster.road,
      stage: 'Learning logged',
    ),
  ];

  static const _insights = <InsightNote>[
    InsightNote(
      tone: InsightTone.positive,
      eyebrow: 'WHAT IMPROVED',
      title: 'First touch is faster than the previous window',
      body: 'The median acknowledgment moved from 8m 10s to 6m 20s. Faster dispatch in the medical and fire clusters accounts for most of the gain.',
      metric: '−23%',
      footnote: 'Derived from the sample acknowledgment buckets.',
    ),
    InsightNote(
      tone: InsightTone.caution,
      eyebrow: 'WHAT NEEDS A LOOK',
      title: 'Welfare is carrying the slowest first touch',
      body: 'The CSWDO queue sits at 15.4 minutes against a 15-minute target. Case conferences are absorbing the duty officer’s attention between 13:00 and 15:00.',
      metric: '15.4 min',
      footnote:
          'Small counts make this volatile; review after two more windows.',
    ),
    InsightNote(
      tone: InsightTone.neutral,
      eyebrow: 'HOW TO READ THIS',
      title: 'Counts are reports, not people',
      body: 'A single incident can produce several reports from different channels. Duplicate merges are excluded from resolution totals but retained in the raw volume count.',
      metric: '202 reports',
      footnote: 'Sample dataset · no personal data is shown.',
    ),
  ];

  static AnalyticsSnapshot build(AnalyticsPeriod period) {
    final total = math.max(1, (202 * period.scale).round());
    final resolved = math.max(1, (174 * period.scale).round());
    final falseReports = math.max(1, (6 * period.scale).round());
    final unacknowledged = math.max(1, (4 * period.scale).round());
    final open = math.max(0, total - resolved - falseReports);
    final acknowledged = math.max(0, total - unacknowledged);

    final reports = _distribute(_clusterReports, total);
    final resolvedByCluster = _distribute(_clusterResolved, resolved);
    final flaggedByCluster = _distribute(_clusterFlagged, falseReports);
    final unackByCluster = _distribute(_clusterUnack, unacknowledged);

    final clusters = <ClusterMetric>[
      for (var i = 0; i < EcCluster.values.length; i++)
        ClusterMetric(
          cluster: EcCluster.values[i],
          reports: reports[i],
          resolved: math.min(resolvedByCluster[i], reports[i]),
          flagged: math.min(flaggedByCluster[i], reports[i]),
          unacknowledged: unackByCluster[i],
          medianAckMinutes: _clusterAck[i],
          changePercent: _clusterChange[i],
          targetMinutes: _clusterTarget[i],
          spark: _clusterSparks[i],
          escalations: _scaled(_clusterEscalations[i], period),
          note: _clusterNotes[i],
        ),
    ];

    final barangayCounts = _distribute(_barangayReports, total);
    final barangayResolved = _distribute(_barangayResolved, resolved);
    final barangays = <BarangayMetric>[
      for (var i = 0; i < _barangayNames.length; i++)
        BarangayMetric(
          name: _barangayNames[i],
          reports: barangayCounts[i],
          resolved: math.min(barangayResolved[i], barangayCounts[i]),
          medianAckMinutes: _barangayAck[i],
          changePercent: _barangayChange[i],
          note: _barangayNotes[i],
        ),
    ];
    final topEight = barangays.fold<int>(0, (sum, item) => sum + item.reports);

    final ackBuckets = _buildAckBuckets(period, acknowledged);
    final medianAck = _medianAck(ackBuckets, acknowledged);

    final heatCells = _buildHeat(period, total);
    final trend = _buildTrend(period, total, resolved, medianAck);
    final channels = _buildChannels(period, total);
    final offices = _buildOffices(period);

    final outcomeResolved = math.max(0, total - open - falseReports);
    final falseReasonCounts = _distribute(const [3, 2, 1], falseReports);
    final comparison = period == AnalyticsPeriod.week
        ? 8.4
        : period == AnalyticsPeriod.month
        ? 12.6
        : 5.2;

    return AnalyticsSnapshot(
      period: period,
      totalReports: total,
      previousTotal: math.max(1, (total / (1 + comparison / 100)).round()),
      resolved: outcomeResolved,
      open: open,
      falseReports: falseReports,
      unacknowledged: unacknowledged,
      acknowledged: acknowledged,
      medianAckMinutes: medianAck,
      medianResolveHours: period == AnalyticsPeriod.week
          ? 3.4
          : period == AnalyticsPeriod.month
          ? 4.1
          : 4.6,
      ackTargetMinutes: 15,
      resolutionTarget: .90,
      clusters: clusters,
      barangays: barangays,
      otherBarangayReports: math.max(0, total - topEight),
      ackBuckets: ackBuckets,
      outcomes: <OutcomePart>[
        OutcomePart(
          label: 'Resolved',
          count: outcomeResolved,
          color: EcColors.emerald600,
          soft: EcColors.emerald50,
          icon: Icons.check_circle_rounded,
          note: 'Closed with a verified outcome.',
        ),
        OutcomePart(
          label: 'Open',
          count: open,
          color: EcColors.amber,
          soft: EcColors.amberSoft,
          icon: Icons.schedule_rounded,
          note: 'Still with an office or awaiting verification.',
        ),
        OutcomePart(
          label: 'False',
          count: falseReports,
          color: EcColors.red700,
          soft: EcColors.redSoft,
          icon: Icons.flag_rounded,
          note: 'Duplicate, prank or unverifiable after review.',
        ),
      ],
      falseReasons: <FalseReason>[
        FalseReason(
          label: 'Duplicate report',
          count: falseReasonCounts[0],
          note: 'Merged with an earlier report from the same incident.',
          color: EcColors.amber,
        ),
        FalseReason(
          label: 'Prank or misuse',
          count: falseReasonCounts[1],
          note: 'Sent to the abuse review queue.',
          color: EcColors.red700,
        ),
        FalseReason(
          label: 'Unverifiable',
          count: falseReasonCounts[2],
          note: 'No landmark and no callback after two tries.',
          color: EcColors.muted,
        ),
      ],
      heatCells: heatCells,
      trend: trend,
      channels: channels,
      offices: offices,
      afterActions: _afterActions,
      insights: _insights,
      barangaysReached: 18,
      activeOffices: 6,
      coveragePercent: period == AnalyticsPeriod.week
          ? .91
          : period == AnalyticsPeriod.month
          ? .94
          : .96,
      comparisonPercent: comparison,
      freshnessLabel: period == AnalyticsPeriod.month
          ? 'Synced Nov 21, 2026 · 9:42 AM'
          : 'Synced Nov 21, 2026 · 9:42 AM',
    );
  }

  static const _clusterNotes = <String>[
    'Ambulance and injury calls dominate the queue.',
    'Grass fires rose on the dry weekend; response stayed inside target.',
    'Night patrol reports need the longest first touch.',
    'Coastal advisories added volume without adding severity.',
    'Road clearing is resolving faster than it is acknowledged.',
    'Case conferences absorb the duty officer between 13:00 and 15:00.',
  ];

  static List<int> _distribute(List<int> weights, int total) {
    if (weights.isEmpty) return const [];
    final sum = weights.fold<int>(0, (a, b) => a + b);
    if (sum <= 0 || total <= 0) return List<int>.filled(weights.length, 0);
    final values = <int>[
      for (final weight in weights) (weight / sum * total).round(),
    ];
    var diff = total - values.fold<int>(0, (a, b) => a + b);
    var largest = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > values[largest]) largest = i;
    }
    var guard = 0;
    while (diff != 0 && guard < 1000) {
      if (diff > 0) {
        values[largest] += 1;
        diff -= 1;
      } else if (values[largest] > 0) {
        values[largest] -= 1;
        diff += 1;
      } else {
        break;
      }
      guard++;
    }
    return values;
  }

  static List<int> _allocateWeights(List<double> weights, int total) {
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final sum = weights.fold<double>(0, (a, b) => a + b);
    if (sum <= 0) return List<int>.filled(weights.length, 0);
    final values = <int>[
      for (final weight in weights) (weight / sum * total).round(),
    ];
    var diff = total - values.fold<int>(0, (a, b) => a + b);
    var largest = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > values[largest]) largest = i;
    }
    var guard = 0;
    while (diff != 0 && guard < 1000) {
      if (diff > 0) {
        values[largest] += 1;
        diff -= 1;
      } else if (values[largest] > 0) {
        values[largest] -= 1;
        diff += 1;
      } else {
        break;
      }
      guard++;
    }
    return values;
  }

  static int _scaled(int base, AnalyticsPeriod period) {
    return math.max(1, (base * period.scale).round());
  }

  static List<AckBucket> _buildAckBuckets(
    AnalyticsPeriod period,
    int acknowledged,
  ) {
    const labels = <String>[
      '< 5 min',
      '5–15 min',
      '15–30 min',
      '30–60 min',
      '> 60 min',
    ];
    const hints = <String>[
      'Immediate pickup by the duty desk',
      'Inside the sample first-touch target',
      'Needs a nudge or a handover',
      'Late but still actionable',
      'Breach; review the night queue',
    ];
    const bases = <int>[92, 52, 28, 16, 10];
    const tones = <AckTone>[
      AckTone.fast,
      AckTone.onTarget,
      AckTone.watch,
      AckTone.watch,
      AckTone.late,
    ];
    final counts = _distribute(bases, acknowledged);
    return <AckBucket>[
      for (var i = 0; i < labels.length; i++)
        AckBucket(
          label: labels[i],
          hint: hints[i],
          lowerMinutes: const [0, 5, 15, 30, 60][i].toDouble(),
          upperMinutes: const [5, 15, 30, 60, 120][i].toDouble(),
          count: counts[i],
          tone: tones[i],
        ),
    ];
  }

  static double _medianAck(List<AckBucket> buckets, int total) {
    if (total <= 0 || buckets.isEmpty) return 0;
    final half = total / 2;
    var running = 0;
    for (final bucket in buckets) {
      if (running + bucket.count >= half) {
        final within = bucket.count == 0
            ? 0.5
            : (half - running) / bucket.count;
        return bucket.lowerMinutes +
            (bucket.upperMinutes - bucket.lowerMinutes) *
                within.clamp(.05, .95);
      }
      running += bucket.count;
    }
    return buckets.last.upperMinutes;
  }

  static List<HeatCell> _buildHeat(AnalyticsPeriod period, int total) {
    const base = <List<int>>[
      [1, 1, 2, 3, 4, 5, 6, 4],
      [1, 1, 2, 4, 5, 4, 5, 3],
      [1, 2, 3, 5, 6, 5, 7, 4],
      [1, 1, 3, 4, 6, 6, 8, 5],
      [2, 2, 4, 6, 8, 9, 11, 6],
      [2, 3, 5, 7, 9, 10, 12, 8],
      [1, 2, 4, 5, 6, 7, 6, 3],
    ];
    final flat = <int>[];
    for (final row in base) {
      flat.addAll(row);
    }
    final counts = _distribute(flat, total);
    final cells = <HeatCell>[];
    var index = 0;
    for (var day = 0; day < base.length; day++) {
      for (var block = 0; block < base[day].length; block++) {
        final ack =
            3.6 + block * 1.15 + (day % 3) * .8 + ((day + block) % 4) * .45;
        cells.add(
          HeatCell(
            dayIndex: day,
            blockIndex: block,
            count: counts[index],
            ackMinutes: ack,
            topCluster:
                EcCluster.values[(day * 2 + block) % EcCluster.values.length],
          ),
        );
        index++;
      }
    }
    return cells;
  }

  static List<TrendPoint> _buildTrend(
    AnalyticsPeriod period,
    int total,
    int resolved,
    double medianAck,
  ) {
    late final List<String> labels;
    late final List<String> fullLabels;
    late final List<double> weights;
    late final List<double> resolvedWeights;
    late final Set<int> weekends;

    switch (period) {
      case AnalyticsPeriod.week:
        labels = const [
          'Nov 14',
          'Nov 15',
          'Nov 16',
          'Nov 17',
          'Nov 18',
          'Nov 19',
          'Nov 20',
        ];
        fullLabels = const [
          'Saturday · Nov 14',
          'Sunday · Nov 15',
          'Monday · Nov 16',
          'Tuesday · Nov 17',
          'Wednesday · Nov 18',
          'Thursday · Nov 19',
          'Friday · Nov 20',
        ];
        weights = const [11, 9, 8, 13, 12, 11, 9];
        resolvedWeights = const [9, 8, 7, 11, 10, 10, 8];
        weekends = const {0, 1};
      case AnalyticsPeriod.month:
        labels = List<String>.generate(20, (index) => 'Nov ${index + 1}');
        fullLabels = List<String>.generate(
          20,
          (index) => 'November ${index + 1}, 2026',
        );
        weights = const [
          11,
          9,
          8,
          12,
          14,
          10,
          7,
          6,
          13,
          15,
          12,
          9,
          8,
          10,
          16,
          14,
          11,
          7,
          5,
          5,
        ];
        resolvedWeights = const [
          8,
          7,
          7,
          10,
          11,
          9,
          6,
          5,
          10,
          13,
          11,
          8,
          7,
          9,
          13,
          12,
          10,
          6,
          5,
          7,
        ];
        weekends = const {0, 6, 7, 13, 14};
      case AnalyticsPeriod.quarter:
        labels = const [
          'Aug 24',
          'Aug 31',
          'Sep 7',
          'Sep 14',
          'Sep 21',
          'Sep 28',
          'Oct 5',
          'Oct 12',
          'Oct 19',
          'Oct 26',
          'Nov 2',
          'Nov 9',
          'Nov 16',
        ];
        fullLabels = const [
          'Week of Aug 24',
          'Week of Aug 31',
          'Week of Sep 7',
          'Week of Sep 14',
          'Week of Sep 21',
          'Week of Sep 28',
          'Week of Oct 5',
          'Week of Oct 12',
          'Week of Oct 19',
          'Week of Oct 26',
          'Week of Nov 2',
          'Week of Nov 9',
          'Week of Nov 16',
        ];
        weights = const [62, 68, 64, 74, 71, 79, 76, 84, 88, 82, 91, 86, 76];
        resolvedWeights = const [
          55,
          60,
          58,
          65,
          63,
          70,
          68,
          75,
          77,
          72,
          81,
          76,
          69,
        ];
        weekends = const {};
    }

    final reportCounts = _allocateWeights(weights, total);
    final resolvedCounts = _allocateWeights(resolvedWeights, resolved);
    final points = <TrendPoint>[];
    for (var i = 0; i < labels.length; i++) {
      final wave = 1.5 * math.sin(i * .82) + 1.1 * math.cos(i * .48);
      final base = period == AnalyticsPeriod.quarter ? 7.1 : 6.4;
      final ack = (base + wave + (i % 3) * .35).clamp(2.8, 16.5);
      points.add(
        TrendPoint(
          label: labels[i],
          fullLabel: fullLabels[i],
          reports: reportCounts[i],
          resolved: math.min(resolvedCounts[i], reportCounts[i]),
          ackMinutes: ack.toDouble(),
          weekend: weekends.contains(i),
        ),
      );
    }
    return points;
  }

  static List<ChannelMetric> _buildChannels(AnalyticsPeriod period, int total) {
    const bases = <int>[118, 22, 19, 17, 14, 12];
    const changes = <double>[16.2, 9.1, -4.3, 12.8, -2.4, 5.6];
    const notes = <String>[
      'Citizen app remains the primary intake channel.',
      'Web intake is growing among households with desktops.',
      'SMS is steady for low-signal barangays.',
      'Messenger referrals mostly come from barangay pages.',
      'Phone reports are concentrated in the night shift.',
      'Barangay-assisted reports are entered at the desk.',
    ];
    final counts = _distribute(bases, total);
    return <ChannelMetric>[
      for (var i = 0; i < EcChannel.values.length; i++)
        ChannelMetric(
          channel: EcChannel.values[i],
          count: counts[i],
          changePercent: changes[i],
          note: notes[i],
        ),
    ];
  }

  static List<OfficeMetric> _buildOffices(AnalyticsPeriod period) {
    final handled = _distribute(
      _officeReports,
      math.max(1, (202 * period.scale).round()),
    );
    return <OfficeMetric>[
      for (var i = 0; i < _officeNames.length; i++)
        OfficeMetric(
          name: _officeNames[i],
          shortName: _officeShort[i],
          cluster: _officeClusters[i],
          handled: handled[i],
          capacity: _scaled(_officeCapacity[i], period),
          medianAckMinutes: _officeAck[i],
          targetMinutes: _officeTargets[i],
          resolutionRate: _officeResolution[i],
          escalations: _scaled(_officeEscalations[i], period),
          spark: _officeSparks[i],
          note: _officeNotes[i],
          focus: _officeFocus[i],
        ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Formatting helpers
// ---------------------------------------------------------------------------

String analyticsPercent(double value, {int decimals = 0}) {
  return '${(value * 100).toStringAsFixed(decimals)}%';
}

String analyticsSignedPercent(double value) {
  final sign = value > 0 ? '+' : '';
  return '$sign${value.toStringAsFixed(1)}%';
}

String analyticsMinutes(double value) {
  if (value < 1) {
    final seconds = (value * 60).round();
    return '${seconds}s';
  }
  final whole = value.floor();
  final tenths = ((value - whole) * 10).round();
  if (tenths == 0) return '${whole}m';
  return '${whole}m ${tenths * 6}s';
}

String analyticsCompact(int value) {
  if (value >= 10000) {
    return '${(value / 1000).toStringAsFixed(1)}k';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(2)}k';
  }
  return '$value';
}

String analyticsOrdinal(int value) {
  final mod100 = value % 100;
  if (mod100 >= 11 && mod100 <= 13) return '${value}th';
  return switch (value % 10) {
    1 => '${value}st',
    2 => '${value}nd',
    3 => '${value}rd',
    _ => '${value}th',
  };
}

String analyticsHourLabel(double hour) {
  final whole = hour.floor();
  final suffix = whole >= 12 ? 'PM' : 'AM';
  final display = whole % 12 == 0 ? 12 : whole % 12;
  return '$display $suffix';
}
