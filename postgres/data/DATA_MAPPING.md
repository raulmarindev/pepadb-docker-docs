# Data Mapping: Current → New Schema

## **Current Data Structure → New Structure**

### **1. Current `sites.csv` → New `full_joint.csv` (partial)**

```
Current: id, site
New: id_site, Site (+ 23 additional fields)
```

- **Mapping**: `id` → `id_site`, `site` → `Site`
- **New fields**: Added structure info, coordinates, administrative data, dating info

### **2. Current `structures.csv` → New `full_joint.csv` (partial)**

```
Current: id, id_site, structure, country, adm1, adm2, millennium, struc_type, x_coord, y_coord
New: Combined into full_joint with sites data
```

- **Mapping**:
  - `id` → `id_structure`
  - `structure` → `Structure`
  - `country` → `Admin0`
  - `adm1` → `admin1`
  - `adm2` → `admin2`
  - `x_coord, y_coord` → `x_coord, y_coord`
  - `millennium` → `SPD` (date range)
  - `struc_type` → `Type`

### **3. Current `records.csv` → New `recsha.csv` (expanded)**

```
Current: id_inv, id_structure, type, raw_material (4 fields)
New: 32 detailed fields including measurements, provenance, decoration
```

- **Mapping**:
  - `id_inv` → `id_inv`
  - `id_structure` → `id_structure.x`
  - `type` → `type`
  - `raw_material` → `raw.material`
- **New fields**: Added museum data, measurements, decoration, provenance, etc.

### **4. New Tables (No Current Equivalent)**

- **`context.csv`**: New archaeological context layer
- **`radiocarbon.csv`**: New dating data
- **`xrf.csv`**: New elemental analysis data

## **Relationship Changes**

### **Old Hierarchy:**

```
sites (1:M) structures (1:M) records
```

### **New Hierarchy:**

```
full_joint (site+structure) (1:M) context (1:M) recsha (artifacts)
                                              (1:M) radiocarbon
                                              (1:M) xrf
```

## **Key Differences**

1. **Combined Tables**: Sites + Structures → `full_joint`
2. **New Context Layer**: Added archaeological context between structures and artifacts
3. **Expanded Artifacts**: Simple records → Detailed `recsha` with 32 fields
4. **New Analytics**: Added radiocarbon dating and XRF elemental analysis
5. **Better Relationships**: Clear hierarchy with proper foreign keys

## **Data Volume Comparison**

| Table       | Current Fields | New Fields                 | Complexity |
| ----------- | -------------- | -------------------------- | ---------- |
| Sites       | 2              | → Combined into full_joint | Simple     |
| Structures  | 10             | → Combined into full_joint | Simple     |
| Records     | 4              | → 32 (recsha)              | High       |
| Context     | 0              | → 9                        | Medium     |
| Radiocarbon | 0              | → 13                       | Medium     |
| XRF         | 0              | → 206 (simplified to 29)   | Very High  |

## **Implementation Notes**

- **Delimiters**: Mixed (comma for most, semicolon for radiocarbon/XRF)
- **ID Types**: Mix of numeric and string IDs
- **Geometry**: Will be calculated from x_coord, y_coord in full_joint
- **Foreign Keys**: Clear relationships through id_site → id_structure → id_context
