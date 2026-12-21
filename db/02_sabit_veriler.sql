-- 02_sabit_veriler.sql
-- Sabit liste tablolarinin icerigi (marka, kategori, odeme yontemi, hareket turu ...)
-- 01_tablolar.sql calistirildiktan sonra BIR KEZ calistirilir.
-- (01 her calistiginda tablolari bosaltir, o yuzden sira hep: 01 -> 02 -> 03)

USE tamir_dukkani;
GO

INSERT INTO markalar (ad) VALUES
    (N'Apple'), (N'Samsung'), (N'Xiaomi'), (N'Huawei'), (N'Oppo'),
    (N'Spigen'), (N'Anker'), (N'Baseus'), (N'Genel');

INSERT INTO kategoriler (ad) VALUES
    (N'Telefon'), (N'Kılıf'), (N'Aksesuar'), (N'Parça');

INSERT INTO urun_durumlari (ad) VALUES
    (N'Sıfır'), (N'2. El');

INSERT INTO fatura_turleri (kod) VALUES
    (N'SATIS'), (N'ALIS'), (N'TAMIR');

INSERT INTO odeme_yontemleri (ad) VALUES
    (N'Nakit'), (N'Kredi Kartı'), (N'Havale/EFT');

-- yon: +1 stok artar, -1 stok azalir
INSERT INTO hareket_turleri (kod, yon) VALUES
    (N'ALIS',          1),
    (N'SATIS',        -1),
    (N'TAMIR_PARCA',  -1),
    (N'DUZELTME_ARTI', 1),
    (N'DUZELTME_EKSI',-1);

INSERT INTO tamir_durumlari (ad) VALUES
    (N'Bekliyor'), (N'Tamirde'), (N'Hazır'), (N'Teslim Edildi'), (N'İptal');
GO
