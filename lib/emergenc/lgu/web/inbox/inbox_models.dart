import 'package:flutter/material.dart';

import '../../../theme/ec_colors.dart';

// ---------------------------------------------------------------------------
// Office Inbox — domain vocabulary
//
// This module is deliberately self-contained. It mirrors the report language
// of the rest of EmergenC (clusters, severity, channels, status) but owns its
// queue state so the web inbox can be reviewed, extended and dropped into the
// LGU shell without wiring extra providers.
// ---------------------------------------------------------------------------

enum WebCluster { fire, medical, road, disaster, peace, welfare }

extension WebClusterX on WebCluster {
  String get label => switch (this) {
    WebCluster.fire => 'Fire & Rescue',
    WebCluster.medical => 'Medical',
    WebCluster.road => 'Road & Hazards',
    WebCluster.disaster => 'Disaster & Weather',
    WebCluster.peace => 'Peace & Order',
    WebCluster.welfare => 'Welfare & Protection',
  };

  String get short => switch (this) {
    WebCluster.fire => 'Fire',
    WebCluster.medical => 'Medical',
    WebCluster.road => 'Road',
    WebCluster.disaster => 'Disaster',
    WebCluster.peace => 'Peace',
    WebCluster.welfare => 'Welfare',
  };

  String get desk => switch (this) {
    WebCluster.fire => 'BFP Cabadbaran Fire Station',
    WebCluster.medical => 'City Health Office',
    WebCluster.road => 'City Engineering Office',
    WebCluster.disaster => 'CDRRMO Cabadbaran',
    WebCluster.peace => 'PNP Cabadbaran City Police Station',
    WebCluster.welfare => 'CSWDO Cabadbaran',
  };

  String get backup => switch (this) {
    WebCluster.fire => 'CDRRMO Cabadbaran',
    WebCluster.medical => 'RHU Cabadbaran',
    WebCluster.road => 'Traffic Management Office',
    WebCluster.disaster => 'Barangay DRRM',
    WebCluster.peace => 'Barangay Peacekeeping Team',
    WebCluster.welfare => 'PNP Women & Children Desk',
  };

  List<String> get support => switch (this) {
    WebCluster.fire => const ['CDRRMO', 'City Health / EMS', 'PNP Station'],
    WebCluster.medical => const [
      'RHU Cabadbaran',
      'City Hospital / EMS',
      'CDRRMO',
    ],
    WebCluster.road => const [
      'Traffic Management',
      'PNP Station',
      'Environment Office',
    ],
    WebCluster.disaster => const [
      'Barangay DRRM',
      'Bantay Dagat',
      'City Engineering',
    ],
    WebCluster.peace => const [
      'Barangay Peacekeepers',
      'CDRRMO',
      'City Health / EMS',
    ],
    WebCluster.welfare => const [
      'PNP Women & Children Desk',
      'Barangay Sanghan',
    ],
  };

  IconData get icon => switch (this) {
    WebCluster.fire => Icons.local_fire_department_rounded,
    WebCluster.medical => Icons.medical_services_rounded,
    WebCluster.road => Icons.traffic_rounded,
    WebCluster.disaster => Icons.thunderstorm_rounded,
    WebCluster.peace => Icons.shield_rounded,
    WebCluster.welfare => Icons.volunteer_activism_rounded,
  };

  Color get color => switch (this) {
    WebCluster.fire => EcColors.fire,
    WebCluster.medical => EcColors.med,
    WebCluster.road => EcColors.road,
    WebCluster.disaster => EcColors.disaster,
    WebCluster.peace => EcColors.peace,
    WebCluster.welfare => EcColors.welfare,
  };

  Color get soft => switch (this) {
    WebCluster.fire => EcColors.fireSoft,
    WebCluster.medical => EcColors.medSoft,
    WebCluster.road => EcColors.roadSoft,
    WebCluster.disaster => EcColors.disasterSoft,
    WebCluster.peace => EcColors.peaceSoft,
    WebCluster.welfare => EcColors.welfareSoft,
  };

  bool get restricted => this == WebCluster.welfare;

  bool get lifeThreatening =>
      this == WebCluster.fire ||
      this == WebCluster.medical ||
      this == WebCluster.peace;

  String get emojiHint => switch (this) {
    WebCluster.fire => 'BFP',
    WebCluster.medical => 'EMS',
    WebCluster.road => 'ENG',
    WebCluster.disaster => 'DRRM',
    WebCluster.peace => 'PNP',
    WebCluster.welfare => 'CSWDO',
  };
}

enum WebPriority { critical, major, minor }

extension WebPriorityX on WebPriority {
  String get label => switch (this) {
    WebPriority.critical => 'Critical',
    WebPriority.major => 'Major',
    WebPriority.minor => 'Minor',
  };

  String get short => switch (this) {
    WebPriority.critical => 'CRIT',
    WebPriority.major => 'MAJ',
    WebPriority.minor => 'MIN',
  };

  Color get color => switch (this) {
    WebPriority.critical => EcColors.red700,
    WebPriority.major => EcColors.amber800,
    WebPriority.minor => EcColors.emerald700,
  };

  Color get soft => switch (this) {
    WebPriority.critical => EcColors.redSoft,
    WebPriority.major => EcColors.amberSoft,
    WebPriority.minor => EcColors.emerald50,
  };

  Color get line => switch (this) {
    WebPriority.critical => EcColors.redLine,
    WebPriority.major => EcColors.amberLine,
    WebPriority.minor => EcColors.emerald200,
  };

  int get weight => switch (this) {
    WebPriority.critical => 0,
    WebPriority.major => 1,
    WebPriority.minor => 2,
  };

  IconData get icon => switch (this) {
    WebPriority.critical => Icons.priority_high_rounded,
    WebPriority.major => Icons.drag_handle_rounded,
    WebPriority.minor => Icons.low_priority_rounded,
  };
}

enum WebQueueStatus { newReport, acknowledged, inProgress, resolved, escalated }

extension WebQueueStatusX on WebQueueStatus {
  String get label => switch (this) {
    WebQueueStatus.newReport => 'New',
    WebQueueStatus.acknowledged => 'Acknowledged',
    WebQueueStatus.inProgress => 'In progress',
    WebQueueStatus.resolved => 'Resolved',
    WebQueueStatus.escalated => 'Escalated',
  };

  String get short => switch (this) {
    WebQueueStatus.newReport => 'New',
    WebQueueStatus.acknowledged => 'Ack',
    WebQueueStatus.inProgress => 'Working',
    WebQueueStatus.resolved => 'Closed',
    WebQueueStatus.escalated => 'Escalated',
  };

