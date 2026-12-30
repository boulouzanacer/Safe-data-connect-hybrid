import '../models/client.dart';
import '../models/server_profile.dart';
import '../models/situation_entry.dart';
import 'firebird_executor.dart';

/// Acces aux clients (table `CLIENTS`).
class ClientRepository {
  const ClientRepository();

  static const String listSql = '''
SELECT CLIENTS.CODE_CLIENT,
       CLIENTS.CLIENT,
       coalesce(CLIENTS.TEL, '/') AS TEL,
       coalesce(CLIENTS.WILAYA, '<Aucune>') AS WILAYA,
       coalesce(CLIENTS.COMMUNE, '<Aucune>') AS COMMUNE,
       coalesce(CLIENTS.ADRESSE, '/') AS ADRESSE,
       coalesce(CLIENTS.NUM_RC, '/') AS NUM_RC,
       coalesce(CLIENTS.NUM_IF, '/') AS NUM_IF,
       coalesce(CLIENTS.NUM_IS, '/') AS NUM_IS,
       coalesce(CLIENTS.NUM_ART, '/') AS NUM_ART,
       coalesce(CLIENTS.MODE_TARIF, 0) AS MODE_TARIF,
       coalesce(CLIENTS.ACHATS, 0) AS ACHATS,
       coalesce(CLIENTS.VERSER, 0) AS VERSER,
       coalesce(CLIENTS.SOLDE, 0) AS SOLDE,
       coalesce(CLIENTS.SOLDE_INI, 0) AS SOLDE_INI,
       LATITUDE,
       LONGITUDE,
       coalesce(CLIENTS.CREDIT_LIMIT, 0) AS CREDIT_LIMIT
FROM CLIENTS
WHERE coalesce(CLIENTS.SUP, 0) = 0
ORDER BY CLIENTS.CLIENT''';

  /// Nombre total de clients actifs.
  static const String countSql =
      'SELECT COUNT(*) FROM CLIENTS WHERE coalesce(CLIENTS.SUP, 0) = 0';

  /// Tous les clients actifs.
  Future<List<Client>> fetchAll(
    ServerProfile profile, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: countSql,
      dataSql: listSql,
      map: Client.fromRow,
      onProgress: onProgress,
    );
  }

  /// Situation d'un client (procedure `CSCLIENT`).
  Future<List<SituationEntry>> fetchSituation(
    ServerProfile profile,
    String codeClient,
  ) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query('SELECT * FROM CSCLIENT (?)', [codeClient]);
      return rows.map(SituationEntry.fromRow).toList();
    });
  }
}
