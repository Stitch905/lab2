-- 1. Вывести информацию обо всех депо, имеющих свободные электрифицированные пути.
SELECT DISTINCT Depo.*
FROM Depo
JOIN Tracks ON Depo.depo_id = Tracks.depo_id
WHERE Tracks.is_free = TRUE AND Tracks.is_electrified = TRUE;

-- 2. Вывести информацию обо всех свободных путях длиной более 100 м, находящихся в Краснопресненском трамвайном депо.
SELECT Tracks.*
FROM Tracks
JOIN Depo ON Tracks.depo_id = Depo.depo_id
WHERE Depo.name LIKE '%Краснопресненское%' 
  AND Tracks.is_free = TRUE 
  AND Tracks.track_length > 100;

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием информации о путях в этих депо.
CREATE TABLE Free_electrified_tracks AS
SELECT Depo.depo_id, Depo.name, Depo.parking_spots, Depo.repair_spots, Depo.adres, Depo.contact_phone,
       Tracks.track_number, Tracks.purpose, Tracks.track_length, Tracks.is_free, Tracks.is_electrified
FROM Depo
JOIN Tracks ON Depo.depo_id = Tracks.depo_id
WHERE Tracks.is_free = TRUE AND Tracks.is_electrified = TRUE;

-- 4. Добавить в созданную таблицу депо, в которых нет ни одного пути для ремонта трамваев.
INSERT INTO Free_electrified_tracks
SELECT Depo.depo_id, Depo.name, Depo.parking_spots, Depo.repair_spots, Depo.adres, Depo.contact_phone,
       NULL, NULL, NULL, NULL, NULL
FROM Depo
WHERE Depo.depo_id NOT IN (
    SELECT depo_id FROM Tracks WHERE purpose = 'Repair'
);

-- 5. В созданной таблице поменять местами количества парковочных и ремонтных мест во всех депо.
UPDATE Free_electrified_tracks
SET parking_spots = repair_spots,
    repair_spots = parking_spots;

-- 6. Удалить из созданной таблицы все депо, имеющие свободные пути.
DELETE FROM Free_electrified_tracks
WHERE is_free = TRUE;

-- 7. Посчитать количество путей и среднюю длину пути для каждого депо.
SELECT Depo.name, COUNT(Tracks.track_number) AS tracks_count, AVG(Tracks.track_length) AS avg_length
FROM Depo
JOIN Tracks ON Depo.depo_id = Tracks.depo_id
GROUP BY Depo.depo_id, Depo.name;