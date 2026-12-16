class Ogretmen {
  Ogretmen(this.uid, Map<String, dynamic> m)
      : adSoyad = m['adSoyad'] ?? '',
        brans = m['brans'] ?? '',
        rol = m['rol'] ?? 'ogretmen',
        aktif = m['aktif'] == true;

  final String uid;
  final String adSoyad;
  final String brans;
  final String rol;
  final bool aktif;

  bool get pdr => rol == 'pdr';
}

class Ogrenci {
  Ogrenci(this.no, Map<String, dynamic> m)
      : ad = m['ad'] ?? '',
        danisman = m['danisman'] ?? '',
        program = m['anaProgram'] ?? '',
        sinif = m['sinif'] ?? '';

  final String no;
  final String ad;
  final String danisman;
  final String program;
  final String sinif;
}

/// Türkçe İ/I harflerine uygun küçük harf (arama ve ad eşleştirme için).
String trKucuk(String s) =>
    s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase().trim();
