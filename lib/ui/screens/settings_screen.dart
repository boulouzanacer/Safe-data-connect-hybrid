import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'profiles_screen.dart';

/// Parametres : profil actif, societe, revendeur.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String route = '/settings';

  Future<void> _editCompany(BuildContext context) async {
    final state = context.read<AppState>();
    final name = TextEditingController(text: state.companyName);
    final activity = TextEditingController(text: state.activityName);
    final address = TextEditingController(text: state.companyAddress);
    final phone = TextEditingController(text: state.companyPhone);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Informations societe'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nom societe'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: activity,
                decoration: const InputDecoration(labelText: 'Activite'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: address,
                decoration: const InputDecoration(labelText: 'Adresse'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: 'Telephone'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await state.updateCompany(
        name: name.text.trim(),
        activity: activity.text.trim(),
        address: address.text.trim(),
        phone: phone.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profile = state.activeProfile;
    return Scaffold(
      appBar: AppBar(title: const Text('Parametres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Connexion serveur',
            child: Column(
              children: [
                InfoRow(label: 'Profil', value: profile?.name ?? '—'),
                InfoRow(label: 'Serveur', value: profile?.host ?? '—'),
                InfoRow(label: 'Base', value: profile?.databasePath ?? '—'),
                InfoRow(label: 'Utilisateur', value: profile?.user ?? '—'),
                InfoRow(
                  label: 'Encodage',
                  value: '${profile?.charset ?? '—'} • ${profile?.port ?? '—'}',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(ProfilesScreen.route),
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('Gerer les profils'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Societe (en-tete des documents)',
            child: Column(
              children: [
                InfoRow(
                  label: 'Nom',
                  value: state.companyName.isEmpty
                      ? '—'
                      : state.companyName,
                ),
                InfoRow(
                  label: 'Activite',
                  value: state.activityName.isEmpty
                      ? '—'
                      : state.activityName,
                ),
                InfoRow(
                  label: 'Adresse',
                  value: state.companyAddress.isEmpty
                      ? '—'
                      : state.companyAddress,
                ),
                InfoRow(
                  label: 'Telephone',
                  value: state.companyPhone.isEmpty
                      ? '—'
                      : state.companyPhone,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _editCompany(context),
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Modifier'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Revendeur',
            child: Column(
              children: [
                InfoRow(label: 'Revendeur', value: state.reseller ?? '—'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
