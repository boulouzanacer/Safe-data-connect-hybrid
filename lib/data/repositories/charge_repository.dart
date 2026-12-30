import '../models/charge.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Acces aux charges (procedure `CSCHARGES`).
class ChargeRepository {
  const ChargeRepository();

  static const String listSql =
      "SELECT * FROM CSCHARGES (?, ?, '%', '%', '%', '%', '%', '%')";

  static const String countSql =
      "SELECT COUNT(*) FROM CSCHARGES (?, ?, '%', '%', '%', '%', '%', '%')";

  /// Charges d'une periode (bornes identiques = une seule journee).
  Future<List<Charge>> fetchByDate(
    ServerProfile profile,
    String date, {
    void Function(int loaded, int total)? onProgress,
  }) {
    return FirebirdExecutor.loadPaged(
      profile,
      countSql: countSql,
      dataSql: listSql,
      params: [date, date],
      map: Charge.fromRow,
      onProgress: onProgress,
    );
  }
}
