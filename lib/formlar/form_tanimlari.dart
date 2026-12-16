import 'alan_maddeleri.dart';

const egitimYili = '2026-2027';

enum AlanTipi { metin, uzunMetin, tarih, tekSecim, cokSecim, olcek, puan }

class Alan {
  const Alan(
    this.anahtar,
    this.etiket, {
    this.tip = AlanTipi.metin,
    this.secenekler = const [],
    this.kosulAnahtari,
    this.kosulDegeri,
  });

  final String anahtar;
  final String etiket;
  final AlanTipi tip;
  final List<String> secenekler;

  /// Doluysa alan yalnızca [kosulAnahtari] == [kosulDegeri] iken görünür.
  final String? kosulAnahtari;
  final String? kosulDegeri;
}

class Bolum {
  const Bolum(
    this.baslik,
    this.alanlar, {
    this.kutu = 'veri',
    this.kosulAnahtari,
    this.kosulDegeri,
    this.toplamli = false,
  });

  final String baslik;
  final List<Alan> alanlar;

  /// Firestore'da yazılacağı harita: 'veri' veya 'pdr' (yalnız PDR yazar).
  final String kutu;
  final String? kosulAnahtari;
  final String? kosulDegeri;

  /// Puanlı bölümlerde toplam gösterilir.
  final bool toplamli;
}

class FormTanimi {
  const FormTanimi(this.tur, this.baslik, this.bolumler);

  final String tur;
  final String baslik;
  final List<Bolum> bolumler;
}

const duzeyler = ['Geliştirilebilir', 'Normal', 'İyi', 'Çok İyi'];

List<Alan> _olcekler(String onEk, List<String> maddeler, [int ilkNo = 1]) => [
      for (var i = 0; i < maddeler.length; i++)
        Alan('$onEk${ilkNo + i}', '${ilkNo + i}. ${maddeler[i]}',
            tip: AlanTipi.olcek, secenekler: duzeyler),
    ];

final genelDegerlendirme = FormTanimi('genel', 'Genel Değerlendirme Formu', [
  const Bolum('Bilgiler', [
    Alan('program', 'Program (… Programı Gözlem Sonuç Raporu)'),
    Alan('danisman', 'Danışman rehber öğretmen'),
    Alan('brans', 'Branşı'),
    Alan('alani', 'Alanı',
        tip: AlanTipi.cokSecim,
        secenekler: ['Genel Yetenek', 'Resim', 'Müzik']),
    Alan('grup', 'Grubu'),
  ]),
  Bolum('A. Derse ilişkin tutumlar', _olcekler('g', [
    'Ders devam durumu',
    'Derse katılım',
    'Sorumluluk düzeyi',
    'Proje vb. çalışmalarda görev alma',
  ])),
  Bolum('B. Sosyal özellikler', _olcekler('g', [
    'Arkadaşlık ilişkileri',
    'İletişim',
    'Liderlik',
    'Girişkenlik',
  ], 5)),
  Bolum('C. Bilişsel alan', _olcekler('g', [
    'Akıl yürütme ve kavrama hızı',
    'Özgünlük ve yaratıcılık',
    'Görsel algı',
    'Akademik yetkinlik',
  ], 9)),
  Bolum('D. Duyuşsal alan', _olcekler('g', [
    'Duyarlılık ve estetik duygusu',
    'Dinleme, düşünme ve hayal gücü',
    'Yardımseverlik ve özgüven',
    'Tertip düzen ve ifade gücü',
  ], 13)),
  Bolum('E. Psikomotor alan', _olcekler('g', [
    'Dikkat düzeyi',
    'Kuvvet ve denge',
    'Tepki hızı ve eşgüdüm',
    'Esneklik ve fiziksel enerji',
  ], 17)),
  const Bolum('Danışman rehber öğretmen görüşü', [
    Alan('gucluYonler', 'Güçlü yönler', tip: AlanTipi.uzunMetin),
    Alan('gelisecekYonler', 'Geliştirilmesi gereken yönler',
        tip: AlanTipi.uzunMetin),
  ]),
  Bolum(
    'Rehberlik ve Psikolojik Danışma Birimi',
    [
      ..._olcekler('r', [
        'Duygularını ifade etme, stresle başa çıkma ve benlik algısını geliştirme',
        'Akranlarıyla olumlu iletişim kurma ve iş birliği yapma',
        'Öğrenme isteği ve motivasyonu',
        'Çalışmalarını planlama ve başladığı üretimi sorumlulukla tamamlama',
        'Alanındaki bilgi ve becerileri kavrama ve uygulama',
        'Akademik hedef belirleme ve bu hedeflere yönelik ilerleme',
      ]),
      const Alan('gorus', 'Psikolojik danışman görüşü',
          tip: AlanTipi.uzunMetin),
    ],
    kutu: 'pdr',
  ),
]);

