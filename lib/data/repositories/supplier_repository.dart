import '../models/server_profile.dart';
import '../models/situation_entry.dart';
import '../models/supplier.dart';
import 'firebird_executor.dart';

/// Acces aux fournisseurs (table `FOURNIS`).
class SupplierRepository {
  const SupplierRepository();

  static const String listSql = '''
SELECT FOURNIS.CODE_FRS,
       FOURNIS.FOURNIS,
       coalesce(FOURNIS.ADRESSE, '/') AS ADRESSE,
       coalesce(FOURNIS.TEL, '/') AS TEL,
       coalesce(FOURNIS.NUM_RC, '/') AS NUM_RC,
       coalesce(FOURNIS.NUM_ART, '/') AS NUM_ART,
       coalesce(FOURNIS.NUM_IF, '/') AS NUM_IF,
       coalesce(FOURNIS.NUM_IS, '/') AS NUM_IS,
       coalesce(FOURNIS.ACHATS, 0) AS ACHATS,
       coalesce(FOURNIS.VERSER, 0) AS VERSER,
       coalesce(FOURNIS.SOLDE, 0) AS SOLDE
FROM FOURNIS
ORDER BY FOURNIS.FOURNIS''';

  /// Nombre total de fournisseurs.
  static const String countSql = 'SELECT COUNT(*) FROM FOURNIS';

  /// Tous les fournisseurs.
  Future<List<Supplier>> fetchAll(
    ServerProfile profile, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: countSql,
      dataSql: listSql,
      map: Supplier.fromRow,
      onProgress: onProgress,
    );
  }

  /// Situation d'un fournisseur (procedure `CSFOURNIS`).
  Future<List<SituationEntry>> fetchSituation(
    ServerProfile profile,
    String codeFrs,
  ) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query('SELECT * FROM CSFOURNIS (?)', [codeFrs]);
      return rows.map(SituationEntry.fromRow).toList();
    });
  }
}
