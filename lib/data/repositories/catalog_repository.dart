import '../models/catalog.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Acces aux referentiels : depots, vendeurs.
class CatalogRepository {
  const CatalogRepository();

  /// Entrepots.
  Future<List<Depot>> fetchDepots(ServerProfile profile) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query(
        'SELECT RECORDID, CODE_DEPOT, NOM_DEPOT FROM DEPOT1 ORDER BY NOM_DEPOT',
      );
      return rows.map(Depot.fromRow).toList();
    });
  }

  /// Vendeurs.
  Future<List<Seller>> fetchSellers(ServerProfile profile) {
    return FirebirdExecutor.run(profile, (db) async {
      final rows = await db.query(
        'SELECT RECORDID, CODE_VENDEUR, NOM_VENDEUR FROM VENDEUR '
        'ORDER BY NOM_VENDEUR',
      );
      return rows.map(Seller.fromRow).toList();
    });
  }
}
