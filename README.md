# GMT352-Sustainable-Transit-Accessibility

GMT 352 – Geographical Information Systems: Final Project

**Student Name:** Enes Çarbuğa  
**Student ID:** 2230674016  
**Department:** Geomatics Engineering, Hacettepe University  
**Instructor:** Dr. Berk Anbaroğlu  

---

## Project Title
**Spatio-Temporal Accessibility and Transit Desert Analysis for Sustainable Urban Public Transportation in Çankaya, Ankara**

---

## 1. Problem Definition & Engineering Process
Rapid urbanization in metropolitan areas such as Ankara leads to uneven spatial distribution of public transportation infrastructure. While central corridors are well-served by urban rail systems (metro, tramway, and suburban commuter rail) and high-frequency bus lines, peripheral or topographically challenging neighborhoods often suffer from limited access, creating **"transit deserts."**

This project designs and develops a **complex geospatial engineering and spatial database system (PostgreSQL/PostGIS)** to evaluate public transit accessibility in **Çankaya, Ankara**. The engineering process integrates:
1. **Multi-modal Transit & Road Network Modeling:** Combining urban rail stations (metro, tramway, commuter rail) and bus stops with pedestrian road networks (OpenStreetMap).
2. **Land Use & Population Integration:** Overlaying CORINE Land Cover data and neighborhood population metrics to quantify service demand.
3. **Spatial Buffer & Network Service Area Analysis:** Computing walking distance catchment areas (500 m for bus stops, 1000 m for rail stations) to identify underserved residential zones and propose optimal feeder lines or micromobility hubs.

---

## 2. Linkage to UN Sustainable Development Goals (UN SDGs)
This system directly addresses **UN SDG 11: Sustainable Cities and Communities** and supports **UN SDG 13: Climate Action**.

* **Target 11.2:** *"By 2030, provide access to safe, affordable, accessible and sustainable transport systems for all, improving road safety, notably by expanding public transport, with special attention to the needs of those in vulnerable situations, women, children, persons with disabilities and older persons."*
* **Indicator 11.2.1:** *"Proportion of population that has convenient access to public transport, by sex, age and persons with disabilities."* (Defined by UN-Habitat metadata as living within **500 meters** walking distance of a low-capacity transit stop such as a bus, or **1000 meters** of a high-capacity urban rail transit station such as metro, tram, or suburban rail).
* **System Contribution to Measuring Indicator 11.2.1:** Our PostGIS database automates the calculation of Indicator 11.2.1 at the neighborhood scale by intersecting walking-distance service polygons (`ST_Buffer` / `ST_DWithin`) with residential land-use polygons and demographic datasets, providing actionable spatial metrics for municipal planners.

---

## 3. Literature Review (Scopus Reference Integration)
* **Reference:** Jiao, J., & Dillivan, M. (2013). *Transit Deserts: The Gap between Demand and Supply.* Journal of Public Transportation, 16(3), 23–39. (Indexed in Scopus).
* **Utilization in System Design:** Jiao & Dillivan (2013) formalize the methodology for quantifying "transit deserts" by comparing **transit supply** (stop density, route frequency, service area coverage) against **transit demand** (population density and transit-dependent demographics). In our database schema and spatial queries, we adopt this supply-versus-demand gap model to rank neighborhoods by their *Transit Accessibility Index* and prioritize underserved areas.

---

## 4. Legal and Ethical Aspects
1. **Data Privacy & Protection (KVKK / GDPR Compliance):**  
   If passenger boarding/alighting counts or smart-card trip records are integrated, individual user IDs or card numbers must never be stored. All ridership data will be aggregated at the stop or neighborhood level to prevent individual trajectory tracking.
2. **Open Data Licensing & Attribution:**  
   * **OpenStreetMap (OSM):** Used under the *Open Database License (ODbL)*, requiring proper attribution (`© OpenStreetMap contributors`) and share-alike compliance.
   * **CORINE Land Cover:** Used under the *Copernicus Open Access Policy* with full source acknowledgment.
