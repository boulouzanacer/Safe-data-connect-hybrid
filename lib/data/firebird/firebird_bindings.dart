// Couche bas niveau (classements FFI) vers le client natif Firebird
// (libfbclient.so). Les valeurs de constantes et l'ordre des champs des
// structures sont copies a l'identique depuis `ibase.h` de Firebird 2.5.
//
// NE PAS modifier ces valeurs sans re-verifier dans le header Firebird.

import 'dart:ffi';
import 'package:ffi/ffi.dart';

// ---------------------------------------------------------------------------
// Constantes : DPB (Database Parameter Block)
// ---------------------------------------------------------------------------
abstract final class FbDpb {
  static const int version1 = 1; // isc_dpb_version1
  static const int userName = 28; // isc_dpb_user_name
  static const int password = 29; // isc_dpb_password
  static const int passwordEnc = 30; // isc_dpb_password_enc
  static const int lcCtype = 48; // isc_dpb_lc_ctype
  static const int sqlRoleName = 60; // isc_dpb_sql_role_name
  static const int sqlDialect = 63; // isc_dpb_sql_dialect
  static const int setDbCharset = 68; // isc_dpb_set_db_charset
  static const int addressPath = 70; // isc_dpb_address_path
}

// ---------------------------------------------------------------------------
// Constantes : TPB (Transaction Parameter Block)
// ---------------------------------------------------------------------------
abstract final class FbTpb {
  static const int version3 = 3; // isc_tpb_version3
  static const int consistency = 1; // isc_tpb_consistency
  static const int concurrency = 2; // isc_tpb_concurrency
  static const int wait = 6; // isc_tpb_wait
  static const int nowait = 7; // isc_tpb_nowait
  static const int read = 8; // isc_tpb_read
  static const int write = 9; // isc_tpb_write
  static const int lockRead = 10; // isc_tpb_lock_read
  static const int lockWrite = 11; // isc_tpb_lock_write
  static const int readCommitted = 15; // isc_tpb_read_committed
  static const int autocommit = 16; // isc_tpb_autocommit
  static const int recVersion = 17; // isc_tpb_rec_version
  static const int noRecVersion = 18; // isc_tpb_no_rec_version
}

// ---------------------------------------------------------------------------
// Constantes : types XSQLDA (sqltype)
// ---------------------------------------------------------------------------
abstract final class FbSqlType {
  static const int text = 452; // SQL_TEXT
  static const int varying = 448; // SQL_VARYING
  static const int shortType = 500; // SQL_SHORT
  static const int long = 496; // SQL_LONG
  static const int float = 482; // SQL_FLOAT
  static const int doubleType = 480; // SQL_DOUBLE
  static const int dFloat = 530; // SQL_D_FLOAT
  static const int timestamp = 510; // SQL_TIMESTAMP
  static const int blob = 520; // SQL_BLOB
  static const int array = 540; // SQL_ARRAY
  static const int quad = 550; // SQL_QUAD
  static const int typeTime = 560; // SQL_TYPE_TIME
  static const int typeDate = 570; // SQL_TYPE_DATE
  static const int int64 = 580; // SQL_INT64
  static const int nullType = 32766; // SQL_NULL
}

// ---------------------------------------------------------------------------
// Constantes diverses
// ---------------------------------------------------------------------------
abstract final class FbConst {
  static const int sqlDialectV6 = 3; // SQL_DIALECT_V6
  static const int sqldaVersion1 = 1; // SQLDA_VERSION1
  static const int dsqlClose = 1; // DSQL_close
  static const int dsqlDrop = 2; // DSQL_drop
  static const int dsqlUnprepare = 4; // DSQL_unprepare

  // Status vector
  static const int statusLength = 20; // ISC_STATUS_LENGTH
  static const int argEnd = 0; // isc_arg_end
  static const int argGds = 1; // isc_arg_gds
  static const int argString = 2; // isc_arg_string
  static const int noMore = 100; // isc_no_more (fin de curseur)

  // Encodage des blobs
  static const int blobText = 1; // isc_blob_text
  static const int segstrEof = 335544367; // isc_segstr_eof (fin de blob)
  static const int segment = 335544366; // isc_segment
}

