import 'dart:convert';
import 'dart:ffi';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'firebird_bindings.dart';
import 'firebird_charset.dart';
import 'firebird_exception.dart';
import 'firebird_library.dart';

/// Une ligne de resultat : nom de colonne -> valeur Dart.
typedef FbRow = Map<String, dynamic>;

/// Connexion a une base Firebird via l'API cliente native (`libfbclient.so`).
///
/// L'appel `attach` ouvre la base ; `query` / `queryOne` executent des
/// requetes de type SELECT et renvoient des lignes ; `execute` gere les
/// instructions DML. Les appels natifs sont bloquants : a utiliser hors du
/// thread de rendu lorsque possible.
class FirebirdConnection {
  FirebirdConnection._(this._bindings, this._charset);

  final FirebirdBindings _bindings;

  /// Jeu de caracteres de la connexion (WIN1256 par defaut, comme l'app Java).
  final String _charset;

  final Pointer<IntPtr> _status = calloc<IntPtr>(FbConst.statusLength);
  Pointer<IntPtr> _db = nullptr;
  bool _attached = false;

  bool get isAttached => _attached;

  /// Nom du jeu de caracteres courant.
  String get charset => _charset;

  // -------------------------------------------------------------------------
  // Ouverture / fermeture
  // -------------------------------------------------------------------------

  /// Ouvre une connexion a la base [databasePath] situee sur [host].
  ///
  /// [databasePath] est le chemin complet du fichier `.FDB` cote serveur
  /// (ex. `D:/P-VENTE/DATA/PME PRO/DISTRIBUTE.FDB`).
  static FirebirdConnection attach({
    required String host,
    required String databasePath,
    String user = 'SYSDBA',
    String password = 'masterkey',
    String charset = 'WIN1256',
    int port = 3050,
  }) {
    final connection = FirebirdConnection._(FirebirdLibrary.instance, charset);
    connection._doAttach(host, databasePath, user, password, port);
    return connection;
  }

  void _doAttach(
    String host,
    String databasePath,
    String user,
    String password,
    int port,
  ) {
    final databaseName = port == 3050
        ? '$host:$databasePath'
        : '$host/$port:$databasePath';

    final dpb = _buildDpb(user: user, password: password, charset: _charset);
    final nameBytes = _encode(databaseName);
    final namePtr = calloc<Uint8>(nameBytes.length + 1);
    namePtr.asTypedList(nameBytes.length + 1).setRange(0, nameBytes.length, nameBytes);

    final dpbPtr = calloc<Uint8>(dpb.length);
    dpbPtr.asTypedList(dpb.length).setAll(0, dpb);

    _db = calloc<IntPtr>();
    try {
      _resetStatus();
      final rc = _bindings.iscAttachDatabase(
          _status, nameBytes.length, namePtr.cast<Utf8>(), _db, dpb.length, dpbPtr);
      _checkOrThrow(rc, 'Connexion a $databaseName');
      _attached = true;
    } finally {
      calloc.free(namePtr);
      calloc.free(dpbPtr);
    }
  }

  /// Ferme proprement la connexion (detach) et libere la memoire native.
  void close() {
    if (_attached) {
      _resetStatus();
      _bindings.iscDetachDatabase(_status, _db);
      _attached = false;
    }
    if (_db != nullptr) {
      calloc.free(_db);
      _db = nullptr;
    }
    calloc.free(_status);
  }

  // -------------------------------------------------------------------------
  // API requetes
  // -------------------------------------------------------------------------

