-- NEW PEPADB SCHEMA - Expanded Archaeological Database
-- This replaces the old schema with the new expanded structure

-- 1. FULL_JOINT TABLE (Combined sites + structures)
CREATE TABLE pepadb.full_joint (
    id SERIAL PRIMARY KEY,
    id_site NUMERIC,
    id_structure NUMERIC,
    id_context NUMERIC,
    id_oficial VARCHAR,
    Site VARCHAR,
    Structure VARCHAR,
    Context VARCHAR,
    Admin0 VARCHAR,
    admin1 VARCHAR,
    admin2 VARCHAR,
    admin3 VARCHAR,
    x_coord NUMERIC,
    y_coord NUMERIC,
    SPD VARCHAR,
    Type VARCHAR,
    Subtype VARCHAR,
    Colective BOOLEAN,
    MNI NUMERIC,
    C14 BOOLEAN,
    Geom VARCHAR,
    URL VARCHAR,
    Informes VARCHAR,
    "Observaciones.al.contexto.de.los.materiales" VARCHAR,
    "Observaciones.adorno.personal" VARCHAR,
    UNIQUE(id_site, id_structure, id_context)
);

-- Add geometry column after table creation
ALTER TABLE pepadb.full_joint ADD COLUMN geom_point GEOMETRY(Point, 4326);

-- 2. CONTEXT TABLE (Archaeological contexts)
CREATE TABLE pepadb.context (
    id_context NUMERIC PRIMARY KEY,
    id_site NUMERIC,
    id_structure NUMERIC,
    Nombre VARCHAR,
    Contexto VARCHAR,
    NMI_context NUMERIC,
    Sexo VARCHAR,
    Edad VARCHAR,
    Observaciones VARCHAR
);

-- 3. RADIOCARBON TABLE (Dating data)
CREATE TABLE pepadb.radiocarbon (
    id_radiocarbon VARCHAR PRIMARY KEY,
    id_site NUMERIC,
    id_structure NUMERIC,
    id_context NUMERIC,
    "C14-BP" NUMERIC,
    "C14-SD" NUMERIC,
    "TL-BP" NUMERIC,
    "TL-SD" NUMERIC,
    "TL-PUB_YEAR" NUMERIC,
    RANGE VARCHAR,
    mat VARCHAR,
    taxa VARCHAR,
    Context VARCHAR
);

-- 4. RECSHA TABLE (Detailed artifact records)
CREATE TABLE pepadb.recsha (
    id SERIAL PRIMARY KEY,
    id_inv VARCHAR,
    "id_museum.x" VARCHAR,
    "Structure.x" VARCHAR,
    "id_structure.x" VARCHAR,
    id_site NUMERIC,
    id_context NUMERIC,
    published BOOLEAN,
    type VARCHAR,
    "raw.material" VARCHAR,
    "raw.category" VARCHAR,
    museum VARCHAR,
    Amber_provenance VARCHAR,
    "elephas.taxa" VARCHAR,
    Shell_type VARCHAR,
    Shell_taxa VARCHAR,
    decorated BOOLEAN,
    Coated BOOLEAN,
    Thermoalteration BOOLEAN,
    colour VARCHAR,
    "perf.type" VARCHAR,
    "height.max" NUMERIC,
    "height.min" NUMERIC,
    "width.max" NUMERIC,
    "width.min" NUMERIC,
    "perf.diam." NUMERIC,
    weight NUMERIC,
    depth NUMERIC,
    shape VARCHAR,
    L NUMERIC,
    a NUMERIC,
    b NUMERIC,
    UNIQUE(id_inv, id_site, id_context)
);

