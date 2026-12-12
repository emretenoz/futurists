import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/config.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'features/settings/notifications.dart';
import 'firebase_options.dart';

/// Uygulama ön plandayken gelen bildirimleri SnackBar olarak göstermek için.
/// (Android, ön plandaki uygulama için bildirimi kendisi göstermez.)
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Türkçe ay/gün adları ("Aralık", "Cumartesi") için tarih verisini yükle.
  await initializeDateFormatting('tr_TR');

  // Bildirim tercihleri telefonda saklanıyor; açılışta bir kez yükle.
  final prefs = await SharedPreferences.getInstance();

  if (kUseFirebase) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text([n.title, n.body].whereType<String>().join(' · '))),
      );
    });
  }

  // ProviderScope: Riverpod sağlayıcılarının yaşadığı kök. Uygulamayı sarmalı.
  runApp(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: const FutFanApp(),
  ));
}

class FutFanApp extends StatelessWidget {
  const FutFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FUT Fan',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      // Tek, koyu tema (bkz. app/theme.dart).
      theme: buildAppTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
    );
  }
}
