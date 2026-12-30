import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/constants/app_constants.dart';

/// Cible de connexion resolue par le serveur Safe Event.
class SafeEventTarget {
  const SafeEventTarget({required this.host, required this.databasePath});

  final String host;
  final String databasePath;
}

/// Echec de resolution Safe Event (message directement affichable).
class SafeEventException implements Exception {
  const SafeEventException(this.message, {this.displayable = false});

  final String message;

  /// Indique que [message] est un message fourni par le serveur qui peut etre
  /// affiche tel quel a l'utilisateur (ex. « abonnement epuise »).
  final bool displayable;

  @override
  String toString() => message;
}

/// Interroge le serveur Safe Event pour transformer un abonnement (utilisateur
/// / mot de passe) en adresse IP et chemin de base Firebird.
///
/// Protocole repris de l'application historique : ouverture d'un socket TCP,
/// envoi de `SAFE_VIEWER:<user>:<pass>::cccc`, puis lecture de la reponse
/// `ip|chemin`.
abstract final class SafeEventResolver {
  static Future<SafeEventTarget> resolve({
    required String user,
    required String password,
  }) async {
    final response = await _exchange('SAFE_VIEWER:$user:$password:::cccc');
    return parse(response);
  }

  /// Decoupe la reponse du serveur (`ip|chemin`).
  static SafeEventTarget parse(String raw) {
    final token = raw.trim();
    final separator = token.indexOf('|');
    if (separator < 0) {
      // Le serveur renvoie un message texte (ex. « abonnement epuise ») au lieu
      // de l'adresse : on le marque affichable tel quel.
      if (_isSubscriptionMessage(token)) {
        throw SafeEventException(token, displayable: true);
      }
      throw const SafeEventException('Reponse du service securise invalide');
    }
    final host = token.substring(0, separator).trim();
    var path = token.substring(separator + 1).trim().replaceAll('\\', '/');
    if (host.isEmpty || path.isEmpty) {
      throw const SafeEventException('Reponse Safe Event invalide');
    }
    if (!path.toUpperCase().endsWith('.FDB')) {
      path = '$path.FDB';
    }
    return SafeEventTarget(host: host, databasePath: path);
  }

  /// Detecte un message d'abonnement renvoye par le serveur (abonnement
  /// epuise, expire, suspendu...), a afficher tel quel a l'utilisateur.
  static bool _isSubscriptionMessage(String token) {
    final text = _normalize(token);
    return text.contains('abonnement') ||
        text.contains('epuise') ||
        text.contains('expire') ||
        text.contains('suspend');
  }

  /// Minuscules sans accents pour comparer les messages du serveur.
  static String _normalize(String value) {
    var text = value.toLowerCase();
    const from = 'àâäéèêëîïôöùûüç';
    const to = 'aaaeeeeiioouuuc';
    for (var i = 0; i < from.length; i++) {
      text = text.replaceAll(from[i], to[i]);
    }
    return text;
  }

  static Future<String> _exchange(String message) async {
    final Socket socket;
    try {
      socket = await Socket.connect(
        AppConstants.safeEventHost,
        AppConstants.safeEventPort,
        timeout: const Duration(seconds: 8),
      );
    } on SocketException {
      throw const SafeEventException('Service securise injoignable');
    }

    final buffer = StringBuffer();
    final completer = Completer<String>();
    Timer? idle;

    void complete() {
      if (completer.isCompleted) return;
      idle?.cancel();
      completer.complete(buffer.toString());
    }

    final subscription = socket.listen(
      (chunk) {
        buffer.write(utf8.decode(chunk, allowMalformed: true));
        if (buffer.toString().contains('|')) {
          complete();
        } else {
          // Reponse complete recue en un seul paquet : on attend une courte
          // fenetre d'inactivite avant de considerer la lecture terminee.
          idle?.cancel();
          idle = Timer(const Duration(milliseconds: 400), complete);
        }
      },
      onError: (Object _) {
        idle?.cancel();
        if (!completer.isCompleted) {
          completer.completeError(
            const SafeEventException('Erreur reseau Safe Event'),
          );
        }
      },
      onDone: complete,
      cancelOnError: true,
    );

    try {
      socket.write(message);
      await socket.flush();
      return await completer.future.timeout(
        const Duration(seconds: 12),
        onTimeout: (() => buffer.toString()),
      );
    } finally {
      idle?.cancel();
      await subscription.cancel();
      socket.destroy();
    }
  }
}
