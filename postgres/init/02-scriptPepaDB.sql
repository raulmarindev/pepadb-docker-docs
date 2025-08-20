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
    "id_structure.x" NUMERIC,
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

-- 5. XRF TABLE (Complete elemental analysis - matching actual CSV structure)
CREATE TABLE pepadb.xrf (
    Name VARCHAR PRIMARY KEY,
    "Inv. Pieza" VARCHAR,
    Site VARCHAR,
    PK_coord VARCHAR,
    Publicada BOOLEAN,
    TIPO VARCHAR,
    "Date HALO" VARCHAR,
    "INV. HALO" VARCHAR,
    "HALO 1" VARCHAR,
    "HALO 2" VARCHAR,
    "HALO 3" VARCHAR,
    "HALO 4" VARCHAR,
    XRD_code VARCHAR,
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
    "Date XRF" VARCHAR,
    "Time" VARCHAR,
    Duration VARCHAR,
    -- Elements with error margins (using original CSV column pattern)
    Mg VARCHAR, "Mg_err" VARCHAR,
    Al VARCHAR, "Al_err" VARCHAR,
    Si VARCHAR, "Si_err" VARCHAR,
    P VARCHAR, "P_err" VARCHAR,
    S VARCHAR, "S_err" VARCHAR,
    Cl VARCHAR, "Cl_err" VARCHAR,
    Ar VARCHAR, "Ar_err" VARCHAR,
    K VARCHAR, "K_err" VARCHAR,
    Ca VARCHAR, "Ca_err" VARCHAR,
    Sc VARCHAR, "Sc_err" VARCHAR,
    Ti VARCHAR, "Ti_err" VARCHAR,
    V VARCHAR, "V_err" VARCHAR,
    Cr VARCHAR, "Cr_err" VARCHAR,
    Mn VARCHAR, "Mn_err" VARCHAR,
    Fe VARCHAR, "Fe_err" VARCHAR,
    Co VARCHAR, "Co_err" VARCHAR,
    Ni VARCHAR, "Ni_err" VARCHAR,
    Cu VARCHAR, "Cu_err" VARCHAR,
    Zn VARCHAR, "Zn_err" VARCHAR,
    Ga VARCHAR, "Ga_err" VARCHAR,
    Ge VARCHAR, "Ge_err" VARCHAR,
    "As" VARCHAR, "As_err" VARCHAR,
    Se VARCHAR, "Se_err" VARCHAR,
    Br VARCHAR, "Br_err" VARCHAR,
    Kr VARCHAR, "Kr_err" VARCHAR,
    Rb VARCHAR, "Rb_err" VARCHAR,
    Sr VARCHAR, "Sr_err" VARCHAR,
    Y VARCHAR, "Y_err" VARCHAR,
    Zr VARCHAR, "Zr_err" VARCHAR,
    Nb VARCHAR, "Nb_err" VARCHAR,
    Mo VARCHAR, "Mo_err" VARCHAR,
    Tc VARCHAR, "Tc_err" VARCHAR,
    Ru VARCHAR, "Ru_err" VARCHAR,
    Rh VARCHAR, "Rh_err" VARCHAR,
    Pd VARCHAR, "Pd_err" VARCHAR,
    Ag VARCHAR, "Ag_err" VARCHAR,
    Cd VARCHAR, "Cd_err" VARCHAR,
    "In" VARCHAR, "In_err" VARCHAR,
    Sn VARCHAR, "Sn_err" VARCHAR,
    Sb VARCHAR, "Sb_err" VARCHAR,
    Te VARCHAR, "Te_err" VARCHAR,
    I VARCHAR, "I_err" VARCHAR,
    Xe VARCHAR, "Xe_err" VARCHAR,
    Cs VARCHAR, "Cs_err" VARCHAR,
    Ba VARCHAR, "Ba_err" VARCHAR,
    La VARCHAR, "La_err" VARCHAR,
    Ce VARCHAR, "Ce_err" VARCHAR,
    Pr VARCHAR, "Pr_err" VARCHAR,
    Nd VARCHAR, "Nd_err" VARCHAR,
    Pm VARCHAR, "Pm_err" VARCHAR,
    Sm VARCHAR, "Sm_err" VARCHAR,
    Eu VARCHAR, "Eu_err" VARCHAR,
    Gd VARCHAR, "Gd_err" VARCHAR,
    Tb VARCHAR, "Tb_err" VARCHAR,
    Dy VARCHAR, "Dy_err" VARCHAR,
    Ho VARCHAR, "Ho_err" VARCHAR,
    Er VARCHAR, "Er_err" VARCHAR,
    Tm VARCHAR, "Tm_err" VARCHAR,
    Yb VARCHAR, "Yb_err" VARCHAR,
    Lu VARCHAR, "Lu_err" VARCHAR,
    Hf VARCHAR, "Hf_err" VARCHAR,
    Ta VARCHAR, "Ta_err" VARCHAR,
    W VARCHAR, "W_err" VARCHAR,
    Re VARCHAR, "Re_err" VARCHAR,
    Os VARCHAR, "Os_err" VARCHAR,
    Ir VARCHAR, "Ir_err" VARCHAR,
    Pt VARCHAR, "Pt_err" VARCHAR,
    Au VARCHAR, "Au_err" VARCHAR,
    Hg VARCHAR, "Hg_err" VARCHAR,
    Tl VARCHAR, "Tl_err" VARCHAR,
    Pb VARCHAR, "Pb_err" VARCHAR,
    Bi VARCHAR, "Bi_err" VARCHAR,
    Po VARCHAR, "Po_err" VARCHAR,
    At VARCHAR, "At_err" VARCHAR,
    Rn VARCHAR, "Rn_err" VARCHAR,
    Fr VARCHAR, "Fr_err" VARCHAR,
    Ra VARCHAR, "Ra_err" VARCHAR,
    Ac VARCHAR, "Ac_err" VARCHAR,
    Th VARCHAR, "Th_err" VARCHAR,
    Pa VARCHAR, "Pa_err" VARCHAR,
    U VARCHAR, "U_err" VARCHAR,
    "Materia Prima" VARCHAR,
    Museum VARCHAR,
    Decorated VARCHAR,
    Color VARCHAR,
    "Perforación tipo" VARCHAR,
    Alto VARCHAR,
    "Alto. Max" VARCHAR,
    "Ancho / Diam" VARCHAR,
    "Ancho min" VARCHAR,
    "Largo / Grosor" VARCHAR,
    "Diam. Perforación" VARCHAR,
    Peso VARCHAR,
    Type VARCHAR,
    L VARCHAR,
    A VARCHAR,
    B VARCHAR,
    "Fecha cuaderno" VARCHAR,
    extra_column VARCHAR  -- For the trailing column shown as "...207"
);

