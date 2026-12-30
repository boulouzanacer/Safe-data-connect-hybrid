import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../data/models/server_profile.dart';

/// Persistance locale (profils serveur, revendeur, informations societe).
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    return StorageService(await SharedPreferences.getInstance());
  }

  // -------------------------------------------------------------------------
  // Profils serveur
  // -------------------------------------------------------------------------

  List<ServerProfile> loadProfiles() {
    final raw = _prefs.getString(AppConstants.prefsProfiles);
    if (raw == null || raw.isEmpty) return <ServerProfile>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ServerProfile.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <ServerProfile>[];
    }
  }

  Future<void> saveProfiles(List<ServerProfile> profiles) {
    final raw = jsonEncode(profiles.map((p) => p.toJson()).toList());
    return _prefs.setString(AppConstants.prefsProfiles, raw);
  }

  String? get activeProfileId => _prefs.getString(AppConstants.prefsActiveProfile);

  Future<void> setActiveProfileId(String id) =>
      _prefs.setString(AppConstants.prefsActiveProfile, id);

  /// Profil actif (ou premier profil disponible).
  ServerProfile? get activeProfile {
    final profiles = loadProfiles();
    if (profiles.isEmpty) return null;
    final id = activeProfileId;
    if (id == null) return profiles.first;
    return profiles.firstWhere((p) => p.id == id, orElse: () => profiles.first);
  }

  // -------------------------------------------------------------------------
  // Revendeur (code saisi au premier lancement)
  // -------------------------------------------------------------------------

  String? get reseller => _prefs.getString(AppConstants.prefsReseller);

  Future<void> setReseller(String value) =>
      _prefs.setString(AppConstants.prefsReseller, value);

  // -------------------------------------------------------------------------
  // Informations societe (en-tete des documents)
  // -------------------------------------------------------------------------

  String get companyName => _prefs.getString(AppConstants.prefsCompanyName) ?? '';

  Future<void> setCompanyName(String value) =>
      _prefs.setString(AppConstants.prefsCompanyName, value);

  String get activityName =>
      _prefs.getString(AppConstants.prefsActivityName) ?? '';

  Future<void> setActivityName(String value) =>
      _prefs.setString(AppConstants.prefsActivityName, value);

  String get companyAddress =>
      _prefs.getString(AppConstants.prefsCompanyAddress) ?? '';

  Future<void> setCompanyAddress(String value) =>
      _prefs.setString(AppConstants.prefsCompanyAddress, value);

  String get companyPhone =>
      _prefs.getString(AppConstants.prefsCompanyPhone) ?? '';

  Future<void> setCompanyPhone(String value) =>
      _prefs.setString(AppConstants.prefsCompanyPhone, value);

  /// Logo societe encode en Base64 (PNG / JPEG), ou `null`.
  String? get companyLogo {
    final value = _prefs.getString(AppConstants.prefsCompanyLogo);
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> setCompanyLogo(String? value) => value == null
      ? _prefs.remove(AppConstants.prefsCompanyLogo)
      : _prefs.setString(AppConstants.prefsCompanyLogo, value);
}
