enum QuestionType {
  singleSelection,
  multipleSelection,
  multipleSelectionWithText,
  yesNo,
  dropdown,
  freeText,
}

class ResponseOption {
  final String id;
  final String label;
  final String? description;
  final int? score;

  const ResponseOption({
    required this.id,
    required this.label,
    this.description,
    this.score,
  });
}

class AssessmentQuestion {
  final String id;
  final String instrumentId;
  final String instrumentVersion;
  final String domainId;
  final int displayOrder;
  final String originalWording;
  final String? shortExplanation;
  final QuestionType type;
  final List<ResponseOption> options;
  final bool isRequired;
  final bool contributesToOfficialScore;
  final String localizationKey;
  final String? placeholderHint;

  const AssessmentQuestion({
    required this.id,
    required this.instrumentId,
    required this.instrumentVersion,
    required this.domainId,
    required this.displayOrder,
    required this.originalWording,
    this.shortExplanation,
    required this.type,
    required this.options,
    this.isRequired = true,
    this.contributesToOfficialScore = true,
    this.localizationKey = 'en',
    this.placeholderHint,
  });
}

class AssessmentDomain {
  final String id;
  final String title;
  final String shortTitle;
  final String description;
  final int displayOrder;
  final List<AssessmentQuestion> questions;

  const AssessmentDomain({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.displayOrder,
    required this.questions,
  });
}

class SupplementaryQuestion {
  final String id;
  final String sectionTitle;
  final String prompt;
  final String? shortExplanation;
  final QuestionType type;
  final List<ResponseOption> options;
  final bool isRequired;
  final int displayOrder;
  final String? placeholderHint;

  const SupplementaryQuestion({
    required this.id,
    required this.sectionTitle,
    required this.prompt,
    this.shortExplanation,
    required this.type,
    this.options = const [],
    this.isRequired = true,
    required this.displayOrder,
    this.placeholderHint,
  });

  bool get contributesToOfficialScore => false;
}

class AssessmentResponse {
  final String questionId;
  final List<String> selectedOptionIds;
  final String? textValue;
  final int? score;
  final bool contributesToScore;
  final DateTime updatedAt;

  const AssessmentResponse({
    required this.questionId,
    this.selectedOptionIds = const [],
    this.textValue,
    this.score,
    required this.contributesToScore,
    required this.updatedAt,
  });

  bool get hasAnswer {
    if (selectedOptionIds.isNotEmpty) return true;
    if (textValue != null && textValue!.trim().isNotEmpty) return true;
    return false;
  }

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'selectedOptionIds': selectedOptionIds,
        'textValue': textValue,
        'score': score,
        'contributesToScore': contributesToScore,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory AssessmentResponse.fromJson(Map<String, dynamic> json) =>
      AssessmentResponse(
        questionId: json['questionId'] as String,
        selectedOptionIds: List<String>.from(
            json['selectedOptionIds'] as List<dynamic>? ?? const []),
        textValue: json['textValue'] as String?,
        score: json['score'] as int?,
        contributesToScore: json['contributesToScore'] as bool? ?? false,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now(),
      );
}
