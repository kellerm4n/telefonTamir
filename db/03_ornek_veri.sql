-- 03_ornek_veri.sql
-- Gelistirme/test icin ornek veri: modeller, urunler, fiyatlar, musteriler,
-- alis-satis-tamir faturalari, odemeler, stok hareketleri, tamir kayitlari.
-- Sira: 01_tablolar -> 02_sabit_veriler -> 03_ornek_veri (her biri bir kez)
--
-- NOT: Stok hareketleri burada elle yaziliyor. Procedureler (05) hazir olunca
--      bu ayni isi sp_fatura_satir_ekle / sp_tamir_parca_ekle yapacak.

USE tamir_dukkani;
GO

-- ---------------------------------------------------------------
-- MODELLER
-- ---------------------------------------------------------------
INSERT INTO telefon_modelleri (marka_id, ad)
SELECT m.marka_id, v.ad
FROM (VALUES
    (N'Apple',   N'iPhone 15'),
    (N'Apple',   N'iPhone 16'),
    (N'Apple',   N'iPhone 16 Pro'),
    (N'Samsung', N'Galaxy S24'),
    (N'Samsung', N'Galaxy A55'),
    (N'Xiaomi',  N'Redmi Note 13')
) AS v(marka, ad)
JOIN markalar m ON m.ad = v.marka;

-- ---------------------------------------------------------------
-- URUNLER (telefonlar, kilif, aksesuar, parca)
-- ---------------------------------------------------------------
INSERT INTO urunler (sku, ad, kategori_id, marka_id, urun_durum_id, model_id, imei, min_stok)
SELECT v.sku, v.ad, k.kategori_id, m.marka_id, d.urun_durum_id, tm.model_id, v.imei, v.min_stok
FROM (VALUES
    -- telefonlar (model_id dolu = urun telefonun kendisi)
    (N'TEL-IP16-128',  N'iPhone 16 128GB',            N'Telefon',  N'Apple',   N'Sıfır', N'iPhone 16',  CAST(NULL AS NVARCHAR(15)), 3),
    (N'TEL-IP15-2EL1', N'iPhone 15 128GB (2. El)',    N'Telefon',  N'Apple',   N'2. El', N'iPhone 15',  N'351111111111111', 0),
    (N'TEL-S24-2EL1',  N'Galaxy S24 256GB (2. El)',   N'Telefon',  N'Samsung', N'2. El', N'Galaxy S24', N'352222222222222', 0),
    -- kilif
    (N'KLF-IP16-SIL',  N'iPhone 16 Silikon Kılıf',    N'Kılıf',    N'Genel',   N'Sıfır', NULL, NULL, 5),
    (N'KLF-IP16-SPG',  N'Spigen Ultra Hybrid iPhone 16', N'Kılıf', N'Spigen',  N'Sıfır', NULL, NULL, 3),
    (N'KLF-S24-SIL',   N'Galaxy S24 Silikon Kılıf',   N'Kılıf',    N'Genel',   N'Sıfır', NULL, NULL, 5),
    -- aksesuar
    (N'AKS-SARJ-20W',  N'Anker 20W Hızlı Şarj Adaptörü', N'Aksesuar', N'Anker', N'Sıfır', NULL, NULL, 10),
    (N'AKS-KBL-C1M',   N'Baseus USB-C Kablo 1m',      N'Aksesuar', N'Baseus',  N'Sıfır', NULL, NULL, 5),
    (N'AKS-CAM-IP16',  N'Ekran Koruyucu Cam iPhone 16', N'Aksesuar', N'Genel', N'Sıfır', NULL, NULL, 5),
    (N'AKS-CAM-S24',   N'Ekran Koruyucu Cam Galaxy S24', N'Aksesuar', N'Genel', N'Sıfır', NULL, NULL, 5),
    -- parca
    (N'PRC-IP16-EKR',  N'iPhone 16 Ekran',            N'Parça',    N'Genel',   N'Sıfır', NULL, NULL, 2),
    (N'PRC-IP15-BAT',  N'iPhone 15 Batarya',          N'Parça',    N'Genel',   N'Sıfır', NULL, NULL, 2),
    (N'PRC-S24-EKR',   N'Galaxy S24 Ekran',           N'Parça',    N'Genel',   N'Sıfır', NULL, NULL, 2)
) AS v(sku, ad, kategori, marka, durum, model, imei, min_stok)
JOIN kategoriler    k ON k.ad = v.kategori
JOIN markalar       m ON m.ad = v.marka
JOIN urun_durumlari d ON d.ad = v.durum
LEFT JOIN telefon_modelleri tm ON tm.ad = v.model;

