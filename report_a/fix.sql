-- Report A: Your Top Songs This Year

-- Bottleneck:
-- PostgreSQL performed a parallel sequential scan on
-- approximately 3 million rows to retrieve 10,040
-- matching plays.

-- Solution:
-- Create a composite B-tree index with user_id first
-- for equality filtering and played_at second for
-- date range filtering.

-- Results:
-- Before execution time: 123.094 ms
-- After execution time:   30.183 ms
-- Execution time reduction: 75.48%

CREATE INDEX IF NOT EXISTS idx_plays_user_played_at
    ON plays (user_id, played_at);

ANALYZE plays;

SELECT s.song_id,
       s.title,
       COUNT(*) AS play_count
FROM plays p
         JOIN songs s ON s.song_id = p.track_id
WHERE p.user_id = 1
  AND p.played_at >= '2025-01-01'
  AND p.played_at < '2026-01-01'
GROUP BY s.song_id, s.title
ORDER BY play_count DESC, s.song_id ASC
LIMIT 20;