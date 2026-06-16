ETL POC: Insurance Data Warehouse

Overview
- Simple batch ETL proof-of-concept that loads CSV source files into Postgres staging, transforms into a dimensional warehouse, and supports incremental refresh.

Defaults (changeable)
- Postgres: host `localhost`, port `5432`, database `insurance_poc`, user `postgres`, password `postgres`
- Source CSV folder: `C:\Users\<you>\Desktop\etl_sources` (script uses current user's Desktop path)

Files
- `scripts/generate_sample_data.py`: generates sample CSVs in the source folder.
- `sql/schema_staging.sql`: creates `staging`, `dw`, and `etl` schemas and tables.
- `sql/transform.sql`: SQL to load/merge staging into the warehouse.
- `scripts/load_etl.ps1`: PowerShell runner that executes schema creation, copies CSVs into staging using `psql \copy`, and runs transforms.

Quick start
1. Generate sample CSVs:

```powershell
python scripts/generate_sample_data.py
```

2. Run ETL (requires `psql` in PATH):

```powershell
.\\scripts\\load_etl.ps1
```

3. Inspect database with DBeaver (connect to `insurance_poc`).

Power BI
- Power BI Desktop not provided. See `POWER_BI_INSTRUCTIONS.md` for step-by-step guidance to connect to Postgres and build visuals.
