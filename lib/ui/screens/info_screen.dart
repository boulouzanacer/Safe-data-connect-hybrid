import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/common.dart';

/// Ecran "A propos".
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  static const String route = '/info';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('A propos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.infoLight,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.storage_rounded,
                      size: 48, color: AppColors.primaryDark),
                ),
                const SizedBox(height: 16),
                const Text(
                  AppConstants.appName,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionCard(
            title: 'Description',
            child: const Text(
              'Safe Data Connect permet de consulter en temps reel les '
              'donnees de votre ERP Firebird (clients, fournisseurs, produits, '
              'ventes, achats, commandes et charges) directement depuis votre '
              'appareil, via une connexion securisee au serveur.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Technique',
            child: Column(
              children: const [
                InfoRow(label: 'Moteur', value: 'Firebird 2.5'),
                InfoRow(label: 'Acces', value: 'Client natif (FFI)'),
                InfoRow(label: 'Encodage', value: 'WIN1256 (arabe)'),
                InfoRow(label: 'Mode', value: 'Lecture seule'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
