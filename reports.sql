-- Five SQL/MySQL reporting examples on fictional sample data.
-- Run sample-data.sql first.

-- Report 1: Members with their group.
-- LEFT JOIN keeps members who have not been assigned to a group yet.
SELECT
  m.member_id,
  m.full_name,
  m.email,
  g.group_name,
  m.joined_date
FROM members AS m
LEFT JOIN groups_table AS g
  ON g.group_id = m.group_id
ORDER BY m.full_name;

-- Report 2: Member counts by group, including groups with no members.
SELECT
  g.group_name,
  COUNT(m.member_id) AS member_count
FROM groups_table AS g
LEFT JOIN members AS m
  ON m.group_id = g.group_id
GROUP BY g.group_id, g.group_name
ORDER BY member_count DESC, g.group_name;

-- Report 3: Registered members with no payment recorded.
SELECT
  m.member_id,
  m.full_name,
  r.program_name,
  r.registered_date
FROM registrations AS r
LEFT JOIN members AS m
  ON m.member_id = r.member_id
LEFT JOIN payments AS p
  ON p.member_id = r.member_id
WHERE p.payment_id IS NULL
ORDER BY r.registered_date;

-- Report 4: Payments summarized by month.
SELECT
  DATE_FORMAT(paid_date, '%Y-%m') AS payment_month,
  COUNT(*) AS payment_count,
  SUM(amount) AS total_amount
FROM payments
GROUP BY DATE_FORMAT(paid_date, '%Y-%m')
ORDER BY payment_month;

-- Report 5: Data-quality checks to run before reporting or batch uploads.
-- 5a. Missing email addresses.
SELECT member_id, full_name
FROM members
WHERE email IS NULL OR TRIM(email) = '';

-- 5b. Duplicate email addresses.
SELECT email, COUNT(*) AS occurrences
FROM members
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- 5c. Registrations with no matching member (orphan records).
SELECT r.registration_id, r.member_id, r.program_name
FROM registrations AS r
LEFT JOIN members AS m
  ON m.member_id = r.member_id
WHERE m.member_id IS NULL;

-- 5d. Invalid payment amounts.
SELECT payment_id, member_id, amount, paid_date
FROM payments
WHERE amount IS NULL OR amount <= 0;