  /// Execute une requete de selection et renvoie toutes les lignes.
  List<FbRow> query(String sql, [List<Object?> params = const []]) {
    _ensureAttached();
    final tr = _startTransaction();
    var trDone = false;
    final keepAlive = <Pointer<NativeType>>[];
    Pointer<IntPtr>? statement;
    Pointer<Uint8>? outputDa;
    Pointer<Uint8>? inputDa;
    try {
      statement = _prepare(tr, sql);
      inputDa = _describeBind(statement);
      _bindParameters(inputDa, params, keepAlive);
      outputDa = _describeOutput(statement);

      _resetStatus();
      final rc = _bindings.iscDsqlExecute(
          _status, tr, statement, FbConst.sqlDialectV6, inputDa ?? nullptr);
      _checkOrThrow(rc, 'Execution de la requete');

      final rows = outputDa == null ? <FbRow>[] : _fetchAll(tr, statement, outputDa);

      trDone = true;
      _commitTransaction(tr);
      return rows;
    } catch (_) {
      if (!trDone) {
        _safeRollback(tr);
        trDone = true;
      }
      rethrow;
    } finally {
      if (statement != null) _freeStatement(statement, FbConst.dsqlDrop);
      if (outputDa != null) {
        _freeOutputBuffers(outputDa);
        calloc.free(outputDa);
      }
      if (inputDa != null) calloc.free(inputDa);
      for (final pointer in keepAlive) {
        calloc.free(pointer);
      }
    }
  }

  /// Execute une requete et renvoie la premiere ligne (ou `null`).
  FbRow? queryOne(String sql, [List<Object?> params = const []]) {
    final rows = query(sql, params);
    return rows.isEmpty ? null : rows.first;
  }

  /// Execute une instruction DML (INSERT/UPDATE/DELETE/EXECUTE PROCEDURE)
  /// dans une transaction validee automatiquement.
  void execute(String sql, [List<Object?> params = const []]) {
    _ensureAttached();
    final tr = _startTransaction();
    var trDone = false;
    final keepAlive = <Pointer<NativeType>>[];
    Pointer<IntPtr>? statement;
    Pointer<Uint8>? inputDa;
    try {
      statement = _prepare(tr, sql);
      inputDa = _describeBind(statement);
      _bindParameters(inputDa, params, keepAlive);

      _resetStatus();
      final rc = _bindings.iscDsqlExecute(
          _status, tr, statement, FbConst.sqlDialectV6, inputDa ?? nullptr);
      _checkOrThrow(rc, 'Execution de la commande');

      trDone = true;
      _commitTransaction(tr);
    } catch (_) {
      if (!trDone) {
        _safeRollback(tr);
        trDone = true;
      }
      rethrow;
    } finally {
      if (statement != null) _freeStatement(statement, FbConst.dsqlDrop);
      if (inputDa != null) calloc.free(inputDa);
      for (final pointer in keepAlive) {
        calloc.free(pointer);
      }
    }
  }

  // -------------------------------------------------------------------------
  // DPB
  // -------------------------------------------------------------------------

  List<int> _buildDpb({
    required String user,
    required String password,
    required String charset,
  }) {
    final builder = BytesBuilder();
    builder.addByte(FbDpb.version1);

    // Dialecte SQL 3.
    builder.addByte(FbDpb.sqlDialect);
    builder.addByte(1);
    builder.addByte(FbConst.sqlDialectV6);

    void addString(int tag, String value) {
      final bytes = _encode(value);
      if (bytes.length > 255) return;
      builder.addByte(tag);
      builder.addByte(bytes.length);
      builder.add(bytes);
    }

    addString(FbDpb.userName, user);
    addString(FbDpb.password, password);
    addString(FbDpb.lcCtype, charset);
    return builder.toBytes();
  }

  // -------------------------------------------------------------------------
  // Transaction
  // -------------------------------------------------------------------------

  Pointer<IntPtr> _startTransaction() {
    final tr = calloc<IntPtr>();
    final tpb = <int>[
      FbTpb.version3,
      FbTpb.readCommitted,
      FbTpb.recVersion,
      FbTpb.wait,
      FbTpb.write,
    ];
    final tpbPtr = calloc<Uint8>(tpb.length);
    tpbPtr.asTypedList(tpb.length).setAll(0, tpb);
    try {
      _resetStatus();
      final rc =
          _bindings.iscStartTransaction(_status, tr, 1, _db, tpb.length, tpbPtr);
      _checkOrThrow(rc, 'Ouverture de la transaction');
    } finally {
      calloc.free(tpbPtr);
    }
    return tr;
  }

  void _commitTransaction(Pointer<IntPtr> tr) {
    try {
      _resetStatus();
      final rc = _bindings.iscCommitTransaction(_status, tr);
      _checkOrThrow(rc, 'Validation de la transaction');
    } finally {
      calloc.free(tr);
    }
  }

