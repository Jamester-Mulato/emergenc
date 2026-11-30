/// Civic Calm 2.0 sample data.
///
/// These are design fixtures, not verified records. The real citizen app reads
/// only published public views; this standalone design app keeps everything on
/// the device and labels the sample catalogue.
library;

import '../core/ec_tone.dart';

class FacilityService {
  const FacilityService({
    required this.name,
    required this.status,
    this.tone = EcTone.green,
  });

  final String name;
  final String status;
  final EcTone tone;
}

class Facility {
  const Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.ownership,
    required this.address,
    required this.distance,
    required this.drive,
    required this.open24,
    required this.er,
    required this.erTone,
    required this.verified,
    required this.publication,
    required this.verification,
    required this.phone,
    required this.phoneLabel,
    required this.entrance,
    required this.source,
    required this.sourceUrl,
    required this.services,
    this.accent = EcTone.green,
  });

  final String id;
  final String name;
  final String type;
  final String ownership;
  final String address;
  final String distance;
  final String drive;
  final bool open24;
  final String er;
  final EcTone erTone;
  final String verified;
  final String publication;
  final String verification;
  final String phone;
  final String phoneLabel;
  final String entrance;
  final String source;
  final String sourceUrl;
  final List<FacilityService> services;
  final EcTone accent;

  bool get isPublished => publication == 'Published';
  String get publicationLabel => publication;
  String get verificationLabel => verification;
}

class Programme {
  const Programme({
    required this.id,
    required this.name,
    required this.agency,
    required this.category,
    required this.description,
    required this.benefit,
    required this.eligibility,
    required this.requirements,
    required this.coverage,
    required this.contact,
    required this.source,
    required this.sourceUrl,
    required this.verified,
    required this.publication,
    required this.verification,
    this.deadline,
    this.categoryTone = EcTone.green,
  });

  final String id;
  final String name;
  final String agency;
  final String category;
  final String description;
  final String benefit;
  final String eligibility;
  final List<String> requirements;
  final String coverage;
  final String? deadline;
  final String contact;
  final String source;
  final String sourceUrl;
  final String verified;
  final String publication;
  final String verification;
  final EcTone categoryTone;

  bool get isPublished => publication == 'Published';
  String get deadlineLabel => deadline ?? 'No deadline published';
  String get nonApprovalNote =>
      'Publication does not guarantee approval. The issuing agency assesses '
      'eligibility, amount, and deadline.';
}

class Guidance {
  const Guidance({
    required this.id,
    required this.title,
    required this.sub,
    required this.icon,
    this.isCpr = false,
  });

  final String id;
  final String title;
  final String sub;
  final String icon;
  final bool isCpr;
}

class CprSection {
  const CprSection({
    required this.letter,
    required this.title,
    required this.body,
  });

  final String letter;
  final String title;
  final String body;
}

class CprAge {
  const CprAge({required this.name, required this.detail});

  final String name;
  final String detail;
}

class CprGuidance {
  const CprGuidance({
    required this.title,
    required this.review,
    required this.version,
    required this.sections,
    required this.ages,
    required this.adult,
    required this.child,
    required this.infant,
    required this.untrained,
    required this.trained,
  });

  final String title;
  final String review;
  final String version;
  final List<CprSection> sections;
  final List<CprAge> ages;
  final List<String> adult;
  final List<String> child;
  final List<String> infant;
  final List<String> untrained;
  final List<String> trained;
}

class CareActivity {
  const CareActivity({
    required this.action,
    required this.detail,
    required this.when,
    required this.tone,
  });

  final String action;
  final String detail;
  final String when;
  final EcTone tone;
}

abstract final class CareData {
  static const city = 'Cabadbaran City';

