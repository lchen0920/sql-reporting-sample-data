-- Fourteen SQL/MySQL reporting examples on fictional sample data.
-- Run sample-data.sql first. Every person, coach, program, email address,
-- and payment in the sample data is made up.
--
-- Compatibility: these queries are written for MySQL 5.7. They use
-- subqueries instead of common table expressions and do not use window
-- functions, because those features were added in MySQL 8.0.
--
-- Reports 1-5 are the original foundation reports. Reports 6-13 add
-- conditional counts, a five-table join, a WHERE IN subquery, a combined
-- data-quality list, revenue by coach, and a top-five report.

-- Report 1: Members with their group.
-- LEFT JOIN keeps members who have not been assigned to a group yet.
SELECT
  m.member_id,
  m.full_name,
  m.email,
  m.gender,
  g.group_name,
  m.joined_date
FROM members AS m
LEFT JOIN groups_table AS g
  ON g.group_id = m.group_id
ORDER BY m.full_name;

-- Report 2: Member counts by group, including groups with no members.
-- COUNT(m.member_id) is used instead of COUNT(*) so an empty group
-- correctly receives a count of zero.
SELECT
  g.group_name,
  COUNT(m.member_id) AS member_count
FROM groups_table AS g
LEFT JOIN members AS m
  ON m.group_id = g.group_id
GROUP BY g.group_id, g.group_name
ORDER BY member_count DESC, g.group_name;

-- Report 3: Registrations with no valid payment.
-- A payment is linked to one registration. The amount must be greater
-- than zero, so the intentionally invalid negative payment in the sample
-- data does not hide Sam Sample's registration. LEFT JOINs also keep the
-- orphan registration whose member does not exist.
SELECT
  r.registration_id,
  r.member_id,
  m.full_name AS member_name,
  p.program_name,
  r.registered_date
FROM registrations AS r
LEFT JOIN members AS m
  ON m.member_id = r.member_id
LEFT JOIN programs AS p
  ON p.program_id = r.program_id
LEFT JOIN payments AS pay
  ON pay.registration_id = r.registration_id
  AND pay.amount > 0
WHERE pay.payment_id IS NULL
ORDER BY r.registered_date, r.registration_id;

-- Report 4: Payments summarized by month.
-- recorded_total includes every amount that was entered, including the
-- invalid negative amount. valid_total includes only amounts above zero.
-- Comparing the two totals makes the effect of bad payment data visible.
SELECT
  DATE_FORMAT(paid_date, '%Y-%m') AS payment_month,
  COUNT(*) AS recorded_payment_count,
  SUM(amount) AS recorded_total,
  SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) AS valid_total
FROM payments
GROUP BY DATE_FORMAT(paid_date, '%Y-%m')
ORDER BY payment_month;

-- Report 5: Separate data-quality checks to run before reporting or
-- batch uploads. Report 9 combines checks like these into one list.

-- 5a. Missing email addresses.
SELECT member_id, full_name
FROM members
WHERE email IS NULL OR TRIM(email) = '';

-- 5b. Duplicate email addresses.
SELECT
  email,
  COUNT(*) AS occurrences
FROM members
WHERE email IS NOT NULL AND TRIM(email) <> ''
GROUP BY email
HAVING COUNT(*) > 1;

-- 5c. Registrations whose member does not exist.
SELECT
  r.registration_id,
  r.member_id,
  r.program_id,
  r.registered_date
FROM registrations AS r
LEFT JOIN members AS m
  ON m.member_id = r.member_id
WHERE m.member_id IS NULL;

-- 5d. Invalid payment amounts.
SELECT
  payment_id,
  member_id,
  registration_id,
  amount,
  paid_date
FROM payments
WHERE amount IS NULL OR amount <= 0;

-- Report 6: Gender counts by group using CASE WHEN.
-- Each CASE returns 1 only when the member belongs in that count.
-- When the CASE does not match, it returns NULL, and COUNT ignores NULL
-- values. This turns separate gender values into separate count columns
-- in one row per group. Members without a matching group are kept in a
-- final "No group assigned" row. Empty groups are not shown here;
-- Report 2 is the report that includes empty groups.
SELECT
  COALESCE(g.group_name, 'No group assigned') AS group_name,
  COUNT(*) AS total_members,
  COUNT(
    CASE WHEN LOWER(TRIM(m.gender)) = 'female' THEN 1 END
  ) AS female_count,
  COUNT(
    CASE WHEN LOWER(TRIM(m.gender)) = 'male' THEN 1 END
  ) AS male_count,
  COUNT(
    CASE WHEN LOWER(TRIM(m.gender)) = 'non-binary' THEN 1 END
  ) AS non_binary_count,
  COUNT(
    CASE
      WHEN m.gender IS NULL
        OR LOWER(TRIM(m.gender)) NOT IN ('female', 'male', 'non-binary')
      THEN 1
    END
  ) AS other_or_not_recorded_count
FROM members AS m
LEFT JOIN groups_table AS g
  ON g.group_id = m.group_id
GROUP BY g.group_id, g.group_name
ORDER BY
  CASE WHEN g.group_id IS NULL THEN 1 ELSE 0 END,
  g.group_name;

