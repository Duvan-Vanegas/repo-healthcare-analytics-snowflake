# Healthcare Analytics with Snowflake

An end-to-end healthcare analytics project focused on data engineering,
analytics engineering, and business intelligence using Snowflake, SQL,
Python, dbt, and Sigma Computing.

## Project Objectives

- Build a scalable cloud-based analytics solution.
- Implement batch and incremental data ingestion.
- Process structured and semi-structured data.
- Develop analytical data models and SQL transformations.
- Implement data quality, monitoring, and auditing processes.
- Build healthcare financial and operational dashboards.
- Apply version control and data engineering best practices.

## Technology Stack

| Technology | Purpose | Status |
| --- | --- | --- |
| Snowflake | Cloud data platform | In use |
| SQL | Data ingestion and transformation | In use |
| JSON and CSV | Source data formats | In use |
| GitHub | Source code management | In use |
| Visual Studio Code | Local development environment | In use |
| Python | Synthetic data generation and processing | Planned |
| dbt | Analytics engineering and data quality | Planned |
| Sigma Computing | Business intelligence and visualization | Planned |

## Data Architecture

The project follows a layered ELT (Extract, Load, Transform)
architecture.

```text
Data Sources
    |
    v
Snowflake Stage
    |
    v
RAW
    |
    v
STAGING
    |
    v
INTERMEDIATE
    |
    v
MARTS
    |
    v
Sigma Computing

Supporting schemas:
- AUDIT
- CONTROL
```

### Data Layers

| Schema | Description |
| --- | --- |
| RAW | Original source data and ingestion objects |
| STAGING | Data cleaning, standardization, and normalization |
| INTERMEDIATE | Business rules, joins, and intermediate transformations |
| MARTS | Analytical fact and dimension tables |
| AUDIT | Execution history, errors, and processing metrics |
| CONTROL | Configuration, watermarks, and incremental load metadata |

## Repository Structure

```text
repo-healthcare-analytics-snowflake/
|
|-- data/
|   `-- raw/
|       |-- patients_batch_001.csv
|       `-- patients_appointments.json
|
|-- sql/
|   |-- setup/
|   |-- file_formats/
|   |-- stages/
|   |-- ingestion/
|   |-- raw/
|   `-- staging/
|
`-- README.md
```

Additional directories for intermediate models, marts, auditing,
control processes, data quality, Python, and dbt will be added as
the project evolves.

## Getting Started

### 1. Prerequisites

Before starting the project, make sure you have:

- A GitHub account.
- A Snowflake account.
- Git installed on your local machine.
- Visual Studio Code installed.
- Appropriate Snowflake permissions to create and manage
  development resources.

### 2. Clone the Repository

```bash
git clone https://github.com/Duvan-Vanegas/repo-healthcare-analytics-snowflake.git

cd repo-healthcare-analytics-snowflake

code .
```

### 3. Connect GitHub to Snowflake

The project uses Snowflake Git Workspaces to enable development,
version control, and synchronization with GitHub.

#### 3.1. Create an API Integration

Execute the following SQL statements using an authorized
administrator role.

```sql
USE ROLE ACCOUNTADMIN;

CREATE API INTEGRATION IF NOT EXISTS GITHUB_OAUTH_INTEGRATION
    API_PROVIDER = git_https_api
    API_ALLOWED_PREFIXES = (
        'https://github.com/YOUR_GITHUB_USERNAME/'
    )
    API_USER_AUTHENTICATION = (
        TYPE = SNOWFLAKE_GITHUB_APP
    )
    ENABLED = TRUE;
```

Replace `YOUR_GITHUB_USERNAME` with the GitHub username or
organization that owns the repository.

#### 3.2. Validate the API Integration

```sql
SHOW API INTEGRATIONS;

DESC API INTEGRATION GITHUB_OAUTH_INTEGRATION;
```

#### 3.3. Configure Role Permissions

```sql
GRANT USAGE
ON INTEGRATION GITHUB_OAUTH_INTEGRATION
TO ROLE SYSADMIN;
```

#### 3.4. Create a Git Workspace

