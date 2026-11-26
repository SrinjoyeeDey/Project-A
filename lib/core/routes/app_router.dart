import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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
            return _SlimIconRailShell(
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

/// Slim 56px left icon rail matching the Scandinavian minimal reference UI.
class _SlimIconRailShell extends StatelessWidget {
  final String location;
  final Widget child;

  const _SlimIconRailShell({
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
      backgroundColor: AppColors.offWhite,
      body: Row(
        children: [
          Container(
            width: 56,
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(right: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  // Circular brand mark at top of rail
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.deepNavy, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 18,
                      color: AppColors.deepNavy,
                    ),
                  ),
                  const Spacer(),
                  _RailIconButton(
                    tooltip: 'Home',
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    isSelected: currentIndex == 0,
                    onTap: () => _onNavigate(context, 0),
                  ),
                  const SizedBox(height: 10),
                  _RailIconButton(
                    tooltip: 'Profiles',
                    icon: Icons.grid_view_outlined,
                    activeIcon: Icons.grid_view_rounded,
                    isSelected: currentIndex == 1,
                    onTap: () => _onNavigate(context, 1),
                  ),
                  const SizedBox(height: 10),
                  _RailIconButton(
                    tooltip: 'Reports',
                    icon: Icons.description_outlined,
                    activeIcon: Icons.description_rounded,
                    isSelected: currentIndex == 2,
                    onTap: () => _onNavigate(context, 2),
                  ),
                  const SizedBox(height: 10),
                  _RailIconButton(
                    tooltip: 'Help',
                    icon: Icons.help_outline_rounded,
                    activeIcon: Icons.help_rounded,
                    isSelected: currentIndex == 3,
                    onTap: () => _onNavigate(context, 3),
                  ),
                  const Spacer(),
                  _RailIconButton(
                    tooltip: 'Settings',
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    isSelected: false,
                    onTap: () => context.push('/settings'),
                  ),
                  const SizedBox(height: 8),
                  _RailIconButton(
                    tooltip: 'Logout',
                    icon: Icons.logout_rounded,
                    activeIcon: Icons.logout_rounded,
                    isSelected: false,
                    onTap: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _RailIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RailIconButton({
    required this.tooltip,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTealLight : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isSelected ? activeIcon : icon,
            size: 20,
            color: isSelected ? AppColors.deepNavy : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}
