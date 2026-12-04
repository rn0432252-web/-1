-- ДЗ №2. Часть 2. Демонстрация нарушений ограничений

-- Сначала добавим тестовые данные, чтобы было что ломать
INSERT INTO users (email, name) VALUES ('test@test.ru', 'Иван') ON CONFLICT DO NOTHING;
INSERT INTO restaurants (name, address) VALUES ('Вкусно', 'ул. Ленина 1') ON CONFLICT DO NOTHING;
INSERT INTO couriers (name, phone) VALUES ('Петр', '89990000000') ON CONFLICT DO NOTHING;
INSERT INTO orders (user_id, restaurant_id) VALUES (1, 1) ON CONFLICT DO NOTHING;

-- 1. Нарушение CHECK (отрицательная цена блюда)
DO $$
BEGIN
    INSERT INTO dishes (restaurant_id, name, price) VALUES (1, 'Суп', -100);
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'Ошибка: Цена блюда не может быть отрицательной! Текст СУБД: %', SQLERRM;
END;
$$;

-- 2. Нарушение FOREIGN KEY (заказ на несуществующего пользователя)
DO $$
BEGIN
    INSERT INTO orders (user_id, restaurant_id) VALUES (999, 1);
EXCEPTION
    WHEN foreign_key_violation THEN
    RAISE NOTICE 'Ошибка: Нельзя создать заказ для пользователя, которого не существует. Текст СУБД: %', SQLERRM;
END;
$$;

-- 3. Нарушение UNIQUE (дубликат email)
DO $$
BEGIN
    INSERT INTO users (email, name) VALUES ('test@test.ru', 'Петр');
EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE 'Ошибка: Пользователь с таким email уже зарегистрирован. Текст СУБД: %', SQLERRM;
END;
$$;

-- 4. Нарушение NOT NULL (ресторан без названия)
DO $$
BEGIN
    INSERT INTO restaurants (name, address) VALUES (NULL, 'ул. Пушкина 2');
EXCEPTION
    WHEN not_null_violation THEN
        RAISE NOTICE 'Ошибка: У ресторана обязательно должно быть название. Текст СУБД: %', SQLERRM;
END;
$$;

-- 5. Другое ограничение (нарушение PRIMARY KEY - дубликат id)
DO $$
BEGIN
    INSERT INTO users (id, email, name) VALUES (1, 'new@test.ru', 'Олег');
EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE 'Ошибка: Пользователь с таким ID уже существует. Текст СУБД: %', SQLERRM;
END;
$$;
