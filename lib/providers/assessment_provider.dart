import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/dummy_data.dart';
import '../core/constants/isaa_data.dart';
import '../core/constants/supplementary_data.dart';
import '../models/assessment_model.dart';
import '../models/profile_model.dart';
import '../models/question_model.dart';
import '../models/report_model.dart';

class AssessmentProvider extends ChangeNotifier {
  static const _draftPrefix = 'kp_isaa_draft_';

  bool _isApplicabilityVerified = false;
  final List<ReportModel> _reports = [];
  AssessmentSession? _activeSession;
  ReportModel? _latestGeneratedReport;
  DateTime? _lastSavedAt;

  AssessmentInstrument get instrument => IsaaData.buildInstrument(
        isApplicabilityVerified: _isApplicabilityVerified,
      );

  List<AssessmentQuestion> get isaaQuestions => instrument.allIsaaQuestions;
  List<SupplementaryQuestion> get supplementaryQuestions =>
      SupplementaryData.questions;

  int get totalSteps => isaaQuestions.length + supplementaryQuestions.length;
  bool get isApplicabilityVerified => _isApplicabilityVerified;
  List<ReportModel> get reports => List.unmodifiable(_reports);
  AssessmentSession? get activeSession => _activeSession;
  ReportModel? get latestGeneratedReport => _latestGeneratedReport;
  DateTime? get lastSavedAt => _lastSavedAt;

  Future<void> init() async {
    if (_reports.isEmpty) {
      _reports.addAll(DummyData.initialReports());
    }
    notifyListeners();
  }

  void setProfessionalApplicabilityVerified(bool value) {
    _isApplicabilityVerified = value;
    notifyListeners();
  }

  Future<AssessmentSession?> loadDraftForProfile(String profileId) async {
    if (_activeSession != null &&
        _activeSession!.profileId == profileId &&
        _activeSession!.status == AssessmentStatus.inProgress) {
      return _activeSession;
    }

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_draftPrefix$profileId');
    if (raw == null || raw.isEmpty) {
      if (profileId == 'prof_maya') {
        final now = DateTime.now().subtract(const Duration(days: 3));
        final seeded = AssessmentSession(
          id: 'sess_maya_isaa_draft',
          profileId: profileId,
          instrumentId: IsaaData.instrumentId,
          status: AssessmentStatus.inProgress,
          currentStepIndex: 2,
          isaaResponses: {
            'isaa_1': AssessmentResponse(
              questionId: 'isaa_1',
              selectedOptionIds: const ['sometimes'],
              score: 2,
              contributesToScore: true,
              updatedAt: now,
            ),
            'isaa_2': AssessmentResponse(
              questionId: 'isaa_2',
              selectedOptionIds: const ['rarely'],
              score: 1,
              contributesToScore: true,
              updatedAt: now,
            ),
          },
          supplementaryResponses: const {},
          startedAt: now,
          updatedAt: now,
        );
        _activeSession = seeded;
        await _persistDraft(seeded);
        notifyListeners();
        return seeded;
      }
      return null;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final isaaMap = <String, AssessmentResponse>{};
      final rawIsaa =
          decoded['isaaResponses'] as Map<String, dynamic>? ?? const {};
      rawIsaa.forEach((k, v) {
        isaaMap[k] = AssessmentResponse.fromJson(v as Map<String, dynamic>);
      });

      final suppMap = <String, AssessmentResponse>{};
      final rawSupp =
          decoded['supplementaryResponses'] as Map<String, dynamic>? ??
              const {};
      rawSupp.forEach((k, v) {
        suppMap[k] = AssessmentResponse.fromJson(v as Map<String, dynamic>);
      });

      _activeSession = AssessmentSession(
        id: decoded['id'] as String,
        profileId: decoded['profileId'] as String,
        instrumentId: decoded['instrumentId'] as String? ?? IsaaData.instrumentId,
        status: AssessmentStatus.inProgress,
        currentStepIndex:
            (decoded['currentStepIndex'] as int? ?? 0).clamp(0, totalSteps - 1),
        isaaResponses: isaaMap,
        supplementaryResponses: suppMap,
        startedAt: DateTime.parse(decoded['startedAt'] as String),
        updatedAt: DateTime.parse(decoded['updatedAt'] as String),
      );
      notifyListeners();
      return _activeSession;
    } catch (_) {
      return null;
    }
  }

