-- Counts the rows after each join.
-- With LEFT JOIN, every count should stay the same as the number of laps.

SELECT 'laps before any join' AS step, COUNT(*) AS number_of_rows
FROM laps;

SELECT 'after joining races' AS step, COUNT(*) AS number_of_rows
FROM laps
INNER JOIN sessions
    ON laps.session_key = sessions.session_key;

SELECT 'after joining drivers' AS step, COUNT(*) AS number_of_rows
FROM laps
INNER JOIN drivers
    ON laps.session_key = drivers.session_key
    AND laps.driver_number = drivers.driver_number;

SELECT 'after joining tyres' AS step, COUNT(*) AS number_of_rows
FROM laps
LEFT JOIN stints
    ON laps.session_key = stints.session_key
    AND laps.driver_number = stints.driver_number
    AND laps.lap_number BETWEEN stints.lap_start AND stints.lap_end;

SELECT 'after joining pit visits' AS step, COUNT(*) AS number_of_rows
FROM laps
LEFT JOIN pit
    ON laps.session_key = pit.session_key
    AND laps.driver_number = pit.driver_number
    AND laps.lap_number = pit.lap_number;

SELECT 'after joining the next lap' AS step, COUNT(*) AS number_of_rows
FROM laps
LEFT JOIN laps AS next_lap
    ON laps.session_key = next_lap.session_key
    AND laps.driver_number = next_lap.driver_number
    AND laps.lap_number + 1 = next_lap.lap_number;

SELECT 'after joining missed stops' AS step, COUNT(*) AS number_of_rows
FROM laps
LEFT JOIN missed_stops
    ON laps.session_key = missed_stops.session_key
    AND laps.driver_number = missed_stops.driver_number;

-- INNER JOIN drops the laps that match no tyre
SELECT 'laps that match a tyre' AS step, COUNT(*) AS number_of_rows
FROM laps
INNER JOIN stints
    ON laps.session_key = stints.session_key
    AND laps.driver_number = stints.driver_number
    AND laps.lap_number BETWEEN stints.lap_start AND stints.lap_end;
