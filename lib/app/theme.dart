import 'package:material_ui/material_ui.dart';

/// Uygulamanın renkleri. Fikir: forma kumaşı gibi siyah zemin,
/// tebeşir beyazı yazı ve büyük alanları sahiplenen tek bir FUT kırmızısı.
/// Renkleri ekranlarda doğrudan değil, buradan kullan.
abstract final class AppColors {
  static const ink = Color(0xFF0C0C0D); // ana zemin
  static const panel = Color(0xFF17171A); // yükseltilmiş yüzey
  static const panelHigh = Color(0xFF222226);
  static const hairline = Color(0xFF2E2E33); // satır ayırıcı çizgiler
  static const chalk = Color(0xFFF2F0EB); // ana yazı
  static const chalkDim = Color(0xFFA8A5A0); // ikincil yazı (zeminde ~8:1 kontrast)
  static const red = Color(0xFFD9222B); // FUT kırmızısı
  static const redDeep = Color(0xFF8E1219); // kırmızı panel üstündeki ayırıcılar
  static const onRedDim = Color(0xFFFFD9D6); // kırmızı panel üstündeki ikincil yazı
}

/// Archivo değişken fontu: [width] 62 = en sıkışık (forma numarası),
/// 100 = normal. [weight] 100-900.
TextStyle archivo({
  required double size,
  double width = 100,
  double weight = 400,
  Color? color,
  double? height,
  double letterSpacing = 0,
}) {
  return TextStyle(
    fontFamily: 'Archivo',
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: [FontVariation('wdth', width), FontVariation('wght', weight)],
    // Rakamlar eşit genişlikte: skor ve saatler alt alta hizalı durur.
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Forma numarası stili: sıkışık, en kalın, altında kaydırılmış
/// bir "baskı" katmanı (gölge değil; formadaki iki katlı numara baskısı).
TextStyle jerseyNumeral(double size, {Color color = AppColors.chalk, Color under = AppColors.red}) {
  return archivo(size: size, width: 62, weight: 900, color: color, height: 1).copyWith(
    shadows: [Shadow(color: under, offset: Offset(size * 0.035, size * 0.035))],
  );
}

/// Başlıklar için sıkışık, büyük harfli stil.
TextStyle condensedCaps(double size, {Color color = AppColors.chalk, double weight = 800}) =>
    archivo(size: size, width: 70, weight: weight, color: color, letterSpacing: 0.3, height: 1.05);

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.red,
    onPrimary: Colors.white,
    primaryContainer: AppColors.red,
    onPrimaryContainer: Colors.white,
    secondary: AppColors.chalk,
    onSecondary: AppColors.ink,
    surface: AppColors.ink,
    onSurface: AppColors.chalk,
    onSurfaceVariant: AppColors.chalkDim,
    surfaceContainerLowest: AppColors.ink,
    surfaceContainerLow: AppColors.panel,
    surfaceContainer: AppColors.panel,
    surfaceContainerHigh: AppColors.panelHigh,
    surfaceContainerHighest: AppColors.panelHigh,
    outline: AppColors.chalkDim,
    outlineVariant: AppColors.hairline,
    error: Color(0xFFFF6B6B),
    onError: AppColors.ink,
  );

  final text = TextTheme(
    headlineSmall: condensedCaps(26),
    titleLarge: condensedCaps(22),
    titleMedium: archivo(size: 16, weight: 600),
    titleSmall: archivo(size: 14, weight: 600),
    bodyLarge: archivo(size: 16),
    bodyMedium: archivo(size: 14, height: 1.35),
    bodySmall: archivo(size: 12, color: AppColors.chalkDim),
    labelLarge: archivo(size: 14, weight: 600),
    labelMedium: archivo(size: 12, weight: 600, letterSpacing: 0.4),
    labelSmall: archivo(size: 11, weight: 600, letterSpacing: 0.5),
  ).apply(bodyColor: AppColors.chalk, displayColor: AppColors.chalk);

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.ink,
    fontFamily: 'Archivo',
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: condensedCaps(30, weight: 900),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.panel,
      indicatorColor: AppColors.red,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? Colors.white : AppColors.chalkDim,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => archivo(
          size: 12,
          weight: s.contains(WidgetState.selected) ? 700 : 500,
          color: s.contains(WidgetState.selected) ? AppColors.chalk : AppColors.chalkDim,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.hairline, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.chalkDim,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.red : AppColors.panelHigh,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.red : AppColors.hairline,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.panel,
      labelStyle: archivo(size: 13, color: AppColors.chalkDim),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.red, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.chalkDim,
      contentPadding: EdgeInsets.symmetric(horizontal: 20),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.red),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.panelHigh,
      contentTextStyle: archivo(size: 14, color: AppColors.chalk),
      behavior: SnackBarBehavior.floating,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.red,
      selectionColor: Color(0x66D9222B),
      selectionHandleColor: AppColors.red,
    ),
  );
}