-- 5. XRF TABLE (Complete elemental analysis - 206 columns)
CREATE TABLE pepadb.xrf (
    Name NUMERIC PRIMARY KEY,
    "Inv. Pieza" NUMERIC,
    Site VARCHAR,
    PK_coord NUMERIC,
    Publicada BOOLEAN,
    TIPO VARCHAR,
    "Date HALO" DATE,
    "INV. HALO" VARCHAR,
    "HALO 1" VARCHAR,
    "HALO 2" VARCHAR,
    "HALO 3" VARCHAR,
    "HALO 4" VARCHAR,
    XRD_code NUMERIC,
    XRD_path VARCHAR,
    XRD_MIN_ VARCHAR,
    XRD_MIN_2 VARCHAR,
    XRD_MIN_3 VARCHAR,
    "Group" VARCHAR,
    Subgroup VARCHAR,
    "Hey's CIM" VARCHAR,
    Grupo_min VARCHAR,
    Raman VARCHAR,
    ID_XMET VARCHAR,
    Method VARCHAR,
    "Date XRF" DATE,
    "Time" TIME,
    Duration NUMERIC,
    Mg NUMERIC, "Mg_err" NUMERIC,
    Al NUMERIC, "Al_err" NUMERIC,
    Si NUMERIC, "Si_err" NUMERIC,
    P NUMERIC, "P_err" NUMERIC,
    S NUMERIC, "S_err" NUMERIC,
    Cl NUMERIC, "Cl_err" NUMERIC,
    Ar NUMERIC, "Ar_err" NUMERIC,
    K NUMERIC, "K_err" NUMERIC,
    Ca NUMERIC, "Ca_err" NUMERIC,
    Sc NUMERIC, "Sc_err" NUMERIC,
    Ti NUMERIC, "Ti_err" NUMERIC,
    V NUMERIC, "V_err" NUMERIC,
    Cr NUMERIC, "Cr_err" NUMERIC,
    Mn NUMERIC, "Mn_err" NUMERIC,
    Fe NUMERIC, "Fe_err" NUMERIC,
    Co NUMERIC, "Co_err" NUMERIC,
    Ni NUMERIC, "Ni_err" NUMERIC,
    Cu NUMERIC, "Cu_err" NUMERIC,
    Zn NUMERIC, "Zn_err" NUMERIC,
    Ga NUMERIC, "Ga_err" NUMERIC,
    Ge NUMERIC, "Ge_err" NUMERIC,
    "As" NUMERIC, "As_err" NUMERIC,
    Se NUMERIC, "Se_err" NUMERIC,
    Br NUMERIC, "Br_err" NUMERIC,
    Kr NUMERIC, "Kr_err" NUMERIC,
    Rb NUMERIC, "Rb_err" NUMERIC,
    Sr NUMERIC, "Sr_err" NUMERIC,
    Y NUMERIC, "Y_err" NUMERIC,
    Zr NUMERIC, "Zr_err" NUMERIC,
    Nb NUMERIC, "Nb_err" NUMERIC,
    Mo NUMERIC, "Mo_err" NUMERIC,
    Tc NUMERIC, "Tc_err" NUMERIC,
    Ru NUMERIC, "Ru_err" NUMERIC,
    Rh NUMERIC, "Rh_err" NUMERIC,
    Pd NUMERIC, "Pd_err" NUMERIC,
    Ag NUMERIC, "Ag_err" NUMERIC,
    Cd NUMERIC, "Cd_err" NUMERIC,
    "In" NUMERIC, "In_err" NUMERIC,
    Sn NUMERIC, "Sn_err" NUMERIC,
    Sb NUMERIC, "Sb_err" NUMERIC,
    Te NUMERIC, "Te_err" NUMERIC,
    I NUMERIC, "I_err" NUMERIC,
    Xe NUMERIC, "Xe_err" NUMERIC,
    Cs NUMERIC, "Cs_err" NUMERIC,
    Ba NUMERIC, "Ba_err" NUMERIC,
    La NUMERIC, "La_err" NUMERIC,
    Ce NUMERIC, "Ce_err" NUMERIC,
    Pr NUMERIC, "Pr_err" NUMERIC,
    Nd NUMERIC, "Nd_err" NUMERIC,
    Pm NUMERIC, "Pm_err" NUMERIC,
    Sm NUMERIC, "Sm_err" NUMERIC,
    Eu NUMERIC, "Eu_err" NUMERIC,
    Gd NUMERIC, "Gd_err" NUMERIC,
    Tb NUMERIC, "Tb_err" NUMERIC,
    Dy NUMERIC, "Dy_err" NUMERIC,
    Ho NUMERIC, "Ho_err" NUMERIC,
    Er NUMERIC, "Er_err" NUMERIC,
    Tm NUMERIC, "Tm_err" NUMERIC,
    Yb NUMERIC, "Yb_err" NUMERIC,
    Lu NUMERIC, "Lu_err" NUMERIC,
    Hf NUMERIC, "Hf_err" NUMERIC,
    Ta NUMERIC, "Ta_err" NUMERIC,
    W NUMERIC, "W_err" NUMERIC,
    Re NUMERIC, "Re_err" NUMERIC,
    Os NUMERIC, "Os_err" NUMERIC,
    Ir NUMERIC, "Ir_err" NUMERIC,
    Pt NUMERIC, "Pt_err" NUMERIC,
    Au NUMERIC, "Au_err" NUMERIC,
    Hg NUMERIC, "Hg_err" NUMERIC,
    Tl NUMERIC, "Tl_err" NUMERIC,
    Pb NUMERIC, "Pb_err" NUMERIC,
    Bi NUMERIC, "Bi_err" NUMERIC,
    Po NUMERIC, "Po_err" NUMERIC,
    At NUMERIC, "At_err" NUMERIC,
    Rn NUMERIC, "Rn_err" NUMERIC,
    Fr NUMERIC, "Fr_err" NUMERIC,
    Ra NUMERIC, "Ra_err" NUMERIC,
    Ac NUMERIC, "Ac_err" NUMERIC,
    Th NUMERIC, "Th_err" NUMERIC,
    Pa NUMERIC, "Pa_err" NUMERIC,
    U NUMERIC, "U_err" NUMERIC,
    "Materia Prima" VARCHAR,
    Museum VARCHAR,
    Decorated BOOLEAN,
    Color VARCHAR,
    "Perforación tipo" VARCHAR,
    Alto NUMERIC,
    "Alto. Max" NUMERIC,
    "Ancho / Diam" NUMERIC,
    "Ancho min" NUMERIC,
    "Largo / Grosor" NUMERIC,
    "Diam. Perforación" NUMERIC,
    Peso NUMERIC,
    Type VARCHAR,
    L NUMERIC,
    A NUMERIC,
    B NUMERIC,
    "Fecha cuaderno" DATE
);

