import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../features/assessment/screens/assessment_completion_screen.dart';
import '../../features/assessment/screens/assessment_intro_screen.dart';
import '../../features/assessment/screens/assessment_review_screen.dart';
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
import '../../shared/widgets/organic_header_accent.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isLoggedIn ? '/dashboard' : '/register',
      routes: [
        // Authentication routes (No onboarding / welcome screens)
        GoRoute(
          path: '/register',
          builder: (_, __) => const RegistrationScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/otp',
          builder: (_, __) => const OtpVerificationScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen(),
        ),

        // Profile creation & consent routes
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

        // Main Shell with 4-tab Bottom Navigation (mobile) / Sidebar (desktop)
        ShellRoute(
          builder: (context, state, child) {
            return _MainNavigationShell(
              location: state.matchedLocation,
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, __) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/profiles',
              builder: (_, __) => const ManageProfilesScreen(),
            ),
            GoRoute(
              path: '/reports',
              builder: (_, __) => const ReportsHistoryScreen(),
            ),
            GoRoute(
              path: '/help',
              builder: (_, __) => const HelpResourcesScreen(),
            ),
          ],
        ),

        // Assessment flow
        GoRoute(
          path: '/assessment-intro',
          builder: (_, __) => const AssessmentIntroScreen(),
        ),
        GoRoute(
          path: '/questionnaire',
          builder: (_, __) => const QuestionnaireScreen(),
        ),
        GoRoute(
          path: '/assessment-review',
          builder: (_, __) => const AssessmentReviewScreen(),
        ),
        GoRoute(
          path: '/assessment-complete/:reportId',
          builder: (_, state) => AssessmentCompletionScreen(
            reportId: state.pathParameters['reportId'] ?? '',
          ),
        ),

        // Reports & Settings
        GoRoute(
          path: '/report/:id',
          builder: (_, state) => AssessmentReportScreen(
            reportId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
      ],
    );
  }
}

class _MainNavigationShell extends StatelessWidget {
  final String location;
  final Widget child;

  const _MainNavigationShell({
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
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AppSpacing.tabletMaxWidth * 0.75; // >= 768px
    final currentIndex = _selectedIndex();

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.offWhite,
        body: Row(
          children: [
            Container(
              width: 224,
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(right: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: Row(
                        children: [
                          const BrandMark(size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppConstants.appName,
                              style: AppTypography.headingSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SidebarItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Home',
                      selected: currentIndex == 0,
                      onTap: () => _onNavigate(context, 0),
                    ),
                    _SidebarItem(
                      icon: Icons.people_outline_rounded,
                      activeIcon: Icons.people_rounded,
                      label: 'Profiles',
                      selected: currentIndex == 1,
                      onTap: () => _onNavigate(context, 1),
                    ),
                    _SidebarItem(
                      icon: Icons.description_outlined,
                      activeIcon: Icons.description_rounded,
                      label: 'Reports',
                      selected: currentIndex == 2,
                      onTap: () => _onNavigate(context, 2),
                    ),
                    _SidebarItem(
                      icon: Icons.help_outline_rounded,
                      activeIcon: Icons.help_rounded,
                      label: 'Help',
                      selected: currentIndex == 3,
                      onTap: () => _onNavigate(context, 3),
                    ),
                    const Spacer(),
                    const Divider(),
                    _SidebarItem(
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings_rounded,
                      label: 'Settings',
                      selected: false,
                      onTap: () => context.push('/settings'),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (idx) => _onNavigate(context, idx),
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.primaryTealLight,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryTealDark),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded, color: AppColors.primaryTealDark),
              label: 'Profiles',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description_rounded, color: AppColors.primaryTealDark),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.help_outline_rounded),
              selectedIcon: Icon(Icons.help_rounded, color: AppColors.primaryTealDark),
              label: 'Help',
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          onTap: onTap,
          selected: selected,
          selectedTileColor: AppColors.primaryTealLight,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: Icon(
            selected ? activeIcon : icon,
            color: selected ? AppColors.primaryTealDark : AppColors.secondaryText,
          ),
          title: Text(
            label,
            style: AppTypography.labelLarge.copyWith(
              color: selected ? AppColors.primaryTealDark : AppColors.deepNavy,
            ),
          ),
        ),
      ),
    );
  }
}
