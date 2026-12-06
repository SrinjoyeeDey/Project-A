import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/assessment_provider.dart';
import 'providers/assessment_intake_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  runApp(
    KindredPathApp(
      authProvider: authProvider,
      profileProvider: profileProvider,
      assessmentProvider: assessmentProvider,
      assessmentIntakeProvider: assessmentIntakeProvider,
      settingsProvider: settingsProvider,
    ),
  );
}

class KindredPathApp extends StatefulWidget {
  final AuthProvider authProvider;
  final ProfileProvider profileProvider;
  final AssessmentProvider assessmentProvider;
  final AssessmentIntakeProvider assessmentIntakeProvider;
  final SettingsProvider settingsProvider;

  const KindredPathApp({
    super.key,
    required this.authProvider,
    required this.profileProvider,
    required this.assessmentProvider,
    required this.assessmentIntakeProvider,
    required this.settingsProvider,
  });

  @override
  State<KindredPathApp> createState() => _KindredPathAppState();
}

class _KindredPathAppState extends State<KindredPathApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter(widget.authProvider);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.authProvider),
        ChangeNotifierProvider.value(value: widget.profileProvider),
        ChangeNotifierProvider.value(value: widget.assessmentProvider),
        ChangeNotifierProvider.value(value: widget.assessmentIntakeProvider),
        ChangeNotifierProvider.value(value: widget.settingsProvider),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: settings.highContrast
                ? AppTheme.highContrastTheme
                : AppTheme.lightTheme,
            routerConfig: _router,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final systemScale = media.textScaler.scale(1.0);
              final combinedScale =
                  (systemScale * settings.textScale.factor).clamp(0.85, 1.8);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(combinedScale),
                  disableAnimations:
                      settings.reducedMotion || media.disableAnimations,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
