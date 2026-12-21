-- 01_tablolar.sql
-- Telefon tamir / aksesuar / alim-satim dukkani veritabani tablolari
-- DIKKAT: Bu dosya once tum tablolari siler, sonra yeniden olusturur.
--         Yani tekrar calistirirsan icindeki VERI GIDER (gelistirme asamasi icin rahat).

USE tamir_dukkani;
GO

-- ---------------------------------------------------------------
-- 1) ESKI TABLOLARI SIL (bagimlilik sirasinin tersi)
-- ---------------------------------------------------------------
DROP TABLE IF EXISTS stok_hareketleri;
DROP TABLE IF EXISTS tamir_durum_gecmisi;
DROP TABLE IF EXISTS tamir_parcalari;
DROP TABLE IF EXISTS tamir_kayitlari;
DROP TABLE IF EXISTS musteri_cihazlari;
DROP TABLE IF EXISTS odemeler;
DROP TABLE IF EXISTS fatura_satirlari;
DROP TABLE IF EXISTS faturalar;
DROP TABLE IF EXISTS tedarikciler;
DROP TABLE IF EXISTS musteriler;
DROP TABLE IF EXISTS urun_fiyatlari;
DROP TABLE IF EXISTS urun_uyumluluk;
DROP TABLE IF EXISTS urunler;
DROP TABLE IF EXISTS telefon_modelleri;
DROP TABLE IF EXISTS tamir_durumlari;
DROP TABLE IF EXISTS hareket_turleri;
DROP TABLE IF EXISTS odeme_yontemleri;
DROP TABLE IF EXISTS fatura_turleri;
DROP TABLE IF EXISTS urun_durumlari;
DROP TABLE IF EXISTS kategoriler;
DROP TABLE IF EXISTS markalar;
GO

-- ---------------------------------------------------------------
-- 2) SABIT LISTELER
-- ---------------------------------------------------------------
CREATE TABLE markalar (
    marka_id  INT IDENTITY(1,1) CONSTRAINT pk_markalar PRIMARY KEY,
    ad        NVARCHAR(50) NOT NULL CONSTRAINT uq_markalar_ad UNIQUE
);

CREATE TABLE kategoriler (
    kategori_id INT IDENTITY(1,1) CONSTRAINT pk_kategoriler PRIMARY KEY,
    ad          NVARCHAR(50) NOT NULL CONSTRAINT uq_kategoriler_ad UNIQUE
);

CREATE TABLE urun_durumlari (
    urun_durum_id INT IDENTITY(1,1) CONSTRAINT pk_urun_durumlari PRIMARY KEY,
    ad            NVARCHAR(30) NOT NULL CONSTRAINT uq_urun_durumlari_ad UNIQUE
);

CREATE TABLE fatura_turleri (
    fatura_tur_id INT IDENTITY(1,1) CONSTRAINT pk_fatura_turleri PRIMARY KEY,
    kod           NVARCHAR(20) NOT NULL CONSTRAINT uq_fatura_turleri_kod UNIQUE
);

CREATE TABLE odeme_yontemleri (
    odeme_yontem_id INT IDENTITY(1,1) CONSTRAINT pk_odeme_yontemleri PRIMARY KEY,
    ad              NVARCHAR(30) NOT NULL CONSTRAINT uq_odeme_yontemleri_ad UNIQUE
);

CREATE TABLE hareket_turleri (
    hareket_tur_id INT IDENTITY(1,1) CONSTRAINT pk_hareket_turleri PRIMARY KEY,
    kod            NVARCHAR(30) NOT NULL CONSTRAINT uq_hareket_turleri_kod UNIQUE,
    yon            SMALLINT NOT NULL CONSTRAINT ck_hareket_turleri_yon CHECK (yon IN (1, -1))
);

CREATE TABLE tamir_durumlari (
    tamir_durum_id INT IDENTITY(1,1) CONSTRAINT pk_tamir_durumlari PRIMARY KEY,
    ad             NVARCHAR(30) NOT NULL CONSTRAINT uq_tamir_durumlari_ad UNIQUE
);
GO

