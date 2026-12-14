-- 1. Выполненные рейсы из Москвы за август 2017
SELECT flight_no, departure_airport, actual_departure
FROM flights
WHERE status = 'Arrived' 
  AND departure_airport IN ('SVO', 'DME', 'VKO')
  AND actual_departure >= '2017-08-01' AND actual_departure < '2017-09-01'
ORDER BY actual_departure ASC;

-- 2. Рейсы с опозданием более 2 часов
SELECT flight_no, scheduled_arrival, actual_arrival, 
       EXTRACT(EPOCH FROM (actual_arrival - scheduled_arrival)) / 60 AS delay_minutes
FROM flights
WHERE actual_arrival - scheduled_arrival > INTERVAL '2 hours'
ORDER BY delay_minutes DESC;

-- 3. Рейсы PG04 (PG0400-PG0499)
SELECT flight_no, COUNT(*) AS flights_count
FROM flights
WHERE flight_no LIKE 'PG04%'
  AND status = 'Arrived'
GROUP BY flight_no
ORDER BY flights_count DESC;

-- 4. Аэропорты с >500 рейсов и средним опозданием
SELECT departure_airport, COUNT(*) AS total_flights,
       AVG(EXTRACT(EPOCH FROM (actual_arrival - scheduled_arrival)) / 60) AS avg_delay_minutes
FROM flights
GROUP BY departure_airport
HAVING COUNT(*) > 500
ORDER BY avg_delay_minutes DESC;

-- 5. Топ-10 самых дорогих проданных билетов
SELECT t.passenger_name, tf.amount, f.flight_no, 
       a1.city AS departure_city, a2.city AS arrival_city
FROM ticket_flights tf
JOIN tickets t ON tf.ticket_no = t.ticket_no
JOIN flights f ON tf.flight_id = f.flight_id
JOIN airports a1 ON f.departure_airport = a1.airport_code
JOIN airports a2 ON f.arrival_airport = a2.airport_code
ORDER BY tf.amount DESC
LIMIT 10;

-- 6. Все аэропорты с количеством вылетающих рейсов (включая без рейсов)
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS flights_count
FROM airports a
LEFT JOIN flights f ON a.airport_code = f.departure_airport
GROUP BY a.airport_code, a.airport_name
ORDER BY flights_count DESC;

-- 7. Топ-5 пассажиров по суммарным тратам
SELECT t.passenger_id, t.passenger_name, COUNT(tf.ticket_no) AS flights_count, 
       SUM(tf.amount) AS total_spent
FROM tickets t
JOIN ticket_flights tf ON t.ticket_no = tf.ticket_no
GROUP BY t.passenger_id, t.passenger_name
ORDER BY total_spent DESC
LIMIT 5;

-- 8. ROLLUP: помесячная выручка за 2017 с итогом, >10 млрд (итог сохраняется)
SELECT 
    COALESCE(EXTRACT(MONTH FROM f.scheduled_departure)::text, 'ИТОГО') AS month,
    SUM(tf.amount) AS revenue
FROM ticket_flights tf
JOIN flights f ON tf.flight_id = f.flight_id
WHERE f.scheduled_departure >= '2017-01-01' AND f.scheduled_departure < '2018-01-01'
GROUP BY ROLLUP (EXTRACT(MONTH FROM f.scheduled_departure))
HAVING SUM(tf.amount) > 10000000000 OR EXTRACT(MONTH FROM f.scheduled_departure) IS NULL
ORDER BY month;

-- 9. LEFT JOIN: прибывшие рейсы по аэропортам (условие в ON)
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS arrived_flights
FROM airports a
LEFT JOIN flights f ON a.airport_code = f.arrival_airport AND f.status = 'Arrived'
GROUP BY a.airport_code, a.airport_name
ORDER BY arrived_flights DESC;

-- 9. Контрольный запуск: условие в WHERE (теряет аэропорты без рейсов)
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS arrived_flights
FROM airports a
LEFT JOIN flights f ON a.airport_code = f.arrival_airport
WHERE f.status = 'Arrived'
GROUP BY a.airport_code, a.airport_name
ORDER BY arrived_flights DESC;

-- 10. Sargability: неоптимизированный запрос (EXTRACT)
SELECT flight_no, actual_departure
FROM flights
WHERE status = 'Arrived'
  AND EXTRACT(DOW FROM actual_departure) IN (0, 6)
  AND actual_departure >= '2017-08-01' AND actual_departure < '2017-09-01';

-- 10. Sargability: оптимизированный запрос (диапазоны дат)
SELECT flight_no, actual_departure
FROM flights
WHERE status = 'Arrived'
  AND actual_departure >= '2017-08-01' AND actual_departure < '2017-09-01'
  AND (actual_departure::date IN (
      SELECT generate_series('2017-08-01'::date, '2017-08-31'::date, '1 day')::date 
      WHERE EXTRACT(DOW FROM generate_series('2017-08-01'::date, '2017-08-31'::date, '1 day')) IN (0, 6)
  ));

-- 11. ANTI-JOIN: NOT IN
SELECT f.flight_no
FROM flights f
WHERE f.flight_id NOT IN (
    SELECT tf.flight_id 
    FROM ticket_flights tf 
    WHERE tf.fare_conditions = 'Business'
);

-- 11. ANTI-JOIN: NOT EXISTS
SELECT f.flight_no
FROM flights f
WHERE NOT EXISTS (
    SELECT 1 FROM ticket_flights tf 
    WHERE tf.flight_id = f.flight_id 
      AND tf.fare_conditions = 'Business'
);

-- 12. Index Only Scan: до индекса
SELECT status, COUNT(*) FROM flights GROUP BY status;

-- 12. Создаем индекс
CREATE INDEX idx_flights_status ON flights(status);

-- 12. После индекса
SELECT status, COUNT(*) FROM flights GROUP BY status;
