import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';

enum AlertLevel { information, watch, warning, critical }

extension AlertLevelX on AlertLevel {
  String get label => switch (this) {
    AlertLevel.information => 'Information',
    AlertLevel.watch => 'Watch',
    AlertLevel.warning => 'Warning',
    AlertLevel.critical => 'Critical',
  };

  String get short => switch (this) {
    AlertLevel.information => 'Info',
    AlertLevel.watch => 'Watch',
    AlertLevel.warning => 'Warning',
    AlertLevel.critical => 'Critical',
  };

  String get instruction => switch (this) {
    AlertLevel.information => 'No action needed. Read when convenient.',
    AlertLevel.watch => 'Stay aware. Check again before travelling.',
    AlertLevel.warning => 'Prepare to move. Follow barangay instructions.',
    AlertLevel.critical => 'Act now. Move to safety and call 911 if in danger.',
  };

  Color get color => switch (this) {
    AlertLevel.information => EcColors.blue800,
    AlertLevel.watch => EcColors.road,
    AlertLevel.warning => EcColors.amber800,
    AlertLevel.critical => EcColors.sos,
  };

  Color get soft => switch (this) {
    AlertLevel.information => EcColors.blueSoft,
    AlertLevel.watch => EcColors.roadSoft,
    AlertLevel.warning => EcColors.amberSoft,
    AlertLevel.critical => EcColors.sosSoft,
  };

  IconData get icon => switch (this) {
    AlertLevel.information => Icons.info_outline_rounded,
    AlertLevel.watch => Icons.visibility_rounded,
    AlertLevel.warning => Icons.warning_amber_rounded,
    AlertLevel.critical => Icons.crisis_alert_rounded,
  };
}

enum AlertSource { cdrrmo, pagasa, ndrrmc, barangay, citizen, bfp, pnp, health }

extension AlertSourceX on AlertSource {
  String get label => switch (this) {
    AlertSource.cdrrmo => 'CDRRMO Cabadbaran',
    AlertSource.pagasa => 'PAGASA',
    AlertSource.ndrrmc => 'NDRRMC',
    AlertSource.barangay => 'Barangay desk',
    AlertSource.citizen => 'Citizen reports',
    AlertSource.bfp => 'BFP Cabadbaran',
    AlertSource.pnp => 'PNP Cabadbaran',
    AlertSource.health => 'City Health Office',
  };

  String get short => switch (this) {
    AlertSource.cdrrmo => 'CDRRMO',
    AlertSource.pagasa => 'PAGASA',
    AlertSource.ndrrmc => 'NDRRMC',
    AlertSource.barangay => 'Barangay',
    AlertSource.citizen => 'Citizen',
    AlertSource.bfp => 'BFP',
    AlertSource.pnp => 'PNP',
    AlertSource.health => 'Health',
  };

  bool get official => this != AlertSource.citizen;

  Color get color => switch (this) {
    AlertSource.cdrrmo => EcColors.disaster,
    AlertSource.pagasa => EcColors.sky,
    AlertSource.ndrrmc => EcColors.violet,
    AlertSource.barangay => EcColors.road,
    AlertSource.citizen => EcColors.emerald700,
    AlertSource.bfp => EcColors.fire,
    AlertSource.pnp => EcColors.peace,
    AlertSource.health => EcColors.med,
  };

  IconData get icon => switch (this) {
    AlertSource.cdrrmo => Icons.radar_rounded,
    AlertSource.pagasa => Icons.cloud_rounded,
    AlertSource.ndrrmc => Icons.public_rounded,
    AlertSource.barangay => Icons.holiday_village_rounded,
    AlertSource.citizen => Icons.people_rounded,
    AlertSource.bfp => Icons.local_fire_department_rounded,
    AlertSource.pnp => Icons.shield_rounded,
    AlertSource.health => Icons.medical_services_rounded,
  };
}

enum AlertsFilter { all, official, nearby, saved }

extension AlertsFilterX on AlertsFilter {
  String get label => switch (this) {
    AlertsFilter.all => 'All',
    AlertsFilter.official => 'Official',
    AlertsFilter.nearby => 'Nearby',
    AlertsFilter.saved => 'Saved',
  };
}

enum AlertsSort { newest, nearest, severity }

extension AlertsSortX on AlertsSort {
  String get label => switch (this) {
    AlertsSort.newest => 'Newest first',
    AlertsSort.nearest => 'Nearest first',
    AlertsSort.severity => 'Most urgent first',
  };
}

