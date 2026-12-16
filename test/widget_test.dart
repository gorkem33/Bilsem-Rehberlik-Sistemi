import 'package:bilsem_rehberlik/formlar/form_tanimlari.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Alan gözlem: 8 alan, her birinde 5 madde, toplam ve sıra', () {
    final bolumler = alanGozlem.bolumler.where((b) => b.toplamli).toList();
    expect(bolumler.length, 8);
    expect(bolumler.every((b) => b.alanlar.length == 5), isTrue);
    expect(bolumToplami(bolumler.first, {'fen1': 5, 'fen2': 3}), 8);
    expect(sira(8, [8, 20, 0]), 2);
    expect(sira(0, [8, 20, 0]), isNull);
  });

  test('Her formda alan anahtarları kutu içinde benzersiz', () {
    for (final f in [genelDegerlendirme, alanGozlem, projeTakip]) {
      final k = [
        for (final b in f.bolumler)
          for (final a in b.alanlar) '${b.kutu}.${a.anahtar}'
      ];
      expect(k.toSet().length, k.length, reason: f.baslik);
    }
  });
}
