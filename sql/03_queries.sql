-- SORGU 1: Engelsiz (Asansörlü ve Rampalı) Şehir İçi Raylı Sistem İstasyonları (SDG 11.2.1)
-- Use-Case: Engelli ve yaşlı bireylerin (vulnerable commuters) rahatça kullanabileceği metro, tramvay ve banliyö duraklarını listeler.
SELECT
    station_id,
    station_name,
    mode_type,
    buffer_radius_m,
    has_elevator,
    has_ramp
FROM transit_station
WHERE mode_type IN ('Metro', 'Tram', 'CommuterRail')
  AND has_elevator = TRUE
  AND has_ramp = TRUE
ORDER BY mode_type, station_name;


-- SORGU 2: SDG 11.2.1 Kapsamında Kritik "Ulaşım Çölü" (Transit Desert) Mahalleleri
-- Use-Case: Şehir plancılarının yeni besleyici hat veya mikromobilite istasyonu planlaması için en düşük erişime sahip mahalleleri sıralar.
SELECT
    n.name AS mahalle_adi,
    n.total_population,
    n.vulnerable_pop_ratio,
    r.sdg_11_2_1_coverage_pct,
    r.accessibility_index,
    r.desert_status
FROM neighborhood n
JOIN accessibility_report r ON n.neighborhood_id = r.neighborhood_id
WHERE r.desert_status = 'Critical'
ORDER BY r.sdg_11_2_1_coverage_pct ASC, n.total_population DESC
LIMIT 15;


-- SORGU 3: Raylı Sistem İstasyonlarına 1000 m Mesafedeki (Yürüme Mesafesi) Otobüs Durakları (Mekansal Sorgu - ST_DWithin)
-- Use-Case: EGO'nun şehir içi raylı sistem (metro, tramvay, banliyö) ile otobüs hatları arasındaki aktarma/besleyici entegrasyonunu ölçer.
SELECT
    r.station_name AS rayli_istasyon,
    r.mode_type,
    COUNT(b.station_id) AS yakin_otobus_duragi_sayisi,
    ROUND(AVG(ST_Distance(r.geom, b.geom))::numeric, 1) AS ortalama_mesafe_m
FROM transit_station r
JOIN transit_station b
  ON b.mode_type = 'Bus'
 AND ST_DWithin(r.geom, b.geom, 1000)
WHERE r.mode_type IN ('Metro', 'Tram', 'CommuterRail')
GROUP BY r.station_id, r.station_name, r.mode_type
ORDER BY yakin_otobus_duragi_sayisi DESC
LIMIT 15;


-- SORGU 4: CORINE Arazi Kullanımına Göre Durak Yoğunluğu ve Ortalama Nüfus Analizi (Mekansal Kesişim - ST_Intersects)
-- Use-Case: Hangi arazi örtüsü sınıflarında (sürekli/kesintili kentsel doku, yeşil alan vb.) toplu taşıma erişiminin yoğunlaştığını gösterir.
SELECT
    l.corine_code,
    l.land_use_class,
    COUNT(DISTINCT s.station_id) AS toplam_durak_sayisi,
    ROUND(AVG(l.residential_density)::numeric, 1) AS ort_konut_yogunlugu,
    ROUND(AVG(n.total_population)::numeric, 0) AS ort_mahalle_nufusu
FROM land_use_zone l
JOIN neighborhood n ON l.neighborhood_id = n.neighborhood_id
LEFT JOIN transit_station s ON ST_Intersects(l.geom, s.geom)
GROUP BY l.corine_code, l.land_use_class
ORDER BY toplam_durak_sayisi DESC;


-- SORGU 5: Her Bir Tablonun Kayıt Sayısı Kontrolü (Rubrik Doğrulaması: 200+ Satır/Tablo)
-- Use-Case: Veritabanındaki tüm çekirdek tabloların 200+ kayıt şartını sağladığını tek çıktıda doğrular.
SELECT 'neighborhood' AS tablo_adi, COUNT(*) AS satir_sayisi FROM neighborhood
UNION ALL
SELECT 'land_use_zone', COUNT(*) FROM land_use_zone
UNION ALL
SELECT 'transit_station', COUNT(*) FROM transit_station
UNION ALL
SELECT 'transit_line', COUNT(*) FROM transit_line
UNION ALL
SELECT 'line_stop', COUNT(*) FROM line_stop
UNION ALL
SELECT 'accessibility_report', COUNT(*) FROM accessibility_report;
