// YER TUTUCU. `flutterfire configure` komutu bu dosyanın üzerine gerçek
// Firebase ayarlarını yazacak (bkz. docs/FIREBASE_KURULUM.md).
// O zamana kadar uygulama sahte veriyle çalışır (USE_FIREBASE=false).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
        'Firebase henüz yapılandırılmadı. "flutterfire configure" çalıştır.',
      );
}
