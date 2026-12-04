# ДЗ №1. Вариант 2: Доставка еды

## 1. Концептуальная модель

![Концептуальная модель](Диаграмма 1.png)

**Сущности:** users, restaurants, dishes, couriers, orders, order_items, reviews.

**Связи:**
- users → orders (пользователь делает много заказов)
- restaurants → dishes (у ресторана много блюд)
- restaurants → orders (заказы привязаны к ресторану)
- couriers → orders (курьер доставляет много заказов)
- orders → order_items (в заказе много позиций)
- dishes → order_items (блюдо может быть во многих заказах)
- users → reviews (пользователь пишет много отзывов)
- restaurants → reviews (у ресторана много отзывов)

**Как бизнес-требования повлияли на модель:**
- Требование «В заказе может быть несколько блюд с указанием количества» → появилась сущность **order_items** (связующая таблица между заказом и блюдом).
- Требование «Курьеры доставляют заказы» → появилась сущность **couriers**, а в заказах — внешний ключ `courier_id`.
- Требование «Пользователи могут оставлять отзывы 1–5» → появилась сущность **reviews** с полем `rating` и ограничением.

## 2. Логическая модель

![Логическая модель](Диаграмма 2.png)

**Первичные ключи (PK):** у каждой сущности есть свой первичный ключ `id` (тип SERIAL).

**Внешние ключи (FK):**
- `orders.user_id` → `users.id`
- `orders.restaurant_id` → `restaurants.id`
- `orders.courier_id` → `couriers.id` (может быть NULL — курьер ещё не назначен)
- `dishes.restaurant_id` → `restaurants.id`
- `order_items.order_id` → `orders.id`
- `order_items.dish_id` → `dishes.id`
- `reviews.user_id` → `users.id`
- `reviews.restaurant_id` → `restaurants.id`

**Кардинальность связей (нотация «воронья лапка»):**
- `users │───< orders`
- `restaurants │───< dishes`
- `restaurants │───< orders`
- `couriers ○───< orders` (курьер может быть не назначен)
- `orders │───< order_items`
- `dishes │───< order_items`
- `users │───< reviews`
- `restaurants │───< reviews`

**Идентифицирующие и неидентифицирующие связи:**
- **Идентифицирующая:** `order_items → orders`. Позиция заказа не существует без самого заказа (в SQL стоит `ON DELETE CASCADE`).
- **Идентифицирующая:** `dishes → restaurants`. Блюдо не существует без ресторана (в SQL стоит `ON DELETE CASCADE`).
- **Неидентифицирующая:** `orders → users`, `orders → restaurants`, `orders → couriers`. У заказа есть свой `id`, он просто ссылается на другие таблицы.
- **Неидентифицирующая:** `reviews → users`, `reviews → restaurants`. У отзыва есть свой `id`.

## 3. Физическая модель

SQL-скрипт: [schema.sql](schema.sql)

**Как бизнес-требования повлияли на ограничения:**
- Требование «Статус заказа» → `CHECK (status IN ('created', 'cooking', 'delivering', 'delivered', 'cancelled'))`.
- Требование «Оценка от 1 до 5» → `CHECK (rating BETWEEN 1 AND 5)`.
- Требование «Количество блюд» → `CHECK (count > 0)`.
- Требование «Уникальность email» → `UNIQUE` на `users.email`.
- Требование «Один товар в заказе один раз» → `UNIQUE (order_id, dish_id)` в `order_items`.

**Технические решения:**
- `SERIAL` для `id` — автонумерация.
- `DECIMAL(10,2)` для цен — точность для денег.
- `ON DELETE CASCADE` для `order_items → orders` и `dishes → restaurants`.
- Индексы на все внешние ключи (`CREATE INDEX ...`) — для ускорения JOIN-запросов.
- `DROP TABLE IF EXISTS ... CASCADE` в начале — скрипт воспроизводим (можно запускать повторно).

## 4. Частые запросы

1. Показать все рестораны с рейтингом выше 4.5 в заданном районе.
2. Вывести топ-10 блюд по количеству заказов за последнюю неделю.
3. Показать полную информацию о заказе: пользователь, ресторан, блюда с ценами, курьер.
4. Посчитать выручку каждого ресторана за текущий месяц.
5. Найти курьеров с более чем 100 заказами и высоким рейтингом.
