import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

class ProfileStat {
  const ProfileStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
}

class ProfileChecklistItem {
  const ProfileChecklistItem({
    required this.title,
    required this.detail,
    required this.icon,
    required this.done,
    required this.weight,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool done;
  final double weight;
}

class ProfileHouseholdMember {
  const ProfileHouseholdMember({
    required this.name,
    required this.relation,
    required this.age,
    required this.note,
    required this.color,
    required this.medical,
  });

  final String name;
  final String relation;
  final String age;
  final String note;
  final Color color;
  final String medical;
}

class ProfileContact {
  const ProfileContact({
    required this.name,
    required this.relation,
    required this.number,
    required this.primary,
    required this.verified,
  });

  final String name;
  final String relation;
  final String number;
  final bool primary;
  final bool verified;
}

class ProfilePreference {
  const ProfilePreference({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.soft,
    required this.value,
  });

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color soft;
  final bool value;
}

class ProfileDevice {
  const ProfileDevice({
    required this.name,
    required this.detail,
    required this.lastSeen,
    required this.current,
    required this.trusted,
    required this.icon,
  });

  final String name;
  final String detail;
  final String lastSeen;
  final bool current;
  final bool trusted;
  final IconData icon;
}

class ProfileAccessEntry {
  const ProfileAccessEntry({
    required this.title,
    required this.detail,
    required this.time,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String title;
  final String detail;
  final String time;
  final IconData icon;
  final Color color;
  final Color soft;
}

class ProfileBadgeItem {
  const ProfileBadgeItem({
    required this.title,
    required this.detail,
    required this.icon,
    required this.earned,
    required this.color,
    required this.soft,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool earned;
  final Color color;
  final Color soft;
}

class ProfileAboutLink {
  const ProfileAboutLink({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color soft;
}

class ProfileDataSlice {
  const ProfileDataSlice({
    required this.label,
    required this.value,
    required this.color,
    required this.amount,
  });

  final String label;
  final String value;
  final Color color;
  final double amount;
}

class ProfileTip {
  const ProfileTip({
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

class ProfileSample {
  ProfileSample._();

  static const checklist = <ProfileChecklistItem>[
    ProfileChecklistItem(
      title: 'Verify your barangay',
      detail: 'Sanghan · sample resident record',
      icon: Icons.location_city_rounded,
      done: true,
      weight: .25,
    ),
    ProfileChecklistItem(
      title: 'Add an emergency contact',
      detail: 'Someone the desk can call if needed',
      icon: Icons.contact_phone_rounded,
      done: true,
      weight: .25,
    ),
    ProfileChecklistItem(
      title: 'Review privacy defaults',
      detail: 'Anonymous reporting is on',
      icon: Icons.visibility_off_rounded,
      done: true,
      weight: .20,
    ),
    ProfileChecklistItem(
      title: 'Add household members',
      detail: 'Helps care and evacuation planning',
      icon: Icons.groups_rounded,
      done: false,
      weight: .15,
    ),
    ProfileChecklistItem(
      title: 'Set a device lock',
      detail: 'Keep local reports private',
      icon: Icons.lock_rounded,
      done: false,
      weight: .15,
    ),
  ];

  static const stats = <ProfileStat>[
    ProfileStat(
      value: '4',
      label: 'Reports',
      icon: Icons.description_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    ProfileStat(
      value: '3',
      label: 'Active',
      icon: Icons.bolt_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    ProfileStat(
      value: '2',
      label: 'Contacts',
      icon: Icons.contact_phone_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    ProfileStat(
      value: '74%',
      label: 'Complete',
      icon: Icons.verified_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const household = <ProfileHouseholdMember>[
    ProfileHouseholdMember(
      name: 'Ka-barangay',
      relation: 'You',
      age: 'Adult',
      note: 'Primary account · anonymous by default',
      color: EcColors.emerald700,
      medical: 'No details shared',
    ),
    ProfileHouseholdMember(
      name: 'Member A',
      relation: 'Household',
      age: 'Adult',
      note: 'Sample member · name withheld in preview',
      color: EcColors.blue800,
      medical: 'Maintenance medicine',
    ),
    ProfileHouseholdMember(
      name: 'Member B',
      relation: 'Household',
      age: 'Child',
      note: 'Sample member · school-age',
      color: EcColors.amber800,
      medical: 'No details shared',
    ),
  ];

  static const contacts = <ProfileContact>[
    ProfileContact(
      name: 'Contact A',
      relation: 'Family',
      number: '+63 9•• ••• 214',
      primary: true,
      verified: true,
    ),
    ProfileContact(
      name: 'Contact B',
      relation: 'Neighbor',
      number: '+63 9•• ••• 887',
      primary: false,
      verified: true,
    ),
  ];

  static const preferences = <ProfilePreference>[
    ProfilePreference(
      key: 'anonymous',
      title: 'Anonymous by default',
      subtitle: 'Hide your name from EMS and neighbors',
      icon: Icons.visibility_off_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
      value: true,
    ),
    ProfilePreference(
      key: 'location',
      title: 'Share live location',
      subtitle: 'Only while a report is active',
      icon: Icons.my_location_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
      value: false,
    ),
    ProfilePreference(
      key: 'notifications',
      title: 'Advisory notifications',
      subtitle: 'Health alerts and nearby responses',
      icon: Icons.notifications_active_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
      value: true,
    ),
    ProfilePreference(
      key: 'quiet',
      title: 'Quiet hours',
      subtitle: 'Mute non-critical alerts overnight',
      icon: Icons.bedtime_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
      value: false,
    ),
    ProfilePreference(
      key: 'haptics',
      title: 'Haptics',
      subtitle: 'A short tap on important actions',
      icon: Icons.vibration_rounded,
      color: EcColors.med,
      soft: EcColors.medSoft,
      value: true,
    ),
    ProfilePreference(
      key: 'sound',
      title: 'Sound',
      subtitle: 'Tone for new advisories',
      icon: Icons.volume_up_rounded,
      color: EcColors.road,
      soft: EcColors.roadSoft,
      value: true,
    ),
    ProfilePreference(
      key: 'contrast',
      title: 'High contrast labels',
      subtitle: 'Stronger text on pale surfaces',
      icon: Icons.contrast_rounded,
      color: EcColors.peace,
      soft: EcColors.peaceSoft,
      value: false,
    ),
    ProfilePreference(
      key: 'largeText',
      title: 'Larger text',
      subtitle: 'One step up from the system size',
      icon: Icons.format_size_rounded,
      color: EcColors.fire,
      soft: EcColors.fireSoft,
      value: false,
    ),
  ];

  static const devices = <ProfileDevice>[
    ProfileDevice(
      name: 'This phone',
      detail: 'Android · EmergenC 1.0.0',
      lastSeen: 'Active now',
      current: true,
      trusted: true,
      icon: Icons.smartphone_rounded,
    ),
    ProfileDevice(
      name: 'Tablet',
      detail: 'Android · sample device',
      lastSeen: '2 days ago',
      current: false,
      trusted: false,
      icon: Icons.tablet_rounded,
    ),
    ProfileDevice(
      name: 'Browser session',
      detail: 'Chrome · sample preview',
      lastSeen: '5 days ago',
      current: false,
      trusted: false,
      icon: Icons.language_rounded,
    ),
  ];

  static const accessLog = <ProfileAccessEntry>[
    ProfileAccessEntry(
      title: 'You opened the app',
      detail: 'This phone · sample session',
      time: 'Just now',
      icon: Icons.phone_android_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    ProfileAccessEntry(
      title: 'Report history viewed',
      detail: 'Local only · no office access',
      time: 'Today · 8:12 AM',
      icon: Icons.description_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    ProfileAccessEntry(
      title: 'Privacy settings opened',
      detail: 'You reviewed what EMS can see',
      time: 'Yesterday · 6:40 PM',
      icon: Icons.lock_outline_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    ProfileAccessEntry(
      title: 'Sample data reset',
      detail: 'Demo action · reports restored',
      time: '2 days ago',
      icon: Icons.restart_alt_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const badges = <ProfileBadgeItem>[
    ProfileBadgeItem(
      title: 'First report',
      detail: 'You shared your first case.',
      icon: Icons.send_rounded,
      earned: true,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    ProfileBadgeItem(
      title: 'Prepared household',
      detail: 'Go-bag and contacts started.',
      icon: Icons.backpack_rounded,
      earned: true,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    ProfileBadgeItem(
      title: 'Privacy first',
      detail: 'Anonymous reporting left on.',
      icon: Icons.visibility_off_rounded,
      earned: true,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    ProfileBadgeItem(
      title: 'Neighbor helper',
      detail: 'Add two household members.',
      icon: Icons.groups_rounded,
      earned: false,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const aboutLinks = <ProfileAboutLink>[
    ProfileAboutLink(
      title: 'Privacy policy',
      subtitle: 'Plain-language summary',
      icon: Icons.privacy_tip_outlined,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    ProfileAboutLink(
      title: 'Terms of use',
      subtitle: 'Demo build terms',
      icon: Icons.gavel_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    ProfileAboutLink(
      title: 'Open-source licenses',
      subtitle: 'Packages used in this build',
      icon: Icons.code_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    ProfileAboutLink(
      title: 'Emergency disclaimer',
      subtitle: '911 remains the first line',
      icon: Icons.health_and_safety_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
  ];

  static const dataSlices = <ProfileDataSlice>[
    ProfileDataSlice(
      label: 'Reports',
      value: '4 records',
      color: EcColors.emerald600,
      amount: .42,
    ),
    ProfileDataSlice(
      label: 'Drafts',
      value: '1 draft',
      color: EcColors.amber,
      amount: .18,
    ),
    ProfileDataSlice(
      label: 'Media',
      value: '2 items',
      color: EcColors.blue,
      amount: .24,
    ),
    ProfileDataSlice(
      label: 'Settings',
      value: 'Light',
      color: EcColors.violet,
      amount: .16,
    ),
  ];

  static const tips = <ProfileTip>[
    ProfileTip(
      title: 'Anonymous is the default',
      body: 'Your name is hidden unless you choose to share it. Offices still receive what happened and where.',
      icon: Icons.visibility_off_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    ProfileTip(
      title: 'Location has a short life',
      body: 'Live location is only shared while a case is open. You can switch it off at any time.',
      icon: Icons.my_location_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    ProfileTip(
      title: 'Mental health cases are restricted',
      body: 'Mental health and protection requests go to the City Health mental health desk and CSWDO only.',
      icon: Icons.lock_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    ProfileTip(
      title: 'You can wipe this phone',
      body: 'Delete local history at any time. A real LGU may keep its own case record under its retention policy.',
      icon: Icons.delete_outline_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
    ProfileTip(
      title: 'One account, one voice',
      body: 'Sample accounts cannot be merged. Use one verified account so offices can follow up without duplicates.',
      icon: Icons.person_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];
}