  static const allFacilities = <Facility>[
    Facility(
      id: 'cdh',
      name: 'Cabadbaran District Hospital',
      type: 'District hospital',
      ownership: 'Provincial government',
      address: 'Barangay 9, Cabadbaran City',
      distance: '1.2 km',
      drive: '6 min',
      open24: true,
      er: 'Open 24/7',
      erTone: EcTone.green,
      verified: '2026-11-28',
      publication: 'Published',
      verification: 'Verified',
      phone: '(085) 818-1234',
      phoneLabel: 'Main line',
      entrance:
          'Use the main gate on Rizal Street. The emergency entrance is on the '
          'north side, under the green canopy.',
      source: 'DOH CHD Caraga',
      sourceUrl: 'doh.gov.ph',
      services: [
        FacilityService(name: 'Emergency room', status: 'Available 24/7'),
        FacilityService(name: 'Inpatient care', status: 'Available'),
        FacilityService(name: 'Laboratory', status: 'Available'),
        FacilityService(
          name: 'Imaging / X-ray',
          status: 'Limited hours',
          tone: EcTone.amber,
        ),
        FacilityService(name: 'Pharmacy', status: 'Available'),
      ],
    ),
    Facility(
      id: 'duay',
      name: 'Duay General Hospital',
      type: 'Private hospital',
      ownership: 'Private',
      address: 'Barangay 4, Cabadbaran City',
      distance: '1.8 km',
      drive: '8 min',
      open24: true,
      er: 'Open 24/7',
      erTone: EcTone.green,
      verified: '2026-11-26',
      publication: 'Published',
      verification: 'Verified',
      phone: '(085) 818-5678',
      phoneLabel: 'Emergency desk',
      entrance:
          'Enter through the covered driveway on Mabini Street. The ER is '
          'immediately to the right.',
      source: 'Facility submission',
      sourceUrl: 'duayhospital.example',
      accent: EcTone.blue,
      services: [
        FacilityService(name: 'Emergency room', status: 'Available 24/7'),
        FacilityService(name: 'Surgery', status: 'Available'),
        FacilityService(name: 'Maternity', status: 'Available'),
        FacilityService(name: 'Laboratory', status: 'Available'),
      ],
    ),
    Facility(
      id: 'cho',
      name: 'Cabadbaran City Health Office',
      type: 'Primary care',
      ownership: 'City government',
      address: 'City Hall compound, Cabadbaran City',
      distance: '0.6 km',
      drive: '3 min',
      open24: false,
      er: 'No emergency room',
      erTone: EcTone.gray,
      verified: '2026-11-29',
      publication: 'Published',
      verification: 'Verified',
      phone: '(085) 818-9000',
      phoneLabel: 'Front desk',
      entrance:
          'At the City Hall compound, use the left walkway beside the flagpole. '
          'The clinic is on the ground floor.',
      source: 'City Health Office',
      sourceUrl: 'cabadbaran.gov.ph',
      accent: EcTone.amber,
      services: [
        FacilityService(name: 'Primary care', status: 'Available'),
        FacilityService(name: 'Immunization', status: 'Available'),
        FacilityService(name: 'Prenatal care', status: 'Available'),
        FacilityService(name: 'TB DOTS', status: 'Available'),
      ],
    ),
    Facility(
      id: 'santiago',
      name: 'Santiago Birthing Home',
      type: 'Birthing home',
      ownership: 'Private',
      address: 'Barangay 2, Cabadbaran City',
      distance: '2.6 km',
      drive: '9 min',
      open24: true,
      er: 'Maternity only',
      erTone: EcTone.amber,
      verified: '2026-11-18',
      publication: 'Published',
      verification: 'Verified',
      phone: '(085) 818-2211',
      phoneLabel: 'Birthing desk',
      entrance:
          'Street-level entrance beside the pharmacy. Ring the night bell after '
          '8:00 PM.',
      source: 'Facility submission',
      sourceUrl: 'santiagobirthing.example',
      accent: EcTone.amber,
      services: [
        FacilityService(name: 'Maternity', status: 'Available 24/7'),
        FacilityService(name: 'Prenatal care', status: 'Available'),
        FacilityService(name: 'Newborn care', status: 'Available'),
      ],
    ),
    Facility(
      id: 'cmc',
      name: 'Cabadbaran Medical Center',
      type: 'Private hospital',
      ownership: 'Private',
      address: 'Barangay 7, Cabadbaran City',
      distance: '2.1 km',
      drive: '7 min',
      open24: true,
      er: 'Needs review',
      erTone: EcTone.amber,
      verified: '2026-11-24',
      publication: 'Needs review',
      verification: 'Needs review',
      phone: '',
      phoneLabel: 'Not published',
      entrance: 'Conflicting entrance notes from two sources.',
      source: 'DeepSearch candidate',
      sourceUrl: 'deepsearch',
      accent: EcTone.blue,
      services: [
        FacilityService(
          name: 'Emergency room',
          status: 'Conflicting reports',
          tone: EcTone.amber,
        ),
        FacilityService(
          name: 'Inpatient care',
          status: 'Unconfirmed',
          tone: EcTone.gray,
        ),
      ],
    ),
    Facility(
      id: 'rhu',
      name: 'Rural Health Unit — Tubay',
      type: 'Primary care',
      ownership: 'Provincial government',
      address: 'Poblacion, Tubay',
      distance: '8.4 km',
      drive: '16 min',
      open24: false,
      er: 'No emergency room',
      erTone: EcTone.gray,
      verified: '2026-11-20',
      publication: 'Published',
      verification: 'Verified',
      phone: '(085) 818-3344',
      phoneLabel: 'Front desk',
      entrance: 'Beside the Tubay municipal hall. Use the ramp on the right side.',
      source: 'DOH CHD Caraga',
      sourceUrl: 'doh.gov.ph',
      services: [
        FacilityService(name: 'Primary care', status: 'Available'),
        FacilityService(name: 'Immunization', status: 'Available'),
        FacilityService(name: 'Prenatal care', status: 'Available'),
      ],
    ),
  ];

