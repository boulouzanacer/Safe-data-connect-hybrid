/// Constantes applicatives (valeurs par defaut, identifiants de stockage...).
abstract final class AppConstants {
  static const String appName = 'Safe Data Connect';
  static const String appVersion = '230826';

  // Valeurs de connexion par defaut (reprises de l'application historique).
  static const String defaultHost = '192.168.1.229';
  static const String defaultDatabasePath =
      'D:/P-VENTE/DATA/PME PRO/DISTRIBUTE.FDB';
  static const String defaultUser = 'SYSDBA';
  static const String defaultPassword = 'masterkey';
  static const String defaultCharset = 'WIN1256';
  static const int defaultPort = 3050;

  // Serveur Safe Event (resolution abonnement -> IP / chemin de la base).
  static const String safeEventHost = '105.96.9.62';
  static const int safeEventPort = 1209;

  // Cles de stockage local (SharedPreferences).
  static const String prefsProfiles = 'sdc_profiles';
  static const String prefsActiveProfile = 'sdc_active_profile';
  static const String prefsReseller = 'sdc_reseller';

  // Informations societe (en-tete des documents PDF / tickets).
  static const String prefsCompanyName = 'sdc_company_name';
  static const String prefsActivityName = 'sdc_activity_name';
  static const String prefsCompanyAddress = 'sdc_company_address';
  static const String prefsCompanyPhone = 'sdc_company_phone';
  static const String prefsCompanyLogo = 'sdc_company_logo';

  /// Codes revendeur saisis au premier lancement : code a 4 chiffres -> nom
  /// du revendeur. Repris a l'identique de l'application historique.
  static const Map<String, String> resellerCodes = <String, String>{
    '0000': 'SAFE SOFT',
    '0101': 'COMPOS SOFT',
    '0202': 'TIEMPO SOFT',
    '0303': 'CHERRATA SOFT',
    '0404': 'EASY SOFT',
    '0505': 'MOON SOFT',
    '0606': 'GLOBAL TECH',
    '0707': 'DSX SYSTEME',
    '0808': 'PRO SOLUTION',
    '0909': 'SOFT SPACE',
    '1010': 'TECH POS',
    '1111': 'NDHL',
    '1212': 'IBSMAX',
    '1313': 'MMBOX',
    '1414': 'LAGA',
    '1515': 'DELPHI SOFT',
    '1616': 'ACIDOMTECH',
    '1717': 'EL KHALIL SOFT',
    '1818': 'BBS',
    '2020': 'GENERAL IT',
    '2121': 'TIFAWT TECHNOLOGIE',
    '2626': 'DARIA COMPUTER',
    '3030': 'DATA PRO',
    '3131': 'AFKAR SOFT',
    '3232': 'AZAD ADRAR',
    '3333': 'VAST SOFT',
    '3434': 'EASY SOLUTION',
    '3535': 'CAM PLUS',
    '3737': 'EXPERT INFO',
    '4040': 'ATLANTIC SOLUTION',
    '4242': 'KATIA QUEEN SOFT',
    '4343': 'NOUH BARIKA',
    '4444': 'OA TECH',
    '4545': 'MATEN AFKAR',
    '4646': 'APEX',
    '4747': 'INFO MICRO DRIEF',
    '4848': 'BR SOFT',
    '4949': 'TECHNO_INFODZ',
    '5050': 'SSG SERVICES',
  };
}
