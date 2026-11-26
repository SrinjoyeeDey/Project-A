import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autism_detection/core/constants/isaa_data.dart';
import 'package:autism_detection/core/constants/supplementary_data.dart';
import 'package:autism_detection/features/mascot/mascot_flame_game.dart';
import 'package:autism_detection/main.dart';
import 'package:autism_detection/models/profile_model.dart';
import 'package:autism_detection/providers/assessment_provider.dart';
import 'package:autism_detection/providers/auth_provider.dart';
import 'package:autism_detection/providers/profile_provider.dart';
import 'package:autism_detection/providers/settings_provider.dart';
import 'package:autism_detection/shared/widgets/friendly_mascot.dart';

Future<Widget> _buildTestApp({bool loggedIn = false}) async {
  SharedPreferences.setMockInitialValues({
    if (loggedIn) 'kp_demo_logged_in': true,
  });

  final authProvider = AuthProvider();
  final profileProvider = ProfileProvider();
  final assessmentProvider = AssessmentProvider();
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
      settingsProvider: settingsProvider,
    ),
  );
}

void main() {
  group('ISAA Instrument & Scoring Verification', () {
    test('All 40 original ISAA items and 6 domains with exact counts', () {
      final domains = IsaaData.domains;
      expect(domains.length, 6);
      expect(domains.map((d) => d.questions.length).toList(), [9, 5, 9, 7, 6, 4]);

      final allQuestions = domains.expand((d) => d.questions).toList();
      expect(allQuestions.length, 40);
      expect(allQuestions.first.originalWording, 'Has poor eye contact');
      expect(allQuestions.last.originalWording, "Has 'savant' ability");

      for (final q in allQuestions) {
        expect(q.contributesToOfficialScore, isTrue);
        expect(q.options.length, 5);
        expect(q.options.map((o) => o.label).toList(),
            ['Rarely', 'Sometimes', 'Frequently', 'Mostly', 'Always']);
        expect(q.options.map((o) => o.score).toList(), [1, 2, 3, 4, 5]);
      }
    });

    test('All 22 supplementary questions are present and excluded from ISAA score', () {
      expect(SupplementaryData.questions.length, 22);
      for (final sq in SupplementaryData.questions) {
        expect(sq.contributesToOfficialScore, isFalse);
      }
    });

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

    test('ISAA score calculation, autosave/resume, and supplementary isolation',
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
    });
  });

  group('Widget & Navigation Flows', () {
    testWidgets('App opens directly on Registration screen (no onboarding)',
        (WidgetTester tester) async {
      final app = await _buildTestApp(loggedIn: false);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('Registration validates empty fields and navigates to Login',
        (WidgetTester tester) async {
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

    testWidgets('Logged-in user sees Dashboard, Floating Pill Nav, and ISAA Questionnaire',
        (WidgetTester tester) async {
      final app = await _buildTestApp(loggedIn: true);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Continue observations'), findsOneWidget);
      expect(find.text('ISAA ITEMS'), findsOneWidget);
      expect(find.byType(FriendlyCompanionMascot), findsWidgets);
      expect(find.byType(GameWidget<CompanionMascotGame>), findsWidgets);

      await tester.tap(find.byTooltip('Profiles'));
      await tester.pumpAndSettle();
      expect(find.text('Manage Profiles'), findsOneWidget);

      await tester.tap(find.byTooltip('Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Reports History'), findsOneWidget);

      await tester.tap(find.byTooltip('Help'));
      await tester.pumpAndSettle();
      expect(find.text('Help & Resources'), findsOneWidget);

      await tester.tap(find.byTooltip('Home'));
      await tester.pumpAndSettle();

      // Start ISAA Assessment flow -> Intro -> Six areas -> Question 1 of 40
      await tester.tap(find.byTooltip('Start Assessment'));
      await tester.pumpAndSettle();
      expect(find.text('A clearer picture'), findsOneWidget);

      await tester.ensureVisible(find.text('View sections & start fresh'));
      await tester.tap(find.text('View sections & start fresh'));
      await tester.pumpAndSettle();
      expect(find.text('Six areas'), findsOneWidget);

      await tester.ensureVisible(find.text('Start from Domain 01'));
      await tester.tap(find.text('Start from Domain 01'));
      await tester.pumpAndSettle();

      expect(find.text('QUESTION 1 OF 40'), findsOneWidget);
      expect(find.text('Has poor eye contact'), findsOneWidget);
      expect(find.text('Rarely'), findsOneWidget);
      expect(find.text('Always'), findsOneWidget);
    });

    test('CompanionMascotGame loads Flame components and updates smoothly',
        () async {
      final game = CompanionMascotGame(waving: true);
      game.onGameResize(Vector2(96, 96));
      await game.onLoad();
      game.update(0.016);
      game.mascotComponent.triggerHappyBounce();
      game.update(0.016);

      expect(game.children.whereType<MascotCharacterComponent>().length, 1);
      expect(game.children.whereType<MascotSparkleComponent>().length, 1);
      expect(game.mascotComponent.waving, isTrue);
    });
  });
}