-- Report 7: Registration details from five tables.
-- The five tables are registrations, members, groups_table, programs,
-- and coaches. Read the joins as a chain:
-- registration -> member -> group, and registration -> program -> coach.
-- LEFT JOINs keep a registration visible even when its member or group
-- is missing, which makes the problem easy to spot in the result.
SELECT
  r.registration_id,
  COALESCE(m.full_name, 'Missing member') AS member_name,
  m.gender,
  COALESCE(g.group_name, 'No group assigned') AS group_name,
  p.program_name,
  c.full_name AS coach_name,
  r.registered_date
FROM registrations AS r
LEFT JOIN members AS m
  ON m.member_id = r.member_id
LEFT JOIN groups_table AS g
  ON g.group_id = m.group_id
LEFT JOIN programs AS p
  ON p.program_id = r.program_id
LEFT JOIN coaches AS c
  ON c.coach_id = p.coach_id
ORDER BY r.registered_date, r.registration_id;

-- Report 8: Members registered in a program led by one coach, using a
-- subquery with WHERE IN.
-- First, the inner query makes a list of member IDs registered in a
-- program led by coach_id 1 (Maya Sample in the fictional data).
-- Then the outer query returns the member details for IDs in that list.
-- IN does not duplicate a member if the member registered more than once.
-- Change 1 to another coach_id to run the report for a different coach.
SELECT
  m.member_id,
  m.full_name,
  m.email,
  COALESCE(g.group_name, 'No group assigned') AS group_name
FROM members AS m
LEFT JOIN groups_table AS g
  ON g.group_id = m.group_id
WHERE m.member_id IN (
  SELECT r.member_id
  FROM registrations AS r
  INNER JOIN programs AS p
    ON p.program_id = r.program_id
  INNER JOIN coaches AS c
    ON c.coach_id = p.coach_id
  WHERE c.coach_id = 1
    AND r.member_id IS NOT NULL
)
ORDER BY m.full_name;

-- Report 9: One combined data-quality list using UNION ALL.
-- Every SELECT returns the same four columns: issue, table_name,
-- record_id, and details. UNION ALL stacks the results from all checks
-- into one list and keeps every row, including rows that look similar.
-- This is useful as a cleanup list before publishing a report.
SELECT
  'Missing email' AS issue,
  'members' AS table_name,
  member_id AS record_id,
  'Email is missing' AS details
FROM members
WHERE email IS NULL OR TRIM(email) = ''

UNION ALL

SELECT
  'Duplicate email',
  'members',
  MIN(member_id),
  CONCAT(email, ' is used by ', COUNT(*), ' members')
FROM members
WHERE email IS NOT NULL AND TRIM(email) <> ''
GROUP BY email
HAVING COUNT(*) > 1

UNION ALL

SELECT
  'Gender not recorded',
  'members',
  member_id,
  'Gender is missing or blank'
FROM members
WHERE gender IS NULL OR TRIM(gender) = ''

UNION ALL

SELECT
  'Member has no matching group',
  'members',
  m.member_id,
  CASE
    WHEN m.group_id IS NULL THEN 'Group is not assigned'
    ELSE CONCAT('group_id ', m.group_id, ' does not exist')
  END
FROM members AS m
LEFT JOIN groups_table AS g
  ON g.group_id = m.group_id
WHERE g.group_id IS NULL

UNION ALL

SELECT
  'Registration member does not exist',
  'registrations',
  r.registration_id,
  CONCAT('member_id ', COALESCE(CAST(r.member_id AS CHAR), 'missing'), ' was not found')
FROM registrations AS r
LEFT JOIN members AS m
  ON m.member_id = r.member_id
WHERE m.member_id IS NULL

UNION ALL

SELECT
  'Registration program does not exist',
  'registrations',
  r.registration_id,
  CONCAT('program_id ', COALESCE(CAST(r.program_id AS CHAR), 'missing'), ' was not found')
FROM registrations AS r
LEFT JOIN programs AS p
  ON p.program_id = r.program_id
WHERE p.program_id IS NULL

UNION ALL

SELECT
  'Program coach does not exist',
  'programs',
  p.program_id,
  CONCAT('coach_id ', COALESCE(CAST(p.coach_id AS CHAR), 'missing'), ' was not found')
FROM programs AS p
LEFT JOIN coaches AS c
  ON c.coach_id = p.coach_id
WHERE c.coach_id IS NULL

UNION ALL

SELECT
  'Invalid payment amount',
  'payments',
  payment_id,
  CONCAT('Amount is ', COALESCE(CAST(amount AS CHAR), 'missing'))
FROM payments
WHERE amount IS NULL OR amount <= 0

UNION ALL

SELECT
  'Payment member does not exist',
  'payments',
  pay.payment_id,
  CONCAT('member_id ', COALESCE(CAST(pay.member_id AS CHAR), 'missing'), ' was not found')
FROM payments AS pay
LEFT JOIN members AS m
  ON m.member_id = pay.member_id
WHERE m.member_id IS NULL

