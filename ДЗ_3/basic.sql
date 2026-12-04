-- 1. Фильтрация по дате + сортировка (вылеты после 1 сентября)
SELECT flight_no, scheduled_departure 
FROM flights 
WHERE scheduled_departure > '2023-09-01' 
ORDER BY scheduled_departure ASC;

-- 2. Фильтрация по времени + сортировка (рейсы, которые уже прилетели, самые новые сверху)
SELECT flight_no, actual_arrival 
FROM flights 
WHERE actual_arrival IS NOT NULL 
ORDER BY actual_arrival DESC;

-- 3. Фильтрация + сортировка (рейсы со статусом 'Cancelled', сортируем по номеру)
SELECT flight_no, status 
FROM flights 
WHERE status = 'Cancelled' 
ORDER BY flight_no;

-- 4. Агрегация и группировка (сколько всего рейсов у каждого типа самолета)
SELECT aircraft_code, COUNT(*) as total_flights
FROM flights
GROUP BY aircraft_code;

-- 5. Агрегация и группировка (средняя цена билета на каждый рейс)
SELECT flight_id, AVG(amount) as avg_price
FROM ticket_flights
GROUP BY flight_id;

-- 6. Агрегация и группировка (общая выручка по каждому рейсу)
SELECT flight_id, SUM(amount) as total_money
FROM ticket_flights
GROUP BY flight_id
ORDER BY total_money DESC;

-- 7. INNER JOIN (вывести города вылета и прилета для каждого рейса)
SELECT f.flight_no, a1.city as departure_city, a2.city as arrival_city
FROM flights f
INNER JOIN airports a1 ON f.departure_airport = a1.airport_code
INNER JOIN airports a2 ON f.arrival_airport = a2.airport_code;

-- 8. LEFT JOIN (вывести все рейсы и количество проданных билетов, даже если их 0)
SELECT f.flight_no, COUNT(tf.ticket_no) as tickets_sold
FROM flights f
LEFT JOIN ticket_flights tf ON f.flight_id = tf.flight_id
GROUP BY f.flight_no;

-- 9. JOIN с 3 таблицами (билеты, рейсы и сумма)
SELECT t.ticket_no, f.flight_no, tf.amount
FROM tickets t
JOIN ticket_flights tf ON t.ticket_no = tf.ticket_no
JOIN flights f ON tf.flight_id = f.flight_id;

-- 10. RIGHT JOIN (вывести аэропорты и рейсы, которые из них вылетают, включая аэропорты без рейсов)
SELECT a.city, f.flight_no
FROM flights f
RIGHT JOIN airports a ON f.departure_airport = a.airport_code;