1. Sign in to Snowflake Snowsight.
2. Navigate to Projects > Workspaces.
3. Select From Git repository.
4. Enter the GitHub repository URL.
5. Select GITHUB_OAUTH_INTEGRATION.
6. Select OAuth2 as the authentication method.
7. Sign in to GitHub and authorize repository access.
8. Create the workspace.

#### 3.5. Validate the Connection

Verify that you can:

- Browse repository files from Snowflake.
- Create and modify files.
- Commit and push changes.
- Pull the latest changes from GitHub.

### 4. Virtual Warehouse Setup

The project uses a dedicated Snowflake virtual warehouse
for development and data transformation workloads.

| Property | Value |
| --- | --- |
| Warehouse name | WH_HEALTHCARE_DEV |
| Warehouse type | STANDARD |
| Warehouse size | XSMALL |
| Auto suspend | 60 seconds |
| Auto resume | Enabled |
| Environment | Development |

Execute the following script:

[01_create_warehouse.sql](sql/setup/01_create_warehouse.sql)

Validate the warehouse:

```sql
SHOW WAREHOUSES LIKE 'WH_HEALTHCARE_DEV';
```

### 5. Database and Schema Setup

The project separates data ingestion, transformation, analytics,
and operational metadata into dedicated schemas.

Select the healthcare development database before executing
the setup scripts.

```sql
SELECT CURRENT_DATABASE();

CREATE SCHEMA IF NOT EXISTS RAW;
CREATE SCHEMA IF NOT EXISTS STAGING;
CREATE SCHEMA IF NOT EXISTS INTERMEDIATE;
CREATE SCHEMA IF NOT EXISTS MARTS;
CREATE SCHEMA IF NOT EXISTS AUDIT;
CREATE SCHEMA IF NOT EXISTS CONTROL;
```

Validate the database objects:

```sql
SHOW SCHEMAS;
```

## Data Ingestion

The project implements batch file ingestion using Snowflake
internal stages, reusable file formats, and COPY INTO.

### 1. File Formats

File formats define how Snowflake interprets source files.

| File Format | Type | Purpose |
| --- | --- | --- |
| RAW.FF_CSV | CSV | Structured data ingestion |
| RAW.FF_JSON | JSON | Semi-structured data ingestion |

#### CSV File Format

The current CSV source uses semicolon delimiters and regional
date and timestamp formats.

```sql
CREATE FILE FORMAT IF NOT EXISTS RAW.FF_CSV
    TYPE = CSV
    FIELD_DELIMITER = ';'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('NULL', '')
    DATE_FORMAT = 'DD/MM/YYYY'
    TIMESTAMP_FORMAT = 'DD/MM/YYYY HH24:MI';
```

Set `SKIP_HEADER = 0` if the source file does not contain headers.

If the file format already exists, use ALTER FILE FORMAT to
update its configuration.

#### JSON File Format

```sql
CREATE FILE FORMAT IF NOT EXISTS RAW.FF_JSON
    TYPE = JSON
    STRIP_OUTER_ARRAY = TRUE;
```

### 2. Internal Stage

A named internal stage is used to store source files before
loading them into Snowflake tables.

```sql
CREATE STAGE IF NOT EXISTS RAW.STG_HEALTHCARE
    FILE_FORMAT = RAW.FF_CSV;
```

Validate the stage:

```sql
SHOW STAGES IN SCHEMA RAW;

LIST @RAW.STG_HEALTHCARE;
```

Source files must be uploaded to the stage before ingestion.
Storing files in GitHub does not automatically upload them
to a Snowflake stage.

### 3. CSV Data Ingestion

The patient dataset is loaded into the RAW layer.

Source file:

`data/raw/patients_batch_001.csv`

Target table:

`RAW.PATIENTS`

#### Validate the Source File

```sql
COPY INTO RAW.PATIENTS
FROM @RAW.STG_HEALTHCARE
FILES = ('patients_batch_001.csv')
FILE_FORMAT = (FORMAT_NAME = 'RAW.FF_CSV')
VALIDATION_MODE = 'RETURN_ALL_ERRORS';
```

#### Load the Source File

