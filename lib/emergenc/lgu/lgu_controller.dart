import 'package:flutter/widgets.dart';

import 'data/demo_lgu_backend.dart';
import 'data/lgu_backend.dart';
import 'data/supabase_lgu_backend.dart';
import 'models/lgu_models.dart';

enum LguSection { facilities, assistance, settings }

extension LguSectionX on LguSection {
  String get label => switch (this) {
    LguSection.facilities => 'Facilities',
    LguSection.assistance => 'Assistance',
    LguSection.settings => 'Settings',
  };
}

LguBackend createLguBackend() {
  const url = String.fromEnvironment('SUPABASE_URL');
  const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isNotEmpty && anonKey.isNotEmpty) {
    return SupabaseLguBackend(baseUrl: url, anonKey: anonKey);
  }
  return DemoLguBackend();
}

class LguController extends ChangeNotifier {
  LguController({LguBackend? backend}) : _backend = backend ?? createLguBackend();

  final LguBackend _backend;

  LguSection section = LguSection.facilities;
  LguSession? session;
  List<LguFacility> facilities = const [];
  List<LguProgramme> programmes = const [];
  List<LguSearchSession> searches = const [];
  bool loading = true;
  bool busy = false;
  String? error;

  DiscoveryResult? facilityDiscovery;
  DiscoveryResult? assistanceDiscovery;
  bool searching = false;
  String? discoveryError;
  String? banner;

  LguBackend get backend => _backend;
  bool get isDemo => _backend.isDemo;
  String get modeLabel => _backend.modeLabel;
  bool get signedIn => session != null;
  LguUser? get user => session?.user;
  bool get isAdmin => user?.role == LguRole.lguAdmin;
  bool get isOperator => user?.role == LguRole.facilityOperator;

