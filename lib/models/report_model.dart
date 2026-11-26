enum DomainStatus {
  typicalObservation,
  monitorClosely,
  followUpSuggested,
}

class DomainScoreSummary {
  final String domainId;
  final String domainTitle;
  final int itemCount;
  final int score;
  final int maxScore;

  const DomainScoreSummary({
    required this.domainId,
    required this.domainTitle,
    required this.itemCount,
    required this.score,
    required this.maxScore,
  });
}

class SupplementaryAnswerEntry {
  final String sectionTitle;
  final String questionPrompt;
  final String answerDisplay;

  const SupplementaryAnswerEntry({
    required this.sectionTitle,
    required this.questionPrompt,
    required this.answerDisplay,
  });
}

class DomainObservation {
  final String domainName;
  final String summary;
  final DomainStatus status;
  final List<String> keyNotes;

  const DomainObservation({
    required this.domainName,
    required this.summary,
    required this.status,
    required this.keyNotes,
  });
}

class ReportModel {
  final String id;
  final String profileId;
  final String profileName;
  final String profileAgeLabel;
  final String instrumentPlaceholder;
  final DateTime assessmentDate;
  final String completionStatus;

  // Original ISAA scoring & printed classification band
  final int isaaTotalScore;
  final int isaaMinScore;
  final int isaaMaxScore;
  final String isaaPrintedBandLabel;
  final List<DomainScoreSummary> isaaDomainScores;

  // Supplementary parent responses (kept strictly separate from ISAA score)
  final List<SupplementaryAnswerEntry> supplementaryEntries;

  // Professional observations & review
  final String screeningOutcomeTitle;
  final String screeningOutcomeDescription;
  final String professionalObservations;
  final String professionalReviewStatus;
  final List<DomainObservation> domainObservations;
  final List<String> recommendedNextSteps;

  const ReportModel({
    required this.id,
    required this.profileId,
    required this.profileName,
    required this.profileAgeLabel,
    required this.instrumentPlaceholder,
    required this.assessmentDate,
    required this.completionStatus,
    this.isaaTotalScore = 0,
    this.isaaMinScore = 40,
    this.isaaMaxScore = 200,
    this.isaaPrintedBandLabel = 'Pending',
    this.isaaDomainScores = const [],
    this.supplementaryEntries = const [],
    required this.screeningOutcomeTitle,
    required this.screeningOutcomeDescription,
    this.professionalObservations =
        'Pending qualified professional review. Observations entered by the reviewing specialist will appear here.',
    required this.professionalReviewStatus,
    required this.domainObservations,
    required this.recommendedNextSteps,
  });
}
