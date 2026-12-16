import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../modeller.dart';
import 'form_menusu.dart';

/// Ana ekran olarak öğrenci seçimi. [secim] true ise seçilen öğrenciyi
/// geri döndürür (proje ekibine öğrenci eklerken).
class OgrenciListesi extends StatefulWidget {
  const OgrenciListesi(this.ogretmen, {super.key, this.secim = false});
  final Ogretmen ogretmen;
  final bool secim;

  @override
  State<OgrenciListesi> createState() => _OgrenciListesiState();
}

class _OgrenciListesiState extends State<OgrenciListesi> {
  final _akis = FirebaseFirestore.instance
      .collection('ogrenciler')
      .where('durum', isEqualTo: 'Aktif')
      .snapshots();
  String _ara = '';
  late bool _benim = !widget.secim;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Öğrenci seçin'),
          actions: [
            if (!widget.secim)
              IconButton(
                tooltip: 'Çıkış yap',
                icon: const Icon(Icons.logout),
                onPressed: FirebaseAuth.instance.signOut,
              ),
          ],
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Ad veya BİLSEM no',
                  border: OutlineInputBorder()),
              onChanged: (v) => setState(() => _ara = trKucuk(v)),
            ),
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Danışmanlığım')),
              ButtonSegment(value: false, label: Text('Tüm öğrenciler')),
            ],
            selected: {_benim},
            onSelectionChanged: (s) => setState(() => _benim = s.first),
          ),
          Expanded(
            child: StreamBuilder(
              stream: _akis,
              builder: (context, s) {
                if (s.hasError) {
                  return const Center(child: Text('Öğrenciler yüklenemedi.'));
                }
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final ben = trKucuk(widget.ogretmen.adSoyad);
                final liste = s.data!.docs
                    .map((d) => Ogrenci(d.id, d.data()))
                    .where((o) => !_benim || trKucuk(o.danisman) == ben)
                    .where((o) =>
                        _ara.isEmpty ||
                        trKucuk(o.ad).contains(_ara) ||
                        o.no.contains(_ara))
                    .toList()
                  ..sort((a, b) => trKucuk(a.ad).compareTo(trKucuk(b.ad)));
                if (liste.isEmpty) {
                  return const Center(child: Text('Öğrenci bulunamadı.'));
                }
                return ListView.builder(
                  itemCount: liste.length,
                  itemBuilder: (context, i) {
                    final o = liste[i];
                    return ListTile(
                      title: Text(o.ad),
                      subtitle: Text('No: ${o.no} · ${o.sinif}\n${o.program}'),
                      isThreeLine: true,
                      onTap: () => widget.secim
                          ? Navigator.pop(context, o)
                          : Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      FormMenusu(widget.ogretmen, o))),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      );
}
