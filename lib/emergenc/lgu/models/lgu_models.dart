import 'dart:convert';

enum LguRole { lguAdmin, facilityOperator }

extension LguRoleX on LguRole {
  String get label => switch (this) {
    LguRole.lguAdmin => 'City Health Office officer',
    LguRole.facilityOperator => 'Facility operator',
  };

  String get code => switch (this) {
    LguRole.lguAdmin => 'lgu_admin',
    LguRole.facilityOperator => 'facility_operator',
  };

  static LguRole parse(String? value) =>
      value == 'facility_operator' ? LguRole.facilityOperator : LguRole.lguAdmin;
}

enum VerificationStatus {
  discovered,
  pendingVerification,
  verified,
  needsReview,
  rejected,
}

extension VerificationStatusX on VerificationStatus {
  String get label => switch (this) {
    VerificationStatus.discovered => 'Discovered',
    VerificationStatus.pendingVerification => 'Pending verification',
    VerificationStatus.verified => 'Verified',
    VerificationStatus.needsReview => 'Needs review',
    VerificationStatus.rejected => 'Rejected',
  };

  String get code => switch (this) {
    VerificationStatus.discovered => 'discovered',
    VerificationStatus.pendingVerification => 'pending_verification',
    VerificationStatus.verified => 'verified',
    VerificationStatus.needsReview => 'needs_review',
    VerificationStatus.rejected => 'rejected',
  };

  static VerificationStatus parse(String? value) => switch (value) {
    'pending_verification' => VerificationStatus.pendingVerification,
    'verified' => VerificationStatus.verified,
    'needs_review' => VerificationStatus.needsReview,
    'rejected' => VerificationStatus.rejected,
    _ => VerificationStatus.discovered,
  };
}

enum PublicationStatus { unpublished, published, expired, withdrawn }

extension PublicationStatusX on PublicationStatus {
  String get label => switch (this) {
    PublicationStatus.unpublished => 'Unpublished',
    PublicationStatus.published => 'Published',
    PublicationStatus.expired => 'Expired',
    PublicationStatus.withdrawn => 'Withdrawn',
  };

  String get code => switch (this) {
    PublicationStatus.unpublished => 'unpublished',
    PublicationStatus.published => 'published',
    PublicationStatus.expired => 'expired',
    PublicationStatus.withdrawn => 'withdrawn',
  };

  static PublicationStatus parse(String? value) => switch (value) {
    'published' => PublicationStatus.published,
    'expired' => PublicationStatus.expired,
    'withdrawn' => PublicationStatus.withdrawn,
    _ => PublicationStatus.unpublished,
  };
}

enum ReviewAction { submit, approve, needsReview, reject, reverify }

extension ReviewActionX on ReviewAction {
  String get code => switch (this) {
    ReviewAction.submit => 'submit',
    ReviewAction.approve => 'approve',
    ReviewAction.needsReview => 'needs_review',
    ReviewAction.reject => 'reject',
    ReviewAction.reverify => 'reverify',
  };

  String get label => switch (this) {
    ReviewAction.submit => 'Submit for verification',
    ReviewAction.approve => 'Approve',
    ReviewAction.needsReview => 'Needs review',
    ReviewAction.reject => 'Reject',
    ReviewAction.reverify => 'Re-verify',
  };
}

enum Freshness { fresh, dueSoon, overdue, unknown }

extension FreshnessX on Freshness {
  String get label => switch (this) {
    Freshness.fresh => 'Fresh',
    Freshness.dueSoon => 'Review due soon',
    Freshness.overdue => 'Possibly outdated',
    Freshness.unknown => 'Not yet reviewed',
  };
}

class LguUser {
  const LguUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.assignedFacilityId,
    this.accountStatus = 'active',
    this.avatarUrl = '',
  });

  final String id;
  final String fullName;
  final String email;
  final LguRole role;
  final String? assignedFacilityId;
  final String accountStatus;
  final String avatarUrl;

  bool get isAdmin => role == LguRole.lguAdmin;

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'role': role.code,
    'assignedFacilityId': assignedFacilityId,
    'accountStatus': accountStatus,
    'avatarUrl': avatarUrl,
  };

  factory LguUser.fromJson(Map<String, dynamic> json) => LguUser(
    id: '${json['id']}',
    fullName: '${json['fullName'] ?? json['full_name'] ?? 'LGU officer'}',
    email: '${json['email'] ?? ''}',
    role: LguRoleX.parse('${json['role'] ?? json['account_role']}'),
    assignedFacilityId:
        (json['assignedFacilityId'] ?? json['assigned_facility_id']) as String?,
    accountStatus: '${json['accountStatus'] ?? json['account_status'] ?? 'active'}',
    avatarUrl: '${json['avatarUrl'] ?? json['avatar_url'] ?? ''}',
  );
}

class LguSession {
  const LguSession({
    required this.user,
    required this.accessToken,
    this.refreshToken = '',
    this.isDemo = false,
  });

  final LguUser user;
  final String accessToken;
  final String refreshToken;
  final bool isDemo;
}

