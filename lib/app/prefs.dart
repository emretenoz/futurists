import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Telefonda saklanan küçük tercihler (bildirim ayarları, seçili oyun).
/// main() içinde SharedPreferences yüklenip buraya verilir (override).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('main() içinde override edilmeli'),
);
