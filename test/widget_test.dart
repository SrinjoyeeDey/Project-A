import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autism_detection/main.dart';
import 'package:autism_detection/providers/assessment_provider.dart';
import 'package:autism_detection/providers/auth_provider.dart';
import 'package:autism_detection/providers/profile_provider.dart';
import 'package:autism_detection/providers/settings_provider.dart';

Future<KindredPathApp> _buildTestApp({bool loggedIn = false}) async {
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

  return KindredPathApp(
    authProvider: authProvider,
    profileProvider: profileProvider,
    assessmentProvider: assessmentProvider,
    settingsProvider: settingsProvider,
  );
}

void main() {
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

    // Scroll to Create account button and tap without filling fields
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email address is required'), findsOneWidget);

    // Navigate to Login screen
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
  });

  testWidgets('Logged-in user sees Dashboard, Bottom Nav, and Assessment flow',
      (WidgetTester tester) async {
    final app = await _buildTestApp(loggedIn: true);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    // Dashboard elements
    expect(find.text('Active Profile'), findsOneWidget);
    expect(find.text('Start New Assessment'), findsOneWidget);
    expect(find.text('Previous Reports'), findsOneWidget);

    // Switch bottom navigation tabs: Profiles -> Reports -> Help -> Home
    await tester.tap(find.text('Profiles'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Profiles'), findsOneWidget);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Reports History'), findsOneWidget);

    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    expect(find.text('Help & Resources'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    // Start Assessment flow
    await tester.tap(find.text('Start New Assessment'));
    await tester.pumpAndSettle();
    expect(find.text('Assessment Overview'), findsOneWidget);

    await tester.ensureVisible(find.text('Start Fresh Assessment').last);
    await tester.tap(find.text('Start Fresh Assessment').last);
    await tester.pumpAndSettle();

    expect(find.text('Screening Questionnaire'), findsOneWidget);
    expect(find.text('Question 1 of 6'), findsOneWidget);
  });
}
