import '../models/ec_models.dart';

/// Sample data only. No real residents, contact numbers, response times or
/// partner claims are represented here.
class EcSample {
  EcSample._();

  static List<EcReport> citizenReports() {
    final now = DateTime.now();
    return [
      EcReport(
        id: 'EMC-2416',
        cluster: EcCluster.fire,
        type: 'Severe bleeding',
        barangay: 'Poblacion 2',
        landmark: 'near the covered court',
        severity: EcSeverity.critical,
        status: EcReportStatus.inProgress,
        sentAt: now.subtract(const Duration(minutes: 5)),
        channel: EcChannel.app,
        note: 'Right leg cut by a tricycle. Bleeding through the cloth.',
        helperNeeded: const ['Ambulance', 'Paramedic'],
        acknowledged: true,
        mediaCount: 2,
        offices: const [
          'Cabadbaran District Hospital · Trauma',
          'City Health Office / EMS',
          'Butuan Medical Center',
        ],
        updates: [
          EcReportUpdate(
            text: 'Pressure applied. The bleeding has slowed.',
            by: 'You',
            at: now.subtract(const Duration(minutes: 2)),
          ),
          EcReportUpdate(
            text: 'Ambulance assigned. ETA about 6 minutes.',
            by: 'EMS',
            at: now.subtract(const Duration(minutes: 1)),
            demo: true,
          ),
        ],
      ),
      EcReport(
        id: 'EMC-2409',
        cluster: EcCluster.medical,
        type: 'Chest pain',
        barangay: 'Sanghan',
        landmark: 'near the barangay hall',
        severity: EcSeverity.major,
        status: EcReportStatus.sent,
        sentAt: now.subtract(const Duration(hours: 1)),
        channel: EcChannel.sms,
        note: 'Elder with chest pain and cold sweat. No name shared.',
        helperNeeded: const ['Ambulance', 'Oxygen'],
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2404',
        cluster: EcCluster.disaster,
        type: 'Drowning',
        barangay: 'Bay-ang',
        landmark: 'riverside',
        severity: EcSeverity.critical,
        status: EcReportStatus.escalated,
        sentAt: now.subtract(const Duration(days: 1)),
        channel: EcChannel.messenger,
        note: 'A child was pulled from the river. Breathing is weak.',
        helperNeeded: const ['Ambulance', 'Rescue'],
        escalated: true,
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2381',
        cluster: EcCluster.road,
        type: 'Motorcycle crash',
        barangay: 'Comagascas',
        landmark: 'farm-to-market road',
        severity: EcSeverity.minor,
        status: EcReportStatus.resolved,
        sentAt: now.subtract(const Duration(days: 3)),
        channel: EcChannel.app,
        note: 'Minor crash. Rider treated on scene.',
        helperNeeded: const ['Ambulance'],
        acknowledged: true,
        updates: const [],
      ),
    ];
  }