-- ---------------------------------------------------------------
-- 3) URUN TABLOLARI
-- ---------------------------------------------------------------
CREATE TABLE telefon_modelleri (
    model_id INT IDENTITY(1,1) CONSTRAINT pk_telefon_modelleri PRIMARY KEY,
    marka_id INT NOT NULL CONSTRAINT fk_modeller_marka REFERENCES markalar(marka_id),
    ad       NVARCHAR(100) NOT NULL,
    CONSTRAINT uq_modeller_marka_ad UNIQUE (marka_id, ad)
);

CREATE TABLE urunler (
    urun_id       INT IDENTITY(1,1) CONSTRAINT pk_urunler PRIMARY KEY,
    sku           NVARCHAR(30)  NOT NULL CONSTRAINT uq_urunler_sku UNIQUE,
    ad            NVARCHAR(150) NOT NULL,
    kategori_id   INT NOT NULL CONSTRAINT fk_urunler_kategori REFERENCES kategoriler(kategori_id),
    marka_id      INT NOT NULL CONSTRAINT fk_urunler_marka    REFERENCES markalar(marka_id),
    urun_durum_id INT NOT NULL CONSTRAINT fk_urunler_durum    REFERENCES urun_durumlari(urun_durum_id),
    model_id      INT NULL     CONSTRAINT fk_urunler_model    REFERENCES telefon_modelleri(model_id), -- dolu ise urun telefonun kendisi
    imei          NVARCHAR(15) NULL,                                                                  -- 2. el telefon icin
    min_stok      INT NOT NULL CONSTRAINT df_urunler_min_stok DEFAULT 0 CONSTRAINT ck_urunler_min_stok CHECK (min_stok >= 0),
    aktif         BIT NOT NULL CONSTRAINT df_urunler_aktif DEFAULT 1
);

-- IMEI bos (NULL) olabilir ama doluysa tekrar edemez
CREATE UNIQUE INDEX uq_urunler_imei ON urunler(imei) WHERE imei IS NOT NULL;

CREATE TABLE urun_uyumluluk (
    urun_id  INT NOT NULL CONSTRAINT fk_uyumluluk_urun  REFERENCES urunler(urun_id),
    model_id INT NOT NULL CONSTRAINT fk_uyumluluk_model REFERENCES telefon_modelleri(model_id),
    CONSTRAINT pk_urun_uyumluluk PRIMARY KEY (urun_id, model_id)
);

CREATE TABLE urun_fiyatlari (
    fiyat_id             INT IDENTITY(1,1) CONSTRAINT pk_urun_fiyatlari PRIMARY KEY,
    urun_id              INT NOT NULL CONSTRAINT fk_fiyat_urun REFERENCES urunler(urun_id),
    maliyet_fiyati       DECIMAL(12,2) NOT NULL CONSTRAINT ck_fiyat_maliyet CHECK (maliyet_fiyati >= 0),
    kar_yuzdesi          DECIMAL(6,2)  NOT NULL CONSTRAINT df_fiyat_kar DEFAULT 0 CONSTRAINT ck_fiyat_kar CHECK (kar_yuzdesi >= 0),
    gecerlilik_baslangic DATETIME2     NOT NULL CONSTRAINT df_fiyat_baslangic DEFAULT SYSDATETIME()
);
GO

-- ---------------------------------------------------------------
-- 4) KISILER
-- ---------------------------------------------------------------
CREATE TABLE musteriler (
    musteri_id INT IDENTITY(1,1) CONSTRAINT pk_musteriler PRIMARY KEY,
    ad_soyad   NVARCHAR(100) NOT NULL,
    telefon    NVARCHAR(20)  NULL,
    eposta     NVARCHAR(100) NULL
);

CREATE TABLE tedarikciler (
    tedarikci_id INT IDENTITY(1,1) CONSTRAINT pk_tedarikciler PRIMARY KEY,
    ad           NVARCHAR(100) NOT NULL,
    telefon      NVARCHAR(20)  NULL,
    vergi_no     NVARCHAR(20)  NULL
);
GO

