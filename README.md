# Lion Parcel – Hourly ETL Pipeline

## Overview

This project demonstrates an hourly ETL pipeline that extracts retail transaction records from a PostgreSQL source database and loads them into a PostgreSQL data warehouse (DWH).

Apache Airflow orchestrates the pipeline, while Python and psycopg2 handle the extraction, transformation and loading operations.

The project uses synthetic data for demonstration purposes.

## Architecture

The application runs using Docker Compose.

Components:

- **Apache Airflow 3.4.1** – workflow orchestration.
- **PostgreSQL 16** – source database, DWH and Airflow metadata database.
- **Python** – ETL execution runtime included in the Airflow image.
- **psycopg2** – PostgreSQL database adapter for Python.
- **Docker Compose** – container orchestration.

The pipeline consists of:

1. Source database: `lion_source`
2. Source table: `retail_transactions`
3. Destination database: `lion_dwh`
4. Destination table: `fact_retail_transactions`

## Project structure

```text
airflow/
├── .env.example
├── .gitignore
├── compose.yaml
├── README.md
├── config/
├── dags/
│   └── retail_transactions_dag.py
├── database/
│   └── init/
│       ├── 01-init-databases.sql
│       └── 02-seed-source.sql
├── etl/
│   ├── __init__.py
│   ├── database.py
│   └── retail_transactions.py
└── plugins/
```

## ETL workflow

The DAG is named `retail_transactions_hourly`.

Schedule: `0 * * * *` (every hour, at minute zero).

The DAG uses:
- LocalExecutor
- Two retries
- Five-minute retry delay
- Catch-up disabled

The ETL process:

1. Connects to `lion_source`.
2. Extracts all records from `retail_transactions`.
3. Connects to `lion_dwh`.
4. Inserts new records into `fact_retail_transactions`.
5. Updates existing records when their primary key already exists.
6. Commits the transaction.

### Upsert strategy

The pipeline uses PostgreSQL `INSERT ... ON CONFLICT (id) DO UPDATE`.

This prevents duplicate records when the pipeline runs repeatedly.

The current implementation performs a full-table extraction on every run. It is suitable for the supplied demonstration dataset but would need incremental extraction or change data capture for larger production datasets.

### Soft-delete handling

The source table includes a nullable `deleted_at` column.

Records are not physically deleted. When a source record is soft-deleted, its `deleted_at` value is propagated to the DWH through the upsert operation.

The DWH also includes `dw_loaded_at` to record when a row was last loaded.

## Database initialisation

The PostgreSQL container automatically executes SQL scripts from `database/init/` when its data directory is first initialised.

Scripts execute in alphabetical order:

1. `01-init-databases.sql` creates the source and DWH databases and tables.
2. `02-seed-source.sql` inserts 100 synthetic source transactions.

The sample dataset contains:
- 100 transaction records
- 30 unique customers
- 5 soft-deleted records

**Important:** PostgreSQL Docker initialisation scripts execute only when the data directory is empty. They are not rerun on an existing database volume.

## Prerequisites

- Docker Desktop
- Docker Compose
- Git

## Configuration

Clone the repository and enter its directory.

Copy the environment template:

```bash
cp .env.example .env
```

Generate a Fernet key:

```bash
docker run --rm apache/airflow:3.4.1 python -c \
"from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

Generate random secrets:

```bash
openssl rand -hex 32
```

Set the generated values in `.env`:

- `FERNET_KEY`: generated Fernet key
- `AIRFLOW_SECRET_KEY`: random secret
- `JWT_SECRET`: random secret
- `DB_PASSWORD`: database password of your choice

Use the same `DB_PASSWORD` for the PostgreSQL and ETL connections.

Never commit `.env` or publish actual credentials.

## Deployment

Initialise the Airflow metadata database:

```bash
docker compose up airflow-init
```

Start the Airflow services:

```bash
docker compose up -d airflow-apiserver airflow-scheduler airflow-dag-processor
```

Check container status:

```bash
docker compose ps
```

Open the Airflow web interface:

http://localhost:8080

The local demonstration login is:

- Username: `admin`
- Password: Retrieve the generated password using:

```bash
docker compose logs airflow-apiserver | grep "Password for user"
```

The DAG `retail_transactions_hourly` should appear in the Airflow interface.

## Monitoring and execution

The pipeline runs hourly according to its DAG schedule.

You can also trigger it manually through the Airflow web interface.

To inspect logs:

```bash
docker compose logs -f airflow-scheduler
```

## Stopping the application

Stop the services:

```bash
docker compose down
```

This preserves the PostgreSQL named volume.

To remove the database volume and all stored data:

```bash
docker compose down -v
```

**Warning:** the second command permanently deletes the local PostgreSQL data, including the Airflow metadata database, source data and DWH data.

## Validation

The implementation was tested using a fresh PostgreSQL 16 container.

Validation results:

- Database and table initialisation succeeded.
- 100 synthetic source records were inserted.
- 5 soft-deleted records were identified.
- ETL successfully loaded 100 records into the DWH.
- All 5 soft-deleted records were retained.
- Re-running the ETL updated existing records without creating duplicates.
- The `dw_loaded_at` column was populated and refreshed.

The ETL was also executed using the Apache Airflow 3.4.1 image's Python runtime.

## Limitations

- The source data is synthetic.
- The pipeline performs full-table extraction rather than incremental extraction.
- LocalExecutor is used for this demonstration.
- The default Airflow login is intended only for local development.
- Database credentials and secrets must be configured securely before production use.
- No production-scale performance or high-availability testing has been performed.