class LguSource {
  const LguSource({
    required this.id,
    required this.relatedRecordId,
    required this.recordType,
    required this.title,
    required this.url,
    this.organization = '',
    this.sourceType = 'other',
    this.publicationDate,
    this.retrievalDate,
    this.reliabilityNotes = '',
  });

  final String id;
  final String relatedRecordId;
  final String recordType;
  final String title;
  final String url;
  final String organization;
  final String sourceType;
  final DateTime? publicationDate;
  final DateTime? retrievalDate;
  final String reliabilityNotes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'relatedRecordId': relatedRecordId,
    'recordType': recordType,
    'title': title,
    'url': url,
    'organization': organization,
    'sourceType': sourceType,
    'publicationDate': publicationDate?.toIso8601String(),
    'retrievalDate': retrievalDate?.toIso8601String(),
    'reliabilityNotes': reliabilityNotes,
  };

  factory LguSource.fromJson(Map<String, dynamic> json) => LguSource(
    id: '${json['id'] ?? json['source_id'] ?? ''}',
    relatedRecordId:
        '${json['relatedRecordId'] ?? json['related_record_id'] ?? ''}',
    recordType: '${json['recordType'] ?? json['record_type'] ?? 'facility'}',
    title: '${json['title'] ?? json['source_title'] ?? ''}',
    url: '${json['url'] ?? json['source_url'] ?? ''}',
    organization:
        '${json['organization'] ?? json['issuing_organization'] ?? ''}',
    sourceType: '${json['sourceType'] ?? json['source_type'] ?? 'other'}',
    publicationDate: _date(json['publicationDate'] ?? json['publication_date']),
    retrievalDate: _date(json['retrievalDate'] ?? json['retrieval_date']),
    reliabilityNotes:
        '${json['reliabilityNotes'] ?? json['source_reliability_notes'] ?? ''}',
  );
}

class LguService {
  const LguService({
    required this.name,
    this.availability = 'unknown',
    this.note = '',
  });

  final String name;
  final String availability;
  final String note;

  Map<String, dynamic> toJson() => {
    'name': name,
    'availability': availability,
    'note': note,
  };

  factory LguService.fromJson(Map<String, dynamic> json) => LguService(
    name: '${json['name'] ?? ''}',
    availability: '${json['availability'] ?? 'unknown'}',
    note: '${json['note'] ?? ''}',
  );
}

class LguHistoryEntry {
  const LguHistoryEntry({
    required this.action,
    this.remarks = '',
    this.responsibleUser,
    this.createdAt,
    this.previousValues,
    this.updatedValues,
  });

  final String action;
  final String remarks;
  final String? responsibleUser;
  final DateTime? createdAt;
  final Map<String, dynamic>? previousValues;
  final Map<String, dynamic>? updatedValues;

  Map<String, dynamic> toJson() => {
    'action': action,
    'remarks': remarks,
    'responsibleUser': responsibleUser,
    'createdAt': createdAt?.toIso8601String(),
    'previousValues': previousValues,
    'updatedValues': updatedValues,
  };

  factory LguHistoryEntry.fromJson(Map<String, dynamic> json) => LguHistoryEntry(
    action: '${json['action'] ?? ''}',
    remarks: '${json['remarks'] ?? ''}',
    responsibleUser: json['responsibleUser'] as String?,
    createdAt: _date(json['createdAt']),
    previousValues: json['previousValues'] as Map<String, dynamic>?,
    updatedValues: json['updatedValues'] as Map<String, dynamic>?,
  );
}

