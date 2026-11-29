import '../../models/ec_models.dart';

/// Severity of an official advisory, not of an incident.
enum AlertLevel { information, watch, warning, critical }

extension AlertLevelX on AlertLevel {
  String get label => switch (this) {
    AlertLevel.information => 'Information',
    AlertLevel.watch => 'Watch',
    AlertLevel.warning => 'Warning',
    AlertLevel.critical => 'Critical',
  };
}

/// Only organisations that publish public advisories. There is no citizen
/// reporting source because EmergenC does not collect reports.
enum AlertSource { cdrrmo, pagasa, ndrrmc, barangay, bfp, pnp, health }

extension AlertSourceX on AlertSource {
  String get label => switch (this) {
    AlertSource.cdrrmo => 'CDRRMO',
    AlertSource.pagasa => 'PAGASA',
    AlertSource.ndrrmc => 'NDRRMC',
    AlertSource.barangay => 'Barangay',
    AlertSource.bfp => 'BFP',
    AlertSource.pnp => 'PNP',
    AlertSource.health => 'City Health Office',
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
    this.pinned = false,
    this.validUntil,
  });

  final String id;
  final String title;
  final String summary;
  final String body;
  final AlertSource source;
  final String time;
  final EcTopic kind;
  final AlertLevel level;
  final String location;
  final bool pinned;
  final String? validUntil;
}

/// Sample notices. They are labelled as sample in the screen and in the body
/// copy; no ER wait time, ambulance coverage or incident activity is invented.
class AlertsSample {
  AlertsSample._();

  static const official = <AlertItem>[
    AlertItem(
      id: 'ADV-2409',
      title: 'Heat index advisory',
      summary: 'A high heat index is expected this afternoon.',
      body:
          'A heat advisory is in effect. Keep water nearby and check on elders and '
          'children. Official weather warnings come from PAGASA and NDRRMC. This '
          'card is sample content for design preview.',
      source: AlertSource.pagasa,
      time: 'Yesterday · 5:40 PM',
      kind: EcTopic.emergency,
      level: AlertLevel.information,
      location: 'Cabadbaran City',
      validUntil: 'Today, 5:00 PM',
    ),
    AlertItem(
      id: 'ADV-2408',
      title: 'Dengue advisory in three barangays',
      summary: 'Cases are rising in Sanghan, Bay-ang and Poblacion 3.',
      body:
          'The City Health Office reports a rise in dengue cases. Remove standing '
          'water and seek care for a fever that lasts more than two days. This card '
          'is sample content, not a live outbreak notice.',
      source: AlertSource.health,
      time: 'Yesterday · 2:20 PM',
      kind: EcTopic.health,
      level: AlertLevel.warning,
      location: 'Sanghan · Bay-ang · Poblacion 3',
      pinned: true,
      validUntil: 'Next week',
    ),
    AlertItem(
      id: 'ADV-2407',
      title: 'Free consultation schedule at the City Health Office',
      summary: 'Weekday mornings, first come first served.',
      body:
          'The City Health Office holds free consultations on weekday mornings. '
          'Bring a valid ID and your PhilHealth record if you have one. Confirm the '
          'schedule by calling the office; this is sample content.',
      source: AlertSource.health,
      time: '2 days ago',
      kind: EcTopic.health,
      level: AlertLevel.information,
      location: 'City Hall compound',
    ),
    AlertItem(
      id: 'ADV-2406',
      title: 'Verified facility directory updated',
      summary: 'Two facilities added and one entrance pin corrected.',
      body:
          'The City Health Office updated published facility records. Open the Care '
          'tab to see the current list. This is sample content for design preview.',
      source: AlertSource.health,
      time: '3 days ago',
      kind: EcTopic.health,
      level: AlertLevel.information,
      location: 'Cabadbaran City',
    ),
  ];
}
