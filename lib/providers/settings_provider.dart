import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TextScalePreference {
  standard('Standard', 1.0),
  large('Large', 1.15),
  extraLarge('Extra Large', 1.3);

  final String label;
  final double factor;

  const TextScalePreference(this.label, this.factor);
}

class SettingsProvider extends ChangeNotifier {
  static const _langKey = 'kp_pref_language';
  static const _remindersKey = 'kp_pref_reminders';
  static const _reportAlertsKey = 'kp_pref_report_alerts';
  static const _researchOptInKey = 'kp_pref_research_opt_in';
  static const _textScaleKey = 'kp_pref_text_scale';
  static const _highContrastKey = 'kp_pref_high_contrast';
  static const _reducedMotionKey = 'kp_pref_reduced_motion';
  static const _simplifiedModeKey = 'kp_pref_simplified_mode';

  String _language = 'English';
  bool _assessmentReminders = true;
  bool _reportAlerts = true;
  bool _anonymizedResearch = false;
  TextScalePreference _textScale = TextScalePreference.standard;
  bool _highContrast = false;
  bool _reducedMotion = false;
  bool _simplifiedMode = false;

  String get language => _language;
  bool get assessmentReminders => _assessmentReminders;
  bool get reportAlerts => _reportAlerts;
  bool get anonymizedResearch => _anonymizedResearch;
  TextScalePreference get textScale => _textScale;
  bool get highContrast => _highContrast;
  bool get reducedMotion => _reducedMotion;
  bool get simplifiedMode => _simplifiedMode;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString(_langKey) ?? 'English';
    _assessmentReminders = prefs.getBool(_remindersKey) ?? true;
    _reportAlerts = prefs.getBool(_reportAlertsKey) ?? true;
    _anonymizedResearch = prefs.getBool(_researchOptInKey) ?? false;

    final scaleName = prefs.getString(_textScaleKey);
    _textScale = TextScalePreference.values.firstWhere(
      (e) => e.name == scaleName,
      orElse: () => TextScalePreference.standard,
    );

    _highContrast = prefs.getBool(_highContrastKey) ?? false;
    _reducedMotion = prefs.getBool(_reducedMotionKey) ?? false;
    _simplifiedMode = prefs.getBool(_simplifiedModeKey) ?? false;
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, value);
    notifyListeners();
  }

  Future<void> setAssessmentReminders(bool value) async {
    _assessmentReminders = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remindersKey, value);
    notifyListeners();
  }

  Future<void> setReportAlerts(bool value) async {
    _reportAlerts = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reportAlertsKey, value);
    notifyListeners();
  }

  Future<void> setAnonymizedResearch(bool value) async {
    _anonymizedResearch = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_researchOptInKey, value);
    notifyListeners();
  }

  Future<void> setTextScale(TextScalePreference value) async {
    _textScale = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_textScaleKey, value.name);
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    _highContrast = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highContrastKey, value);
    notifyListeners();
  }

  Future<void> setReducedMotion(bool value) async {
    _reducedMotion = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reducedMotionKey, value);
    notifyListeners();
  }

  Future<void> setSimplifiedMode(bool value) async {
    _simplifiedMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_simplifiedModeKey, value);
    notifyListeners();
  }
}