  void _safeRollback(Pointer<IntPtr> tr) {
    try {
      _resetStatus();
      _bindings.iscRollbackTransaction(_status, tr);
    } catch (_) {
      // ignore : on annule deja pour cause d'erreur.
    } finally {
      calloc.free(tr);
    }
  }

  // -------------------------------------------------------------------------
  // Statement
  // -------------------------------------------------------------------------

  Pointer<IntPtr> _prepare(Pointer<IntPtr> tr, String sql) {
    final statement = calloc<IntPtr>();
    _resetStatus();
    var rc = _bindings.iscDsqlAllocateStatement(_status, _db, statement);
    _checkOrThrow(rc, 'Allocation du statement');

    final sqlBytes = _encode(sql);
    final sqlPtr = calloc<Uint8>(sqlBytes.length + 1);
    sqlPtr.asTypedList(sqlBytes.length + 1).setRange(0, sqlBytes.length, sqlBytes);
    try {
      _resetStatus();
      rc = _bindings.iscDsqlPrepare(_status, tr, statement, 0,
          sqlPtr.cast<Utf8>(), FbConst.sqlDialectV6, nullptr);
      _checkOrThrow(rc, 'Preparation de la requete');
    } finally {
      calloc.free(sqlPtr);
    }
    return statement;
  }

  void _freeStatement(Pointer<IntPtr> statement, int option) {
    try {
      _resetStatus();
      _bindings.iscDsqlFreeStatement(_status, statement, option);
    } catch (_) {
      // ignore
    } finally {
      calloc.free(statement);
    }
  }

  /// Decrit les parametres d'entree et renvoie le buffer XSQLDA (ou `null`).
  Pointer<Uint8>? _describeBind(Pointer<IntPtr> statement) {
    final count = _describeCount(
        (da) => _bindings.iscDsqlDescribeBind(_status, statement, FbConst.sqlDialectV6, da));
    if (count <= 0) return null;
    final buffer = calloc<Uint8>(xsqldaBufferSize(count));
    _initDa(buffer.cast<XSqlDa>(), count);
    _resetStatus();
    final rc = _bindings.iscDsqlDescribeBind(
        _status, statement, FbConst.sqlDialectV6, buffer);
    _checkOrThrow(rc, 'Description des parametres');
    return buffer;
  }

  /// Decrit les colonnes de sortie et alloue les buffers de donnees.
  Pointer<Uint8>? _describeOutput(Pointer<IntPtr> statement) {
    final count = _describeCount(
        (da) => _bindings.iscDsqlDescribe(_status, statement, FbConst.sqlDialectV6, da));
    if (count <= 0) return null;
    final buffer = calloc<Uint8>(xsqldaBufferSize(count));
    _initDa(buffer.cast<XSqlDa>(), count);
    _resetStatus();
    final rc = _bindings.iscDsqlDescribe(
        _status, statement, FbConst.sqlDialectV6, buffer);
    _checkOrThrow(rc, 'Description du resultat');

    for (var i = 0; i < count; i++) {
      final variable = _varAt(buffer, i);
      final length = variable.ref.sqllen <= 0 ? 8 : variable.ref.sqllen;
      final data = calloc<Uint8>(length);
      variable.ref.sqldata = data.cast<Int8>();
      final indicator = calloc<Int16>();
      indicator.value = 0;
      variable.ref.sqlind = indicator;
    }
    return buffer;
  }

  int _describeCount(int Function(Pointer<Uint8> da) describe) {
    final header = calloc<Uint8>(xsqldaHeaderSize());
    try {
      _initDa(header.cast<XSqlDa>(), 0);
      _resetStatus();
      describe(header);
      return header.cast<XSqlDa>().ref.sqld;
    } finally {
      calloc.free(header);
    }
  }

  void _initDa(Pointer<XSqlDa> da, int sqln) {
    da.ref.version = FbConst.sqldaVersion1;
    da.ref.sqln = sqln;
    da.ref.sqld = 0;
  }

  Pointer<XSqlVar> _varAt(Pointer<Uint8> da, int index) {
    final offset = xsqldaHeaderSize() + index * xsqlvarSize();
    return (da + offset).cast<XSqlVar>();
  }