```sql
COPY INTO RAW.PATIENTS
FROM @RAW.STG_HEALTHCARE
FILES = ('patients_batch_001.csv')
FILE_FORMAT = (FORMAT_NAME = 'RAW.FF_CSV')
ON_ERROR = 'ABORT_STATEMENT';
```

#### Validate the Loaded Records

```sql
SELECT *
FROM RAW.PATIENTS
ORDER BY PATIENT_ID;
```

### 4. JSON Data Ingestion

JSON documents simulate responses from healthcare APIs.

Source file:

`data/raw/patients_appointments.json`

Target table:

`RAW.PATIENTS_JSON`

```sql
CREATE TABLE IF NOT EXISTS RAW.PATIENTS_JSON (
    PAYLOAD VARIANT
);
```

Load the JSON file:

```sql
COPY INTO RAW.PATIENTS_JSON
FROM @RAW.STG_HEALTHCARE
FILES = ('patients_appointments.json')
FILE_FORMAT = (FORMAT_NAME = 'RAW.FF_JSON')
ON_ERROR = 'ABORT_STATEMENT';
```

JSON documents are stored using the VARIANT data type,
preserving the original logical data structure.

## Data Transformation

### 1. Patient Standardization

The staging layer applies data cleaning and standardization
without modifying the original RAW records.

```sql
CREATE OR REPLACE VIEW STAGING.STG_PATIENTS AS
SELECT
    PATIENT_ID,
    INITCAP(TRIM(FIRST_NAME)) AS FIRST_NAME,
    INITCAP(TRIM(LAST_NAME)) AS LAST_NAME,
    BIRTH_DATE,
    UPPER(TRIM(GENDER)) AS GENDER,
    UPDATED_AT
FROM RAW.PATIENTS;
```

### 2. Semi-structured Data Transformation

Nested JSON arrays are transformed into relational rows
using LATERAL FLATTEN.

```sql
CREATE OR REPLACE VIEW STAGING.STG_PATIENT_APPOINTMENTS AS
SELECT
    P.PAYLOAD:patient_id::NUMBER AS PATIENT_ID,
    P.PAYLOAD:name::VARCHAR AS PATIENT_NAME,
    A.VALUE:appointment_id::NUMBER AS APPOINTMENT_ID,
    A.VALUE:date::DATE AS APPOINTMENT_DATE,
    A.VALUE:specialty::VARCHAR AS SPECIALTY
FROM RAW.PATIENTS_JSON AS P,
LATERAL FLATTEN(
    INPUT => P.PAYLOAD:appointments
) AS A;
```

The resulting view contains one row per medical appointment.

### 3. Snowflake Objects

| Object | Type | Purpose |
| --- | --- | --- |
| WH_HEALTHCARE_DEV | Warehouse | Development compute |
| RAW.PATIENTS | Table | Raw patient records |
| RAW.PATIENTS_JSON | Table | Semi-structured patient information |
| RAW.FF_CSV | File Format | CSV configuration |
| RAW.FF_JSON | File Format | JSON configuration |
| RAW.STG_HEALTHCARE | Internal Stage | Source file storage |
| STAGING.STG_PATIENTS | View | Standardized patient records |
| STAGING.STG_PATIENT_APPOINTMENTS | View | Relational appointment records |

JSON-related objects are part of the current laboratory and
must be validated after deployment.

## Naming Conventions

| Object | Convention | Example |
| --- | --- | --- |
| Warehouse | WH_ | WH_HEALTHCARE_DEV |
| Database | DB_ | DB_HEALTHCARE_DEV |
| File Format | FF_ | FF_CSV |
| Named Stage | STG_ | STG_HEALTHCARE |
| Raw Table | Source entity name | PATIENTS |
| Staging Model | STG_ | STG_PATIENTS |
| Intermediate Model | INT_ | INT_PATIENT_APPOINTMENTS |
| Dimension Table | DIM_ | DIM_PATIENT |
| Fact Table | FACT_ | FACT_APPOINTMENT |
| Aggregated Model | AGG_ | AGG_MONTHLY_APPOINTMENTS |

Database, intermediate, and analytical table names are
project conventions for current and future development.

## Data Quality and Monitoring

### 1. Record Count Validation

