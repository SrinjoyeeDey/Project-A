enum QuestionType {
  singleSelection,
  multipleSelection,
  yesNo,
  dropdown,
  freeText,
}

class QuestionOption {
  final String id;
  final String label;
  final String? subtitle;

  const QuestionOption({
    required this.id,
    required this.label,
    this.subtitle,
  });
}

class QuestionModel {
  final String id;
  final int number;
  final String sectionTitle;
  final String prompt;
  final String description;
  final QuestionType type;
  final List<QuestionOption> options;
  final bool allowNotSure;
  final String? placeholderHint;

  const QuestionModel({
    required this.id,
    required this.number,
    required this.sectionTitle,
    required this.prompt,
    required this.description,
    required this.type,
    this.options = const [],
    this.allowNotSure = true,
    this.placeholderHint,
  });
}
