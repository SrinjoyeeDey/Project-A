enum DomainStatus {
  typicalObservation,
  monitorClosely,
  followUpSuggested,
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
  final String screeningOutcomeTitle;
  final String screeningOutcomeDescription;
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
    required this.screeningOutcomeTitle,
    required this.screeningOutcomeDescription,
    required this.professionalReviewStatus,
    required this.domainObservations,
    required this.recommendedNextSteps,
  });
}
