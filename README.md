# LiftLog: Workout Tracker Database

Final project: a relational backend for a workout-tracking app (3NF, 7 tables).

## Files
- `liftlog.dbml`: schema for dbdiagram.io
- `liftlog.pdf`: exported ERD canvas (see steps below)
- `liftlog.sql`: DDL + sample data + 3 analytical queries

## Design
Users log **workouts**; each workout contains **workout_sets** (junction of workouts and exercises, M:N).
**exercises** use one **equipment** type and target many **muscle_groups** via the **exercise_muscle_groups** junction (M:N).

## Run it
```
sqlite3 liftlog.db < liftlog.sql      # or psql -f liftlog.sql
```
