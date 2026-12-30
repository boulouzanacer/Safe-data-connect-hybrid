import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import 'charges/charges_screen.dart';
import 'clients/clients_screen.dart';
import 'info_screen.dart';
import 'journal/journal_screen.dart';
import 'orders/orders_screen.dart';
import 'products/products_screen.dart';
import 'profiles_screen.dart';
import 'purchases/purchases_screen.dart';
import 'sales/sales_screen.dart';
import 'settings_screen.dart';
import 'suppliers/suppliers_screen.dart';

/// Tableau de bord : en-tete profil + grille des modules.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String route = '/home';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profile = state.activeProfile;

    final modules = <_Module>[
      _Module('Clients', Icons.people_alt_rounded, AppColors.primary,
          ClientsScreen.route),
      _Module('Ventes', Icons.point_of_sale_rounded, AppColors.success,
          SalesScreen.route),
      _Module('Cmdes client', Icons.receipt_long_rounded, AppColors.secondary,
          OrdersScreen.route),
      _Module('Fournisseurs', Icons.local_shipping_rounded, AppColors.accent,
          SuppliersScreen.route),
      _Module('Achats', Icons.shopping_cart_rounded, AppColors.info,
          PurchasesScreen.route),
      _Module('Charges', Icons.account_balance_wallet_rounded,
          AppColors.warning, ChargesScreen.route),
      _Module('Produits', Icons.inventory_2_rounded, AppColors.primaryDark,
          ProductsScreen.route),
      _Module('Journal', Icons.menu_book_rounded,
          const Color(0xFF8B5CF6), JournalScreen.route),
      _Module('Parametres', Icons.settings_rounded, AppColors.textSecondary,
          SettingsScreen.route),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Informations',
            onPressed: () =>
                Navigator.of(context).pushNamed(InfoScreen.route),
            icon: const Icon(Icons.info_outline_rounded),
          ),
          IconButton(
            tooltip: 'Deconnexion',
            onPressed: () => Navigator.of(context).popUntil(
              (route) =>
                  route.isFirst || route.settings.name == ProfilesScreen.route,
            ),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: AppColors.primaryDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person_rounded, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile?.name ?? 'Aucun profil',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      profile?.displayTarget ?? '—',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.dns_rounded),
                title: const Text('Profils serveur'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(ProfilesScreen.route);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_rounded),
                title: const Text('Parametres'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(SettingsScreen.route);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('A propos'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(InfoScreen.route);
                },
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.infoLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.dns_rounded,
                        color: AppColors.primaryDark),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile?.name ?? 'Aucun profil',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile?.displayTarget ?? 'Configurez un serveur',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Modules',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: modules.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              final module = modules[index];
              return _ModuleCard(module: module);
            },
          ),
        ],
      ),
    );
  }
}

class _Module {
  const _Module(this.label, this.icon, this.color, this.route);

  final String label;
  final IconData icon;
  final Color color;
  final String route;
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module});

  final _Module module;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).pushNamed(module.route),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: module.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(module.icon, color: module.color, size: 26),
              ),
              const Spacer(),
              Text(
                module.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