  Future<void> initialize() async {
    loading = true;
    notifyListeners();
    try {
      await _backend.load();
      session = _backend.session;
      if (session != null) await _loadData();
    } catch (error) {
      this.error = '$error';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      session = await _backend.signIn(email, password);
      section = LguSection.facilities;
      await _loadData();
      banner = null;
    } catch (error) {
      this.error = '$error';
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _backend.signOut();
    session = null;
    facilities = const [];
    programmes = const [];
    searches = const [];
    facilityDiscovery = null;
    assistanceDiscovery = null;
    banner = null;
    section = LguSection.facilities;
    notifyListeners();
  }

  void setSection(LguSection value) {
    section = value;
    notifyListeners();
  }

  void clearBanner() {
    banner = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await _loadData();
    } catch (error) {
      this.error = '$error';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _loadData() async {
    try {
      await _backend.expireDueAssistance();
    } catch (_) {
      // Expiry is best-effort on load; the public view also filters deadlines.
    }
    facilities = await _backend.facilities();
    programmes = await _backend.programmes();
    searches = await _backend.searches();
  }

  LguFacility? facility(String id) {
    for (final item in facilities) {
      if (item.id == id) return item;
    }
    return null;
  }

  LguProgramme? programme(String id) {
    for (final item in programmes) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> saveFacility(LguFacility facility) => _mutate(() async {
    await _backend.saveFacility(facility);
    banner = 'Facility saved.';
  });

  Future<void> operatorSubmitFacilityUpdate({
    required String facilityId,
    String? hoursSummary,
    String? mainContactNumber,
    String? emergencyAvailability,
    List<LguService>? availableServices,
    String? entranceAccessNote,
    String? facilityDescription,
  }) => _mutate(() async {
    await _backend.operatorSubmitFacilityUpdate(
      facilityId: facilityId,
      hoursSummary: hoursSummary,
      mainContactNumber: mainContactNumber,
      emergencyAvailability: emergencyAvailability,
      availableServices: availableServices,
      entranceAccessNote: entranceAccessNote,
      facilityDescription: facilityDescription,
    );
    banner = 'Operational update submitted for CHO verification.';
  });

  Future<void> saveProgramme(LguProgramme programme) => _mutate(() async {
    await _backend.saveProgramme(programme);
    banner = 'Assistance record saved.';
  });

  Future<List<DuplicateMatch>> findFacilityDuplicates(LguFacility facility) =>
      _backend.findFacilityDuplicates(facility);

  Future<List<DuplicateMatch>> findProgrammeDuplicates(
    LguProgramme programme,
  ) => _backend.findProgrammeDuplicates(programme);

  Future<void> mergeFacility(String sourceId, String targetId) =>
      _mutate(() async {
        await _backend.mergeFacility(sourceId, targetId);
        banner = 'Duplicate facility merged. Sources and history were preserved.';
      });

  Future<void> mergeProgramme(String sourceId, String targetId) =>
      _mutate(() async {
        await _backend.mergeProgramme(sourceId, targetId);
        banner =
            'Duplicate programme merged. Sources and history were preserved.';
      });

  Future<void> reviewFacility(
    String id,
    ReviewAction action, {
    String? remarks,
  }) => _mutate(() async {
    await _backend.reviewFacility(id, action, remarks: remarks);
    banner = 'Facility review recorded: ${action.label}.';
  });

  Future<void> publishFacility(String id) => _mutate(() async {
    await _backend.publishFacility(id);
    banner = 'Facility published. Citizens see the approved snapshot.';
  });

  Future<void> withdrawFacility(String id, {String? reason}) => _mutate(() async {
    await _backend.withdrawFacility(id, reason: reason);
    banner = 'Facility withdrawn from public listings.';
  });

  Future<void> reviewProgramme(
    String id,
    ReviewAction action, {
    String? remarks,
  }) => _mutate(() async {
    await _backend.reviewProgramme(id, action, remarks: remarks);
    banner = 'Assistance review recorded: ${action.label}.';
  });

  Future<void> publishProgramme(String id) => _mutate(() async {
    await _backend.publishProgramme(id);
    banner = 'Assistance published to the citizen app.';
  });

  Future<void> withdrawProgramme(String id, {String? reason}) =>
      _mutate(() async {
        await _backend.withdrawProgramme(id, reason: reason);
        banner = 'Assistance withdrawn from public listings.';
      });

  Future<void> runFacilitySearch(String query, String location) async {
    searching = true;
    discoveryError = null;
    notifyListeners();
    try {
      facilityDiscovery = await _backend.runFacilitySearch(
        query: query,
        location: location,
      );
      searches = await _backend.searches();
      banner =
          'Facility DeepSearch finished: ${facilityDiscovery!.artifacts.length} result(s). '
          'Nothing was approved or published.';
    } catch (error) {
      discoveryError = '$error';
    } finally {
      searching = false;
      notifyListeners();
    }
  }

  Future<void> runAssistanceSearch(String query, String location) async {
    searching = true;
    discoveryError = null;
    notifyListeners();
    try {
      assistanceDiscovery = await _backend.runAssistanceSearch(
        query: query,
        location: location,
      );
      searches = await _backend.searches();
      banner =
          'Assistance DeepSearch finished: ${assistanceDiscovery!.artifacts.length} result(s). '
          'Open Assistance to evaluate the artifacts.';
    } catch (error) {
      discoveryError = '$error';
    } finally {
      searching = false;
      notifyListeners();
    }
  }

  Future<void> saveDiscovery(DiscoveryArtifact artifact, String searchId) =>
      _mutate(() async {
        await _backend.saveDiscovery(artifact, searchId);
        banner =
            '${artifact.kind == 'assistance' ? 'Assistance artifact' : 'Facility'} saved as '
            'discovered and unpublished. It still needs review.';
      });

  Future<void> provisionOperator({
    required String userId,
    required String fullName,
    required String email,
    required String facilityId,
  }) => _mutate(() async {
    await _backend.provisionOperator(
      userId: userId,
      fullName: fullName,
      email: email,
      facilityId: facilityId,
    );
    banner = 'Operator provisioned.';
  });

  Future<void> setAccountStatus(String userId, String status) =>
      _mutate(() async {
        await _backend.setAccountStatus(userId, status);
        banner = 'Account status updated.';
      });

  Future<void> updateProfile(String fullName, {String? avatarUrl}) =>
      _mutate(() async {
        await _backend.updateProfile(fullName: fullName, avatarUrl: avatarUrl);
        session = _backend.session;
        banner = 'Profile updated.';
      });

  Future<void> changePassword(String currentPassword, String newPassword) =>
      _mutate(() async {
        await _backend.changePassword(currentPassword, newPassword);
        banner = 'Password updated.';
      });

  Future<void> _mutate(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      await _loadData();
    } catch (error) {
      this.error = '$error';
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

class LguScope extends InheritedNotifier<LguController> {
  const LguScope({
    super.key,
    required LguController controller,
    required super.child,
  }) : super(notifier: controller);

  static LguController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LguScope>();
    assert(scope != null, 'LguScope is missing above this context.');
    return scope!.notifier!;
  }
}
