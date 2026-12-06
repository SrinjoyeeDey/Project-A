import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../features/assessment/screens/assessment_completion_screen.dart';
import '../../features/assessment/screens/assessment_intro_screen.dart';
import '../../features/assessment/screens/assessment_media_screen.dart';
import '../../features/assessment/screens/assessment_review_screen.dart';
import '../../features/assessment/screens/assessment_sections_screen.dart';
import '../../features/assessment/screens/caregiver_questionnaire_screen.dart';
import '../../features/assessment/screens/developmental_history_screen.dart';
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
import '../../features/resources/screens/support_chat_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/support_finder/screens/find_support_screen.dart';
import '../../providers/auth_provider.dart';
import '../../providers/assessment_intake_provider.dart';
import '../../providers/settings_provider.dart';
import '../../shared/widgets/exotic_design_primitives.dart';

class AppRouter {
  static Page<void> _buildTransitionPage(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    final reducedMotion = context.read<SettingsProvider>().reducedMotion;
    if (reducedMotion) {
      return NoTransitionPage<void>(key: state.pageKey, child: child);
    }

    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isLoggedIn ? '/dashboard' : '/register',
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            final loc = state.matchedLocation;
            final isAuth = loc == '/register' ||
                loc == '/login' ||
                loc == '/otp' ||
                loc == '/forgot-password';
            return ExoticAppFrame(
              currentLocation: loc,
              isLoggedIn: !isAuth,
              primaryActionLabel: isAuth
                  ? (loc == '/login' ? 'Create account' : 'Sign in')
                  : 'Settings',
              onBrandTap: () {
                if (authProvider.isLoggedIn) {
                  context.go('/dashboard');
                } else {
                  context.go('/register');
                }
              },
              onPrimaryAction: () {
                if (isAuth) {
                  context.go(loc == '/login' ? '/register' : '/login');
                } else {
                  context.push('/settings');
                }
              },
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: '/register',
              pageBuilder: (ctx, state) =>
                  _buildTransitionPage(ctx, state, const RegistrationScreen()),
            ),
            GoRoute(
              path: '/login',
              pageBuilder: (ctx, state) =>
                  _buildTransitionPage(ctx, state, const LoginScreen()),
            ),
            GoRoute(
              path: '/otp',
              pageBuilder: (ctx, state) =>
                  _buildTransitionPage(ctx, state, const OtpVerificationScreen()),
            ),
            GoRoute(
              path: '/forgot-password',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                  ctx, state, const ForgotPasswordScreen()),
            ),
            GoRoute(
              path: '/profile-type',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                ProfileTypeSelectionScreen(
                  isAddingFromDashboard:
                      state.uri.queryParameters['from'] == 'manage',
                ),
              ),
            ),
            GoRoute(
              path: '/profile-create',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                IndividualProfileScreen(
                  fromManage: state.uri.queryParameters['from'] == 'manage',
                ),
              ),
            ),
            GoRoute(
              path: '/profile-edit/:id',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                IndividualProfileScreen(
                  editProfileId: state.pathParameters['id'],
                ),
              ),
            ),
            GoRoute(
              path: '/profile-history/:id',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                ProfileHistoryScreen(
                  profileId: state.pathParameters['id'] ?? '',
                ),
              ),
            ),
            GoRoute(
              path: '/consent',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                ConsentPrivacyScreen(
                  fromManage: state.uri.queryParameters['from'] == 'manage',
                ),
              ),
            ),
            ShellRoute(
              builder: (context, state, child) {
                return _ConcaveRadialNavShell(
                  location: state.matchedLocation,
                  child: child,
                );
              },
              routes: [
                GoRoute(
                  path: '/dashboard',
                  pageBuilder: (ctx, state) =>
                      _buildTransitionPage(ctx, state, const DashboardScreen()),
                ),
                GoRoute(
                  path: '/assessments',
                  pageBuilder: (ctx, state) => _buildTransitionPage(
                      ctx, state, const AssessmentSectionsScreen()),
                ),
                GoRoute(
                  path: '/profiles',
                  pageBuilder: (ctx, state) => _buildTransitionPage(
                      ctx, state, const ManageProfilesScreen()),
                ),
                GoRoute(
                  path: '/reports',
                  pageBuilder: (ctx, state) => _buildTransitionPage(
                      ctx, state, const ReportsHistoryScreen()),
                ),
                GoRoute(
                  path: '/help',
                  pageBuilder: (ctx, state) => _buildTransitionPage(
                      ctx, state, const HelpResourcesScreen()),
                ),
              ],
            ),
            GoRoute(
              path: '/assessment-questionnaire',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                const CaregiverQuestionnaireScreen(),
              ),
            ),
            GoRoute(
              path: '/assessment-history',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                const DevelopmentalHistoryScreen(),
              ),
            ),
            GoRoute(
              path: '/assessment-media/:kind',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                AssessmentMediaScreen(
                  kind: IntakeMediaKind.values.firstWhere(
                    (kind) => kind.name == state.pathParameters['kind'],
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/assessment-intro',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                  ctx, state, const AssessmentIntroScreen()),
            ),
            GoRoute(
              path: '/assessment-sections',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                  ctx, state, const AssessmentSectionsScreen()),
            ),
            GoRoute(
              path: '/questionnaire',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                  ctx, state, const QuestionnaireScreen()),
            ),
            GoRoute(
              path: '/assessment-review',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                  ctx, state, const AssessmentReviewScreen()),
            ),
            GoRoute(
              path: '/assessment-complete/:reportId',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                AssessmentCompletionScreen(
                  reportId: state.pathParameters['reportId'] ?? '',
                ),
              ),
            ),
            GoRoute(
              path: '/report/:id',
              pageBuilder: (ctx, state) => _buildTransitionPage(
                ctx,
                state,
                AssessmentReportScreen(
                  reportId: state.pathParameters['id'] ?? '',
                ),
              ),
            ),
            GoRoute(
              path: '/settings',
              pageBuilder: (ctx, state) =>
                  _buildTransitionPage(ctx, state, const SettingsScreen()),
            ),
            GoRoute(
              path: '/find-support',
              pageBuilder: (ctx, state) =>
                  _buildTransitionPage(ctx, state, const FindSupportScreen()),
            ),
            GoRoute(
              path: '/support-chat',
              pageBuilder: (ctx, state) =>
                  _buildTransitionPage(ctx, state, const SupportChatScreen()),
            ),
          ],
        ),
      ],
    );
  }
}

