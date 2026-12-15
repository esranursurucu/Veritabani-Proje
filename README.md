# 🥗 Diyet Takip Sistemi (MySQL Veritabanı)

Diyetisyenlerin danışanlarını, kişiye özel diyet planlarını, günlük öğünlerini, vücut ölçümlerini ve geri bildirimlerini takip edebilmesi için tasarlanmış ilişkisel **MySQL** veritabanı projesidir.

![MySQL](https://img.shields.io/badge/MySQL-8.0+-4479A1?style=flat&logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/Language-SQL-orange?style=flat)

## ✨ Özellikler

- **Normalize İlişkisel Mimari:** 7 tablo ile veri tekrarını önleyen ve `ON DELETE CASCADE / SET NULL` kurallarıyla veri bütünlüğünü koruyan yapı.
- **Otomatik Loglama (Triggers):** Yeni müşteri, diyet planı veya ölçüm eklendiğinde `log_kayitlari` tablosuna otomatik kayıt atan tetikleyiciler.
- **Özet Raporlama (View):** Müşteri, bağlı olduğu diyetisyen, toplam plan ve ölçüm sayılarını tek tabloda birleştiren `vw_musteri_ozet` görünümü.
- **Kalori Hesaplama (Stored Procedure):** Seçilen müşterinin tarihe göre günlük toplam kalori alımını hesaplayan `sp_musteri_gunluk_kalori` prosedürü.

---

## 🗂️ Veritabanı Şeması (ER Diyagramı)

```mermaid
erDiagram
    diyetisyen ||--o{ musteri : "takip eder"
    diyetisyen ||--o{ geribildirim : "alır"
    musteri ||--o{ diyet_plani : "sahiptir"
    musteri ||--o{ olcumler : "kaydeder"
    musteri ||--o{ geribildirim : "yazar"
    diyet_plani ||--o{ ogun : "içerir"

    diyetisyen {
        int id PK
        varchar ad
        varchar soyad
        varchar email UK
        varchar telefon
        varchar sifre
    }
    musteri {
        int id PK
        varchar ad
        varchar soyad
        varchar email UK
        date dogum_tarihi
        enum cinsiyet
        int boy_cm
        decimal kilo_kg
        int diyetisyen_id FK
    }
    diyet_plani {
        int id PK
        int musteri_id FK
        date baslangic_tarihi
        date bitis_tarihi
        text aciklama
    }
    ogun {
        int id PK
        int diyet_plani_id FK
        date tarih
        enum ogun_turu
        text icerik
        int kalori
    }
    olcumler {
        int id PK
        int musteri_id FK
        date tarih
        decimal kilo_kg
        decimal yag_orani
        decimal kas_orani
    }
    geribildirim {
        int id PK
        int musteri_id FK
        int diyetisyen_id FK
        date tarih
        text yorum
    }
    log_kayitlari {
        int id PK
        text mesaj
        datetime zaman
    }
```

### Tablo Özeti

| Tablo | Açıklama |
| :--- | :--- |
| `diyetisyen` | Sisteme kayıtlı diyetisyenlerin iletişim ve giriş bilgileri |
| `musteri` | Danışanların kişisel bilgileri, boy/kilo verileri ve bağlı olduğu diyetisyen |
| `diyet_plani` | Müşterilere atanan tarih aralıklı beslenme programları |
| `ogun` | Diyet planlarına bağlı günlük öğün içerikleri ve kalori değerleri |
| `olcumler` | Müşterilerin periyodik kilo, yağ ve kas oranı takibi |
| `geribildirim` | Müşterilerin diyetisyenlere ilettiği süreç değerlendirmeleri |
| `log_kayitlari` | Trigger'lar aracılığıyla otomatik tutulan sistem olay kayıtları |

---

## ⚙️ Kurulum ve Çalıştırma

1. Repoyu klonlayın:
   ```bash
   git clone [https://github.com/esranursurucu/diyet-takip.git](https://github.com/esranursurucu/diyet-takip.git)
   cd diyet-takip
   ```
2. **MySQL Workbench** üzerinden `diyet_takip.sql` dosyasını açıp çalıştırın veya terminalden içe aktarın:
   ```bash
   mysql -u root -p < diyet_takip.sql
   ```

---

## 🔍 Örnek Sorgular

### Müşteri Özet Görünümü (View)
```sql
SELECT * FROM vw_musteri_ozet;
```

### Müşterinin Günlük Toplam Kalorisi (Stored Procedure)
```sql
CALL sp_musteri_gunluk_kalori(1);
```

### Müşteri Ölçüm Geçmişi
```sql
SELECT o.tarih, o.kilo_kg, o.yag_orani, o.kas_orani
FROM olcumler o
JOIN musteri m ON o.musteri_id = m.id
WHERE m.ad = 'İsmail' AND m.soyad = 'Aksan'
ORDER BY o.tarih;
```

### Diyetisyen Başına Müşteri Sayısı
```sql
SELECT d.ad, d.soyad, COUNT(m.id) AS musteri_sayisi
FROM diyetisyen d
LEFT JOIN musteri m ON d.id = m.diyetisyen_id
GROUP BY d.id, d.ad, d.soyad;
```

### Otomatik Oluşan Son Log Kayıtları
```sql
SELECT * FROM log_kayitlari ORDER BY id DESC LIMIT 10;
```