  // -------------------------------------------------------------------------
  // Parametres
  // -------------------------------------------------------------------------

  void _bindParameters(
      Pointer<Uint8>? inputDa, List<Object?> params, List<Pointer<NativeType>> keepAlive) {
    if (inputDa == null) return;
    final count = inputDa.cast<XSqlDa>().ref.sqld;
    for (var i = 0; i < count; i++) {
      final variable = _varAt(inputDa, i);
      _setParam(variable, i < params.length ? params[i] : null, keepAlive);
    }
  }

  void _setParam(
      Pointer<XSqlVar> variable, Object? value, List<Pointer<NativeType>> keepAlive) {
    final ref = variable.ref;
    final indicator = calloc<Int16>();
    keepAlive.add(indicator);
    ref.sqlind = indicator;

    if (value == null) {
      indicator.value = -1;
      final empty = calloc<Uint8>(ref.sqllen <= 0 ? 8 : ref.sqllen);
      keepAlive.add(empty);
      ref.sqldata = empty.cast<Int8>();
      return;
    }
    indicator.value = 0;

    final type = ref.sqltype & ~1;
    switch (type) {
      case FbSqlType.varying:
        var bytes = _encode(value.toString());
        final maxLength = ref.sqllen > 2 ? ref.sqllen - 2 : 1;
        if (bytes.length > maxLength) bytes = bytes.sublist(0, maxLength);
        final buffer = calloc<Uint8>(ref.sqllen);
        keepAlive.add(buffer);
        buffer.cast<Uint16>().value = bytes.length;
        buffer.asTypedList(ref.sqllen).setRange(2, 2 + bytes.length, bytes);
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.text:
        final bytes = _encode(value.toString());
        final length = ref.sqllen <= 0 ? bytes.length : ref.sqllen;
        final buffer = calloc<Uint8>(length);
        keepAlive.add(buffer);
        final view = buffer.asTypedList(length);
        final copy = bytes.length > length ? bytes.sublist(0, length) : bytes;
        view.setAll(0, copy);
        for (var i = copy.length; i < length; i++) {
          view[i] = 0x20; // remplissage CHAR
        }
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.shortType:
        final buffer = calloc<Int16>();
        keepAlive.add(buffer);
        buffer.value = (value as num).toInt();
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.long:
        final buffer = calloc<Int32>();
        keepAlive.add(buffer);
        buffer.value = (value as num).toInt();
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.int64:
        final buffer = calloc<Int64>();
        keepAlive.add(buffer);
        buffer.value = (value as num).toInt();
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.float:
        final buffer = calloc<Float>();
        keepAlive.add(buffer);
        buffer.value = (value as num).toDouble();
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.doubleType:
      case FbSqlType.dFloat:
        final buffer = calloc<Double>();
        keepAlive.add(buffer);
        buffer.value = (value as num).toDouble();
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.timestamp:
        final buffer = calloc<IscTimestamp>();
        keepAlive.add(buffer);
        final date = value is DateTime ? value : DateTime.now();
        buffer.ref.timestampDate = _dateToMjd(date);
        buffer.ref.timestampTime = _timeToTicks(date);
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.typeDate:
        final buffer = calloc<Int32>();
        keepAlive.add(buffer);
        buffer.value = _dateToMjd(value is DateTime ? value : DateTime.now());
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.typeTime:
        final buffer = calloc<Uint32>();
        keepAlive.add(buffer);
        buffer.value = _timeToTicks(value is DateTime ? value : DateTime.now());
        ref.sqldata = buffer.cast<Int8>();
        break;
      case FbSqlType.blob:
        final bytes = value is Uint8List ? value : _encode(value.toString());
        final buffer = calloc<Uint8>(bytes.isEmpty ? 1 : bytes.length);
        keepAlive.add(buffer);
        buffer.asTypedList(bytes.length).setAll(0, bytes);
        ref.sqldata = buffer.cast<Int8>();
        ref.sqllen = bytes.length;
        break;
      default:
        final bytes = _encode(value.toString());
        final buffer = calloc<Uint8>(bytes.length);
        keepAlive.add(buffer);
        buffer.asTypedList(bytes.length).setAll(0, bytes);
        ref.sqldata = buffer.cast<Int8>();
        ref.sqllen = bytes.length;
        break;
    }
  }

