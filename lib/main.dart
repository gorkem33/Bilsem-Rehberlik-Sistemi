import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ekranlar/giris_ekrani.dart';
import 'ekranlar/ogrenci_listesi.dart';
import 'firebase_options.dart'; // "flutterfire configure" üretir
import 'modeller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);
  runApp(const Uygulama());
}

class Uygulama extends StatelessWidget {
  const Uygulama({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BİLSEM Rehberlik'ls
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF125C9C)),
    locale: const Locale('tr'),
    supportedLocales: const [Locale('tr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final u = s.data;
        return u == null
            ? const GirisEkrani()
            : _OgretmenKapisi(u.uid, key: ValueKey(u.uid));
      },
    ),
  );
}

/// Giriş yapan hesabın kayıtlı ve aktif bir öğretmen olduğunu doğrular.
class _OgretmenKapisi extends StatefulWidget {
  const _OgretmenKapisi(this.uid, {super.key});
  final String uid;

  @override
  State<_OgretmenKapisi> createState() => _OgretmenKapisiState();
}

class _OgretmenKapisiState extends State<_OgretmenKapisi> {
  late final _kayit = FirebaseFirestore.instance
      .collection('ogretmenler')
      .doc(widget.uid)
      .get();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _kayit,
    builder: (context, s) {
      if (s.connectionState != ConnectionState.done) {
        return const Scaffold(
            body: Center(child: CircularProgressIndicator()));
      }
      final m = s.data?.data();
      final teshis = s.hasError
          ? 'Hata: ${s.error}'
          : m == null
          ? 'Bu hesabın UID\'si ile ogretmenler koleksiyonunda belge yok.\nUID: ${widget.uid}'
          : 'aktif alanı true (boolean) değil.';
      if (m != null && m['aktif'] == true) {
        return OgrenciListesi(Ogretmen(widget.uid, m));
      }
      return Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Öğretmen kaydınız açılamadı. İnternet bağlantınızı '
                    'kontrol edin veya idareye başvurun.',
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(teshis, textAlign: TextAlign.center),
            ),
            FilledButton(
              onPressed: FirebaseAuth.instance.signOut,
              child: const Text('Çıkış yap'),
            ),
          ]),
        ),
      );
    },
  );
}