-- 1) En çok sipariþ veren 5 müþteri
SELECT TOP 5
    m.id,
    m.ad,
    m.soyad,
    COUNT(s.id) AS [Siparis Sayisi]
FROM dbo.Musteri m
LEFT JOIN dbo.Siparis s ON s.musteri_id = m.id
GROUP BY m.id, m.ad, m.soyad
ORDER BY [Siparis Sayisi] DESC, m.id;

-- 2) En çok satýlan ürünler
SELECT
    u.id,
    u.ad AS [Urun Adi],
    SUM(d.adet) AS [Toplam Adet]
FROM dbo.Urun u
JOIN dbo.Siparis_Detay d ON d.urun_id = u.id
GROUP BY u.id, u.ad
ORDER BY [Toplam Adet] DESC, u.id;

-- 3) En yüksek ciroya sahip satýcýlar
SELECT
    s.id,
    s.ad AS [Satici Adi],
    SUM(d.adet * d.fiyat) AS [Ciro]
FROM dbo.Satici s
JOIN dbo.Urun u ON u.satici_id = s.id
JOIN dbo.Siparis_Detay d ON d.urun_id = u.id
GROUP BY s.id, s.ad
ORDER BY [Ciro] DESC;

-- 4) Þehirlere göre müþteri sayýsý
SELECT
    m.sehir AS [Sehir],
    COUNT(*) AS [Musteri Sayisi]
FROM dbo.Musteri m
GROUP BY m.sehir
ORDER BY [Musteri Sayisi] DESC;

-- 5) Kategori bazlý toplam satýþlar
SELECT
    k.id,
    k.ad AS [Kategori],
    SUM(sd.adet * sd.fiyat) AS [Toplam Satis]
FROM dbo.Kategori k
LEFT JOIN dbo.Urun u ON u.kategori_id = k.id
LEFT JOIN dbo.Siparis_Detay sd ON sd.urun_id = u.id
GROUP BY k.id, k.ad
ORDER BY [Toplam Satis] DESC;

-- 6) Aylara göre sipariþ sayýsý
SELECT
    CAST(DATEFROMPARTS(YEAR(s.tarih), MONTH(s.tarih), 1) AS DATE) AS [Ay],
    COUNT(*) AS [Siparis Sayisi]
FROM dbo.Siparis s
GROUP BY DATEFROMPARTS(YEAR(s.tarih), MONTH(s.tarih), 1)
ORDER BY [Ay];

-- 7) Sipariþlerde müþteri + ürün + satýcý
SELECT
    s.id AS [SiparisID],
    s.tarih AS [Tarih],
    m.ad AS [Musteri Ad],
    m.soyad AS [Musteri Soyad],
    u.ad AS [Urun Ad],
    sat.ad AS [Satici Ad],
    d.adet AS [Adet],
    d.fiyat AS [Birim Fiyat],
    (d.adet * d.fiyat) AS [Ara Toplam]
FROM dbo.Siparis s
JOIN dbo.Musteri m ON m.id = s.musteri_id
JOIN dbo.Siparis_Detay d ON d.siparis_id = s.id
JOIN dbo.Urun u ON u.id = d.urun_id
JOIN dbo.Satici sat ON sat.id = u.satici_id
ORDER BY s.id;

-- 8) Hiç satýlmamýþ ürünler
SELECT
    u.id,
    u.ad AS [Urun Ad]
FROM dbo.Urun u
LEFT JOIN dbo.Siparis_Detay d ON d.urun_id = u.id
WHERE d.id IS NULL
ORDER BY u.id;

-- 9) Hiç sipariþ vermemiþ müþteriler
SELECT
    m.id,
    m.ad,
    m.soyad
FROM dbo.Musteri m
LEFT JOIN dbo.Siparis s ON s.musteri_id = m.id
WHERE s.id IS NULL
ORDER BY m.id;
