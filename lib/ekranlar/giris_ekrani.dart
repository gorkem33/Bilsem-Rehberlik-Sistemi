import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Firebase e-posta ile çalıştığı için TC, görünmeyen bir adrese çevrilir.
/// araclar/aktar.py içindeki ALAN_ADI ile aynı olmalı.
String tcEposta(String tc) => '$tc@bilsem.local';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _tc = TextEditingController();
  final _sifre = TextEditingController();
  bool _bekliyor = false;
  String? _hata;

  @override
  void dispose() {
    _tc.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _giris() async {
    final tc = _tc.text.trim();
    if (tc.length != 11 || _sifre.text.isEmpty) {
      setState(() => _hata = '11 haneli TC kimlik numaranızı ve şifrenizi girin.');
      return;
    }
    setState(() {
      _bekliyor = true;
      _hata = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: tcEposta(tc), password: _sifre.text);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _bekliyor = false;
        _hata = switch (e.code) {
          'network-request-failed' => 'İnternet bağlantısı yok.',
          'too-many-requests' => 'Çok fazla deneme. Biraz sonra tekrar deneyin.',
          _ => 'TC kimlik numarası veya şifre hatalı. (${e.code})',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.school, size: 64),
                  const SizedBox(height: 12),
                  Text('Hadiye Kuradacı BİLSEM\nRehberlik Sistemi',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _tc,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    decoration: const InputDecoration(
                        labelText: 'TC Kimlik No',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _sifre,
                    obscureText: true,
                    onSubmitted: (_) => _giris(),
                    decoration: const InputDecoration(
                        labelText: 'Şifre', border: OutlineInputBorder()),
                  ),
                  if (_hata != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_hata!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _bekliyor ? null : _giris,
                    child: Text(_bekliyor ? 'Giriş yapılıyor…' : 'Giriş yap'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