UNION ALL

SELECT
  'Payment is not linked to a registration',
  'payments',
  payment_id,
  'registration_id is missing'
FROM payments
WHERE registration_id IS NULL

UNION ALL

SELECT
  'Payment registration does not exist',
  'payments',
  pay.payment_id,
  CONCAT('registration_id ', pay.registration_id, ' was not found')
FROM payments AS pay
LEFT JOIN registrations AS r
  ON r.registration_id = pay.registration_id
WHERE pay.registration_id IS NOT NULL
  AND r.registration_id IS NULL

UNION ALL

SELECT
  'Payment member does not match registration',
  'payments',
  pay.payment_id,
  CONCAT(
    'Payment member_id ', pay.member_id,
    ' does not match registration member_id ',
    COALESCE(CAST(r.member_id AS CHAR), 'missing')
  )
FROM payments AS pay
INNER JOIN registrations AS r
  ON r.registration_id = pay.registration_id
WHERE pay.member_id IS NOT NULL
  AND (r.member_id IS NULL OR pay.member_id <> r.member_id)

ORDER BY issue, table_name, record_id;

-- Report 10: Revenue by coach using GROUP BY.
-- The chain is coach -> program -> registration -> payment. A payment
-- must be linked to a registration and be greater than zero before it
-- counts as revenue. Linking each payment to one registration prevents
-- the same payment from being counted for several programs. LEFT JOINs
-- keep a coach in the report even if that coach has no revenue yet.
-- COUNT(DISTINCT ...) prevents program and registration counts from
-- growing just because a registration has more than one payment.
SELECT
  c.coach_id,
  c.full_name AS coach_name,
  COUNT(DISTINCT p.program_id) AS program_count,
  COUNT(DISTINCT r.registration_id) AS registration_count,
  COUNT(pay.payment_id) AS valid_payment_count,
  COALESCE(SUM(pay.amount), 0.00) AS valid_revenue
FROM coaches AS c
LEFT JOIN programs AS p
  ON p.coach_id = c.coach_id
LEFT JOIN registrations AS r
  ON r.program_id = p.program_id
LEFT JOIN payments AS pay
  ON pay.registration_id = r.registration_id
  AND pay.amount > 0
GROUP BY c.coach_id, c.full_name
ORDER BY valid_revenue DESC, c.full_name;

-- Report 11: Top five members by valid payments using ORDER BY and LIMIT.
-- GROUP BY first adds each member's valid payments into one total.
-- ORDER BY puts the largest total first, and LIMIT 5 keeps only the
-- first five rows. Name and member_id are extra sort keys so tied
-- totals appear in a predictable order. A valid payment that is not
-- linked to a registration still counts in this member total, but it
-- cannot count as coach revenue in Report 10.
SELECT
  m.member_id,
  m.full_name,
  COUNT(pay.payment_id) AS valid_payment_count,
  SUM(pay.amount) AS total_paid
FROM members AS m
INNER JOIN payments AS pay
  ON pay.member_id = m.member_id
  AND pay.amount > 0
GROUP BY m.member_id, m.full_name
ORDER BY total_paid DESC, m.full_name ASC, m.member_id ASC
LIMIT 5;

-- Report 12: Payment status label with CASE WHEN.
-- This sample report gives each payment one simple status label.
-- CASE WHEN checks the amount first. A missing amount, or an amount
-- of zero or less, needs checking. A positive amount with no linked
-- registration also needs checking. Other payments are recorded.
-- These labels are only for this fictional sample data.
SELECT
  pay.payment_id,
  m.full_name AS member_name,
  pay.amount,
  pay.paid_date,
  CASE
    WHEN pay.amount IS NULL OR pay.amount <= 0 THEN 'Check amount'
    WHEN pay.registration_id IS NULL THEN 'Check registration'
    ELSE 'Recorded'
  END AS payment_status
FROM payments AS pay
LEFT JOIN members AS m
  ON m.member_id = pay.member_id
ORDER BY pay.paid_date, pay.payment_id;


-- Report 13: Members with no payment record.
-- This is a data-quality check on the fictional sample data.
-- NOT EXISTS looks for a payment for each member. If it finds
-- no payment, the member stays in the result. Each member can
-- appear only once, so the list is easy to check.
SELECT
  m.member_id,
  m.full_name,
  m.email,
  m.joined_date
FROM members AS m
WHERE NOT EXISTS (
  SELECT 1
  FROM payments AS pay
  WHERE pay.member_id = m.member_id
)
ORDER BY m.full_name;


-- Report 14: Payments in March 2025 using BETWEEN.
-- BETWEEN keeps payments with a paid_date from 2025-03-01 to
-- 2025-03-31. Both the first day and the last day are included.
-- This is a simple way to make a report for one month.
SELECT
  pay.payment_id,
  m.full_name AS member_name,
  pay.amount,
  pay.paid_date
FROM payments AS pay
LEFT JOIN members AS m
  ON m.member_id = pay.member_id
WHERE pay.paid_date BETWEEN '2025-03-01' AND '2025-03-31'
ORDER BY pay.paid_date, pay.payment_id;
