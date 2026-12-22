CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE neighborhood (
    neighborhood_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    total_population INT NOT NULL,
    vulnerable_pop_ratio FLOAT NOT NULL,
    area_sqkm FLOAT NOT NULL,
    geom geometry(Polygon, 5254)
);

CREATE TABLE land_use_zone (
    zone_id SERIAL PRIMARY KEY,
    neighborhood_id INT REFERENCES neighborhood(neighborhood_id),
    corine_code VARCHAR(10) NOT NULL,
    land_use_class VARCHAR(100) NOT NULL,
    residential_density FLOAT,
    geom geometry(Polygon, 5254)
);

-- 3. TRANSIT_STATION (Duraklar: Metro, Tramvay, Banliyö, Otobüs)
CREATE TABLE transit_station (
    station_id SERIAL PRIMARY KEY,
    neighborhood_id INT REFERENCES neighborhood(neighborhood_id),
    station_name VARCHAR(100) NOT NULL,
    mode_type VARCHAR(30) NOT NULL, -- 'Metro', 'Tram', 'CommuterRail', 'Bus'
    buffer_radius_m INT NOT NULL,   -- Raylı sistemler: 1000, Otobüs: 500
    has_elevator BOOLEAN NOT NULL,
    has_ramp BOOLEAN NOT NULL,
    geom geometry(Point, 5254)
);

-- 4. TRANSIT_LINE (Ulaşım Hatları)
CREATE TABLE transit_line (
    line_id SERIAL PRIMARY KEY,
    line_code VARCHAR(20) NOT NULL,
    line_name VARCHAR(100) NOT NULL,
    operator_name VARCHAR(50) NOT NULL,
    headway_minutes INT NOT NULL
);

-- 5. LINE_STOP (Hangi Hat Hangi Duraktan Geçiyor?)
CREATE TABLE line_stop (
    line_stop_id SERIAL PRIMARY KEY,
    line_id INT REFERENCES transit_line(line_id),
    station_id INT REFERENCES transit_station(station_id),
    stop_sequence INT NOT NULL,
    dist_from_start_m FLOAT NOT NULL
);

-- 6. ACCESSIBILITY_REPORT (SDG 11.2.1 Analiz Sonuçları)
CREATE TABLE accessibility_report (
    report_id SERIAL PRIMARY KEY,
    neighborhood_id INT REFERENCES neighborhood(neighborhood_id),
    assessment_date DATE NOT NULL,
    sdg_11_2_1_coverage_pct FLOAT NOT NULL,
    accessibility_index FLOAT NOT NULL,
    desert_status VARCHAR(20) NOT NULL -- 'Critical', 'Moderate', 'Optimal'
);

CREATE INDEX idx_neighborhood_geom ON neighborhood USING GIST (geom);
CREATE INDEX idx_land_use_geom ON land_use_zone USING GIST (geom);
CREATE INDEX idx_station_geom ON transit_station USING GIST (geom);