-- IMPORT DATA FROM CSV FILES
-- Import full_joint data
COPY pepadb.full_joint(id_site, id_structure, id_context, id_oficial, Site, Structure, Context, Admin0, admin1, admin2, admin3, x_coord, y_coord, SPD, Type, Subtype, Colective, MNI, C14, Geom, URL, Informes, "Observaciones.al.contexto.de.los.materiales", "Observaciones.adorno.personal")
FROM '/docker-entrypoint-initdb.d/data/quoted_fulljoint.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    NULL '',
    ENCODING 'UTF8',
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import context data
COPY pepadb.context(id_context, id_site, id_structure, Nombre, Contexto, NMI_context, Sexo, Edad, Observaciones)
FROM '/docker-entrypoint-initdb.d/data/quoted_context.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    NULL '',
    ENCODING 'UTF8',
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import radiocarbon data (tab delimiter)
COPY pepadb.radiocarbon(id_radiocarbon, id_site, id_structure, id_context, "C14-BP", "C14-SD", "TL-BP", "TL-SD", "TL-PUB_YEAR", RANGE, mat, taxa, Context)
FROM '/docker-entrypoint-initdb.d/data/quoted_radiocarbon.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    NULL '',
    ENCODING 'UTF8',
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import recsha data (tab delimiter)
COPY pepadb.recsha(id_inv, "id_museum.x", "Structure.x", "id_structure.x", id_site, id_context, published, type, "raw.material", "raw.category", museum, Amber_provenance, "elephas.taxa", Shell_type, Shell_taxa, decorated, Coated, Thermoalteration, colour, "perf.type", "height.max", "height.min", "width.max", "width.min", "perf.diam.", weight, depth, shape, L, a, b)
FROM '/docker-entrypoint-initdb.d/data/quoted_recsha.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    NULL 'NA',
    ENCODING 'UTF8',
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- Import XRF data (tab delimiter)
COPY pepadb.xrf(Name, "Inv. Pieza", Site, PK_coord, Publicada, TIPO, "Date HALO", "INV. HALO", "HALO 1", "HALO 2", "HALO 3", "HALO 4", XRD_code, XRD_path, XRD_MIN_, XRD_MIN_2, XRD_MIN_3, "Group", Subgroup, "Hey's CIM", Grupo_min, Raman, ID_XMET, Method, "Date XRF", "Time", Duration, Mg, "Mg_err", Al, "Al_err", Si, "Si_err", P, "P_err", S, "S_err", Cl, "Cl_err", Ar, "Ar_err", K, "K_err", Ca, "Ca_err", Sc, "Sc_err", Ti, "Ti_err", V, "V_err", Cr, "Cr_err", Mn, "Mn_err", Fe, "Fe_err", Co, "Co_err", Ni, "Ni_err", Cu, "Cu_err", Zn, "Zn_err", Ga, "Ga_err", Ge, "Ge_err", "As", "As_err", Se, "Se_err", Br, "Br_err", Kr, "Kr_err", Rb, "Rb_err", Sr, "Sr_err", Y, "Y_err", Zr, "Zr_err", Nb, "Nb_err", Mo, "Mo_err", Tc, "Tc_err", Ru, "Ru_err", Rh, "Rh_err", Pd, "Pd_err", Ag, "Ag_err", Cd, "Cd_err", "In", "In_err", Sn, "Sn_err", Sb, "Sb_err", Te, "Te_err", I, "I_err", Xe, "Xe_err", Cs, "Cs_err", Ba, "Ba_err", La, "La_err", Ce, "Ce_err", Pr, "Pr_err", Nd, "Nd_err", Pm, "Pm_err", Sm, "Sm_err", Eu, "Eu_err", Gd, "Gd_err", Tb, "Tb_err", Dy, "Dy_err", Ho, "Ho_err", Er, "Er_err", Tm, "Tm_err", Yb, "Yb_err", Lu, "Lu_err", Hf, "Hf_err", Ta, "Ta_err", W, "W_err", Re, "Re_err", Os, "Os_err", Ir, "Ir_err", Pt, "Pt_err", Au, "Au_err", Hg, "Hg_err", Tl, "Tl_err", Pb, "Pb_err", Bi, "Bi_err", Po, "Po_err", At, "At_err", Rn, "Rn_err", Fr, "Fr_err", Ra, "Ra_err", Ac, "Ac_err", Th, "Th_err", Pa, "Pa_err", U, "U_err", "Materia Prima", Museum, Decorated, Color, "Perforación tipo", Alto, "Alto. Max", "Ancho / Diam", "Ancho min", "Largo / Grosor", "Diam. Perforación", Peso, Type, L, A, B, "Fecha cuaderno", extra_column)
FROM '/docker-entrypoint-initdb.d/data/quoted_XRF.csv'
WITH (
    DELIMITER E'\t',
    FORMAT csv,
    HEADER true,
    NULL 'NA',
    ENCODING 'UTF8',
    ON_ERROR ignore,
    LOG_VERBOSITY verbose
);

