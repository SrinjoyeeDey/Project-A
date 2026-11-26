import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/dummy_data.dart';
import '../models/profile_model.dart';

class ProfileProvider extends ChangeNotifier {
  static const _profilesKey = 'kp_demo_profiles';
  static const _activeProfileIdKey = 'kp_demo_active_profile_id';

  List<IndividualProfile> _profiles = [];
  String? _activeProfileId;

  // Draft state for profile creation flow
  ProfileType _pendingProfileType = ProfileType.parentCaregiver;
  IndividualProfile? _pendingProfileDraft;

  List<IndividualProfile> get profiles => List.unmodifiable(_profiles);
  ProfileType get pendingProfileType => _pendingProfileType;
  IndividualProfile? get pendingProfileDraft => _pendingProfileDraft;

  IndividualProfile? get activeProfile {
    if (_profiles.isEmpty) return null;
    if (_activeProfileId == null) return _profiles.first;
    final match = _profiles.where((p) => p.id == _activeProfileId);
    return match.isNotEmpty ? match.first : _profiles.first;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getString(_profilesKey);
    if (rawList != null && rawList.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawList) as List<dynamic>;
        _profiles = decoded
            .map((e) => IndividualProfile.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _profiles = DummyData.initialProfiles();
      }
    } else {
      _profiles = DummyData.initialProfiles();
      await _persist();
    }

    _activeProfileId = prefs.getString(_activeProfileIdKey) ??
        (_profiles.isNotEmpty ? _profiles.first.id : null);
    notifyListeners();
  }

  void setPendingProfileType(ProfileType type) {
    _pendingProfileType = type;
    notifyListeners();
  }

  void setPendingProfileDraft(IndividualProfile draft) {
    _pendingProfileDraft = draft;
    notifyListeners();
  }

  Future<IndividualProfile> finalizePendingProfile(
      ConsentSettings consent) async {
    final draft = _pendingProfileDraft;
    final profile = (draft ??
            IndividualProfile(
              id: 'prof_${DateTime.now().millisecondsSinceEpoch}',
              profileType: _pendingProfileType,
              fullName: 'New Profile',
              dateOfBirth: DateTime.now().subtract(const Duration(days: 1200)),
              createdAt: DateTime.now(),
            ))
        .copyWith(consent: consent);

    _profiles.insert(0, profile);
    _activeProfileId = profile.id;
    _pendingProfileDraft = null;
    await _persist();
    notifyListeners();
    return profile;
  }

  Future<void> addProfile(IndividualProfile profile) async {
    _profiles.insert(0, profile);
    _activeProfileId = profile.id;
    await _persist();
    notifyListeners();
  }

  Future<void> updateProfile(IndividualProfile updated) async {
    final idx = _profiles.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _profiles[idx] = updated;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteProfile(String profileId) async {
    _profiles.removeWhere((p) => p.id == profileId);
    if (_activeProfileId == profileId) {
      _activeProfileId = _profiles.isNotEmpty ? _profiles.first.id : null;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> switchProfile(String profileId) async {
    if (_profiles.any((p) => p.id == profileId)) {
      _activeProfileId = profileId;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeProfileIdKey, profileId);
      notifyListeners();
    }
  }

  IndividualProfile? getById(String id) {
    final matches = _profiles.where((p) => p.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _profilesKey,
      jsonEncode(_profiles.map((e) => e.toJson()).toList()),
    );
    if (_activeProfileId != null) {
      await prefs.setString(_activeProfileIdKey, _activeProfileId!);
    }
  }
}
