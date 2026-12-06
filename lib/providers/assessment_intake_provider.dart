import 'package:flutter/foundation.dart';

enum IntakeMediaKind { image, video, audio }

enum IntakeStatus { notStarted, inProgress, completed }

@immutable
class IntakeMediaItem {
  final String path;
  final String name;
  final int sizeInBytes;
  final String category;
  final Uint8List? bytes;

  const IntakeMediaItem({
    required this.path,
    required this.name,
    required this.sizeInBytes,
    this.category = '',
    this.bytes,
  });
}

class _ChildIntakeDraft {
  final Map<String, String> questionnaireAnswers = {};
  final Map<String, String> developmentalHistory = {};
  final Map<IntakeMediaKind, List<IntakeMediaItem>> media = {
    for (final kind in IntakeMediaKind.values) kind: <IntakeMediaItem>[],
  };
  final Map<IntakeMediaKind, String> mediaNotes = {};
  final Set<IntakeMediaKind> reviewedMedia = {};
  int questionnaireStep = 0;
  bool questionnaireReviewed = false;
  bool historyReviewed = false;
}

class AssessmentIntakeProvider extends ChangeNotifier {
  final Map<String, _ChildIntakeDraft> _drafts = {};

  _ChildIntakeDraft _draftFor(String profileId) =>
      _drafts.putIfAbsent(profileId, _ChildIntakeDraft.new);

  Map<String, String> questionnaireAnswers(String profileId) =>
      Map.unmodifiable(_draftFor(profileId).questionnaireAnswers);

  String? questionnaireAnswer(String profileId, String questionId) =>
      _draftFor(profileId).questionnaireAnswers[questionId];

  int questionnaireStep(String profileId) =>
      _draftFor(profileId).questionnaireStep;

  int questionnaireAnsweredCount(String profileId, int totalQuestions) =>
      _draftFor(profileId).questionnaireAnswers.values
          .where((answer) => answer.trim().isNotEmpty)
          .length
          .clamp(0, totalQuestions)
          .toInt();

  IntakeStatus questionnaireStatus(String profileId, int totalQuestions) {
    final draft = _draftFor(profileId);
    if (draft.questionnaireReviewed &&
        questionnaireAnsweredCount(profileId, totalQuestions) ==
            totalQuestions) {
      return IntakeStatus.completed;
    }
    return questionnaireAnsweredCount(profileId, totalQuestions) == 0
        ? IntakeStatus.notStarted
        : IntakeStatus.inProgress;
  }

  void setQuestionnaireAnswer(
    String profileId,
    String questionId,
    String answer,
  ) {
    final draft = _draftFor(profileId);
    if (answer.trim().isEmpty) {
      draft.questionnaireAnswers.remove(questionId);
    } else {
      draft.questionnaireAnswers[questionId] = answer;
    }
    draft.questionnaireReviewed = false;
    notifyListeners();
  }

  void setQuestionnaireStep(String profileId, int step, int totalQuestions) {
    final draft = _draftFor(profileId);
    draft.questionnaireStep = step.clamp(0, totalQuestions - 1).toInt();
    notifyListeners();
  }

  void markQuestionnaireReviewed(String profileId) {
    _draftFor(profileId).questionnaireReviewed = true;
    notifyListeners();
  }

  Map<String, String> historyAnswers(String profileId) =>
      Map.unmodifiable(_draftFor(profileId).developmentalHistory);

  String? historyAnswer(String profileId, String fieldId) =>
      _draftFor(profileId).developmentalHistory[fieldId];

  IntakeStatus historyStatus(String profileId) {
    final draft = _draftFor(profileId);
    if (draft.historyReviewed) return IntakeStatus.completed;
    return draft.developmentalHistory.values.any(
          (answer) => answer.trim().isNotEmpty,
        )
        ? IntakeStatus.inProgress
        : IntakeStatus.notStarted;
  }

  void setHistoryAnswer(String profileId, String fieldId, String answer) {
    final draft = _draftFor(profileId);
    if (answer.trim().isEmpty) {
      draft.developmentalHistory.remove(fieldId);
    } else {
      draft.developmentalHistory[fieldId] = answer;
    }
    draft.historyReviewed = false;
    notifyListeners();
  }

  void markHistoryReviewed(String profileId) {
    _draftFor(profileId).historyReviewed = true;
    notifyListeners();
  }

  List<IntakeMediaItem> mediaFor(String profileId, IntakeMediaKind kind) =>
      List.unmodifiable(_draftFor(profileId).media[kind]!);

  String mediaNote(String profileId, IntakeMediaKind kind) =>
      _draftFor(profileId).mediaNotes[kind] ?? '';

  IntakeStatus mediaStatus(String profileId, IntakeMediaKind kind) {
    final draft = _draftFor(profileId);
    if (draft.reviewedMedia.contains(kind) && draft.media[kind]!.isNotEmpty) {
      return IntakeStatus.completed;
    }
    if (draft.media[kind]!.isNotEmpty ||
        (draft.mediaNotes[kind]?.trim().isNotEmpty ?? false)) {
      return IntakeStatus.inProgress;
    }
    return IntakeStatus.notStarted;
  }

  void addMedia(
    String profileId,
    IntakeMediaKind kind,
    Iterable<IntakeMediaItem> items,
  ) {
    final draft = _draftFor(profileId);
    final current = draft.media[kind]!;
    final knownPaths = current.map((item) => item.path).toSet();
    var changed = false;
    for (final item in items) {
      if (item.path.isNotEmpty && knownPaths.add(item.path)) {
        current.add(item);
        changed = true;
      }
    }
    if (!changed) return;
    draft.reviewedMedia.remove(kind);
    notifyListeners();
  }

  void replaceMedia(
    String profileId,
    IntakeMediaKind kind,
    int index,
    IntakeMediaItem item,
  ) {
    final draft = _draftFor(profileId);
    final items = draft.media[kind]!;
    if (index < 0 || index >= items.length) return;
    items[index] = item;
    draft.reviewedMedia.remove(kind);
    notifyListeners();
  }

  void removeMedia(String profileId, IntakeMediaKind kind, int index) {
    final draft = _draftFor(profileId);
    final items = draft.media[kind]!;
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    draft.reviewedMedia.remove(kind);
    notifyListeners();
  }

  void setMediaNote(String profileId, IntakeMediaKind kind, String note) {
    final draft = _draftFor(profileId);
    draft.mediaNotes[kind] = note;
    draft.reviewedMedia.remove(kind);
    notifyListeners();
  }

  void markMediaReviewed(String profileId, IntakeMediaKind kind) {
    final draft = _draftFor(profileId);
    if (draft.media[kind]!.isNotEmpty) {
      draft.reviewedMedia.add(kind);
    }
    notifyListeners();
  }
}