class LguFacility {
  const LguFacility({
    required this.id,
    required this.officialName,
    this.commonName = '',
    this.facilityType = 'hospital',
    this.ownership = 'unknown',
    this.address = '',
    this.latitude,
    this.longitude,
    this.entranceLatitude,
    this.entranceLongitude,
    this.entranceAccessNote = '',
    this.hoursSummary = '',
    this.mainContactNumber = '',
    this.facilityDescription = '',
    this.facilityImage = '',
    this.availableServices = const [],
    this.emergencyAvailability = '',
    this.verificationStatus = VerificationStatus.discovered,
    this.verifiedBy,
    this.verifiedAt,
    this.lastUpdatedAt,
    this.publicationStatus = PublicationStatus.unpublished,
    this.requiresReverification = false,
    this.publishedBy,
    this.publishedAt,
    this.publishedVersion = 0,
    this.publishedSnapshot,
    this.rejectionReason = '',
    this.duplicateOf,
    this.lastSourceRetrievedAt,
    this.nextReviewAt,
    this.sources = const [],
    this.history = const [],
    this.sourceConflicts = const [],
    this.discoveryMissingFields = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String officialName;
  final String commonName;
  final String facilityType;
  final String ownership;
  final String address;
  final double? latitude;
  final double? longitude;
  final double? entranceLatitude;
  final double? entranceLongitude;
  final String entranceAccessNote;
  final String hoursSummary;
  final String mainContactNumber;
  final String facilityDescription;
  final String facilityImage;
  final List<LguService> availableServices;
  final String emergencyAvailability;
  final VerificationStatus verificationStatus;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? lastUpdatedAt;
  final PublicationStatus publicationStatus;
  final bool requiresReverification;
  final String? publishedBy;
  final DateTime? publishedAt;
  final int publishedVersion;
  final Map<String, dynamic>? publishedSnapshot;
  final String rejectionReason;
  final String? duplicateOf;
  final DateTime? lastSourceRetrievedAt;
  final DateTime? nextReviewAt;
  final List<LguSource> sources;
  final List<LguHistoryEntry> history;
  final List<DiscoveryConflict> sourceConflicts;
  final List<String> discoveryMissingFields;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPublished => publicationStatus == PublicationStatus.published;
  bool get isVerified => verificationStatus == VerificationStatus.verified;

  bool get isPublic =>
      isPublished &&
      publishedSnapshot != null &&
      verifiedBy != null &&
      verifiedAt != null &&
      (verificationStatus == VerificationStatus.verified ||
          verificationStatus == VerificationStatus.pendingVerification);

  bool get needsReviewSoon {
    final due = nextReviewAt;
    return due != null && due.isBefore(DateTime.now());
  }

  Freshness get freshness {
    if (nextReviewAt == null && verifiedAt == null) return Freshness.unknown;
    final interval = const Duration(days: 180);
    final reviewDue = nextReviewAt ?? verifiedAt?.add(interval);
    final sourceDue = lastSourceRetrievedAt?.add(interval);
    return _freshness(_earliest(reviewDue, sourceDue));
  }

  List<String> get missingFields {
    final missing = <String>[];
    if (commonName.trim().isEmpty) missing.add('Common name');
    if (address.trim().isEmpty) missing.add('Address');
    if (latitude == null || longitude == null) missing.add('Building coordinates');
    if (entranceLatitude == null || entranceLongitude == null) {
      missing.add('Entrance coordinates');
    }
    if (entranceAccessNote.trim().isEmpty) missing.add('Entrance access note');
    if (hoursSummary.trim().isEmpty) missing.add('Hours summary');
    if (mainContactNumber.trim().isEmpty) missing.add('Main contact number');
    if (facilityDescription.trim().isEmpty) missing.add('Description');
    if (facilityImage.trim().isEmpty) missing.add('Facility image');
    if (availableServices.isEmpty) missing.add('Available services');
    if (emergencyAvailability.trim().isEmpty) {
      missing.add('Emergency availability');
    }
    if (sources.isEmpty) missing.add('Supporting sources');
    return missing;
  }

  LguFacility copyWith({
    String? officialName,
    String? commonName,
    String? facilityType,
    String? ownership,
    String? address,
    double? latitude,
    double? longitude,
    double? entranceLatitude,
    double? entranceLongitude,
    String? entranceAccessNote,
    String? hoursSummary,
    String? mainContactNumber,
    String? facilityDescription,
    String? facilityImage,
    List<LguService>? availableServices,
    String? emergencyAvailability,
    VerificationStatus? verificationStatus,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? lastUpdatedAt,
    PublicationStatus? publicationStatus,
    bool? requiresReverification,
    String? publishedBy,
    DateTime? publishedAt,
    int? publishedVersion,
    Map<String, dynamic>? publishedSnapshot,
    String? rejectionReason,
    String? duplicateOf,
    DateTime? lastSourceRetrievedAt,
    DateTime? nextReviewAt,
    List<LguSource>? sources,
    List<LguHistoryEntry>? history,
    List<DiscoveryConflict>? sourceConflicts,
    List<String>? discoveryMissingFields,
  }) {
    return LguFacility(
      id: id,
      officialName: officialName ?? this.officialName,
      commonName: commonName ?? this.commonName,
      facilityType: facilityType ?? this.facilityType,
      ownership: ownership ?? this.ownership,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      entranceLatitude: entranceLatitude ?? this.entranceLatitude,
      entranceLongitude: entranceLongitude ?? this.entranceLongitude,
      entranceAccessNote: entranceAccessNote ?? this.entranceAccessNote,
      hoursSummary: hoursSummary ?? this.hoursSummary,
      mainContactNumber: mainContactNumber ?? this.mainContactNumber,
      facilityDescription: facilityDescription ?? this.facilityDescription,
      facilityImage: facilityImage ?? this.facilityImage,
      availableServices: availableServices ?? this.availableServices,
      emergencyAvailability: emergencyAvailability ?? this.emergencyAvailability,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      publicationStatus: publicationStatus ?? this.publicationStatus,
      requiresReverification:
          requiresReverification ?? this.requiresReverification,
      publishedBy: publishedBy ?? this.publishedBy,
      publishedAt: publishedAt ?? this.publishedAt,
      publishedVersion: publishedVersion ?? this.publishedVersion,
      publishedSnapshot: publishedSnapshot ?? this.publishedSnapshot,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      duplicateOf: duplicateOf ?? this.duplicateOf,
      lastSourceRetrievedAt: lastSourceRetrievedAt ?? this.lastSourceRetrievedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      sources: sources ?? this.sources,
      history: history ?? this.history,
      sourceConflicts: sourceConflicts ?? this.sourceConflicts,
      discoveryMissingFields:
          discoveryMissingFields ?? this.discoveryMissingFields,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'officialName': officialName,
    'commonName': commonName,
    'facilityType': facilityType,
    'ownership': ownership,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'entranceLatitude': entranceLatitude,
    'entranceLongitude': entranceLongitude,
    'entranceAccessNote': entranceAccessNote,
    'hoursSummary': hoursSummary,
    'mainContactNumber': mainContactNumber,
    'facilityDescription': facilityDescription,
    'facilityImage': facilityImage,
    'availableServices': availableServices.map((s) => s.toJson()).toList(),
    'emergencyAvailability': emergencyAvailability,
    'verificationStatus': verificationStatus.code,
    'verifiedBy': verifiedBy,
    'verifiedAt': verifiedAt?.toIso8601String(),
    'lastUpdatedAt': lastUpdatedAt?.toIso8601String(),
    'publicationStatus': publicationStatus.code,
    'requiresReverification': requiresReverification,
    'publishedBy': publishedBy,
    'publishedAt': publishedAt?.toIso8601String(),
    'publishedVersion': publishedVersion,
    'publishedSnapshot': publishedSnapshot,
    'rejectionReason': rejectionReason,
    'duplicateOf': duplicateOf,
    'lastSourceRetrievedAt': lastSourceRetrievedAt?.toIso8601String(),
    'nextReviewAt': nextReviewAt?.toIso8601String(),
    'sources': sources.map((s) => s.toJson()).toList(),
    'history': history.map((h) => h.toJson()).toList(),
    'sourceConflicts': sourceConflicts.map((c) => c.toJson()).toList(),
    'discoveryMissingFields': discoveryMissingFields,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory LguFacility.fromJson(Map<String, dynamic> json) => LguFacility(
    id: '${json['id'] ?? json['facility_id'] ?? ''}',
    officialName: '${json['officialName'] ?? json['official_name'] ?? ''}',
    commonName: '${json['commonName'] ?? json['common_name'] ?? ''}',
    facilityType: '${json['facilityType'] ?? json['facility_type'] ?? 'hospital'}',
    ownership: '${json['ownership'] ?? 'unknown'}',
    address: '${json['address'] ?? ''}',
    latitude: _double(json['latitude']),
    longitude: _double(json['longitude']),
    entranceLatitude: _double(json['entranceLatitude'] ?? json['entrance_latitude']),
    entranceLongitude:
        _double(json['entranceLongitude'] ?? json['entrance_longitude']),
    entranceAccessNote:
        '${json['entranceAccessNote'] ?? json['entrance_access_note'] ?? ''}',
    hoursSummary: '${json['hoursSummary'] ?? json['hours_summary'] ?? ''}',
    mainContactNumber:
        '${json['mainContactNumber'] ?? json['main_contact_number'] ?? ''}',
    facilityDescription:
        '${json['facilityDescription'] ?? json['facility_description'] ?? ''}',
    facilityImage: '${json['facilityImage'] ?? json['facility_image'] ?? ''}',
    availableServices: _services(
      json['availableServices'] ?? json['available_services'],
    ),
    emergencyAvailability:
        '${json['emergencyAvailability'] ?? json['emergency_availability'] ?? ''}',
    verificationStatus: VerificationStatusX.parse(
      '${json['verificationStatus'] ?? json['verification_status']}',
    ),
    verifiedBy: (json['verifiedBy'] ?? json['verified_by']) as String?,
    verifiedAt: _date(json['verifiedAt'] ?? json['verified_at']),
    lastUpdatedAt: _date(json['lastUpdatedAt'] ?? json['last_updated_at']),
    publicationStatus: PublicationStatusX.parse(
      '${json['publicationStatus'] ?? json['publication_status']}',
    ),
    requiresReverification:
        (json['requiresReverification'] ??
                json['requires_reverification'] ??
                false) ==
            true,
    publishedBy: (json['publishedBy'] ?? json['published_by']) as String?,
    publishedAt: _date(json['publishedAt'] ?? json['published_at']),
    publishedVersion:
        (json['publishedVersion'] ?? json['published_version'] as num?)?.toInt() ??
        0,
    publishedSnapshot:
        (json['publishedSnapshot'] ?? json['published_snapshot'])
            as Map<String, dynamic>?,
    rejectionReason:
        '${json['rejectionReason'] ?? json['rejection_reason'] ?? ''}',
    duplicateOf: (json['duplicateOf'] ?? json['duplicate_of']) as String?,
    lastSourceRetrievedAt:
        _date(json['lastSourceRetrievedAt'] ?? json['last_source_retrieved_at']),
    nextReviewAt: _date(json['nextReviewAt'] ?? json['next_review_at']),
    sources: _sources(json['sources']),
    history: _history(json['history']),
    sourceConflicts: _conflicts(json['sourceConflicts'] ?? json['source_conflicts']),
    discoveryMissingFields: _strings(
      json['discoveryMissingFields'] ?? json['discovery_missing_fields'],
    ),
    createdAt: _date(json['createdAt'] ?? json['created_at']),
    updatedAt: _date(json['updatedAt'] ?? json['updated_at']),
  );
}

class LguProgramme {
  const LguProgramme({
    required this.id,
    required this.programName,
    this.issuingAgency = '',
    this.assistanceCategory = 'other',
    this.description = '',
    this.eligibleBeneficiaries = '',
    this.eligibilityConditions = '',
    this.requiredDocuments = const [],
    this.applicationProcedure = '',
    this.benefitCoverage = '',
    this.benefitAmount,
    this.geographicCoverage = '',
    this.applicationDeadline,
    this.officialContact = '',
    this.retrievalDate,
    this.publicationDate,
    this.verificationStatus = VerificationStatus.discovered,
    this.verifiedBy,
    this.verifiedAt,
    this.lastUpdatedAt,
    this.publicationStatus = PublicationStatus.unpublished,
    this.requiresReverification = false,
    this.publishedBy,
    this.publishedAt,
    this.publishedVersion = 0,
    this.publishedSnapshot,
    this.rejectionReason = '',
    this.duplicateOf,
    this.lastSourceRetrievedAt,
    this.nextReviewAt,
    this.sources = const [],
    this.history = const [],
    this.sourceConflicts = const [],
    this.discoveryMissingFields = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String programName;
  final String issuingAgency;
  final String assistanceCategory;
  final String description;
  final String eligibleBeneficiaries;
  final String eligibilityConditions;
  final List<String> requiredDocuments;
  final String applicationProcedure;
  final String benefitCoverage;
  final String? benefitAmount;
  final String geographicCoverage;
  final DateTime? applicationDeadline;
  final String officialContact;
  final DateTime? retrievalDate;
  final DateTime? publicationDate;
  final VerificationStatus verificationStatus;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? lastUpdatedAt;
  final PublicationStatus publicationStatus;
  final bool requiresReverification;
  final String? publishedBy;
  final DateTime? publishedAt;
  final int publishedVersion;
  final Map<String, dynamic>? publishedSnapshot;
  final String rejectionReason;
  final String? duplicateOf;
  final DateTime? lastSourceRetrievedAt;
  final DateTime? nextReviewAt;
  final List<LguSource> sources;
  final List<LguHistoryEntry> history;
  final List<DiscoveryConflict> sourceConflicts;
  final List<String> discoveryMissingFields;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPublished => publicationStatus == PublicationStatus.published;
  bool get isVerified => verificationStatus == VerificationStatus.verified;

  bool get isExpired {
    final deadline = applicationDeadline;
    if (deadline == null) return false;
    final today = DateTime.now();
    return DateTime(deadline.year, deadline.month, deadline.day)
        .isBefore(DateTime(today.year, today.month, today.day));
  }

  Freshness get freshness {
    if (nextReviewAt == null && verifiedAt == null) return Freshness.unknown;
    final interval = const Duration(days: 90);
    final reviewDue = nextReviewAt ?? verifiedAt?.add(interval);
    final sourceDue = lastSourceRetrievedAt?.add(interval);
    return _freshness(_earliest(reviewDue, sourceDue));
  }

  bool get displayExpired =>
      publicationStatus == PublicationStatus.published
          ? publishedIsExpired
          : isExpired;

  DateTime? get publishedDeadline {
    final value = publishedSnapshot?['application_deadline'];
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  bool get publishedIsExpired {
    final deadline = publishedDeadline;
    if (deadline == null) return false;
    final today = DateTime.now();
    return DateTime(deadline.year, deadline.month, deadline.day)
        .isBefore(DateTime(today.year, today.month, today.day));
  }

  bool get isPublic =>
      isPublished &&
      publishedSnapshot != null &&
      verifiedBy != null &&
      verifiedAt != null &&
      !publishedIsExpired &&
      (verificationStatus == VerificationStatus.verified ||
          verificationStatus == VerificationStatus.pendingVerification);

  List<String> get missingFields {
    final missing = <String>[];
    if (issuingAgency.trim().isEmpty) missing.add('Issuing agency');
    if (description.trim().isEmpty) missing.add('Description');
    if (eligibleBeneficiaries.trim().isEmpty) {
      missing.add('Eligible beneficiaries');
    }
    if (eligibilityConditions.trim().isEmpty) {
      missing.add('Eligibility conditions');
    }
    if (requiredDocuments.isEmpty) missing.add('Required documents');
    if (applicationProcedure.trim().isEmpty) {
      missing.add('Application procedure');
    }
    if (benefitCoverage.trim().isEmpty) missing.add('Benefit coverage');
    if (benefitAmount == null) missing.add('Benefit amount');
    if (geographicCoverage.trim().isEmpty) missing.add('Geographic coverage');
    if (applicationDeadline == null) missing.add('Application deadline');
    if (officialContact.trim().isEmpty) missing.add('Official contact');
    if (sources.isEmpty) missing.add('Supporting sources');
    return missing;
  }

  LguProgramme copyWith({
    String? programName,
    String? issuingAgency,
    String? assistanceCategory,
    String? description,
    String? eligibleBeneficiaries,
    String? eligibilityConditions,
    List<String>? requiredDocuments,
    String? applicationProcedure,
    String? benefitCoverage,
    String? benefitAmount,
    String? geographicCoverage,
    DateTime? applicationDeadline,
    String? officialContact,
    DateTime? retrievalDate,
    DateTime? publicationDate,
    VerificationStatus? verificationStatus,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? lastUpdatedAt,
    PublicationStatus? publicationStatus,
    bool? requiresReverification,
    String? publishedBy,
    DateTime? publishedAt,
    int? publishedVersion,
    Map<String, dynamic>? publishedSnapshot,
    String? rejectionReason,
    String? duplicateOf,
    DateTime? lastSourceRetrievedAt,
    DateTime? nextReviewAt,
    List<LguSource>? sources,
    List<LguHistoryEntry>? history,
    List<DiscoveryConflict>? sourceConflicts,
    List<String>? discoveryMissingFields,
  }) {
    return LguProgramme(
      id: id,
      programName: programName ?? this.programName,
      issuingAgency: issuingAgency ?? this.issuingAgency,
      assistanceCategory: assistanceCategory ?? this.assistanceCategory,
      description: description ?? this.description,
      eligibleBeneficiaries:
          eligibleBeneficiaries ?? this.eligibleBeneficiaries,
      eligibilityConditions:
          eligibilityConditions ?? this.eligibilityConditions,
      requiredDocuments: requiredDocuments ?? this.requiredDocuments,
      applicationProcedure:
          applicationProcedure ?? this.applicationProcedure,
      benefitCoverage: benefitCoverage ?? this.benefitCoverage,
      benefitAmount: benefitAmount ?? this.benefitAmount,
      geographicCoverage: geographicCoverage ?? this.geographicCoverage,
      applicationDeadline: applicationDeadline ?? this.applicationDeadline,
      officialContact: officialContact ?? this.officialContact,
      retrievalDate: retrievalDate ?? this.retrievalDate,
      publicationDate: publicationDate ?? this.publicationDate,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      publicationStatus: publicationStatus ?? this.publicationStatus,
      requiresReverification:
          requiresReverification ?? this.requiresReverification,
      publishedBy: publishedBy ?? this.publishedBy,
      publishedAt: publishedAt ?? this.publishedAt,
      publishedVersion: publishedVersion ?? this.publishedVersion,
      publishedSnapshot: publishedSnapshot ?? this.publishedSnapshot,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      duplicateOf: duplicateOf ?? this.duplicateOf,
      lastSourceRetrievedAt: lastSourceRetrievedAt ?? this.lastSourceRetrievedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      sources: sources ?? this.sources,
      history: history ?? this.history,
      sourceConflicts: sourceConflicts ?? this.sourceConflicts,
      discoveryMissingFields:
          discoveryMissingFields ?? this.discoveryMissingFields,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'programName': programName,
    'issuingAgency': issuingAgency,
    'assistanceCategory': assistanceCategory,
    'description': description,
    'eligibleBeneficiaries': eligibleBeneficiaries,
    'eligibilityConditions': eligibilityConditions,
    'requiredDocuments': requiredDocuments,
    'applicationProcedure': applicationProcedure,
    'benefitCoverage': benefitCoverage,
    'benefitAmount': benefitAmount,
    'geographicCoverage': geographicCoverage,
    'applicationDeadline': applicationDeadline?.toIso8601String(),
    'officialContact': officialContact,
    'retrievalDate': retrievalDate?.toIso8601String(),
    'publicationDate': publicationDate?.toIso8601String(),
    'verificationStatus': verificationStatus.code,
    'verifiedBy': verifiedBy,
    'verifiedAt': verifiedAt?.toIso8601String(),
    'lastUpdatedAt': lastUpdatedAt?.toIso8601String(),
    'publicationStatus': publicationStatus.code,
    'requiresReverification': requiresReverification,
    'publishedBy': publishedBy,
    'publishedAt': publishedAt?.toIso8601String(),
    'publishedVersion': publishedVersion,
    'publishedSnapshot': publishedSnapshot,
    'rejectionReason': rejectionReason,
    'duplicateOf': duplicateOf,
    'lastSourceRetrievedAt': lastSourceRetrievedAt?.toIso8601String(),
    'nextReviewAt': nextReviewAt?.toIso8601String(),
    'sources': sources.map((s) => s.toJson()).toList(),
    'history': history.map((h) => h.toJson()).toList(),
    'sourceConflicts': sourceConflicts.map((c) => c.toJson()).toList(),
    'discoveryMissingFields': discoveryMissingFields,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory LguProgramme.fromJson(Map<String, dynamic> json) => LguProgramme(
    id: '${json['id'] ?? json['assistance_id'] ?? ''}',
    programName: '${json['programName'] ?? json['program_name'] ?? ''}',
    issuingAgency: '${json['issuingAgency'] ?? json['issuing_agency'] ?? ''}',
    assistanceCategory:
        '${json['assistanceCategory'] ?? json['assistance_category'] ?? 'other'}',
    description: '${json['description'] ?? ''}',
    eligibleBeneficiaries:
        '${json['eligibleBeneficiaries'] ?? json['eligible_beneficiaries'] ?? ''}',
    eligibilityConditions:
        '${json['eligibilityConditions'] ?? json['eligibility_conditions'] ?? ''}',
    requiredDocuments: _strings(
      json['requiredDocuments'] ?? json['required_documents'],
    ),
    applicationProcedure:
        '${json['applicationProcedure'] ?? json['application_procedure'] ?? ''}',
    benefitCoverage:
        '${json['benefitCoverage'] ?? json['benefit_coverage'] ?? ''}',
    benefitAmount:
        (json['benefitAmount'] ?? json['benefit_amount']) as String?,
    geographicCoverage:
        '${json['geographicCoverage'] ?? json['geographic_coverage'] ?? ''}',
    applicationDeadline:
        _date(json['applicationDeadline'] ?? json['application_deadline']),
    officialContact:
        '${json['officialContact'] ?? json['official_contact'] ?? ''}',
    retrievalDate: _date(json['retrievalDate'] ?? json['retrieval_date']),
    publicationDate: _date(json['publicationDate'] ?? json['publication_date']),
    verificationStatus: VerificationStatusX.parse(
      '${json['verificationStatus'] ?? json['verification_status']}',
    ),
    verifiedBy: (json['verifiedBy'] ?? json['verified_by']) as String?,
    verifiedAt: _date(json['verifiedAt'] ?? json['verified_at']),
    lastUpdatedAt: _date(json['lastUpdatedAt'] ?? json['last_updated_at']),
    publicationStatus: PublicationStatusX.parse(
      '${json['publicationStatus'] ?? json['publication_status']}',
    ),
    requiresReverification:
        (json['requiresReverification'] ??
                json['requires_reverification'] ??
                false) ==
            true,
    publishedBy: (json['publishedBy'] ?? json['published_by']) as String?,
    publishedAt: _date(json['publishedAt'] ?? json['published_at']),
    publishedVersion:
        (json['publishedVersion'] ?? json['published_version'] as num?)?.toInt() ??
        0,
    publishedSnapshot:
        (json['publishedSnapshot'] ?? json['published_snapshot'])
            as Map<String, dynamic>?,
    rejectionReason:
        '${json['rejectionReason'] ?? json['rejection_reason'] ?? ''}',
    duplicateOf: (json['duplicateOf'] ?? json['duplicate_of']) as String?,
    lastSourceRetrievedAt:
        _date(json['lastSourceRetrievedAt'] ?? json['last_source_retrieved_at']),
    nextReviewAt: _date(json['nextReviewAt'] ?? json['next_review_at']),
    sources: _sources(json['sources']),
    history: _history(json['history']),
    sourceConflicts: _conflicts(json['sourceConflicts'] ?? json['source_conflicts']),
    discoveryMissingFields: _strings(
      json['discoveryMissingFields'] ?? json['discovery_missing_fields'],
    ),
    createdAt: _date(json['createdAt'] ?? json['created_at']),
    updatedAt: _date(json['updatedAt'] ?? json['updated_at']),
  );
}

class DiscoveryConflict {
  const DiscoveryConflict({
    required this.field,
    required this.values,
    required this.sourceUrls,
  });

  final String field;
  final List<String> values;
  final List<String> sourceUrls;

  Map<String, dynamic> toJson() => {
    'field': field,
    'values': values,
    'sourceUrls': sourceUrls,
  };

  factory DiscoveryConflict.fromJson(Map<String, dynamic> json) =>
      DiscoveryConflict(
        field: '${json['field'] ?? ''}',
        values: _strings(json['values']),
        sourceUrls: _strings(json['sourceUrls'] ?? json['source_urls']),
      );
}

class DiscoveryArtifact {
  const DiscoveryArtifact({
    required this.kind,
    required this.fields,
    required this.sources,
    this.missingFields = const [],
    this.conflicts = const [],
    this.duplicateCandidateIds = const [],
    this.retrievalDate,
    this.fixtureKey = '',
  });

  final String kind;
  final Map<String, dynamic> fields;
  final List<LguSource> sources;
  final List<String> missingFields;
  final List<DiscoveryConflict> conflicts;
  final List<String> duplicateCandidateIds;
  final DateTime? retrievalDate;
  final String fixtureKey;

  String get displayName {
    if (kind == 'assistance') {
      return '${fields['programName'] ?? fields['program_name'] ?? 'Untitled programme'}';
    }
    return '${fields['officialName'] ?? fields['official_name'] ?? 'Unnamed facility'}';
  }

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'fields': fields,
    'sources': sources.map((s) => s.toJson()).toList(),
    'missingFields': missingFields,
    'conflicts': conflicts.map((c) => c.toJson()).toList(),
    'duplicateCandidateIds': duplicateCandidateIds,
    'retrievalDate': retrievalDate?.toIso8601String(),
    'fixtureKey': fixtureKey,
  };

  factory DiscoveryArtifact.fromJson(Map<String, dynamic> json) =>
      DiscoveryArtifact(
        kind: '${json['kind'] ?? 'facility'}',
        fields: (json['fields'] as Map?)?.cast<String, dynamic>() ?? const {},
        sources: _sources(json['sources']),
        missingFields: _strings(json['missingFields']),
        conflicts: [
          for (final item in (json['conflicts'] as List? ?? const []))
            if (item is Map)
              DiscoveryConflict.fromJson(item.cast<String, dynamic>()),
        ],
        duplicateCandidateIds: _strings(json['duplicateCandidateIds']),
        retrievalDate: _date(json['retrievalDate']),
        fixtureKey: '${json['fixtureKey'] ?? ''}',
      );
}

class LguSearchSession {
  const LguSearchSession({
    required this.id,
    required this.type,
    required this.query,
    required this.location,
    required this.date,
    required this.status,
    required this.resultCount,
    this.errors = const [],
    this.provider = '',
  });

  final String id;
  final String type;
  final String query;
  final String location;
  final DateTime date;
  final String status;
  final int resultCount;
  final List<String> errors;
  final String provider;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'query': query,
    'location': location,
    'date': date.toIso8601String(),
    'status': status,
    'resultCount': resultCount,
    'errors': errors,
    'provider': provider,
  };

  factory LguSearchSession.fromJson(Map<String, dynamic> json) =>
      LguSearchSession(
        id: '${json['id'] ?? json['search_id'] ?? ''}',
        type: '${json['type'] ?? json['search_type'] ?? 'facility'}',
        query: '${json['query'] ?? json['search_query'] ?? ''}',
        location: '${json['location'] ?? json['search_location'] ?? ''}',
        date: _date(json['date'] ?? json['search_date']) ?? DateTime.now(),
        status: '${json['status'] ?? json['search_status'] ?? 'completed'}',
        resultCount:
            (json['resultCount'] ?? json['number_of_results'] as num?)?.toInt() ??
            0,
        errors: _strings(json['errors'] ?? json['search_errors']),
        provider: '${json['provider'] ?? ''}',
      );
}

class DiscoveryResult {
  const DiscoveryResult({
    required this.session,
    required this.artifacts,
    required this.providerLabel,
  });

  final LguSearchSession session;
  final List<DiscoveryArtifact> artifacts;
  final String providerLabel;
}

DateTime? _date(Object? value) {
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

double? _double(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

List<String> _strings(Object? value) {
  if (value is List) return [for (final item in value) '$item'];
  return const [];
}

List<LguService> _services(Object? value) {
  if (value is List) {
    return [
      for (final item in value)
        if (item is Map) LguService.fromJson(item.cast<String, dynamic>()),
    ];
  }
  return const [];
}

List<LguSource> _sources(Object? value) {
  if (value is List) {
    return [
      for (final item in value)
        if (item is Map) LguSource.fromJson(item.cast<String, dynamic>()),
    ];
  }
  return const [];
}

List<LguHistoryEntry> _history(Object? value) {
  if (value is List) {
    return [
      for (final item in value)
        if (item is Map) LguHistoryEntry.fromJson(item.cast<String, dynamic>()),
    ];
  }
  return const [];
}

List<DiscoveryConflict> _conflicts(Object? value) {
  if (value is List) {
    return [
      for (final item in value)
        if (item is Map)
          DiscoveryConflict.fromJson(item.cast<String, dynamic>()),
    ];
  }
  return const [];
}

Freshness _freshness(DateTime? due) {
  if (due == null) return Freshness.unknown;
  final now = DateTime.now();
  if (due.isBefore(now)) return Freshness.overdue;
  if (due.isBefore(now.add(const Duration(days: 30)))) {
    return Freshness.dueSoon;
  }
  return Freshness.fresh;
}

DateTime? _earliest(DateTime? a, DateTime? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a.isBefore(b) ? a : b;
}

class DuplicateMatch {
  const DuplicateMatch({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.score,
    required this.recordType,
    this.verificationStatus = VerificationStatus.discovered,
    this.publicationStatus = PublicationStatus.unpublished,
  });

  final String id;
  final String name;
  final String subtitle;
  final double score;
  final String recordType;
  final VerificationStatus verificationStatus;
  final PublicationStatus publicationStatus;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'subtitle': subtitle,
    'score': score,
    'recordType': recordType,
    'verificationStatus': verificationStatus.code,
    'publicationStatus': publicationStatus.code,
  };

  factory DuplicateMatch.fromJson(Map<String, dynamic> json) => DuplicateMatch(
    id: '${json['facility_id'] ?? json['assistance_id'] ?? json['id'] ?? ''}',
    name: '${json['official_name'] ?? json['program_name'] ?? json['name'] ?? ''}',
    subtitle: '${json['address'] ?? json['issuing_agency'] ?? json['subtitle'] ?? ''}',
    score: (json['score'] as num?)?.toDouble() ?? 0,
    recordType: '${json['record_type'] ?? json['recordType'] ?? ''}',
    verificationStatus: VerificationStatusX.parse(
      '${json['verification_status'] ?? json['verificationStatus']}',
    ),
    publicationStatus: PublicationStatusX.parse(
      '${json['publication_status'] ?? json['publicationStatus']}',
    ),
  );
}

String encodeJson(Object value) => const JsonEncoder.withIndent('  ').convert(value);
