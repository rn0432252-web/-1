-- 1. Фильтрация по дате и сортировка (вылеты после 1 июля 2017)
SELECT flight_no, scheduled_departure 
FROM flights 
WHERE scheduled_departure > '2017-07-01' 
ORDER BY scheduled_departure ASC;

-- 2. Фильтрация по времени и сортировка (уже прилетевшие рейсы, новые сверху)
SELECT flight_no, actual_arrival 
FROM flights 
WHERE actual_arrival IS NOT NULL 
ORDER BY actual_arrival DESC;

-- 3. Фильтрация и сортировка (отмененные рейсы)
SELECT flight_no, scheduled_departure, status 
FROM flights 
WHERE status = 'Cancelled' 
ORDER BY flight_no ASC;

-- 4. Агрегация и группировка (сколько рейсов у каждого типа самолета)
SELECT aircraft_code, COUNT(*) as total_flights
FROM flights
GROUP BY aircraft_code;

-- 5. Агрегация и группировка (средняя цена билета на каждый рейс)
SELECT flight_id, AVG(amount) as avg_price
FROM ticket_flights
GROUP BY flight_id;

-- 6. Агрегация и группировка (общее количество проданных билетов по каждому рейсу)
SELECT flight_id, COUNT(*) as tickets_sold
FROM ticket_flights
GROUP BY flight_id
ORDER BY tickets_sold DESC;

-- 7. INNER JOIN (города вылета и прилета для каждого рейса)
SELECT f.flight_no, a1.city as departure_city, a2.city as arrival_city
FROM flights f
INNER JOIN airports a1 ON f.departure_airport = a1.airport_code
INNER JOIN airports a2 ON f.arrival_airport = a2.airport_code;

-- 8. LEFT JOIN (все рейсы и количество посадочных талонов, даже если их 0)
SELECT f.flight_no, COUNT(b.passenger_id) as boardings_count
FROM flights f
LEFT JOIN boardings b ON f.flight_id = b.flight_id
GROUP BY f.flight_no;

-- 9. RIGHT JOIN (все аэропорты и рейсы, которые в них прилетают)
SELECT a.city, f.flight_no
FROM flights f
RIGHT JOIN airports a ON f.arrival_airport = a.airport_code;

-- 10. JOIN с 3 таблицами (билет, рейс, сумма)
SELECT t.ticket_no, f.flight_no, tf.amount
FROM tickets t
JOIN ticket_flights tf ON t.ticket_no = tf.ticket_no
JOIN flights f ON tf.flight_id = f.flight_id;RIGHT JOIN airports a ON f.departure_airport = a.airport_code;
