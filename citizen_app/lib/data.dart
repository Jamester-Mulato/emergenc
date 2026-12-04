import 'package:flutter/material.dart';

import 'theme.dart';

enum EcTone { green, lime, amber, red, blue, gray, primary }

class EcTag {
  const EcTag(this.label, {this.icon, this.tone = EcTone.gray});
  final String label;
  final IconData? icon;
  final EcTone tone;
}

class Facility {
  const Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.area,
    required this.distance,
    required this.drive,
    required this.tone,
    required this.status,
    required this.statusTone,
    this.phone = '',
    this.tags = const [],
  });

  final String id;
  final String name;
  final String type;
  final String area;
  final String distance;
  final String drive;
  final EcTone tone;
  final String status;
  final EcTone statusTone;
  final String phone;
  final List<EcTag> tags;
}

class Programme {
  const Programme({
    required this.id,
    required this.name,
    required this.agency,
    required this.category,
    required this.summary,
    required this.coverage,
    required this.deadline,
    required this.status,
    this.verified = true,
    this.tone = EcTone.green,
  });

  final String id;
  final String name;
  final String agency;
  final String category;
  final String summary;
  final String coverage;
  final String deadline;
  final String status;
  final bool verified;
  final EcTone tone;
}

class IceContact {
  const IceContact({
    required this.name,
    required this.relation,
    required this.number,
    this.icon = Icons.family_restroom_rounded,
  });

  final String name;
  final String relation;
  final String number;
  final IconData icon;
}

class CprSection {
  const CprSection({
    required this.letter,
    required this.verb,
    required this.title,
    required this.rows,
  });

  final String letter;
  final String verb;
  final String title;
  final List<(String, String, String)> rows; // icon, title, detail
}

abstract final class EcData {
  static const city = 'City of Pasig — Verified Care Portal';

  static const facilities = <Facility>[
    Facility(
      id: 'rizal',
      name: 'Rizal Medical Center',
      type: 'Public hospital',
      area: 'Pasig',
      distance: '2.1 km',
      drive: '7m',
      tone: EcTone.red,
      status: 'High Flow',
      statusTone: EcTone.red,
      phone: '0286719740',
      tags: [
        EcTag('Blood', icon: Icons.bloodtype_rounded),
        EcTag('Trauma III', icon: Icons.emergency_rounded),
      ],
    ),
    Facility(
      id: 'pcch',
      name: "Pasig City Children's Hospital",
      type: 'Pediatric hospital',
      area: 'Pasig',
      distance: '3.0 km',
      drive: '9m',
      tone: EcTone.green,
      status: 'Pediatric ER',
      statusTone: EcTone.green,
      phone: '0286432222',
      tags: [
        EcTag('ICU', icon: Icons.child_care_rounded),
        EcTag('NICU', icon: Icons.crib_rounded),
      ],
    ),
    Facility(
      id: 'san-nicolas',
      name: 'San Nicolas Health Center',
      type: 'Health center',
      area: 'San Nicolas',
      distance: '0.8 km',
      drive: '10m',
      tone: EcTone.green,
      status: 'Walk-In',
      statusTone: EcTone.gray,
      tags: [
        EcTag('Maternal', icon: Icons.pregnant_woman_rounded),
        EcTag('Till 5 PM', tone: EcTone.green),
      ],
    ),
  ];

  static const careHero = Facility(
    id: 'pcgh',
    name: 'Pasig City General Hospital',
    type: 'Level 3 Tertiary Center',
    area: 'Maybunga',
    distance: '1.2 km',
    drive: '4m',
    tone: EcTone.green,
    status: 'OPEN 24/7',
    statusTone: EcTone.green,
    phone: '0286430000',
  );

