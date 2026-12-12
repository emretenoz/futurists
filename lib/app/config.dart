/// Derleme zamanı ayarları.
///
/// Firebase'i kullanmak için:
///   flutter run --dart-define=USE_FIREBASE=true
/// Bu bayrak olmadan uygulama sahte (mock) veriyle çalışır; Firebase
/// kurulmadan da geliştirmeye devam edebilirsin.
const bool kUseFirebase = bool.fromEnvironment('USE_FIREBASE');
