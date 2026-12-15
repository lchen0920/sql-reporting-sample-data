-- Fictional sample data for SQL reporting practice.
-- No real customer or company data is included.

CREATE TABLE groups_table (
  group_id INT PRIMARY KEY,
  group_name VARCHAR(100) NOT NULL
);

CREATE TABLE members (
  member_id INT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(150),
  group_id INT,
  joined_date DATE
);

CREATE TABLE registrations (
  registration_id INT PRIMARY KEY,
  member_id INT,
  program_name VARCHAR(100),
  registered_date DATE
);

CREATE TABLE payments (
  payment_id INT PRIMARY KEY,
  member_id INT,
  amount DECIMAL(10,2),
  paid_date DATE
);

INSERT INTO groups_table VALUES
  (1, 'Morning Group'),
  (2, 'Evening Group'),
  (3, 'Weekend Group');

INSERT INTO members VALUES
  (1, 'Alex Sample', 'alex@example.com', 1, '2024-01-15'),
  (2, 'Priya Sample', 'priya@example.com', 2, '2024-02-01'),
  (3, 'Jordan Sample', NULL, NULL, '2025-01-10'),
  (4, 'Sam Sample', 'alex@example.com', 1, '2025-03-05');

INSERT INTO registrations VALUES
  (1, 1, 'Beginner Program', '2025-01-20'),
  (2, 2, 'Beginner Program', '2025-01-22'),
  (3, 99, 'Beginner Program', '2025-02-01');

INSERT INTO payments VALUES
  (1, 1, 50.00, '2025-01-21'),
  (2, 2, 50.00, '2025-02-03'),
  (3, 4, -10.00, '2025-03-06');