class AlertItem {
  const AlertItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.source,
    required this.time,
    required this.kind,
    required this.level,
    required this.location,
    this.official = true,
    this.pinned = false,
    this.saved = false,
    this.unread = false,
    this.action,
    this.validUntil,
    this.issuedAt,
  });

  final String id;
  final String title;
  final String summary;
  final String body;
  final AlertSource source;
  final String time;
  final EcCluster kind;
  final AlertLevel level;
  final String location;
  final bool official;
  final bool pinned;
  final bool saved;
  final bool unread;
  final String? action;
  final String? validUntil;
  final String? issuedAt;
}

class NearbyAlert {
  const NearbyAlert({
    required this.cluster,
    required this.title,
    required this.barangay,
    required this.distance,
    required this.time,
    required this.level,
    required this.reports,
    required this.status,
    required this.x,
    required this.y,
  });

  final EcCluster cluster;
  final String title;
  final String barangay;
  final String distance;
  final String time;
  final AlertLevel level;
  final int reports;
  final String status;
  final double x;
  final double y;
}

class AlertHistoryEntry {
  const AlertHistoryEntry({
    required this.title,
    required this.source,
    required this.time,
    required this.level,
    required this.closed,
  });

  final String title;
  final AlertSource source;
  final String time;
  final AlertLevel level;
  final bool closed;
}

class AlertSourceDesk {
  const AlertSourceDesk({
    required this.source,
    required this.detail,
    required this.cadence,
    required this.active,
    required this.relay,
  });

  final AlertSource source;
  final String detail;
  final String cadence;
  final bool active;
  final String relay;
}