  Future<void> startNewAssessment(String profileId) async {
    final now = DateTime.now();
    _activeSession = AssessmentSession(
      id: 'sess_${now.millisecondsSinceEpoch}',
      profileId: profileId,
      instrumentId: IsaaData.instrumentId,
      status: AssessmentStatus.inProgress,
      currentStepIndex: 0,
      isaaResponses: const {},
      supplementaryResponses: const {},
      startedAt: now,
      updatedAt: now,
    );
    _lastSavedAt = now;
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  bool isIsaaStep(int stepIndex) => stepIndex < isaaQuestions.length;

  AssessmentDomain? domainForIsaaStep(int stepIndex) {
    if (!isIsaaStep(stepIndex)) return null;
    final q = isaaQuestions[stepIndex];
    return instrument.domains.firstWhere((d) => d.id == q.domainId);
  }

  /// Returns the domain if [stepIndex] is the final question of one of the 6 ISAA domains.
  AssessmentDomain? completedDomainAtStep(int stepIndex) {
    if (!isIsaaStep(stepIndex)) return null;
    final q = isaaQuestions[stepIndex];
    final domain = instrument.domains.firstWhere((d) => d.id == q.domainId);
    if (domain.questions.last.id == q.id) {
      return domain;
    }
    return null;
  }

  Future<void> setIsaaAnswer(String questionId, ResponseOption option) async {
    if (_activeSession == null) return;
    final now = DateTime.now();
    final updated = Map<String, AssessmentResponse>.from(
      _activeSession!.isaaResponses,
    );
    updated[questionId] = AssessmentResponse(
      questionId: questionId,
      selectedOptionIds: [option.id],
      score: option.score,
      contributesToScore: true,
      updatedAt: now,
    );
    _activeSession = _activeSession!.copyWith(
      isaaResponses: updated,
      updatedAt: now,
    );
    _lastSavedAt = now;
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  Future<void> setSupplementaryAnswer({
    required String questionId,
    required List<String> selectedOptionIds,
    String? textValue,
  }) async {
    if (_activeSession == null) return;
    final now = DateTime.now();
    final updated = Map<String, AssessmentResponse>.from(
      _activeSession!.supplementaryResponses,
    );
    if (selectedOptionIds.isEmpty &&
        (textValue == null || textValue.trim().isEmpty)) {
      updated.remove(questionId);
    } else {
      updated[questionId] = AssessmentResponse(
        questionId: questionId,
        selectedOptionIds: selectedOptionIds,
        textValue: textValue,
        score: null,
        contributesToScore: false,
        updatedAt: now,
      );
    }
    _activeSession = _activeSession!.copyWith(
      supplementaryResponses: updated,
      updatedAt: now,
    );
    _lastSavedAt = now;
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  Future<void> goToStep(int index) async {
    if (_activeSession == null) return;
    final clamped = index.clamp(0, totalSteps - 1);
    _activeSession = _activeSession!.copyWith(
      currentStepIndex: clamped,
      updatedAt: DateTime.now(),
    );
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  bool isCurrentStepValid() {
    if (_activeSession == null) return false;
    final idx = _activeSession!.currentStepIndex;
    if (isIsaaStep(idx)) {
      final q = isaaQuestions[idx];
      final resp = _activeSession!.isaaResponses[q.id];
      return resp != null && resp.selectedOptionIds.isNotEmpty;
    } else {
      final sq = supplementaryQuestions[idx - isaaQuestions.length];
      if (!sq.isRequired) return true;
      final resp = _activeSession!.supplementaryResponses[sq.id];
      return resp != null && resp.hasAnswer;
    }
  }

  int get isaaAnsweredCount {
    if (_activeSession == null) return 0;
    return isaaQuestions
        .where((q) =>
            _activeSession!.isaaResponses[q.id]?.selectedOptionIds.isNotEmpty ??
            false)
        .length;
  }

  int get supplementaryAnsweredCount {
    if (_activeSession == null) return 0;
    return supplementaryQuestions
        .where(
            (q) => _activeSession!.supplementaryResponses[q.id]?.hasAnswer ?? false)
        .length;
  }

  int calculateIsaaTotalScore() {
    if (_activeSession == null) return 0;
    int total = 0;
    for (final q in isaaQuestions) {
      final resp = _activeSession!.isaaResponses[q.id];
      if (resp != null && resp.contributesToScore && resp.score != null) {
        total += resp.score!;
      }
    }
    return total;
  }

  List<DomainScoreSummary> calculateDomainScores() {
    return instrument.domains.map((domain) {
      int sum = 0;
      for (final q in domain.questions) {
        final resp = _activeSession?.isaaResponses[q.id];
        if (resp != null && resp.contributesToScore && resp.score != null) {
          sum += resp.score!;
        }
      }
      return DomainScoreSummary(
        domainId: domain.id,
        domainTitle: domain.shortTitle,
        itemCount: domain.questions.length,
        score: sum,
        maxScore: domain.questions.length * 5,
      );
    }).toList();
  }

  String formatIsaaAnswer(AssessmentQuestion q) {
    final resp = _activeSession?.isaaResponses[q.id];
    if (resp == null || resp.selectedOptionIds.isEmpty) {
      return 'Not answered yet';
    }
    final optId = resp.selectedOptionIds.first;
    final match = q.options.where((o) => o.id == optId);
    if (match.isEmpty) return 'Not answered yet';
    final o = match.first;
    return '${o.label} (${o.description ?? ''}) • Score ${o.score}';
  }

  String formatSupplementaryAnswer(SupplementaryQuestion q) {
    final resp = _activeSession?.supplementaryResponses[q.id];
    if (resp == null || !resp.hasAnswer) {
      return q.isRequired ? 'Not answered yet' : 'No additional notes';
    }
    final parts = <String>[];
    if (resp.selectedOptionIds.isNotEmpty) {
      final labels = resp.selectedOptionIds.map((id) {
        final match = q.options.where((o) => o.id == id);
        return match.isNotEmpty ? match.first.label : id;
      }).toList();
      parts.add(labels.join(', '));
    }
    if (resp.textValue != null && resp.textValue!.trim().isNotEmpty) {
      parts.add(resp.textValue!.trim());
    }
    return parts.join(' — ');
  }

  Future<ReportModel> submitAssessment(IndividualProfile profile) async {
    final now = DateTime.now();
    final totalScore = calculateIsaaTotalScore();
    final band = IsaaData.printedClassificationBand(totalScore);
    final domainScores = calculateDomainScores();

    final suppEntries = <SupplementaryAnswerEntry>[];
    for (final sq in supplementaryQuestions) {
      final resp = _activeSession?.supplementaryResponses[sq.id];
      if (resp != null && resp.hasAnswer) {
        suppEntries.add(
          SupplementaryAnswerEntry(
            sectionTitle: sq.sectionTitle,
            questionPrompt: sq.prompt,
            answerDisplay: formatSupplementaryAnswer(sq),
          ),
        );
      }
    }

    final domainObs = domainScores.map((ds) {
      final ratio = ds.maxScore > 0 ? ds.score / ds.maxScore : 0.0;
      final DomainStatus status;
      if (ratio <= 0.35) {
        status = DomainStatus.typicalObservation;
      } else if (ratio <= 0.60) {
        status = DomainStatus.monitorClosely;
      } else {
        status = DomainStatus.followUpSuggested;
      }
      return DomainObservation(
        domainName: ds.domainTitle,
        summary:
            'Domain sub-score: ${ds.score} out of ${ds.maxScore} across ${ds.itemCount} original ISAA items.',
        status: status,
        keyNotes: const [
          'For interpretation by a qualified healthcare professional.',
        ],
      );
    }).toList();

    final report = ReportModel(
      id: 'rep_${now.millisecondsSinceEpoch}',
      profileId: profile.id,
      profileName: profile.fullName,
      profileAgeLabel: profile.ageLabel,
      instrumentPlaceholder: '${IsaaData.instrumentVersion} • Submitted for Review',
      assessmentDate: now,
      completionStatus: 'Completed',
      isaaTotalScore: totalScore,
      isaaMinScore: 40,
      isaaMaxScore: 200,
      isaaPrintedBandLabel: band,
      isaaDomainScores: domainScores,
      supplementaryEntries: suppEntries,
      screeningOutcomeTitle:
          'ISAA Score: $totalScore / 200 ($band — Printed Band)',
      screeningOutcomeDescription:
          'The printed score-card classification ($band) is displayed for reference only, subject to verification of official ISAA scoring instructions and qualified professional authorization. This is not a standalone medical diagnosis.',
      professionalObservations:
          'Submitted for professional review. Clinical observations entered by a qualified specialist will appear here.',
      professionalReviewStatus: 'Submitted for Professional Review',
      domainObservations: domainObs,
      recommendedNextSteps: const [
        'Share this structured ISAA summary and Additional Developmental Information with a qualified pediatrician, psychologist, or developmental specialist.',
        'Do not treat the printed score-card band as a confirmed diagnosis without formal clinical evaluation.',
      ],
    );

    _reports.insert(0, report);
    _latestGeneratedReport = report;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_draftPrefix${profile.id}');
    _activeSession = null;

    notifyListeners();
    return report;
  }

  List<ReportModel> reportsForProfile(String profileId) {
    return _reports.where((r) => r.profileId == profileId).toList();
  }

  ReportModel? getReportById(String reportId) {
    final matches = _reports.where((r) => r.id == reportId);
    return matches.isNotEmpty ? matches.first : null;
  }

  Future<void> _persistDraft(AssessmentSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_draftPrefix${session.profileId}',
      jsonEncode({
        'id': session.id,
        'profileId': session.profileId,
        'instrumentId': session.instrumentId,
        'currentStepIndex': session.currentStepIndex,
        'isaaResponses':
            session.isaaResponses.map((k, v) => MapEntry(k, v.toJson())),
        'supplementaryResponses': session.supplementaryResponses
            .map((k, v) => MapEntry(k, v.toJson())),
        'startedAt': session.startedAt.toIso8601String(),
        'updatedAt': session.updatedAt.toIso8601String(),
      }),
    );
  }
}
