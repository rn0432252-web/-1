-- Очистка перед загрузкой
TRUNCATE task_tags, tasks, tags, projects, employees RESTART IDENTITY CASCADE;

-- 1. Сотрудники
INSERT INTO employees (first_name, last_name, email, hire_date, is_active) VALUES
('Иван', 'Иванов', 'ivan@company.com', '2023-01-15', true),
('Петр', 'Петров', 'petr@company.com', '2023-03-20', true),
('Мария', 'Сидорова', 'maria@company.com', '2024-01-10', true);

-- 2. Проекты
INSERT INTO projects (name, start_date, deadline, status, description) VALUES
('Разработка сайта', '2024-01-15', '2024-06-30', 'active', 'Корпоративный сайт на Django'),
('Мобильное приложение', '2024-03-01', '2024-09-15', 'active', 'Приложение для доставки');

-- 3. Теги
INSERT INTO tags (name) VALUES ('бэкенд'), ('фронтенд'), ('дизайн');

-- 4. Задачи
INSERT INTO tasks (project_id, assigned_employee_id, title, description, status, priority, hours_estimate, created_date) VALUES
(1, 1, 'Разработать макет', 'Главная страница и каталог', 'in_progress', 'high', 40, '2024-01-20'),
(1, 2, 'Настроить сервер', 'Подготовка продакшн-окружения', 'done', 'medium', 8, '2024-01-25'),
(2, 3, 'Дизайн экранов', 'Фигма-макеты для iOS', 'new', 'high', 32, '2024-03-05');

-- 5. Связь задач и тегов
INSERT INTO task_tags (task_id, tag_id) VALUES (1, 1), (1, 2), (2, 3);