-- ---------------------------------------------------------------
-- 5) FATURA / ODEME
-- ---------------------------------------------------------------
CREATE TABLE faturalar (
    fatura_id     INT IDENTITY(1,1) CONSTRAINT pk_faturalar PRIMARY KEY,
    fatura_no     NVARCHAR(30) NOT NULL CONSTRAINT uq_faturalar_no UNIQUE,
    fatura_tur_id INT NOT NULL CONSTRAINT fk_faturalar_tur REFERENCES fatura_turleri(fatura_tur_id),
    musteri_id    INT NULL CONSTRAINT fk_faturalar_musteri    REFERENCES musteriler(musteri_id),
    tedarikci_id  INT NULL CONSTRAINT fk_faturalar_tedarikci  REFERENCES tedarikciler(tedarikci_id),
    fatura_tarihi DATETIME2 NOT NULL CONSTRAINT df_faturalar_tarih DEFAULT SYSDATETIME(),
    vade_tarihi   DATETIME2 NULL,
    -- musteri ya da tedarikciden TAM BIRI dolu olmali
    CONSTRAINT ck_faturalar_taraf CHECK (
        (musteri_id IS NOT NULL AND tedarikci_id IS NULL) OR
        (musteri_id IS NULL     AND tedarikci_id IS NOT NULL)
    )
);

CREATE TABLE fatura_satirlari (
    satir_id   INT IDENTITY(1,1) CONSTRAINT pk_fatura_satirlari PRIMARY KEY,
    fatura_id  INT NOT NULL CONSTRAINT fk_satir_fatura REFERENCES faturalar(fatura_id),
    urun_id    INT NULL     CONSTRAINT fk_satir_urun   REFERENCES urunler(urun_id), -- iscilik/masrafta bos
    aciklama   NVARCHAR(200) NULL,
    miktar     INT NOT NULL CONSTRAINT ck_satir_miktar CHECK (miktar > 0),
    birim_fiyat DECIMAL(12,2) NOT NULL CONSTRAINT ck_satir_fiyat CHECK (birim_fiyat >= 0),
    CONSTRAINT ck_satir_urun_veya_aciklama CHECK (urun_id IS NOT NULL OR aciklama IS NOT NULL)
);

CREATE TABLE odemeler (
    odeme_id        INT IDENTITY(1,1) CONSTRAINT pk_odemeler PRIMARY KEY,
    fatura_id       INT NOT NULL CONSTRAINT fk_odeme_fatura REFERENCES faturalar(fatura_id),
    odeme_yontem_id INT NOT NULL CONSTRAINT fk_odeme_yontem REFERENCES odeme_yontemleri(odeme_yontem_id),
    tutar           DECIMAL(12,2) NOT NULL CONSTRAINT ck_odeme_tutar CHECK (tutar > 0),
    odeme_tarihi    DATETIME2 NOT NULL CONSTRAINT df_odeme_tarih DEFAULT SYSDATETIME()
);
GO

-- ---------------------------------------------------------------
-- 6) TAMIR
-- ---------------------------------------------------------------
CREATE TABLE musteri_cihazlari (
    cihaz_id   INT IDENTITY(1,1) CONSTRAINT pk_musteri_cihazlari PRIMARY KEY,
    musteri_id INT NOT NULL CONSTRAINT fk_cihaz_musteri REFERENCES musteriler(musteri_id),
    model_id   INT NOT NULL CONSTRAINT fk_cihaz_model   REFERENCES telefon_modelleri(model_id),
    imei       NVARCHAR(15) NULL,
    renk       NVARCHAR(30) NULL
);

