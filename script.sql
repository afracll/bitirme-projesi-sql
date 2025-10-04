-- Bitirme Projesi - Online Alýþveriþ Platformu


IF OBJECT_ID('dbo.Siparis_Detay', 'U') IS NOT NULL DROP TABLE dbo.Siparis_Detay;
IF OBJECT_ID('dbo.Siparis', 'U') IS NOT NULL DROP TABLE dbo.Siparis;
IF OBJECT_ID('dbo.Urun', 'U') IS NOT NULL DROP TABLE dbo.Urun;
IF OBJECT_ID('dbo.Satici', 'U') IS NOT NULL DROP TABLE dbo.Satici;
IF OBJECT_ID('dbo.Kategori', 'U') IS NOT NULL DROP TABLE dbo.Kategori;
IF OBJECT_ID('dbo.Musteri', 'U') IS NOT NULL DROP TABLE dbo.Musteri;


-- TABLOLAR
CREATE TABLE dbo.Musteri (
    id            INT IDENTITY(1,1) PRIMARY KEY,
    ad            VARCHAR(100) NOT NULL,
    soyad         VARCHAR(100) NOT NULL,
    email         VARCHAR(255) NOT NULL UNIQUE,
    sehir         VARCHAR(100) NULL,
    kayit_tarihi  DATETIME NOT NULL DEFAULT(GETDATE())
);

CREATE TABLE dbo.Kategori (
    id   INT IDENTITY(1,1) PRIMARY KEY,
    ad   VARCHAR(120) NOT NULL
);

CREATE TABLE dbo.Satici (
    id    INT IDENTITY(1,1) PRIMARY KEY,
    ad    VARCHAR(150) NOT NULL,
    adres VARCHAR(255) NULL
);

CREATE TABLE dbo.Urun (
    id           INT IDENTITY(1,1) PRIMARY KEY,
    ad           VARCHAR(200) NOT NULL,
    fiyat        DECIMAL(12,2) NOT NULL,
    stok         INT NOT NULL,
    kategori_id  INT NOT NULL FOREIGN KEY REFERENCES dbo.Kategori(id),
    satici_id    INT NOT NULL FOREIGN KEY REFERENCES dbo.Satici(id)
);

CREATE TABLE dbo.Siparis (
    id            INT IDENTITY(1,1) PRIMARY KEY,
    musteri_id    INT NOT NULL FOREIGN KEY REFERENCES dbo.Musteri(id),
    tarih         DATETIME NOT NULL DEFAULT(GETDATE()),
    toplam_tutar  DECIMAL(14,2) NOT NULL DEFAULT(0),
    odeme_turu    VARCHAR(30) NOT NULL
);

CREATE TABLE dbo.Siparis_Detay (
    id          INT IDENTITY(1,1) PRIMARY KEY,
    siparis_id  INT NOT NULL FOREIGN KEY REFERENCES dbo.Siparis(id),
    urun_id     INT NOT NULL FOREIGN KEY REFERENCES dbo.Urun(id),
    adet        INT NOT NULL,
    fiyat       DECIMAL(12,2) NOT NULL
);

--VERÝLER
INSERT INTO dbo.Kategori(ad) VALUES
('Elektronik'),('Giyim'),('Ev & Yasam'),('Kozmetik'),('Spor');

INSERT INTO dbo.Satici(ad,adres) VALUES
('TeknoMarket','Ankara'),
('ModaDukkan','Istanbul'),
('EvDunyasi','Izmir');

INSERT INTO dbo.Musteri(ad,soyad,email,sehir,kayit_tarihi) VALUES
('Ali','Yilmaz','ali@example.com','Istanbul','2024-01-10'),
('Ayse','Kara','ayse@example.com','Ankara','2024-02-15'),
('Mehmet','Demir','mehmet@example.com','Izmir','2024-03-20'),
('Zeynep','Celik','zeynep@example.com','Bursa','2024-04-05'),
('Can','Arslan','can@example.com','Istanbul','2024-05-01');

INSERT INTO dbo.Urun(ad,fiyat,stok,kategori_id,satici_id)
SELECT 'Akilli Telefon',15000,50,k.id,s.id
FROM dbo.Kategori k CROSS JOIN dbo.Satici s
WHERE k.ad='Elektronik' AND s.ad='TeknoMarket';

INSERT INTO dbo.Urun(ad,fiyat,stok,kategori_id,satici_id)
SELECT 'Dizustu Bilgisayar',32000,30,k.id,s.id
FROM dbo.Kategori k CROSS JOIN dbo.Satici s
WHERE k.ad='Elektronik' AND s.ad='TeknoMarket';

INSERT INTO dbo.Urun(ad,fiyat,stok,kategori_id,satici_id)
SELECT 'T-Shirt',300,200,k.id,s.id
FROM dbo.Kategori k CROSS JOIN dbo.Satici s
WHERE k.ad='Giyim' AND s.ad='ModaDukkan';

