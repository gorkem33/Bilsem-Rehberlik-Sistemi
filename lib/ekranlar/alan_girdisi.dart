import 'package:flutter/material.dart';

import '../formlar/form_tanimlari.dart';

String tarihYaz(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year}';

/// Tek bir form alanını tipine göre çizer.
class AlanGirdisi extends StatelessWidget {
  const AlanGirdisi({
    super.key,
    required this.alan,
    required this.deger,
    required this.not,
    required this.etkin,
    required this.degisti,
  });

  final Alan alan;
  final dynamic deger;
  final String? not;
  final bool etkin;
  final void Function(String anahtar, dynamic deger) degisti;

  void _yaz(dynamic v) => degisti(alan.anahtar, v);

  Widget _metin(String anahtar, String etiket, String? ilk, {bool uzun = false}) =>
      TextFormField(
        initialValue: ilk,
        enabled: etkin,
        minLines: uzun ? 3 : 1,
        maxLines: uzun ? 8 : 1,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
            labelText: etiket, border: const OutlineInputBorder()),
        onChanged: (v) => degisti(anahtar, v.isEmpty ? null : v),
      );

  Widget _secimler(List<Object> secenekler, bool Function(Object) secili,
          void Function(Object, bool) sec) =>
      Wrap(spacing: 8, children: [
        for (final s in secenekler)
          FilterChip(
            label: Text('$s'),
            selected: secili(s),
            onSelected: etkin ? (v) => sec(s, v) : null,
          ),
      ]);

  Widget _etiketli(Widget alt) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(alan.etiket),
        const SizedBox(height: 4),
        alt,
      ]);

  @override
  Widget build(BuildContext context) {
    final Widget icerik = switch (alan.tip) {
      AlanTipi.metin => _metin(alan.anahtar, alan.etiket, deger as String?),
      AlanTipi.uzunMetin =>
        _metin(alan.anahtar, alan.etiket, deger as String?, uzun: true),
      AlanTipi.tarih => OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today),
          label: Text('${alan.etiket}: ${deger ?? 'seçin'}'),
          onPressed: etkin
              ? () async {
                  final t = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2035),
                  );
                  if (t != null) _yaz(tarihYaz(t));
                }
              : null,
        ),
      // Seçili düğmeye tekrar basınca işaret kalkar.
      AlanTipi.tekSecim || AlanTipi.olcek => _etiketli(_secimler(
          alan.secenekler,
          (s) => deger == s,
          (s, v) => _yaz(v ? s : null),
        )),
      AlanTipi.cokSecim => _etiketli(_secimler(
          alan.secenekler,
          (s) => (deger as List?)?.contains(s) ?? false,
          (s, v) {
            final liste = [...(deger as List? ?? [])];
            if (v) {
              liste.add(s);
            } else {
              liste.remove(s);
            }
            _yaz(liste.isEmpty ? null : liste);
          },
        )),
      AlanTipi.puan => _etiketli(Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _secimler(
              const [1, 2, 3, 4, 5],
              (s) => deger == s,
              (s, v) => _yaz(v ? s : null),
            ),
            const SizedBox(height: 4),
            _metin('${alan.anahtar}Not', 'Not (isteğe bağlı)', not),
          ],
        )),
    };
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8), child: icerik);
  }
}
