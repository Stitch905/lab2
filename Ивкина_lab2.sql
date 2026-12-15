-- 1. Вывести информацию обо всех депо, имеющих свободные электрифицированные пути.
SELECT DISTINCT d.*
FROM Depo d
JOIN Tracks t ON t.depo_id = d.depo_id
WHERE t.is_free = TRUE
  AND t.is_electrified = TRUE;

-- 2. Вывести информацию обо всех свободных путях длиной более 100 м, находящихся в Краснопресненском трамвайном депо.
SELECT t.*
FROM Tracks t
JOIN Depo d ON d.depo_id = t.depo_id
WHERE d.name LIKE '%Краснопресненское%'
  AND t.is_free = TRUE
  AND t.track_length > 100;

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием информации о путях в этих депо.
CREATE TABLE Free_electrified_tracks AS
SELECT
    d.depo_id,
    d.name,
    d.parking_spots,
    d.repair_spots,
    d.adres,
    d.contact_phone,
    t.track_number,
    t.purpose,
    t.track_length,
    t.is_free,
    t.is_electrified
FROM Depo d
JOIN Tracks t ON t.depo_id = d.depo_id
WHERE t.is_free = TRUE
  AND t.is_electrified = TRUE;

-- 4. Добавить в созданную таблицу депо, в которых нет ни одного пути для ремонта трамваев.
INSERT INTO Free_electrified_tracks (
    depo_id, name, parking_spots, repair_spots, adres, contact_phone
)
SELECT
    d.depo_id,
    d.name,
    d.parking_spots,
    d.repair_spots,
    d.adres,
    d.contact_phone
FROM Depo d
WHERE NOT EXISTS (
    SELECT 1
    FROM Tracks t
    WHERE t.depo_id = d.depo_id
      AND t.purpose = 'Repair'
);

-- 5. В созданной таблице поменять местами количества парковочных и ремонтных мест во всех депо.
UPDATE Free_electrified_tracks
SET parking_spots = repair_spots,
    repair_spots = parking_spots;

-- 6. Удалить из созданной таблицы все депо, имеющие свободные пути.
DELETE FROM Free_electrified_tracks f
WHERE EXISTS (
    SELECT 1
    FROM Tracks t
    WHERE t.depo_id = f.depo_id
      AND t.is_free = TRUE
);

-- 7. Посчитать количество путей и среднюю длину пути для каждого депо.
SELECT
    d.name,
    COUNT(t.track_number) AS tracks_count,
    ROUND(AVG(t.track_length), 2) AS avg_length
FROM Depo d
LEFT JOIN Tracks t ON t.depo_id = d.depo_id
GROUP BY d.depo_id, d.name
ORDER BY d.depo_id;