-- ---------------------------------------------------------------
-- URUN - MODEL UYUMLULUGU (kilif / cam / parca hangi modele uyar)
-- ---------------------------------------------------------------
INSERT INTO urun_uyumluluk (urun_id, model_id)
SELECT u.urun_id, tm.model_id
FROM (VALUES
    (N'KLF-IP16-SIL', N'iPhone 16'),
    (N'KLF-IP16-SPG', N'iPhone 16'),
    (N'KLF-S24-SIL',  N'Galaxy S24'),
    (N'AKS-CAM-IP16', N'iPhone 16'),
    (N'AKS-CAM-S24',  N'Galaxy S24'),
    (N'PRC-IP16-EKR', N'iPhone 16'),
    (N'PRC-IP15-BAT', N'iPhone 15'),
    (N'PRC-S24-EKR',  N'Galaxy S24')
) AS v(sku, model)
JOIN urunler           u  ON u.sku = v.sku
JOIN telefon_modelleri tm ON tm.ad = v.model;

-- ---------------------------------------------------------------
-- FIYATLAR (satis fiyati = maliyet x (1 + kar/100))
-- Ankerin iki satiri var: eski fiyat (60 gun once) ve guncel fiyat
-- ---------------------------------------------------------------
INSERT INTO urun_fiyatlari (urun_id, maliyet_fiyati, kar_yuzdesi, gecerlilik_baslangic)
SELECT u.urun_id, v.maliyet, v.kar, DATEADD(DAY, -v.gun_once, SYSDATETIME())
FROM (VALUES
    (N'TEL-IP16-128',  55000.00,  12.00, 90),
    (N'TEL-IP15-2EL1', 38000.00,  18.00, 90),
    (N'TEL-S24-2EL1',  30000.00,  15.00, 90),
    (N'KLF-IP16-SIL',     80.00, 100.00, 90),
    (N'KLF-IP16-SPG',    350.00,  70.00, 90),
    (N'KLF-S24-SIL',      70.00, 100.00, 90),
    (N'AKS-SARJ-20W',    380.00,  85.00, 90),   -- eski
    (N'AKS-SARJ-20W',    400.00,  85.00, 10),   -- guncel
    (N'AKS-KBL-C1M',      90.00, 100.00, 90),
    (N'AKS-CAM-IP16',     40.00, 100.00, 90),
    (N'AKS-CAM-S24',      40.00, 100.00, 90),
    (N'PRC-IP16-EKR',   9000.00,  30.00, 90),
    (N'PRC-IP15-BAT',    900.00,  80.00, 90),
    (N'PRC-S24-EKR',    7500.00,  30.00, 90)
) AS v(sku, maliyet, kar, gun_once)
JOIN urunler u ON u.sku = v.sku;

-- ---------------------------------------------------------------
-- MUSTERI / TEDARIKCI
-- ---------------------------------------------------------------
INSERT INTO musteriler (ad_soyad, telefon, eposta) VALUES
    (N'Ahmet Yılmaz', N'0532 000 00 01', N'ahmet@ornek.com'),
    (N'Ayşe Demir',   N'0533 000 00 02', NULL),
    (N'Mehmet Kaya',  N'0534 000 00 03', N'mehmet@ornek.com'),
    (N'Zeynep Arslan',N'0535 000 00 04', NULL);

INSERT INTO tedarikciler (ad, telefon, vergi_no) VALUES
    (N'Mobil Toptan A.Ş.',        N'0212 000 00 01', N'1234567890'),
    (N'Aksesuar Dünyası Ltd. Şti.', N'0216 000 00 02', N'0987654321');

