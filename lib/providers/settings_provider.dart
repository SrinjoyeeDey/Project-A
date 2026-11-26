import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _langKey = 'kp_pref_language';
  static const _remindersKey = 'kp_pref_reminders';
  static const _reportAlertsKey = 'kp_pref_report_alerts';
  static const _researchOptInKey = 'kp_pref_research_opt_in';

  String _language = 'English';
  bool _assessmentReminders = true;
  bool _reportAlerts = true;
  bool _anonymizedResearch = false;

  String get language => _language;
  bool get assessmentReminders => _assessmentReminders;
  bool get reportAlerts => _reportAlerts;
  bool get anonymizedResearch => _anonymizedResearch;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString(_langKey) ?? 'English';
    _assessmentReminders = prefs.getBool(_remindersKey) ?? true;
    _reportAlerts = prefs.getBool(_reportAlertsKey) ?? true;
    _anonymizedResearch = prefs.getBool(_researchOptInKey) ?? false;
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
}
