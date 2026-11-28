-- Report B: Top Listeners This Month

-- Bottleneck:
-- Applying DATE() to played_at made the predicate
-- non-SARGable, resulting in a parallel sequential
-- scan of approximately 3 million rows.

-- Solution:
-- Replace DATE() with a direct timestamp range
-- to utilize the existing idx_plays_played_at index.

-- Measured results (latest run):
-- Before execution time: 291.013 ms
-- After execution time:  270.098 ms
-- Execution time reduction: 7.19%

SELECT a.account_id,
       a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM accounts a
         JOIN plays p ON p.user_id = a.account_id
WHERE p.played_at >= '2025-12-01'
  AND p.played_at < '2026-01-01'
GROUP BY a.account_id, a.name
ORDER BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT 20;