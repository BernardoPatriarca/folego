// Fôlego — o Lastro do seu corpo. App pessoal, 100% offline.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/db/database.dart';
import 'core/db/demo_data.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'pt_BR';
  await initializeDateFormatting('pt_BR');
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final db = await openFolegoDatabase();
  // Histórico fictício só em build de demonstração (capturas de tela).
  if (demoBuild && !kReleaseMode) await loadDemoData(db, DateTime.now());
  runApp(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const FolegoApp(),
  ));
}