```sql
SELECT
    'RAW' AS LAYER,
    COUNT(*) AS TOTAL
FROM RAW.PATIENTS

UNION ALL

SELECT
    'STAGING' AS LAYER,
    COUNT(*) AS TOTAL
FROM STAGING.STG_PATIENTS;
```

### 2. Load History

Snowflake provides native metadata for monitoring file
ingestion processes.

```sql
SELECT
    FILE_NAME,
    STATUS,
    ROW_COUNT,
    ROW_PARSED,
    ERROR_COUNT,
    FIRST_ERROR_MESSAGE
FROM INFORMATION_SCHEMA.LOAD_HISTORY
WHERE SCHEMA_NAME = 'RAW'
    AND TABLE_NAME = 'PATIENTS'
ORDER BY LAST_LOAD_TIME DESC;
```

Future implementations will include:

- Duplicate detection.
- Null value validation.
- Referential integrity checks.
- Business rule validation.
- Custom audit tables.
- Incremental load control.
- Error handling and quarantine processes.
- Automated dbt tests.

## Security

- Never commit credentials, passwords, or access tokens.
- Follow the principle of least privilege.
- Use synthetic healthcare data for development and testing.
- Do not include real patient information or Protected Health
  Information (PHI) in the repository.
- Restrict administrative privileges to authorized roles.

## Version Control

The project follows the Conventional Commits specification.

| Prefix | Description |
| --- | --- |
| feat | Introduce a new feature |
| fix | Correct an existing issue |
| docs | Update documentation |
| refactor | Improve existing code structure |
| test | Add or update tests |
| chore | Perform maintenance tasks |

Example:

```bash
git add .
git commit -m "feat: implement CSV ingestion using Snowflake internal stage"
git push
```

## Project Roadmap

### Phase 1 - Snowflake Fundamentals

- [x] Initialize GitHub repository.
- [x] Configure Snowflake development account.
- [x] Integrate GitHub with Snowflake.
- [x] Configure virtual warehouse.
- [x] Configure databases and schemas.
- [x] Create permanent tables and SQL views.
- [x] Create synthetic healthcare datasets.
- [x] Configure reusable CSV file format.
- [x] Create named internal stage.
- [x] Implement CSV ingestion scripts.
- [x] Implement basic SQL transformations.
- [ ] Complete CSV ingestion and record count validation.
- [ ] Complete JSON ingestion and VARIANT validation.
- [ ] Complete LATERAL FLATTEN transformations.
- [ ] Implement Time Travel and Zero-Copy Cloning.
- [ ] Configure role-based access control.

### Phase 2 - Data Engineering

- [ ] Implement automated data ingestion.
- [ ] Implement incremental data loading.
- [ ] Implement MERGE operations.
- [ ] Implement Streams and Tasks.
- [ ] Implement audit and control tables.
- [ ] Implement error handling and quarantine.
- [ ] Generate additional synthetic healthcare datasets.

### Phase 3 - Analytics Engineering

- [ ] Configure dbt.
- [ ] Develop staging models.
- [ ] Develop intermediate models.
- [ ] Implement dimensional modeling.
- [ ] Develop fact and dimension tables.
- [ ] Implement automated data quality tests.
- [ ] Generate dbt documentation and lineage.

### Phase 4 - Business Intelligence

- [ ] Connect Snowflake to Sigma Computing.
- [ ] Develop healthcare operational dashboards.
- [ ] Develop healthcare financial dashboards.
- [ ] Implement analytical KPIs.

### Phase 5 - Deployment and Optimization

- [ ] Implement environment separation.
- [ ] Configure CI/CD pipelines.
- [ ] Implement cost monitoring.
- [ ] Optimize query performance.
- [ ] Complete technical documentation.

## References

- [Snowflake Documentation](https://docs.snowflake.com/)
- [Snowflake Git Integration](https://docs.snowflake.com/en/developer-guide/git/git-overview)
- [Snowflake Git Workspaces](https://docs.snowflake.com/en/user-guide/ui-snowsight/workspaces-git)
- [dbt Documentation](https://docs.getdbt.com/)
- [Sigma Computing Documentation](https://help.sigmacomputing.com/)
