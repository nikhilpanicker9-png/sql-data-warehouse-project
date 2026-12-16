# sql-data-warehouse-project
# SQL Data Warehouse Project

**Status:** In progress  
**Technology:** Microsoft SQL Server · T-SQL · SQL Server Management Studio (SSMS) · diagrams.net (draw.io) · Git/GitHub

## Project overview

This portfolio project develops a SQL Server data warehouse that brings together customer, product, and sales data from CRM and ERP source files. It follows a three-layer **Bronze–Silver–Gold (Medallion) architecture** to transform raw datasets into consistent, business-ready information for reporting and analysis.

The project is being built as a hands-on data engineering and SQL learning exercise. The goal is to demonstrate an end-to-end workflow, from loading source files and checking data quality to integrating information into a dimensional model. Implementation and validation results will be documented as development progresses.

## Project objectives and requirements

### Business objectives

- Consolidate source data from **CRM and ERP systems** into a unified warehouse.
- Prepare reliable customer, product, and sales information for downstream analytics.
- Make it possible to explore **customer behavior, product performance, and sales trends** in subsequent SQL analysis projects.

### Functional requirements

1. **Data ingestion:** Load source CSV files into raw Bronze tables with traceable source records.
2. **Data preparation:** Clean, standardize, normalize where appropriate, and enrich records in Silver tables.
3. **Data integration:** Combine relevant CRM and ERP attributes into business-facing Gold views.
4. **Dimensional modeling:** Expose customer and product dimensions alongside a sales fact view in a star schema.
5. **Data quality:** Check completeness, duplicates, valid field formats, and key relationships at appropriate stages.
6. **Documentation:** Maintain architecture diagrams, SQL implementation notes, and test/validation outcomes.

**Scope:** This project focuses on the current snapshot of the supplied datasets. Historical version tracking and incremental change capture are outside its initial scope.

## Tools and prerequisites

| Tool or resource | Purpose |
| --- | --- |
| Microsoft SQL Server (Express is suitable) | Host the warehouse database and execute T-SQL |
| SQL Server Management Studio (SSMS) | Develop, run, and troubleshoot database scripts |
| CRM and ERP source CSV files | Provide the input customer, product, and sales data |
| diagrams.net / draw.io | Create data architecture, data flow, and dimensional-model diagrams |
| Git and GitHub | Version control, documentation, and portfolio sharing |
| Data with Baraa project materials | Guided tutorial, reference datasets, and supporting documentation |

## Warehouse architecture

The warehouse follows the **Medallion Architecture** described in the project's design diagram:

```mermaid
flowchart LR
    A[CRM CSV files] --> B[(Bronze tables)]
    C[ERP CSV files] --> B
    B -->|Clean, standardize, enrich| D[(Silver tables)]
    D -->|Integrate and model| E[Gold views]
    E --> F[Reporting and SQL analytics]
```

### Bronze layer — raw data

- **Purpose:** Preserve data as received from the CRM and ERP source files for traceability and debugging.
- **Objects:** SQL tables.
- **Transformations:** None; source data is loaded *as-is*.
- **Load approach:** Full load using **truncate and insert**.
- **Primary audience:** Data engineers.

### Silver layer — clean and standardized data

- **Purpose:** Prepare consistent, trustworthy records for analytical use.
- **Objects:** SQL tables.
- **Transformations:** Data cleaning, standardization, normalization, derived columns, and enrichment.
- **Load approach:** Full load using **truncate and insert**.
- **Primary audience:** Data engineers and data analysts.

### Gold layer — business-ready data

- **Purpose:** Offer integrated, easy-to-query information for reporting and analytics.
- **Objects:** SQL views.
- **Transformations and modeling:** Data integration, business logic, and a star schema with dimension and fact views. Views may also express aggregations as needed.
- **Load approach:** **No separate physical load** in this design: views query the prepared data.
- **Primary audience:** Data analysts and business users.

## Loading strategy: full load

Bronze and Silver follow a **full-load (truncate-and-insert)** strategy. On each successful refresh, the target table is repopulated with the complete applicable dataset rather than just newly added or changed records.

Conceptually, a refresh involves:

1. Accessing the complete source or upstream dataset.
2. Clearing the relevant destination table's previous rows.
3. Loading all rows for the new snapshot.
4. Validating row counts and data-quality expectations.

This simple approach suits the project's learning scope and latest-snapshot requirements. In a production implementation, load failure handling and transactional or staging-table safeguards are important to avoid leaving tables empty after a failed refresh. Gold views do not require a separate refresh operation under this design.

## Implementation plan

The following phases describe the **planned workflow**, not a claim that every phase has already been completed.

| Phase | Planned work | Expected result |
| --- | --- | --- |
| 1. Requirements and architecture | Review sources, define the warehouse scope, and document the Bronze–Silver–Gold design | Requirements and architecture notes |
| 2. Database initialization | Create the SQL Server database and layer-specific schemas | Warehouse environment ready |
| 3. Bronze ingestion | Create raw tables and full-load routines for CRM/ERP CSV files | Source records available in Bronze |
| 4. Silver transformation | Create clean tables, implement transformation logic, and run quality checks | Standardized datasets in Silver |
| 5. Gold modeling | Create customer/product dimensions and a sales fact view; document relationships | Business-ready star schema |
| 6. Validation and documentation | Check loads and relationships, review SQL scripts, and record results | Reproducible, documented project |
| 7. Follow-on analysis | Use the Gold layer for exploratory and advanced SQL analysis | Separate EDA and business-analysis portfolio work |

## Current progress

- [x] Studied the project introduction and overall data-warehouse concept.
- [x] Selected the Bronze–Silver–Gold architecture and full-load approach.
- [ ] Complete environment setup and source-data inspection.
- [ ] Implement and validate Bronze ingestion.
- [ ] Implement and validate Silver transformations.
- [ ] Implement and validate Gold views and star schema.
- [ ] Publish implementation results and final documentation.

*This checklist should be updated as each stage is actually completed.*

## Running the project

Setup and execution instructions will be added once the database scripts and their final execution order have been verified. In general, the expected order is **database/schema initialization → Bronze table definitions and loading → Silver transformations → Gold views → data-quality checks**.

The final repository folder structure and file-by-file guide will also be added when the implementation files are ready.

## Learning source and attribution

This project is developed while following **Data with Baraa's SQL Data Warehouse tutorial**:

- [Original guided project and materials](https://github.com/DataWithBaraa/sql-data-warehouse-project)
- [YouTube walkthrough](https://www.youtube.com/watch?v=9GVqKuTVANE)

The underlying tutorial materials are by **Baraa Khatib Salkini**. The upstream repository is published under the MIT License and identifies **Copyright (c) 2024 Baraa Khatib Salkini**. Any reused upstream code or associated material must retain its applicable copyright and permission notice. The work in this repository should clearly distinguish independent additions from adapted tutorial material.

## License

My original contributions are made available under the **MIT License**; see [LICENSE](LICENSE). Reused third-party materials remain subject to their own copyright and license notices, which must be preserved.

## About me

I'm **Nikhil Anil Panicker**, a Data Science master's graduate building practical skills in SQL, data warehousing, data analytics, and business intelligence. I have worked with Python, Excel, and Power BI and am using hands-on projects to strengthen my ability to design reliable data pipelines and turn data into meaningful business insights.

