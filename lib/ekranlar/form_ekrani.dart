import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../formlar/form_tanimlari.dart';
import '../modeller.dart';
import 'alan_girdisi.dart';
import 'ogrenci_listesi.dart';

class FormEkrani extends StatefulWidget {
  const FormEkrani(this.ogretmen, this.ogrenci, this.form, this.belgeId,
      {super.key});
  final Ogretmen ogretmen;
  final Ogrenci ogrenci;
  final FormTanimi form;
  final String belgeId;

  @override
  State<FormEkrani> createState() => _FormEkraniState();
}

class _FormEkraniState extends State<FormEkrani> {
  late final _belge =
      FirebaseFirestore.instance.collection('formlar').doc(widget.belgeId);

  final _kutular = <String, Map<String, dynamic>>{'veri': {}, 'pdr': {}};

  /// Yalnızca değişen alanlar yazılır; böylece aynı formu dolduran
  /// öğretmenler birbirinin girdiklerini silmez.
  final _degisen = <String, Set<String>>{'veri': {}, 'pdr': {}};

  /// Proje ekibi (BİLSEM no -> ad). Diğer formlarda tek öğrenci.
  late Map<String, String> _ekip = {widget.ogrenci.no: widget.ogrenci.ad};
  bool _ekipDegisti = false;
  bool _yeni = false;
  bool _yukleniyor = true;
  bool _kaydediyor = false;
  String? _hata;

  bool get _kirli =>
      _ekipDegisti || _degisen.values.any((s) => s.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    Map<String, dynamic>? m;
    var cevrimdisi = false;
    try {
      m = (await _belge.get()).data();
    } on FirebaseException catch (e) {
      // Çevrimdışı ve önbellekte yoksa boş formla devam edilir.
      if (e.code == 'unavailable') {
        cevrimdisi = true;
      } else {
        _hata = 'Form yüklenemedi (${e.code}).';
      }
    }
    if (!mounted) return;
    setState(() {
      if (m != null) {
        for (final k in _kutular.keys) {
          _kutular[k]!.addAll(Map<String, dynamic>.from(m[k] ?? {}));
        }
        _ekip = Map<String, String>.from(m['ekip'] ?? _ekip);
      } else {
        _yeni = true;
        // Mevcut kaydın üstüne yazmamak için çevrimdışıyken ön doldurma yok.
        if (!cevrimdisi) _onDoldur();
      }
      _yukleniyor = false;
    });
  }

  /// Yeni formda bilinen bilgiler hazır gelir; kaydedilince yazılır.
  void _onDoldur() {
    final o = widget.ogrenci;
    final hazir = <String, String>{
      'danisman': o.danisman,
      if (widget.form.tur != 'proje') 'grup': o.program,
      if (widget.form.tur == 'proje') 'baslangic': tarihYaz(DateTime.now()),
    };
    final anahtarlar = {
      for (final b in widget.form.bolumler)
        for (final a in b.alanlar) a.anahtar
    };
    for (final e in hazir.entries) {
      if (anahtarlar.contains(e.key)) {
        _kutular['veri']![e.key] = e.value;
        _degisen['veri']!.add(e.key);
      }
    }
  }

