import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/reseller_branding.dart';
import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import 'profiles_screen.dart';
import 'reseller_code_screen.dart';

/// Ecran de demarrage : personnalisation du revendeur puis redirection selon
/// l'etat de l'app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String route = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 5), _navigate);
  }

  void _navigate() {
    if (!mounted) return;
    final state = context.read<AppState>();
    // Sans code revendeur enregistre, on demande le code au premier lancement ;
    // ensuite on arrive directement sur la liste des profils serveur.
    final next = state.hasReseller
        ? ProfilesScreen.route
        : ResellerCodeScreen.route;
    // On vide la pile : l'ecran de demarrage ne doit pas reapparaitre via le
    // bouton retour.
    Navigator.of(context).pushNamedAndRemoveUntil(next, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Personnalisation selon le code revendeur enregistre (SAFE SOFT par
    // defaut lorsque le code est encore inconnu).
    final branding = ResellerBranding.of(context.watch<AppState>().reseller);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (branding.logoAsset != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.asset(
                      branding.logoAsset!,
                      height: 54,
                      fit: BoxFit.contain,
                    ),
                  )
                else
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(
                      Icons.storage_rounded,
                      size: 56,
                      color: Colors.white,
                    ),
                  ),
                const SizedBox(height: 24),
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                if (branding.lines.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  for (final line in branding.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        line,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 32),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
