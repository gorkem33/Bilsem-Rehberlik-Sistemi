import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../formlar/form_tanimlari.dart';
import '../modeller.dart';
import 'form_ekrani.dart';

class FormMenusu extends StatelessWidget {
  const FormMenusu(this.ogretmen, this.ogrenci, {super.key});
  final Ogretmen ogretmen;
  final Ogrenci ogrenci;

  void _ac(BuildContext context, FormTanimi form, String belgeId) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => FormEkrani(ogretmen, ogrenci, form, belgeId)),
    );
  }

  Future<void> _genel(BuildContext context) async {
    final donem = await showModalBottomSheet<int>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final d in [1, 2])
            ListTile(
                title: Text('$d. gözlem dönemi'),
                onTap: () => Navigator.pop(c, d)),
        ]),
      ),
    );
    if (donem == null || !context.mounted) return;
    _ac(context, genelDegerlendirme,
        'genel_${egitimYili}_${donem}_${ogrenci.no}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(ogrenci.ad)),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.assessment),
              title: Text(genelDegerlendirme.baslik),
              onTap: () => _genel(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.visibility),
              title: Text(alanGozlem.baslik),
              onTap: () => _ac(
                  context, alanGozlem, 'alan_${egitimYili}_${ogrenci.no}'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add),
              title: Text(projeTakip.baslik),
              subtitle: const Text('Yeni proje formu aç'),
              onTap: () => _ac(
                  context,
                  projeTakip,
                  FirebaseFirestore.instance.collection('formlar').doc().id),
            ),
          ),
          StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection('formlar')
                .where('ogrenciNolar', arrayContains: ogrenci.no)
                .snapshots(),
            builder: (context, s) {
              final projeler = (s.data?.docs ?? [])
                  .where((d) => d.data()['tur'] == 'proje')
                  .toList();
              return Column(children: [
                for (final p in projeler)
                  ListTile(
                    leading: const Icon(Icons.folder_open),
                    title: Text((p.data()['veri']?['baslik'] as String?) ??
                        'Başlıksız proje formu'),
                    subtitle: Text(
                        'Son güncelleyen: ${p.data()['guncelleyenAd'] ?? ''}'),
                    onTap: () => _ac(context, projeTakip, p.id),
                  ),
              ]);
            },
          ),
        ]),
      );
}
