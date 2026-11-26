import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';

class ReportFlowDraft {
  ReportFlowDraft({
    required this.cluster,
    required this.type,
    required this.severity,
    required this.barangay,
    required this.landmark,
    required this.note,
    required this.helpers,
    required this.anonymous,
    required this.shareLocation,
    required this.media,
    required this.confirmed,
  });

  final EcCluster cluster;
  final String type;
  final EcSeverity severity;
  final String barangay;
  final String landmark;
  final String note;
  final List<String> helpers;
  final bool anonymous;
  final bool shareLocation;
  final bool media;
  final bool confirmed;

  bool get canSend => confirmed && type.trim().isNotEmpty;
}

class ReportLandmarkSuggestion {
  const ReportLandmarkSuggestion({
    required this.label,
    required this.barangay,
    required this.icon,
    required this.detail,
  });

  final String label;
  final String barangay;
  final IconData icon;
  final String detail;
}

class ReportWritingPrompt {
  const ReportWritingPrompt({
    required this.label,
    required this.hint,
    required this.icon,
  });

  final String label;
  final String hint;
  final IconData icon;
}

class ReportSafetyTip {
  const ReportSafetyTip({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final Color soft;
}

class ReportFlowSample {
  ReportFlowSample._();

  static const barangayGroups = <String, List<String>>{
    'Near the city center': [
      'Poblacion 1',
      'Poblacion 2',
      'Poblacion 3',
      'Poblacion 9',
    ],
    'Riverside and coastal': ['Sanghan', 'Bay-ang', 'Mahaba', 'Tolosa'],
    'Upland and rural': ['Comagascas', 'Del Pilar', 'Katugasan'],
  };

  static const landmarks = <ReportLandmarkSuggestion>[
    ReportLandmarkSuggestion(
      label: 'Covered court',
      barangay: 'Poblacion 2',
      icon: Icons.sports_basketball_rounded,
      detail: 'A common meeting point',
    ),
    ReportLandmarkSuggestion(
      label: 'Barangay hall',
      barangay: 'Sanghan',
      icon: Icons.holiday_village_rounded,
      detail: 'Beside the main road',
    ),
    ReportLandmarkSuggestion(
      label: 'Elementary school',
      barangay: 'Comagascas',
      icon: Icons.school_rounded,
      detail: 'Near the farm-to-market road',
    ),
    ReportLandmarkSuggestion(
      label: 'Riverside',
      barangay: 'Bay-ang',
      icon: Icons.water_rounded,
      detail: 'Use a safe distance',
    ),
    ReportLandmarkSuggestion(
      label: 'City gym',
      barangay: 'Poblacion 9',
      icon: Icons.stadium_rounded,
      detail: 'Evacuation center sample',
    ),
  ];

  static const prompts = <ReportWritingPrompt>[
    ReportWritingPrompt(
      label: 'What you can see',
      hint: 'Smoke from the second floor.',
      icon: Icons.visibility_rounded,
    ),
    ReportWritingPrompt(
      label: 'Who needs help',
      hint: 'An elder near the doorway.',
      icon: Icons.groups_rounded,
    ),
    ReportWritingPrompt(
      label: 'What changed',
      hint: 'The water rose past the fence.',
      icon: Icons.trending_up_rounded,
    ),
    ReportWritingPrompt(
      label: 'What is blocked',
      hint: 'One lane is closed by debris.',
      icon: Icons.block_rounded,
    ),
  ];

  static const safetyTips = <ReportSafetyTip>[
    ReportSafetyTip(
      title: 'Stay back',
      body: 'Never move closer to fire, water, traffic or a violent scene to take a photo.',
      icon: Icons.health_and_safety_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
    ReportSafetyTip(
      title: 'Do not identify people',
      body: 'Describe what is happening. Avoid faces, plates or names in the note.',
      icon: Icons.visibility_off_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    ReportSafetyTip(
      title: '911 first',
      body: 'If life is at risk, call 911 before finishing this report.',
      icon: Icons.phone_in_talk_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const sampleNotes = <String>[
    'Smoke from the second floor. People may still be inside.',
    'An elder needs help near the barangay hall. No name shared.',
    'Water is rising near the riverside homes. Road may be blocked.',
    'Two motorcycles involved. One person is sitting on the roadside.',
  ];

  static const helperDescriptions = <String, String>{
    'Ambulance': 'Medical transport and crew',
    'Paramedic': 'Advanced care on scene',
    'Oxygen': 'Breathing support',
    'Rescue': 'Extraction or lift assistance',
    'Crisis counselor': 'Mental health support',
    'Other': 'Describe it in the note',
  };

  static const reviewSections = <String>[
    'What is happening',
    'Where it is',
    'Who needs help',
    'Privacy and media',
    'Dispatch',
  ];

  static const mediaGuidance = <String>[
    'Take the photo from a safe distance.',
    'Do not photograph faces or identifying plates.',
    'One clear photo is better than five blurry ones.',
    'Never delay a 911 call to take a photo.',
  ];

  static const anonymousPoints = <String>[
    'Your name is hidden from offices and neighbors.',
    'The desk still sees what happened and where.',
    'You can choose to share a name for follow-up.',
    'Welfare cases are always restricted.',
  ];

  static const afterSendSteps = <String>[
    'The sample desk marks the report received.',
    'A responder status appears in the timeline.',
    'You can add updates with the same case number.',
    'A backup desk is named if the first is down.',
  ];

  static const responseExpectations = <String>[
    'This is a demo, not a service-level promise.',
    'Real response depends on the LGU, weather and access.',
    'Critical cases go to 911 first.',
    'Never wait for an app status in immediate danger.',
  ];
}
