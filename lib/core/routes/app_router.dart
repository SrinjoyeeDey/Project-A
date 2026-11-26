import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../features/assessment/screens/assessment_completion_screen.dart';
import '../../features/assessment/screens/assessment_intro_screen.dart';
import '../../features/assessment/screens/assessment_review_screen.dart';
import '../../features/assessment/screens/assessment_sections_screen.dart';
import '../../features/assessment/screens/questionnaire_screen.dart';
import '../../features/authentication/screens/forgot_password_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/otp_verification_screen.dart';
import '../../features/authentication/screens/registration_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/profiles/screens/consent_privacy_screen.dart';
import '../../features/profiles/screens/individual_profile_screen.dart';
import '../../features/profiles/screens/manage_profiles_screen.dart';
import '../../features/profiles/screens/profile_history_screen.dart';
import '../../features/profiles/screens/profile_type_selection_screen.dart';
import '../../features/reports/screens/assessment_report_screen.dart';
import '../../features/reports/screens/reports_history_screen.dart';
import '../../features/resources/screens/help_resources_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../providers/auth_provider.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isLoggedIn ? '/dashboard' : '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (_, _) => const RegistrationScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path: '/otp',
          builder: (_, _) => const OtpVerificationScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, _) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/profile-type',
          builder: (_, state) => ProfileTypeSelectionScreen(
            isAddingFromDashboard: state.uri.queryParameters['from'] == 'manage',
          ),
        ),
        GoRoute(
          path: '/profile-create',
          builder: (_, state) => IndividualProfileScreen(
            fromManage: state.uri.queryParameters['from'] == 'manage',
          ),
        ),
        GoRoute(
          path: '/profile-edit/:id',
          builder: (_, state) => IndividualProfileScreen(
            editProfileId: state.pathParameters['id'],
          ),
        ),
        GoRoute(
          path: '/profile-history/:id',
          builder: (_, state) => ProfileHistoryScreen(
            profileId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/consent',
          builder: (_, state) => ConsentPrivacyScreen(
            fromManage: state.uri.queryParameters['from'] == 'manage',
          ),
        ),
        ShellRoute(
          builder: (context, state, child) {
            return _MobileNavigationShell(
              location: state.matchedLocation,
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/profiles',
              builder: (_, _) => const ManageProfilesScreen(),
            ),
            GoRoute(
              path: '/reports',
              builder: (_, _) => const ReportsHistoryScreen(),
            ),
            GoRoute(
              path: '/help',
              builder: (_, _) => const HelpResourcesScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/assessment-intro',
          builder: (_, _) => const AssessmentIntroScreen(),
        ),
        GoRoute(
          path: '/assessment-sections',
          builder: (_, _) => const AssessmentSectionsScreen(),
        ),
        GoRoute(
          path: '/questionnaire',
          builder: (_, _) => const QuestionnaireScreen(),
        ),
        GoRoute(
          path: '/assessment-review',
          builder: (_, _) => const AssessmentReviewScreen(),
        ),
        GoRoute(
          path: '/assessment-complete/:reportId',
          builder: (_, state) => AssessmentCompletionScreen(
            reportId: state.pathParameters['reportId'] ?? '',
          ),
        ),
        GoRoute(
          path: '/report/:id',
          builder: (_, state) => AssessmentReportScreen(
            reportId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, _) => const SettingsScreen(),
        ),
      ],
    );
  }
}

class _MobileNavigationShell extends StatelessWidget {
  final String location;
  final Widget child;

  const _MobileNavigationShell({
    required this.location,
    required this.child,
  });

  int _selectedIndex() {
    if (location.startsWith('/profiles')) return 1;
    if (location.startsWith('/reports')) return 2;
    if (location.startsWith('/help')) return 3;
    return 0;
  }

  void _onNavigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/profiles');
        break;
      case 2:
        context.go('/reports');
        break;
      case 3:
        context.go('/help');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _selectedIndex();

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.warmCream,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (idx) => _onNavigate(context, idx),
          backgroundColor: AppColors.warmCream,
          indicatorColor: AppColors.primaryTealLight,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.secondaryText),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryTeal),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded, color: AppColors.secondaryText),
              selectedIcon: Icon(Icons.people_rounded, color: AppColors.primaryTeal),
              label: 'Profiles',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined, color: AppColors.secondaryText),
              selectedIcon: Icon(Icons.description_rounded, color: AppColors.primaryTeal),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.help_outline_rounded, color: AppColors.secondaryText),
              selectedIcon: Icon(Icons.help_rounded, color: AppColors.primaryTeal),
              label: 'Help',
            ),
          ],
        ),
      ),
    );
  }
}
