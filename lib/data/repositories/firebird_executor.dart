import '../../core/constants/app_constants.dart';
import '../../services/safe_event_resolver.dart';
import '../firebird/firebird.dart';
import '../models/server_profile.dart';

/// Execute une operation Firebird a distance via le protocole reseau.
///
/// Le driver `firebird_dart` dialogue directement avec le serveur par sockets
/// (aucune bibliotheque native) : les operations sont deja asynchrones et ne
/// bloquent donc pas l'interface, sans isolate dedie. Une connexion est
/// ouverte puis fermee a chaque appel (meme approche que l'application
/// historique qui ouvrait une connexion par tache d'import).
///
/// Les profils Safe Event sont au prealable resolus via le serveur Safe Event
/// (identifiant / mot de passe -> adresse IP + chemin de la base).
class FirebirdExecutor {
  const FirebirdExecutor._();

  /// Profils Safe Event resolus (cle : id + identifiants -> profil effectif
  /// pointant vers l'IP et le chemin reels). Evite un aller-retour reseau a
  /// chaque requete.
  static final Map<String, ServerProfile> _resolved = <String, ServerProfile>{};

  /// Renvoie le profil effectif a utiliser pour la connexion.
  ///
  /// Pour un profil [ConnectionType.safeEvent], interroge le serveur Safe Event
  /// et met le resultat en cache ; sinon renvoie [profile] tel quel. Passer
  /// [force] a `true` pour refaire la resolution (ex. au clic sur le profil).
  static Future<ServerProfile> resolveProfile(
    ServerProfile profile, {
    bool force = false,
  }) async {
    if (profile.connectionType != ConnectionType.safeEvent) return profile;
    final key = '${profile.id}|${profile.user}|${profile.password}';
    if (!force) {
      final cached = _resolved[key];
      if (cached != null) return cached;
    }
    final target = await SafeEventResolver.resolve(
      user: profile.user,
      password: profile.password,
    );
    final effective = profile.copyWith(
      host: target.host,
      databasePath: target.databasePath,
      user: AppConstants.defaultUser,
      password: AppConstants.defaultPassword,
      charset: AppConstants.defaultCharset,
    );
    _resolved[key] = effective;
    return effective;
  }

  static Future<T> run<T>(
    ServerProfile profile,
    Future<T> Function(FirebirdConnection db) action,
  ) async {
    final effective = await resolveProfile(profile);
    final db = await FirebirdConnection.attach(
      host: effective.host,
      databasePath: effective.databasePath,
      user: effective.user,
      password: effective.password,
      charset: effective.charset,
      port: effective.port,
    );
    try {
      return await action(db);
    } finally {
      await db.close();
    }
  }

  /// Lit une liste en deux temps : compte le total ([countSql]) puis lit les
  /// lignes page par page ([dataSql]).
  ///
  /// [onProgress] est appele avec le nombre de lignes lues et le total, ce qui
  /// permet d'afficher une barre de progression en pourcentage. Chaque page
  /// est lue par une connexion distincte, [onProgress] est donc rapporte entre
  /// les pages.
  static Future<List<T>> loadPaged<T>(
    ServerProfile profile, {
    required String countSql,
    required String dataSql,
    List<Object?> params = const [],
    required T Function(Map<String, dynamic> row) map,
    void Function(int loaded, int total)? onProgress,
    int pageSize = 300,
  }) async {
    final total = await run<int>(profile, (db) async {
      final rows = await db.query(countSql, params);
      if (rows.isEmpty) return 0;
      return (rows.first.values.first as num?)?.toInt() ?? 0;
    });

    onProgress?.call(0, total);
    if (total <= 0) return <T>[];

    final items = <T>[];
    var offset = 0;
    while (offset < total) {
      final page = await run(
        profile,
        (db) async => db.query(_withPaging(dataSql, pageSize, offset), params),
      );
      items.addAll(page.map(map));
      offset += page.length;
      onProgress?.call(offset > total ? total : offset, total);
      // Page incomplete : on a atteint la fin du resultat.
      if (page.length < pageSize) break;
    }
    return items;
  }

  /// Injecte `FIRST n SKIP m` juste apres le mot-cle `SELECT`.
  static String _withPaging(String sql, int size, int offset) {
    return sql.replaceFirst(
      RegExp(r'^\s*SELECT\s+', caseSensitive: false),
      'SELECT FIRST $size SKIP $offset ',
    );
  }

  /// Teste la connexion (retourne la version du serveur Firebird).
  static Future<String> probe(ServerProfile profile) {
    return run(profile, (db) async {
      final rows = await db.query(
        'SELECT rdb\$get_context(\'SYSTEM\', \'ENGINE_VERSION\') AS VERSION '
        'FROM rdb\$database',
      );
      if (rows.isEmpty) return '';
      return (rows.first['VERSION'] ?? '').toString().trim();
    });
  }
}
