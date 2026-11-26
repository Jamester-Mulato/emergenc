import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

class SmsStep {
  const SmsStep({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;
  final Color soft;
}

class SmsTip {
  const SmsTip({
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

class SmsTemplate {
  const SmsTemplate({
    required this.label,
    required this.detail,
    required this.need,
    required this.icon,
  });

  final String label;
  final String detail;
  final String need;
  final IconData icon;
}

class SmsSample {
  SmsSample._();

  static const needs = <String>[
    'Help',
    'Rescue',
    'Ambulance',
    'Police',
    'Fire truck',
    'Evacuation',
  ];

  static const templates = <SmsTemplate>[
    SmsTemplate(
      label: 'Medical',
      detail: 'Injury or illness',
      need: 'Ambulance',
      icon: Icons.medical_services_rounded,
    ),
    SmsTemplate(
      label: 'Fire',
      detail: 'Smoke or flame.',
      need: 'Fire truck',
      icon: Icons.local_fire_department_rounded,
    ),
    SmsTemplate(
      label: 'Flood',
      detail: 'Rising water.',
      need: 'Evacuation',
      icon: Icons.water_rounded,
    ),
    SmsTemplate(
      label: 'Crime',
      detail: 'Threat or violence.',
      need: 'Police',
      icon: Icons.shield_rounded,
    ),
  ];

  static const steps = <SmsStep>[
    SmsStep(
      icon: Icons.edit_note_rounded,
      title: 'Write the short message',
      body: 'Type, or pick a template, and include a nearby landmark.',
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    SmsStep(
      icon: Icons.copy_rounded,
      title: 'Copy and send by SMS',
      body: 'Paste it into your phone’s messaging app. No data needed.',
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    SmsStep(
      icon: Icons.reply_rounded,
      title: 'Watch for the reply',
      body: 'The LGU may send a reference number or call back.',
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const tips = <SmsTip>[
    SmsTip(
      title: 'Keep it short',
      body: 'Type, place, need. That is enough for the desk to triage.',
      icon: Icons.short_text_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    SmsTip(
      title: 'Use a landmark',
      body: 'A court, school or bridge is easier to find than a street name.',
      icon: Icons.place_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    SmsTip(
      title: 'Do not send personal details',
      body: 'No full names, plates or medical records in a plain SMS.',
      icon: Icons.visibility_off_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    SmsTip(
      title: '911 is still first',
      body: 'If life is at risk, call. Do not wait for a text reply.',
      icon: Icons.phone_in_talk_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
  ];

  static const savedNumbers = <Map<String, String>>[
    {
      'name': 'LGU SMS desk',
      'number': '[set by LGU]',
      'detail': 'Sample intake number',
    },
    {
      'name': 'CDRRMO relay',
      'number': '[set by LGU]',
      'detail': 'Sample disaster desk',
    },
    {
      'name': 'Barangay Sanghan',
      'number': '[set by LGU]',
      'detail': 'Sample barangay desk',
    },
  ];

  static const messageRules = <String>[
    'Start with EMERGENC so the desk can sort it.',
    'Include the incident type and a nearby landmark.',
    'Say what help is needed.',
    'Keep it under 160 characters if possible.',
  ];

  static const replyExamples = <Map<String, String>>[
    {
      'from': 'LGU desk',
      'text': 'Received. Reference EMC-2416. Keep the area clear.',
    },
    {
      'from': 'CDRRMO',
      'text': 'Team notified. Reply with any change in the situation.',
    },
    {
      'from': 'Barangay',
      'text': 'Please call 911 if life is at risk. We are checking the area.',
    },
  ];
}
