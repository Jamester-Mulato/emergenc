import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/ec_sample.dart';
import '../models/ec_models.dart';
import '../models/ec_saved_models.dart';

enum EcSurface { citizen, lgu }

enum EcLguSection {
  inbox,
  detail,
  eoc,
  disaster,
  intake,
  offices,
  routing,
  analytics,
  barangay,
  access,
  abuse,
  afterAction,
  settings,
  integrations,
}

class EcAppState extends ChangeNotifier {
  EcAppState() {
    reports.addAll(EcSample.citizenReports());
    inboxReports.addAll(EcSample.inboxReports());
    activeReport = reports.first;
    _applyPreviewRoute();
    unawaited(_hydrateSaved());
  }

  /// Preview-only deep links used by the design review:
  /// `?surface=citizen`, `?screen=eoc`, `?screen=analytics`, etc.
  void _applyPreviewRoute() {
    try {
      final params = Uri.base.queryParameters;
      if (params['surface'] == 'citizen') {
        forcedSurface = EcSurface.citizen;
      }
      if (params['surface'] == 'lgu') {
        forcedSurface = EcSurface.lgu;
      }
      final screen = params['screen'];
      if (screen != null) {
        const routes = <String, EcLguSection>{
          'inbox': EcLguSection.inbox,
          'detail': EcLguSection.detail,
          'eoc': EcLguSection.eoc,
          'disaster': EcLguSection.disaster,
          'intake': EcLguSection.intake,
          'offices': EcLguSection.offices,
          'routing': EcLguSection.routing,
          'analytics': EcLguSection.analytics,
          'barangay': EcLguSection.barangay,
          'access': EcLguSection.access,
          'abuse': EcLguSection.abuse,
          'afteraction': EcLguSection.afterAction,
          'settings': EcLguSection.settings,
          'integrations': EcLguSection.integrations,
        };
        final route = routes[screen];
        if (route != null) {
          lguSection = route;
          if (route == EcLguSection.detail && inboxReports.isNotEmpty) {
            selectedInboxId = inboxReports.first.id;
          }
        }
      }
      final role = params['role'];
      if (role == 'eoc') this.role = EcRole.eoc;
      if (role == 'admin') this.role = EcRole.admin;
      if (role == 'cswdo') this.role = EcRole.cswdo;
      if (role == 'barangay') this.role = EcRole.barangay;
    } catch (_) {
      // Uri.base is not meaningful on every platform; preview links are optional.
    }
  }

  final List<EcReport> reports = [];
  final List<EcReport> inboxReports = [];
  EcReport? activeReport;

  int citizenTab = 0;
  EcLguSection lguSection = EcLguSection.eoc;
  EcRole role = EcRole.bfp;
  EcSurface? forcedSurface;
  bool offline = false;
  bool disasterMode = false;
  bool anonymousDefault = true;
  bool shareLiveLocation = false;
  bool lguSignedIn = true;
  String language = 'English';
  String? selectedInboxId;

  // Emergency identity and Medical ID, editable from Profile. Demo values only.
  String fullName = 'Ka-barangay';
  String phone = '+63 917 555 0142';
  String bloodType = 'O+';
  String allergies = 'Penicillin, shellfish';
  String conditions = 'Asthma';
  String medications = 'Salbutamol inhaler';
  String emergencyContactName = 'Ana Cruz';
  String emergencyContactPhone = '+63 9••• ••• 204';
  bool organDonor = true;

  // Benefits / assistance layer. Citizen-entered until an LGU verifies it.
  String philhealthNumber = '12-345678901-2';
  String insurance = 'PhilHealth';
  String beneficiaryCategory = 'Adult';
  String assistanceNotes = 'No assistance requested yet.';
  DateTime? profileUpdatedAt = DateTime.now();
  DateTime? offlinePackSavedAt;

  String? primaryContactId;

