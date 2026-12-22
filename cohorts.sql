-- Cumulative revenue per original install, in cents.
-- The cutoff is exclusive. Only complete seven-day windows qualify.
WITH
settings(cutoff) AS (VALUES ('2026-01-19')),
cohorts(id, start_date) AS (
  VALUES (1,'2026-01-05'), (2,'2026-01-05'), (3,'2026-01-12')
),
payments(id, paid_on, cents) AS (
  VALUES (1,'2026-01-05',1200), (1,'2026-01-12',600),
         (3,'2026-01-19',800)
),
weeks(age) AS (VALUES (1),(2)),
windows AS (
  SELECT id, start_date, age, date(start_date, '+' || (7 * age) || ' days') AS end_date
  FROM cohorts CROSS JOIN weeks
)
SELECT w.start_date, w.age, count(DISTINCT w.id) AS installs,
       round(1.0 * coalesce(sum(p.cents),0) / count(DISTINCT w.id), 2) AS cents_per_install
FROM windows w CROSS JOIN settings s
LEFT JOIN payments p ON p.id = w.id
  AND p.paid_on >= w.start_date AND p.paid_on < w.end_date
WHERE w.end_date <= s.cutoff
GROUP BY w.start_date, w.age
ORDER BY w.start_date, w.age;
