import '../../data/firebird/firebird_exception.dart';
import '../../services/safe_event_resolver.dart';

/// Traduit toute erreur technique en message metier clair pour l'utilisateur.
///
/// Les messages renvoyes n'exposent jamais de donnees sensibles : ni adresse
/// IP, ni nom d'hote, ni port, ni chemin de base, ni identifiant, ni requete
/// SQL. Ils decrivent uniquement la situation et l'action a entreprendre.
abstract final class ErrorMessages {
  /// Message de repli lorsqu'aucune cause connue n'est identifiee.
  static const String generic =
      'Operation impossible pour le moment. Verifiez votre connexion puis '
      'reessayez. Si le probleme persiste, contactez votre administrateur.';

  static const String _serviceUnavailable =
      'Le service securise est momentanement indisponible. '
      'Verifiez votre abonnement et votre acces Internet, puis reessayez.';

  static const String _unreachable =
      'Le serveur est injoignable pour le moment. '
      'Verifiez votre reseau puis reessayez.';

  static const String _rejected =
      'Les identifiants de connexion ont ete refuses. '
      'Verifiez vos acces aupres de votre administrateur.';

  static const String _databaseMissing =
      'La base de donnees est introuvable ou indisponible. '
      'Contactez votre administrateur.';

  static const String _busy =
      'La base de donnees est momentanement occupee. '
      'Patientez quelques instants puis reessayez.';

  static const String _serverError =
      'Le serveur a rencontre une erreur. Reessayez ; si le probleme '
      'persiste, contactez votre administrateur.';

  /// Renvoie un message professionnel correspondant a [error], sans jamais
  /// divulguer de detail technique sensible.
  static String describe(Object? error) {
    if (error is SafeEventException) {
      // Exception : les messages fournis par le serveur (ex. abonnement
      // epuise) sont affiches tels quels.
      if (error.displayable && error.message.trim().isNotEmpty) {
        return error.message.trim();
      }
      return _serviceUnavailable;
    }
    if (error is FirebirdException) {
      final message = error.message.toLowerCase();
      if (message.contains('network') ||
          message.contains('unreachable') ||
          message.contains('timeout') ||
          message.contains('timed out') ||
          message.contains('connection') ||
          error.sqlCode == -902) {
        return _unreachable;
      }
      if (message.contains('user name and password') ||
          message.contains('password') ||
          message.contains('not defined') ||
          message.contains('login') ||
          error.sqlCode == -901) {
        return _rejected;
      }
      if (message.contains('i/o error') ||
          message.contains('no such file') ||
          message.contains('not found') ||
          message.contains('unavailable')) {
        return _databaseMissing;
      }
      if (message.contains('lock') || message.contains('deadlock')) {
        return _busy;
      }
      return _serverError;
    }
    return generic;
  }
}
