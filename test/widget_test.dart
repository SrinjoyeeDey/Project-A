import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autism_detection/core/constants/isaa_data.dart';
import 'package:autism_detection/core/constants/supplementary_data.dart';
import 'package:autism_detection/main.dart';
import 'package:autism_detection/models/profile_model.dart';
import 'package:autism_detection/features/assessment/screens/assessment_media_screen.dart';
import 'package:autism_detection/features/assessment/screens/assessment_sections_screen.dart';
import 'package:autism_detection/features/assessment/screens/caregiver_questionnaire_screen.dart';
import 'package:autism_detection/features/assessment/screens/developmental_history_screen.dart';
import 'package:autism_detection/providers/assessment_provider.dart';
import 'package:autism_detection/providers/assessment_intake_provider.dart';
import 'package:autism_detection/providers/auth_provider.dart';
import 'package:autism_detection/providers/profile_provider.dart';
import 'package:autism_detection/providers/settings_provider.dart';

Future<Widget> _buildTestApp({bool loggedIn = false}) async {
  SharedPreferences.setMockInitialValues({
    if (loggedIn) 'kp_demo_logged_in': true,
  });

  final authProvider = AuthProvider();
  final profileProvider = ProfileProvider();
  final assessmentProvider = AssessmentProvider();
  final assessmentIntakeProvider = AssessmentIntakeProvider();
  final settingsProvider = SettingsProvider();

  await Future.wait([
    authProvider.init(),
    profileProvider.init(),
    assessmentProvider.init(),
    settingsProvider.init(),
  ]);

  return TickerMode(
    enabled: false,
    child: KindredPathApp(
      authProvider: authProvider,
      profileProvider: profileProvider,
      assessmentProvider: assessmentProvider,
      assessmentIntakeProvider: assessmentIntakeProvider,
      settingsProvider: settingsProvider,
    ),
  );
}

