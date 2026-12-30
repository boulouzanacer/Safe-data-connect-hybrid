import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import 'splash_screen.dart';

/// Ecran de saisie du code revendeur (premier lancement).
///
/// Le code a 4 chiffres determine automatiquement le revendeur. Il n'y a pas
/// de bouton de validation : des que le code correct est saisi, l'utilisateur
/// passe directement a l'ecran de demarrage (personnalisation du revendeur).
class ResellerCodeScreen extends StatefulWidget {
  const ResellerCodeScreen({super.key});

  static const String route = '/reseller';

  @override
  State<ResellerCodeScreen> createState() => _ResellerCodeScreenState();
}

class _ResellerCodeScreenState extends State<ResellerCodeScreen> {
  final TextEditingController _codeController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  bool _submitting = false;

  /// Verifie le code des sa saisie complete (4 chiffres).
  void _onCodeChanged(String value) {
    if (_error != null) setState(() => _error = null);
    if (value.length == 4) _submit();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    _submitting = true;
    final state = context.read<AppState>();
    final name = await state.configureReseller(_codeController.text);
    _submitting = false;
    if (!mounted) return;
    if (name == null) {
      _codeController.clear();
      setState(() => _error = 'Code revendeur incorrect');
      return;
    }
    setState(() => _error = null);
    // Code correct : on enchaine sur l'ecran de demarrage (personnalisation du
    // revendeur), qui mene ensuite a la liste des profils serveur. On vide la
    // pile pour ne pas pouvoir revenir a la saisie du code.
    Navigator.of(context)
        .pushNamedAndRemoveUntil(SplashScreen.route, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.vpn_key_rounded,
                    size: 64, color: Colors.white),
                const SizedBox(height: 16),
                const Text(
                  'Vérification Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Veuillez saisir le code à 4 chiffres de l\'entreprise',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Code revendeur',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _codeController,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 8,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: '••••',
                            errorText: _error,
                          ),
                          onChanged: _onCodeChanged,
                          onSubmitted: (_) => _submit(),
                        ),
                      ],
                    ),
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