  static const allProgrammes = <Programme>[
    Programme(
      id: 'malasakit',
      name: 'Malasakit Center — hospital bill assistance',
      agency: 'DOH / Malasakit Center',
      category: 'Hospital bills',
      description:
          'One-stop desk inside participating hospitals that coordinates medical '
          'financial assistance from PhilHealth, PCSO, DSWD and the LGU.',
      benefit: 'Partial or full coverage of hospital charges, subject to assessment.',
      eligibility:
          'Indigent or financially disadvantaged patient admitted in a '
          'participating hospital.',
      requirements: [
        'Hospital bill or statement of account',
        'Valid ID',
        'Clinical summary or medical abstract',
      ],
      coverage: 'Participating hospitals',
      contact: 'Malasakit desk at the hospital',
      source: 'DOH Malasakit Center',
      sourceUrl: 'doh.gov.ph',
      verified: '2026-11-27',
      publication: 'Published',
      verification: 'Verified',
    ),
    Programme(
      id: 'aics',
      name: 'AICS — Assistance to Individuals in Crisis Situation',
      agency: 'DSWD',
      category: 'Financial aid',
      categoryTone: EcTone.blue,
      description:
          'Crisis assistance for medical, burial, transportation and other urgent needs.',
      benefit: 'Cash or guarantee letter depending on assessment.',
      eligibility:
          'Individuals or families in crisis, assessed by a DSWD social worker.',
      requirements: [
        'Barangay certification or certificate of indigency',
        'Valid ID',
        'Supporting documents for the crisis',
      ],
      coverage: 'Cabadbaran City and nearby municipalities',
      contact: 'DSWD Field Office',
      source: 'DSWD',
      sourceUrl: 'dswd.gov.ph',
      verified: '2026-11-22',
      publication: 'Published',
      verification: 'Verified',
    ),
    Programme(
      id: 'pcso',
      name: 'PCSO Medical Assistance',
      agency: 'Philippine Charity Sweepstakes Office',
      category: 'Medical assistance',
      categoryTone: EcTone.amber,
      description:
          'Individual medical assistance for hospitalisation, dialysis, '
          'chemotherapy and other treatment costs.',
      benefit: 'Guarantee letter or reimbursement, subject to PCSO evaluation.',
      eligibility: 'Filipino citizen with a medical need and supporting documents.',
      requirements: [
        'PCSO request form',
        'Medical abstract or clinical summary',
        'Hospital bill or estimate',
        'Valid ID',
      ],
      coverage: 'Nationwide',
      contact: 'PCSO branch',
      source: 'PCSO',
      sourceUrl: 'pcso.gov.ph',
      verified: '2026-11-19',
      publication: 'Published',
      verification: 'Verified',
    ),
    Programme(
      id: 'philhealth-dialysis',
      name: 'PhilHealth dialysis benefit',
      agency: 'PhilHealth',
      category: 'Dialysis',
      description:
          'Case-rate coverage for outpatient haemodialysis sessions for eligible members.',
      benefit: 'Coverage per session, subject to PhilHealth case rates.',
      eligibility:
          'Active PhilHealth member or dependent with dialysis prescription.',
      requirements: [
        'PhilHealth ID or member record',
        'Dialysis prescription and clinical summary',
        'Accredited dialysis facility',
      ],
      coverage: 'Accredited facilities',
      contact: 'PhilHealth office',
      source: 'PhilHealth',
      sourceUrl: 'philhealth.gov.ph',
      verified: '2026-11-25',
      publication: 'Published',
      verification: 'Verified',
    ),
    Programme(
      id: 'city-medical',
      name: 'Cabadbaran City medical assistance',
      agency: 'City Government of Cabadbaran',
      category: 'Local assistance',
      categoryTone: EcTone.blue,
      description:
          'Local medical assistance for residents, subject to the City Health '
          'Office assessment.',
      benefit: 'Amount not published.',
      eligibility: 'Cabadbaran City resident with a medical need.',
      requirements: ['Barangay certification', 'Valid ID', 'Medical documents'],
      coverage: 'Cabadbaran City residents',
      deadline: '2026-12-15',
      contact: 'City Health Office',
      source: 'City Health Office',
      sourceUrl: 'cabadbaran.gov.ph',
      verified: '2026-11-28',
      publication: 'Needs review',
      verification: 'Needs review',
    ),
  ];

