import '../models/bon.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Acces aux bons de commande.
///
/// Ventes (`BCC1` / `BCC2`) et achats (`BC1` / `BC2`).
class OrderRepository {
  const OrderRepository();

  static const String _saleOrderHeader = '''
BCC1.RECORDID,
BCC1.NUM_BON,
BCC1.DATE_BON,
BCC1.HEURE,
BCC1.CODE_CLIENT,
BCC1.NBR_P,
BCC1.HT,
BCC1.TVA,
BCC1.TIMBRE,
BCC1.REMISE,
BCC1.VERSER,
BCC1.ANCIEN_SOLDE,
BCC1.MODE_RG,
BCC1.HT + BCC1.TVA + BCC1.TIMBRE AS TOT_TTC,
BCC1.MONTANT_ACHAT,
BCC1.MODE_TARIF,
BCC1.TOT_QTE,
BCC1.HT + BCC1.TVA + BCC1.TIMBRE - BCC1.REMISE AS MONTANT_BON,
BCC1.HT - BCC1.REMISE - BCC1.MONTANT_ACHAT AS BENIFICE_BON,
BCC1.ANCIEN_SOLDE + (BCC1.HT + BCC1.TVA + BCC1.TIMBRE - BCC1.REMISE) - BCC1.VERSER AS RESTE,
BCC1.LATITUDE,
BCC1.LONGITUDE,
BCC1.CODE_DEPOT,
BCC1.CODE_VENDEUR,
BCC1.EXPORTATION,
coalesce(BCC1.BLOCAGE, 'M') AS BLOCAGE,
BCC1.UTILISATEUR,
CLIENTS.CLIENT,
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

  static const String _purchaseOrderHeader = '''
BC1.RECORDID,
BC1.NUM_BON,
BC1.DATE_BON,
BC1.HEURE,
BC1.CODE_FRS,
BC1.NBR_P,
BC1.HT,
BC1.TVA,
BC1.TIMBRE,
BC1.REMISE,
BC1.VERSER,
BC1.ANCIEN_SOLDE,
BC1.MODE_RG,
BC1.HT + BC1.TVA + BC1.TIMBRE AS TOT_TTC,
BC1.TOT_QTE,
BC1.HT + BC1.TVA + BC1.TIMBRE - BC1.REMISE AS MONTANT_BON,
BC1.ANCIEN_SOLDE + (BC1.HT + BC1.TVA + BC1.TIMBRE - BC1.REMISE) - BC1.VERSER AS RESTE,
coalesce(BC1.BLOCAGE, 'M') AS BLOCAGE,
BC1.UTILISATEUR,
FOURNIS.FOURNIS,
FOURNIS.ADRESSE,
FOURNIS.TEL''';

  static const String _saleOrderSql = '''
SELECT $_saleOrderHeader
FROM BCC1
LEFT JOIN CLIENTS ON BCC1.CODE_CLIENT = CLIENTS.CODE_CLIENT
WHERE BCC1.DATE_BON = ?
ORDER BY BCC1.HEURE''';

  static const String _purchaseOrderSql = '''
SELECT $_purchaseOrderHeader
FROM BC1
LEFT JOIN FOURNIS ON BC1.CODE_FRS = FOURNIS.CODE_FRS
WHERE BC1.DATE_BON = ?
ORDER BY BC1.HEURE''';

  static const String _saleOrderCount =
      'SELECT COUNT(*) FROM BCC1 WHERE BCC1.DATE_BON = ?';

  static const String _purchaseOrderCount =
      'SELECT COUNT(*) FROM BC1 WHERE BC1.DATE_BON = ?';

  /// Bons de commande client d'une date.
  Future<List<BonHeader>> fetchSaleOrders(
    ServerProfile profile,
    String date, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: _saleOrderCount,
      dataSql: _saleOrderSql,
      params: [date],
      map: (row) => BonHeader.fromRow(row, BonKind.saleOrder),
      onProgress: onProgress,
    );
  }

  /// Bons de commande fournisseur d'une date.
  Future<List<BonHeader>> fetchPurchaseOrders(
    ServerProfile profile,
    String date, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: _purchaseOrderCount,
      dataSql: _purchaseOrderSql,
      params: [date],
      map: (row) => BonHeader.fromRow(row, BonKind.purchaseOrder),
      onProgress: onProgress,
    );
  }

  /// Lignes d'un bon de commande client.
  Future<List<BonLine>> fetchSaleOrderLines(
    ServerProfile profile,
    String number,
  ) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query('''
SELECT BCC2.RECORDID,
       BCC2.NUM_BON,
       BCC2.CODE_BARRE,
       BCC2.PRODUIT,
       BCC2.NBRE_COLIS,
       BCC2.COLISSAGE,
       BCC2.QTE,
       BCC2.QTE_GRAT,
       BCC2.PV_HT,
       BCC2.TVA,
       BCC2.PA_HT AS PA_HT
FROM BCC2
WHERE BCC2.NUM_BON = ?
ORDER BY BCC2.RECORDID''', [number]);
      return rows.map(BonLine.fromRow).toList();
    });
  }

  /// Lignes d'un bon de commande fournisseur.
  Future<List<BonLine>> fetchPurchaseOrderLines(
    ServerProfile profile,
    String number,
  ) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query('''
SELECT BC2.RECORDID,
       BC2.NUM_BON,
       BC2.CODE_BARRE,
       BC2.PRODUIT,
       BC2.NBRE_COLIS,
       BC2.COLISSAGE,
       BC2.QTE,
       BC2.QTE_GRAT,
       BC2.PA_HT AS PV_HT,
       BC2.PA_HT,
       BC2.TVA
FROM BC2
WHERE BC2.NUM_BON = ?
ORDER BY BC2.RECORDID''', [number]);
      return rows.map(BonLine.fromRow).toList();
    });
  }
}
