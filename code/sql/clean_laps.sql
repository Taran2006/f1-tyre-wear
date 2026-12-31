-- Keeps the laps that no rule removed.

SELECT
    session_key,
    location,
    driver_number,
    driver,
    lap_number,
    lap_duration,
    compound,
    tyre_age
FROM lap_tyres
WHERE removed_because IS NULL
ORDER BY session_key, driver_number, lap_number;
