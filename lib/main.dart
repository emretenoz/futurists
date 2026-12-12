import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/config.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Türkçe ay/gün adları ("Aralık", "Cumartesi") için tarih verisini yükle.
  await initializeDateFormatting('tr_TR');

  if (kUseFirebase) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }

  // ProviderScope: Riverpod sağlayıcılarının yaşadığı kök. Uygulamayı sarmalı.
  runApp(const ProviderScope(child: FutFanApp()));
}

class FutFanApp extends StatelessWidget {
  const FutFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FUT Fan',
      debugShowCheckedModeBanner: false,
      // Tek, koyu tema (bkz. app/theme.dart).
      theme: buildAppTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
    );
  }
}