  // -------------------------------------------------------------------------
  // Lecture des resultats
  // -------------------------------------------------------------------------

  List<FbRow> _fetchAll(
      Pointer<IntPtr> tr, Pointer<IntPtr> statement, Pointer<Uint8> outputDa) {
    final rows = <FbRow>[];
    while (true) {
      _resetStatus();
      final rc =
          _bindings.iscDsqlFetch(_status, statement, FbConst.sqlDialectV6, outputDa);
      if (rc != 0) {
        if (rc == FbConst.noMore || _status[1] == FbConst.noMore) break;
        _checkOrThrow(rc, 'Lecture des resultats');
        break;
      }
      rows.add(_readRow(tr, outputDa));
    }
    return rows;
  }

  FbRow _readRow(Pointer<IntPtr> tr, Pointer<Uint8> outputDa) {
    final row = <String, dynamic>{};
    final count = outputDa.cast<XSqlDa>().ref.sqld;
    for (var i = 0; i < count; i++) {
      final variable = _varAt(outputDa, i);
      row[_columnName(variable)] = _readVariable(tr, variable);
    }
    return row;
  }

  String _columnName(Pointer<XSqlVar> variable) {
    // Firebird renseigne `aliasname` lorsqu'un alias (`AS ...`) est present
    // dans le SELECT ; `sqlname` porte le nom reel de la colonne et reste
    // vide pour les colonnes calculees. On privilegie donc l'alias, avec
    // repli sur le nom de colonne.
    final ref = variable.ref;
    if (ref.aliasnameLength > 0) {
      return _readName(ref.aliasname, ref.aliasnameLength);
    }
    if (ref.sqlnameLength > 0) {
      return _readName(ref.sqlname, ref.sqlnameLength);
    }
    return '';
  }

