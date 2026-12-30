import '../models/bon.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Acces aux bons de livraison / ventes (`BON1` entete, `BON2` lignes).
class SaleRepository {
  const SaleRepository();

  static const String _headerColumns = '''
BON1.RECORDID,
BON1.NUM_BON,
BON1.DATE_BON,
BON1.HEURE,
BON1.CODE_CLIENT,
BON1.NBR_P,
BON1.HT,
BON1.TVA,
BON1.TIMBRE,
BON1.REMISE,
BON1.VERSER,
BON1.ANCIEN_SOLDE,
BON1.MODE_RG,
BON1.HT + BON1.TVA + BON1.TIMBRE AS TOT_TTC,
BON1.MONTANT_ACHAT,
BON1.MODE_TARIF,
BON1.TOT_QTE,
BON1.HT + BON1.TVA + BON1.TIMBRE - BON1.REMISE AS MONTANT_BON,
BON1.HT - BON1.REMISE - BON1.MONTANT_ACHAT AS BENIFICE_BON,
BON1.ANCIEN_SOLDE + (BON1.HT + BON1.TVA + BON1.TIMBRE - BON1.REMISE) - BON1.VERSER AS RESTE,
BON1.LATITUDE,
BON1.LONGITUDE,
BON1.CODE_DEPOT,
BON1.CODE_VENDEUR,
BON1.EXPORTATION,
coalesce(BON1.BLOCAGE, 'M') AS BLOCAGE,
BON1.UTILISATEUR,
coalesce(CLIENTS.CLIENT, 'VENTE-COMPTOIR') AS CLIENT,
CLIENTS.ADRESSE,
CLIENTS.WILAYA,
CLIENTS.COMMUNE,
CLIENTS.TEL,
CLIENTS.NUM_RC,
CLIENTS.NUM_IF,
CLIENTS.NUM_ART,
CLIENTS.NUM_IS,
CLIENTS.LATITUDE AS LATITUDE_CLIENT,
CLIENTS.LONGITUDE AS LONGITUDE_CLIENT,
CLIENTS.SOLDE AS SOLDE_CLIENT,
CLIENTS.CREDIT_LIMIT''';

  static const String listSql = '''
SELECT $_headerColumns
FROM BON1
LEFT JOIN CLIENTS ON BON1.CODE_CLIENT = CLIENTS.CODE_CLIENT
WHERE BON1.DATE_BON = ?
ORDER BY BON1.HEURE''';

  static const String countSql =
      'SELECT COUNT(*) FROM BON1 WHERE BON1.DATE_BON = ?';

  /// Entetes des ventes d'une date (format `YYYY-MM-DD`).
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
      map: (row) => BonHeader.fromRow(row, BonKind.sale),
      onProgress: onProgress,
    );
  }

  /// Lignes d'un bon de vente.
  Future<List<BonLine>> fetchLines(ServerProfile profile, String number) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query('''
SELECT BON2.RECORDID,
       BON2.NUM_BON,
       BON2.CODE_BARRE,
       BON2.PRODUIT,
       BON2.NBRE_COLIS,
       BON2.COLISSAGE,
       BON2.QTE,
       BON2.QTE_GRAT,
       BON2.PV_HT,
       BON2.TVA,
       BON2.PA_HT,
       BON2.CODE_DEPOT
FROM BON2
WHERE BON2.NUM_BON = ?
ORDER BY BON2.RECORDID''', [number]);
      return rows.map(BonLine.fromRow).toList();
    });
  }
}
