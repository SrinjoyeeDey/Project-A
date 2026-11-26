import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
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
import '../../shared/widgets/friendly_mascot.dart';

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
            return _FloatingPillShell(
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

/// Floating frosted-white pill bottom nav + standalone dark-slate orb matching the reference UI.
class _FloatingPillShell extends StatelessWidget {
  final String location;
  final Widget child;

  const _FloatingPillShell({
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
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 76),
              child: child,
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppColors.softCardShadow,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _PillNavItem(
                            label: 'HOME',
                            tooltip: 'Home',
                            icon: Icons.home_outlined,
                            activeIcon: Icons.home_rounded,
                            isSelected: currentIndex == 0,
                            onTap: () => _onNavigate(context, 0),
                          ),
                          _PillNavItem(
                            label: 'PROFILES',
                            tooltip: 'Profiles',
                            icon: Icons.people_outline_rounded,
                            activeIcon: Icons.people_rounded,
                            isSelected: currentIndex == 1,
                            onTap: () => _onNavigate(context, 1),
                          ),
                          _PillNavItem(
                            label: 'REPORTS',
                            tooltip: 'Reports',
                            icon: Icons.menu_book_outlined,
                            activeIcon: Icons.menu_book_rounded,
                            isSelected: currentIndex == 2,
                            onTap: () => _onNavigate(context, 2),
                          ),
                          _PillNavItem(
                            label: 'HELP',
                            tooltip: 'Help',
                            icon: Icons.bookmark_border_rounded,
                            activeIcon: Icons.bookmark_rounded,
                            isSelected: currentIndex == 3,
                            onTap: () => _onNavigate(context, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Standalone dark-slate circular orb CTA
                  Tooltip(
                    message: 'Start Assessment',
                    child: InkWell(
                      onTap: () => context.push('/assessment-intro'),
                      borderRadius: BorderRadius.circular(27),
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: AppColors.darkSlatePillGradient,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.softCardShadow,
                        ),
                        child: const Center(
                          child: FriendlyCompanionMascot(
                            size: 36,
                            waving: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillNavItem extends StatelessWidget {
  final String label;
  final String tooltip;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PillNavItem({
    required this.label,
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
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: isSelected ? 14 : 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTealLight : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 19,
                color: isSelected ? AppColors.deepNavy : AppColors.secondaryText,
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepNavy,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
