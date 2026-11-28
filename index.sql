-- Reports A and C: Supports listener equality,
-- date range filtering, ordering and index-only scans.
CREATE INDEX IF NOT EXISTS idx_plays_user_played_at_covering
    ON plays (user_id, played_at)
    INCLUDE (track_id);

-- Report B: Supports date range filtering
-- across all listeners.
CREATE INDEX IF NOT EXISTS idx_plays_played_at
    ON plays (played_at);