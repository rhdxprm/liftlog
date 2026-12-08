-- LiftLog: DDL, sample data, and analytical queries
-- Tested on SQLite; standard SQL (PostgreSQL/MySQL compatible).

-- ============ PHASE 2: DDL ============
DROP TABLE IF EXISTS workout_sets;
DROP TABLE IF EXISTS workouts;
DROP TABLE IF EXISTS exercise_muscle_groups;
DROP TABLE IF EXISTS exercises;
DROP TABLE IF EXISTS muscle_groups;
DROP TABLE IF EXISTS equipment;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  user_id      INT          NOT NULL,
  username     VARCHAR(50)  NOT NULL UNIQUE,
  email        VARCHAR(100) NOT NULL UNIQUE,
  joined_date  DATE         NOT NULL,
  PRIMARY KEY (user_id)
);

CREATE TABLE equipment (
  equipment_id INT         NOT NULL,
  name         VARCHAR(50) NOT NULL UNIQUE,
  PRIMARY KEY (equipment_id)
);

CREATE TABLE muscle_groups (
  muscle_group_id INT         NOT NULL,
  name            VARCHAR(50) NOT NULL UNIQUE,
  PRIMARY KEY (muscle_group_id)
);

CREATE TABLE exercises (
  exercise_id  INT          NOT NULL,
  equipment_id INT          NOT NULL,
  name         VARCHAR(100) NOT NULL UNIQUE,
  PRIMARY KEY (exercise_id),
  FOREIGN KEY (equipment_id) REFERENCES equipment (equipment_id)
);

CREATE TABLE exercise_muscle_groups (
  exercise_id     INT     NOT NULL,
  muscle_group_id INT     NOT NULL,
  is_primary      BOOLEAN NOT NULL,
  PRIMARY KEY (exercise_id, muscle_group_id),
  FOREIGN KEY (exercise_id)     REFERENCES exercises (exercise_id),
  FOREIGN KEY (muscle_group_id) REFERENCES muscle_groups (muscle_group_id)
);

CREATE TABLE workouts (
  workout_id       INT          NOT NULL,
  user_id          INT          NOT NULL,
  title            VARCHAR(100) NOT NULL,
  workout_date     DATE         NOT NULL,
  duration_minutes INT          NOT NULL,
  PRIMARY KEY (workout_id),
  FOREIGN KEY (user_id) REFERENCES users (user_id)
);

CREATE TABLE workout_sets (
  workout_id  INT           NOT NULL,
  exercise_id INT           NOT NULL,
  set_number  INT           NOT NULL,
  reps        INT           NOT NULL,
  weight_kg   DECIMAL(6,2)  NOT NULL,
  PRIMARY KEY (workout_id, exercise_id, set_number),
  FOREIGN KEY (workout_id)  REFERENCES workouts (workout_id),
  FOREIGN KEY (exercise_id) REFERENCES exercises (exercise_id)
);

-- ============ PHASE 3: INSERTS ============
INSERT INTO users VALUES
 (1, 'alex_lifts',  'alex@example.com',  '2026-01-05'),
 (2, 'maria_fit',   'maria@example.com', '2026-02-14'),
 (3, 'jordan_g',    'jordan@example.com','2026-03-01'),
 (4, 'sam_strong',  'sam@example.com',   '2026-03-20'),
 (5, 'priya_runs',  'priya@example.com', '2026-04-02');

INSERT INTO equipment VALUES
 (1, 'Barbell'),
 (2, 'Dumbbell'),
 (3, 'Machine'),
 (4, 'Bodyweight'),
 (5, 'Cable');

INSERT INTO muscle_groups VALUES
 (1, 'Chest'),
 (2, 'Back'),
 (3, 'Quadriceps'),
 (4, 'Shoulders'),
 (5, 'Triceps'),
 (6, 'Glutes');

INSERT INTO exercises VALUES
 (1, 1, 'Barbell Bench Press'),
 (2, 1, 'Barbell Squat'),
 (3, 1, 'Deadlift'),
 (4, 4, 'Pull-Up'),
 (5, 2, 'Dumbbell Shoulder Press'),
 (6, 5, 'Cable Triceps Pushdown');

