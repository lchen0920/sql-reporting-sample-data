-- Fictional sample data for SQL reporting practice.
-- Every person, coach, program, email address, and payment below is made up.
-- No real customer or company data is included.
--
-- A few rows are intentionally incomplete or incorrect so the
-- data-quality reports have something to find. The tables do not use
-- foreign-key constraints because an orphan row could not be inserted
-- for practice if those constraints were turned on. A real database
-- should normally use constraints to prevent many of these problems.

CREATE TABLE groups_table (
  group_id INT PRIMARY KEY,
  group_name VARCHAR(100) NOT NULL
);

CREATE TABLE coaches (
  coach_id INT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  specialty VARCHAR(100)
);

CREATE TABLE members (
  member_id INT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(150),
  gender VARCHAR(30),
  group_id INT,
  joined_date DATE
);

CREATE TABLE programs (
  program_id INT PRIMARY KEY,
  program_name VARCHAR(100) NOT NULL,
  coach_id INT
);

CREATE TABLE registrations (
  registration_id INT PRIMARY KEY,
  member_id INT,
  program_id INT,
  registered_date DATE
);

CREATE TABLE payments (
  payment_id INT PRIMARY KEY,
  member_id INT,
  registration_id INT,
  amount DECIMAL(10, 2),
  paid_date DATE
);

INSERT INTO groups_table VALUES
  (1, 'Morning Group'),
  (2, 'Evening Group'),
  (3, 'Weekend Group');

INSERT INTO coaches VALUES
  (1, 'Maya Sample', 'Beginner coaching'),
  (2, 'Noah Sample', 'Intermediate coaching'),
  (3, 'Ava Sample', 'Weekend coaching');

INSERT INTO members VALUES
  (1, 'Alex Sample', 'alex@example.com', 'Female', 1, '2024-01-15'),
  (2, 'Priya Sample', 'priya@example.com', 'Female', 2, '2024-02-01'),
  (3, 'Jordan Sample', NULL, 'Non-binary', NULL, '2025-01-10'),
  (4, 'Sam Sample', 'alex@example.com', 'Male', 1, '2025-03-05'),
  (5, 'Taylor Sample', 'taylor@example.com', 'Non-binary', 2, '2025-02-10'),
  (6, 'Morgan Sample', 'morgan@example.com', 'Female', 3, '2025-03-01'),
  (7, 'Casey Sample', 'casey@example.com', 'Male', 3, '2025-03-02'),
  (8, 'Riley Sample', 'riley@example.com', NULL, NULL, '2025-03-10');

INSERT INTO programs VALUES
  (1, 'Beginner Program', 1),
  (2, 'Intermediate Program', 2),
  (3, 'Weekend Skills Program', 3);

INSERT INTO registrations VALUES
  (1, 1, 1, '2025-01-20'),
  (2, 2, 1, '2025-01-22'),
  (3, 99, 1, '2025-02-01'),
  (4, 4, 2, '2025-03-05'),
  (5, 5, 2, '2025-03-06'),
  (6, 6, 3, '2025-03-08'),
  (7, 7, 3, '2025-03-09'),
  (8, 8, 2, '2025-03-11'),
  (9, 1, 2, '2025-03-12');

INSERT INTO payments VALUES
  (1, 1, 1, 50.00, '2025-01-21'),
  (2, 2, 2, 50.00, '2025-02-03'),
  (3, 4, 4, -10.00, '2025-03-06'),
  (4, 5, 5, 75.00, '2025-03-07'),
  (5, 6, 6, 60.00, '2025-03-09'),
  (6, 7, 7, 60.00, '2025-03-10'),
  (7, 8, 8, 75.00, '2025-03-12'),
  (8, 1, 9, 75.00, '2025-03-13'),
  (9, 3, NULL, 25.00, '2025-03-15');
