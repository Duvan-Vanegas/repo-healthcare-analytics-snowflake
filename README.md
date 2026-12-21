# Healthcare Analytics with Snowflake

An end-to-end healthcare analytics project focused on data engineering,
analytics engineering, and business intelligence using Snowflake, SQL,
Python, and Sigma Computing.

## Project Objectives

- Build a scalable cloud-based analytics solution.
- Implement data ingestion and transformation processes.
- Develop analytical data models and SQL views.
- Implement data quality validation.
- Build healthcare financial and operational dashboards.
- Apply version control and data engineering best practices.

## Technology Stack

| Technology | Purpose |
| --- | --- |
| Snowflake | Cloud data platform |
| SQL | Data transformation and analytics |
| Python | Synthetic data generation and processing |
| Sigma Computing | Business intelligence and visualization |
| GitHub | Source code management and version control |
| Visual Studio Code | Local development environment |

## Getting Started

### 1. Prerequisites

Before starting the project, make sure you have:

- A GitHub account.
- A Snowflake account.
- Git installed on your local machine.
- Visual Studio Code installed.
- Appropriate Snowflake permissions to create API integrations.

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

Sign in to Snowflake Snowsight and execute the following SQL
statements using an authorized administrator role.

```sql
USE ROLE ACCOUNTADMIN;

CREATE API INTEGRATION GITHUB_OAUTH_INTEGRATION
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
organization that owns the repository you want to connect.

#### 3.2. Validate the API Integration

```sql
SHOW API INTEGRATIONS;

DESC API INTEGRATION GITHUB_OAUTH_INTEGRATION;
```

#### 3.3. Configure Role Permissions

If you use SYSADMIN as your development role, grant access
to the API integration.

```sql
GRANT USAGE
ON INTEGRATION GITHUB_OAUTH_INTEGRATION
TO ROLE SYSADMIN;
```

#### 3.4. Create a Git Workspace

1. Sign in to Snowflake Snowsight.
2. Navigate to **Projects > Workspaces**.
3. Select **From Git repository**.
4. Enter the GitHub repository URL.
5. Select `GITHUB_OAUTH_INTEGRATION`.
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

Execute the following script in Snowflake:

[01_create_warehouse.sql](sql/setup/01_create_warehouse.sql)

Validate the warehouse configuration:

```sql
SHOW WAREHOUSES LIKE 'WH_HEALTHCARE_DEV';
```

## Security

- Never commit credentials or access tokens.
- Follow the principle of least privilege.
- Use synthetic healthcare data for development and testing.
- Do not include real patient information in the repository.

## Project Roadmap

- [x] Initialize GitHub repository.
- [x] Configure Snowflake development account.
- [x] Integrate GitHub with Snowflake.
- [x] Validate Git synchronization.
- [x] Configure virtual warehouses.
- [ ] Configure databases and schemas.
- [ ] Generate synthetic healthcare data.
- [ ] Implement data ingestion.
- [ ] Develop analytical data models.
- [ ] Implement SQL transformations.
- [ ] Implement data quality validations.
- [ ] Build Sigma Computing dashboards.

## References

- [Snowflake Documentation](https://docs.snowflake.com/)
- [Snowflake Git Integration](https://docs.snowflake.com/en/developer-guide/git/git-overview)
- [Snowflake Git Workspaces](https://docs.snowflake.com/en/user-guide/ui-snowsight/workspaces-git)