  String get helper => switch (this) {
    WebQueueStatus.newReport => 'Awaiting first acknowledgment',
    WebQueueStatus.acknowledged => 'Desk has taken ownership',
    WebQueueStatus.inProgress => 'Response asset is moving',
    WebQueueStatus.resolved => 'Closed with an outcome',
    WebQueueStatus.escalated => 'Backup desk is now primary',
  };

  Color get color => switch (this) {
    WebQueueStatus.newReport => EcColors.amber800,
    WebQueueStatus.acknowledged => EcColors.blue800,
    WebQueueStatus.inProgress => EcColors.blue,
    WebQueueStatus.resolved => EcColors.emerald700,
    WebQueueStatus.escalated => EcColors.red700,
  };

  Color get soft => switch (this) {
    WebQueueStatus.newReport => EcColors.amberSoft,
    WebQueueStatus.acknowledged => EcColors.blueSoft,
    WebQueueStatus.inProgress => EcColors.blueSoft,
    WebQueueStatus.resolved => EcColors.emerald100,
    WebQueueStatus.escalated => EcColors.redSoft,
  };

  IconData get icon => switch (this) {
    WebQueueStatus.newReport => Icons.fiber_new_rounded,
    WebQueueStatus.acknowledged => Icons.mark_email_read_rounded,
    WebQueueStatus.inProgress => Icons.local_shipping_rounded,
    WebQueueStatus.resolved => Icons.task_alt_rounded,
    WebQueueStatus.escalated => Icons.escalator_warning_rounded,
  };

  bool get isOpen => this != WebQueueStatus.resolved;
}

enum WebChannel { app, web, sms, messenger, phone, barangay }

extension WebChannelX on WebChannel {
  String get label => switch (this) {
    WebChannel.app => 'App',
    WebChannel.web => 'Web',
    WebChannel.sms => 'SMS',
    WebChannel.messenger => 'Messenger',
    WebChannel.phone => 'Phone',
    WebChannel.barangay => 'Barangay',
  };

  IconData get icon => switch (this) {
    WebChannel.app => Icons.smartphone_rounded,
    WebChannel.web => Icons.monitor_rounded,
    WebChannel.sms => Icons.sms_rounded,
    WebChannel.messenger => Icons.chat_bubble_rounded,
    WebChannel.phone => Icons.phone_rounded,
    WebChannel.barangay => Icons.groups_rounded,
  };

  Color get color => switch (this) {
    WebChannel.app => EcColors.emerald700,
    WebChannel.web => EcColors.blue800,
    WebChannel.sms => EcColors.amber800,
    WebChannel.messenger => EcColors.peace,
    WebChannel.phone => EcColors.violet,
    WebChannel.barangay => const Color(0xFF94511E),
  };

  String get verification => switch (this) {
    WebChannel.app => 'Signed-in account · demo',
    WebChannel.web => 'Web session · unverified',
    WebChannel.sms => 'Gateway number · unverified',
    WebChannel.messenger => 'Page message · unverified',
    WebChannel.phone => 'Caller-assisted intake',
    WebChannel.barangay => 'Barangay relay',
  };
}

enum WebTab { all, fresh, acknowledged, inProgress, resolved }

extension WebTabX on WebTab {
  String get label => switch (this) {
    WebTab.all => 'All reports',
    WebTab.fresh => 'New',
    WebTab.acknowledged => 'Acknowledged',
    WebTab.inProgress => 'In progress',
    WebTab.resolved => 'Resolved',
  };

  String get shortLabel => switch (this) {
    WebTab.all => 'All',
    WebTab.fresh => 'New',
    WebTab.acknowledged => 'Ack',
    WebTab.inProgress => 'Working',
    WebTab.resolved => 'Resolved',
  };

  IconData get icon => switch (this) {
    WebTab.all => Icons.inbox_rounded,
    WebTab.fresh => Icons.fiber_new_rounded,
    WebTab.acknowledged => Icons.mark_email_read_rounded,
    WebTab.inProgress => Icons.directions_run_rounded,
    WebTab.resolved => Icons.task_alt_rounded,
  };
}

enum WebSort { priority, newest, oldest, sla }

extension WebSortX on WebSort {
  String get label => switch (this) {
    WebSort.priority => 'Priority first',
    WebSort.newest => 'Newest first',
    WebSort.oldest => 'Oldest first',
    WebSort.sla => 'Closest to SLA',
  };

  IconData get icon => switch (this) {
    WebSort.priority => Icons.sort_rounded,
    WebSort.newest => Icons.south_rounded,
    WebSort.oldest => Icons.north_rounded,
    WebSort.sla => Icons.timer_rounded,
  };
}

enum WebDensity { comfortable, compact }

extension WebDensityX on WebDensity {
  String get label => switch (this) {
    WebDensity.comfortable => 'Comfortable',
    WebDensity.compact => 'Compact',
  };

  IconData get icon => switch (this) {
    WebDensity.comfortable => Icons.view_agenda_rounded,
    WebDensity.compact => Icons.view_headline_rounded,
  };
}

enum WebEventKind {
  report,
  routing,
  acknowledgment,
  field,
  privacy,
  resolution,
}

extension WebEventKindX on WebEventKind {
  IconData get icon => switch (this) {
    WebEventKind.report => Icons.add_comment_rounded,
    WebEventKind.routing => Icons.alt_route_rounded,
    WebEventKind.acknowledgment => Icons.mark_email_read_rounded,
    WebEventKind.field => Icons.radio_rounded,
    WebEventKind.privacy => Icons.lock_outline_rounded,
    WebEventKind.resolution => Icons.task_alt_rounded,
  };

  Color get color => switch (this) {
    WebEventKind.report => EcColors.emerald700,
    WebEventKind.routing => EcColors.blue800,
    WebEventKind.acknowledgment => EcColors.emerald600,
    WebEventKind.field => EcColors.amber800,
    WebEventKind.privacy => EcColors.violet,
    WebEventKind.resolution => EcColors.emerald700,
  };

  Color get soft => switch (this) {
    WebEventKind.report => EcColors.mint,
    WebEventKind.routing => EcColors.blueSoft,
    WebEventKind.acknowledgment => EcColors.emerald100,
    WebEventKind.field => EcColors.amberSoft,
    WebEventKind.privacy => EcColors.violetSoft,
    WebEventKind.resolution => EcColors.emerald100,
  };
}

