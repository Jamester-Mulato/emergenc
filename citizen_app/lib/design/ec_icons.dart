import 'package:flutter/material.dart';

IconData ecGuidanceIcon(String key) => switch (key) {
      'air' => Icons.air_rounded,
      'person_off' => Icons.person_off_rounded,
      'monitor_heart' => Icons.monitor_heart_rounded,
      'bloodtype' => Icons.bloodtype_rounded,
      'sos' => Icons.sos_rounded,
      'bolt' => Icons.bolt_rounded,
      'favorite' => Icons.favorite_rounded,
      'psychology' => Icons.psychology_rounded,
      'local_fire_department' => Icons.local_fire_department_rounded,
      'science' => Icons.science_rounded,
      'ecg_heart' => Icons.monitor_heart_rounded,
      _ => Icons.health_and_safety_rounded,
    };

IconData ecFacilityIcon(String type) {
  final lower = type.toLowerCase();
  if (lower.contains('birthing')) return Icons.pregnant_woman_rounded;
  if (lower.contains('hospital')) return Icons.local_hospital_rounded;
  return Icons.health_and_safety_rounded;
}

IconData ecProgrammeIcon(String category) {
  final lower = category.toLowerCase();
  if (lower.contains('dialysis')) return Icons.water_drop_rounded;
  if (lower.contains('financial')) return Icons.payments_rounded;
  return Icons.receipt_long_rounded;
}
