import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  static const _userKey = 'kp_demo_user';
  static const _loggedInKey = 'kp_demo_logged_in';
  static const _rememberMeKey = 'kp_demo_remember_me';

  UserModel? _currentUser;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _rememberMe = true;
  String _pendingOtpContact = '';
  String _otpPurpose = 'verification'; // 'verification' or 'reset'

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get rememberMe => _rememberMe;
  String get pendingOtpContact => _pendingOtpContact;
  String get otpPurpose => _otpPurpose;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool(_rememberMeKey) ?? true;
    _isLoggedIn = prefs.getBool(_loggedInKey) ?? false;
    final userStr = prefs.getString(_userKey);
    if (userStr != null && userStr.isNotEmpty) {
      try {
        _currentUser =
            UserModel.fromJson(jsonDecode(userStr) as Map<String, dynamic>);
      } catch (_) {
        _currentUser = null;
      }
    }
    notifyListeners();
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String countryCode,
    required String phoneNumber,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 450));

    _currentUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: email.trim(),
      countryCode: countryCode,
      phoneNumber: phoneNumber.trim(),
      isVerified: false,
    );
    _pendingOtpContact = '$countryCode ${phoneNumber.trim()}';
    _otpPurpose = 'verification';
    _isLoggedIn = false;

    await _saveUser();
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    _isLoading = true;
    _rememberMe = rememberMe;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 450));

    final trimmed = identifier.trim();
    final isEmail = trimmed.contains('@');

    _currentUser ??= UserModel(
      id: 'user_demo_1',
      fullName: isEmail ? _nameFromEmail(trimmed) : 'Elena Vance',
      email: isEmail ? trimmed : 'elena.vance@example.com',
      countryCode: '+1',
      phoneNumber: isEmail ? '555-014-8821' : trimmed,
      isVerified: true,
    );

    _currentUser = _currentUser!.copyWith(isVerified: true);
    _isLoggedIn = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, rememberMe);
    await prefs.setBool(_loggedInKey, true);
    await _saveUser();

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> verifyOtp(String code) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final isValid = code.trim().length == 6 &&
        (code.trim() == AppConstants.demoOtpCode ||
            RegExp(r'^\d{6}$').hasMatch(code.trim()));

    if (isValid) {
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(isVerified: true);
      }
      _isLoggedIn = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_loggedInKey, true);
      await _saveUser();
    }

    _isLoading = false;
    notifyListeners();
    return isValid;
  }

  Future<void> updatePendingContact(String newContact) async {
    _pendingOtpContact = newContact.trim();
    if (_currentUser != null) {
      if (newContact.contains('@')) {
        _currentUser = _currentUser!.copyWith(email: newContact.trim());
      } else {
        _currentUser = _currentUser!.copyWith(phoneNumber: newContact.trim());
      }
      await _saveUser();
    }
    notifyListeners();
  }

  Future<void> sendResetCode(String contact) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 350));
    _pendingOtpContact = contact.trim();
    _otpPurpose = 'reset';

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> resetPassword(String newPassword) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, false);
    notifyListeners();
  }

  Future<void> _saveUser() async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(_currentUser!.toJson()));
  }

  String _nameFromEmail(String email) {
    final prefix = email.split('@').first;
    final cleaned = prefix.replaceAll(RegExp(r'[._\-]'), ' ').trim();
    if (cleaned.isEmpty) return 'Caregiver';
    return cleaned
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => '${e[0].toUpperCase()}${e.substring(1)}')
        .join(' ');
  }
}