/// Mobile concave-notched bottom dock with a center floating action orb
/// and spring-animated radial arc quick actions matching the uploaded UI inspiration,
/// styled strictly in Kindred Path's obsidian, white, soft sage, and warm apricot theme.
class _ConcaveRadialNavShell extends StatefulWidget {
  final String location;
  final Widget child;

  const _ConcaveRadialNavShell({
    required this.location,
    required this.child,
  });

  @override
  State<_ConcaveRadialNavShell> createState() => _ConcaveRadialNavShellState();
}

class _ConcaveRadialNavShellState extends State<_ConcaveRadialNavShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arcCtrl;
  late final Animation<double> _arcScale;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _arcCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 210),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _arcScale = CurvedAnimation(
      parent: _arcCtrl,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _arcCtrl.dispose();
    super.dispose();
  }

  void _toggleMenu(bool reducedMotion) {
    setState(() => _isOpen = !_isOpen);
    if (reducedMotion) {
      _arcCtrl.value = _isOpen ? 1.0 : 0.0;
    } else if (_isOpen) {
      _arcCtrl.forward();
    } else {
      _arcCtrl.reverse();
    }
  }

  void _closeMenu(bool reducedMotion) {
    if (!_isOpen) return;
    setState(() => _isOpen = false);
    if (reducedMotion) {
      _arcCtrl.value = 0.0;
    } else {
      _arcCtrl.reverse();
    }
  }

  int _selectedIndex() {
    if (widget.location.startsWith('/assessments') ||
        widget.location.startsWith('/assessment-sections')) {
      return 1;
    }
    if (widget.location.startsWith('/profiles')) return 2;
    if (widget.location.startsWith('/reports')) return 3;
    return 0;
  }

  void _onNavigate(BuildContext context, int index, bool reducedMotion) {
    _closeMenu(reducedMotion);
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/assessments');
        break;
      case 2:
        context.go('/profiles');
        break;
      case 3:
        context.go('/reports');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _selectedIndex();
    final hasSidebarRail = MediaQuery.sizeOf(context).width >= 580;
    final reducedMotion = context.watch<SettingsProvider>().reducedMotion;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: widget.child),

          // Tap-to-dismiss scrim when radial arc menu is open
          if (!hasSidebarRail && _isOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => _closeMenu(reducedMotion),
                child: AnimatedBuilder(
                  animation: _arcCtrl,
                  builder: (_, _) => ColoredBox(
                    color: AppColors.obsidian
                        .withValues(alpha: 0.14 * _arcCtrl.value.clamp(0.0, 1.0)),
                  ),
                ),
              ),
            ),

          if (!hasSidebarRail)
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: SizedBox(
                      width: double.infinity,
                      height: 210,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.bottomCenter,
                        children: [
                          // 3 Pure Circular Radial Arc Quick-Action Orbs
                          AnimatedBuilder(
                            animation: _arcScale,
                            builder: (context, _) {
                              final t = _arcScale.value;
                              if (t <= 0.01) return const SizedBox.shrink();

                              return Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.bottomCenter,
                                children: [
                                  _RadialArcOrb(
                                    progress: t,
                                    angleRad: -math.pi * 0.78,
                                    radius: 88,
                                    backgroundColor: AppColors.mintSage,
                                    iconColor: AppColors.obsidian,
                                    icon: Icons.place_outlined,
                                    label: 'Find Support',
                                    onTap: () {
                                      _closeMenu(reducedMotion);
                                      context.push('/find-support');
                                    },
                                  ),
                                  _RadialArcOrb(
                                    progress: t,
                                    angleRad: -math.pi * 0.5,
                                    radius: 96,
                                    backgroundColor: AppColors.obsidian,
                                    iconColor: AppColors.mintSage,
                                    icon: Icons.assignment_add,
                                    label: 'Start Assessment',
                                    onTap: () {
                                      _closeMenu(reducedMotion);
                                      context.push('/assessment-intro');
                                    },
                                  ),
                                  _RadialArcOrb(
                                    progress: t,
                                    angleRad: -math.pi * 0.22,
                                    radius: 88,
                                    backgroundColor: AppColors.warmApricotSoft,
                                    iconColor: AppColors.obsidian,
                                    icon: Icons.menu_book_outlined,
                                    label: 'Parent Guides',
                                    onTap: () {
                                      _closeMenu(reducedMotion);
                                      context.go('/help');
                                    },
                                  ),
                                ],
                              );
                            },
                          ),

                          // Concave-Notched Bottom Bar (RepaintBoundary cached)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _ConcaveDockPainter(),
                                child: SizedBox(
                                  height: 64,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _DockNavItem(
                                          label: 'Home',
                                          icon: Icons.home_outlined,
                                          activeIcon: Icons.home_rounded,
                                          isSelected: currentIndex == 0,
                                          onTap: () => _onNavigate(
                                              context, 0, reducedMotion),
                                        ),
                                      ),
                                      Expanded(
                                        child: _DockNavItem(
                                          label: 'Assess',
                                          icon: Icons.assignment_outlined,
                                          activeIcon: Icons.assignment_rounded,
                                          isSelected: currentIndex == 1,
                                          onTap: () => _onNavigate(
                                              context, 1, reducedMotion),
                                        ),
                                      ),
                                      const SizedBox(width: 72),
                                      Expanded(
                                        child: _DockNavItem(
                                          label: 'Profiles',
                                          icon: Icons.people_outline_rounded,
                                          activeIcon: Icons.people_rounded,
                                          isSelected: currentIndex == 2,
                                          onTap: () => _onNavigate(
                                              context, 2, reducedMotion),
                                        ),
                                      ),
                                      Expanded(
                                        child: _DockNavItem(
                                          label: 'Reports',
                                          icon: Icons.analytics_outlined,
                                          activeIcon: Icons.analytics_rounded,
                                          isSelected: currentIndex == 3,
                                          onTap: () => _onNavigate(
                                              context, 3, reducedMotion),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Center Floating Action Orb (+ / ×) nestled in notch
                          Positioned(
                            bottom: 34,
                            child: Semantics(
                              button: true,
                              label: _isOpen
                                  ? 'Close quick actions'
                                  : 'Open quick actions',
                              child: GestureDetector(
                                onTap: () => _toggleMenu(reducedMotion),
                                child: AnimatedContainer(
                                  duration: reducedMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 220),
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: _isOpen
                                        ? AppColors.surfaceMuted
                                        : AppColors.obsidian,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.obsidian,
                                      width: 1.3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.obsidian
                                            .withValues(alpha: 0.20),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: AnimatedRotation(
                                    duration: reducedMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 240),
                                    turns: _isOpen ? 0.125 : 0.0,
                                    curve: Curves.easeOutBack,
                                    child: Icon(
                                      Icons.add_rounded,
                                      size: 26,
                                      color: _isOpen
                                          ? AppColors.obsidian
                                          : AppColors.mintSage,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RadialArcOrb extends StatelessWidget {
  final double progress;
  final double angleRad;
  final double radius;
  final Color backgroundColor;
  final Color iconColor;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _RadialArcOrb({
    required this.progress,
    required this.angleRad,
    required this.radius,
    required this.backgroundColor,
    required this.iconColor,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dx = math.cos(angleRad) * radius * progress;
    final dy = math.sin(angleRad) * radius * progress;
    final opacity = progress.clamp(0.0, 1.0);

    return Positioned(
      bottom: 42 - dy,
      child: Transform.translate(
        offset: Offset(dx, 0),
        child: Transform.scale(
          scale: 0.65 + (0.35 * progress),
          child: Opacity(
            opacity: opacity,
            child: Tooltip(
              message: label,
              child: Semantics(
                button: true,
                label: label,
                child: GestureDetector(
                  onTap: onTap,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.obsidian,
                        width: 1.25,
                      ),
                    ),
                    child: Icon(icon, size: 21, color: iconColor),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConcaveDockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    const r = 22.0;
    const notchRadius = 35.0;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(cx - notchRadius - 14, 0)
      ..cubicTo(
        cx - notchRadius - 2,
        0,
        cx - notchRadius,
        34,
        cx,
        34,
      )
      ..cubicTo(
        cx + notchRadius,
        34,
        cx + notchRadius + 2,
        0,
        cx + notchRadius + 14,
        0,
      )
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    // Lightweight ambient drop stroke + crisp fill (fast 60fps on Web)
    final shadowPaint = Paint()
      ..color = AppColors.obsidian.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint);

    // Dock fill
    final fillPaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Crisp hairline border
    final borderPaint = Paint()
      ..color = AppColors.obsidian
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DockNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _DockNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 21,
                color:
                    isSelected ? AppColors.obsidian : AppColors.secondaryText,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isSelected ? AppColors.obsidian : AppColors.secondaryText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: isSelected ? 5 : 0,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.forestGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
