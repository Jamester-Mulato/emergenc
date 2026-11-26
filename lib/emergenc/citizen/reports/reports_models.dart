import '../../models/ec_models.dart';

enum ReportStatusFilter {
  all,
  active,
  sent,
  resolved,
  sms;

  String get label => switch (this) {
    ReportStatusFilter.all => 'All',
    ReportStatusFilter.active => 'Active',
    ReportStatusFilter.sent => 'Sent',
    ReportStatusFilter.resolved => 'Closed',
    ReportStatusFilter.sms => 'SMS',
  };

  bool matches(EcReport report) => switch (this) {
    ReportStatusFilter.all => true,
    ReportStatusFilter.active => report.status != EcReportStatus.resolved,
    ReportStatusFilter.sent => report.status == EcReportStatus.sent,
    ReportStatusFilter.resolved => report.status == EcReportStatus.resolved,
    ReportStatusFilter.sms => report.channel == EcChannel.sms,
  };
}

enum ReportSort { newest, oldest, severity, office }

extension ReportSortX on ReportSort {
  String get label => switch (this) {
    ReportSort.newest => 'Newest first',
    ReportSort.oldest => 'Oldest first',
    ReportSort.severity => 'Most severe first',
    ReportSort.office => 'Hospital name',
  };

  String get hint => switch (this) {
    ReportSort.newest => 'Latest activity at the top',
    ReportSort.oldest => 'Oldest report first',
    ReportSort.severity => 'Critical before major and minor',
    ReportSort.office => 'Group by the receiving hospital',
  };
}

enum ReportInsightRange { week, month, quarter }

extension ReportInsightRangeX on ReportInsightRange {
  String get label => switch (this) {
    ReportInsightRange.week => '7d',
    ReportInsightRange.month => '30d',
    ReportInsightRange.quarter => '90d',
  };

  List<double> get reports => switch (this) {
    ReportInsightRange.week => const [4, 6, 5, 8, 7, 9, 6],
    ReportInsightRange.month => const [18, 24, 21, 30, 26, 34, 28],
    ReportInsightRange.quarter => const [62, 74, 70, 88, 81, 96, 90],
  };

  List<double> get resolved => switch (this) {
    ReportInsightRange.week => const [3, 5, 4, 7, 6, 8, 5],
    ReportInsightRange.month => const [14, 20, 18, 26, 22, 30, 25],
    ReportInsightRange.quarter => const [52, 64, 61, 78, 72, 86, 81],
  };

  String get caption => switch (this) {
    ReportInsightRange.week => 'Requests vs closed · last 7 days',
    ReportInsightRange.month => 'Requests vs closed · last 30 days',
    ReportInsightRange.quarter => 'Requests vs closed · last 90 days',
  };
}

class ReportFilters {
  const ReportFilters({
    this.status = ReportStatusFilter.all,
    this.severity,
    this.cluster,
    this.query = '',
    this.sort = ReportSort.newest,
    this.onlyEscalated = false,
    this.onlyWithUpdates = false,
  });

  final ReportStatusFilter status;
  final EcSeverity? severity;
  final EcCluster? cluster;
  final String query;
  final ReportSort sort;
  final bool onlyEscalated;
  final bool onlyWithUpdates;

  bool get isDefault =>
      status == ReportStatusFilter.all &&
      severity == null &&
      cluster == null &&
      query.trim().isEmpty &&
      sort == ReportSort.newest &&
      !onlyEscalated &&
      !onlyWithUpdates;

  int get activeCount {
    var count = 0;
    if (status != ReportStatusFilter.all) count++;
    if (severity != null) count++;
    if (cluster != null) count++;
    if (query.trim().isNotEmpty) count++;
    if (onlyEscalated) count++;
    if (onlyWithUpdates) count++;
    return count;
  }

  ReportFilters copyWith({
    ReportStatusFilter? status,
    EcSeverity? severity,
    EcCluster? cluster,
    String? query,
    ReportSort? sort,
    bool? onlyEscalated,
    bool? onlyWithUpdates,
    bool clearSeverity = false,
    bool clearCluster = false,
  }) {
    return ReportFilters(
      status: status ?? this.status,
      severity: clearSeverity ? null : (severity ?? this.severity),
      cluster: clearCluster ? null : (cluster ?? this.cluster),
      query: query ?? this.query,
      sort: sort ?? this.sort,
      onlyEscalated: onlyEscalated ?? this.onlyEscalated,
      onlyWithUpdates: onlyWithUpdates ?? this.onlyWithUpdates,
    );
  }

