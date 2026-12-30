import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'firebird_bindings.dart';

/// Exception remontee par le moteur Firebird (traduction du status vector).
class FirebirdException implements Exception {
  FirebirdException(this.message, {this.sqlCode = 0, this.gdsCodes = const []});

  /// Message lisible construit via `fb_interpret`.
  final String message;

  /// SQLCODE Firebird (via `isc_sqlcode`).
  final int sqlCode;

  /// Codes GDS bruts du status vector (utiles pour un diagnostic fin).
  final List<int> gdsCodes;

  @override
  String toString() =>
      'FirebirdException${sqlCode != 0 ? ' (SQLCODE $sqlCode)' : ''}: $message';
}

/// Traduit un status vector Firebird en texte lisible via `fb_interpret`.
///
/// `fb_interpret` avance le pointeur de vecteur a chaque appel ; on boucle
/// jusqu'a ce qu'il ne reste plus de message.
String interpretStatus(FirebirdBindings bindings, Pointer<IntPtr> status) {
  const int bufferSize = 1024;
  final buffer = calloc<Uint8>(bufferSize);
  final holder = calloc<Pointer<IntPtr>>();
  holder.value = status;
  final messages = <String>[];
  try {
    while (true) {
      final len = bindings.fbInterpret(buffer, bufferSize, holder);
      if (len <= 0) break;
      messages.add(utf8.decode(buffer.asTypedList(len), allowMalformed: true));
    }
  } finally {
    calloc.free(holder);
    calloc.free(buffer);
  }
  return messages.isEmpty ? 'Erreur Firebird inconnue' : messages.join(' — ');
}