// ---------------------------------------------------------------------------
// Structures
// ---------------------------------------------------------------------------

/// ISC_QUAD / GDS_QUAD (utilise pour les blobs id et dates "classiques").
final class IscQuad extends Struct {
  @Int32()
  external int gdsQuadHigh;

  @Uint32()
  external int gdsQuadLow;
}

/// ISC_TIMESTAMP (date + heure).
final class IscTimestamp extends Struct {
  @Int32()
  external int timestampDate;

  @Uint32()
  external int timestampTime;
}

/// XSQLVAR : description + pointeur donnees d'une colonne/parametre.
final class XSqlVar extends Struct {
  @Int16()
  external int sqltype;

  @Int16()
  external int sqlscale;

  @Int16()
  external int sqlsubtype;

  @Int16()
  external int sqllen;

  external Pointer<Int8> sqldata;

  external Pointer<Int16> sqlind;

  @Int16()
  external int sqlnameLength;

  @Array(32)
  external Array<Int8> sqlname;

  @Int16()
  external int relnameLength;

  @Array(32)
  external Array<Int8> relname;

  @Int16()
  external int ownnameLength;

  @Array(32)
  external Array<Int8> ownname;

  @Int16()
  external int aliasnameLength;

  @Array(32)
  external Array<Int8> aliasname;
}

/// XSQLDA : en-tete du descripteur ; `sqlvar[1]` sert de premier element
/// (le buffer est sur-alloue en memoire pour N variables).
final class XSqlDa extends Struct {
  @Int16()
  external int version;

  @Array(8)
  external Array<Int8> sqldaid;

  @Int32()
  external int sqldabc;

  @Int16()
  external int sqln;

  @Int16()
  external int sqld;

  @Array(1)
  external Array<XSqlVar> sqlvar;
}

/// Taille (octets) d'un XSQLVAR et d'un XSQLDA complet (N=1).
int xsqlvarSize() => sizeOf<XSqlVar>();
int xsqldaHeaderSize() => sizeOf<XSqlDa>() - sizeOf<XSqlVar>();

/// Taille totale du buffer XSQLDA pour [count] variables.
int xsqldaBufferSize(int count) => xsqldaHeaderSize() + count * xsqlvarSize();

// ---------------------------------------------------------------------------
// Signatures natives (C) et Dart
// ---------------------------------------------------------------------------

// isc_attach_database(status, db_name_length, db_name, db_handle, dpb_len, dpb)
typedef _AttachDatabaseNative = IntPtr Function(
    Pointer<IntPtr>, Int16, Pointer<Utf8>, Pointer<IntPtr>, Int16, Pointer<Uint8>);
typedef AttachDatabaseDart = int Function(
    Pointer<IntPtr>, int, Pointer<Utf8>, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_detach_database(status, db_handle)
typedef _DetachDatabaseNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>);
typedef DetachDatabaseDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>);

// isc_drop_database(status, db_handle)
typedef _DropDatabaseNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>);
typedef DropDatabaseDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>);

// isc_start_transaction(status, tr, db_count, db_handle, tpb_len, tpb)
// (variadique en C ; on expose les parametres fixes + le 1er bloc TPB).
typedef _StartTransactionNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Int32, Pointer<IntPtr>, Int32, Pointer<Uint8>);
typedef StartTransactionDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, int, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_commit_transaction(status, tr)
typedef _CommitTransactionNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>);
typedef CommitTransactionDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>);

// isc_rollback_transaction(status, tr)
typedef _RollbackTransactionNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>);
typedef RollbackTransactionDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>);

// isc_dsql_allocate_statement(status, db_handle, stmt_handle)
typedef _DsqlAllocateStatementNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IntPtr>);
typedef DsqlAllocateStatementDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IntPtr>);

// isc_dsql_prepare(status, tr, stmt, length, statement, dialect, xsqlda)
typedef _DsqlPrepareNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, Uint16, Pointer<Utf8>, Uint16, Pointer<Uint8>);
typedef DsqlPrepareDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, int, Pointer<Utf8>, int, Pointer<Uint8>);

