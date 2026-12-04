# ДЗ №2. Ограничения целостности

## Часть 1. Дополнение схемы

Добавлены две новые таблицы в файле `alter_schema.sql`:
1. **addresses** — хранит адреса доставки пользователей. Связана с `users` через `user_id`. Один пользователь может иметь много адресов (1:N).
2. **payments** — хранит платежи по заказам. Связана с `orders` через `order_id`. Один заказ может иметь несколько попыток оплаты (1:N).

**Связь M:N и DROP CASCADE:**
Реализована связь M:N между заказами и блюдами через связующую таблицу `order_items` (в ДЗ №1). 
Если выполнить `DROP TABLE orders CASCADE`, то удалится сама таблица `orders`, а также удалятся все записи из `order_items` (так как там прописано `ON DELETE CASCADE`). При этом таблица `dishes` и `users` останутся нетронутыми, так как они не зависят от заказов.

## Часть 2 и 3. Документирование нарушений

Скрипт с демонстрацией: `demo_violations.sql`.

| № | Ограничение | Выполняемый запрос (SQL) | Сообщение СУБД | Понятное сообщение для пользователя | Как исправить |
|---|---|---|---|---|---|
| 1 | CHECK | `INSERT INTO dishes (price) VALUES (-100)` | `violates check constraint "dishes_price_check"` | «Цена блюда не может быть отрицательной» | Указать цену >= 0 |
| 2 | FOREIGN KEY | `INSERT INTO orders (user_id) VALUES (999)` | `violates foreign key constraint "orders_user_id_fkey"` | «Нельзя создать заказ для несуществующего пользователя» | Указать ID существующего пользователя |
| 3 | UNIQUE | `INSERT INTO users (email) VALUES ('test@test.ru')` | `duplicate key value violates unique constraint "users_email_key"` | «Пользователь с таким email уже есть» | Указать другой email |
| 4 | NOT NULL | `INSERT INTO restaurants (name) VALUES (NULL)` | `null value in column "name" violates not-null constraint` | «У ресторана обязательно должно быть название» | Указать название ресторана |
| 5 | PRIMARY KEY | `INSERT INTO users (id) VALUES (1)` | `duplicate key value violates unique constraint "users_pkey"` | «Пользователь с таким ID уже существует» | Не указывать ID вручную (пусть SERIAL сам выдаст) |

**Вывод:** Ограничения целостности защищают базу от некорректных данных. Блоки `EXCEPTION` позволяют перехватить техническую ошибку СУБД и превратить ее в понятное сообщение для пользователя.