  ReportFilters cleared() => const ReportFilters();

  bool matches(EcReport report) {
    if (!status.matches(report)) return false;
    if (severity != null && report.severity != severity) return false;
    if (cluster != null && report.cluster != cluster) return false;
    if (onlyEscalated && !report.escalated) return false;
    if (onlyWithUpdates && report.updates.isEmpty) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return report.type.toLowerCase().contains(q) ||
        report.id.toLowerCase().contains(q) ||
        report.barangay.toLowerCase().contains(q) ||
        report.place.toLowerCase().contains(q) ||
        report.primary.toLowerCase().contains(q) ||
        report.note.toLowerCase().contains(q);
  }

  int compare(EcReport a, EcReport b) {
    switch (sort) {
      case ReportSort.newest:
        return b.sentAt.compareTo(a.sentAt);
      case ReportSort.oldest:
        return a.sentAt.compareTo(b.sentAt);
      case ReportSort.severity:
        return a.severity.index.compareTo(b.severity.index);
      case ReportSort.office:
        return a.primary.toLowerCase().compareTo(b.primary.toLowerCase());
    }
  }
}

class ReportGroup {
  const ReportGroup({required this.label, required this.reports});

  final String label;
  final List<EcReport> reports;
}

class ReportMetrics {
  const ReportMetrics({
    required this.total,
    required this.active,
    required this.resolved,
    required this.sent,
    required this.escalated,
    required this.acknowledged,
    required this.withUpdates,
    required this.media,
  });

  final int total;
  final int active;
  final int resolved;
  final int sent;
  final int escalated;
  final int acknowledged;
  final int withUpdates;
  final int media;

  double get resolutionRate => total == 0 ? 0 : resolved / total;
  double get acknowledgmentRate => total == 0 ? 0 : acknowledged / total;

  factory ReportMetrics.from(List<EcReport> reports) {
    var active = 0;
    var resolved = 0;
    var sent = 0;
    var escalated = 0;
    var acknowledged = 0;
    var withUpdates = 0;
    var media = 0;
    for (final report in reports) {
      if (report.status == EcReportStatus.resolved) {
        resolved++;
      } else {
        active++;
      }
      if (report.status == EcReportStatus.sent) sent++;
      if (report.escalated) escalated++;
      if (report.acknowledged) acknowledged++;
      if (report.updates.isNotEmpty) withUpdates++;
      media += report.mediaCount;
    }
    return ReportMetrics(
      total: reports.length,
      active: active,
      resolved: resolved,
      sent: sent,
      escalated: escalated,
      acknowledged: acknowledged,
      withUpdates: withUpdates,
      media: media,
    );
  }
}

class ReportSample {
  ReportSample._();

  static const reportTrend = [4, 6, 5, 8, 7, 9, 6];
  static const resolvedTrend = [3, 5, 4, 7, 6, 8, 5];
  static const responseTrend = [7.2, 6.4, 5.8, 4.9, 5.2, 4.2, 4.0];

  static const statusLabels = ['Requested', 'Assigned', 'En route', 'Closed'];
  static const statusValues = [2.0, 3.0, 2.0, 4.0];
}

List<ReportGroup> groupReports(List<EcReport> reports) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final week = today.subtract(const Duration(days: 7));
  final todayItems = <EcReport>[];
  final weekItems = <EcReport>[];
  final older = <EcReport>[];
  for (final report in reports) {
    final day = DateTime(
      report.sentAt.year,
      report.sentAt.month,
      report.sentAt.day,
    );
    if (!day.isBefore(today)) {
      todayItems.add(report);
    } else if (!day.isBefore(week)) {
      weekItems.add(report);
    } else {
      older.add(report);
    }
  }
  return [
    if (todayItems.isNotEmpty) ReportGroup(label: 'Today', reports: todayItems),
    if (weekItems.isNotEmpty)
      ReportGroup(label: 'This week', reports: weekItems),
    if (older.isNotEmpty) ReportGroup(label: 'Earlier', reports: older),
  ];
}
