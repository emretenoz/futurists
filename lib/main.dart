import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';

Future<void> main() async {
  // Türkçe ay/gün adları ("Aralık", "Cumartesi") için tarih verisini yükle.
  await initializeDateFormatting('tr_TR');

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
      // Geçici koyu tema; asıl tasarım Aşama 2'de.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
      ),
      routerConfig: appRouter,
    );
  }
}