-- POPULATE GEOMETRY COLUMN
-- Create PostGIS points from coordinates in full_joint
UPDATE pepadb.full_joint
SET geom_point = ST_SetSRID(ST_MakePoint(x_coord, y_coord), 4326)
WHERE x_coord IS NOT NULL AND y_coord IS NOT NULL;

-- ADD FOREIGN KEY RELATIONSHIPS (Fixed for composite unique constraints)
-- Context references full_joint using (id_site, id_structure)
-- ALTER TABLE pepadb.context
-- ADD CONSTRAINT fk_context_site_structure
-- FOREIGN KEY (id_site, id_structure, id_context)
-- REFERENCES pepadb.full_joint (id_site, id_structure, id_context);

-- -- Radiocarbon references full_joint using full composite key (id_site, id_structure, id_context)
-- ALTER TABLE pepadb.radiocarbon
-- ADD CONSTRAINT fk_radiocarbon_full_joint
-- FOREIGN KEY (id_site, id_structure, id_context)
-- REFERENCES pepadb.full_joint (id_site, id_structure, id_context);

-- -- Radiocarbon also references context table
-- ALTER TABLE pepadb.radiocarbon
-- ADD CONSTRAINT fk_radiocarbon_context
-- FOREIGN KEY (id_context)
-- REFERENCES pepadb.context (id_context);

-- -- Recsha references full_joint using (id_site, id_structure) - assuming id_structure.x maps to id_structure
-- -- Note: We'll use id_structure.x field since that's what recsha has
-- ALTER TABLE pepadb.recsha
-- ADD CONSTRAINT fk_recsha_site_structure
-- FOREIGN KEY (id_site, "id_structure.x")
-- REFERENCES pepadb.full_joint (id_site, id_structure);