INSERT INTO dbo.Urun(ad,fiyat,stok,kategori_id,satici_id)
SELECT 'Kahve Makinesi',2500,40,k.id,s.id
FROM dbo.Kategori k CROSS JOIN dbo.Satici s
WHERE k.ad='Ev & Yasam' AND s.ad='EvDunyasi';

INSERT INTO dbo.Urun(ad,fiyat,stok,kategori_id,satici_id)
SELECT 'Kosu Ayakkabisi',1800,60,k.id,s.id
FROM dbo.Kategori k CROSS JOIN dbo.Satici s
WHERE k.ad='Spor' AND s.ad='ModaDukkan';

-- SÝPARÝÞLER
-- Ayþe: telefon + t-shirt(2)
INSERT INTO dbo.Siparis(musteri_id,tarih,odeme_turu)
VALUES ((SELECT id FROM dbo.Musteri WHERE email='ayse@example.com'),'2024-06-10','Kredi Karti');

INSERT INTO dbo.Siparis_Detay(siparis_id,urun_id,adet,fiyat)
VALUES (
  (SELECT TOP 1 id FROM dbo.Siparis WHERE musteri_id=(SELECT id FROM dbo.Musteri WHERE email='ayse@example.com') ORDER BY id DESC),
  (SELECT id FROM dbo.Urun WHERE ad='Akilli Telefon'),
  1,
  (SELECT fiyat FROM dbo.Urun WHERE ad='Akilli Telefon')
);

INSERT INTO dbo.Siparis_Detay(siparis_id,urun_id,adet,fiyat)
VALUES (
  (SELECT TOP 1 id FROM dbo.Siparis WHERE musteri_id=(SELECT id FROM dbo.Musteri WHERE email='ayse@example.com') ORDER BY id DESC),
  (SELECT id FROM dbo.Urun WHERE ad='T-Shirt'),
  2,
  (SELECT fiyat FROM dbo.Urun WHERE ad='T-Shirt')
);

-- Ali: laptop
INSERT INTO dbo.Siparis(musteri_id,tarih,odeme_turu)
VALUES ((SELECT id FROM dbo.Musteri WHERE email='ali@example.com'),'2024-07-03','Havale/EFT');

INSERT INTO dbo.Siparis_Detay(siparis_id,urun_id,adet,fiyat)
VALUES (
  (SELECT TOP 1 id FROM dbo.Siparis WHERE musteri_id=(SELECT id FROM dbo.Musteri WHERE email='ali@example.com') ORDER BY id DESC),
  (SELECT id FROM dbo.Urun WHERE ad='Dizustu Bilgisayar'),
  1,
  (SELECT fiyat FROM dbo.Urun WHERE ad='Dizustu Bilgisayar')
);

-- Mehmet: koþu ayakkabýsý
INSERT INTO dbo.Siparis(musteri_id,tarih,odeme_turu)
VALUES ((SELECT id FROM dbo.Musteri WHERE email='mehmet@example.com'),'2024-08-12','Kapida Odeme');

INSERT INTO dbo.Siparis_Detay(siparis_id,urun_id,adet,fiyat)
VALUES (
  (SELECT TOP 1 id FROM dbo.Siparis WHERE musteri_id=(SELECT id FROM dbo.Musteri WHERE email='mehmet@example.com') ORDER BY id DESC),
  (SELECT id FROM dbo.Urun WHERE ad='Kosu Ayakkabisi'),
  1,
  (SELECT fiyat FROM dbo.Urun WHERE ad='Kosu Ayakkabisi')
);

-- Stok azaltma (manuel)
;WITH sd AS (
    SELECT urun_id, SUM(adet) AS adet_toplam
    FROM dbo.Siparis_Detay
    GROUP BY urun_id
)
UPDATE u
SET u.stok = u.stok - sd.adet_toplam
FROM dbo.Urun u
JOIN sd ON sd.urun_id = u.id;

-- Sipariþ toplam tutarýný güncelleme (manuel)
;WITH t AS (
    SELECT sd.siparis_id, SUM(sd.adet*sd.fiyat) AS toplam
    FROM dbo.Siparis_Detay sd
    GROUP BY sd.siparis_id
)
UPDATE s
SET s.toplam_tutar = t.toplam
FROM dbo.Siparis s
JOIN t ON t.siparis_id = s.id;

-- UPDATE
UPDATE dbo.Urun SET fiyat = CAST(fiyat * 0.97 AS DECIMAL(12,2))
WHERE ad = 'Dizustu Bilgisayar';

-- DELETE
DELETE FROM dbo.Musteri WHERE email = 'yanlis@example.com';

-- TRUNCATE örneði (gerekirse yorumdan çýkar)
-- TRUNCATE TABLE dbo.Siparis_Detay;
-- TRUNCATE TABLE dbo.Siparis;
