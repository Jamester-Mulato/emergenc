import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';

enum EcCluster { medical, fire, peace, disaster, road, welfare }

extension EcClusterX on EcCluster {
  String get label => switch (this) {
    EcCluster.medical => 'Medical emergency',
    EcCluster.fire => 'Trauma & bleeding',
    EcCluster.peace => 'Violence & safety',
    EcCluster.disaster => 'Mass casualty',
    EcCluster.road => 'Road crash',
    EcCluster.welfare => 'Mental health & care',
  };

  String get shortLabel => switch (this) {
    EcCluster.medical => 'Medical',
    EcCluster.fire => 'Trauma',
    EcCluster.peace => 'Safety',
    EcCluster.disaster => 'Casualty',
    EcCluster.road => 'Road crash',
    EcCluster.welfare => 'Mental health',
  };

  /// Compact grid label. The symptom grid is tight, so it uses the short form.
  String get cardLabel => shortLabel;

  String get subtitle => switch (this) {
    EcCluster.medical => 'Ambulance · ER',
    EcCluster.fire => 'EMS · Trauma bay',
    EcCluster.peace => 'EMS · PNP escort',
    EcCluster.disaster => 'EMS · Triage',
    EcCluster.road => 'EMS · Road trauma',
    EcCluster.welfare => 'Crisis · CSWDO',
  };

  IconData get icon => switch (this) {
    EcCluster.medical => Icons.medical_services_rounded,
    EcCluster.fire => Icons.healing_rounded,
    EcCluster.peace => Icons.health_and_safety_rounded,
    EcCluster.disaster => Icons.crisis_alert_rounded,
    EcCluster.road => Icons.car_crash_rounded,
    EcCluster.welfare => Icons.psychology_rounded,
  };

  Color get color => switch (this) {
    EcCluster.medical => EcColors.med,
    EcCluster.fire => EcColors.fire,
    EcCluster.peace => EcColors.peace,
    EcCluster.disaster => EcColors.disaster,
    EcCluster.road => EcColors.road,
    EcCluster.welfare => EcColors.welfare,
  };

  Color get soft => switch (this) {
    EcCluster.medical => EcColors.medSoft,
    EcCluster.fire => EcColors.fireSoft,
    EcCluster.peace => EcColors.peaceSoft,
    EcCluster.disaster => EcColors.disasterSoft,
    EcCluster.road => EcColors.roadSoft,
    EcCluster.welfare => EcColors.welfareSoft,
  };

  bool get isMvp =>
      this == EcCluster.medical ||
      this == EcCluster.fire ||
      this == EcCluster.peace ||
      this == EcCluster.disaster;

  List<String> get incidentTypes => switch (this) {
    EcCluster.medical => const [
      'Chest pain',
      'Difficulty breathing',
      'Fainting / unresponsive',
      'Seizure',
      'Severe allergic reaction',
      'Other',
    ],
    EcCluster.fire => const [
      'Severe bleeding',
      'Burn injury',
      'Fracture',
      'Fall from height',
      'Crush injury',
      'Other',
    ],
    EcCluster.peace => const [
      'Assault',
      'Domestic violence',
      'Self-harm',
      'Threat / harassment',
      'Other',
    ],
    EcCluster.disaster => const [
      'Drowning',
      'Exposure / heat',
      'Crush injury',
      'Mass casualty',
      'Other',
    ],
    EcCluster.road => const [
      'Vehicular crash',
      'Motorcycle crash',
      'Pedestrian hit',
      'Other',
    ],
    EcCluster.welfare => const [
      'Mental health crisis',
      'Child concern',
      'Elder concern',
      'PWD concern',
      'Other',
    ],
  };

  String get primaryOffice => switch (this) {
    EcCluster.medical => 'Cabadbaran District Hospital · ER',
    EcCluster.fire => 'Cabadbaran District Hospital · Trauma',
    EcCluster.peace => 'Cabadbaran District Hospital · ER',
    EcCluster.disaster => 'CDRRMO EMS Command',
    EcCluster.road => 'Cabadbaran District Hospital · Trauma',
    EcCluster.welfare => 'City Health Office · Mental Health',
  };

  List<String> get supportOffices => switch (this) {
    EcCluster.medical => const [
      'City Health Office / EMS',
      'RHU Cabadbaran',
      'Butuan Medical Center',
    ],
    EcCluster.fire => const [
      'City Health Office / EMS',
      'BFP rescue assist',
      'Butuan Medical Center',
    ],
    EcCluster.peace => const [
      'PNP Cabadbaran',
      'City Health Office / EMS',
      'CSWDO Cabadbaran',
    ],
    EcCluster.disaster => const [
      'Cabadbaran District Hospital',
      'Provincial Hospital',
      'City Health Office / EMS',
    ],
    EcCluster.road => const [
      'City Engineering / rescue',
      'PNP Traffic',
      'City Health Office / EMS',
    ],
    EcCluster.welfare => const [
      'CSWDO Cabadbaran',
      'PNP WCPD',
      'RHU Cabadbaran',
    ],
  };

  String get backupOffice => switch (this) {
    EcCluster.medical => 'RHU Cabadbaran',
    EcCluster.fire => 'Butuan Medical Center',
    EcCluster.peace => 'PNP WCPD · RHU Cabadbaran',
    EcCluster.disaster => 'Provincial Hospital',
    EcCluster.road => 'Butuan Medical Center',
    EcCluster.welfare => 'CSWDO Cabadbaran',
  };
}

enum EcSeverity { critical, major, minor }

