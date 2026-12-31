-- Labels each lap with the first rule that removes it.
-- Laps with no label are the clean laps.

UPDATE lap_tyres
SET removed_because = '1. first lap'
WHERE lap_number = 1;

UPDATE lap_tyres
SET removed_because = '2. lap into the pits'
WHERE removed_because IS NULL
    AND (pit_visit IS NOT NULL OR next_lap_leaves_pits = 1);

UPDATE lap_tyres
SET removed_because = '3. lap out of the pits'
WHERE removed_because IS NULL
    AND leaves_pits = 1;

UPDATE lap_tyres
SET removed_because = '4. no lap time'
WHERE removed_because IS NULL
    AND lap_duration IS NULL;

UPDATE lap_tyres
SET removed_because = '5. wet-weather tyre'
WHERE removed_because IS NULL
    AND compound IN ('INTERMEDIATE', 'WET');

UPDATE lap_tyres
SET removed_because = '6. tyre not known'
WHERE removed_because IS NULL
    AND (compound IS NULL OR compound = 'UNKNOWN');

UPDATE lap_tyres
SET removed_because = '7. tyre record misses a pit stop'
WHERE removed_because IS NULL
    AND missed_stop IS NOT NULL;