// ---------------------------------------------------------------------------
// Timeline
// ---------------------------------------------------------------------------

class WebTimelineEvent {
  const WebTimelineEvent({
    required this.at,
    required this.actor,
    required this.text,
    this.role = '',
    this.kind = WebEventKind.field,
    this.demo = true,
  });

  final DateTime at;
  final String actor;
  final String text;
  final String role;
  final WebEventKind kind;
  final bool demo;

  String get timeLabel => webClock(at);
}

// ---------------------------------------------------------------------------
// Report
// ---------------------------------------------------------------------------

class WebInboxReport {
  WebInboxReport({
    required this.id,
    required this.cluster,
    required this.title,
    required this.barangay,
    required this.landmark,
    required this.priority,
    required this.status,
    required this.channel,
    required this.receivedAt,
    required this.note,
    required this.people,
    required this.reporter,
    required this.primaryOffice,
    required this.backupOffice,
    required this.supportOffices,
    required this.tags,
    required this.timeline,
    required this.ackTargetMinutes,
    required this.mapX,
    required this.mapY,
    required this.distanceKm,
    this.mediaCount = 0,
    this.anonymous = true,
    this.restricted = false,
    this.unread = true,
    this.escalated = false,
    this.assignedTo,
    this.acknowledgedAt,
    this.quickReplies = const [],
  });

  final String id;
  final WebCluster cluster;
  final String title;
  final String barangay;
  final String landmark;
  final WebPriority priority;
  WebQueueStatus status;
  final WebChannel channel;
  final DateTime receivedAt;
  final String note;
  final String people;
  final String reporter;
  final String primaryOffice;
  final String backupOffice;
  final List<String> supportOffices;
  final List<String> tags;
  final List<WebTimelineEvent> timeline;
  final int ackTargetMinutes;
  final double mapX;
  final double mapY;
  final double distanceKm;
  final int mediaCount;
  final bool anonymous;
  final bool restricted;
  bool unread;
  bool escalated;
  String? assignedTo;
  DateTime? acknowledgedAt;
  final List<String> quickReplies;

  String get place =>
      landmark.trim().isEmpty ? barangay : '$barangay · $landmark';

  String get compactPlace =>
      landmark.trim().isEmpty ? barangay : '$barangay, $landmark';

  String get office => assignedTo ?? primaryOffice;

  bool get isOpen => status.isOpen;

  bool get isFresh =>
      status == WebQueueStatus.newReport || status == WebQueueStatus.escalated;

  bool get needs911 =>
      priority == WebPriority.critical && cluster.lifeThreatening;

  bool get isRestricted => restricted || cluster.restricted;

  int get ageMinutes {
    final value = DateTime.now().difference(receivedAt).inMinutes;
    return value < 0 ? 0 : value;
  }

  String get ageLabel => webAge(receivedAt);

  int get ackRemainingMinutes => ackTargetMinutes - ageMinutes;

  double get ackProgress {
    if (ackTargetMinutes <= 0) return 1;
    return (ageMinutes / ackTargetMinutes).clamp(0.0, 1.0);
  }

  bool get ackOverdue => isFresh && ackRemainingMinutes < 0;

  String get ackLabel {
    if (!isFresh) {
      return status == WebQueueStatus.resolved ? 'Closed' : 'Acknowledged';
    }
    final remaining = ackRemainingMinutes;
    if (remaining < 0) return '${webDuration(-remaining)} over';
    return '${webDuration(remaining)} left';
  }

  String get privacyLabel {
    if (isRestricted) return 'Restricted desk';
    if (anonymous) return 'Anonymous by default';
    return 'Contact shared';
  }

  String get peopleLabel => people;

  String get reporterLabel {
    if (isRestricted) return 'Identity withheld';
    if (anonymous) return 'Anonymous resident';
    return reporter;
  }

  String get timelineLead {
    if (timeline.isEmpty) return 'No updates yet';
    return timeline.first.text;
  }

  String get routingSummary =>
      '$primaryOffice · ${supportOffices.length} supporting desks';

  void markAcknowledged({String by = 'You · BFP desk'}) {
    status = WebQueueStatus.acknowledged;
    acknowledgedAt = DateTime.now();
    unread = false;
    timeline.insert(
      0,
      WebTimelineEvent(
        at: DateTime.now(),
        actor: by,
        role: 'Acknowledgment',
        kind: WebEventKind.acknowledgment,
        text: 'Acknowledged in the office inbox. Resident sees that a desk has taken ownership.',
      ),
    );
  }

  void markEscalated(String reason) {
    status = WebQueueStatus.escalated;
    escalated = true;
    unread = false;
    timeline.insert(
      0,
      WebTimelineEvent(
        at: DateTime.now(),
        actor: 'You · BFP desk',
        role: 'Escalation',
        kind: WebEventKind.routing,
        text: 'Escalated to $backupOffice. Reason: $reason',
      ),
    );
  }

  void markResolved(String note) {
    status = WebQueueStatus.resolved;
    unread = false;
    timeline.insert(
      0,
      WebTimelineEvent(
        at: DateTime.now(),
        actor: 'You · BFP desk',
        role: 'Resolution',
        kind: WebEventKind.resolution,
        text: note.trim().isEmpty
            ? 'Closed with no additional note. Outcome visible to the resident.'
            : note.trim(),
      ),
    );
  }

  void addReply(String text) {
    unread = false;
    timeline.insert(
      0,
      WebTimelineEvent(
        at: DateTime.now(),
        actor: 'You · BFP desk',
        role: 'Office update',
        kind: WebEventKind.field,
        text: text,
      ),
    );
  }

