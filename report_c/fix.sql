-- Report C: Your Recent Listening

-- Bottleneck:
-- The existing composite index supports filtering
-- and ordering but requires heap access to retrieve
-- track_id for the join.

-- Solution:
-- Replace the composite index with a covering index
-- that includes track_id.

CREATE INDEX IF NOT EXISTS idx_plays_user_played_at_covering
    ON plays (user_id, played_at)
    INCLUDE (track_id);

-- Remove the overlapping index.
DROP INDEX IF EXISTS idx_plays_user_played_at;

-- Update visibility information and planner statistics.
-- Execute outside an explicit transaction.
VACUUM ANALYZE plays;

-- Optimized query
SELECT p.played_at,
       s.title
FROM plays p
         JOIN songs s ON s.song_id = p.track_id
WHERE p.user_id = 1
ORDER BY p.played_at DESC
LIMIT 50;

EXPLAIN (ANALYZE, BUFFERS)
SELECT p.played_at,
       s.title
FROM plays p
         JOIN songs s ON s.song_id = p.track_id
WHERE p.user_id = 1
ORDER BY p.played_at DESC
LIMIT 50;


EXPLAIN (ANALYZE, BUFFERS)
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