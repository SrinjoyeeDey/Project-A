import 'question_model.dart';

enum AssessmentStatus {
  notStarted,
  inProgress,
  completed,
}

class AssessmentInstrument {
  final String id;
  final String version;
  final String title;
  final String applicableAgeInfo;
  final String estimatedTime;
  final List<String> instructions;
  final String privacyNote;
  final bool isApplicabilityVerifiedByProfessional;
  final String applicabilityNotice;
  final List<AssessmentDomain> domains;

  const AssessmentInstrument({
    required this.id,
    required this.version,
    required this.title,
    required this.applicableAgeInfo,
    required this.estimatedTime,
    required this.instructions,
    required this.privacyNote,
    this.isApplicabilityVerifiedByProfessional = false,
    required this.applicabilityNotice,
    required this.domains,
  });

  List<AssessmentQuestion> get allIsaaQuestions =>
      domains.expand((d) => d.questions).toList();
}

class AssessmentSession {
  final String id;
  final String profileId;
  final String instrumentId;
  final AssessmentStatus status;
  final int currentStepIndex;
  final Map<String, AssessmentResponse> isaaResponses;
  final Map<String, AssessmentResponse> supplementaryResponses;
  final DateTime startedAt;
  final DateTime updatedAt;

  const AssessmentSession({
    required this.id,
    required this.profileId,
    required this.instrumentId,
    required this.status,
    required this.currentStepIndex,
    required this.isaaResponses,
    required this.supplementaryResponses,
    required this.startedAt,
    required this.updatedAt,
  });

  AssessmentSession copyWith({
    String? id,
    String? profileId,
    String? instrumentId,
    AssessmentStatus? status,
    int? currentStepIndex,
    Map<String, AssessmentResponse>? isaaResponses,
    Map<String, AssessmentResponse>? supplementaryResponses,
    DateTime? startedAt,
    DateTime? updatedAt,
  }) {
    return AssessmentSession(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      instrumentId: instrumentId ?? this.instrumentId,
      status: status ?? this.status,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      isaaResponses: isaaResponses ?? this.isaaResponses,
      supplementaryResponses:
          supplementaryResponses ?? this.supplementaryResponses,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
