import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';

class DirectoryContact {
  const DirectoryContact({
    required this.name,
    required this.number,
    required this.hours,
    required this.cluster,
    required this.services,
    required this.address,
    required this.duty,
    this.verified = true,
    this.favorite = false,
    this.emergency = false,
    this.note = '',
  });

  final String name;
  final String number;
  final String hours;
  final EcCluster cluster;
  final List<String> services;
  final String address;
  final String duty;
  final bool verified;
  final bool favorite;
  final bool emergency;
  final String note;
}

class DirectoryGroup {
  const DirectoryGroup({
    required this.title,
    required this.description,
    required this.cluster,
    required this.contacts,
    required this.icon,
  });

  final String title;
  final String description;
  final EcCluster cluster;
  final List<DirectoryContact> contacts;
  final IconData icon;
}

class DirectoryHotline {
  const DirectoryHotline({
    required this.label,
    required this.number,
    required this.detail,
    required this.icon,
    required this.color,
    required this.soft,
    this.emergency = false,
  });

  final String label;
  final String number;
  final String detail;
  final IconData icon;
  final Color color;
  final Color soft;
  final bool emergency;
}

class DirectoryTip {
  const DirectoryTip({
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

class DirectorySample {
  DirectorySample._();

  static const groups = <DirectoryGroup>[
    DirectoryGroup(
      title: 'Emergency first',
      description: 'National lines that work without app data.',
      cluster: EcCluster.medical,
      icon: Icons.sos_rounded,
      contacts: [
        DirectoryContact(
          name: 'National emergency line',
          number: '911',
          hours: '24/7',
          cluster: EcCluster.medical,
          services: ['Police', 'Fire', 'Medical'],
          address: 'Nationwide',
          duty: 'Emergency dispatch',
          emergency: true,
          note: 'Always the first call when life is at risk.',
        ),
        DirectoryContact(
          name: 'Coast Guard',
          number: '132',
          hours: '24/7',
          cluster: EcCluster.disaster,
          services: ['Sea rescue', 'Coastal advisory'],
          address: 'National PCG line',
          duty: 'Maritime rescue',
          emergency: true,
          note: 'For coastal and water emergencies.',
        ),
        DirectoryContact(
          name: 'Bureau of Fire Protection',
          number: '[set by LGU]',
          hours: '24/7',
          cluster: EcCluster.fire,
          services: ['Fire', 'Rescue'],
          address: 'Cabadbaran Fire Station',
          duty: 'Fire and rescue desk',
          note: 'Local number withheld until set by the LGU.',
        ),
      ],
    ),
    DirectoryGroup(
      title: 'City Health',
      description: 'Ambulance, clinic and rural health desks.',
      cluster: EcCluster.medical,
      icon: Icons.medical_services_rounded,
      contacts: [
        DirectoryContact(
          name: 'City Health Office',
          number: '[set by LGU]',
          hours: 'Mon–Fri · 8:00 AM–5:00 PM',
          cluster: EcCluster.medical,
          services: ['Clinic', 'Health programs'],
          address: 'City Hall compound',
          duty: 'City Health Officer',
        ),
        DirectoryContact(
          name: 'RHU Cabadbaran',
          number: '[set by LGU]',
          hours: 'On-call',
          cluster: EcCluster.medical,
          services: ['Rural health', 'Maternal care'],
          address: 'Poblacion',
          duty: 'Rural Health Physician',
        ),
        DirectoryContact(
          name: 'City Hospital / EMS',
          number: '[set by LGU]',
          hours: '24/7',
          cluster: EcCluster.medical,
          services: ['Ambulance', 'Emergency room'],
          address: 'Hospital road',
          duty: 'EMS desk',
        ),
      ],
    ),
    DirectoryGroup(
      title: 'Fire & Rescue',
      description: 'Suppression, extraction and rescue support.',
      cluster: EcCluster.fire,
      icon: Icons.local_fire_department_rounded,
      contacts: [
        DirectoryContact(
          name: 'BFP Cabadbaran Fire Station',
          number: '[set by LGU]',
          hours: '24/7',
          cluster: EcCluster.fire,
          services: ['Fire suppression', 'Rescue'],
          address: 'Poblacion',
          duty: 'Fire Station Commander',
        ),
        DirectoryContact(
          name: 'CDRRMO Cabadbaran',
          number: '[set by LGU]',
          hours: '24/7',
          cluster: EcCluster.disaster,
          services: ['Command center', 'Evacuation'],
          address: 'City Hall compound',
          duty: 'DRRM Officer',
        ),
      ],
    ),
    DirectoryGroup(
      title: 'Peace & Order',
      description: 'Police, barangay peacekeepers and protection desks.',
      cluster: EcCluster.peace,
      icon: Icons.shield_rounded,
      contacts: [
        DirectoryContact(
          name: 'PNP City Police Station',
          number: '[set by LGU]',
          hours: '24/7',
          cluster: EcCluster.peace,
          services: ['Police assistance', 'Blotter'],
          address: 'Poblacion',
          duty: 'Desk officer',
        ),
        DirectoryContact(
          name: 'PNP Women & Children Desk',
          number: '[set by LGU]',
          hours: '24/7',
          cluster: EcCluster.welfare,
          services: ['Welfare protection', 'Restricted cases'],
          address: 'PNP station',
          duty: 'WCPD officer',
          note: 'Restricted desk. Details stay limited.',
        ),
        DirectoryContact(
          name: 'Barangay Peacekeeping Team',
          number: '[set by LGU]',
          hours: 'Barangay duty',
          cluster: EcCluster.peace,
          services: ['Barangay patrol', 'Mediation'],
          address: 'Sanghan barangay hall',
          duty: 'Barangay duty officer',
        ),
      ],
    ),
    DirectoryGroup(
      title: 'Disaster, Road & Welfare',
      description: 'Weather, roads, evacuation and social welfare.',
      cluster: EcCluster.disaster,
      icon: Icons.thunderstorm_rounded,
      contacts: [
        DirectoryContact(
          name: 'City Engineering / Traffic',
          number: '[set by LGU]',
          hours: 'Mon–Fri · 8:00 AM–5:00 PM',
          cluster: EcCluster.road,
          services: ['Road clearing', 'Traffic'],
          address: 'City Hall compound',
          duty: 'City Engineer',
        ),
        DirectoryContact(
          name: 'CSWDO Cabadbaran',
          number: '[set by LGU]',
          hours: 'Mon–Fri · 8:00 AM–5:00 PM',
          cluster: EcCluster.welfare,
          services: ['Welfare', 'Relief', 'Protection'],
          address: 'City Hall compound',
          duty: 'City Social Welfare Officer',
          note: 'Restricted cases are handled by CSWDO and WCPD.',
        ),
        DirectoryContact(
          name: 'Barangay Sanghan · Lite',
          number: '[set by LGU]',
          hours: 'Barangay duty',
          cluster: EcCluster.peace,
          services: ['Barangay records', 'Local response'],
          address: 'Sanghan barangay hall',
          duty: 'Punong Barangay',
        ),
      ],
    ),
  ];

  static const hotlines = <DirectoryHotline>[
    DirectoryHotline(
      label: 'Emergency',
      number: '911',
      detail: 'Police · fire',
      icon: Icons.sos_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      emergency: true,
    ),
    DirectoryHotline(
      label: 'Coast Guard',
      number: '132',
      detail: 'Sea rescue',
      icon: Icons.water_rounded,
      color: EcColors.disaster,
      soft: EcColors.disasterSoft,
    ),
    DirectoryHotline(
      label: 'City DRRM',
      number: '[LGU]',
      detail: 'CDRRMO',
      icon: Icons.radar_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    DirectoryHotline(
      label: 'Red Cross',
      number: '143',
      detail: 'First aid',
      icon: Icons.health_and_safety_rounded,
      color: EcColors.red,
      soft: EcColors.redSoft,
    ),
  ];

  static const tips = <DirectoryTip>[
    DirectoryTip(
      title: 'Call 911 first',
      body: 'The directory is a second line. In immediate danger, call 911.',
      icon: Icons.phone_in_talk_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
    DirectoryTip(
      title: 'Numbers can change',
      body: 'Local numbers are placeholders until the LGU sets them. Verify before relying on one.',
      icon: Icons.update_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
    DirectoryTip(
      title: 'Works offline',
      body: 'The sample directory is stored on this phone. No data is needed to read it.',
      icon: Icons.download_done_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    DirectoryTip(
      title: 'Restricted desks',
      body: 'Welfare and protection cases go to CSWDO and the PNP Women & Children Desk.',
      icon: Icons.lock_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
  ];

  static const trustRows = <String>[
    'Local numbers are placeholders shown as [set by LGU].',
    'National public lines are labeled separately.',
    'No call is placed from this demo.',
    '911 remains the first line in an emergency.',
  ];
}
