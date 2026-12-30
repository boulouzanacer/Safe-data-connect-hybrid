import 'dart:ffi';

import 'firebird_bindings.dart';

/// Point d'entree unique vers la bibliotheque cliente Firebird.
///
/// Les plugins d'authentification (`libSrp.so`, `libChaCha.so`,
/// `libLegacy_Auth.so`) doivent se trouver dans le meme repertoire que
/// `libfbclient.so`. C'est le cas lorsque `useLegacyPackaging = true` est
/// active dans le build Gradle (les .so sont alors extraits cote a cote dans
/// le repertoire natif de l'application).
abstract final class FirebirdLibrary {
  /// Nom de la bibliotheque cliente (Linux/Android).
  static const String libraryName = 'libfbclient.so';

  static FirebirdBindings? _bindings;

  /// Vrai si la bibliotheque a deja ete chargee avec succes.
  static bool get isLoaded => _bindings != null;

  /// Charge (une seule fois) et retourne les points d'entree natifs.
  static FirebirdBindings get instance => _bindings ??= _open();

  static FirebirdBindings _open() {
    try {
      final library = DynamicLibrary.open(libraryName);
      return FirebirdBindings(library);
    } on ArgumentError catch (error) {
      throw StateError(
        'Impossible de charger $libraryName. Verifiez que libfbclient.so '
        '(+ libSrp.so, libChaCha.so, libLegacy_Auth.so) est present dans '
        'android/app/src/main/jniLibs/<abi>/ . Detail: $error',
      );
    }
  }
}
