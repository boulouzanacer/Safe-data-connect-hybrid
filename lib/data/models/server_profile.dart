import '../../core/constants/app_constants.dart';

/// Mode de connexion d'un profil serveur.
///
/// - [ip] : connexion directe au serveur Firebird via son adresse IP.
/// - [safeEvent] : connexion au service Safe Event (identifiant / mot de passe).
enum ConnectionType { ip, safeEvent }

/// Profil de connexion a un serveur Firebird (equivalent de la table PROFILES).
class ServerProfile {
  const ServerProfile({
    required this.id,
    required this.name,
    required this.host,
    required this.databasePath,
    required this.user,
    required this.password,
    this.charset = AppConstants.defaultCharset,
    this.port = AppConstants.defaultPort,
    this.lastConnection,
    this.connectionType = ConnectionType.ip,
  });

  final String id;
  final String name;
  final String host;
  final String databasePath;
  final String user;
  final String password;
  final String charset;
  final int port;
  final DateTime? lastConnection;
  final ConnectionType connectionType;

  factory ServerProfile.defaultProfile({String id = 'default'}) => ServerProfile(
        id: id,
        name: 'Profil par defaut',
        host: AppConstants.defaultHost,
        databasePath: AppConstants.defaultDatabasePath,
        user: AppConstants.defaultUser,
        password: AppConstants.defaultPassword,
        charset: AppConstants.defaultCharset,
        port: AppConstants.defaultPort,
      );

  ServerProfile copyWith({
    String? id,
    String? name,
    String? host,
    String? databasePath,
    String? user,
    String? password,
    String? charset,
    int? port,
    DateTime? lastConnection,
    ConnectionType? connectionType,
  }) =>
      ServerProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        host: host ?? this.host,
        databasePath: databasePath ?? this.databasePath,
        user: user ?? this.user,
        password: password ?? this.password,
        charset: charset ?? this.charset,
        port: port ?? this.port,
        lastConnection: lastConnection ?? this.lastConnection,
        connectionType: connectionType ?? this.connectionType,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'host': host,
        'databasePath': databasePath,
        'user': user,
        'password': password,
        'charset': charset,
        'port': port,
        'lastConnection': lastConnection?.toIso8601String(),
        'connectionType': connectionType.name,
      };

  factory ServerProfile.fromJson(Map<String, dynamic> json) => ServerProfile(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        host: json['host'] as String? ?? AppConstants.defaultHost,
        databasePath:
            json['databasePath'] as String? ?? AppConstants.defaultDatabasePath,
        user: json['user'] as String? ?? AppConstants.defaultUser,
        password: json['password'] as String? ?? AppConstants.defaultPassword,
        charset: json['charset'] as String? ?? AppConstants.defaultCharset,
        port: (json['port'] as num?)?.toInt() ?? AppConstants.defaultPort,
        lastConnection: json['lastConnection'] == null
            ? null
            : DateTime.tryParse(json['lastConnection'] as String),
        connectionType: ConnectionType.values.firstWhere(
          (type) => type.name == json['connectionType'],
          orElse: () => ConnectionType.ip,
        ),
      );

  /// Chaine de connexion affichable (sans le mot de passe).
  String get displayTarget => connectionType == ConnectionType.safeEvent
      ? 'Safe Event'
      : '$host:$databasePath';
}