  static List<EcReport> inboxReports() {
    final now = DateTime.now();
    return [
      EcReport(
        id: 'EMC-2408',
        cluster: EcCluster.fire,
        type: 'Severe bleeding',
        barangay: 'Poblacion 2',
        landmark: 'near the covered court',
        severity: EcSeverity.critical,
        status: EcReportStatus.sent,
        sentAt: now.subtract(const Duration(minutes: 4)),
        channel: EcChannel.app,
        note: 'Deep cut on the right leg. Bleeding through a cloth.',
        helperNeeded: const ['Ambulance', 'Paramedic'],
        mediaCount: 2,
        offices: const [
          'Cabadbaran District Hospital · Trauma',
          'City Health Office / EMS',
          'Butuan Medical Center',
        ],
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2407',
        cluster: EcCluster.road,
        type: 'Vehicular crash',
        barangay: 'Sanghan',
        landmark: 'national highway',
        severity: EcSeverity.critical,
        status: EcReportStatus.sent,
        sentAt: now.subtract(const Duration(minutes: 7)),
        channel: EcChannel.sms,
        note: 'Two motorcycles involved. One rider is not moving.',
        helperNeeded: const ['Ambulance', 'Rescue'],
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2406',
        cluster: EcCluster.medical,
        type: 'Chest pain',
        barangay: 'Poblacion 9',
        landmark: 'near the city gym',
        severity: EcSeverity.major,
        status: EcReportStatus.sent,
        sentAt: now.subtract(const Duration(minutes: 10)),
        channel: EcChannel.phone,
        note: 'Caller-assisted intake. Caller did not give a name.',
        helperNeeded: const ['Ambulance', 'Oxygen'],
        offices: const [
          'Cabadbaran District Hospital · ER',
          'City Health Office / EMS',
          'RHU Cabadbaran',
        ],
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2402',
        cluster: EcCluster.fire,
        type: 'Burn injury',
        barangay: 'Comagascas',
        landmark: 'near the school',
        severity: EcSeverity.major,
        status: EcReportStatus.acknowledged,
        sentAt: now.subtract(const Duration(minutes: 18)),
        channel: EcChannel.messenger,
        note: 'Kitchen burn on the forearm. One photo attached.',
        helperNeeded: const ['Ambulance'],
        acknowledged: true,
        mediaCount: 1,
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2398',
        cluster: EcCluster.medical,
        type: 'Difficulty breathing',
        barangay: 'Bay-ang',
        landmark: 'riverside',
        severity: EcSeverity.critical,
        status: EcReportStatus.inProgress,
        sentAt: now.subtract(const Duration(minutes: 32)),
        channel: EcChannel.app,
        note: 'Asthma attack. Nebulizer needed. Patient is sitting upright.',
        helperNeeded: const ['Ambulance', 'Oxygen'],
        acknowledged: true,
        offices: const [
          'Cabadbaran District Hospital · ER',
          'City Health Office / EMS',
          'RHU Cabadbaran',
        ],
        updates: [
          EcReportUpdate(
            text: 'Ambulance en route. Keep the patient upright and calm.',
            by: 'EMS',
            at: now.subtract(const Duration(minutes: 12)),
            demo: true,
          ),
        ],
      ),
      EcReport(
        id: 'EMC-2390',
        cluster: EcCluster.medical,
        type: 'Stroke signs',
        barangay: 'Del Pilar',
        landmark: 'market area',
        severity: EcSeverity.major,
        status: EcReportStatus.inProgress,
        sentAt: now.subtract(const Duration(minutes: 51)),
        channel: EcChannel.web,
        note: 'Face drooping and slurred speech started 20 minutes ago.',
        helperNeeded: const ['Ambulance', 'Paramedic'],
        acknowledged: true,
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2374',
        cluster: EcCluster.medical,
        type: 'Fainting',
        barangay: 'Katugasan',
        landmark: 'sitio road',
        severity: EcSeverity.minor,
        status: EcReportStatus.resolved,
        sentAt: now.subtract(const Duration(hours: 3)),
        channel: EcChannel.sms,
        note: 'Patient fainted and woke up. Now alert and talking.',
        helperNeeded: const ['Ambulance'],
        acknowledged: true,
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2369',
        cluster: EcCluster.fire,
        type: 'Fracture',
        barangay: 'Poblacion 3',
        landmark: 'commercial row',
        severity: EcSeverity.minor,
        status: EcReportStatus.resolved,
        sentAt: now.subtract(const Duration(days: 1)),
        channel: EcChannel.phone,
        note: 'Fall from a low wall. Arm splinted on scene.',
        helperNeeded: const ['Ambulance'],
        acknowledged: true,
        updates: const [],
      ),
      EcReport(
        id: 'EMC-2411',
        cluster: EcCluster.welfare,
        type: 'Mental health crisis',
        barangay: 'Poblacion 3',
        landmark: 'safe location withheld',
        severity: EcSeverity.major,
        status: EcReportStatus.acknowledged,
        sentAt: now.subtract(const Duration(minutes: 14)),
        channel: EcChannel.phone,
        note:
            'Restricted case. Details visible to the mental health desk only.',
        helperNeeded: const ['Crisis counselor'],
        anonymous: true,
        acknowledged: true,
        offices: const [
          'City Health Office · Mental Health',
          'CSWDO Cabadbaran',
        ],
        updates: const [],
      ),
    ];
  }