  String get profileInitials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'EC';
    if (parts.length == 1) {
      final clean = parts.first.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (clean.isEmpty) return 'EC';
      return clean.length >= 2
          ? clean.substring(0, 2).toUpperCase()
          : clean.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  double get profileCompleteness {
    final fields = <bool>[
      fullName.trim().isNotEmpty,
      phone.trim().isNotEmpty,
      bloodType.trim().isNotEmpty,
      allergies.trim().isNotEmpty,
      conditions.trim().isNotEmpty,
      medications.trim().isNotEmpty,
      emergencyContactName.trim().isNotEmpty,
      emergencyContactPhone.trim().isNotEmpty,
      philhealthNumber.trim().isNotEmpty,
      insurance.trim().isNotEmpty,
    ];
    final filled = fields.where((value) => value).length;
    return filled / fields.length;
  }

  int get iceContactCount => personalContacts.length + 1;

  void updateMedicalId({
    String? fullName,
    String? phone,
    String? bloodType,
    String? allergies,
    String? conditions,
    String? medications,
    String? emergencyContactName,
    String? emergencyContactPhone,
    bool? organDonor,
    String? philhealthNumber,
    String? insurance,
    String? beneficiaryCategory,
    String? assistanceNotes,
  }) {
    if (fullName != null) this.fullName = fullName;
    if (phone != null) this.phone = phone;
    if (bloodType != null) this.bloodType = bloodType;
    if (allergies != null) this.allergies = allergies;
    if (conditions != null) this.conditions = conditions;
    if (medications != null) this.medications = medications;
    if (emergencyContactName != null) {
      this.emergencyContactName = emergencyContactName;
    }
    if (emergencyContactPhone != null) {
      this.emergencyContactPhone = emergencyContactPhone;
    }
    if (organDonor != null) this.organDonor = organDonor;
    if (philhealthNumber != null) this.philhealthNumber = philhealthNumber;
    if (insurance != null) this.insurance = insurance;
    if (beneficiaryCategory != null) {
      this.beneficiaryCategory = beneficiaryCategory;
    }
    if (assistanceNotes != null) this.assistanceNotes = assistanceNotes;
    profileUpdatedAt = DateTime.now();
    unawaited(_persistSaved());
    notifyListeners();
  }

  void setPrimaryContact(String? id) {
    primaryContactId = id;
    unawaited(_persistSaved());
    notifyListeners();
  }

  void saveOfflinePack() {
    offlinePackSavedAt = DateTime.now();
    unawaited(_persistSaved());
    notifyListeners();
  }

  /// Facilities saved from the care finder. Shared by Home, Map and Saved so a
  /// bookmark in one place is the same bookmark everywhere. These are
  /// persisted on the device and remain readable offline.
  final Set<String> savedFacilityIds = <String>{
    'cabadbaran-district',
    'duay-hospital',
    'city-health-office',
  };
  final Map<String, DateTime> savedFacilityAt = <String, DateTime>{
    'cabadbaran-district': DateTime.now(),
    'duay-hospital': DateTime.now(),
    'city-health-office': DateTime.now(),
  };
  final Map<String, String> facilityAliases = <String, String>{};
  final Set<String> pinnedGuideTitles = <String>{};
  final List<EcPersonalContact> personalContacts = <EcPersonalContact>[];
  String? primaryFacilityId;
  String? selectedFacilityId;

  static const _savedIdsKey = 'ec.savedFacilityIds';
  static const _savedAtKey = 'ec.savedFacilityAt';
  static const _savedAliasesKey = 'ec.savedFacilityAliases';
  static const _primaryFacilityKey = 'ec.primaryFacilityId';
  static const _pinnedGuidesKey = 'ec.pinnedGuideTitles';
  static const _personalContactsKey = 'ec.personalContacts';
  static const _profileKey = 'ec.emergencyProfile';
  static const _primaryContactKey = 'ec.primaryContactId';
  static const _offlinePackKey = 'ec.offlinePackSavedAt';

  bool isFacilitySaved(String id) => savedFacilityIds.contains(id);

  String aliasFor(String id) => facilityAliases[id] ?? '';

  void toggleFacilitySaved(String id) {
    if (!savedFacilityIds.add(id)) {
      savedFacilityIds.remove(id);
      savedFacilityAt.remove(id);
      facilityAliases.remove(id);
      if (primaryFacilityId == id) primaryFacilityId = null;
    } else {
      savedFacilityAt[id] = DateTime.now();
    }
    unawaited(_persistSaved());
    notifyListeners();
  }

  void setFacilityAlias(String id, String alias) {
    final trimmed = alias.trim();
    if (trimmed.isEmpty) {
      facilityAliases.remove(id);
    } else {
      facilityAliases[id] = trimmed;
    }
    unawaited(_persistSaved());
    notifyListeners();
  }

  void setPrimaryFacility(String? id) {
    primaryFacilityId = id;
    unawaited(_persistSaved());
    notifyListeners();
  }

  void toggleGuidePinned(String title) {
    if (!pinnedGuideTitles.add(title)) pinnedGuideTitles.remove(title);
    unawaited(_persistSaved());
    notifyListeners();
  }

  void addPersonalContact(EcPersonalContact contact) {
    personalContacts.add(contact);
    unawaited(_persistSaved());
    notifyListeners();
  }

  void updatePersonalContact(EcPersonalContact contact) {
    final index = personalContacts.indexWhere((item) => item.id == contact.id);
    if (index < 0) return;
    personalContacts[index] = contact;
    unawaited(_persistSaved());
    notifyListeners();
  }

  void removePersonalContact(String id) {
    personalContacts.removeWhere((contact) => contact.id == id);
    if (primaryContactId == id) primaryContactId = null;
    unawaited(_persistSaved());
    notifyListeners();
  }

  Future<void> _hydrateSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList(_savedIdsKey);
      if (ids != null) {
        savedFacilityIds
          ..clear()
          ..addAll(ids);
        savedFacilityAt.removeWhere((id, _) => !ids.contains(id));
        for (final id in ids) {
          savedFacilityAt.putIfAbsent(id, DateTime.now);
        }
      }
      final aliases = prefs.getString(_savedAliasesKey);
      if (aliases != null) {
        final decoded = jsonDecode(aliases);
        if (decoded is Map) {
          facilityAliases
            ..clear()
            ..addAll(decoded.map((key, value) => MapEntry('$key', '$value')));
        }
      }
      final savedAt = prefs.getString(_savedAtKey);
      if (savedAt != null) {
        final decoded = jsonDecode(savedAt);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final parsed = DateTime.tryParse('${entry.value}');
            if (parsed != null) savedFacilityAt['${entry.key}'] = parsed;
          }
        }
      }
      primaryFacilityId = prefs.getString(_primaryFacilityKey);
      final pinned = prefs.getStringList(_pinnedGuidesKey);
      if (pinned != null) {
        pinnedGuideTitles
          ..clear()
          ..addAll(pinned);
      }
      final contacts = prefs.getString(_personalContactsKey);
      if (contacts != null) {
        final decoded = jsonDecode(contacts);
        if (decoded is List) {
          personalContacts
            ..clear()
            ..addAll(
              decoded.whereType<Map>().map(
                (item) => EcPersonalContact.fromJson(
                  item.map((key, value) => MapEntry('$key', value)),
                ),
              ),
            );
        }
      }
      primaryContactId = prefs.getString(_primaryContactKey);
      final offlineAt = prefs.getString(_offlinePackKey);
      offlinePackSavedAt = offlineAt == null
          ? null
          : DateTime.tryParse(offlineAt);
      final profile = prefs.getString(_profileKey);
      if (profile != null) {
        final decoded = jsonDecode(profile);
        if (decoded is Map) {
          fullName = decoded['fullName'] as String? ?? fullName;
          phone = decoded['phone'] as String? ?? phone;
          bloodType = decoded['bloodType'] as String? ?? bloodType;
          allergies = decoded['allergies'] as String? ?? allergies;
          conditions = decoded['conditions'] as String? ?? conditions;
          medications = decoded['medications'] as String? ?? medications;
          emergencyContactName =
              decoded['emergencyContactName'] as String? ??
              emergencyContactName;
          emergencyContactPhone =
              decoded['emergencyContactPhone'] as String? ??
              emergencyContactPhone;
          organDonor = decoded['organDonor'] as bool? ?? organDonor;
          philhealthNumber =
              decoded['philhealthNumber'] as String? ?? philhealthNumber;
          insurance = decoded['insurance'] as String? ?? insurance;
          beneficiaryCategory =
              decoded['beneficiaryCategory'] as String? ?? beneficiaryCategory;
          assistanceNotes =
              decoded['assistanceNotes'] as String? ?? assistanceNotes;
          final updated = decoded['profileUpdatedAt'] as String?;
          profileUpdatedAt =
              (updated == null ? null : DateTime.tryParse(updated)) ??
              profileUpdatedAt;
        }
      }
      notifyListeners();
    } catch (_) {
      // Previews and tests may run without the preferences plugin.
    }
  }

  Future<void> _persistSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_savedIdsKey, savedFacilityIds.toList());
      await prefs.setString(
        _savedAtKey,
        jsonEncode(
          savedFacilityAt.map((id, at) => MapEntry(id, at.toIso8601String())),
        ),
      );
      await prefs.setString(_savedAliasesKey, jsonEncode(facilityAliases));
      if (primaryFacilityId == null) {
        await prefs.remove(_primaryFacilityKey);
      } else {
        await prefs.setString(_primaryFacilityKey, primaryFacilityId!);
      }
      await prefs.setStringList(_pinnedGuidesKey, pinnedGuideTitles.toList());
      await prefs.setString(
        _personalContactsKey,
        jsonEncode(
          personalContacts.map((contact) => contact.toJson()).toList(),
        ),
      );
      await prefs.setString(
        _profileKey,
        jsonEncode({
          'fullName': fullName,
          'phone': phone,
          'bloodType': bloodType,
          'allergies': allergies,
          'conditions': conditions,
          'medications': medications,
          'emergencyContactName': emergencyContactName,
          'emergencyContactPhone': emergencyContactPhone,
          'organDonor': organDonor,
          'philhealthNumber': philhealthNumber,
          'insurance': insurance,
          'beneficiaryCategory': beneficiaryCategory,
          'assistanceNotes': assistanceNotes,
          'profileUpdatedAt': profileUpdatedAt?.toIso8601String(),
        }),
      );
      if (primaryContactId == null) {
        await prefs.remove(_primaryContactKey);
      } else {
        await prefs.setString(_primaryContactKey, primaryContactId!);
      }
      if (offlinePackSavedAt == null) {
        await prefs.remove(_offlinePackKey);
      } else {
        await prefs.setString(
          _offlinePackKey,
          offlinePackSavedAt!.toIso8601String(),
        );
      }
    } catch (_) {
      // Persistence is best-effort; the in-memory state remains usable.
    }
  }

  void selectFacility(String? id) {
    selectedFacilityId = id;
    notifyListeners();
  }

  int get openReportCount => inboxReports
      .where(
        (r) =>
            r.status == EcReportStatus.sent ||
            r.status == EcReportStatus.acknowledged ||
            r.status == EcReportStatus.inProgress,
      )
      .length;

  int get unacknowledgedCount =>
      inboxReports.where((r) => r.status == EcReportStatus.sent).length;

  void setCitizenTab(int index) {
    citizenTab = index;
    notifyListeners();
  }

  void setLguSection(EcLguSection section) {
    lguSection = section;
    notifyListeners();
  }

  void setRole(EcRole value) {
    role = value;
    if (role == EcRole.eoc) {
      lguSection = EcLguSection.eoc;
    } else if (role == EcRole.barangay) {
      lguSection = EcLguSection.barangay;
    } else if (role == EcRole.admin) {
      lguSection = EcLguSection.offices;
    } else {
      lguSection = EcLguSection.inbox;
    }
    notifyListeners();
  }

  void signInLgu(EcRole value) {
    lguSignedIn = true;
    setRole(value);
    notifyListeners();
  }

  void signOutLgu() {
    lguSignedIn = false;
    notifyListeners();
  }

  void showCitizen() {
    forcedSurface = EcSurface.citizen;
    notifyListeners();
  }

  void showLgu() {
    forcedSurface = EcSurface.lgu;
    notifyListeners();
  }

  void followWindow() {
    forcedSurface = null;
    notifyListeners();
  }

  void setOffline(bool value) {
    offline = value;
    notifyListeners();
  }

  void setDisasterMode(bool value) {
    disasterMode = value;
    lguSection = value ? EcLguSection.disaster : EcLguSection.eoc;
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void setAnonymousDefault(bool value) {
    anonymousDefault = value;
    notifyListeners();
  }

  void setShareLiveLocation(bool value) {
    shareLiveLocation = value;
    notifyListeners();
  }

  void setSelectedInbox(EcReport report) {
    selectedInboxId = report.id;
    lguSection = EcLguSection.detail;
    notifyListeners();
  }

  EcReport? get selectedInbox {
    if (selectedInboxId == null) return null;
    for (final report in inboxReports) {
      if (report.id == selectedInboxId) return report;
    }
    return null;
  }

  void sendReport(EcReport report) {
    reports.insert(0, report);
    inboxReports.insert(0, report);
    activeReport = report;
    notifyListeners();
  }

  void acknowledge(EcReport report) {
    report.acknowledged = true;
    if (report.status == EcReportStatus.sent) {
      report.status = EcReportStatus.acknowledged;
    }
    notifyListeners();
  }

  void markEnRoute(EcReport report) {
    report.acknowledged = true;
    report.status = EcReportStatus.inProgress;
    notifyListeners();
  }

  void resolve(EcReport report) {
    report.acknowledged = true;
    report.status = EcReportStatus.resolved;
    notifyListeners();
  }

  void escalate(EcReport report) {
    report.escalated = true;
    report.status = EcReportStatus.escalated;
    notifyListeners();
  }

  void addUpdate(EcReport report, String text) {
    report.updates.insert(
      0,
      EcReportUpdate(text: text, by: 'You', at: DateTime.now()),
    );
    notifyListeners();
  }

  void addOfficeUpdate(EcReport report, String text, String office) {
    report.updates.insert(
      0,
      EcReportUpdate(text: text, by: office, at: DateTime.now(), demo: true),
    );
    notifyListeners();
  }

  void cancelReport(EcReport report, String reason) {
    report.status = EcReportStatus.resolved;
    report.updates.insert(
      0,
      EcReportUpdate(
        text: 'Report cancelled: $reason',
        by: 'You',
        at: DateTime.now(),
      ),
    );
    if (activeReport?.id == report.id) {
      activeReport = null;
    }
    notifyListeners();
  }

  void setActiveReport(EcReport report) {
    activeReport = report;
    notifyListeners();
  }

  void deleteHistory() {
    reports.clear();
    activeReport = null;
    notifyListeners();
  }

  void resetSampleData() {
    reports
      ..clear()
      ..addAll(EcSample.citizenReports());
    inboxReports
      ..clear()
      ..addAll(EcSample.inboxReports());
    activeReport = reports.first;
    notifyListeners();
  }
}

class EcScope extends InheritedNotifier<EcAppState> {
  const EcScope({super.key, required EcAppState state, required super.child})
    : super(notifier: state);

  static EcAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EcScope>();
    assert(scope != null, 'EcScope is missing above this widget.');
    return scope!.notifier!;
  }
}
