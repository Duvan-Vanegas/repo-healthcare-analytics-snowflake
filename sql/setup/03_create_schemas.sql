/*
    Project: Healthcare Analytics
    Component: Schemas
    Environment: Development
    Description: Configure the logical data layers
*/

USE ROLE SYSADMIN;

USE DATABASE HEALTHCARE_DB_DEV;

CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Original source data';

CREATE SCHEMA IF NOT EXISTS STAGING
    COMMENT = 'Cleaned and standardized data';

CREATE SCHEMA IF NOT EXISTS INTERMEDIATE
    COMMENT = 'Reusable business transformations'

CREATE SCEHAM IF NOT EXISTS MARTS
    COMMENT = 'Business-ready analytical models'

CREATE SCHEMA IF NOT EXISTS AUDIT
    COMMENT = 'Execution monitoring and auditing'

CREATE SCHEMA IF NOT EXISTS CONTROL
    COMMENT = 'Processing metadata and configuration';

SHOW SCHEMAS IN DATABASE HEALTHCARE_DB_DEV;