// isc_dsql_describe(status, stmt, dialect, xsqlda)
typedef _DsqlDescribeNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Uint16, Pointer<Uint8>);
typedef DsqlDescribeDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_dsql_describe_bind(status, stmt, dialect, xsqlda)
typedef _DsqlDescribeBindNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Uint16, Pointer<Uint8>);
typedef DsqlDescribeBindDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_dsql_execute(status, tr, stmt, dialect, xsqlda)
typedef _DsqlExecuteNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IntPtr>, Uint16, Pointer<Uint8>);
typedef DsqlExecuteDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_dsql_execute_immediate(status, db_handle, tr, length, stmt, dialect, xsqlda)
typedef _DsqlExecuteImmediateNative = IntPtr Function(Pointer<IntPtr>,
    Pointer<IntPtr>, Pointer<IntPtr>, Uint16, Pointer<Utf8>, Uint16, Pointer<Uint8>);
typedef DsqlExecuteImmediateDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, int, Pointer<Utf8>, int, Pointer<Uint8>);

// isc_dsql_fetch(status, stmt, dialect, xsqlda)
typedef _DsqlFetchNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Uint16, Pointer<Uint8>);
typedef DsqlFetchDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_dsql_free_statement(status, stmt, option)
typedef _DsqlFreeStatementNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Uint16);
typedef DsqlFreeStatementDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>, int);

// isc_dsql_set_cursor_name(status, stmt, cursor_name, type)
typedef _DsqlSetCursorNameNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<Utf8>, Uint16);
typedef DsqlSetCursorNameDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<Utf8>, int);

// isc_dsql_sql_info(status, stmt, items_len, items, buffer_len, buffer)
typedef _DsqlSqlInfoNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Int16, Pointer<Uint8>, Int16, Pointer<Uint8>);
typedef DsqlSqlInfoDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>, int,
    Pointer<Uint8>, int, Pointer<Uint8>);

// isc_open_blob2(status, db, tr, blob, blob_id, bpb_len, bpb)
typedef _OpenBlob2Native = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IscQuad>, Int16, Pointer<Uint8>);
typedef OpenBlob2Dart = int Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IscQuad>, int, Pointer<Uint8>);

// isc_create_blob2(status, db, tr, blob, blob_id, bpb_len, bpb)
typedef _CreateBlob2Native = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IscQuad>, Int16, Pointer<Uint8>);
typedef CreateBlob2Dart = int Function(Pointer<IntPtr>, Pointer<IntPtr>,
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<IscQuad>, int, Pointer<Uint8>);

// isc_get_segment(status, blob, actual_len, buffer_len, buffer)
typedef _GetSegmentNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<Uint16>, Uint16, Pointer<Uint8>);
typedef GetSegmentDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Pointer<Uint16>, int, Pointer<Uint8>);

// isc_put_segment(status, blob, buffer_len, buffer)
typedef _PutSegmentNative = IntPtr Function(
    Pointer<IntPtr>, Pointer<IntPtr>, Uint16, Pointer<Uint8>);
typedef PutSegmentDart = int Function(
    Pointer<IntPtr>, Pointer<IntPtr>, int, Pointer<Uint8>);

// isc_close_blob(status, blob)
typedef _CloseBlobNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>);
typedef CloseBlobDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>);

// isc_cancel_blob(status, blob)
typedef _CancelBlobNative = IntPtr Function(Pointer<IntPtr>, Pointer<IntPtr>);
typedef CancelBlobDart = int Function(Pointer<IntPtr>, Pointer<IntPtr>);

// fb_interpret(buffer, size, const status**)
typedef _FbInterpretNative = Int32 Function(
    Pointer<Uint8>, Uint32, Pointer<Pointer<IntPtr>>);
typedef FbInterpretDart = int Function(Pointer<Uint8>, int, Pointer<Pointer<IntPtr>>);

// isc_sqlcode(status)
typedef _IscSqlcodeNative = Int32 Function(Pointer<IntPtr>);
typedef IscSqlcodeDart = int Function(Pointer<IntPtr>);

/// Ensemble des fonctions natives resolues depuis libfbclient.
final class FirebirdBindings {
  final DynamicLibrary _lib;

  FirebirdBindings(this._lib);

  late final AttachDatabaseDart iscAttachDatabase = _lib
      .lookupFunction<_AttachDatabaseNative, AttachDatabaseDart>(
          'isc_attach_database');

