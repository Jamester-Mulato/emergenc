import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

class WelfarePath {
  const WelfarePath({
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.icon,
    required this.color,
    required this.soft,
    required this.twoDesks,
    required this.note,
  });

  final String title;
  final String subtitle;
  final String reason;
  final IconData icon;
  final Color color;
  final Color soft;
  final bool twoDesks;
  final String note;
}

class WelfareStep {
  const WelfareStep({
    required this.number,
    required this.title,
    required this.body,
    required this.icon,
  });

  final String number;
  final String title;
  final String body;
  final IconData icon;
}

class WelfareContactMethod {
  const WelfareContactMethod({
    required this.title,
    required this.detail,
    required this.icon,
    required this.safe,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool safe;
}

class WelfareSafetyItem {
  const WelfareSafetyItem({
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

class WelfareResource {
  const WelfareResource({
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color color;
  final Color soft;
}

class WelfareRight {
  const WelfareRight({required this.title, required this.body});

  final String title;
  final String body;
}

class WelfareSample {
  WelfareSample._();

  static const paths = <WelfarePath>[
    WelfarePath(
      title: 'A child needs help',
      subtitle: 'Abuse, neglect, or a child who is missing.',
      reason: 'Child safety',
      icon: Icons.child_care_rounded,
      color: EcColors.welfare,
      soft: EcColors.welfareSoft,
      twoDesks: true,
      note: 'CSWDO and the PNP Women & Children Desk receive this.',
    ),
    WelfarePath(
      title: 'Domestic violence',
      subtitle: 'Threats, violence, or control at home.',
      reason: 'Domestic violence',
      icon: Icons.favorite_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      twoDesks: true,
      note: 'Both restricted desks receive this. A safety plan matters.',
    ),
    WelfarePath(
      title: 'Elder or PWD concern',
      subtitle: 'Neglect, unsafe care, or a person who needs support.',
      reason: 'Elder / PWD concern',
      icon: Icons.elderly_rounded,
      color: EcColors.teal,
      soft: EcColors.medSoft,
      twoDesks: false,
      note: 'CSWDO handles this with a caseworker.',
    ),
    WelfarePath(
      title: 'A person is missing',
      subtitle: 'A child, elder, or vulnerable adult.',
      reason: 'Missing person',
      icon: Icons.person_search_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
      twoDesks: true,
      note: 'The police desk is included for a missing person.',
    ),
    WelfarePath(
      title: 'Something else',
      subtitle: 'Describe it in your own words.',
      reason: 'Welfare concern',
      icon: Icons.more_horiz_rounded,
      color: EcColors.muted,
      soft: EcColors.surface2,
      twoDesks: false,
      note: 'A caseworker decides the safest next step.',
    ),
  ];

  static const steps = <WelfareStep>[
    WelfareStep(
      number: '01',
      title: 'Restricted desks receive it',
      body: 'CSWDO and, when needed, the PNP Women & Children Desk.',
      icon: Icons.lock_rounded,
    ),
    WelfareStep(
      number: '02',
      title: 'A caseworker triages it',
      body: 'They decide the safest next step — call, visit, or referral.',
      icon: Icons.support_agent_rounded,
    ),
    WelfareStep(
      number: '03',
      title: 'You choose how to be reached',
      body: 'No name, no exact address. A safe contact method is enough.',
      icon: Icons.contact_phone_rounded,
    ),
  ];

  static const contactMethods = <WelfareContactMethod>[
    WelfareContactMethod(
      title: 'Call a safe number',
      detail: 'Only the restricted desk sees it.',
      icon: Icons.call_rounded,
      safe: true,
    ),
    WelfareContactMethod(
      title: 'Message through a trusted person',
      detail: 'A neighbor, relative or barangay worker.',
      icon: Icons.people_rounded,
      safe: true,
    ),
    WelfareContactMethod(
      title: 'No direct contact',
      detail: 'The desk leaves a safe callback note.',
      icon: Icons.visibility_off_rounded,
      safe: true,
    ),
  ];

  static const safetyPlan = <WelfareSafetyItem>[
    WelfareSafetyItem(
      title: 'Pick a safe place',
      body: 'A barangay hall, a trusted neighbor, or a public clinic.',
      icon: Icons.location_on_rounded,
      color: EcColors.welfare,
      soft: EcColors.welfareSoft,
    ),
    WelfareSafetyItem(
      title: 'Agree on a code word',
      body: 'A word that means “come now” without explaining why.',
      icon: Icons.password_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    WelfareSafetyItem(
      title: 'Keep essentials close',
      body: 'ID, medicine, keys and a little cash if it is safe to do so.',
      icon: Icons.backpack_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
    WelfareSafetyItem(
      title: 'Know the quick exit',
      body: 'This screen has an Exit button that keeps no draft.',
      icon: Icons.close_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
  ];

  static const resources = <WelfareResource>[
    WelfareResource(
      title: 'CSWDO Cabadbaran',
      detail: 'Caseworker · restricted intake',
      icon: Icons.volunteer_activism_rounded,
      color: EcColors.welfare,
      soft: EcColors.welfareSoft,
    ),
    WelfareResource(
      title: 'PNP Women & Children Desk',
      detail: 'Safety · restricted cases',
      icon: Icons.shield_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
    WelfareResource(
      title: 'Barangay support',
      detail: 'Local safe place and referral',
      icon: Icons.holiday_village_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    WelfareResource(
      title: 'City Health Office',
      detail: 'Medical and psychosocial referral',
      icon: Icons.medical_services_rounded,
      color: EcColors.med,
      soft: EcColors.medSoft,
    ),
  ];

  static const rights = <WelfareRight>[
    WelfareRight(
      title: 'You can stay anonymous',
      body: 'A name is not required to start a welfare report.',
    ),
    WelfareRight(
      title: 'You choose the contact method',
      body: 'Call, message through someone, or no direct contact.',
    ),
    WelfareRight(
      title: 'The public feed stays empty',
      body: 'Welfare reports never appear on the nearby map.',
    ),
    WelfareRight(
      title: 'You can leave without a trace',
      body: 'Quick exit closes the screen without keeping a draft.',
    ),
  ];

  static const detailsPrompts = <String>[
    'What have you seen or heard?',
    'Is anyone in immediate danger?',
    'Is there a safe place to meet?',
    'How should the desk reach you?',
  ];

  static const safePlaceSuggestions = <String>[
    'Barangay hall',
    'City health clinic',
    'Trusted neighbor',
    'Public market',
    'School gate',
  ];
}
