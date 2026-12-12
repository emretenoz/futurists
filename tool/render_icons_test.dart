// Uygulama ikonu, açılış ekranı ve bildirim ikonu görsellerini KODLA çizer.
// Resmi FUT logosu kullanılmaz: yer tutucu, forma silüeti + forma numarası.
//
// Yeniden üretmek için:
//   flutter test tool/render_icons_test.dart
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
//
// (Flutter'ın test ortamını "çizim aracı" olarak kullanıyoruz; gerçek bir test değil.)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futuristapp/app/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Forma silüeti, 0..1 kutusunda.
Path jerseyPath(Rect r) {
  Offset p(double x, double y) => Offset(r.left + x * r.width, r.top + y * r.height);
  return Path()
    ..moveTo(p(0.37, 0.07).dx, p(0.37, 0.07).dy)
    ..quadraticBezierTo(p(0.5, 0.19).dx, p(0.5, 0.19).dy, p(0.63, 0.07).dx, p(0.63, 0.07).dy)
    ..lineTo(p(0.81, 0.12).dx, p(0.81, 0.12).dy)
    ..lineTo(p(1.0, 0.33).dx, p(1.0, 0.33).dy)
    ..lineTo(p(0.87, 0.46).dx, p(0.87, 0.46).dy)
    ..lineTo(p(0.80, 0.39).dx, p(0.80, 0.39).dy)
    ..lineTo(p(0.80, 0.95).dx, p(0.80, 0.95).dy)
    ..lineTo(p(0.20, 0.95).dx, p(0.20, 0.95).dy)
    ..lineTo(p(0.20, 0.39).dx, p(0.20, 0.39).dy)
    ..lineTo(p(0.13, 0.46).dx, p(0.13, 0.46).dy)
    ..lineTo(p(0.0, 0.33).dx, p(0.0, 0.33).dy)
    ..lineTo(p(0.19, 0.12).dx, p(0.19, 0.12).dy)
    ..close();
}

/// Göğüsteki forma numarası ("1"). [knockout] true ise numara oyulur (tek renk ikonlar).
void paintNumeral(Canvas c, Rect jersey, {Color? color, Color? under, bool knockout = false}) {
  final size = jersey.height * 0.52;
  TextPainter tp(Color col) => TextPainter(
        text: TextSpan(text: '1', style: archivo(size: size, width: 62, weight: 900, color: col, height: 1)),
        textDirection: TextDirection.ltr,
      )..layout();
  final main = tp(knockout ? Colors.black : color!);
  final at = Offset(jersey.center.dx - main.width / 2, jersey.top + jersey.height * 0.36);
  if (knockout) {
    c.saveLayer(jersey.inflate(10), Paint()..blendMode = BlendMode.dstOut);
    main.paint(c, at);
    c.restore();
    return;
  }
  if (under != null) tp(under).paint(c, at + Offset(size * 0.04, size * 0.04));
  main.paint(c, at);
}

Future<void> save(String path, int w, int h, void Function(Canvas c, Size s) draw) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  draw(canvas, Size(w.toDouble(), h.toDouble()));
  final img = await rec.endRecording().toImage(w, h);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

/// Kutunun ortasında [fraction] genişliğinde forma alanı.
Rect centered(Size s, double fraction) {
  final w = s.width * fraction;
  return Rect.fromCenter(center: s.center(Offset.zero), width: w, height: w);
}

void main() {
  testWidgets('ikonları çiz', (tester) async {
    await tester.runAsync(() async {
      final font = FontLoader('Archivo')
        ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Archivo-Variable.ttf').readAsBytesSync())));
      await font.load();

      void colorJersey(Canvas c, Rect r) {
        c.drawPath(jerseyPath(r), Paint()..color = AppColors.chalk);
        paintNumeral(c, r, color: AppColors.red, under: AppColors.ink);
      }

      // 1) Tam ikon (eski Android + iOS): kırmızı zemin + forma.
      await save('assets/icon/icon.png', 1024, 1024, (c, s) {
        c.drawRect(Offset.zero & s, Paint()..color = AppColors.red);
        colorJersey(c, centered(s, 0.62));
      });

      // 2) Uyarlanabilir ikon ön planı (zemin rengi ayrı verilir).
      await save('assets/icon/foreground.png', 1024, 1024, (c, s) => colorJersey(c, centered(s, 0.56)));

      // 3) Android 13+ temalı (tek renk) ikon: beyaz forma, numara oyulmuş.
      await save('assets/icon/monochrome.png', 1024, 1024, (c, s) {
        final r = centered(s, 0.56);
        c.saveLayer(Offset.zero & s, Paint());
        c.drawPath(jerseyPath(r), Paint()..color = Colors.white);
        paintNumeral(c, r, knockout: true);
        c.restore();
      });

      // 4) Açılış ekranı (Android 12+: 1152 px, logo 768 px çember içinde).
      await save('assets/icon/splash_android12.png', 1152, 1152, (c, s) => colorJersey(c, centered(s, 0.40)));
      // Eski Android açılış görseli.
      await save('assets/icon/splash.png', 384, 384, (c, s) => colorJersey(c, centered(s, 0.80)));

      // 5) Bildirim ikonu: sadece beyaz + şeffaf (Android kuralı), her yoğunluk için.
      const densities = {'mdpi': 24, 'hdpi': 36, 'xhdpi': 48, 'xxhdpi': 72, 'xxxhdpi': 96};
      for (final e in densities.entries) {
        await save('android/app/src/main/res/drawable-${e.key}/ic_stat_notify.png', e.value, e.value, (c, s) {
          final r = centered(s, 0.92);
          c.saveLayer(Offset.zero & s, Paint());
          c.drawPath(jerseyPath(r), Paint()..color = Colors.white);
          paintNumeral(c, r, knockout: true);
          c.restore();
        });
      }
    });
  });
}
