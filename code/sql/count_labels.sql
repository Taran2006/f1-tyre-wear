-- Counts the laps that each rule removed.
-- The row with no label counts the clean laps.

SELECT removed_because, COUNT(*) AS number_of_laps
FROM lap_tyres
GROUP BY removed_because
ORDER BY removed_because;