  Future<void> _kaydet() async {
    setState(() => _kaydediyor = true);
    final kayit = <String, dynamic>{
      'tur': widget.form.tur,
      'egitimYili': egitimYili,
      'guncelleyen': widget.ogretmen.uid,
      'guncelleyenAd': widget.ogretmen.adSoyad,
      'guncellemeTarihi': FieldValue.serverTimestamp(),
      if (_yeni || _ekipDegisti) ...{
        'ogrenciNolar': _ekip.keys.toList(),
        'ekip': _ekip,
      },
    };
    for (final k in _kutular.keys) {
      // Boş harita yazılmaz: merge sırasında mevcut kutuyu silerdi.
      if (_degisen[k]!.isEmpty) continue;
      kayit[k] = {
        for (final a in _degisen[k]!) a: _kutular[k]![a] ?? FieldValue.delete(),
      };
    }
    // mergeFields: listelenen alanlar olduğu gibi yazılır (ekipten çıkarılan
    // öğrenci de silinir), listelenmeyenlere dokunulmaz.
    final alanlar = <Object>[
      for (final e in kayit.entries)
        if (e.key == 'veri' || e.key == 'pdr')
          for (final a in (e.value as Map).keys) FieldPath([e.key, a as String])
        else
          FieldPath([e.key]),
    ];

    String mesaj = 'Kaydedildi.';
    try {
      await _belge
          .set(kayit, SetOptions(mergeFields: alanlar))
          .timeout(const Duration(seconds: 6));
    } on TimeoutException {
      mesaj = 'Cihaza kaydedildi. İnternet gelince gönderilecek.';
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _kaydediyor = false);
      _bildir('Kaydedilemedi (${e.code}).');
      return;
    }
    if (!mounted) return;
    setState(() {
      _kaydediyor = false;
      _ekipDegisti = false;
      _yeni = false;
      for (final s in _degisen.values) {
        s.clear();
      }
    });
    _bildir(mesaj);
  }

  void _bildir(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _cikisSor() async {
    final cik = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Kaydedilmemiş değişiklikler var'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Formda kal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Kaydetmeden çık')),
        ],
      ),
    );
    if (cik == true && mounted) Navigator.pop(context);
  }

  Future<void> _ogrenciEkle() async {
    final o = await Navigator.push<Ogrenci>(
      context,
      MaterialPageRoute(
          builder: (_) => OgrenciListesi(widget.ogretmen, secim: true)),
    );
    if (o == null || !mounted || _ekip.length >= 4) return;
    setState(() {
      _ekip = {..._ekip, o.no: o.ad};
      _ekipDegisti = true;
    });
  }

  bool _gorunur(String? anahtar, String? deger) =>
      anahtar == null || _kutular['veri']![anahtar] == deger;

  Widget _bolum(Bolum b) {
    final veri = _kutular[b.kutu]!;
    final yazabilir = b.kutu != 'pdr' || widget.ogretmen.pdr;
    final toplam = b.toplamli ? bolumToplami(b, veri) : 0;
    final toplamlar = [
      for (final x in widget.form.bolumler)
        if (x.toplamli) bolumToplami(x, _kutular['veri']!)
    ];
    final s = b.toplamli ? sira(toplam, toplamlar) : null;

    return Card(
      key: ValueKey(b.baslik),
      child: ExpansionTile(
        key: PageStorageKey(b.baslik),
        maintainState: true,
        initiallyExpanded: b == widget.form.bolumler.first,
        title: Text(b.baslik),
        subtitle: b.toplamli
            ? Text('Toplam: $toplam / 25${s == null ? '' : ' · Sıra: $s'}')
            : yazabilir
                ? null
                : const Text('Yalnız psikolojik danışman doldurur'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in b.alanlar)
            if (_gorunur(a.kosulAnahtari, a.kosulDegeri))
              AlanGirdisi(
                key: ValueKey('${b.kutu}.${a.anahtar}'),
                alan: a,
                deger: veri[a.anahtar],
                not: veri['${a.anahtar}Not'] as String?,
                etkin: yazabilir,
                degisti: (anahtar, deger) => setState(() {
                  veri[anahtar] = deger;
                  _degisen[b.kutu]!.add(anahtar);
                }),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_kirli,
        onPopInvokedWithResult: (cikti, _) {
          if (!cikti) _cikisSor();
        },
        child: Scaffold(
          appBar: AppBar(title: Text(widget.form.baslik)),
          body: _yukleniyor
              ? const Center(child: CircularProgressIndicator())
              : _hata != null
                  ? Center(child: Text(_hata!))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(8),
                      child: Column(children: [
                        ListTile(
                          title: Text(widget.ogrenci.ad),
                          subtitle: Text(
                              'BİLSEM No: ${widget.ogrenci.no} · $egitimYili'),
                        ),
                        if (widget.form.tur == 'proje')
                          Wrap(spacing: 8, children: [
                            for (final e in _ekip.entries)
                              InputChip(
                                label: Text(e.value),
                                onDeleted: e.key == widget.ogrenci.no
                                    ? null
                                    : () => setState(() {
                                          _ekip = {..._ekip}..remove(e.key);
                                          _ekipDegisti = true;
                                        }),
                              ),
                            if (_ekip.length < 4)
                              ActionChip(
                                avatar: const Icon(Icons.person_add),
                                label: const Text('Ekip üyesi ekle'),
                                onPressed: _ogrenciEkle,
                              ),
                          ]),
                        for (final b in widget.form.bolumler)
                          if (_gorunur(b.kosulAnahtari, b.kosulDegeri))
                            _bolum(b),
                      ]),
                    ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                icon: const Icon(Icons.save),
                label: Text(_kaydediyor ? 'Kaydediliyor…' : 'Kaydet'),
                onPressed: _kaydediyor || _yukleniyor || _hata != null
                    ? null
                    : _kaydet,
              ),
            ),
          ),
        ),
      );
}