-- ---------------------------------------------------------------
-- FATURALAR
-- ---------------------------------------------------------------
-- ALIS (tedarikciden mal alimi), vadeli: 30 gun sonra
INSERT INTO faturalar (fatura_no, fatura_tur_id, tedarikci_id, fatura_tarihi, vade_tarihi)
SELECT N'ALS-0001', ft.fatura_tur_id, t.tedarikci_id, DATEADD(DAY, -20, SYSDATETIME()), DATEADD(DAY, 10, SYSDATETIME())
FROM fatura_turleri ft, tedarikciler t
WHERE ft.kod = N'ALIS' AND t.ad = N'Mobil Toptan A.Ş.';

-- SATIS (musteriye)
INSERT INTO faturalar (fatura_no, fatura_tur_id, musteri_id, fatura_tarihi)
SELECT v.no, ft.fatura_tur_id, m.musteri_id, DATEADD(DAY, -v.gun_once, SYSDATETIME())
FROM (VALUES
    (N'SAT-0001', N'Ahmet Yılmaz', 12),
    (N'SAT-0002', N'Ayşe Demir',    8),
    (N'SAT-0003', N'Mehmet Kaya',   2)
) AS v(no, musteri, gun_once)
JOIN musteriler m ON m.ad_soyad = v.musteri
JOIN fatura_turleri ft ON ft.kod = N'SATIS';

-- TAMIR faturasi
INSERT INTO faturalar (fatura_no, fatura_tur_id, musteri_id, fatura_tarihi)
SELECT N'TMR-0001', ft.fatura_tur_id, m.musteri_id, DATEADD(DAY, -3, SYSDATETIME())
FROM fatura_turleri ft, musteriler m
WHERE ft.kod = N'TAMIR' AND m.ad_soyad = N'Ahmet Yılmaz';

-- ---------------------------------------------------------------
-- FATURA SATIRLARI (sku NULL = iscilik/masraf satiri)
-- ---------------------------------------------------------------
INSERT INTO fatura_satirlari (fatura_id, urun_id, aciklama, miktar, birim_fiyat)
SELECT f.fatura_id, u.urun_id, v.aciklama, v.miktar, v.fiyat
FROM (VALUES
    -- ALS-0001: toptan alis (toplam 329.600 TL)
    (N'ALS-0001', N'TEL-IP16-128',  NULL,  3, 55000.00),
    (N'ALS-0001', N'TEL-IP15-2EL1', NULL,  1, 38000.00),
    (N'ALS-0001', N'TEL-S24-2EL1',  NULL,  1, 30000.00),
    (N'ALS-0001', N'KLF-IP16-SIL',  NULL, 20,    80.00),
    (N'ALS-0001', N'KLF-IP16-SPG',  NULL, 10,   350.00),
    (N'ALS-0001', N'KLF-S24-SIL',   NULL, 15,    70.00),
    (N'ALS-0001', N'AKS-SARJ-20W',  NULL, 10,   400.00),
    (N'ALS-0001', N'AKS-KBL-C1M',   NULL, 25,    90.00),
    (N'ALS-0001', N'AKS-CAM-IP16',  NULL, 30,    40.00),
    (N'ALS-0001', N'AKS-CAM-S24',   NULL, 20,    40.00),
    (N'ALS-0001', N'PRC-IP16-EKR',  NULL,  5,  9000.00),
    (N'ALS-0001', N'PRC-IP15-BAT',  NULL,  8,   900.00),
    (N'ALS-0001', N'PRC-S24-EKR',   NULL,  4,  7500.00),
    -- SAT-0001 (240 TL)
    (N'SAT-0001', N'KLF-IP16-SIL',  NULL,  1,   160.00),
    (N'SAT-0001', N'AKS-CAM-IP16',  NULL,  1,    80.00),
    -- SAT-0002 (44.840 TL)
    (N'SAT-0002', N'TEL-IP15-2EL1', NULL,  1, 44840.00),
    -- SAT-0003 (1.695 TL)
    (N'SAT-0003', N'KLF-IP16-SPG',  NULL,  1,   595.00),
    (N'SAT-0003', N'AKS-SARJ-20W',  NULL,  1,   740.00),
    (N'SAT-0003', N'AKS-KBL-C1M',   NULL,  2,   180.00),
    -- TMR-0001: iscilik + kullanilan parca (2.120 TL)
    (N'TMR-0001', NULL,             N'İşçilik - batarya değişimi', 1, 500.00),
    (N'TMR-0001', N'PRC-IP15-BAT',  NULL,  1,  1620.00)
) AS v(fatura_no, sku, aciklama, miktar, fiyat)
JOIN faturalar f ON f.fatura_no = v.fatura_no
LEFT JOIN urunler u ON u.sku = v.sku;