  static const List<EcAlertItem> alerts = [
    EcAlertItem(
      title: 'ER wait time is longer tonight',
      body:
          'Cabadbaran District Hospital reports a 40-minute sample wait for non-critical cases. '
          'Critical arrivals are still seen first.',
      source: 'Cabadbaran District Hospital · sample',
      time: 'Today · 7:30 AM',
      kind: EcCluster.medical,
      official: true,
    ),
    EcAlertItem(
      title: 'Ambulance coverage is thin in Sanghan',
      body:
          'One sample ambulance is covering Sanghan and Comagascas this morning. '
          'Expect a longer ETA for non-critical calls.',
      source: 'City Health Office / EMS · sample',
      time: 'Today · 6:10 AM',
      kind: EcCluster.road,
      official: true,
    ),
    EcAlertItem(
      title: 'Heat index advisory',
      body:
          'A high heat index is expected this afternoon. Keep water nearby and check on '
          'elders. Official warnings come from PAGASA.',
      source: 'PAGASA via CDRRMO · sample',
      time: 'Today · 5:40 AM',
      kind: EcCluster.disaster,
      official: true,
    ),
  ];

  static const List<List<String>> nearbyReports = [
    [
      'Medical emergency',
      'Poblacion 2',
      '12 min',
      '2 requests · 1 ambulance assigned',
    ],
    ['Road crash', 'Sanghan', '30 min', 'Ambulance on scene'],
    ['Mass casualty', 'Bay-ang', '1 hr', 'Triage active'],
    ['Mental health', 'Comagascas', '2 hr', 'Crisis desk responding'],
  ];

  static const List<Map<String, dynamic>> directoryGroups = [
    {
      'title': 'Hospitals',
      'cluster': EcCluster.medical,
      'items': [
        ['Cabadbaran District Hospital', '[set by LGU]', 'ER · 24/7'],
        ['Butuan Medical Center', '[set by LGU]', 'Referral · 24/7'],
        ['Agusan del Norte Provincial Hospital', '[set by LGU]', 'ER · 24/7'],
      ],
    },
    {
      'title': 'Emergency services',
      'cluster': EcCluster.medical,
      'items': [
        ['City Health Office / EMS', '[set by LGU]', 'Ambulance desk'],
        ['RHU Cabadbaran', '[set by LGU]', 'On-call'],
        ['CDRRMO EMS Command', '[set by LGU]', 'Mass casualty'],
      ],
    },
    {
      'title': 'Specialty & support',
      'cluster': EcCluster.welfare,
      'items': [
        ['Mental health desk', '[set by LGU]', 'Crisis line'],
        ['CSWDO Cabadbaran', '[set by LGU]', 'Protection desk'],
        ['PNP Women & Children Desk', '[set by LGU]', 'Restricted desk'],
      ],
    },
    {
      'title': 'National hotlines',
      'cluster': EcCluster.disaster,
      'items': [
        ['911', '911', 'National emergency'],
        ['DOH hotline', '1555', 'Health advice'],
        ['NCMH crisis line', '1553', 'Mental health'],
      ],
    },
  ];