-- IMPORT DATA FROM CSV FILES
-- Import full_joint data
COPY pepadb.full_joint(id_site, id_structure, id_context, id_oficial, Site, Structure, Context, Admin0, admin1, admin2, admin3, x_coord, y_coord, SPD, Type, Subtype, Colective, MNI, C14, Geom, URL, Informes, "Observaciones.al.contexto.de.los.materiales", "Observaciones.adorno.personal")
FROM '/docker-entrypoint-initdb.d/data/new/examples/cleaned/quoted_fulljoint.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import context data
COPY pepadb.context(id_context, id_site, id_structure, Nombre, Contexto, NMI_context, Sexo, Edad, Observaciones)
FROM '/docker-entrypoint-initdb.d/data/new/examples/cleaned/quoted_context.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import radiocarbon data (tab delimiter)
-- COPY pepadb.radiocarbon(id_radiocarbon, id_site, id_structure, id_context, "C14-BP", "C14-SD", "TL-BP", "TL-SD", "TL-PUB_YEAR", RANGE, mat, taxa, Context)
-- FROM '/docker-entrypoint-initdb.d/data/new/examples/cleaned/quoted_radiocarbon.csv'
-- WITH (
--     DELIMITER E'\t',
--     FORMAT csv,
--     HEADER true,
--     ON_ERROR ignore,
--     LOG_VERBOSITY verbose
-- );