-- -- Recsha references context using id_context
-- ALTER TABLE pepadb.recsha
-- ADD CONSTRAINT fk_recsha_context
-- FOREIGN KEY (id_context)
-- REFERENCES pepadb.context (id_context);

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
-- 1. CONTINGENCY TABLE (for GeoViewer) - converted to optimized view with case-insensitive material matching
DROP TABLE IF EXISTS pepadb.contingency_table;

-- Create performance indexes for the view
CREATE INDEX IF NOT EXISTS idx_full_joint_site_structure ON pepadb.full_joint(id_site, id_structure);
CREATE INDEX IF NOT EXISTS idx_full_joint_geom_point ON pepadb.full_joint USING GIST(geom_point);
CREATE INDEX IF NOT EXISTS idx_recsha_site_structure ON pepadb.recsha(id_site, "id_structure.x");
CREATE INDEX IF NOT EXISTS idx_recsha_raw_material_upper ON pepadb.recsha(UPPER("raw.material"));

-- Create optimized view with case-insensitive material matching
CREATE VIEW pepadb.contingency_table AS 
SELECT
    fj.id_structure as id,                    -- Structure ID
    fj.Structure as structure,                -- Structure name
    fj.Admin0 as country,                     -- Country  
    fj.admin1,                                -- Administrative level 1
    fj.admin2,                                -- Administrative level 2
    fj.SPD as millennium,                     -- Millennium
    fj.Type as struc_type,                    -- Structure type
    -- Use FILTER clause for better performance and case-insensitive matching
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'AMBER') AS amber,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'BONE') AS bone,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'CERAMIC') AS ceramic,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'CORAL') AS coral,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'FOSSIL') AS fossil,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'IVORY') AS ivory,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'LIGNITE') AS lignite,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'ROCK') AS rock,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'SEED') AS seed,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'SHELL') AS shell,
    COUNT(*) FILTER (WHERE UPPER(r."raw.material") = 'WOOD') AS wood,
    COUNT(r.id_inv) AS n_items,               -- Count only non-null artifacts
    fj.geom_point as geom                     -- Geometry
FROM pepadb.full_joint fj
LEFT JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r."id_structure.x"
GROUP BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.SPD, fj.Type, fj.geom_point;

-- Drop current database_table
DROP TABLE IF EXISTS pepadb.database_table;

-- Recreate with EXACT old structure and column order
CREATE TABLE pepadb.database_table AS (
SELECT 
    fj.id_structure as id,                    -- 1. OLD: id (structure ID)
    fj.Structure as structure,                -- 2. OLD: structure  
    fj.Admin0 as country,                     -- 3. OLD: country
    fj.admin1,                                -- 4. OLD: adm1
    fj.admin2,                                -- 5. OLD: adm2  
    fj.Type as struc_type,                    -- 6. OLD: struc_type
    fj.SPD as millennium,                     -- 7. OLD: millennium
    r.type,                                   -- 8. OLD: type
    r."raw.material" as raw_material,         -- 9. OLD: raw_material
    COUNT(r."raw.material") as n_items        -- 10. OLD: n_items (same count method)
FROM pepadb.full_joint fj
LEFT JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r."id_structure.x"
WHERE r.id_inv IS NOT NULL
GROUP BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r."raw.material"
ORDER BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r."raw.material"
);

CREATE OR REPLACE FUNCTION pepadb.get_frequency_table() 
RETURNS text AS $$
DECLARE
    result text;
BEGIN
    -- Set client encoding to UTF8 to ensure proper character handling
    PERFORM set_config('client_encoding', 'UTF8', false);
    
    SELECT json_agg(row_to_json(database_table))::text INTO result
        FROM pepadb.database_table
    WHERE database_table.id IS NOT NULL;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql 
SET client_encoding = 'UTF8';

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

-- Test the new contingency_table view performance and data integrity
SELECT 'Contingency View Check' as test_name,
       COUNT(*) as total_structures,
       SUM(n_items) as total_artifacts,
       COUNT(CASE WHEN geom IS NOT NULL THEN 1 END) as structures_with_geometry,
       SUM(amber + bone + ceramic + coral + fossil + ivory + lignite + rock + seed + shell + wood) as material_count_sum
FROM pepadb.contingency_table;

-- Check case-insensitive material matching effectiveness
SELECT 'Case Sensitivity Test' as test_name,
       COUNT(DISTINCT UPPER("raw.material")) as unique_materials_upper,
       COUNT(DISTINCT "raw.material") as unique_materials_original
FROM pepadb.recsha 
WHERE "raw.material" IS NOT NULL;