INSERT INTO exercise_muscle_groups VALUES
 (1, 1, TRUE),  (1, 5, FALSE), (1, 4, FALSE),
 (2, 3, TRUE),  (2, 6, FALSE),
 (3, 2, TRUE),  (3, 6, FALSE),
 (4, 2, TRUE),
 (5, 4, TRUE),  (5, 5, FALSE),
 (6, 5, TRUE);

INSERT INTO workouts VALUES
 (1, 1, 'Push Day',    '2026-05-01', 60),
 (2, 1, 'Leg Day',     '2026-05-03', 75),
 (3, 2, 'Pull Day',    '2026-05-02', 55),
 (4, 3, 'Full Body',   '2026-05-04', 70),
 (5, 4, 'Push Day',    '2026-05-05', 50),
 (6, 2, 'Leg Day',     '2026-05-06', 65);

INSERT INTO workout_sets VALUES
 (1, 1, 1, 8, 80.00), (1, 1, 2, 8, 80.00), (1, 1, 3, 6, 85.00),
 (1, 5, 1, 10, 22.50), (1, 5, 2, 10, 22.50),
 (1, 6, 1, 12, 30.00),
 (2, 2, 1, 5, 110.00), (2, 2, 2, 5, 110.00), (2, 2, 3, 5, 115.00),
 (3, 4, 1, 8, 0.00), (3, 4, 2, 7, 0.00),
 (3, 3, 1, 5, 100.00), (3, 3, 2, 5, 105.00),
 (4, 1, 1, 10, 60.00), (4, 2, 1, 8, 90.00), (4, 3, 1, 5, 120.00),
 (5, 1, 1, 5, 100.00), (5, 1, 2, 5, 100.00), (5, 5, 1, 8, 25.00),
 (6, 2, 1, 6, 70.00), (6, 2, 2, 6, 70.00);

-- ============ PHASE 3: ANALYTICAL QUERIES ============

-- Query 1: Total training volume (reps x weight) and workout count per user.
-- Insight: who is doing the most work, ranked for a leaderboard.
SELECT u.username,
       COUNT(DISTINCT w.workout_id)       AS workouts_logged,
       SUM(ws.reps * ws.weight_kg)        AS total_volume_kg
FROM users u
JOIN workouts w      ON w.user_id = u.user_id
JOIN workout_sets ws ON ws.workout_id = w.workout_id
GROUP BY u.user_id, u.username
ORDER BY total_volume_kg DESC;

-- Query 2: Most-trained muscle groups (primary targets) by total sets.
-- Insight: which muscles the community trains most (guides content/recommendations).
SELECT mg.name                AS muscle_group,
       COUNT(*)               AS total_sets,
       COUNT(DISTINCT ex.exercise_id) AS exercises_used
FROM workout_sets ws
JOIN exercises ex              ON ex.exercise_id = ws.exercise_id
JOIN exercise_muscle_groups emg ON emg.exercise_id = ex.exercise_id
                               AND emg.is_primary = TRUE
JOIN muscle_groups mg          ON mg.muscle_group_id = emg.muscle_group_id
GROUP BY mg.muscle_group_id, mg.name
ORDER BY total_sets DESC;

-- Query 3: Each user's personal record (heaviest set) per exercise, using a subquery.
-- Insight: powers the "Personal Records" screen in the app.
SELECT u.username, ex.name AS exercise, pr.max_weight_kg
FROM (
    SELECT w.user_id, ws.exercise_id, MAX(ws.weight_kg) AS max_weight_kg
    FROM workout_sets ws
    JOIN workouts w ON w.workout_id = ws.workout_id
    WHERE ws.weight_kg > 0
    GROUP BY w.user_id, ws.exercise_id
) pr
JOIN users u      ON u.user_id = pr.user_id
JOIN exercises ex ON ex.exercise_id = pr.exercise_id
ORDER BY u.username, pr.max_weight_kg DESC;