-- ---------------------------------------------------------------
-- ODEMELER (bazi faturalar kismen odenmis = borc var)
-- ---------------------------------------------------------------
INSERT INTO odemeler (fatura_id, odeme_yontem_id, tutar, odeme_tarihi)
SELECT f.fatura_id, o.odeme_yontem_id, v.tutar, DATEADD(DAY, -v.gun_once, SYSDATETIME())
FROM (VALUES
    (N'ALS-0001', N'Havale/EFT',  200000.00, 20),   -- 329.600 TLnin 200.000i odendi
    (N'SAT-0001', N'Nakit',          240.00, 12),   -- tam odendi
    (N'SAT-0002', N'Kredi Kartı',  20000.00,  8),   -- 44.840 TLnin 20.000i odendi
    (N'SAT-0003', N'Nakit',         1695.00,  2),   -- tam odendi
    (N'TMR-0001', N'Nakit',         2120.00,  3)    -- tam odendi
) AS v(fatura_no, yontem, tutar, gun_once)
JOIN faturalar        f ON f.fatura_no = v.fatura_no
JOIN odeme_yontemleri o ON o.ad = v.yontem;

-- ---------------------------------------------------------------
-- STOK HAREKETLERI (alis +, satis -)
-- ---------------------------------------------------------------
INSERT INTO stok_hareketleri (urun_id, hareket_tur_id, miktar, hareket_tarihi, aciklama, satir_id)
SELECT s.urun_id, ht.hareket_tur_id, s.miktar, f.fatura_tarihi, f.fatura_no, s.satir_id
FROM fatura_satirlari s
JOIN faturalar        f  ON f.fatura_id = s.fatura_id
JOIN fatura_turleri   ft ON ft.fatura_tur_id = f.fatura_tur_id
JOIN hareket_turleri  ht ON ht.kod = ft.kod          -- ALIS -> ALIS, SATIS -> SATIS
WHERE s.urun_id IS NOT NULL
  AND ft.kod IN (N'ALIS', N'SATIS');                 -- TAMIR faturasi stok dusmez (asagida tamir_id ile dusuluyor)

-- ---------------------------------------------------------------
-- TAMIR: musteri cihazlari
-- ---------------------------------------------------------------
INSERT INTO musteri_cihazlari (musteri_id, model_id, imei, renk)
SELECT m.musteri_id, tm.model_id, v.imei, v.renk
FROM (VALUES
    (N'Ahmet Yılmaz',  N'iPhone 15', N'353333333333333', N'Siyah'),
    (N'Zeynep Arslan', N'Galaxy S24', N'354444444444444', N'Mor')
) AS v(musteri, model, imei, renk)
JOIN musteriler        m  ON m.ad_soyad = v.musteri
JOIN telefon_modelleri tm ON tm.ad = v.model;

-- ---------------------------------------------------------------
-- TAMIR KAYITLARI
-- 1) tamamlanmis ve teslim edilmis (faturali)   2) su an tamirde (faturasiz)
-- ---------------------------------------------------------------
INSERT INTO tamir_kayitlari (cihaz_id, tamir_durum_id, ariza, iscilik_ucreti, kabul_tarihi, teslim_tarihi, fatura_id)
SELECT c.cihaz_id, td.tamir_durum_id, v.ariza, v.iscilik,
       DATEADD(DAY, -v.kabul_gun, SYSDATETIME()),
       CASE WHEN v.teslim_gun IS NULL THEN NULL ELSE DATEADD(DAY, -v.teslim_gun, SYSDATETIME()) END,
       f.fatura_id