  late final DetachDatabaseDart iscDetachDatabase = _lib
      .lookupFunction<_DetachDatabaseNative, DetachDatabaseDart>(
          'isc_detach_database');

  late final DropDatabaseDart iscDropDatabase = _lib
      .lookupFunction<_DropDatabaseNative, DropDatabaseDart>('isc_drop_database');

  late final StartTransactionDart iscStartTransaction = _lib
      .lookupFunction<_StartTransactionNative, StartTransactionDart>(
          'isc_start_transaction');

  late final CommitTransactionDart iscCommitTransaction = _lib
      .lookupFunction<_CommitTransactionNative, CommitTransactionDart>(
          'isc_commit_transaction');

  late final RollbackTransactionDart iscRollbackTransaction = _lib
      .lookupFunction<_RollbackTransactionNative, RollbackTransactionDart>(
          'isc_rollback_transaction');

  late final DsqlAllocateStatementDart iscDsqlAllocateStatement = _lib
      .lookupFunction<_DsqlAllocateStatementNative, DsqlAllocateStatementDart>(
          'isc_dsql_allocate_statement');

  late final DsqlPrepareDart iscDsqlPrepare = _lib
      .lookupFunction<_DsqlPrepareNative, DsqlPrepareDart>('isc_dsql_prepare');

  late final DsqlDescribeDart iscDsqlDescribe = _lib
      .lookupFunction<_DsqlDescribeNative, DsqlDescribeDart>('isc_dsql_describe');

  late final DsqlDescribeBindDart iscDsqlDescribeBind = _lib
      .lookupFunction<_DsqlDescribeBindNative, DsqlDescribeBindDart>(
          'isc_dsql_describe_bind');

  late final DsqlExecuteDart iscDsqlExecute = _lib
      .lookupFunction<_DsqlExecuteNative, DsqlExecuteDart>('isc_dsql_execute');

  late final DsqlExecuteImmediateDart iscDsqlExecuteImmediate = _lib
      .lookupFunction<_DsqlExecuteImmediateNative, DsqlExecuteImmediateDart>(
          'isc_dsql_execute_immediate');

  late final DsqlFetchDart iscDsqlFetch = _lib
      .lookupFunction<_DsqlFetchNative, DsqlFetchDart>('isc_dsql_fetch');

  late final DsqlFreeStatementDart iscDsqlFreeStatement = _lib
      .lookupFunction<_DsqlFreeStatementNative, DsqlFreeStatementDart>(
          'isc_dsql_free_statement');

  late final DsqlSetCursorNameDart iscDsqlSetCursorName = _lib
      .lookupFunction<_DsqlSetCursorNameNative, DsqlSetCursorNameDart>(
          'isc_dsql_set_cursor_name');

  late final DsqlSqlInfoDart iscDsqlSqlInfo = _lib
      .lookupFunction<_DsqlSqlInfoNative, DsqlSqlInfoDart>('isc_dsql_sql_info');

  late final OpenBlob2Dart iscOpenBlob2 =
      _lib.lookupFunction<_OpenBlob2Native, OpenBlob2Dart>('isc_open_blob2');

  late final CreateBlob2Dart iscCreateBlob2 = _lib
      .lookupFunction<_CreateBlob2Native, CreateBlob2Dart>('isc_create_blob2');

  late final GetSegmentDart iscGetSegment =
      _lib.lookupFunction<_GetSegmentNative, GetSegmentDart>('isc_get_segment');

  late final PutSegmentDart iscPutSegment =
      _lib.lookupFunction<_PutSegmentNative, PutSegmentDart>('isc_put_segment');

  late final CloseBlobDart iscCloseBlob =
      _lib.lookupFunction<_CloseBlobNative, CloseBlobDart>('isc_close_blob');

  late final CancelBlobDart iscCancelBlob =
      _lib.lookupFunction<_CancelBlobNative, CancelBlobDart>('isc_cancel_blob');

  late final FbInterpretDart fbInterpret =
      _lib.lookupFunction<_FbInterpretNative, FbInterpretDart>('fb_interpret');

  late final IscSqlcodeDart iscSqlcode =
      _lib.lookupFunction<_IscSqlcodeNative, IscSqlcodeDart>('isc_sqlcode');
}
