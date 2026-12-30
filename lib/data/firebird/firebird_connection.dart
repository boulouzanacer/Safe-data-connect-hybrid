import 'dart:convert';

import 'package:firebird_dart/firebird_dart.dart';

import 'firebird_charset.dart';

/// Une ligne de resultat : nom de colonne -> valeur Dart.
typedef FbRow = Map<String, dynamic>;

/// Connexion a une base Firebird via le protocole reseau (`firebird_dart`).
///
/// Le driver implemente directement le protocole filaire (`op_*`) : aucune
/// bibliotheque native (`libfbclient.so` / FFI) n'est requise, la couche est
/// donc identique sur Android et iOS. Toutes les operations sont
/// asynchrones (sockets), d'ou l'API `Future`.
///
/// L'API publique (`attach`, `query`, `queryOne`, `execute`, `close`,
/// `isAttached`, `charset`) reste celle de l'ancienne couche FFI afin de ne
/// pas modifier les appelants au-dela de l'`await`.
class FirebirdConnection {
  FirebirdConnection._(this._connection, this._charset);

  final FbConnection _connection;

  /// Jeu de caracteres logique de la connexion (WIN1256 par defaut).
  final String _charset;

  bool _attached = true;

  bool get isAttached => _attached;

  /// Nom du jeu de caracteres logique courant.
  String get charset => _charset;

  // -------------------------------------------------------------------------
  // Ouverture / fermeture
  // -------------------------------------------------------------------------

  /// Ouvre une connexion a la base [databasePath] situee sur [host].
  ///
  /// [databasePath] est le chemin complet du fichier `.FDB` cote serveur
  /// (ex. `D:/P-VENTE/DATA/PME PRO/DISTRIBUTE.FDB`).
  static Future<FirebirdConnection> attach({
    required String host,
    required String databasePath,
    String user = 'SYSDBA',
    String password = 'masterkey',
    String charset = 'WIN1256',
    int port = 3050,
  }) async {
    final settings = FbConnectionSettings(
      host: host,
      port: port,
      database: databasePath,
      user: user,
      password: password,
      // WIN1256 n'est pas connu du driver : on se connecte en UTF8 et on
      // laisse le serveur transliterer les colonnes declarees (WIN1256 ->
      // UTF8). Les colonnes `CHARACTER SET NONE` sont, elles, renvoyees en
      // octets bruts et decodees via [noneEncoding].
      charset: _wireCharset(charset),
      noneEncoding: _noneEncoding(charset),
      dialect: 3,
      // Comme l'ancienne couche FFI : NUMERIC/DECIMAL en `double`, et
      // suppression des espaces de remplissage des `CHAR(n)`.
      numericMode: FbNumericMode.double,
      trimChar: true,
    );
    final connection = await FbConnection.connect(settings);
    return FirebirdConnection._(connection, charset);
  }

  /// Ferme proprement la connexion.
  Future<void> close() async {
    if (_attached) {
      _attached = false;
      await _connection.close();
    }
  }

  // -------------------------------------------------------------------------
  // API requetes
  // -------------------------------------------------------------------------

  /// Execute une requete de selection et renvoie toutes les lignes.
  Future<List<FbRow>> query(
    String sql, [
    List<Object?> params = const [],
  ]) async {
    _ensureAttached();
    final rows = await _connection.queryMaps(
      sql,
      params.isEmpty ? null : params,
    );
    return [for (final row in rows) _normalize(row)];
  }

  /// Execute une requete et renvoie la premiere ligne (ou `null`).
  Future<FbRow?> queryOne(
    String sql, [
    List<Object?> params = const [],
  ]) async {
    final rows = await query(sql, params);
    return rows.isEmpty ? null : rows.first;
  }

  /// Execute une instruction DML (INSERT/UPDATE/DELETE/EXECUTE PROCEDURE)
  /// dans une transaction validee automatiquement.
  Future<void> execute(
    String sql, [
    List<Object?> params = const [],
  ]) async {
    _ensureAttached();
    await _connection.execute(sql, params.isEmpty ? null : params);
  }

  // -------------------------------------------------------------------------
  // Conversions
  // -------------------------------------------------------------------------

  /// Le driver renvoie les dates/heures en UTC (memes champs que le mur
  /// d'horloge stocke). L'ancienne couche FFI les renvoyait naives en heure
  /// locale : on reproduit ce comportement pour ne rien changer a l'UI.
  Map<String, dynamic> _normalize(Map<String, Object?> row) {
    final out = <String, dynamic>{};
    row.forEach((key, value) {
      if (value is DateTime && value.isUtc) {
        out[key] = DateTime(
          value.year,
          value.month,
          value.day,
          value.hour,
          value.minute,
          value.second,
          value.millisecond,
          value.microsecond,
        );
      } else {
        out[key] = value;
      }
    });
    return out;
  }

  static String _wireCharset(String charset) {
    final upper = charset.toUpperCase();
    return switch (upper) {
      'WIN1256' || 'CP1256' => 'UTF8',
      _ => charset,
    };
  }

  static Encoding? _noneEncoding(String charset) {
    return switch (charset.toUpperCase()) {
      'WIN1256' || 'CP1256' => const Win1256Codec(),
      _ => null,
    };
  }

  // -------------------------------------------------------------------------
  // Statut
  // -------------------------------------------------------------------------

  void _ensureAttached() {
    if (!_attached) {
      throw StateError('Connexion Firebird non ouverte.');
    }
  }
}
