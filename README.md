# SQL Reporting — Sample Data

SQL/MySQL reporting examples by Long Wei Chen (Toronto), based on the kind of application-support and reporting work I have done for 10+ years. **All data in this repository is fictional sample data** created for demonstration; no real customer or company data is included.

## Contents

- `sample-data.sql` — small fictional tables (members, groups, registrations, payments) with sample rows.
- `reports.sql` — five reporting queries:
  1. Members with their group (LEFT JOIN, so members without a group still appear)
  2. Registration counts by group, including groups with none (LEFT JOIN + COUNT)
  3. Members who have not paid (LEFT JOIN … IS NULL)
  4. Payments summarized by month
  5. Data-quality checks: missing emails, duplicate emails, orphan registrations and invalid payment amounts
- `sql-reporting-sample-data.zip` — the original project archive.

## Skills shown

- SQL / MySQL reports for application support
- LEFT JOINs so missing related records are visible instead of silently dropped
- Aggregation with GROUP BY, COUNT and SUM
- Data-quality checks before reporting or batch uploads
- Cleaning and checking spreadsheet data (Excel) before import

## How to try it

Create a test database in MySQL, run `sample-data.sql`, then run the queries in `reports.sql` one at a time.
