import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/server_profile.dart';
import '../../data/repositories/repositories.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

/// Gestion des profils de connexion serveur.
class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  static const String route = '/profiles';

  Future<void> _openEditor(
    BuildContext context, {
    ServerProfile? profile,
  }) async {
    final state = context.read<AppState>();
    final result = await showModalBottomSheet<ServerProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProfileEditor(profile: profile),
    );
    if (result != null) {
      await state.saveProfile(result);
    }
  }

  Future<void> _delete(BuildContext context, ServerProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le profil'),
        content: Text('Supprimer "${profile.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AppState>().deleteProfile(profile.id);
    }
  }

  /// Etablit une connexion reelle au serveur puis ouvre le menu.
  ///
  /// Pour un profil Safe Event, l'abonnement est d'abord resolu (identifiant /
  /// mot de passe -> IP + chemin). La connexion Firebird est ensuite testee :
  /// le menu n'est ouvert et la date de derniere visite n'est mise a jour
  /// qu'en cas de succes.
  Future<void> _open(BuildContext context, ServerProfile profile) async {
    final state = context.read<AppState>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ConnectingDialog(
        message: profile.connectionType == ConnectionType.safeEvent
            ? 'Liaison avec le serveur Safe Event...'
            : 'Connexion au serveur...',
      ),
    );

    try {
      // Ouvre reellement une connexion (resolution Safe Event incluse).
      await FirebirdExecutor.probe(profile);
    } catch (e) {
      navigator.pop();
      _showError(messenger, e);
      return;
    }

    navigator.pop();
    await state.setActiveProfile(profile);
    await state.markProfileConnected(profile.id);
    if (context.mounted) {
      navigator.pushNamed(HomeScreen.route);
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Connexion réussie à « ${profile.name} ».'),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Affiche un message d'erreur clair et lisible a l'utilisateur.
  void _showError(ScaffoldMessengerState messenger, Object error) {
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(ErrorMessages.describe(error))),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profiles = state.profiles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profils serveur'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau'),
      ),
      body: profiles.isEmpty
          ? const EmptyView(
              message: 'Aucun profil. Ajoutez une connexion serveur.',
              icon: Icons.dns_rounded,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: profiles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final profile = profiles[index];
                final isActive = state.activeProfile?.id == profile.id;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _open(context, profile),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.dns_rounded,
                                color: isActive
                                    ? AppColors.success
                                    : AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  profile.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (isActive)
                                const StatusChip(
                                  label: 'Actif',
                                  color: AppColors.success,
                                ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (profile.connectionType ==
                              ConnectionType.safeEvent)
                            const InfoRow(
                              label: 'Connexion',
                              value: 'Safe Event',
                              icon: Icons.cloud_rounded,
                              valueFontSize: 11.2,
                            )
                          else ...[
                            InfoRow(
                              label: 'IP',
                              value: profile.host,
                              valueFontSize: 11.2,
                            ),
                            InfoRow(
                              label: 'Chemin',
                              value: profile.databasePath,
                              valueFontSize: 11.2,
                            ),
                          ],
                          InfoRow(
                            label: 'Dernière connexion',
                            value:
                                Formatters.dateTime(profile.lastConnection),
                            valueFontSize: 11.2,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _openEditor(context, profile: profile),
                                  icon:
                                      const Icon(Icons.edit_rounded, size: 18),
                                  label: const Text('Modifier'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => _delete(context, profile),
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.error),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// Formulaire de creation / edition d'un profil.
class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({this.profile});

  final ServerProfile? profile;

  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  static const List<String> _charsets = [
    'WIN1256',
    'UTF8',
    'NONE',
    'ISO8859_1',
    'WIN1252',
  ];

  late final TextEditingController _name;
  late final TextEditingController _host;
  late final TextEditingController _path;
  late final TextEditingController _user;
  late final TextEditingController _password;
  late final TextEditingController _port;
  late String _charset;
  late ConnectionType _connectionType;

  bool _testing = false;
  String? _testMessage;
  bool _testOk = false;

  bool get _isSafeEvent => _connectionType == ConnectionType.safeEvent;

  @override
  void initState() {
    super.initState();
    final p = widget.profile ?? ServerProfile.defaultProfile(id: const Uuid().v4());
    _name = TextEditingController(text: p.name);
    _host = TextEditingController(text: p.host);
    _path = TextEditingController(text: p.databasePath);
    _user = TextEditingController(text: p.user);
    _password = TextEditingController(text: p.password);
    _port = TextEditingController(text: p.port.toString());
    _charset = _charsets.contains(p.charset) ? p.charset : _charsets.first;
    _connectionType = p.connectionType;
  }

  @override
  void dispose() {
    _name.dispose();
    _host.dispose();
    _path.dispose();
    _user.dispose();
    _password.dispose();
    _port.dispose();
    super.dispose();
  }

  ServerProfile _build() => ServerProfile(
        id: widget.profile?.id ?? const Uuid().v4(),
        name: _name.text.trim().isEmpty ? 'Profil' : _name.text.trim(),
        host: _host.text.trim(),
        databasePath: _path.text.trim(),
        user: _user.text.trim(),
        password: _password.text,
        charset: _charset,
        port: int.tryParse(_port.text.trim()) ?? AppConstants.defaultPort,
        connectionType: _connectionType,
        lastConnection: widget.profile?.lastConnection,
      );

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _testMessage = null;
    });
    try {
      final version = await FirebirdExecutor.probe(_build());
      if (!mounted) return;
      setState(() {
        _testOk = true;
        _testMessage = version.isEmpty
            ? 'Connexion reussie'
            : 'Connexion reussie • $version';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testOk = false;
        _testMessage = ErrorMessages.describe(e);
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.profile == null
                  ? 'Nouveau profil serveur'
                  : 'Modifier le profil',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nom du profil'),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ConnectionType>(
              segments: const [
                ButtonSegment(
                  value: ConnectionType.ip,
                  icon: Icon(Icons.lan_rounded),
                  label: Text('Via IP'),
                ),
                ButtonSegment(
                  value: ConnectionType.safeEvent,
                  icon: Icon(Icons.cloud_rounded),
                  label: Text('Safe Event'),
                ),
              ],
              selected: {_connectionType},
              onSelectionChanged: (selection) {
                setState(() {
                  _connectionType = selection.first;
                  _testMessage = null;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_isSafeEvent) ...[
              TextField(
                controller: _user,
                decoration: const InputDecoration(
                  labelText: 'Utilisateur Safe Event',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mot de passe Safe Event',
                ),
              ),
            ] else ...[
              TextField(
                controller: _host,
                decoration: const InputDecoration(
                  labelText: 'Adresse serveur',
                  hintText: '192.168.1.33',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _path,
                decoration: const InputDecoration(
                  labelText: 'Chemin de la base',
                  hintText: 'D:/P-VENTE/DATA/PME PRO/DISTRIBUTE.FDB',
                ),
              ),
            ],
            if (_testMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_testOk ? AppColors.success : AppColors.error)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _testOk
                          ? Icons.check_circle_rounded
                          : Icons.error_rounded,
                      color: _testOk ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_testMessage!)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _testing ? null : _test,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _testing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering_rounded),
                    label: const Text('Tester'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, _build()),
                    child: const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialogue affiche pendant l'etablissement de la connexion.
class _ConnectingDialog extends StatelessWidget {
  const _ConnectingDialog({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Row(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
