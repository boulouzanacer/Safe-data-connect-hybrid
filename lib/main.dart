import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'services/storage_service.dart';
import 'state/app_state.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Les polices Inter / Poppins sont embarquees dans `assets/google_fonts/` :
  // on interdit tout telechargement a l'execution (l'appareil cible fonctionne
  // sur un reseau local sans acces Internet).
  GoogleFonts.config.allowRuntimeFetching = false;
  final storage = await StorageService.create();
  final appState = AppState(storage);
  await appState.init();
  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const SafeDataConnectApp(),
    ),
  );
}
