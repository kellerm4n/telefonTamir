# Telefon Tamir Dükkanı Takip Sistemi

Veritabanı 2 ve Nesne Tabanlı Programlama dersleri ortak final projesi.
Telefon tamiri, aksesuar ve alım-satım işlerinin takibi için SQL Server + Python uygulaması.

## Klasör yapısı
| Klasör | İçerik |
|---|---|
| `db/` | SQL Server script'leri (tablolar, sabit veriler, örnek veri, view, procedure) |
| `core/` | Python iş mantığı (veritabanı bağlantısı, stok/fiyat/borç hesapları) |
| `ui/` | Python arayüz ekranları |
| `docs/` | ER diyagramı ve proje dokümanları |
| `main.py` | Uygulamanın giriş noktası |

## Veritabanını kurma
SQL Server Management Studio (SSMS) ile `localhost\SQLEXPRESS` sunucusuna bağlan, sırayla çalıştır:
1. `db/00_veritabani.sql`
2. `db/01_tablolar.sql`
3. `db/02_sabit_veriler.sql`
4. `db/03_ornek_veri.sql`

> `01_tablolar.sql` tabloları silip yeniden oluşturur; tekrar çalıştırırsan veri sıfırlanır,
> bu yüzden sıra her zaman 01 → 02 → 03 olmalı.

## Çalışma kuralları
- `main` dalına doğrudan çalışma yapma; herkes kendi dalında çalışsın (ör. `veritabani`, `is-mantigi`, `arayuz`).
- İşe başlamadan önce `Pull`, bitirince `Commit` + `Push`.
- Şifre ve bağlantı bilgisi repoya konmaz: `.env.example` dosyasını kopyalayıp `.env` oluştur.
- Tablo/sütun/procedure isimleri Türkçe ve Türkçe karaktersizdir (ASCII, snake_case).

## Ekip
| Kişi | Görev |
|---|---|
| Muti | Veritabanı (SQL Server) |
| ... | İş mantığı (Python) |
| ... | Arayüz (Python) |
