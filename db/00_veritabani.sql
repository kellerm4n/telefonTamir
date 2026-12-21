-- 00_veritabani.sql
-- Veritabanini olusturur (yoksa). master uzerinde calistirilir.
-- Turkce siralama/karsilastirma icin Turkish_CI_AS collation kullanilir.

IF DB_ID(N'tamir_dukkani') IS NULL
    CREATE DATABASE tamir_dukkani COLLATE Turkish_CI_AS;
GO
