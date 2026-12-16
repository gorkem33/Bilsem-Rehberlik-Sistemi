# BİLSEM Rehberlik: Kurulum

## 1. Firebase (console.firebase.google.com)
1. Yeni proje oluşturun.
2. Authentication > Sign-in method: **E-posta/Şifre** açın.
3. Firestore Database oluşturun (üretim modu). Konum sonradan değiştirilemez.

## 2. Uygulama (Flutter ve Firebase CLI kurulu bilgisayarda, bu klasörde)
    flutter create . --project-name bilsem_rehberlik --platforms=android,ios
    flutter pub get
    dart pub global activate flutterfire_cli
    firebase login
    flutterfire configure
    firebase deploy --only firestore:rules
    flutter test
    flutter run

## 3. Verileri aktarma (araclar klasöründe)
    pip install firebase-admin
    python aktar.py ogrenci "03.12.2026 Toplu Liste.xls" --yaz
    python aktar.py ogretmen ogretmenler.csv --yaz

`ogretmenler.csv`: 20 danışman öğretmenin adı hazır. TC, branş ve ilk şifreyi
doldurun; psikolojik danışmanı `rol = pdr` ile ekleyin. Excel'de
"CSV UTF-8 (noktalı virgül)" olarak kaydedin. Ad, öğrenci listesindeki
DANIŞMAN adıyla aynı olmalı ("Danışmanlığım" sekmesi buna bakar).
Şifre değiştirmek için csv'de şifreyi değiştirip komutu yeniden çalıştırın.
Aktarımdan sonra csv dosyasını güvenli yerde tutun veya silin.

Ayrılan öğretmen: Firestore'da `ogretmenler` kaydında `aktif = false` yapın.

## Formların davranışı
| Form | Kayıt |
|---|---|
| Genel Değerlendirme | Öğrenci başına, 1. ve 2. dönem ayrı. PDR bölümünü yalnız `pdr` rolü yazar. |
| Alan Gözlem | Öğrenci başına yılda tek form; her alan öğretmeni kendi bölümünü doldurur. Toplam ve sıra otomatik. |
| Proje Takip | Öğrenci başına birden çok proje; ekipte en fazla 4 öğrenci. |

İmza alanları uygulamada yok; formu son güncelleyen öğretmenin adı ve zamanı kaydedilir.

## Kullanıma açmadan önce karar verin
- **KVKK:** Çocuklara ait rehberlik bilgisi Google sunucularında tutulacak.
  Okul idaresi / il MEM ile yurt dışına veri aktarımı ve veli açık rızası
  konusunu netleştirin.
- **Görme yetkisi:** Şu an her aktif öğretmen tüm öğrencilerin formlarını
  (PDR görüşü dahil) görebilir ve PDR bölümü dışını düzenleyebilir.
