import 'question_model.dart';

enum AssessmentStatus {
  notStarted,
  inProgress,
  completed,
}

class AssessmentInstrument {
  final String id;
  final String title;
  final String versionPlaceholder;
  final String applicableAgeInfo;
  final String estimatedTime;
  final List<String> instructions;
  final String privacyNote;
  final List<QuestionModel> questions;

  const AssessmentInstrument({
    required this.id,
    required this.title,
    required this.versionPlaceholder,
    required this.applicableAgeInfo,
    required this.estimatedTime,
    required this.instructions,
    required this.privacyNote,
    required this.questions,
  });
}

class AssessmentSession {
  final String id;
  final String profileId;
  final String instrumentId;
  final AssessmentStatus status;
  final int currentQuestionIndex;
  final Map<String, dynamic> answers;
  final DateTime startedAt;
  final DateTime updatedAt;

  const AssessmentSession({
    required this.id,
    required this.profileId,
    required this.instrumentId,
    required this.status,
    required this.currentQuestionIndex,
    required this.answers,
    required this.startedAt,
    required this.updatedAt,
  });

  AssessmentSession copyWith({
    String? id,
    String? profileId,
    String? instrumentId,
    AssessmentStatus? status,
    int? currentQuestionIndex,
    Map<String, dynamic>? answers,
    DateTime? startedAt,
    DateTime? updatedAt,
  }) {
    return AssessmentSession(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      instrumentId: instrumentId ?? this.instrumentId,
      status: status ?? this.status,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
