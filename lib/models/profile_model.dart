import '../core/utils/date_utils.dart';

enum ProfileType {
  parentCaregiver,
  selfAssessment,
}

class ConsentSettings {
  final bool dataCollectionConsent;
  final bool dataSharingConsent;
  final bool guardianConsent;
  final bool anonymizedResearchConsent;

  const ConsentSettings({
    this.dataCollectionConsent = false,
    this.dataSharingConsent = false,
    this.guardianConsent = false,
    this.anonymizedResearchConsent = false,
  });

  ConsentSettings copyWith({
    bool? dataCollectionConsent,
    bool? dataSharingConsent,
    bool? guardianConsent,
    bool? anonymizedResearchConsent,
  }) {
    return ConsentSettings(
      dataCollectionConsent:
          dataCollectionConsent ?? this.dataCollectionConsent,
      dataSharingConsent: dataSharingConsent ?? this.dataSharingConsent,
      guardianConsent: guardianConsent ?? this.guardianConsent,
      anonymizedResearchConsent:
          anonymizedResearchConsent ?? this.anonymizedResearchConsent,
    );
  }

  Map<String, dynamic> toJson() => {
        'dataCollectionConsent': dataCollectionConsent,
        'dataSharingConsent': dataSharingConsent,
        'guardianConsent': guardianConsent,
        'anonymizedResearchConsent': anonymizedResearchConsent,
      };

  factory ConsentSettings.fromJson(Map<String, dynamic> json) =>
      ConsentSettings(
        dataCollectionConsent: json['dataCollectionConsent'] as bool? ?? false,
        dataSharingConsent: json['dataSharingConsent'] as bool? ?? false,
        guardianConsent: json['guardianConsent'] as bool? ?? false,
        anonymizedResearchConsent:
            json['anonymizedResearchConsent'] as bool? ?? false,
      );
}

class IndividualProfile {
  final String id;
  final ProfileType profileType;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String preferredLanguage;
  final String? relationship;
  final String? schoolOrOccupationStatus;
  final String? additionalInfo;
  final String? developmentalHistory;
  final ConsentSettings consent;
  final DateTime createdAt;

  const IndividualProfile({
    required this.id,
    required this.profileType,
    required this.fullName,
    required this.dateOfBirth,
    this.gender = 'Prefer not to say',
    this.preferredLanguage = 'English',
    this.relationship,
    this.schoolOrOccupationStatus,
    this.additionalInfo,
    this.developmentalHistory,
    this.consent = const ConsentSettings(),
    required this.createdAt,
  });

  String get ageLabel => AppDateUtils.calculateAgeLabel(dateOfBirth);

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  IndividualProfile copyWith({
    String? id,
    ProfileType? profileType,
    String? fullName,
    DateTime? dateOfBirth,
    String? gender,
    String? preferredLanguage,
    String? relationship,
    String? schoolOrOccupationStatus,
    String? additionalInfo,
    String? developmentalHistory,
    ConsentSettings? consent,
    DateTime? createdAt,
  }) {
    return IndividualProfile(
      id: id ?? this.id,
      profileType: profileType ?? this.profileType,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      relationship: relationship ?? this.relationship,
      schoolOrOccupationStatus:
          schoolOrOccupationStatus ?? this.schoolOrOccupationStatus,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      developmentalHistory: developmentalHistory ?? this.developmentalHistory,
      consent: consent ?? this.consent,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'profileType': profileType.name,
        'fullName': fullName,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gender': gender,
        'preferredLanguage': preferredLanguage,
        'relationship': relationship,
        'schoolOrOccupationStatus': schoolOrOccupationStatus,
        'additionalInfo': additionalInfo,
        'developmentalHistory': developmentalHistory,
        'consent': consent.toJson(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory IndividualProfile.fromJson(Map<String, dynamic> json) =>
      IndividualProfile(
        id: json['id'] as String,
        profileType: json['profileType'] == ProfileType.selfAssessment.name
            ? ProfileType.selfAssessment
            : ProfileType.parentCaregiver,
        fullName: json['fullName'] as String,
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
        gender: json['gender'] as String? ?? 'Prefer not to say',
        preferredLanguage: json['preferredLanguage'] as String? ?? 'English',
        relationship: json['relationship'] as String?,
        schoolOrOccupationStatus: json['schoolOrOccupationStatus'] as String?,
        additionalInfo: json['additionalInfo'] as String?,
        developmentalHistory: json['developmentalHistory'] as String?,
        consent: json['consent'] != null
            ? ConsentSettings.fromJson(json['consent'] as Map<String, dynamic>)
            : const ConsentSettings(),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}