CREATE TABLE tamir_kayitlari (
    tamir_id       INT IDENTITY(1,1) CONSTRAINT pk_tamir_kayitlari PRIMARY KEY,
    cihaz_id       INT NOT NULL CONSTRAINT fk_tamir_cihaz REFERENCES musteri_cihazlari(cihaz_id),
    tamir_durum_id INT NOT NULL CONSTRAINT fk_tamir_durum REFERENCES tamir_durumlari(tamir_durum_id),
    ariza          NVARCHAR(500) NOT NULL,
    iscilik_ucreti DECIMAL(12,2) NOT NULL CONSTRAINT df_tamir_iscilik DEFAULT 0 CONSTRAINT ck_tamir_iscilik CHECK (iscilik_ucreti >= 0),
    kabul_tarihi   DATETIME2 NOT NULL CONSTRAINT df_tamir_kabul DEFAULT SYSDATETIME(),
    teslim_tarihi  DATETIME2 NULL,
    fatura_id      INT NULL CONSTRAINT fk_tamir_fatura REFERENCES faturalar(fatura_id)
);

CREATE TABLE tamir_parcalari (
    tamir_id    INT NOT NULL CONSTRAINT fk_tparca_tamir REFERENCES tamir_kayitlari(tamir_id),
    urun_id     INT NOT NULL CONSTRAINT fk_tparca_urun  REFERENCES urunler(urun_id),
    miktar      INT NOT NULL CONSTRAINT ck_tparca_miktar CHECK (miktar > 0),
    birim_fiyat DECIMAL(12,2) NOT NULL CONSTRAINT ck_tparca_fiyat CHECK (birim_fiyat >= 0),
    CONSTRAINT pk_tamir_parcalari PRIMARY KEY (tamir_id, urun_id)
);

CREATE TABLE tamir_durum_gecmisi (
    gecmis_id         INT IDENTITY(1,1) CONSTRAINT pk_tamir_durum_gecmisi PRIMARY KEY,
    tamir_id          INT NOT NULL CONSTRAINT fk_tgecmis_tamir REFERENCES tamir_kayitlari(tamir_id),
    tamir_durum_id    INT NOT NULL CONSTRAINT fk_tgecmis_durum REFERENCES tamir_durumlari(tamir_durum_id),
    degisiklik_tarihi DATETIME2 NOT NULL CONSTRAINT df_tgecmis_tarih DEFAULT SYSDATETIME(),
    aciklama          NVARCHAR(200) NULL
);
GO

-- ---------------------------------------------------------------
-- 7) STOK HAREKETLERI (tamir tablosundan sonra, cunku tamir_idye bagli)
-- ---------------------------------------------------------------
CREATE TABLE stok_hareketleri (
    hareket_id      INT IDENTITY(1,1) CONSTRAINT pk_stok_hareketleri PRIMARY KEY,
    urun_id         INT NOT NULL CONSTRAINT fk_hareket_urun REFERENCES urunler(urun_id),
    hareket_tur_id  INT NOT NULL CONSTRAINT fk_hareket_tur  REFERENCES hareket_turleri(hareket_tur_id),
    miktar          INT NOT NULL CONSTRAINT ck_hareket_miktar CHECK (miktar > 0),  -- hep pozitif, yonu hareket_turleri.yon belirler
    hareket_tarihi  DATETIME2 NOT NULL CONSTRAINT df_hareket_tarih DEFAULT SYSDATETIME(),
    aciklama        NVARCHAR(200) NULL,
    satir_id        INT NULL CONSTRAINT fk_hareket_satir REFERENCES fatura_satirlari(satir_id),
    tamir_id        INT NULL CONSTRAINT fk_hareket_tamir REFERENCES tamir_kayitlari(tamir_id),
    -- satir_id ve tamir_idden en fazla biri dolu olabilir
    CONSTRAINT ck_hareket_kaynak CHECK (satir_id IS NULL OR tamir_id IS NULL)
);
GO

-- ---------------------------------------------------------------
-- 8) INDEXLER (sik kullanilan baglanti sutunlari)
-- ---------------------------------------------------------------
CREATE INDEX ix_stok_hareketleri_urun   ON stok_hareketleri(urun_id);
CREATE INDEX ix_fatura_satirlari_fatura ON fatura_satirlari(fatura_id);
CREATE INDEX ix_odemeler_fatura         ON odemeler(fatura_id);
CREATE INDEX ix_urun_fiyatlari_urun     ON urun_fiyatlari(urun_id, gecerlilik_baslangic);
GO