FROM (VALUES
    (N'353333333333333', N'Teslim Edildi', N'Batarya şişmiş, çabuk şarj bitiyor', 500.00, 5, 3,    N'TMR-0001'),
    (N'354444444444444', N'Tamirde',       N'Ekran kırık, dokunmatik çalışmıyor', 700.00, 1, NULL, NULL)
) AS v(imei, durum, ariza, iscilik, kabul_gun, teslim_gun, fatura_no)
JOIN musteri_cihazlari c  ON c.imei = v.imei
JOIN tamir_durumlari   td ON td.ad = v.durum
LEFT JOIN faturalar    f  ON f.fatura_no = v.fatura_no;

-- ---------------------------------------------------------------
-- TAMIRDE KULLANILAN PARCALAR + stoktan dusme
-- ---------------------------------------------------------------
INSERT INTO tamir_parcalari (tamir_id, urun_id, miktar, birim_fiyat)
SELECT t.tamir_id, u.urun_id, 1, v.fiyat
FROM (VALUES
    (N'353333333333333', N'PRC-IP15-BAT', 1620.00),
    (N'354444444444444', N'PRC-S24-EKR',  9750.00)
) AS v(imei, sku, fiyat)
JOIN musteri_cihazlari c ON c.imei = v.imei
JOIN tamir_kayitlari   t ON t.cihaz_id = c.cihaz_id
JOIN urunler           u ON u.sku = v.sku;

INSERT INTO stok_hareketleri (urun_id, hareket_tur_id, miktar, hareket_tarihi, aciklama, tamir_id)
SELECT p.urun_id, ht.hareket_tur_id, p.miktar, t.kabul_tarihi, N'Tamirde kullanıldı', p.tamir_id
FROM tamir_parcalari p
JOIN tamir_kayitlari t ON t.tamir_id = p.tamir_id
JOIN hareket_turleri ht ON ht.kod = N'TAMIR_PARCA';

-- ---------------------------------------------------------------
-- TAMIR DURUM GECMISI
-- ---------------------------------------------------------------
INSERT INTO tamir_durum_gecmisi (tamir_id, tamir_durum_id, degisiklik_tarihi, aciklama)
SELECT t.tamir_id, td.tamir_durum_id, DATEADD(DAY, -v.gun_once, SYSDATETIME()), v.aciklama
FROM (VALUES
    (N'353333333333333', N'Bekliyor',      5, N'Cihaz kabul edildi'),
    (N'353333333333333', N'Tamirde',       4, N'Batarya değişimine başlandı'),
    (N'353333333333333', N'Hazır',         3, N'Tamir tamamlandı'),
    (N'353333333333333', N'Teslim Edildi', 3, N'Müşteriye teslim edildi'),
    (N'354444444444444', N'Bekliyor',      1, N'Cihaz kabul edildi'),
    (N'354444444444444', N'Tamirde',       0, N'Ekran değişimine başlandı')
) AS v(imei, durum, gun_once, aciklama)
JOIN musteri_cihazlari c  ON c.imei = v.imei
JOIN tamir_kayitlari   t  ON t.cihaz_id = c.cihaz_id
JOIN tamir_durumlari   td ON td.ad = v.durum;
GO

-- ---------------------------------------------------------------
-- KONTROL SORGULARI (sonuclari DBeaverda incele)
-- ---------------------------------------------------------------
-- Guncel stok (beklenen: iPhone 16 = 3, Anker sarj = 9, iPhone 15 batarya = 7,
--              Galaxy S24 ekran = 3, iPhone 15 2. el = 0, Baseus kablo = 23)
SELECT u.sku, u.ad, SUM(h.miktar * t.yon) AS stok
FROM urunler u
JOIN stok_hareketleri h ON h.urun_id = u.urun_id
JOIN hareket_turleri  t ON t.hareket_tur_id = h.hareket_tur_id
GROUP BY u.sku, u.ad
ORDER BY u.sku;
GO