final alanGozlem = FormTanimi('alan', 'Alan Gözlem Formu', [
  const Bolum('Bilgiler', [
    Alan('grup', 'Grubu'),
    Alan('program', 'Program',
        tip: AlanTipi.tekSecim, secenekler: ['Destek', 'BYF']),
    Alan('danisman', 'Danışman öğretmen'),
  ]),
  for (final a in gozlemAlanlari)
    Bolum(
      a.ad,
      [
        for (var i = 0; i < a.maddeler.length; i++)
          Alan('${a.anahtar}${i + 1}', '${i + 1}. ${a.maddeler[i]}',
              tip: AlanTipi.puan),
      ],
      toplamli: true,
    ),
]);

const _basvuru = [
  'Başvuru aşamasında',
  'Başvuru yapıldı',
  'Başvuru kabul edildi',
];

Bolum _gorusme(int n) => Bolum(
      '3. İlerleme ve takip: $n. görüşme',
      [
        Alan('gorusme${n}Tarih', 'Tarih', tip: AlanTipi.tarih),
        Alan('gorusme${n}Calisma', 'Yapılan çalışmalar ve düşünceler',
            tip: AlanTipi.uzunMetin),
        Alan('gorusme${n}Durum', 'Başvuru / aşama durumu',
            tip: AlanTipi.tekSecim, secenekler: _basvuru),
      ],
      kosulAnahtari: 'yapiyor',
      kosulDegeri: 'Evet',
    );

final projeTakip = FormTanimi('proje', 'Proje Takip ve Değerlendirme Formu', [
  const Bolum('1. Öğrenci ve danışman bilgileri', [
    Alan('yapiyor', 'Proje yapıyor mu?',
        tip: AlanTipi.tekSecim, secenekler: ['Evet', 'Hayır']),
    Alan('neden', 'Hayır ise neden',
        tip: AlanTipi.uzunMetin,
        kosulAnahtari: 'yapiyor',
        kosulDegeri: 'Hayır'),
    Alan('danisman', 'Danışman öğretmen / proje danışmanı'),
    Alan('baslangic', 'Form başlangıç tarihi', tip: AlanTipi.tarih),
  ]),
  const Bolum(
    '2. Proje fikri / öneri',
    [
      Alan('baslik', 'Projenin başlığı / ismi'),
      Alan('tur', 'Proje türü / yarışma adı', tip: AlanTipi.cokSecim, secenekler: [
        'Teknofest',
        'Tübitak',
        'E-Twinning',
        'Patent',
        'Faydalı Model',
        'Diğer',
      ]),
      Alan('turDiger', 'Diğer ise adı'),
      Alan('kapsam', 'Kapsamı', tip: AlanTipi.cokSecim, secenekler: [
        'Kurum içi',
        'İlçe',
        'İl',
        'Ulusal',
        'Uluslararası',
      ]),
      Alan('konuAlani', 'Konu alanı'),
      Alan('konu', 'Konusu'),
      Alan('baslama', 'Başlama tarihi', tip: AlanTipi.tarih),
      Alan('bitis', 'Bitiş tarihi', tip: AlanTipi.tarih),
      Alan('fikir', 'Proje fikri / önerisi (amaç, yöntem, beklenen çıktı)',
          tip: AlanTipi.uzunMetin),
      Alan('uygunluk', 'Danışman değerlendirmesi',
          tip: AlanTipi.tekSecim,
          secenekler: ['Uygun', 'Revize edilmeli', 'Uygun değil']),
      Alan('uygunlukGorus', 'Görüş', tip: AlanTipi.uzunMetin),
      Alan('uygunlukTarih', 'Değerlendirme tarihi', tip: AlanTipi.tarih),
    ],
    kosulAnahtari: 'yapiyor',
    kosulDegeri: 'Evet',
  ),
  _gorusme(1),
  _gorusme(2),
  _gorusme(3),
  const Bolum(
    '4. Sonuç ve değerlendirme',
    [
      Alan('sonuc', 'Proje / yarışma sonucu', tip: AlanTipi.cokSecim, secenekler: [
        'Proje savunmasına girebilir',
        'Başarılı',
        'Başarısız',
        'Devamsız',
      ]),
      Alan('derece', 'Varsa alınan derece'),
      Alan('ozet', 'Proje / yarışma özeti', tip: AlanTipi.uzunMetin),
      Alan('oneriler', 'Sonuç ve çıkan öneriler', tip: AlanTipi.uzunMetin),
      Alan('juri1', 'Jüri 1 adı soyadı'),
      Alan('juri2', 'Jüri 2 adı soyadı'),
      Alan('juri3', 'Jüri 3 adı soyadı'),
    ],
    kosulAnahtari: 'yapiyor',
    kosulDegeri: 'Evet',
  ),
]);

/// Puanlı bir bölümün toplamı (Excel'deki SUM ile aynı).
int bolumToplami(Bolum b, Map<String, dynamic> veri) => b.alanlar
    .fold(0, (t, a) => t + ((veri[a.anahtar] as num?)?.toInt() ?? 0));

/// Excel'deki RANK ile aynı sıralama; puanı olmayan alan sıraya girmez.
int? sira(int toplam, List<int> toplamlar) =>
    toplam == 0 ? null : 1 + toplamlar.where((t) => t > toplam).length;