-- Import recsha data (tab delimiter)
COPY pepadb.recsha(id_inv, "id_museum.x", "Structure.x", "id_structure.x", id_site, id_context, published, type, "raw.material", "raw.category", museum, Amber_provenance, "elephas.taxa", Shell_type, Shell_taxa, decorated, Coated, Thermoalteration, colour, "perf.type", "height.max", "height.min", "width.max", "width.min", "perf.diam.", weight, depth, shape, L, a, b)
FROM '/docker-entrypoint-initdb.d/data/new/examples/cleaned/quoted_recsha.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    NULL 'NA',
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import XRF data (COMMENTED OUT - waiting for customer data)
-- COPY pepadb.xrf(Name, "Inv. Pieza", Site, PK_coord, Publicada, TIPO, Method, "Date XRF", Mg, Al, Si, P, S, Cl, K, Ca, Ti, V, Cr, Mn, Fe, Co, Ni, Cu, Zn, Sr, Ba, Pb, "Materia Prima", Museum, Decorated, Color, Type)
-- FROM '/docker-entrypoint-initdb.d/data/xrf.csv'
-- DELIMITER ';'
-- CSV HEADER;

-- POPULATE GEOMETRY COLUMN
-- Create PostGIS points from coordinates in full_joint
UPDATE pepadb.full_joint
SET geom_point = ST_SetSRID(ST_MakePoint(x_coord, y_coord), 4326)
WHERE x_coord IS NOT NULL AND y_coord IS NOT NULL;

-- ADD FOREIGN KEY RELATIONSHIPS (Fixed for composite unique constraints)
-- Context references full_joint using (id_site, id_structure)
ALTER TABLE pepadb.context
ADD CONSTRAINT fk_context_site_structure
FOREIGN KEY (id_site, id_structure, id_context)
REFERENCES pepadb.full_joint (id_site, id_structure, id_context);

-- Radiocarbon references full_joint using full composite key (id_site, id_structure, id_context)
ALTER TABLE pepadb.radiocarbon
ADD CONSTRAINT fk_radiocarbon_full_joint
FOREIGN KEY (id_site, id_structure, id_context)
REFERENCES pepadb.full_joint (id_site, id_structure, id_context);

-- Radiocarbon also references context table
ALTER TABLE pepadb.radiocarbon
ADD CONSTRAINT fk_radiocarbon_context
FOREIGN KEY (id_context)
REFERENCES pepadb.context (id_context);

-- Recsha references full_joint using (id_site, id_structure) - assuming id_structure.x maps to id_structure
-- Note: We'll use id_structure.x field since that's what recsha has
ALTER TABLE pepadb.recsha
ADD CONSTRAINT fk_recsha_site_structure
FOREIGN KEY (id_site, "id_structure.x")
REFERENCES pepadb.full_joint (id_site, id_structure);

-- Recsha references context using id_context
ALTER TABLE pepadb.recsha
ADD CONSTRAINT fk_recsha_context
FOREIGN KEY (id_context)
REFERENCES pepadb.context (id_context);

-- XRF references recsha using unique id_inv (when XRF data available)
-- ALTER TABLE pepadb.xrf
-- ADD CONSTRAINT fk_xrf_artifact
-- FOREIGN KEY ("Inv. Pieza")
-- REFERENCES pepadb.recsha (id_inv);

-- VERIFY DATA IMPORT
SELECT 'full_joint' as table_name, COUNT(*) as record_count FROM pepadb.full_joint
UNION ALL
SELECT 'context' as table_name, COUNT(*) as record_count FROM pepadb.context
UNION ALL
SELECT 'radiocarbon' as table_name, COUNT(*) as record_count FROM pepadb.radiocarbon
UNION ALL
SELECT 'recsha' as table_name, COUNT(*) as record_count FROM pepadb.recsha
UNION ALL
SELECT 'xrf' as table_name, COUNT(*) as record_count FROM pepadb.xrf;