  static const guidance = <Guidance>[
    Guidance(id: 'breathing', title: 'Difficulty breathing', sub: 'Asthma, allergy, COPD', icon: 'air'),
    Guidance(id: 'unresponsive', title: 'Unresponsive', sub: 'Not waking up', icon: 'person_off'),
    Guidance(id: 'not-breathing', title: 'Not breathing', sub: 'Start CPR', icon: 'monitor_heart'),
    Guidance(id: 'bleeding', title: 'Severe bleeding', sub: 'Pressure and cover', icon: 'bloodtype'),
    Guidance(id: 'choking', title: 'Choking', sub: 'Back blows, thrusts', icon: 'sos'),
    Guidance(id: 'seizure', title: 'Seizure', sub: 'Protect the head', icon: 'bolt'),
    Guidance(id: 'chest-pain', title: 'Chest pain', sub: 'Heart attack signs', icon: 'favorite'),
    Guidance(id: 'stroke', title: 'Stroke', sub: 'Face, arm, speech', icon: 'psychology'),
    Guidance(id: 'burns', title: 'Burns', sub: 'Cool, cover, call', icon: 'local_fire_department'),
    Guidance(id: 'poisoning', title: 'Poisoning', sub: 'Do not induce vomiting', icon: 'science'),
    Guidance(id: 'cpr', title: 'CPR — adult, child and infant', sub: 'Compressions and AED', icon: 'ecg_heart', isCpr: true),
  ];