Future<Widget> _buildIntakeTestApp() async {
  SharedPreferences.setMockInitialValues({});
  final profileProvider = ProfileProvider();
  final assessmentProvider = AssessmentProvider();
  final intakeProvider = AssessmentIntakeProvider();
  await Future.wait([profileProvider.init(), assessmentProvider.init()]);
  final router = GoRouter(
    initialLocation: '/assessments',
    routes: [
      GoRoute(
        path: '/assessments',
        builder: (context, state) => const AssessmentSectionsScreen(),
      ),
      GoRoute(
        path: '/assessment-questionnaire',
        builder: (context, state) => const CaregiverQuestionnaireScreen(),
      ),
      GoRoute(
        path: '/assessment-media/:kind',
        builder: (context, state) => AssessmentMediaScreen(
          kind: IntakeMediaKind.values.firstWhere(
            (kind) => kind.name == state.pathParameters['kind'],
          ),
        ),
      ),
      GoRoute(
        path: '/assessment-history',
        builder: (context, state) => const DevelopmentalHistoryScreen(),
      ),
    ],
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: profileProvider),
      ChangeNotifierProvider.value(value: assessmentProvider),
      ChangeNotifierProvider.value(value: intakeProvider),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('ISAA Instrument & Scoring Verification', () {
    test('All 40 original ISAA items and 6 domains with exact counts', () {
      final domains = IsaaData.domains;
      expect(domains.length, 6);
      expect(domains.map((d) => d.questions.length).toList(), [
        9,
        5,
        9,
        7,
        6,
        4,
      ]);

      final allQuestions = domains.expand((d) => d.questions).toList();
      expect(allQuestions.length, 40);
      expect(allQuestions.first.originalWording, 'Has poor eye contact');
      expect(allQuestions.last.originalWording, "Has 'savant' ability");

      for (final q in allQuestions) {
        expect(q.contributesToOfficialScore, isTrue);
        expect(q.options.length, 5);
        expect(q.options.map((o) => o.label).toList(), [
          'Rarely',
          'Sometimes',
          'Frequently',
          'Mostly',
          'Always',
        ]);
        expect(q.options.map((o) => o.score).toList(), [1, 2, 3, 4, 5]);
      }
    });

    test(
      'All 22 supplementary questions are present and excluded from ISAA score',
      () {
        expect(SupplementaryData.questions.length, 22);
        for (final sq in SupplementaryData.questions) {
          expect(sq.contributesToOfficialScore, isFalse);
        }
      },
    );

    test('Printed ISAA classification bands match score card thresholds', () {
      expect(IsaaData.printedClassificationBand(40), 'No autism');
      expect(IsaaData.printedClassificationBand(69), 'No autism');
      expect(IsaaData.printedClassificationBand(70), 'Mild autism');
      expect(IsaaData.printedClassificationBand(106), 'Mild autism');
      expect(IsaaData.printedClassificationBand(107), 'Moderate autism');
      expect(IsaaData.printedClassificationBand(153), 'Moderate autism');
      expect(IsaaData.printedClassificationBand(154), 'Severe autism');
      expect(IsaaData.printedClassificationBand(200), 'Severe autism');
    });

    test(
      'ISAA score calculation, autosave/resume, and supplementary isolation',
      () async {
        SharedPreferences.setMockInitialValues({});
        final provider = AssessmentProvider();
        await provider.init();
        await provider.startNewAssessment('prof_test');

        // Incomplete validation
        expect(provider.isCurrentStepValid(), isFalse);

        // Answer all 40 ISAA items with score 2 (Sometimes) -> expected 80 (Mild autism)
        for (int i = 0; i < provider.isaaQuestions.length; i++) {
          await provider.goToStep(i);
          await provider.setIsaaAnswer(
            provider.isaaQuestions[i].id,
            IsaaData.standardOptions[1], // Score 2
          );
          expect(provider.isCurrentStepValid(), isTrue);
        }

        // Edit first answer from score 2 to score 4 (Mostly) -> expected 82
        await provider.setIsaaAnswer(
          provider.isaaQuestions[0].id,
          IsaaData.standardOptions[3], // Score 4
        );

        // Answer supplementary questions -> must NOT affect ISAA score
        await provider.setSupplementaryAnswer(
          questionId: 'supp_1',
          selectedOptionIds: ['supp_1_opt_2'],
        );
        await provider.setSupplementaryAnswer(
          questionId: 'supp_22',
          selectedOptionIds: const [],
          textValue: 'Loves trains and music',
        );

        expect(provider.calculateIsaaTotalScore(), 82);

        // Resume from fresh provider instance
        final resumedProvider = AssessmentProvider();
        await resumedProvider.init();
        final draft = await resumedProvider.loadDraftForProfile('prof_test');
        expect(draft, isNotNull);
        expect(resumedProvider.calculateIsaaTotalScore(), 82);

        // Submit report
        final report = await resumedProvider.submitAssessment(
          IndividualProfile(
            id: 'prof_test',
            profileType: ProfileType.parentCaregiver,
            fullName: 'Test Child',
            dateOfBirth: DateTime(2022, 1, 1),
            createdAt: DateTime.now(),
          ),
        );
        expect(report.isaaTotalScore, 82);
        expect(report.isaaPrintedBandLabel, 'Mild autism');
        expect(report.supplementaryEntries.length, 2);
      },
    );
  });

  group('Widget & Navigation Flows', () {
    testWidgets('App opens directly on Registration screen (no onboarding)', (
      WidgetTester tester,
    ) async {
      final app = await _buildTestApp(loggedIn: false);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('Registration validates empty fields and navigates to Login', (
      WidgetTester tester,
    ) async {
      final app = await _buildTestApp(loggedIn: false);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Email address is required'), findsOneWidget);

      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
    });

    testWidgets(
      'Logged-in user sees Dashboard, Floating Pill Nav, and ISAA Questionnaire',
      (WidgetTester tester) async {
        final app = await _buildTestApp(loggedIn: true);
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        expect(find.text('kindred path'), findsOneWidget);
        expect(find.text('observations'), findsOneWidget);
        await tester.tap(find.text('Profiles').first);
        await tester.pumpAndSettle();
        expect(find.text('Child Profiles'), findsWidgets);

        await tester.tap(find.text('Reports').first);
        await tester.pumpAndSettle();
        expect(find.text('Assessment Reports'), findsOneWidget);

        await tester.tap(find.text('Guides').first);
        await tester.pumpAndSettle();
        expect(find.text('Parent Guides & Support'), findsOneWidget);

        await tester.tap(find.text('Home').first);
        await tester.pumpAndSettle();

        // Start ISAA Assessment flow -> Intro -> Question 1 of 40
        await tester.tap(find.text('Start Assessment'));
        await tester.pumpAndSettle();
        expect(find.text('Before you begin'), findsOneWidget);

        await tester.ensureVisible(find.text('Browse 6 ISAA Domains'));
        await tester.tap(find.text('Browse 6 ISAA Domains'));
        await tester.pumpAndSettle();
        expect(find.text('Six areas'), findsOneWidget);

        await tester.ensureVisible(find.text('Start from Domain 01'));
        await tester.tap(find.text('Start from Domain 01'));
        await tester.pumpAndSettle();

        expect(find.text('QUESTION 1 OF 40'), findsOneWidget);
        expect(find.text('Has poor eye contact'), findsOneWidget);
        expect(find.text('Rarely'), findsOneWidget);
        expect(find.text('Always'), findsOneWidget);
      },
    );

    testWidgets(
      'Assessment hub opens caregiver, media, and history sections on mobile',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final intakeApp = await _buildIntakeTestApp();
        await tester.pumpWidget(intakeApp);
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.text('Parent / caregiver questionnaire'),
        );
        await tester.tap(find.text('Parent / caregiver questionnaire').first);
        await tester.pumpAndSettle();
        expect(find.text('Prototype conversation prompts'), findsOneWidget);
        await tester.enterText(
          find.byKey(const ValueKey('development_goals')),
          'I would like to share a recent change.',
        );
        await tester.tap(find.text('Next prompt'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('A mix of these'));
        await tester.tap(find.text('A mix of these'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save & review').last);
        await tester.pumpAndSettle();
        expect(find.text('Review your notes'), findsOneWidget);
        await tester.tap(find.text('Save answers on this device'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Images & visual observations'));
        await tester.tap(find.text('Images & visual observations').first);
        await tester.pumpAndSettle();
        expect(find.text('Upload Image'), findsOneWidget);
        expect(find.text('Take a photo'), findsOneWidget);
        expect(find.text('No images selected'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Video observations'));
        await tester.tap(find.text('Video observations').first);
        await tester.pumpAndSettle();
        expect(find.text('Choose video from gallery'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Voice & speech samples'));
        await tester.tap(find.text('Voice & speech samples').first);
        await tester.pumpAndSettle();
        expect(find.text('Choose audio files'), findsOneWidget);
        expect(find.text('Record a sample · Coming soon'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Developmental history'));
        await tester.tap(find.text('Developmental history').first);
        await tester.pumpAndSettle();
        expect(find.text('Early communication'), findsOneWidget);
        expect(find.text('Previous professional assessments'), findsOneWidget);
      },
    );
  });
}