class AlertChecklistItem {
  const AlertChecklistItem({
    required this.title,
    required this.detail,
    required this.icon,
    required this.done,
    required this.level,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool done;
  final AlertLevel level;
}

class AlertTimelineEntry {
  const AlertTimelineEntry({
    required this.time,
    required this.title,
    required this.detail,
    required this.icon,
    required this.done,
    required this.level,
  });

  final String time;
  final String title;
  final String detail;
  final IconData icon;
  final bool done;
  final AlertLevel level;
}

class AlertStat {
  const AlertStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
}

class AlertsSample {
  AlertsSample._();

  static const official = <AlertItem>[
    AlertItem(
      id: 'ADV-2411',
      title: 'ER wait time at the district hospital',
      summary: 'About 40 minutes for non-critical cases tonight.',
      body:
          'Cabadbaran District Hospital reports a longer wait for non-critical cases. '
          'Critical arrivals are still seen first. This is a sample advisory for design preview.',
      source: AlertSource.health,
      time: 'Today · 7:30 AM',
      kind: EcCluster.medical,
      level: AlertLevel.watch,
      location: 'Poblacion 9 · district hospital',
      pinned: true,
      unread: true,
      action: 'Go to the nearest ER',
      validUntil: 'Today, 11:00 PM',
      issuedAt: 'Today, 7:30 AM',
    ),
    AlertItem(
      id: 'ADV-2410',
      title: 'Ambulance coverage is thin in Sanghan',
      summary: 'One ambulance is covering two barangays this morning.',
      body:
          'The City Health Office / EMS reports that one sample ambulance covers Sanghan and Comagascas. '
          'Expect a longer ETA for non-critical calls. Call 911 if the patient is in immediate danger.',
      source: AlertSource.health,
      time: 'Today · 6:10 AM',
      kind: EcCluster.road,
      level: AlertLevel.information,
      location: 'Sanghan and Comagascas',
      unread: true,
      action: 'Expect a longer ETA',
      validUntil: 'Today, 6:00 PM',
      issuedAt: 'Today, 6:10 AM',
    ),
    AlertItem(
      id: 'ADV-2409',
      title: 'Heat index advisory',
      summary: 'A high heat index is expected this afternoon.',
      body:
          'A sample heat advisory is in effect. Keep water nearby and check on elders and children. '
          'Official weather warnings come from PAGASA and NDRRMC.',
      source: AlertSource.pagasa,
      time: 'Yesterday · 5:40 PM',
      kind: EcCluster.disaster,
      level: AlertLevel.information,
      location: 'Cabadbaran City',
      saved: true,
      action: 'Keep water nearby',
      validUntil: 'Today, 5:00 PM',
      issuedAt: 'Yesterday, 5:40 PM',
    ),
    AlertItem(
      id: 'ADV-2408',
      title: 'Dengue advisory in three barangays',
      summary: 'Cases are rising in Sanghan, Bay-ang and Poblacion 3.',
      body:
          'The City Health Office reports a sample rise in dengue cases. '
          'Remove standing water and seek care for a fever that lasts more than two days. '
          'This card is sample content, not a live outbreak notice.',
      source: AlertSource.health,
      time: 'Yesterday · 2:20 PM',
      kind: EcCluster.medical,
      level: AlertLevel.warning,
      location: 'Sanghan · Bay-ang · Poblacion 3',
      action: 'Remove standing water',
      validUntil: 'Next week',
      issuedAt: 'Yesterday, 2:20 PM',
    ),
  ];

  static const nearby = <NearbyAlert>[
    NearbyAlert(
      cluster: EcCluster.fire,
      title: 'Severe bleeding',
      barangay: 'Poblacion 2',
      distance: '1.2 km',
      time: '12 min',
      level: AlertLevel.critical,
      reports: 3,
      status: 'Ambulance en route',
      x: .30,
      y: .34,
    ),
    NearbyAlert(
      cluster: EcCluster.road,
      title: 'Road crash',
      barangay: 'Sanghan',
      distance: '2.4 km',
      time: '30 min',
      level: AlertLevel.warning,
      reports: 2,
      status: 'Ambulance on scene',
      x: .62,
      y: .52,
    ),
    NearbyAlert(
      cluster: EcCluster.disaster,
      title: 'Mass casualty',
      barangay: 'Bay-ang',
      distance: '3.8 km',
      time: '1 hr',
      level: AlertLevel.warning,
      reports: 2,
      status: 'Triage active',
      x: .42,
      y: .72,
    ),
    NearbyAlert(
      cluster: EcCluster.medical,
      title: 'Medical emergency',
      barangay: 'Comagascas',
      distance: '4.1 km',
      time: '2 hr',
      level: AlertLevel.information,
      reports: 1,
      status: 'Area only',
      x: .78,
      y: .28,
    ),
    NearbyAlert(
      cluster: EcCluster.peace,
      title: 'Mental health crisis',
      barangay: 'Del Pilar',
      distance: '5.0 km',
      time: '3 hr',
      level: AlertLevel.information,
      reports: 1,
      status: 'Crisis desk',
      x: .56,
      y: .60,
    ),
  ];

  static const history = <AlertHistoryEntry>[
    AlertHistoryEntry(
      title: 'Road clearing along Sanghan',
      source: AlertSource.cdrrmo,
      time: 'Yesterday',
      level: AlertLevel.watch,
      closed: true,
    ),
    AlertHistoryEntry(
      title: 'Rain outlook for the city',
      source: AlertSource.pagasa,
      time: '2 days ago',
      level: AlertLevel.information,
      closed: true,
    ),
    AlertHistoryEntry(
      title: 'Grass fire near school',
      source: AlertSource.bfp,
      time: '3 days ago',
      level: AlertLevel.warning,
      closed: true,
    ),
    AlertHistoryEntry(
      title: 'Barangay assembly reminder',
      source: AlertSource.barangay,
      time: '5 days ago',
      level: AlertLevel.information,
      closed: true,
    ),
  ];

  static const desks = <AlertSourceDesk>[
    AlertSourceDesk(
      source: AlertSource.cdrrmo,
      detail: 'City disaster risk reduction office',
      cadence: 'Primary relay',
      active: true,
      relay: 'Official advisories',
    ),
    AlertSourceDesk(
      source: AlertSource.pagasa,
      detail: 'National weather bureau',
      cadence: 'Weather bulletins',
      active: true,
      relay: 'Relayed by CDRRMO',
    ),
    AlertSourceDesk(
      source: AlertSource.ndrrmc,
      detail: 'National disaster council',
      cadence: 'Hazard notices',
      active: true,
      relay: 'Relayed by CDRRMO',
    ),
    AlertSourceDesk(
      source: AlertSource.barangay,
      detail: 'Barangay Sanghan desk',
      cadence: 'Local notices',
      active: true,
      relay: 'Barangay channel',
    ),
    AlertSourceDesk(
      source: AlertSource.bfp,
      detail: 'Fire and rescue desk',
      cadence: 'Incident status',
      active: true,
      relay: 'Fire channel',
    ),
    AlertSourceDesk(
      source: AlertSource.pnp,
      detail: 'Police and peace desk',
      cadence: 'Peace advisories',
      active: false,
      relay: 'Sample only',
    ),
  ];

  static const checklist = <AlertChecklistItem>[
    AlertChecklistItem(
      title: 'Phone charged',
      detail: 'Keep a power bank in your go-bag.',
      icon: Icons.battery_charging_full_rounded,
      done: true,
      level: AlertLevel.information,
    ),
    AlertChecklistItem(
      title: 'Go-bag packed',
      detail: 'Water, medicine, flashlight, documents.',
      icon: Icons.backpack_rounded,
      done: true,
      level: AlertLevel.watch,
    ),
    AlertChecklistItem(
      title: 'Family meeting point',
      detail: 'Agree on one place and one out-of-town contact.',
      icon: Icons.family_restroom_rounded,
      done: false,
      level: AlertLevel.watch,
    ),
    AlertChecklistItem(
      title: 'Know your evacuation center',
      detail: 'Cabadbaran City Gym · Poblacion 9.',
      icon: Icons.night_shelter_rounded,
      done: false,
      level: AlertLevel.warning,
    ),
  ];

  static const timeline = <AlertTimelineEntry>[
    AlertTimelineEntry(
      time: '7:30 AM',
      title: 'Advisory issued',
      detail: 'CDRRMO relayed a road-clearing notice.',
      icon: Icons.campaign_rounded,
      done: true,
      level: AlertLevel.watch,
    ),
    AlertTimelineEntry(
      time: '7:42 AM',
      title: 'Barangay acknowledged',
      detail: 'Sanghan desk confirmed the alternate route.',
      icon: Icons.check_rounded,
      done: true,
      level: AlertLevel.information,
    ),
    AlertTimelineEntry(
      time: '8:05 AM',
      title: 'Clearing team on site',
      detail: 'One lane remains closed. Sample update.',
      icon: Icons.engineering_rounded,
      done: true,
      level: AlertLevel.watch,
    ),
    AlertTimelineEntry(
      time: 'Expected 11:00 AM',
      title: 'Road fully open',
      detail: 'Target time only. Follow official updates.',
      icon: Icons.schedule_rounded,
      done: false,
      level: AlertLevel.information,
    ),
  ];

  static const stats = <AlertStat>[
    AlertStat(
      value: '4',
      label: 'Active',
      icon: Icons.notifications_active_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    AlertStat(
      value: '2',
      label: 'Unread',
      icon: Icons.mark_email_unread_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    AlertStat(
      value: '5',
      label: 'Nearby',
      icon: Icons.radar_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
    AlertStat(
      value: '6',
      label: 'Sources',
      icon: Icons.account_balance_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
  ];

  static const contacts = <Map<String, String>>[
    {
      'name': 'City emergency line',
      'number': '911',
      'detail': 'National emergency hotline',
      'kind': 'emergency',
    },
    {
      'name': 'CDRRMO Cabadbaran',
      'number': '[set by LGU]',
      'detail': 'Command center',
      'kind': 'disaster',
    },
    {
      'name': 'BFP Cabadbaran',
      'number': '[set by LGU]',
      'detail': 'Fire and rescue',
      'kind': 'fire',
    },
    {
      'name': 'PNP Cabadbaran',
      'number': '[set by LGU]',
      'detail': 'Police assistance',
      'kind': 'peace',
    },
    {
      'name': 'City Health Office',
      'number': '[set by LGU]',
      'detail': 'Ambulance desk',
      'kind': 'medical',
    },
    {
      'name': 'Coast Guard',
      'number': '132',
      'detail': 'PCG national',
      'kind': 'disaster',
    },
  ];

  static const weather = <Map<String, String>>[
    {'label': 'Now', 'value': '28°', 'detail': 'Partly cloudy'},
    {'label': '12 PM', 'value': '30°', 'detail': 'Light rain'},
    {'label': '3 PM', 'value': '29°', 'detail': 'Rain showers'},
    {'label': '6 PM', 'value': '27°', 'detail': 'Cloudy'},
    {'label': '9 PM', 'value': '26°', 'detail': 'Cloudy'},
  ];

  static const savedCount = 1;
  static const unreadCount = 2;
  static const activeCount = 4;
  static const nearbyCount = 5;
}
