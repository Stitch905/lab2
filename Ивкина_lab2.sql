SELECT DISTINCT Depo.*
FROM Depo
JOIN Tracks ON Depo.depo_id = Tracks.depo_id
WHERE Tracks.is_free = TRUE AND Tracks.is_electrified = TRUE;

SELECT Tracks.*
FROM Tracks
JOIN Depo ON Tracks.depo_id = Depo.depo_id
WHERE Depo.name LIKE '%Krasnopresnenskoe%' 
  AND Tracks.is_free = TRUE 
  AND Tracks.track_length > 100;

CREATE TABLE Free_electrified_tracks AS
SELECT Depo.depo_id, Depo.name, Depo.parking_spots, Depo.repair_spots, Depo.adres, Depo.contact_phone,
       Tracks.track_number, Tracks.purpose, Tracks.track_length, Tracks.is_free, Tracks.is_electrified
FROM Depo
JOIN Tracks ON Depo.depo_id = Tracks.depo_id
WHERE Tracks.is_free = TRUE AND Tracks.is_electrified = TRUE;

INSERT INTO Free_electrified_tracks
SELECT Depo.depo_id, Depo.name, Depo.parking_spots, Depo.repair_spots, Depo.adres, Depo.contact_phone,
       NULL, NULL, NULL, NULL, NULL
FROM Depo
WHERE NOT EXISTS (
    SELECT 1 FROM Tracks 
    WHERE Tracks.depo_id = Depo.depo_id AND Tracks.purpose = 'Repair'
);

UPDATE Free_electrified_tracks
SET parking_spots = repair_spots,
    repair_spots = parking_spots;

DELETE FROM Free_electrified_tracks
WHERE is_free = TRUE;

SELECT Depo.name, COUNT(Tracks.track_number) AS tracks_count, AVG(Tracks.track_length) AS avg_length
FROM Depo
LEFT JOIN Tracks ON Depo.depo_id = Tracks.depo_id
GROUP BY Depo.depo_id, Depo.name;