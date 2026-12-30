import '../models/document_params.dart';
import '../models/product.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Code-barres secondaire d'un produit (table `CODEBARRE`).
class ProductBarcode {
  const ProductBarcode({required this.barcode, required this.synonym});

  final String barcode;
  final String synonym;
}

/// Acces aux produits, familles, codes-barres et parametres.
class ProductRepository {
  const ProductRepository();

  static const String familiesSql =
      'SELECT RECORDID, FAMILLE FROM FAMILLES ORDER BY FAMILLE';

  static const String productsSql = '''
SELECT PRODUIT.CODE_BARRE,
       PRODUIT.REF_PRODUIT,
       PRODUIT.PRODUIT,
       PRODUIT.DETAILLE,
       coalesce(PRODUIT.PA_HT, 0) AS PA_HT,
       coalesce(PRODUIT.TVA, 0) AS TVA,
       coalesce(PRODUIT.PAMP_HT, 0) AS PAMP_HT,
       coalesce(PRODUIT.PROMO, 0) AS PROMO,
       coalesce(PRODUIT.D1, '01-01-1900') AS D1,
       coalesce(PRODUIT.D2, '01-01-1900') AS D2,
       cast(coalesce(PRODUIT.PP1_HT, 0) as decimal(17,2)) AS PP1_HT,
       coalesce(PRODUIT.PV1_HT, 0) AS PV1_HT,
       coalesce(PRODUIT.PV2_HT, 0) AS PV2_HT,
       coalesce(PRODUIT.PV3_HT, 0) AS PV3_HT,
       coalesce(PRODUIT.PV4_HT, 0) AS PV4_HT,
       coalesce(PRODUIT.PV5_HT, 0) AS PV5_HT,
       coalesce(PRODUIT.PV6_HT, 0) AS PV6_HT,
       coalesce(PRODUIT.STOCK, 0) AS STOCK,
       coalesce(PRODUIT.FAMILLE, '') AS FAMILLE,
       PRODUIT.COLISSAGE,
       PRODUIT.PHOTO,
       coalesce(PRODUIT.GER_LOT, 0) AS GER_LOT,
       coalesce(PRODUIT.MAT_PREM, 0) AS MAT_PREM
FROM PRODUIT
WHERE coalesce(PRODUIT.SUP, 0) = 0
ORDER BY PRODUIT.PRODUIT''';

  static const String barcodesSql = '''
SELECT CODEBARRE.CODE_BARRE, CODEBARRE.CODE_BARRE_SYN
FROM CODEBARRE
LEFT JOIN PRODUIT ON (PRODUIT.CODE_BARRE = CODEBARRE.CODE_BARRE)
WHERE coalesce(PRODUIT.SUP, 0) = 0''';

  static const String params2Sql =
      'SELECT PARAMS2.PARAMETRES, PARAMS2.VALEURE FROM PARAMS2';

  /// Liste des familles de produits.
  Future<List<ProductFamily>> fetchFamilies(ServerProfile profile) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query(familiesSql);
      return rows.map(ProductFamily.fromRow).toList();
    });
  }

  /// Nombre total de produits actifs.
  static const String countSql =
      'SELECT COUNT(*) FROM PRODUIT WHERE coalesce(PRODUIT.SUP, 0) = 0';

  /// Tous les produits actifs.
  Future<List<Product>> fetchAll(
    ServerProfile profile, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: countSql,
      dataSql: productsSql,
      map: Product.fromRow,
      onProgress: onProgress,
    );
  }

  /// Codes-barres secondaires (synonymes).
  Future<List<ProductBarcode>> fetchBarcodes(ServerProfile profile) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query(barcodesSql);
      return rows.map((row) {
        return ProductBarcode(
          barcode: (row['CODE_BARRE'] ?? '').toString().trim(),
          synonym: (row['CODE_BARRE_SYN'] ?? '').toString().trim(),
        );
      }).toList();
    });
  }

  /// Parametres documents (prix actifs, titres).
  Future<DocumentParams> fetchParams(ServerProfile profile) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query(params2Sql);
      return DocumentParams.fromParamRows(rows);
    });
  }
}