3. **Ethical Considerations (Spatial Equity & Algorithmic Bias):**  
   Relying solely on smartphone-based mobility data can introduce socioeconomic bias by underrepresenting elderly or low-income citizens. By grounding our model in physical infrastructure locations, census/neighborhood demographics, and pedestrian walking thresholds (500 m / 1000 m), the system promotes equitable planning for vulnerable groups.

---

## 5. Mini-World Definition & Requirements – I

### 5.1. Mini-World Definition
The mini-world encompasses the public transportation infrastructure, pedestrian road network, administrative neighborhoods, and land-use zones within the **Çankaya district of Ankara, Türkiye**. 
* **Transit Stops & Stations:** Categorized into urban rail stations (metro, tramway, commuter rail) and bus stops, each defined by point geometry, capacity type, and accessibility features (e.g., wheelchair/elevator access).
* **Transit Lines:** Routes connecting ordered sequences of stops with specific operational frequencies.
* **Neighborhoods (Mahalleler) & Land Use:** Polygon features storing population counts, vulnerable population ratios, and CORINE urban fabric classifications.
* **Accessibility Assessments:** Analytical records linking neighborhoods and stops to evaluate coverage gaps.

### 5.2. Initial System Requirements (Requirements – I)
* **REQ-1 (Spatial Reference System):** All spatial entities shall be stored using a standardized Coordinate Reference System (**WGS 84 / EPSG:4326** for storage and **TUREF / TM30 – EPSG:5254** for accurate metric distance/area calculations in Ankara).
* **REQ-2 (Multi-Modal Representation):** The database shall distinguish between high-capacity urban rail stations (1000 m service threshold) and low-capacity bus stops (500 m service threshold).
* **REQ-3 (Barrier-Free Accessibility):** The system shall track disability access attributes (e.g., ramps, elevators, tactile paving) per station to support SDG Indicator 11.2.1.
* **REQ-4 (Spatial Querying):** The system shall support proximity queries (`ST_DWithin`), buffer generation (`ST_Buffer`), and polygon overlay intersections (`ST_Intersection`) between transit service areas and residential neighborhoods.
* **REQ-5 (Scalability & Synthetic Data):** Each core entity table shall support at least 200 records alongside real-life OSM and CORINE datasets.

---

## 6. Stakeholders (Actors) and System Services (Week 2)

The proposed geospatial database and decision-support system serves four primary stakeholder groups:

| Stakeholder / Actor | Role in the System | How the System Serves Them |
| :--- | :--- | :--- |
| **Urban & Transportation Planners (Ankara Metropolitan Municipality)** | Primary Decision Makers | Identifies "transit deserts" using spatial buffer intersections, evaluates neighborhood-level SDG 11.2.1 scores, and prioritizes new feeder bus routes or micromobility hubs. |
| **Public Transit Operators (EGO General Directorate)** | Operational Managers | Analyzes station-level service capacity, route overlap, and transfer connectivity between urban rail systems (metro, tram, commuter rail) and feeder buses. |
| **Citizens & Vulnerable Commuters (Elderly, Disabled, Low-Income)** | End Beneficiaries | Benefits from barrier-free route planning queries (stations equipped with elevators, ramps, and tactile paving) and improved walking-distance accessibility. |
| **GIS & Database Administrators** | System Maintainers | Manages spatial ETL pipelines (OpenStreetMap & CORINE ingestion), maintains topology/CRS integrity (EPSG:4326 & EPSG:5254), and optimizes PostGIS spatial indexes. |

---

## 7. Detailed System Requirements (Requirements – II)

