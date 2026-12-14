# LiftLog: Workout Tracker Database

Author: Md Rahidul Islam  
Repository: https://github.com/rhdxprm/liftlog

Final project: a relational backend for a workout-tracking app (3NF, 7 tables).

## Files
- `liftlog.dbml`: schema for dbdiagram.io
- `liftlog.pdf`: exported ERD canvas
- `liftlog.sql`: DDL + sample data + 3 analytical queries
- `LiftLog_Presentation.pptx`: 5-minute presentation slides

## Design
Users log **workouts**; each workout contains **workout_sets** (junction of workouts and exercises, M:N).
**exercises** use one **equipment** type and target many **muscle_groups** via the **exercise_muscle_groups** junction (M:N).

## Analytical queries
1. **Training volume leaderboard:** total reps x weight and workout count per user (LEFT JOINs keep users with no workouts).
2. **Most-trained muscle groups:** total sets per primary muscle group (4-table JOIN through a junction table).
3. **Personal records:** each user's heaviest set per exercise (subquery plus JOINs).

## Run it
The script was tested in SQLite (DB Browser for SQLite). Open a new database, go to Execute SQL, paste `liftlog.sql`, and run it.

```
sqlite3 liftlog.db < liftlog.sql
```

For PostgreSQL or MySQL, remove the `PRAGMA foreign_keys = ON;` line first.
