import '../models/lgu_models.dart';

class LguException implements Exception {
  const LguException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// The engine surface used by the LGU dashboard. Demo and hosted
/// implementations share it so the UI never contains a second set of rules.
abstract class LguBackend {
  bool get isDemo;
  String get modeLabel;
  LguSession? get session;

  Future<void> load();
  Future<LguSession> signIn(String email, String password);
  Future<void> signOut();

  Future<List<LguFacility>> facilities();
  Future<List<LguProgramme>> programmes();
  Future<List<LguSearchSession>> searches();

  Future<void> saveFacility(LguFacility facility);
  Future<void> saveProgramme(LguProgramme programme);

  Future<List<DuplicateMatch>> findFacilityDuplicates(LguFacility facility);
  Future<List<DuplicateMatch>> findProgrammeDuplicates(LguProgramme programme);
  Future<void> mergeFacility(String sourceId, String targetId);
  Future<void> mergeProgramme(String sourceId, String targetId);
  Future<int> expireDueAssistance();

  Future<void> operatorSubmitFacilityUpdate({
    required String facilityId,
    String? hoursSummary,
    String? mainContactNumber,
    String? emergencyAvailability,
    List<LguService>? availableServices,
    String? entranceAccessNote,
    String? facilityDescription,
  });

  Future<void> reviewFacility(
    String id,
    ReviewAction action, {
    String? remarks,
  });
  Future<void> publishFacility(String id);
  Future<void> withdrawFacility(String id, {String? reason});

  Future<void> reviewProgramme(
    String id,
    ReviewAction action, {
    String? remarks,
  });
  Future<void> publishProgramme(String id);
  Future<void> withdrawProgramme(String id, {String? reason});

  Future<DiscoveryResult> runFacilitySearch({
    required String query,
    required String location,
  });
  Future<DiscoveryResult> runAssistanceSearch({
    required String query,
    required String location,
  });
  Future<void> saveDiscovery(DiscoveryArtifact artifact, String searchId);

  Future<void> provisionOperator({
    required String userId,
    required String fullName,
    required String email,
    required String facilityId,
  });
  Future<void> setAccountStatus(String userId, String status);
  Future<void> updateProfile({required String fullName, String? avatarUrl});
  Future<void> changePassword(String currentPassword, String newPassword);
}