extension EcSeverityX on EcSeverity {
  String get label => switch (this) {
    EcSeverity.critical => 'Critical',
    EcSeverity.major => 'Urgent',
    EcSeverity.minor => 'Stable',
  };

  Color get color => switch (this) {
    EcSeverity.critical => EcColors.red700,
    EcSeverity.major => EcColors.amber800,
    EcSeverity.minor => EcColors.emerald700,
  };

  Color get soft => switch (this) {
    EcSeverity.critical => EcColors.redSoft,
    EcSeverity.major => EcColors.amberSoft,
    EcSeverity.minor => EcColors.emerald50,
  };
}

enum EcReportStatus { sent, acknowledged, inProgress, resolved, escalated }

extension EcReportStatusX on EcReportStatus {
  String get label => switch (this) {
    EcReportStatus.sent => 'Help requested',
    EcReportStatus.acknowledged => 'Ambulance assigned',
    EcReportStatus.inProgress => 'En route',
    EcReportStatus.resolved => 'Handed over',
    EcReportStatus.escalated => 'Escalated to ER',
  };

  Color get color => switch (this) {
    EcReportStatus.sent => EcColors.amber800,
    EcReportStatus.acknowledged => EcColors.blue800,
    EcReportStatus.inProgress => EcColors.blue800,
    EcReportStatus.resolved => EcColors.emerald700,
    EcReportStatus.escalated => EcColors.red700,
  };

  Color get soft => switch (this) {
    EcReportStatus.sent => EcColors.amberSoft,
    EcReportStatus.acknowledged => EcColors.blueSoft,
    EcReportStatus.inProgress => EcColors.blueSoft,
    EcReportStatus.resolved => EcColors.emerald100,
    EcReportStatus.escalated => EcColors.redSoft,
  };
}

enum EcChannel { app, web, sms, messenger, phone, barangay }

extension EcChannelX on EcChannel {
  String get label => switch (this) {
    EcChannel.app => 'App',
    EcChannel.web => 'Web',
    EcChannel.sms => 'SMS',
    EcChannel.messenger => 'Messenger',
    EcChannel.phone => 'Phone',
    EcChannel.barangay => 'Barangay',
  };

  IconData get icon => switch (this) {
    EcChannel.app => Icons.smartphone_rounded,
    EcChannel.web => Icons.monitor_rounded,
    EcChannel.sms => Icons.sms_rounded,
    EcChannel.messenger => Icons.chat_bubble_rounded,
    EcChannel.phone => Icons.phone_rounded,
    EcChannel.barangay => Icons.groups_rounded,
  };

  Color get color => switch (this) {
    EcChannel.app => EcColors.emerald700,
    EcChannel.web => EcColors.blue800,
    EcChannel.sms => EcColors.amber800,
    EcChannel.messenger => EcColors.peace,
    EcChannel.phone => EcColors.violet,
    EcChannel.barangay => const Color(0xFF94511E),
  };
}

enum EcRole { bfp, cswdo, eoc, admin, barangay }

extension EcRoleX on EcRole {
  String get label => switch (this) {
    EcRole.bfp => 'Office Staff — BFP',
    EcRole.cswdo => 'Office Staff — CSWDO',
    EcRole.eoc => 'Command Center — EOC',
    EcRole.admin => 'LGU Admin',
    EcRole.barangay => 'Barangay — Sanghan',
  };

  String get short => switch (this) {
    EcRole.bfp => 'BFP',
    EcRole.cswdo => 'CSWDO',
    EcRole.eoc => 'EOC',
    EcRole.admin => 'Admin',
    EcRole.barangay => 'Barangay',
  };
}

class EcReportUpdate {
  EcReportUpdate({
    required this.text,
    required this.by,
    required this.at,
    this.demo = false,
  });

  final String text;
  final String by;
  final DateTime at;
  final bool demo;
}

class EcReport {
  EcReport({
    required this.id,
    required this.cluster,
    required this.type,
    required this.barangay,
    required this.landmark,
    required this.severity,
    required this.status,
    required this.sentAt,
    required this.channel,
    this.note = '',
    this.helperNeeded = const [],
    this.anonymous = true,
    this.escalated = false,
    this.acknowledged = false,
    this.reporterName,
    this.mediaCount = 0,
    this.offices = const [],
    List<EcReportUpdate> updates = const [],
    this.primaryOffice,
    this.backupOffice,
  }) : updates = List<EcReportUpdate>.of(updates);

  final String id;
  final EcCluster cluster;
  final String type;
  final String barangay;
  final String landmark;
  EcSeverity severity;
  EcReportStatus status;
  final DateTime sentAt;
  final EcChannel channel;
  final String note;
  final List<String> helperNeeded;
  final bool anonymous;
  bool escalated;
  bool acknowledged;
  final String? reporterName;
  final int mediaCount;
  final List<String> offices;
  final List<EcReportUpdate> updates;
  final String? primaryOffice;
  final String? backupOffice;

  String get primary => primaryOffice ?? cluster.primaryOffice;
  String get backup => backupOffice ?? cluster.backupOffice;
  String get support => cluster.supportOffices.join(' · ');

  String get title => type;
  String get place =>
      landmark.trim().isEmpty ||
          landmark.trim().toLowerCase() == 'landmark not specified'
      ? barangay
      : '$barangay · $landmark';
}

class EcAlertItem {
  const EcAlertItem({
    required this.title,
    required this.body,
    required this.source,
    required this.time,
    required this.kind,
    this.official = false,
  });

  final String title;
  final String body;
  final String source;
  final String time;
  final EcCluster kind;
  final bool official;
}
