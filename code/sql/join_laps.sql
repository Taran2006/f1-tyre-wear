-- Makes one row per lap, with its race, its driver and its tyre.
-- LEFT JOIN keeps the laps that match no tyre, no pit visit or no next lap.

SELECT
    laps.session_key,
    sessions.location,
    laps.driver_number,
    drivers.name_acronym AS driver,
    laps.lap_number,
    laps.lap_duration,
    stints.compound,
    laps.lap_number - stints.lap_start + stints.tyre_age_at_start AS tyre_age,
    pit.lap_number AS pit_visit,
    next_lap.is_pit_out_lap AS next_lap_leaves_pits,
    laps.is_pit_out_lap AS leaves_pits,
    missed_stops.driver_number AS missed_stop,
    NULL AS removed_because
FROM laps
INNER JOIN sessions
    ON laps.session_key = sessions.session_key
INNER JOIN drivers
    ON laps.session_key = drivers.session_key
    AND laps.driver_number = drivers.driver_number
LEFT JOIN stints
    ON laps.session_key = stints.session_key
    AND laps.driver_number = stints.driver_number
    AND laps.lap_number BETWEEN stints.lap_start AND stints.lap_end
LEFT JOIN pit
    ON laps.session_key = pit.session_key
    AND laps.driver_number = pit.driver_number
    AND laps.lap_number = pit.lap_number
LEFT JOIN laps AS next_lap
    ON laps.session_key = next_lap.session_key
    AND laps.driver_number = next_lap.driver_number
    AND laps.lap_number + 1 = next_lap.lap_number
LEFT JOIN missed_stops
    ON laps.session_key = missed_stops.session_key
    AND laps.driver_number = missed_stops.driver_number;