  String _readName(Array<Int8> name, int length) {
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.writeCharCode(name[i] & 0xFF);
    }
    return buffer.toString();
  }

  dynamic _readVariable(Pointer<IntPtr> tr, Pointer<XSqlVar> variable) {
    final ref = variable.ref;
    final indicator = ref.sqlind;
    if (indicator != nullptr && indicator.value != 0) return null;
    final data = ref.sqldata;
    if (data == nullptr) return null;

    switch (ref.sqltype & ~1) {
      case FbSqlType.text:
        final bytes = data.cast<Uint8>().asTypedList(ref.sqllen);
        return _decode(_trimRight(bytes));
      case FbSqlType.varying:
        final length = data.cast<Uint16>().value;
        final bytes = (data + 2).cast<Uint8>().asTypedList(length);
        return _decode(bytes);
      case FbSqlType.shortType:
        return _applyScale(data.cast<Int16>().value, ref.sqlscale);
      case FbSqlType.long:
        return _applyScale(data.cast<Int32>().value, ref.sqlscale);
      case FbSqlType.int64:
        return _applyScale(data.cast<Int64>().value, ref.sqlscale);
      case FbSqlType.float:
        return data.cast<Float>().value;
      case FbSqlType.doubleType:
      case FbSqlType.dFloat:
        return data.cast<Double>().value;
      case FbSqlType.timestamp:
        final ts = data.cast<IscTimestamp>().ref;
        return _mjdToDateTime(ts.timestampDate)
            .add(Duration(milliseconds: ts.timestampTime ~/ 10));
      case FbSqlType.typeDate:
        return _mjdToDateTime(data.cast<Int32>().value);
      case FbSqlType.typeTime:
        return Duration(milliseconds: data.cast<Uint32>().value ~/ 10);
      case FbSqlType.blob:
        return _readBlob(tr, data.cast<IscQuad>());
      default:
        return null;
    }
  }

  String _readBlob(Pointer<IntPtr> tr, Pointer<IscQuad> blobId) {
    final blobHandle = calloc<IntPtr>();
    const int bufferSize = 8192;
    final buffer = calloc<Uint8>(bufferSize);
    final actual = calloc<Uint16>();
    try {
      _resetStatus();
      var rc = _bindings.iscOpenBlob2(
          _status, _db, tr, blobHandle, blobId, 0, nullptr);
      _checkOrThrow(rc, 'Ouverture du blob');

      final bytes = <int>[];
      while (true) {
        _resetStatus();
        actual.value = 0;
        rc = _bindings.iscGetSegment(_status, blobHandle, actual, bufferSize, buffer);
        final read = actual.value;
        if (read > 0) {
          bytes.addAll(buffer.asTypedList(read));
        }
        if (rc != 0) {
          if (_status[1] == FbConst.segstrEof || _status[1] == FbConst.segment) {
            break; // fin normale du blob
          }
          _checkOrThrow(rc, 'Lecture du blob');
          break;
        }
      }
      return _decode(bytes);
    } finally {
      try {
        _resetStatus();
        _bindings.iscCloseBlob(_status, blobHandle);
      } catch (_) {
        // ignore
      }
      calloc.free(actual);
      calloc.free(buffer);
      calloc.free(blobHandle);
    }
  }

  void _freeOutputBuffers(Pointer<Uint8> outputDa) {
    final count = outputDa.cast<XSqlDa>().ref.sqld;
    for (var i = 0; i < count; i++) {
      final variable = _varAt(outputDa, i);
      final data = variable.ref.sqldata;
      final indicator = variable.ref.sqlind;
      if (data != nullptr) calloc.free(data);
      if (indicator != nullptr) calloc.free(indicator);
      variable.ref.sqldata = nullptr;
      variable.ref.sqlind = nullptr;
    }
  }

  // -------------------------------------------------------------------------
  // Conversions
  // -------------------------------------------------------------------------

  num _applyScale(int value, int scale) {
    if (scale == 0) return value;
    return value / math.pow(10, -scale);
  }

  DateTime _mjdToDateTime(int days) =>
      DateTime(1858, 11, 17).add(Duration(days: days));

  int _dateToMjd(DateTime date) {
    final epoch = DateTime(1858, 11, 17);
    return DateTime(date.year, date.month, date.day).difference(epoch).inDays;
  }

  int _timeToTicks(DateTime date) =>
      (date.hour * 3600 + date.minute * 60 + date.second) * 10000 +
      date.millisecond * 10;

  Uint8List _trimRight(Uint8List bytes) {
    var end = bytes.length;
    while (end > 0 && bytes[end - 1] == 0x20) {
      end--;
    }
    return Uint8List.sublistView(bytes, 0, end);
  }

  List<int> _encode(String value) {
    switch (_charset.toUpperCase()) {
      case 'UTF8':
      case 'UTF-8':
        return utf8.encode(value);
      case 'WIN1256':
      case 'CP1256':
        return Win1256.encode(value);
      default:
        return latin1.encode(value);
    }
  }

  String _decode(List<int> bytes) {
    switch (_charset.toUpperCase()) {
      case 'UTF8':
      case 'UTF-8':
        return utf8.decode(bytes, allowMalformed: true);
      case 'WIN1256':
      case 'CP1256':
        return Win1256.decode(bytes);
      default:
        return latin1.decode(bytes, allowInvalid: true);
    }
  }

  // -------------------------------------------------------------------------
  // Status / erreurs
  // -------------------------------------------------------------------------

  void _ensureAttached() {
    if (!_attached) {
      throw StateError('Connexion Firebird non ouverte.');
    }
  }

  void _resetStatus() {
    for (var i = 0; i < FbConst.statusLength; i++) {
      _status[i] = 0;
    }
  }

  void _checkOrThrow(int rc, String context) {
    // `rc` est le code GDS renvoye par l'appel natif : 0 = succes.
    // Attention : sur un appel reussi Firebird laisse malgre tout
    // `_status[0] = isc_arg_gds` (1) avec `_status[1] = 0` ; tester
    // `_status[0]` produirait donc une fausse erreur a chaque appel.
    if (rc != 0) {
      throw FirebirdException(
        '$context : ${interpretStatus(_bindings, _status)}',
        sqlCode: _bindings.iscSqlcode(_status),
        gdsCodes: List<int>.generate(6, (index) => _status[index]),
      );
    }
  }
}
