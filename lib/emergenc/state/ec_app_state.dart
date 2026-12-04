import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ec_saved_models.dart';
import '../citizen/care/care_data.dart';
import '../data/repository.dart';

enum EcSurface { citizen, lgu }

/// The three City Health Office workspaces. There is no fourth.
enum EcLguSection { facilities, assistance, settings }

/// The two LGU login types. Facility operators are a restricted account type
/// inside the verifier end, not a third product end.
enum EcLguRole { choOfficer, facilityOperator }

extension EcLguRoleX on EcLguRole {
  String get label => switch (this) {
    EcLguRole.choOfficer => 'City Health Office officer',
    EcLguRole.facilityOperator => 'Facility operator',
  };

  String get short => switch (this) {
    EcLguRole.choOfficer => 'CHO',
    EcLguRole.facilityOperator => 'Operator',
  };
}

class EcAppState extends ChangeNotifier {
  EcAppState() {
    _applyPreviewRoute();
    unawaited(_hydrateSaved());
  }

  /// Preview-only deep links used by the design review:
  /// `?surface=citizen`, `?screen=facilities`, etc.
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
          'facilities': EcLguSection.facilities,
          'assistance': EcLguSection.assistance,
          'settings': EcLguSection.settings,
        };
        final route = routes[screen];
        if (route != null) lguSection = route;
      }
      final role = params['role'];
      if (role == 'cho' || role == 'operator') {
        this.role = role == 'operator'
            ? EcLguRole.facilityOperator
            : EcLguRole.choOfficer;
      }
    } catch (_) {
      // Uri.base is not meaningful on every platform; preview links are optional.
    }
  }

  int citizenTab = 0;
  EcLguSection lguSection = EcLguSection.facilities;
  EcLguRole role = EcLguRole.choOfficer;
  EcSurface? forcedSurface;
  bool offline = false;
  bool anonymousDefault = true;
  bool shareLiveLocation = false;
  bool lguSignedIn = false;
  String language = 'English';
  String? operatorFacilityId;

  // Basic citizen profile, editable from You. Demo values only.
  String fullName = 'Ka-barangay';
  String phone = '+63 917 555 0142';
  String bloodType = 'O+';
  String allergies = 'Penicillin, shellfish';
  String conditions = 'Asthma';
  String medications = 'Salbutamol inhaler';
  bool organDonor = true;
  String philhealthNumber = '12-345678901-2';
  String insurance = 'PhilHealth';
  String beneficiaryCategory = 'Adult';
  String assistanceNotes = 'No assistance requested yet.';
  String emergencyContactName = 'Ana Cruz';
  String emergencyContactPhone = '+63 9••• ••• 204';
  DateTime? profileUpdatedAt = DateTime.now();
  DateTime? offlinePackSavedAt;
  int dataVersion = 0;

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

  int get iceContactCount => personalContacts.length + 1;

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

  void updateProfile({
    String? fullName,
    String? phone,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? language,
  }) {
    if (fullName != null) this.fullName = fullName;
    if (phone != null) this.phone = phone;
    if (emergencyContactName != null) {
      this.emergencyContactName = emergencyContactName;
    }
    if (emergencyContactPhone != null) {
      this.emergencyContactPhone = emergencyContactPhone;
    }
    if (language != null) this.language = language;
    profileUpdatedAt = DateTime.now();
    unawaited(_persistSaved());
    notifyListeners();
  }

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

  void saveOfflinePack() {
    offlinePackSavedAt = DateTime.now();
    unawaited(_persistSaved());
    notifyListeners();
  }

  /// There is no incident or case history to delete in the healthcare build.
  /// The action remains in the restored profile so the privacy promise has a
  /// visible control rather than an empty menu row.
  void deleteHistory() {
    savedProgrammeIds.clear();
    pinnedGuideTitles.clear();
    unawaited(_persistSaved());
    notifyListeners();
  }

  void resetSampleData() {
    savedFacilityIds
      ..clear()
      ..addAll(const [
        'cabadbaran-district',
        'duay-hospital',
        'city-health-office',
      ]);
    savedFacilityAt
      ..clear()
      ..addEntries(
        const [
          'cabadbaran-district',
          'duay-hospital',
          'city-health-office',
        ].map((id) => MapEntry(id, DateTime.now())),
      );
    savedProgrammeIds.clear();
    facilityAliases.clear();
    primaryFacilityId = null;
    unawaited(_persistSaved());
    notifyListeners();
  }

  void setPrimaryContact(String? id) {
    primaryContactId = id;
    unawaited(_persistSaved());
    notifyListeners();
  }

  Future<void> refreshCitizenData() async {
    await CareData.loadLive();
    try {
      await healthcareRepository.programmes();
    } catch (_) {
      // The assistance screen surfaces the failure; keep any existing cache.
    }
    dataVersion++;
    if (CareData.lastSyncedAt != null) {
      offlinePackSavedAt = CareData.lastSyncedAt;
      unawaited(_persistSaved());
    }
    notifyListeners();
  }

  /// Facilities saved from the care finder. Shared by Care, Map and Saved so a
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
  final List<EcPersonalContact> personalContacts = <EcPersonalContact>[];
  final Set<String> savedProgrammeIds = <String>{};
  final Set<String> pinnedGuideTitles = <String>{};
  String? primaryFacilityId;
  String? selectedFacilityId;

  static const _savedIdsKey = 'ec.savedFacilityIds';
  static const _savedAtKey = 'ec.savedFacilityAt';
  static const _savedAliasesKey = 'ec.savedFacilityAliases';
  static const _primaryFacilityKey = 'ec.primaryFacilityId';
  static const _personalContactsKey = 'ec.personalContacts';
  static const _savedProgrammesKey = 'ec.savedProgrammeIds';
  static const _pinnedGuidesKey = 'ec.pinnedGuideTitles';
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

  void toggleProgrammeSaved(String id) {
    if (!savedProgrammeIds.add(id)) savedProgrammeIds.remove(id);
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
      final programmes = prefs.getStringList(_savedProgrammesKey);
      if (programmes != null) {
        savedProgrammeIds
          ..clear()
          ..addAll(programmes);
      }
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
          organDonor = decoded['organDonor'] as bool? ?? organDonor;
          philhealthNumber =
              decoded['philhealthNumber'] as String? ?? philhealthNumber;
          insurance = decoded['insurance'] as String? ?? insurance;
          beneficiaryCategory =
              decoded['beneficiaryCategory'] as String? ?? beneficiaryCategory;
          assistanceNotes =
              decoded['assistanceNotes'] as String? ?? assistanceNotes;
          emergencyContactName =
              decoded['emergencyContactName'] as String? ??
              emergencyContactName;
          emergencyContactPhone =
              decoded['emergencyContactPhone'] as String? ??
              emergencyContactPhone;
          language = decoded['language'] as String? ?? language;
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
      await prefs.setStringList(
        _savedProgrammesKey,
        savedProgrammeIds.toList(),
      );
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
          'organDonor': organDonor,
          'philhealthNumber': philhealthNumber,
          'insurance': insurance,
          'beneficiaryCategory': beneficiaryCategory,
          'assistanceNotes': assistanceNotes,
          'emergencyContactName': emergencyContactName,
          'emergencyContactPhone': emergencyContactPhone,
          'language': language,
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

  void setCitizenTab(int index) {
    citizenTab = index;
    notifyListeners();
  }

  void setLguSection(EcLguSection section) {
    lguSection = section;
    notifyListeners();
  }

  void setRole(EcLguRole value) {
    role = value;
    if (role == EcLguRole.facilityOperator) {
      lguSection = EcLguSection.facilities;
    }
    notifyListeners();
  }

  void signInLgu(EcLguRole value, {String? facilityId}) {
    lguSignedIn = true;
    operatorFacilityId = value == EcLguRole.facilityOperator
        ? facilityId ?? operatorFacilityId
        : null;
    setRole(value);
    notifyListeners();
  }

  void signOutLgu() {
    lguSignedIn = false;
    operatorFacilityId = null;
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
