-- Project: Healthcare Analytics
-- Description: Create the compute resources
-- Environment: Development

CREATE WAREHOUSE IF NOT EXISTS WH_HEALTHCARE_DEV
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Warehouse for Healthcare Analytics project';

SHOW WAREHOUSES;

-- Validate the configuration
SHOW WAREHOUSES LIKE 'WH_HEALTHCARE_DEV'