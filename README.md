# Advanced SQL: 10 Business Questions

SQLite, window functions, CTEs and CASE on a sample shop database (2026).

- `build_db.py` creates `shop.db`
- `queries.sql` has the 10 questions and queries
- `run.py` runs them and writes `results.md`

## Run
`python build_db.py && python run.py`

## Choices
CTEs keep each step readable. Window functions calculate rankings and totals without losing rows. LEFT JOIN keeps customers who did not return.

## Note
The data is randomly generated, so the results show the method, not real business behaviour. Later cohorts have fewer months to observe.

## What I would do differently next time
Use a real dataset with several years, and add a cohort retention heatmap.
