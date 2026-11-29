import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';

/// A topical grouping used by the verified contact directory and by
/// advisories. It is a browsing aid, not an incident classification: EmergenC
/// does not accept, classify, or route reports.
enum EcTopic { health, injury, safety, emergency, road, welfare }

extension EcTopicX on EcTopic {
  String get label => switch (this) {
    EcTopic.health => 'Health & medical',
    EcTopic.injury => 'Injury & trauma',
    EcTopic.safety => 'Safety & protection',
    EcTopic.emergency => 'Emergency response',
    EcTopic.road => 'Road & transport',
    EcTopic.welfare => 'Welfare & social',
  };

  String get shortLabel => switch (this) {
    EcTopic.health => 'Health',
    EcTopic.injury => 'Injury',
    EcTopic.safety => 'Safety',
    EcTopic.emergency => 'Emergency',
    EcTopic.road => 'Road',
    EcTopic.welfare => 'Welfare',
  };

  String get cardLabel => shortLabel;

  String get subtitle => switch (this) {
    EcTopic.health => 'Hospitals · clinics · ER',
    EcTopic.injury => 'Trauma · burns · fractures',
    EcTopic.safety => 'Police · protection · rescue',
    EcTopic.emergency => '911 · DRRMO · fire',
    EcTopic.road => 'Transport · road assistance',
    EcTopic.welfare => 'DSWD · PCSO · social work',
  };

  IconData get icon => switch (this) {
    EcTopic.health => Icons.medical_services_rounded,
    EcTopic.injury => Icons.healing_rounded,
    EcTopic.safety => Icons.health_and_safety_rounded,
    EcTopic.emergency => Icons.emergency_rounded,
    EcTopic.road => Icons.directions_car_rounded,
    EcTopic.welfare => Icons.volunteer_activism_rounded,
  };

  Color get color => switch (this) {
    EcTopic.health => EcColors.med,
    EcTopic.injury => EcColors.fire,
    EcTopic.safety => EcColors.peace,
    EcTopic.emergency => EcColors.disaster,
    EcTopic.road => EcColors.road,
    EcTopic.welfare => EcColors.welfare,
  };

  Color get soft => switch (this) {
    EcTopic.health => EcColors.medSoft,
    EcTopic.injury => EcColors.fireSoft,
    EcTopic.safety => EcColors.peaceSoft,
    EcTopic.emergency => EcColors.disasterSoft,
    EcTopic.road => EcColors.roadSoft,
    EcTopic.welfare => EcColors.welfareSoft,
  };
}
