## 1. Статистика (`pg_stats`)

Проанализированы колонки таблицы `boarding_passes`:
- `ticket_no`: `n_distinct = -0.32` (около трети значений уникальны), `null_frac = 0`.
- `flight_id`: `n_distinct = 22491` (много уникальных значений), `null_frac = 0`.
- `boarding_no`: `n_distinct = 350`, `null_frac = 0`.

**Наибольшая кардинальность** у `flight_id` (22491) — с него лучше начинать составной индекс.
