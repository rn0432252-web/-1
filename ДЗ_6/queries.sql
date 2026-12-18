-- Задание 1: статистика
SELECT attname, n_distinct, null_frac
FROM pg_stats
WHERE tablename = 'boarding_passes';

-- Задание 2: неоптимизированный
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no, scheduled_departure
FROM flights
WHERE status = 'Arrived'
  AND EXTRACT(DOW FROM scheduled_departure) IN (0, 6)
  AND scheduled_departure >= '2017-08-01' AND scheduled_departure < '2017-09-01';

-- Задание 2: оптимизированный
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no, scheduled_departure
FROM flights
WHERE status = 'Arrived'
  AND scheduled_departure >= '2017-08-01' AND scheduled_departure < '2017-09-01'
  AND scheduled_departure::date IN (
      SELECT d::date FROM generate_series('2017-08-01'::date, '2017-08-31'::date, '1 day') d
      WHERE EXTRACT(DOW FROM d) IN (0, 6)
  );

-- Задание 2: создание индекса
CREATE INDEX idx_flights_status_departure ON flights(status, scheduled_departure);

-- Задание 2: повторный оптимизированный план
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no, scheduled_departure
FROM flights
WHERE status = 'Arrived'
  AND scheduled_departure >= '2017-08-01' AND scheduled_departure < '2017-09-01'
  AND scheduled_departure::date IN (
      SELECT d::date FROM generate_series('2017-08-01'::date, '2017-08-31'::date, '1 day') d
      WHERE EXTRACT(DOW FROM d) IN (0, 6)
  );

-- Задание 3: запрос
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM ticket_flights
WHERE fare_conditions = 'Business' AND amount > 50000;

-- Задание 3: частичный индекс
CREATE INDEX idx_business_high_price ON ticket_flights(amount) WHERE fare_conditions = 'Business';

-- Задание 3: повторный план
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM ticket_flights
WHERE fare_conditions = 'Business' AND amount > 50000;
