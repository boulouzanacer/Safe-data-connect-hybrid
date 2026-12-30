import '../models/journal_definition.dart';
import '../models/server_profile.dart';
import 'firebird_executor.dart';

/// Acces aux journaux : execute la procedure stockee `JO_*` correspondant a
/// la definition demandee, pour une date donnee (date du jour par defaut).
///
/// Chaque procedure prend la date en premier parametre ; les parametres
/// suivants (visibilite, utilisateur) sont fournis par la definition. Les
/// types sont forces via `CAST` afin que le driver lie correctement la date
/// (`DATE`) et les entiers (`INTEGER`).
class JournalRepository {
  const JournalRepository();

  Future<List<Map<String, dynamic>>> fetch(
    ServerProfile profile,
    JournalDefinition definition,
    DateTime date,
  ) {
    final args =
        definition.paramTypes.map((type) => 'CAST(? AS $type)').join(', ');
    final sql = 'SELECT * FROM ${definition.procedure}($args)';
    final params = <Object?>[date, ...definition.extraParams];
    return FirebirdExecutor.run(profile, (db) => db.query(sql, params));
  }
}
