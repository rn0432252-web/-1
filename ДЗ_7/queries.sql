-- 1. Pre-flight Checklist
SELECT relname, last_analyze, last_autoanalyze, n_mod_since_analyze
FROM pg_stat_user_tables
WHERE relname = 'flights';

-- 2. Анализ кэша: до прогрева
EXPLAIN (ANALYZE, BUFFERS)
SELECT f.flight_id, f.flight_no, tf.ticket_no, tf.amount
FROM flights f
JOIN ticket_flights tf ON f.flight_id = tf.flight_id
WHERE f.scheduled_departure >= '2017-08-01'
  AND f.scheduled_departure <  '2017-09-01';

-- 2. Прогрев
CREATE EXTENSION IF NOT EXISTS pg_prewarm;
SELECT pg_prewarm('flights');
SELECT pg_prewarm('ticket_flights');

-- 2. После прогрева
EXPLAIN (ANALYZE, BUFFERS)
SELECT f.flight_id, f.flight_no, tf.ticket_no, tf.amount
FROM flights f
JOIN ticket_flights tf ON f.flight_id = tf.flight_id
WHERE f.scheduled_departure >= '2017-08-01'
  AND f.scheduled_departure <  '2017-09-01';

-- 3. work_mem: до увеличения
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_id, amount FROM ticket_flights ORDER BY amount DESC;

-- 3. work_mem: после увеличения
SET work_mem = '256MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_id, amount FROM ticket_flights ORDER BY amount DESC;

-- 4. Сравнение индексов
CREATE TABLE test_skew (id SERIAL PRIMARY KEY, payload TEXT);
INSERT INTO test_skew (payload)
SELECT 'payload_' || i FROM generate_series(1, 100000) AS i;
CREATE INDEX idx_test_skew_btree ON test_skew(id);
CREATE INDEX idx_test_skew_brin ON test_skew USING BRIN(id);
SELECT relname, pg_size_pretty(pg_relation_size(oid))
FROM pg_class
WHERE relname LIKE 'idx_test_skew_%';

-- 5. pg_stat_statements
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SELECT pg_stat_statements_reset();
SELECT COUNT(*) FROM ticket_flights;
SELECT query, calls, total_exec_time::numeric(10,2) AS total_ms,
       mean_exec_time::numeric(10,2) AS avg_ms,
       shared_blks_read, temp_blks_written
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 10;
