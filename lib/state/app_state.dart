import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../data/models/server_profile.dart';
import '../services/storage_service.dart';

/// Etat applicatif global : profils serveur et revendeur.
class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  List<ServerProfile> _profiles = <ServerProfile>[];
  ServerProfile? _activeProfile;
  String? _reseller;

  String _companyName = '';
  String _activityName = '';
  String _companyAddress = '';
  String _companyPhone = '';
  String? _companyLogo;

  List<ServerProfile> get profiles => List.unmodifiable(_profiles);
  ServerProfile? get activeProfile => _activeProfile;
  bool get hasProfile => _profiles.isNotEmpty;

  /// Revendeur enregistre (determine par le code saisi au premier lancement).
  String? get reseller => _reseller;
  bool get hasReseller => _reseller != null;

  String get companyName => _companyName;
  String get activityName => _activityName;
  String get companyAddress => _companyAddress;
  String get companyPhone => _companyPhone;
  String? get companyLogo => _companyLogo;

  /// Charge l'etat persiste. A appeler au demarrage.
  Future<void> init() async {
    _profiles = _storage.loadProfiles();
    _activeProfile = _storage.activeProfile;
    _reseller = _storage.reseller;
    _companyName = _storage.companyName;
    _activityName = _storage.activityName;
    _companyAddress = _storage.companyAddress;
    _companyPhone = _storage.companyPhone;
    _companyLogo = _storage.companyLogo;

    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Profils serveur
  // -------------------------------------------------------------------------

  Future<void> saveProfile(ServerProfile profile) async {
    final index = _profiles.indexWhere((p) => p.id == profile.id);
    if (index >= 0) {
      _profiles[index] = profile;
    } else {
      _profiles.add(profile);
    }
    await _storage.saveProfiles(_profiles);
    if (_activeProfile == null || _activeProfile!.id == profile.id) {
      _activeProfile = profile;
      await _storage.setActiveProfileId(profile.id);
    }
    notifyListeners();
  }

  Future<void> deleteProfile(String id) async {
    _profiles.removeWhere((p) => p.id == id);
    await _storage.saveProfiles(_profiles);
    if (_activeProfile?.id == id) {
      _activeProfile = _profiles.isEmpty ? null : _profiles.first;
      if (_activeProfile != null) {
        await _storage.setActiveProfileId(_activeProfile!.id);
      }
    }
    notifyListeners();
  }

  Future<void> setActiveProfile(ServerProfile profile) async {
    _activeProfile = profile;
    await _storage.setActiveProfileId(profile.id);
    notifyListeners();
  }

  /// Enregistre la date/heure de la derniere connexion au profil [id].
  Future<void> markProfileConnected(String id) async {
    final index = _profiles.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final updated = _profiles[index].copyWith(lastConnection: DateTime.now());
    _profiles[index] = updated;
    if (_activeProfile?.id == id) {
      _activeProfile = updated;
    }
    await _storage.saveProfiles(_profiles);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Revendeur
  // -------------------------------------------------------------------------

  /// Valide le [code] revendeur saisi et enregistre le revendeur associe.
  /// Retourne le nom du revendeur, ou `null` si le code est inconnu.
  Future<String?> configureReseller(String code) async {
    final name = AppConstants.resellerCodes[code.trim()];
    if (name == null) return null;
    _reseller = name;
    await _storage.setReseller(name);
    notifyListeners();
    return name;
  }

  // -------------------------------------------------------------------------
  // Informations societe (en-tete des documents)
  // -------------------------------------------------------------------------

  Future<void> updateCompany({
    String? name,
    String? activity,
    String? address,
    String? phone,
    String? logo,
  }) async {
    if (name != null) {
      _companyName = name;
      await _storage.setCompanyName(name);
    }
    if (activity != null) {
      _activityName = activity;
      await _storage.setActivityName(activity);
    }
    if (address != null) {
      _companyAddress = address;
      await _storage.setCompanyAddress(address);
    }
    if (phone != null) {
      _companyPhone = phone;
      await _storage.setCompanyPhone(phone);
    }
    if (logo != null) {
      _companyLogo = logo.isEmpty ? null : logo;
      await _storage.setCompanyLogo(_companyLogo);
    }
    notifyListeners();
  }
}
