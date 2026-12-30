import '../models/bon.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Acces aux bons d'achat (`BON_A1` entete, `BON_A2` lignes).
class PurchaseRepository {
  const PurchaseRepository();

  static const String _headerColumns = '''
BON_A1.RECORDID,
BON_A1.NUM_BON,
BON_A1.DATE_BON,
BON_A1.HEURE,
BON_A1.CODE_FRS,
BON_A1.NBR_P,
BON_A1.HT,
BON_A1.TVA,
BON_A1.TIMBRE,
BON_A1.REMISE,
BON_A1.VERSER,
BON_A1.ANCIEN_SOLDE,
BON_A1.MODE_RG,
BON_A1.HT + BON_A1.TVA + BON_A1.TIMBRE AS TOT_TTC,
BON_A1.TOT_QTE,
BON_A1.HT + BON_A1.TVA + BON_A1.TIMBRE - BON_A1.REMISE AS MONTANT_BON,
BON_A1.ANCIEN_SOLDE + (BON_A1.HT + BON_A1.TVA + BON_A1.TIMBRE - BON_A1.REMISE) - BON_A1.VERSER AS RESTE,
coalesce(BON_A1.BLOCAGE, 'M') AS BLOCAGE,
BON_A1.UTILISATEUR,
FOURNIS.FOURNIS,
FOURNIS.ADRESSE,
FOURNIS.TEL''';

  static const String listSql = '''
SELECT $_headerColumns
FROM BON_A1
LEFT JOIN FOURNIS ON BON_A1.CODE_FRS = FOURNIS.CODE_FRS
WHERE BON_A1.DATE_BON = ?
ORDER BY BON_A1.HEURE''';

  static const String countSql =
      'SELECT COUNT(*) FROM BON_A1 WHERE BON_A1.DATE_BON = ?';

  /// Entetes des achats d'une date (format `YYYY-MM-DD`).
  Future<List<BonHeader>> fetchByDate(
    ServerProfile profile,
    String date, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: countSql,
      dataSql: listSql,
      params: [date],
      map: (row) => BonHeader.fromRow(row, BonKind.purchase),
      onProgress: onProgress,
    );
  }

  /// Lignes d'un bon d'achat.
  Future<List<BonLine>> fetchLines(ServerProfile profile, String number) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query('''
SELECT BON_A2.RECORDID,
       BON_A2.NUM_BON,
       BON_A2.CODE_BARRE,
       BON_A2.PRODUIT,
       BON_A2.NBRE_COLIS,
       BON_A2.COLISSAGE,
       BON_A2.QTE,
       BON_A2.QTE_GRAT,
       BON_A2.PA_HT AS PV_HT,
       BON_A2.PA_HT,
       BON_A2.TVA
FROM BON_A2
WHERE BON_A2.NUM_BON = ?
ORDER BY BON_A2.RECORDID''', [number]);
      return rows.map(BonLine.fromRow).toList();
    });
  }
}