  static const List<Map<String, dynamic>> offices = [
    {
      'name': 'Cabadbaran District Hospital · ER',
      'level': 'DOH',
      'head': 'Emergency Room',
      'cluster': EcCluster.medical,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
    {
      'name': 'Butuan Medical Center',
      'level': 'DOH',
      'head': 'Referral desk',
      'cluster': EcCluster.medical,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
    {
      'name': 'City Health Office / EMS',
      'level': 'LGU',
      'head': 'City Health Officer',
      'cluster': EcCluster.medical,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
    {
      'name': 'RHU Cabadbaran',
      'level': 'LGU',
      'head': 'Rural Health Physician',
      'cluster': EcCluster.medical,
      'oncall': '[set by LGU]',
      'status': 'Gap flagged',
    },
    {
      'name': 'CDRRMO EMS Command',
      'level': 'LGU',
      'head': 'DRRM Officer',
      'cluster': EcCluster.disaster,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
    {
      'name': 'Cabadbaran District Hospital · Trauma',
      'level': 'DOH',
      'head': 'Trauma bay',
      'cluster': EcCluster.fire,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
    {
      'name': 'City Health Office · Mental Health',
      'level': 'LGU',
      'head': 'Mental health desk',
      'cluster': EcCluster.welfare,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
    {
      'name': 'Barangay Health Station · Sanghan',
      'level': 'LGU',
      'head': 'Barangay health worker',
      'cluster': EcCluster.peace,
      'oncall': '[set by LGU]',
      'status': 'Active',
    },
  ];

  static const List<Map<String, dynamic>> evacuationCenters = [
    {
      'name': 'Cabadbaran City Gym',
      'barangay': 'Poblacion 9',
      'capacity': '[set by LGU]',
      'occupancy': 52,
      'status': 'Open',
    },
    {
      'name': 'Sanghan Elementary School',
      'barangay': 'Sanghan',
      'capacity': '[set by LGU]',
      'occupancy': 88,
      'status': 'Near full',
    },
    {
      'name': 'Comagascas Covered Court',
      'barangay': 'Comagascas',
      'capacity': '[set by LGU]',
      'occupancy': 41,
      'status': 'Open',
    },
    {
      'name': 'Bay-ang Barangay Hall',
      'barangay': 'Bay-ang',
      'capacity': '[set by LGU]',
      'occupancy': 67,
      'status': 'Open',
    },
  ];

  static const List<Map<String, dynamic>> reliefRequests = [
    {
      'title': 'Poblacion 9 · 12 patients',
      'detail': 'Oxygen and dressing supplies',
      'status': 'Queued',
      'time': '6:18 AM',
    },
    {
      'title': 'Sanghan · 8 patients',
      'detail': 'Medicine and blankets',
      'status': 'Assigned',
      'time': '6:24 AM',
    },
    {
      'title': 'Bay-ang · 21 individuals',
      'detail': 'Hot meals; one elder needs maintenance medicine',
      'status': 'For validation',
      'time': '6:31 AM',
    },
    {
      'title': 'Comagascas · 5 families',
      'detail': 'Infant formula and hygiene kits',
      'status': 'Fulfilled',
      'time': '6:42 AM',
    },
  ];

  static const List<Map<String, dynamic>> abuseLog = [
    {
      'id': '+63 9•• ••• 214',
      'device': 'DEV-4A2',
      'reports': 14,
      'flags': 4,
      'last': 'Today 9:12 AM',
      'status': 'Blocked',
    },
    {
      'id': '+63 9•• ••• 887',
      'device': 'DEV-91C',
      'reports': 8,
      'flags': 3,
      'last': 'Today 8:44 AM',
      'status': 'Warned',
    },
    {
      'id': 'Device •••-F02',
      'device': 'WEB',
      'reports': 6,
      'flags': 2,
      'last': 'Yesterday',
      'status': 'Watch',
    },
    {
      'id': '+63 9•• ••• 501',
      'device': 'DEV-C73',
      'reports': 3,
      'flags': 0,
      'last': 'Yesterday',
      'status': 'Clear',
    },
    {
      'id': '+63 9•• ••• 344',
      'device': 'DEV-11B',
      'reports': 12,
      'flags': 3,
      'last': 'Nov 18',
      'status': 'Warned',
    },
  ];
}
