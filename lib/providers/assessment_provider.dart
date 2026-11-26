import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/dummy_data.dart';
import '../models/assessment_model.dart';
import '../models/profile_model.dart';
import '../models/question_model.dart';
import '../models/report_model.dart';

class AssessmentProvider extends ChangeNotifier {
  static const _draftPrefix = 'kp_demo_assessment_draft_';

  final AssessmentInstrument _instrument = DummyData.demoInstrument;
  final List<ReportModel> _reports = [];
  AssessmentSession? _activeSession;
  ReportModel? _latestGeneratedReport;

  AssessmentInstrument get instrument => _instrument;
  List<ReportModel> get reports => List.unmodifiable(_reports);
  AssessmentSession? get activeSession => _activeSession;
  ReportModel? get latestGeneratedReport => _latestGeneratedReport;

  Future<void> init() async {
    if (_reports.isEmpty) {
      _reports.addAll(DummyData.initialReports());
    }
    notifyListeners();
  }

  Future<bool> hasSavedDraftForProfile(String profileId) async {
    if (_activeSession != null &&
        _activeSession!.profileId == profileId &&
        _activeSession!.status == AssessmentStatus.inProgress) {
      return true;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('$_draftPrefix$profileId');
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
      // Seed a realistic saved draft for the first demo profile so
      // "Continue Saved Assessment" works immediately on first launch.
      if (profileId == 'prof_maya') {
        final seeded = AssessmentSession(
          id: 'sess_maya_draft',
          profileId: profileId,
          instrumentId: _instrument.id,
          status: AssessmentStatus.inProgress,
          currentQuestionIndex: 2,
          answers: {
            'q1': 'sometimes',
            'q2': 'no',
          },
          startedAt: DateTime.now().subtract(const Duration(days: 3)),
          updatedAt: DateTime.now().subtract(const Duration(days: 3)),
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
      _activeSession = AssessmentSession(
        id: decoded['id'] as String,
        profileId: decoded['profileId'] as String,
        instrumentId: decoded['instrumentId'] as String,
        status: AssessmentStatus.inProgress,
        currentQuestionIndex: decoded['currentQuestionIndex'] as int? ?? 0,
        answers: Map<String, dynamic>.from(
            decoded['answers'] as Map<String, dynamic>? ?? {}),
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
      instrumentId: _instrument.id,
      status: AssessmentStatus.inProgress,
      currentQuestionIndex: 0,
      answers: {},
      startedAt: now,
      updatedAt: now,
    );
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  Future<void> setAnswer(String questionId, dynamic value) async {
    if (_activeSession == null) return;
    final updatedAnswers = Map<String, dynamic>.from(_activeSession!.answers);
    if (value == null ||
        (value is String && value.trim().isEmpty) ||
        (value is List && value.isEmpty)) {
      updatedAnswers.remove(questionId);
    } else {
      updatedAnswers[questionId] = value;
    }

    _activeSession = _activeSession!.copyWith(
      answers: updatedAnswers,
      updatedAt: DateTime.now(),
    );
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  Future<void> goToQuestion(int index) async {
    if (_activeSession == null) return;
    final clamped = index.clamp(0, _instrument.questions.length - 1);
    _activeSession = _activeSession!.copyWith(
      currentQuestionIndex: clamped,
      updatedAt: DateTime.now(),
    );
    await _persistDraft(_activeSession!);
    notifyListeners();
  }

  int get answeredCount {
    if (_activeSession == null) return 0;
    return _instrument.questions
        .where((q) => _isQuestionAnswered(q.id))
        .length;
  }

  int get unansweredCount => _instrument.questions.length - answeredCount;

  bool isQuestionAnswered(String questionId) => _isQuestionAnswered(questionId);

  bool _isQuestionAnswered(String questionId) {
    final val = _activeSession?.answers[questionId];
    if (val == null) return false;
    if (val is String) return val.trim().isNotEmpty;
    if (val is List) return val.isNotEmpty;
    return true;
  }

  String formatAnswerPreview(QuestionModel q) {
    final val = _activeSession?.answers[q.id];
    if (val == null) return 'Not answered yet';
    if (val == 'not_sure') return 'Not sure / Not observed';

    if (q.type == QuestionType.freeText) {
      final text = val.toString().trim();
      return text.isEmpty ? 'Not answered yet' : text;
    }

    if (q.type == QuestionType.multipleSelection && val is List) {
      final labels = val.map((id) {
        if (id == 'not_sure') return 'Not sure / Not observed';
        final match = q.options.where((o) => o.id == id);
        return match.isNotEmpty ? match.first.label : id.toString();
      }).toList();
      return labels.join(', ');
    }

    final match = q.options.where((o) => o.id == val.toString());
    return match.isNotEmpty ? match.first.label : val.toString();
  }

  Future<ReportModel> submitAssessment(IndividualProfile profile) async {
    final now = DateTime.now();
    final report = ReportModel(
      id: 'rep_${now.millisecondsSinceEpoch}',
      profileId: profile.id,
      profileName: profile.fullName,
      profileAgeLabel: profile.ageLabel,
      instrumentPlaceholder: _instrument.versionPlaceholder,
      assessmentDate: now,
      completionStatus: 'Completed',
      screeningOutcomeTitle: 'Professional assessment recommended',
      screeningOutcomeDescription:
          'Thank you for completing the demo screening observations for ${profile.fullName}. Sharing these structured notes with a qualified pediatrician or developmental specialist can support tailored next steps. This summary is informational and not a clinical diagnosis.',
      professionalReviewStatus: 'Ready for Clinician Sharing',
      domainObservations: const [
        DomainObservation(
          domainName: 'Social Interaction',
          summary:
              'Observations reflect moments of social responsiveness alongside environments where additional support or prompting is helpful.',
          status: DomainStatus.monitorClosely,
          keyNotes: [
            'Consider sharing specific social examples from home and school',
          ],
        ),
        DomainObservation(
          domainName: 'Communication',
          summary:
              'Structured responses highlight current communication patterns and areas to explore with a speech or developmental specialist.',
          status: DomainStatus.followUpSuggested,
          keyNotes: [
            'Note gestures, joint attention, and everyday expressive language',
          ],
        ),
        DomainObservation(
          domainName: 'Behavioural Patterns',
          summary:
              'Routine predictability and sensory comfort were noted as helpful anchors during daily transitions.',
          status: DomainStatus.monitorClosely,
          keyNotes: [
            'Visual schedules and calm sensory spaces can be supportive',
          ],
        ),
        DomainObservation(
          domainName: 'Developmental Observations',
          summary:
              'Individual strengths, focused interests, and caregiver observations have been captured for professional review.',
          status: DomainStatus.typicalObservation,
          keyNotes: [
            'Saved responses provide helpful baseline context',
          ],
        ),
      ],
      recommendedNextSteps: const [
        'Download or share this screening summary with your primary care clinician.',
        'Schedule a developmental check-in to discuss observations in context.',
        'Explore the Help & Resources section for everyday transition and communication tips.',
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
        'currentQuestionIndex': session.currentQuestionIndex,
        'answers': session.answers,
        'startedAt': session.startedAt.toIso8601String(),
        'updatedAt': session.updatedAt.toIso8601String(),
      }),
    );
  }
}