### 7.1. Functional Requirements
* **FR-1 (Catchment Area Generation):** The system shall generate metric walking-distance buffers (`500 m` for bus stops, `1000 m` for urban rail stations) around transit points.
* **FR-2 (Population & Land-Use Overlay):** The system shall intersect transit catchment polygons with residential CORINE land-use zones and neighborhood boundaries to compute served vs. unserved population ratios (SDG Indicator 11.2.1).
* **FR-3 (Barrier-Free Filtering):** Users and planners shall be able to filter transit stations by wheelchair accessibility (`has_elevator`, `has_ramp`) and calculate inclusive accessibility scores.
* **FR-4 (Multi-Modal Transfer Analysis):** The system shall identify bus stops located within `250 m` of urban rail stations to evaluate intermodal feeder integration.
* **FR-5 (Transit Desert Ranking):** The system shall compute a *Transit Accessibility Index* per neighborhood to rank underserved regions.

### 7.2. Non-Functional & Spatial Database Requirements
* **NFR-1 (Spatial Indexing):** All geometry columns shall utilize GiST (`Generalized Search Tree`) spatial indexes to ensure sub-second query execution.
* **NFR-2 (Topological & Referential Integrity):** Primary/foreign key constraints and `ST_IsValid` geometry checks shall prevent orphan records or invalid polygons.
* **NFR-3 (Data Volume Compliance):** Each core relational table shall store at least `200` records combining real-life datasets (OSM, CORINE) and realistic synthetic records.

---

## 8. Entity–Relationship (ER) Diagram

The database schema consists of **six core entities** (`NEIGHBORHOOD`, `LAND_USE_ZONE`, `TRANSIT_STATION`, `TRANSIT_LINE`, `LINE_STOP`, and `ACCESSIBILITY_REPORT`) designed to support multi-modal spatial queries.

```mermaid
erDiagram
    NEIGHBORHOOD ||--o{ LAND_USE_ZONE : "contains"
    NEIGHBORHOOD ||--o{ TRANSIT_STATION : "hosts"
    NEIGHBORHOOD ||--o{ ACCESSIBILITY_REPORT : "evaluated_in"
    TRANSIT_STATION ||--o{ LINE_STOP : "served_by"
    TRANSIT_LINE ||--o{ LINE_STOP : "includes"

    NEIGHBORHOOD {
        int neighborhood_id PK
        string name
        int total_population
        float vulnerable_pop_ratio
        float area_sqkm
        geometry geom "Polygon (EPSG:5254)"
    }

    LAND_USE_ZONE {
        int zone_id PK
        int neighborhood_id FK
        string corine_code
        string land_use_class
        float residential_density
        geometry geom "Polygon (EPSG:5254)"
    }

    TRANSIT_STATION {
        int station_id PK
        int neighborhood_id FK
        string station_name
        string mode_type "Metro, Tram, CommuterRail, Bus"
        int buffer_radius_m "1000 or 500"
        boolean has_elevator
        boolean has_ramp
        geometry geom "Point (EPSG:5254)"
    }

    TRANSIT_LINE {
        int line_id PK
        string line_code
        string line_name
        string operator_name
        int headway_minutes
    }

    LINE_STOP {
        int line_stop_id PK
        int line_id FK
        int station_id FK
        int stop_sequence
        float dist_from_start_m
    }

    ACCESSIBILITY_REPORT {
        int report_id PK
        int neighborhood_id FK
        date assessment_date
        float sdg_11_2_1_coverage_pct
        float accessibility_index
        string desert_status "Critical, Moderate, Optimal"
    }

## Project Schedule & Milestones
- [x] **Week 1 (8 Dec 2026):** GitHub repository setup, UN SDG linkage, Literature review, Legal/Ethical analysis, Mini-world & Requirements – I.
- [x] **Week 2 (15 Dec 2026):** Requirements – II, Actors/Stakeholders, ER Diagram (5+ entities), and 3 UML Diagrams (Class, Use-Case, Sequence).
- [ ] **Week 3 (22 Dec 2026):** PostgreSQL/PostGIS database realization (200+ rows/table) and 5+ spatial SQL queries.
- [ ] **Week 4 (27 Dec 2026):** Final Report submission (max 10 pages) on HADI.
