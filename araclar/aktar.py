"""Öğrenci listesini ve öğretmen hesaplarını Firebase'e aktarır.

  python aktar.py ogrenci "Toplu Liste.xls"      [--yaz]
  python aktar.py ogretmen ogretmenler.csv       [--yaz]

--yaz verilmezse yalnız dosya kontrol edilir, hiçbir şey gönderilmez.
Göndermek için: pip install firebase-admin  ve bu klasöre servis-anahtari.json
(Firebase Console > Proje ayarları > Hizmet hesapları). Anahtarı kimseyle
paylaşmayın.
"""
import csv
import sys
from html.parser import HTMLParser
from pathlib import Path

ALAN_ADI = "bilsem.local"  # giris_ekrani.dart ile aynı olmalı


class Tablo(HTMLParser):
    """e-Okul/BİLSEM çıktısı .xls uzantılı bir HTML tablosudur."""

    def __init__(self):
        super().__init__()
        self.satirlar, self.hucre = [], None

    def handle_starttag(self, tag, attrs):
        if tag == "tr":
            self.satirlar.append([])
        elif tag in ("td", "th"):
            self.hucre = ""

    def handle_data(self, data):
        if self.hucre is not None:
            self.hucre += data

    def handle_endtag(self, tag):
        if tag in ("td", "th") and self.hucre is not None:
            self.satirlar[-1].append(self.hucre.strip())
            self.hucre = None


def ogrenciler(yol):
    p = Tablo()
    p.feed(Path(yol).read_text(encoding="cp1254"))
    baslik, *satirlar = p.satirlar
    sonuc = {}
    for s in satirlar:
        r = dict(zip(baslik, s))
        sonuc[r["BİLSEM_NO"]] = {
            "ad": r["İSİM"],
            "durum": r["DURUMU"],
            "danisman": r["DANIŞMAN"],
            "anaProgram": r["ANA_PROGRAM"],
            "yetenekAlanlari": r["YETENEK_ALANLARI"],
            "sinif": r["E_OKUL_SINIFI"],
        }
    return sonuc


def ogretmenler(yol):
    with open(yol, encoding="utf-8-sig", newline="") as f:
        satirlar = list(csv.DictReader(f, delimiter=";"))
    hatalar = []
    for i, r in enumerate(satirlar, start=2):
        if not (r["tc"].isdigit() and len(r["tc"]) == 11):
            hatalar.append(f"{i}. satır: TC 11 haneli değil")
        if len(r["sifre"]) < 6:
            hatalar.append(f"{i}. satır: şifre en az 6 karakter olmalı")
        if r["rol"] not in ("ogretmen", "pdr"):
            hatalar.append(f"{i}. satır: rol 'ogretmen' veya 'pdr' olmalı")
    if hatalar:
        sys.exit("\n".join(hatalar))
    return satirlar


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in ("ogrenci", "ogretmen"):
        sys.exit(__doc__)
    tur, yol, yaz = sys.argv[1], sys.argv[2], "--yaz" in sys.argv
    veri = ogrenciler(yol) if tur == "ogrenci" else ogretmenler(yol)
    print(f"{len(veri)} kayıt okundu.")
    if not yaz:
        print("Deneme modu: hiçbir şey gönderilmedi. Göndermek için --yaz ekleyin.")
        return

    import firebase_admin
    from firebase_admin import auth, credentials, firestore

    anahtar = Path(__file__).with_name("servis-anahtari.json")
    firebase_admin.initialize_app(credentials.Certificate(str(anahtar)))
    db = firestore.client()

    if tur == "ogrenci":
        for no, kayit in veri.items():
            db.collection("ogrenciler").document(no).set(kayit)
    else:
        for r in veri:
            eposta = f"{r['tc']}@{ALAN_ADI}"
            try:
                u = auth.get_user_by_email(eposta)
                auth.update_user(u.uid, password=r["sifre"])
            except auth.UserNotFoundError:
                u = auth.create_user(email=eposta, password=r["sifre"])
            db.collection("ogretmenler").document(u.uid).set({
                "adSoyad": r["adSoyad"],
                "brans": r["brans"],
                "rol": r["rol"],
                "aktif": True,
            })
    print("Aktarım tamam.")


if __name__ == "__main__":
    main()
