-- Lists the drivers whose tyre record misses a pit stop.
-- After a real stop, a new stint should start on the lap out of the pits.
-- Some races list the new stint one lap early, so that is allowed too.

SELECT DISTINCT
    laps.session_key,
    laps.driver_number
FROM laps
LEFT JOIN stints
    ON laps.session_key = stints.session_key
    AND laps.driver_number = stints.driver_number
    AND stints.lap_start BETWEEN laps.lap_number - 1 AND laps.lap_number
WHERE laps.is_pit_out_lap = 1
    AND laps.lap_number > 1
    AND stints.lap_start IS NULL;