  void assign(String office) {
    assignedTo = office;
    unread = false;
    timeline.insert(
      0,
      WebTimelineEvent(
        at: DateTime.now(),
        actor: 'You · BFP desk',
        role: 'Assignment',
        kind: WebEventKind.routing,
        text: 'Assigned to $office for action.',
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Derived queue numbers
// ---------------------------------------------------------------------------

class WebQueueStats {
  const WebQueueStats({
    required this.total,
    required this.fresh,
    required this.acknowledged,
    required this.inProgress,
    required this.resolved,
    required this.escalated,
    required this.criticalOpen,
    required this.overdue,
    required this.oldestOpenMinutes,
    required this.todayTotal,
  });

  final int total;
  final int fresh;
  final int acknowledged;
  final int inProgress;
  final int resolved;
  final int escalated;
  final int criticalOpen;
  final int overdue;
  final int oldestOpenMinutes;
  final int todayTotal;

  static WebQueueStats of(List<WebInboxReport> reports) {
    var fresh = 0;
    var acknowledged = 0;
    var inProgress = 0;
    var resolved = 0;
    var escalated = 0;
    var criticalOpen = 0;
    var overdue = 0;
    var oldest = 0;
    var today = 0;
    final now = DateTime.now();
    for (final report in reports) {
      switch (report.status) {
        case WebQueueStatus.newReport:
          fresh++;
        case WebQueueStatus.escalated:
          fresh++;
          escalated++;
        case WebQueueStatus.acknowledged:
          acknowledged++;
        case WebQueueStatus.inProgress:
          inProgress++;
        case WebQueueStatus.resolved:
          resolved++;
      }
      if (report.isOpen && report.priority == WebPriority.critical) {
        criticalOpen++;
      }
      if (report.ackOverdue) overdue++;
      if (report.isOpen && report.ageMinutes > oldest) {
        oldest = report.ageMinutes;
      }
      final difference = now.difference(report.receivedAt);
      if (difference.inHours < 24) today++;
    }
    return WebQueueStats(
      total: reports.length,
      fresh: fresh,
      acknowledged: acknowledged,
      inProgress: inProgress,
      resolved: resolved,
      escalated: escalated,
      criticalOpen: criticalOpen,
      overdue: overdue,
      oldestOpenMinutes: oldest,
      todayTotal: today,
    );
  }

  int countFor(WebTab tab) => switch (tab) {
    WebTab.all => total,
    WebTab.fresh => fresh,
    WebTab.acknowledged => acknowledged,
    WebTab.inProgress => inProgress,
    WebTab.resolved => resolved,
  };

  double get resolvedShare => total == 0 ? 0 : resolved / total;

  double get ownershipShare {
    if (total == 0) return 0;
    return (acknowledged + inProgress + resolved) / total;
  }

  double get overdueShare => total == 0 ? 0 : overdue / total;

  String get oldestLabel => webDuration(oldestOpenMinutes);
}

// ---------------------------------------------------------------------------
// Filter model
// ---------------------------------------------------------------------------

class WebInboxFilter {
  const WebInboxFilter({
    this.tab = WebTab.all,
    this.cluster,
    this.priority,
    this.channel,
    this.query = '',
    this.sort = WebSort.priority,
  });

  final WebTab tab;
  final WebCluster? cluster;
  final WebPriority? priority;
  final WebChannel? channel;
  final String query;
  final WebSort sort;

  WebInboxFilter copyWith({
    WebTab? tab,
    Object? cluster = _unset,
    Object? priority = _unset,
    Object? channel = _unset,
    String? query,
    WebSort? sort,
  }) {
    return WebInboxFilter(
      tab: tab ?? this.tab,
      cluster: cluster == _unset ? this.cluster : cluster as WebCluster?,
      priority: priority == _unset ? this.priority : priority as WebPriority?,
      channel: channel == _unset ? this.channel : channel as WebChannel?,
      query: query ?? this.query,
      sort: sort ?? this.sort,
    );
  }

  int get activeCount {
    var count = 0;
    if (cluster != null) count++;
    if (priority != null) count++;
    if (channel != null) count++;
    if (query.trim().isNotEmpty) count++;
    return count;
  }

  bool get hasFilters => activeCount > 0;

  bool matches(WebInboxReport report) {
    final tabMatch = switch (tab) {
      WebTab.all => true,
      WebTab.fresh => report.isFresh,
      WebTab.acknowledged => report.status == WebQueueStatus.acknowledged,
      WebTab.inProgress => report.status == WebQueueStatus.inProgress,
      WebTab.resolved => report.status == WebQueueStatus.resolved,
    };
    if (!tabMatch) return false;
    if (cluster != null && report.cluster != cluster) return false;
    if (priority != null && report.priority != priority) return false;
    if (channel != null && report.channel != channel) return false;
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      final haystack = [
        report.id,
        report.title,
        report.barangay,
        report.landmark,
        report.cluster.label,
        report.primaryOffice,
        report.backupOffice,
        report.reporter,
        report.tags.join(' '),
        report.note,
      ].join(' ').toLowerCase();
      if (!haystack.contains(needle)) return false;
    }
    return true;
  }

  List<WebInboxReport> apply(List<WebInboxReport> source) {
    final result = source.where(matches).toList();
    result.sort(_compare);
    return result;
  }

  int _compare(WebInboxReport a, WebInboxReport b) {
    switch (sort) {
      case WebSort.newest:
        return b.receivedAt.compareTo(a.receivedAt);
      case WebSort.oldest:
        return a.receivedAt.compareTo(b.receivedAt);
      case WebSort.sla:
        final aValue = a.isFresh ? a.ackRemainingMinutes : 99999;
        final bValue = b.isFresh ? b.ackRemainingMinutes : 99999;
        return aValue.compareTo(bValue);
      case WebSort.priority:
        final priority = a.priority.weight.compareTo(b.priority.weight);
        if (priority != 0) return priority;
        final openA = a.isOpen ? 0 : 1;
        final openB = b.isOpen ? 0 : 1;
        if (openA != openB) return openA.compareTo(openB);
        return b.receivedAt.compareTo(a.receivedAt);
    }
  }
}

const Object _unset = Object();

// ---------------------------------------------------------------------------
// Formatting helpers (shared by the inbox files)
// ---------------------------------------------------------------------------

String webClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String webAge(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 45) return 'just now';
  if (diff.inMinutes < 1) return '${diff.inSeconds}s ago';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${time.month}/${time.day}';
}

String webDuration(int minutes) {
  if (minutes < 0) minutes = 0;
  if (minutes < 60) return '${minutes}m';
  final hours = minutes ~/ 60;
  final remainder = minutes % 60;
  if (hours < 24) {
    return remainder == 0 ? '${hours}h' : '${hours}h ${remainder}m';
  }
  final days = hours ~/ 24;
  final hourRemainder = hours % 24;
  return hourRemainder == 0 ? '${days}d' : '${days}d ${hourRemainder}h';
}

String webTimer(int minutes) {
  final safe = minutes < 0 ? 0 : minutes;
  final hours = safe ~/ 60;
  final mins = safe % 60;
  return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
}

String webInitials(String value) {
  final words = value
      .replaceAll(RegExp(r'[^A-Za-z0-9 ]'), ' ')
      .split(' ')
      .where((word) => word.trim().isNotEmpty)
      .toList();
  if (words.isEmpty) return '??';
  if (words.length == 1) {
    final word = words.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${words.first[0]}${words[1][0]}'.toUpperCase();
}

String webCount(int value, String singular, [String? plural]) {
  final word = value == 1 ? singular : (plural ?? '${singular}s');
  return '$value $word';
}

String webPercent(double value) => '${(value.clamp(0, 1) * 100).round()}%';

String webDateStamp(DateTime time) {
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
  return '${months[time.month - 1]} ${time.day}, ${time.year}';
}

String webTodayLabel() {
  final now = DateTime.now();
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return '${weekdays[now.weekday - 1]} · ${webClock(now)}';
}

// ---------------------------------------------------------------------------
// Sample queue — demo data only. 911 remains the first line.
// ---------------------------------------------------------------------------

class WebInboxSeed {
  WebInboxSeed._();

  static List<WebInboxReport> reports() {
    final now = DateTime.now();

    WebTimelineEvent event(
      int minutesAgo,
      String actor,
      String text, {
      String role = '',
      WebEventKind kind = WebEventKind.field,
    }) {
      return WebTimelineEvent(
        at: now.subtract(Duration(minutes: minutesAgo)),
        actor: actor,
        role: role,
        text: text,
        kind: kind,
      );
    }

    return [
      WebInboxReport(
        id: 'EMC-2408',
        cluster: WebCluster.fire,
        title: 'Building fire',
        barangay: 'Poblacion 2',
        landmark: 'near the covered court',
        priority: WebPriority.critical,
        status: WebQueueStatus.newReport,
        channel: WebChannel.app,
        receivedAt: now.subtract(const Duration(minutes: 4)),
        note: 'Smoke coming from the second floor. People may still be inside. Reporter moved to the plaza and is waving responders toward the alley beside the court.',
        people: '6+ people',
        reporter: 'Anonymous resident',
        primaryOffice: 'BFP Cabadbaran Fire Station',
        backupOffice: 'CDRRMO Cabadbaran',
        supportOffices: const ['City Health / EMS', 'PNP Station', 'CDRRMO'],
        tags: const ['Structure', 'Possible occupants', 'Photo attached'],
        ackTargetMinutes: 5,
        mapX: .34,
        mapY: .38,
        distanceKm: .8,
        mediaCount: 2,
        quickReplies: const [
          'Crew dispatched. Keep the alley clear.',
          'Is everyone out of the building?',
          'Move to the plaza and wait for BFP.',
        ],
        timeline: [
          event(
            4,
            'Resident',
            'Report received from the EmergenC app with two photos. 911 was shown first in the report flow.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            3,
            'Routing engine',
            'Auto-routed to BFP Cabadbaran as primary. EMS, PNP and CDRRMO added as supporting desks.',
            role: 'Routing',
            kind: WebEventKind.routing,
          ),
          event(
            2,
            'System',
            'Acknowledgment target set to 5 minutes by the LGU routing matrix.',
            role: 'Timer',
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2407',
        cluster: WebCluster.road,
        title: 'Vehicular crash',
        barangay: 'Sanghan',
        landmark: 'national highway',
        priority: WebPriority.critical,
        status: WebQueueStatus.newReport,
        channel: WebChannel.sms,
        receivedAt: now.subtract(const Duration(minutes: 7)),
        note: 'Two motorcycles involved. One rider is on the pavement and not moving. Traffic is backing up on the northbound lane.',
        people: '3 people',
        reporter: 'SMS sender · withheld',
        primaryOffice: 'City Engineering Office',
        backupOffice: 'Traffic Management Office',
        supportOffices: const ['PNP Station', 'City Health / EMS', 'CDRRMO'],
        tags: const ['Road crash', 'Injury reported', 'Lane blocked'],
        ackTargetMinutes: 5,
        mapX: .61,
        mapY: .57,
        distanceKm: 1.4,
        quickReplies: const [
          'EMS is being notified. Do not move the rider.',
          'Keep headlights on and stand clear of the lane.',
          'Traffic team is on the way.',
        ],
        timeline: [
          event(
            7,
            'SMS gateway',
            'Short SMS received through the 0917 demo gateway. Location is approximate to the highway segment.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            6,
            'Routing engine',
            'Routed to City Engineering with Traffic Management, PNP and EMS copied.',
            role: 'Routing',
            kind: WebEventKind.routing,
          ),
          event(
            5,
            'System',
            'Reporter did not share a name. Reply will be sent by SMS.',
            role: 'Privacy',
            kind: WebEventKind.privacy,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2406',
        cluster: WebCluster.medical,
        title: 'Medical emergency',
        barangay: 'Poblacion 9',
        landmark: 'near the city gym',
        priority: WebPriority.major,
        status: WebQueueStatus.newReport,
        channel: WebChannel.phone,
        receivedAt: now.subtract(const Duration(minutes: 10)),
        note: 'Caller-assisted intake. An elder needs help near the gym entrance. Caller did not give a name and asked for a quiet response.',
        people: '1 person',
        reporter: 'Caller · unnamed',
        primaryOffice: 'City Health Office',
        backupOffice: 'RHU Cabadbaran',
        supportOffices: const ['City Hospital / EMS', 'CDRRMO'],
        tags: const ['Caller assisted', 'Elder', 'No name shared'],
        ackTargetMinutes: 12,
        mapX: .47,
        mapY: .46,
        distanceKm: 1.1,
        quickReplies: const [
          'EMS is on the way. Please stay with the patient.',
          'Can you tell us if the patient is conscious?',
          'A health worker will meet you at the gym entrance.',
        ],
        timeline: [
          event(
            10,
            'Operator',
            'Phone intake created by the duty operator. Caller declined to leave a name.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            9,
            'Routing engine',
            'Routed to City Health Office with RHU and EMS as support.',
            role: 'Routing',
            kind: WebEventKind.routing,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2404',
        cluster: WebCluster.disaster,
        title: 'Flooding near riverside homes',
        barangay: 'Bay-ang',
        landmark: 'riverside',
        priority: WebPriority.major,
        status: WebQueueStatus.escalated,
        channel: WebChannel.messenger,
        receivedAt: now.subtract(const Duration(minutes: 24)),
        note: 'Water is rising near the riverside homes. Six households are moving belongings to higher ground. No injuries reported yet.',
        people: '6 households',
        reporter: 'Barangay relay',
        primaryOffice: 'CDRRMO Cabadbaran',
        backupOffice: 'Barangay DRRM',
        supportOffices: const ['Bantay Dagat', 'City Engineering'],
        tags: const ['Rising water', 'Evacuation watch', 'Escalated'],
        ackTargetMinutes: 15,
        mapX: .41,
        mapY: .72,
        distanceKm: 2.1,
        escalated: true,
        quickReplies: const [
          'Evacuation team is being dispatched.',
          'Move to the barangay hall if the water keeps rising.',
          'Keep children away from the riverbank.',
        ],
        timeline: [
          event(
            24,
            'Barangay Sanghan relay',
            'Report relayed through Messenger by the barangay duty desk.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            19,
            'CDRRMO',
            'CDRRMO acknowledged the relay and asked for a household count.',
            role: 'Field',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            8,
            'CDRRMO',
            'Escalated to Barangay DRRM because the riverside access road is impassable.',
            role: 'Escalation',
            kind: WebEventKind.routing,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2402',
        cluster: WebCluster.fire,
        title: 'Grass fire',
        barangay: 'Comagascas',
        landmark: 'near the school',
        priority: WebPriority.major,
        status: WebQueueStatus.acknowledged,
        channel: WebChannel.messenger,
        receivedAt: now.subtract(const Duration(minutes: 18)),
        note: 'Field fire behind the school fence. One photo attached. Wind is pushing the smoke toward the classrooms.',
        people: 'No one affected',
        reporter: 'School guard',
        primaryOffice: 'BFP Cabadbaran Fire Station',
        backupOffice: 'CDRRMO Cabadbaran',
        supportOffices: const ['Barangay DRRM', 'City Health / EMS'],
        tags: const ['Grass fire', 'School nearby', 'Photo attached'],
        ackTargetMinutes: 10,
        mapX: .68,
        mapY: .31,
        distanceKm: 1.9,
        mediaCount: 1,
        acknowledgedAt: now.subtract(const Duration(minutes: 13)),
        quickReplies: const [
          'A crew is on the way. Keep students indoors.',
          'Is the gate open for the fire truck?',
          'Please stay behind the fence.',
        ],
        timeline: [
          event(
            18,
            'School guard',
            'Messenger report received with one photo of smoke behind the fence.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            13,
            'BFP desk',
            'Acknowledged by the BFP duty officer. Crew being assembled.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2399',
        cluster: WebCluster.peace,
        title: 'Suspicious activity',
        barangay: 'Poblacion 6',
        landmark: 'near the public market',
        priority: WebPriority.minor,
        status: WebQueueStatus.acknowledged,
        channel: WebChannel.app,
        receivedAt: now.subtract(const Duration(minutes: 38)),
        note: 'A group is repeatedly checking parked motorcycles near the market side entrance. No confrontation reported.',
        people: 'No one affected',
        reporter: 'Market vendor',
        primaryOffice: 'PNP Cabadbaran City Police Station',
        backupOffice: 'Barangay Peacekeeping Team',
        supportOffices: const ['Barangay Peacekeepers', 'CDRRMO'],
        tags: const ['Prevention', 'Market area', 'No confrontation'],
        ackTargetMinutes: 20,
        mapX: .55,
        mapY: .43,
        distanceKm: 1.3,
        anonymous: false,
        acknowledgedAt: now.subtract(const Duration(minutes: 25)),
        quickReplies: const [
          'A patrol is being sent to check the area.',
          'Please keep a safe distance and observe.',
          'Thank you for reporting this early.',
        ],
        timeline: [
          event(
            38,
            'Market vendor',
            'App report received. Reporter shared a contact number with the desk.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            25,
            'PNP desk',
            'Acknowledged. Patrol route adjusted to pass the market entrance.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2398',
        cluster: WebCluster.fire,
        title: 'Rescue needed',
        barangay: 'Bay-ang',
        landmark: 'riverside',
        priority: WebPriority.critical,
        status: WebQueueStatus.inProgress,
        channel: WebChannel.app,
        receivedAt: now.subtract(const Duration(minutes: 32)),
        note: 'Rising water. Six or more people are stranded on a roof deck. A rescue asset has been requested and the barangay access road is flooded.',
        people: '6+ people',
        reporter: 'Anonymous resident',
        primaryOffice: 'BFP Cabadbaran Fire Station',
        backupOffice: 'CDRRMO Cabadbaran',
        supportOffices: const ['CDRRMO', 'Barangay DRRM', 'Bantay Dagat'],
        tags: const ['Water rescue', 'Stranded', 'Asset requested'],
        ackTargetMinutes: 5,
        mapX: .36,
        mapY: .74,
        distanceKm: 2.4,
        acknowledgedAt: now.subtract(const Duration(minutes: 27)),
        quickReplies: const [
          'Rescue team is en route. Stay on higher ground.',
          'How many people are with you?',
          'Wave a light toward the river if you can do so safely.',
        ],
        timeline: [
          event(
            32,
            'Resident',
            'App report received with an approximate riverside pin.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            27,
            'BFP desk',
            'Acknowledged and escalated to CDRRMO for a water rescue asset.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            12,
            'CDRRMO',
            'Rescue team en route. Keep everyone on higher ground. Demo update.',
            role: 'Field',
            kind: WebEventKind.field,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2395',
        cluster: WebCluster.welfare,
        title: 'Missing child',
        barangay: 'Sanghan',
        landmark: 'safe location withheld',
        priority: WebPriority.critical,
        status: WebQueueStatus.inProgress,
        channel: WebChannel.messenger,
        receivedAt: now.subtract(const Duration(minutes: 57)),
        note: 'Restricted case. Details visible to CSWDO and PNP WCPD only. A child was reported missing near the barangay hall; the family asked for a quiet response.',
        people: '1 child',
        reporter: 'Identity withheld',
        primaryOffice: 'CSWDO Cabadbaran',
        backupOffice: 'PNP Women & Children Desk',
        supportOffices: const ['Barangay Sanghan', 'PNP WCPD'],
        tags: const ['Restricted', 'Missing child', 'Quiet response'],
        ackTargetMinutes: 10,
        mapX: .58,
        mapY: .62,
        distanceKm: 1.7,
        restricted: true,
        acknowledgedAt: now.subtract(const Duration(minutes: 49)),
        quickReplies: const [
          'A case worker is being assigned.',
          'Please stay at the barangay hall with the family.',
          'Do not share photos on public channels.',
        ],
        timeline: [
          event(
            57,
            'Messenger relay',
            'Restricted report received. Access limited to CSWDO and PNP WCPD.',
            role: 'Privacy',
            kind: WebEventKind.privacy,
          ),
          event(
            49,
            'CSWDO desk',
            'Acknowledged by the duty social worker. Case number withheld from the general queue.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            21,
            'PNP WCPD',
            'WCPD officer looped in. A quiet verification is underway.',
            role: 'Field',
            kind: WebEventKind.field,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2392',
        cluster: WebCluster.road,
        title: 'Power line down',
        barangay: 'Poblacion 5',
        landmark: 'corner Rizal Street',
        priority: WebPriority.major,
        status: WebQueueStatus.newReport,
        channel: WebChannel.web,
        receivedAt: now.subtract(const Duration(minutes: 26)),
        note: 'A low-hanging cable is sparking near the corner. Residents have moved back but tricycle drivers are still passing underneath.',
        people: 'No one affected',
        reporter: 'Web visitor',
        primaryOffice: 'City Engineering Office',
        backupOffice: 'Traffic Management Office',
        supportOffices: const ['PNP Station', 'BFP Cabadbaran'],
        tags: const ['Electrical hazard', 'Road blocked', 'Web report'],
        ackTargetMinutes: 15,
        mapX: .44,
        mapY: .52,
        distanceKm: .9,
        quickReplies: const [
          'Keep everyone at least 10 meters away.',
          'The utility team has been notified.',
          'Do not touch the cable or any nearby fence.',
        ],
        timeline: [
          event(
            26,
            'Web visitor',
            'Public web form submitted without an account. Contact field left blank.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            25,
            'Routing engine',
            'Routed to City Engineering with PNP and BFP for traffic and fire risk.',
            role: 'Routing',
            kind: WebEventKind.routing,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2388',
        cluster: WebCluster.welfare,
        title: 'Domestic violence concern',
        barangay: 'Poblacion 1',
        landmark: 'address withheld',
        priority: WebPriority.critical,
        status: WebQueueStatus.acknowledged,
        channel: WebChannel.phone,
        receivedAt: now.subtract(const Duration(minutes: 48)),
        note: 'Restricted case. Caller-assisted intake. The caller asked not to send a uniformed vehicle to the front of the house.',
        people: '2 people',
        reporter: 'Identity withheld',
        primaryOffice: 'CSWDO Cabadbaran',
        backupOffice: 'PNP Women & Children Desk',
        supportOffices: const ['PNP WCPD', 'Barangay Sanghan'],
        tags: const ['Restricted', 'Quiet response', 'Caller assisted'],
        ackTargetMinutes: 10,
        mapX: .52,
        mapY: .35,
        distanceKm: 1.2,
        restricted: true,
        acknowledgedAt: now.subtract(const Duration(minutes: 39)),
        quickReplies: const [
          'A social worker will call you privately.',
          'If anyone is in immediate danger, call 911.',
          'We will not send a marked vehicle.',
        ],
        timeline: [
          event(
            48,
            'Operator',
            'Restricted phone intake. Caller identity kept out of the general queue.',
            role: 'Privacy',
            kind: WebEventKind.privacy,
          ),
          event(
            39,
            'CSWDO desk',
            'Acknowledged. Case worker assigned for a discreet follow-up.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2390',
        cluster: WebCluster.fire,
        title: 'Building fire',
        barangay: 'Del Pilar',
        landmark: 'market area',
        priority: WebPriority.major,
        status: WebQueueStatus.inProgress,
        channel: WebChannel.web,
        receivedAt: now.subtract(const Duration(minutes: 51)),
        note: 'Commercial building. No injuries reported. Smoke visible from the second-floor windows. The rear service lane is clear for a truck.',
        people: 'No one affected',
        reporter: 'Building tenant',
        primaryOffice: 'BFP Cabadbaran Fire Station',
        backupOffice: 'CDRRMO Cabadbaran',
        supportOffices: const ['PNP Station', 'City Health / EMS'],
        tags: const ['Commercial', 'Smoke visible', 'Lane clear'],
        ackTargetMinutes: 10,
        mapX: .63,
        mapY: .66,
        distanceKm: 1.8,
        mediaCount: 1,
        anonymous: false,
        acknowledgedAt: now.subtract(const Duration(minutes: 44)),
        quickReplies: const [
          'Crew is on scene. Please keep the frontage clear.',
          'Is the rear service lane still open?',
          'No injuries reported so far.',
        ],
        timeline: [
          event(
            51,
            'Building tenant',
            'Web report submitted with one photo from the street.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            44,
            'BFP desk',
            'Acknowledged and assigned to the duty crew. Rear lane confirmed clear.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            18,
            'BFP crew',
            'Crew on scene. Fire contained to one storage room. Demo update.',
            role: 'Field',
            kind: WebEventKind.field,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2384',
        cluster: WebCluster.disaster,
        title: 'Flooded underpass',
        barangay: 'Katugasan',
        landmark: 'national road underpass',
        priority: WebPriority.major,
        status: WebQueueStatus.newReport,
        channel: WebChannel.barangay,
        receivedAt: now.subtract(const Duration(minutes: 31)),
        note: 'Knee-deep water in the underpass. One tricycle stalled in the middle. The barangay team is asking for a pump and traffic control.',
        people: '2 people',
        reporter: 'Barangay Katugasan',
        primaryOffice: 'CDRRMO Cabadbaran',
        backupOffice: 'Barangay DRRM',
        supportOffices: const ['City Engineering', 'Traffic Management'],
        tags: const ['Flooding', 'Vehicle stalled', 'Barangay relay'],
        ackTargetMinutes: 15,
        mapX: .72,
        mapY: .49,
        distanceKm: 2.7,
        anonymous: false,
        quickReplies: const [
          'A pump team is being dispatched.',
          'Please stop tricycles from entering the underpass.',
          'Is anyone trapped in the stalled vehicle?',
        ],
        timeline: [
          event(
            31,
            'Barangay Katugasan',
            'Barangay desk relayed the report through the office inbox.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            29,
            'Routing engine',
            'Routed to CDRRMO with Engineering and Traffic Management for the underpass.',
            role: 'Routing',
            kind: WebEventKind.routing,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2381',
        cluster: WebCluster.road,
        title: 'Fallen tree',
        barangay: 'Comagascas',
        landmark: 'farm-to-market road',
        priority: WebPriority.minor,
        status: WebQueueStatus.resolved,
        channel: WebChannel.app,
        receivedAt: now.subtract(const Duration(hours: 3, minutes: 12)),
        note: 'Road partly blocked by a fallen tree. No injuries. A clearance team has already passed through.',
        people: 'No one affected',
        reporter: 'Anonymous resident',
        primaryOffice: 'City Engineering Office',
        backupOffice: 'Barangay DRRM',
        supportOffices: const ['Traffic Management', 'Barangay DRRM'],
        tags: const ['Road clearing', 'No injuries', 'Closed'],
        ackTargetMinutes: 30,
        mapX: .76,
        mapY: .37,
        distanceKm: 3.1,
        acknowledgedAt: now.subtract(const Duration(hours: 2, minutes: 55)),
        quickReplies: const [
          'The road is clear. Thank you for waiting.',
          'A clearance team has finished the job.',
        ],
        timeline: [
          event(
            192,
            'Resident',
            'App report received with an approximate farm-to-market road pin.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            175,
            'Engineering',
            'Acknowledged and assigned to the road clearing team.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            96,
            'Engineering',
            'Tree cleared. One lane reopened. Case closed with a resident-visible note.',
            role: 'Resolution',
            kind: WebEventKind.resolution,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2374',
        cluster: WebCluster.medical,
        title: 'Smoke investigation',
        barangay: 'Katugasan',
        landmark: 'sitio road',
        priority: WebPriority.minor,
        status: WebQueueStatus.resolved,
        channel: WebChannel.sms,
        receivedAt: now.subtract(const Duration(hours: 3, minutes: 40)),
        note: 'No fire found. A cooking fire was mistaken for smoke. Precautionary report closed by the health desk.',
        people: 'No one affected',
        reporter: 'SMS sender · withheld',
        primaryOffice: 'City Health Office',
        backupOffice: 'BFP Cabadbaran Fire Station',
        supportOffices: const ['BFP Cabadbaran', 'Barangay DRRM'],
        tags: const ['Precautionary', 'No fire found', 'Closed'],
        ackTargetMinutes: 30,
        mapX: .79,
        mapY: .58,
        distanceKm: 3.6,
        acknowledgedAt: now.subtract(const Duration(hours: 3, minutes: 20)),
        timeline: [
          event(
            220,
            'SMS gateway',
            'SMS report received with a nearby landmark description.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            200,
            'Health desk',
            'Acknowledged and coordinated a precautionary check with BFP.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            174,
            'Health desk',
            'No fire found. Resident informed through SMS. Case closed.',
            role: 'Resolution',
            kind: WebEventKind.resolution,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2369',
        cluster: WebCluster.fire,
        title: 'Alarm activation',
        barangay: 'Poblacion 3',
        landmark: 'commercial row',
        priority: WebPriority.minor,
        status: WebQueueStatus.resolved,
        channel: WebChannel.phone,
        receivedAt: now.subtract(const Duration(days: 1, hours: 1)),
        note: 'False alarm. A kitchen sensor was triggered by steam. Device reset by the building manager.',
        people: 'No one affected',
        reporter: 'Building manager',
        primaryOffice: 'BFP Cabadbaran Fire Station',
        backupOffice: 'CDRRMO Cabadbaran',
        supportOffices: const ['PNP Station'],
        tags: const ['False alarm', 'Device reset', 'Closed'],
        ackTargetMinutes: 20,
        mapX: .57,
        mapY: .39,
        distanceKm: 1.6,
        anonymous: false,
        acknowledgedAt: now.subtract(const Duration(days: 1)),
        timeline: [
          event(
            1500,
            'Building manager',
            'Phone report of an alarm sounding on the commercial row.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            1495,
            'BFP desk',
            'Acknowledged and asked the manager to check the kitchen sensor.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            1482,
            'BFP desk',
            'False alarm confirmed. Device reset. Resident-visible closure added.',
            role: 'Resolution',
            kind: WebEventKind.resolution,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2360',
        cluster: WebCluster.road,
        title: 'Road crash',
        barangay: 'Del Pilar',
        landmark: 'market intersection',
        priority: WebPriority.major,
        status: WebQueueStatus.resolved,
        channel: WebChannel.app,
        receivedAt: now.subtract(const Duration(hours: 5, minutes: 8)),
        note: 'Minor collision between a tricycle and a motorcycle. Both riders treated at the scene and cleared.',
        people: '2 people',
        reporter: 'Anonymous resident',
        primaryOffice: 'City Engineering Office',
        backupOffice: 'PNP Cabadbaran City Police Station',
        supportOffices: const ['PNP Station', 'City Health / EMS'],
        tags: const ['Road crash', 'Treated on scene', 'Closed'],
        ackTargetMinutes: 10,
        mapX: .64,
        mapY: .61,
        distanceKm: 2.2,
        mediaCount: 1,
        acknowledgedAt: now.subtract(const Duration(hours: 4, minutes: 58)),
        timeline: [
          event(
            308,
            'Resident',
            'App report received with one photo of the intersection.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            298,
            'Traffic desk',
            'Acknowledged. PNP and EMS coordinated for the intersection.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            246,
            'Traffic desk',
            'Both riders cleared. Road reopened. Case closed.',
            role: 'Resolution',
            kind: WebEventKind.resolution,
          ),
        ],
      ),
      WebInboxReport(
        id: 'EMC-2355',
        cluster: WebCluster.medical,
        title: 'Clinic assistance',
        barangay: 'Katugasan',
        landmark: 'barangay health station',
        priority: WebPriority.minor,
        status: WebQueueStatus.resolved,
        channel: WebChannel.barangay,
        receivedAt: now.subtract(const Duration(days: 1, hours: 6)),
        note: 'Barangay health station asked for additional oral rehydration salts during a community activity. Supplies delivered.',
        people: 'Clinic visitors',
        reporter: 'Barangay health worker',
        primaryOffice: 'City Health Office',
        backupOffice: 'RHU Cabadbaran',
        supportOffices: const ['Barangay Katugasan'],
        tags: const ['Supply request', 'Delivered', 'Closed'],
        ackTargetMinutes: 45,
        mapX: .74,
        mapY: .55,
        distanceKm: 3.3,
        anonymous: false,
        acknowledgedAt: now.subtract(const Duration(days: 1, hours: 5)),
        timeline: [
          event(
            1800,
            'Barangay health worker',
            'Barangay relay for additional clinic supplies.',
            role: 'Intake',
            kind: WebEventKind.report,
          ),
          event(
            1740,
            'Health desk',
            'Acknowledged and prepared a small supply pack.',
            role: 'Acknowledgment',
            kind: WebEventKind.acknowledgment,
          ),
          event(
            1660,
            'Health desk',
            'Supplies delivered to the health station. Case closed.',
            role: 'Resolution',
            kind: WebEventKind.resolution,
          ),
        ],
      ),
    ];
  }
}
