import 'package:flutter_test/flutter_test.dart';
import 'package:futuristapp/core/date_format.dart';

void main() {
  test('İngilizce adlar İngilizce kuralla, Türkçe kelimeler Türkçe kuralla', () {
    expect(nameUpper('Örnek Fortnite Kupası — 1. Gün'), 'ÖRNEK FORTNITE KUPASI — 1. GÜN');
    expect(nameUpper('Örnek Lig 2027'), 'ÖRNEK LİG 2027');
    expect(nameUpper('VCT Challengers Turkey'), 'VCT CHALLENGERS TURKEY');
    expect(nameUpper('vs Team Liquid'), 'VS TEAM LIQUID');
    expect(nameUpper('FUT  –  Deneme Takımı'), 'FUT  –  DENEME TAKIMI');
    expect(nameUpper('MLK-Koç'), 'MLK-KOÇ');
  });
}
