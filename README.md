# SQL Reporting — Sample Data

SQL/MySQL reporting examples by Long Wei Chen (Toronto), based on the kind of application-support and reporting work I have done for 10+ years.

**All data in this repository is fictional sample data.** Every member, coach, program, email address, registration, and payment was made up for practice. No real customer or company data is included.

The project starts with basic reports and then adds more advanced, but still explainable, reporting techniques:

- `CASE WHEN` for gender counts by group
- a join across five tables
- a subquery with `WHERE IN`
- `UNION ALL` for one combined data-quality list
- `GROUP BY` for revenue by coach
- `ORDER BY` and `LIMIT` for a top-five report

## MySQL version

The queries are written for **MySQL 5.7**.

MySQL 5.7 does not support common table expressions, so the project does **not** use a `WITH` clause. Report 8 uses a subquery instead. The queries also avoid window functions, which were added in MySQL 8.0.

## Contents

- `sample-data.sql` — six small fictional tables and sample rows. Run this file first.
- `reports.sql` — thirteen numbered reports. Reports 1–5 are the foundation reports, and Reports 6–13 are the advanced examples.
- `sql-reporting-sample-data.zip` — the original project archive. Use the SQL files in the repository root for the current thirteen-report version.

## The sample tables

The tables are connected by ID columns:

- `groups_table` — member groups, such as Morning Group and Evening Group.
- `members` — fictional members. Each member may have a `group_id` and a recorded `gender`.
- `coaches` — fictional coaches.
- `programs` — fictional programs. Each program may have a `coach_id`.
- `registrations` — connects one member to one program.
- `payments` — payments from members. A payment may also link to one registration through `registration_id`.

In simple words, the main chains are:

```text
group -> member -> registration -> program -> coach
registration -> payment
```

Some sample rows are intentionally incomplete or incorrect. For example, one email is missing, one email is duplicated, one registration points to a member who does not exist, one payment is negative, and one payment is not linked to a registration. These rows make the data-quality reports useful.

The sample tables do not use foreign-key constraints because the practice data needs to contain orphan rows. A real database should normally use constraints to prevent many of these problems.

## Report guide

### Report 1: Members with their group

**Question:** Who are the members, and which group is each member in?

**How it works:** The query starts with `members` and uses a `LEFT JOIN` to add the group name. A left join keeps every member, even when the member has no group yet.

**In the sample data:** Jordan Sample and Riley Sample still appear, but their group name is empty.

### Report 2: Member counts by group

**Question:** How many members are in each group?

**How it works:** The query starts with `groups_table`, joins the members in each group, and uses `GROUP BY` to make one row per group. It counts `m.member_id` instead of using `COUNT(*)`, so a group with no members correctly gets a count of zero.

### Report 3: Registrations with no valid payment

**Question:** Which registrations still need a valid payment?

**How it works:** The query tries to find a payment for each registration. The payment must link to that registration and have an amount greater than zero. If no matching valid payment is found, the registration appears in the result.

**In the sample data:** Sam Sample appears because the only linked payment is negative. The orphan registration for missing member 99 also appears, so the problem is visible instead of hidden.

### Report 4: Payments summarized by month

**Question:** How much payment money was recorded in each month?

**How it works:** `DATE_FORMAT` changes each payment date into a year-and-month value, such as `2025-03`. `GROUP BY` then adds the payments for each month.

The report shows two totals:

- `recorded_total` includes every amount that was entered, including the invalid negative amount.
- `valid_total` includes only amounts greater than zero.

Comparing the two totals shows how bad payment data can change a report.

### Report 5: Separate data-quality checks

**Question:** What data should be cleaned before reporting or uploading a batch?

**How it works:** This report contains four small checks:

1. members with a missing email address;
2. email addresses used by more than one member;
3. registrations whose member does not exist;
4. payments with a missing, zero, or negative amount.

Report 9 later combines checks like these into one cleanup list.

### Report 6: Gender counts by group with `CASE WHEN`

**Question:** In each group, how many members are recorded as female, male, non-binary, or other/not recorded?

**How it works:** Each count uses this idea:

```sql
COUNT(CASE WHEN gender = 'Female' THEN 1 END)
```

The `CASE` returns `1` only when the member belongs in that count. When the member does not belong, it returns `NULL`, and `COUNT` ignores `NULL` values. This lets one query turn separate gender values into separate count columns.

The query uses `LOWER` and `TRIM` so values such as `Female`, `female`, and ` female ` are treated the same way. Members without a matching group appear in a final “No group assigned” row.

Empty groups do not appear in Report 6 because the query starts with members. Report 2 is the report that includes empty groups.

### Report 7: Registration details from five tables

**Question:** For each registration, who is the member, what is the member’s group and gender, which program did they join, and who coaches that program?

**How it works:** This report joins five tables:

1. `registrations`
2. `members`
3. `groups_table`
4. `programs`
5. `coaches`

Read the joins as two chains:

```text
registration -> member -> group
registration -> program -> coach
```

The query uses `LEFT JOIN` so a registration is not silently dropped when related data is missing.

**In the sample data:** Registration 3 shows “Missing member” because member 99 does not exist. Riley Sample shows “No group assigned.”

### Report 8: Members for one coach with a `WHERE IN` subquery

**Question:** Which members registered in a program led by one selected coach?

**How it works:** The query has two parts:

1. The inner query, inside the brackets, makes a list of member IDs registered in programs led by `coach_id = 1`.
2. The outer query returns the name, email, and group for members whose ID is in that list.

This is the MySQL 5.7-friendly way to do the job without a `WITH` clause.

Using `IN` also prevents duplicates. If a member registered twice with the same coach, the member still appears once in the final list. Change `1` to another `coach_id` to run the report for a different coach.

**In the sample data:** Coach 1 is Maya Sample, and the result contains Alex Sample and Priya Sample.

### Report 9: One data-quality list with `UNION ALL`

**Question:** Can all the data problems be shown in one cleanup list?

**How it works:** Each small check returns the same four columns:

- `issue` — what is wrong;
- `table_name` — where the problem is;
- `record_id` — which row to check;
- `details` — a short explanation.

`UNION ALL` stacks the results from all the checks into one list. `ALL` means every matching row is kept, including rows that look similar.

The checks cover missing and duplicate emails, missing gender values, members without a matching group, registrations with a missing member or program, programs with a missing coach, invalid payment amounts, payments with a missing member, payments not linked to a registration, payments linked to a missing registration, and payments whose member does not match the registration.

For a duplicate email, the report returns one row for that email. The `record_id` is the first member ID using the email, and the details say how many members use it.

**In the sample data:** The combined list returns eight problem rows.

### Report 10: Revenue by coach with `GROUP BY`

**Question:** How much valid revenue is connected to each coach?

**How it works:** The query follows this chain:

```text
coach -> program -> registration -> payment
```

`GROUP BY` makes one row per coach. A payment counts as revenue only when:

- it is linked to a registration; and
- its amount is greater than zero.

Linking each payment to one registration prevents the same payment from being counted for several programs. `COUNT(DISTINCT ...)` prevents the program and registration counts from growing just because one registration has more than one payment. `LEFT JOIN` keeps a coach in the report even if that coach has no revenue yet.

**In the sample data:** Noah Sample has 225.00 in valid revenue, Ava Sample has 120.00, and Maya Sample has 100.00. The sample amounts do not name a currency.

### Report 11: Top five members with `ORDER BY` and `LIMIT`

**Question:** Which five members have paid the most in valid payments?

**How it works:** `GROUP BY` first adds each member’s valid payments into one total. `ORDER BY total_paid DESC` puts the largest total first. `LIMIT 5` keeps only the first five rows.

Name and member ID are extra sort keys. They make tied totals appear in a predictable order instead of an order chosen by the database.

A valid payment that is not linked to a registration still counts in this member total. It does not count as coach revenue in Report 10 because there is no registration, program, or coach to connect it to.

**In the sample data:** Alex Sample is first with 125.00. Riley Sample and Taylor Sample are tied at 75.00, followed by Casey Sample and Morgan Sample, tied at 60.00.

### Report 12: Payment status label with `CASE WHEN`

**Question:** What is the simple status of each payment?

**How it works:** `CASE WHEN` checks each payment in order. A missing amount, or an amount of zero or less, gets the label `Check amount`. A payment with no linked registration gets `Check registration`. Other payments get `Recorded`. These labels are only for this fictional sample data.

### Report 13: Members with no payment record

**Question:** Which members have no payment row at all?

**How it works:** `NOT EXISTS` checks the `payments` table for each member. If no payment row is found for that member, the member appears in the result. This helps find members who may still need a payment record.

## Skills shown

- SQL/MySQL reports for application support
- `LEFT JOIN` so missing related records stay visible
- a five-table join with a clear chain of relationships
- conditional counts with `CASE WHEN`
- a `WHERE IN` subquery for MySQL 5.7
- combined data-quality checks with `UNION ALL`
- aggregation with `GROUP BY`, `COUNT`, `COUNT(DISTINCT ...)`, and `SUM`
- top-N reporting with `ORDER BY` and `LIMIT`
- checking data quality before reporting or batch uploads
- cleaning and checking spreadsheet data in Excel before import

## How to try it

1. Create an empty test database in MySQL 5.7 or later.
2. Run `sample-data.sql` once to create the fictional tables and rows.
3. Run the queries in `reports.sql` one report at a time and compare each result with the explanation above.

If you want to start again, use a fresh test database or remove the six sample tables first, because `sample-data.sql` creates tables with fixed names.
