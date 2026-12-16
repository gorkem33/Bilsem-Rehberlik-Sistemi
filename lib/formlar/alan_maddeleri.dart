// Alan Gözlem Formu.xlsx dosyasından üretildi.
class GozlemAlani {
  const GozlemAlani(this.anahtar, this.ad, this.maddeler);
  final String anahtar;
  final String ad;
  final List<String> maddeler;
}

const gozlemAlanlari = <GozlemAlani>[
  GozlemAlani('fen', 'Fen Bilimleri', [
    'Fen ve teknik araçlara, bilim insanlarına karşı ilgilidir.',
    'Fen ve teknik konulu kitap okumaktan, laboratuvar çalışmalarından zevk alır.',
    'Canlıların ve çevresindeki maddelerin yapısını, etkileşimlerini, günlük karışımları merak eder.',
    'Doğanın insan üzerindeki / insanın doğa üzerindeki etkisiyle ilgilidir.',
    'Analiz ve sentez yeteneği gelişmiştir.',
  ]),
  GozlemAlani('mat', 'Matematik', [
    'Problemin çözümü için değişik yöntemler kullanır ve problemi kısa sürede çözer.',
    'Sayılarla ve geometrik şekillerle uğraşmaktan zevk alır.',
    'Zihinsel çevikliğe sahiptir; verileri ele alırken dikkat çekici bir yeteneği vardır.',
    'İlişki ve bağıntıları görür; ilgisiz görünen işlemler arasında bağ kurar.',
    'Aynı verinin farklı gösterimlerini tanır; benzerlikleri eşleştirir.',
  ]),
  GozlemAlani('sosyal', 'Sosyal Bilimler', [
    'Hak, sorumluluk ve demokrasiyi açıklar.',
    'Kültürel mirası tanır, korur ve tarihsel etkilerini analiz eder.',
    'İklim, ekonomik faaliyet ve Türkiye’nin coğrafi özelliklerini haritada açıklar.',
    'Bilim-teknoloji etkisini, üretim-tüketim ilişkilerini ve kaynakları analiz eder.',
    'Türkiye’nin dünyayla bağlarını ve küresel sorunlara çözümleri değerlendirir',
  ]),
  GozlemAlani('dil', 'Dil Sanatları', [
    'Yazılar dikkatini çeker; kitap okumayı ve yazı yazmayı sever.',
    'İsim, yer, tarih konusunda belleği iyidir; dinleyerek daha iyi öğrenir.',
    'Kelime oyunlarından hoşlanır; kelime hazinesi yaşına göre iyidir, yeni kelimeleri kullanmayı sever.',
    'Sözel tartışmalarda başarılıdır.',
    'Konuşmalarıyla dinleyicileri etkiler.',
  ]),
  GozlemAlani('ingilizce', 'İngilizce', [
    'Seviyesine uygun kelime hazinesine sahiptir; öğrendiği yeni kelimeleri kullanmayı sever.',
    'Dinleme ve konuşma becerisi seviyesine uygun gelişmiştir.',
    'Seviyesine uygun kısa paragraf veya metin yazabilir.',
    'İngilizce kitap okumaya, şarkı dinlemeye ve oyun oynamaya isteklidir.',
    'Sınıf içi etkinlik ve konuşmalara katılır; dijital araç ve çevrim içi kaynakları kullanır.',
  ]),
  GozlemAlani('bilisim', 'Bilişim ve Teknoloji', [
    'Problemin çözümü için algoritma geliştirir; temel kodlama yapılarıyla (değişken, döngü, koşul, fonksiyon) programlar.',
    'Mikrodenetleyici / robot kitlerine (Arduino vb.) sensör ve motor bağlayıp programlar; özgün robotik proje geliştirir.',
    '3B tasarım, 3B yazıcı, oyun motoru, AR/VR veya mobil/web uygulamasıyla özgün ürün hazırlar.',
    'Yapay zekâ, ses/görüntü işleme ve makine öğrenmesi mantığını kavrar; akıllı sistemlerde kullanır.',
    'Fikirden ürüne özgün bir bilişim/robotik projesi tasarlar, test eder ve sunar.',
  ]),
  GozlemAlani('uzay', 'Uzay ve Havacılık (BYF)', [
    'Uzay ve gezegenlere; yerçekimi, kuvvetler ve fiziksel etkilere ilgi duyar.',
    'Roket, uzay mekiği, İHA ve insansız araç teknolojilerine ilgi duyar.',
    'Havacılık mekaniğine ve sıcak hava balonlarına ilgi duyar.',
    'Motor ve mekanik teknolojilerin gelişimini araştırır.',
    'Üç boyutlu düşünür; üretim yöntemlerini kullanabilir.',
  ]),
  GozlemAlani('sinif', 'Sınıf Öğretmenliği / Genel (Destek)', [
    'Merak ettiği konularda derinlemesine sorular sorar (5N1K); uygun kaynakları belirler, bilginin doğruluğunu sorgular.',
    'Problemlerde farklı çözümler üretip karar verir; özgün ve yaratıcı fikirler geliştirir.',
    'Hipotez kurar, deney/gözlemle veri toplayıp kaydeder; tümevarım ve tümdengelimle akıl yürütür.',
    'Bilgiyi ve kaynağın güvenirliğini eleştirel değerlendirir; teknoloji, kodlama ve yapay zekâya ilgi duyar.',
    'İletişim becerilerini etkili kullanır; grup çalışmasında görev paylaşır, etik değerleri gözetir.',
  ]),
];
