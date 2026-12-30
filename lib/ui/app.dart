import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import 'screens/charges/charges_screen.dart';
import 'screens/clients/clients_screen.dart';
import 'screens/home_screen.dart';
import 'screens/info_screen.dart';
import 'screens/journal/journal_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/products/products_screen.dart';
import 'screens/profiles_screen.dart';
import 'screens/purchases/purchases_screen.dart';
import 'screens/reseller_code_screen.dart';
import 'screens/sales/sales_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/suppliers/suppliers_screen.dart';

/// Racine de l'application.
class SafeDataConnectApp extends StatelessWidget {
  const SafeDataConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Nouvelle installation (aucun revendeur enregistre) : on demande
    // directement le code revendeur. Lancement normal : on affiche l'ecran de
    // demarrage (personnalisation du revendeur) avant la liste des profils.
    final hasReseller = context.watch<AppState>().hasReseller;

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      initialRoute:
          hasReseller ? SplashScreen.route : ResellerCodeScreen.route,
      routes: <String, WidgetBuilder>{
        SplashScreen.route: (_) => const SplashScreen(),
        ResellerCodeScreen.route: (_) => const ResellerCodeScreen(),
        ProfilesScreen.route: (_) => const ProfilesScreen(),
        HomeScreen.route: (_) => const HomeScreen(),
        SettingsScreen.route: (_) => const SettingsScreen(),
        InfoScreen.route: (_) => const InfoScreen(),
        ClientsScreen.route: (_) => const ClientsScreen(),
        SuppliersScreen.route: (_) => const SuppliersScreen(),
        ProductsScreen.route: (_) => const ProductsScreen(),
        SalesScreen.route: (_) => const SalesScreen(),
        PurchasesScreen.route: (_) => const PurchasesScreen(),
        OrdersScreen.route: (_) => const OrdersScreen(),
        ChargesScreen.route: (_) => const ChargesScreen(),
        JournalScreen.route: (_) => const JournalScreen(),
      },
    );
  }
}