  static const programmes = <Programme>[
    Programme(
      id: 'libreng-gamot',
      name: 'Free Maintenance Medicine Access (Libreng Gamot)',
      agency: 'Pasig City Health Office (CHO)',
      category: 'Maintenance Meds',
      summary:
          'Coverage: Hypertension (Amlodipine, Losartan), Diabetes (Metformin), Asthma inhalers.',
      coverage: 'Monthly at respective Barangay Health Centers.',
      deadline: 'Walk-in with valid Rx',
      status: 'Active',
    ),
    Programme(
      id: 'mayors-grant',
      name: "Mayor's Special Medical Calamity Assistance",
      agency: 'Office of the Mayor • Special Grants',
      category: 'Hospitalization Grants',
      summary:
          'Coverage: Dialysis sessions, chemotherapy co-pay, orthopedic implant devices, pacemaker hardware.',
      coverage: 'Year-round budget',
      deadline: 'No deadline published',
      status: 'Active',
      tone: EcTone.amber,
    ),
    Programme(
      id: 'newborn',
      name: 'Newborn Screening and Maternal Care Subsidy',
      agency: 'City Lying-In and Birthing Clinics',
      category: 'Maternal Subsidy',
      summary:
          'Coverage: Expanded Newborn Screening (ENBS), prenatal labs, iron supplements, delivery pack.',
      coverage: '100% covered via Pasig UHC',
      deadline: 'Clinics (4)',
      status: 'Active',
      verified: true,
      tone: EcTone.green,
    ),
  ];

  static const featuredProgramme = Programme(
    id: 'aics',
    name: 'Medical Financial Assistance (AICS Health Fund)',
    agency: 'City Social Welfare and Development Office (CSWDO)',
    category: 'Hospitalization Grants',
    summary:
        'Provides direct payment assistance up to ₱50,000 for emergency hospitalization, diagnostic procedures, hemodialysis cycles, and essential prescription medications.',
    coverage: 'Direct Hospital Billing',
    deadline: 'No deadline published — Ongoing open cycle.',
    status: 'Active',
  );

  static const savedFacilities = <Facility>[
    Facility(
      id: 'pcgh',
      name: 'Pasig City General Hospital',
      type: 'Trauma ER Available',
      area: 'Maybunga',
      distance: '1.2 km',
      drive: '4m',
      tone: EcTone.green,
      status: 'Open 24/7',
      statusTone: EcTone.green,
      phone: '0286430000',
    ),
    Facility(
      id: 'san-nicolas',
      name: 'San Nicolas Health Center',
      type: 'Doctor on Duty',
      area: 'San Nicolas',
      distance: '0.8 km',
      drive: '10m',
      tone: EcTone.green,
      status: 'Open until 5 PM',
      statusTone: EcTone.green,
    ),
  ];

  static const iceContacts = <IceContact>[
    IceContact(name: 'Mom', relation: 'Home', number: '+63 917 555 0192'),
    IceContact(
      name: 'Dr. Reyes',
      relation: 'Clinic',
      number: '+63 928 555 4401',
      icon: Icons.medical_services_rounded,
    ),
  ];

  static const cprSections = <CprSection>[
    CprSection(
      letter: 'A',
      verb: 'Check',
      title: 'Recognize Arrest',
      rows: [
        ('front_hand', 'Tap Shoulders', '"Are you OK?"'),
        ('airwave', 'Gasping = Stop', 'Agonal snorts'),
      ],
    ),
    CprSection(
      letter: 'B',
      verb: 'Call',
      title: 'Call 911 & Prep',
      rows: [
        ('call', 'Point & delegate', '"YOU, call 911!"'),
        ('floor', 'Firm hard floor', 'Never bed'),
      ],
    ),
    CprSection(
      letter: 'C',
      verb: 'Push',
      title: 'High-Quality Compressions',
      rows: [
        ('health_and_safety', 'Sternum Center', 'Interlock 2 hands'),
        ('straighten', '90° Locked Arms', 'Upper body weight'),
        ('replay', 'Full Recoil', 'Complete bounce'),
      ],
    ),
    CprSection(
      letter: 'D',
      verb: 'Mode',
      title: 'Breaths vs Hands-Only',
      rows: [
        ('lungs', 'Untrained', 'Continuous hands-only, non-stop'),
        ('medical_services', 'Certified', '30 pushes / 2 breaths'),
      ],
    ),
    CprSection(
      letter: 'E',
      verb: 'Avoid',
      title: 'Critical "DO NOTs"',
      rows: [
        ('do_not_disturb', 'Never pause', 'Until AED arrives'),
        ('cancel', 'Do not lean', 'Allow full recoil'),
        ('cancel', 'Do not fear ribs', 'Action saves lives'),
      ],
    ),
    CprSection(
      letter: 'F',
      verb: '911',
      title: 'Dispatcher Briefing',
      rows: [
        ('headset_mic', 'Location', 'Barangay & floor'),
        ('person', 'Victim', 'Age & gasping'),
        ('ecg_heart', 'Status', 'CPR in progress'),
      ],
    ),
  ];

