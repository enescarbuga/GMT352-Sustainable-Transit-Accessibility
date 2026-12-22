-- 1. NEIGHBORHOOD tablosuna 200 mahalle/bölge poligonu ekle
INSERT INTO neighborhood (name, total_population, vulnerable_pop_ratio, area_sqkm, geom)
SELECT
    'Çankaya Mahalle ' || i,
    (random() * 25000 + 3000)::int,
    round((random() * 0.25 + 0.08)::numeric, 3)::float,
    round((random() * 2.5 + 0.4)::numeric, 2)::float,
    ST_Transform(
        ST_MakeEnvelope(
            32.72 + (i % 20) * 0.008,
            39.84 + (i / 20) * 0.008,
            32.72 + (i % 20) * 0.008 + 0.007,
            39.84 + (i / 20) * 0.008 + 0.007,
            4326
        ),
        5254
    )
FROM generate_series(1, 200) AS i;

-- 2. LAND_USE_ZONE (CORINE arazi örtüsü) tablosuna 200 kayıt ekle
INSERT INTO land_use_zone (neighborhood_id, corine_code, land_use_class, residential_density, geom)
SELECT
    i,
    CASE WHEN i % 4 = 0 THEN '111'
         WHEN i % 4 = 1 THEN '112'
         WHEN i % 4 = 2 THEN '121'
         ELSE '141' END,
    CASE WHEN i % 4 = 0 THEN 'Continuous Urban Fabric'
         WHEN i % 4 = 1 THEN 'Discontinuous Urban Fabric'
         WHEN i % 4 = 2 THEN 'Industrial or Commercial Units'
         ELSE 'Green Urban Areas' END,
    round((random() * 150 + 20)::numeric, 1)::float,
    ST_Buffer(n.geom, -20)
FROM generate_series(1, 200) AS i
JOIN neighborhood n ON n.neighborhood_id = i;

-- 3. TRANSIT_STATION tablosuna 200 durak/istasyon ekle (Metro, Tramvay, Banliyö, Otobüs)
INSERT INTO transit_station (neighborhood_id, station_name, mode_type, buffer_radius_m, has_elevator, has_ramp, geom)
SELECT
    i,
    CASE WHEN i % 10 = 0 THEN 'Metro İstasyonu ' || i
         WHEN i % 10 = 1 THEN 'Tramvay Durağı ' || i
         WHEN i % 10 = 2 THEN 'Banliyö İstasyonu ' || i
         ELSE 'EGO Otobüs Durağı ' || i END,
    CASE WHEN i % 10 = 0 THEN 'Metro'
         WHEN i % 10 = 1 THEN 'Tram'
         WHEN i % 10 = 2 THEN 'CommuterRail'
         ELSE 'Bus' END,
    CASE WHEN i % 10 IN (0, 1, 2) THEN 1000 ELSE 500 END,
    (random() > 0.35),
    (random() > 0.20),
    ST_Centroid(n.geom)
FROM generate_series(1, 200) AS i
JOIN neighborhood n ON n.neighborhood_id = i;

-- 4. TRANSIT_LINE tablosuna 200 ulaşım hattı ekle
INSERT INTO transit_line (line_code, line_name, operator_name, headway_minutes)
SELECT
    CASE WHEN i % 10 = 0 THEN 'M' || i
         WHEN i % 10 = 1 THEN 'T' || i
         WHEN i % 10 = 2 THEN 'B' || i
         ELSE 'EGO-' || (100 + i) END,
    'Çankaya Hat ' || i,
    CASE WHEN i % 10 IN (0, 1, 2) THEN 'EGO Raylı Sistemler' ELSE 'EGO Otobüs İşletmesi' END,
    (random() * 20 + 5)::int
FROM generate_series(1, 200) AS i;

-- 5. LINE_STOP tablosuna 200 hat-durak eşleşmesi ekle
INSERT INTO line_stop (line_id, station_id, stop_sequence, dist_from_start_m)
SELECT
    i,
    i,
    (i % 15) + 1,
    round((random() * 8000 + 300)::numeric, 1)::float
FROM generate_series(1, 200) AS i;

-- 6. ACCESSIBILITY_REPORT tablosuna 200 SDG 11.2.1 raporu ekle
INSERT INTO accessibility_report (neighborhood_id, assessment_date, sdg_11_2_1_coverage_pct, accessibility_index, desert_status)
SELECT
    i,
    CURRENT_DATE,
    round((random() * 80 + 15)::numeric, 2)::float,
    round((random() * 1.0)::numeric, 3)::float,
    CASE WHEN i % 3 = 0 THEN 'Critical'
         WHEN i % 3 = 1 THEN 'Moderate'
         ELSE 'Optimal' END
FROM generate_series(1, 200) AS i;