  static const cpr = CprGuidance(
    title: 'CPR — adult, child and infant',
    review: 'REVIEWED',
    version: '1.0-approved · 2026-11-30',
    sections: [
      CprSection(
        letter: 'A',
        title: 'Recognize the emergency',
        body:
            'The person is unresponsive and not breathing normally. Shout for '
            'help, tap the shoulders (adult/child) or the sole of the foot (infant).',
      ),
      CprSection(
        letter: 'B',
        title: 'What to do',
        body:
            'Call 911 or ask someone to call. Start chest compressions '
            'immediately. Push hard and fast in the centre of the chest. Use an '
            'AED as soon as it arrives.',
      ),
      CprSection(
        letter: 'C',
        title: 'What NOT to do',
        body:
            'Do not check for a pulse if you are untrained. Do not stop '
            'compressions until help takes over or the person recovers.',
      ),
      CprSection(
        letter: 'D',
        title: 'What to tell emergency responders',
        body:
            'Your exact location, landmark, floor or room, and how to reach you. '
            'Say whether the person is breathing, conscious, and whether an AED '
            'is available.',
      ),
      CprSection(
        letter: 'E',
        title: 'Visual demonstration',
        body:
            'No approved demonstration video is published yet. This is a text '
            'cue, not a substitute for practical training.',
      ),
      CprSection(
        letter: 'F',
        title: 'Emergency call shortcut',
        body:
            'Call 911 now. EmergenC does not receive the call, dispatch anyone, '
            'or track a response.',
      ),
    ],
    ages: [
      CprAge(name: 'Adult', detail: 'Two hands · 5–6 cm · 100–120/min'),
      CprAge(name: 'Child', detail: 'One or two hands · 1/3 depth · 100–120/min'),
      CprAge(name: 'Infant', detail: 'Two fingers · 4 cm · 100–120/min'),
    ],
    adult: [
      'Check responsiveness by shouting and tapping the shoulders.',
      'Place the heel of one hand in the centre of the chest, the other on top.',
      'Push at least 5–6 cm deep at 100–120 per minute.',
      'Trained: 30 compressions then 2 rescue breaths.',
    ],
    child: [
      'Check responsiveness by shouting and tapping the shoulders.',
      'Use one or two hands in the centre of the chest.',
      'Push about one third of the chest depth at 100–120 per minute.',
      'Trained: 30 compressions then 2 breaths (15:2 with two rescuers).',
    ],
    infant: [
      'Check responsiveness by tapping the sole of the foot.',
      'Use two fingers or the two-thumb technique in the centre of the chest.',
      'Push about 4 cm deep at 100–120 per minute.',
      'Trained: 30 compressions then 2 gentle breaths.',
    ],
    untrained: [
      'Hands-only CPR: push hard and fast in the centre of the chest.',
      'Do not check for a pulse.',
      'Do not stop until help or an AED arrives.',
    ],
    trained: [
      '30 compressions followed by 2 rescue breaths.',
      'Use the AED as soon as it arrives and follow its prompts.',
      'Continue until help takes over or the person recovers.',
    ],
  );

  static const activity = <CareActivity>[
    CareActivity(
      action: 'Published',
      detail: 'Cabadbaran District Hospital · emergency services confirmed',
      when: 'Today, 9:12 AM',
      tone: EcTone.green,
    ),
    CareActivity(
      action: 'Verified',
      detail: 'City Health Office · hours and contacts re-checked',
      when: 'Yesterday, 4:40 PM',
      tone: EcTone.green,
    ),
    CareActivity(
      action: 'Needs review',
      detail: 'Cabadbaran Medical Center · conflicting entrance notes',
      when: 'Yesterday, 11:02 AM',
      tone: EcTone.amber,
    ),
  ];

  static List<Facility> get publicFacilities =>
      allFacilities.where((f) => f.isPublished).toList(growable: false);

  static List<Programme> get publicProgrammes =>
      allProgrammes.where((p) => p.isPublished).toList(growable: false);

  static Facility facilityById(String id) =>
      allFacilities.firstWhere((f) => f.id == id, orElse: () => allFacilities.first);

  static Programme programmeById(String id) =>
      allProgrammes.firstWhere((p) => p.id == id, orElse: () => allProgrammes.first);

  static Guidance guidanceById(String id) =>
      guidance.firstWhere((g) => g.id == id, orElse: () => guidance.last);
}