-- CREATE DERIVED TABLES FOR WEB APPLICATIONS
-- 1. CONTINGENCY TABLE (for GeoViewer) - adapted to new structure
CREATE TABLE pepadb.contingency_table AS 
SELECT
    fj.id_site,
    fj.Site,
    fj.Structure,
    fj.Admin0 as country,
    fj.admin1,
    fj.admin2,
    fj.SPD as millennium,
    fj.Type as struc_type,
    COUNT(CASE WHEN r."raw.material" = 'Amber' THEN 1 END) AS Amber,
    COUNT(CASE WHEN r."raw.material" = 'Bone' THEN 1 END) AS Bone,
    COUNT(CASE WHEN r."raw.material" = 'Ceramic' THEN 1 END) AS Ceramic,
    COUNT(CASE WHEN r."raw.material" = 'Coral' THEN 1 END) AS Coral,
    COUNT(CASE WHEN r."raw.material" = 'Fossil' THEN 1 END) AS Fossil,
    COUNT(CASE WHEN r."raw.material" = 'Ivory' THEN 1 END) AS Ivory,
    COUNT(CASE WHEN r."raw.material" = 'Lignite' THEN 1 END) AS Lignite,
    COUNT(CASE WHEN r."raw.material" = 'Rock' THEN 1 END) AS Rock,
    COUNT(CASE WHEN r."raw.material" = 'Seed' THEN 1 END) AS Seed,
    COUNT(CASE WHEN r."raw.material" = 'Shell' THEN 1 END) AS Shell,
    COUNT(CASE WHEN r."raw.material" = 'Wood' THEN 1 END) AS Wood,
    COUNT(r.id_inv) AS n_items,
    fj.geom_point as geom
FROM pepadb.full_joint fj
LEFT JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r."id_structure.x"
GROUP BY fj.id_site, fj.id_structure, fj.Site, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.SPD, fj.Type, fj.geom_point;

-- 2. DATABASE TABLE (for Database interface) - adapted to new structure
CREATE TABLE pepadb.database_table AS 
SELECT 
    fj.id_site,
    fj.Site,
    fj.Structure,
    fj.Admin0 as country,
    fj.admin1,
    fj.admin2,
    fj.Type as struc_type,
    fj.SPD as millennium,
    r.type,
    r."raw.material" as raw_material,
    COUNT(r.id_inv) as n_items
FROM pepadb.full_joint fj
LEFT JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r."id_structure.x"
WHERE r.id_inv IS NOT NULL
GROUP BY fj.id_site, fj.id_structure, fj.Site, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r."raw.material"
ORDER BY fj.id_site, fj.Site, fj.Structure, r.type, r."raw.material";

-- ADD PRIMARY KEYS TO DERIVED TABLES
-- Use ROW_NUMBER to create unique identifiers since id_site is not unique in full_joint
ALTER TABLE pepadb.contingency_table 
ADD COLUMN id SERIAL PRIMARY KEY;

-- Grant necessary permissions to pepadb user
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA pepadb TO pepadb; 
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA pepadb TO pepadb;

-- UPDATE THE FUNCTION FOR WEB INTERFACE
CREATE OR REPLACE FUNCTION pepadb.get_frequency_table() 
RETURNS text AS $$
BEGIN
    RETURN (
        SELECT json_agg(row_to_json(database_table))::text
        FROM pepadb.database_table
        WHERE database_table.id_site IS NOT NULL
    );
END;
$$ LANGUAGE plpgsql;

-- VERIFICATION QUERIES
-- Check relationships work with composite keys
SELECT 'Relationship Check' as test_name, 
       COUNT(DISTINCT fj.id_site) as sites,
       COUNT(DISTINCT fj.id_structure) as structures,
       COUNT(DISTINCT c.id_context) as contexts,
       COUNT(DISTINCT r.id_inv) as artifacts,
       COUNT(DISTINCT rc.id_radiocarbon) as radiocarbon_dates,
       COUNT(DISTINCT x.Name) as xrf_analyses
FROM pepadb.full_joint fj
LEFT JOIN pepadb.context c ON fj.id_site = c.id_site AND fj.id_structure = c.id_structure
LEFT JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r."id_structure.x"
LEFT JOIN pepadb.radiocarbon rc ON fj.id_site = rc.id_site AND fj.id_structure = rc.id_structure AND fj.id_context = rc.id_context
LEFT JOIN pepadb.xrf x ON r.id_inv = x."Inv. Pieza";

-- Check geometry creation
SELECT 'Geometry Check' as test_name,
       COUNT(*) as total_sites,
       COUNT(geom_point) as sites_with_geometry
FROM pepadb.full_joint;