  static const documents = <(String, String, String)>[
    ('verified_user', 'Barangay Indigency', 'Valid within 3 mos'),
    ('clinical_notes', 'Medical Abstract', "Doctor's signed Rx"),
    ('receipt_long', 'Hospital Billing', 'Official running bill'),
    ('badge', 'Valid Gov / Voter ID', 'Patient & filer'),
  ];

  static const coveragePillars = <(String, String, String)>[
    ('cardiology', 'Inpatient', 'ER, ICU, surgery & recovery'),
    ('radiology', 'Labs', 'CT, MRI, 2D Echo, ultrasound'),
    ('bloodtype', 'Renal', 'Dialysis kits & filter co-pay'),
    ('medication', 'Pharma', 'Oncology & maintenance meds'),
  ];

  static const routeSteps = <(String, String, String, String)>[
    ('straight', '450m', 'Middle Lane', ''),
    ('fork_right', '600m', 'Caruncho Ave toward C-5', 'Red Pylon Right'),
    ('turn_left', '150m', 'Left onto Eusebio Ave', 'Flash Hazards'),
    ('local_hospital', 'Gate 2', 'Bay 2 Priority Lane', '< 90s Intake'),
  ];

  static const emergencyGuidance = <(String, String, String, String)>[
    ('cardiology', 'Critical', 'No Breath', 'CPR 30:2'),
    ('bloodtype', 'Critical', 'Bleeding', 'Pressure'),
    ('air', 'Urgent', 'Choking', '5 Thrusts'),
    ('ecg_heart', 'Urgent', 'Chest Pain', 'Rest 911'),
    ('psychology', 'FAST', 'Stroke', 'Face Arms'),
    ('mode_heat', 'Care', 'Burns', 'Cool Water'),
  ];

  static const savedProgrammes = <Programme>[
    Programme(
      id: 'aics',
      name: 'Medical Financial Assistance (AICS)',
      agency: 'CSWDO Social Welfare',
      category: 'Hospital Bills',
      summary:
          'Immediate relief grant covering diagnostic labs, ICU balances, and surgery invoices for Pasig residents admitted to public LGU partner hospitals.',
      coverage: 'Up to ₱50,000',
      deadline: 'Pasig Resident ID Qualified',
      status: 'Subsidy Ceiling',
    ),
    Programme(
      id: 'libreng-gamot',
      name: 'Free Maintenance Medicine (Libreng Gamot)',
      agency: 'City Health Office',
      category: 'Allocation Schedule',
      summary:
          'Prescription-based distribution of Losartan, Amlodipine, and Metformin supplies fulfilled by local barangay health stations.',
      coverage: 'Monthly Refill',
      deadline: 'Regular Stocks Online',
      status: 'Hypertension & Diabetes',
    ),
  ];

  static EcToneColors tone(EcTone tone) => switch (tone) {
        EcTone.green => const EcToneColors(EcColors.secondary, Color(0x1F16A356)),
        EcTone.lime => const EcToneColors(EcColors.ink, EcColors.tertiaryFixed),
        EcTone.amber => const EcToneColors(Color(0xFFB45309), Color(0x1FD97706)),
        EcTone.red => const EcToneColors(EcColors.error, Color(0x1FDC2626)),
        EcTone.blue => const EcToneColors(Color(0xFF1D4ED8), Color(0x1F1D4ED8)),
        EcTone.gray => const EcToneColors(EcColors.onSurfaceVariant, EcColors.surfaceContainer),
        EcTone.primary => const EcToneColors(Colors.white, EcColors.primaryContainer),
      };
}

class EcToneColors {
  const EcToneColors(this.fg, this.bg);
  final Color fg;
  final Color bg;
}

