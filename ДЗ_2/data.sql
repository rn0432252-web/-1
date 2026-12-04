-- Очищаем таблицы перед загрузкой
TRUNCATE employees, projects, tags, tasks, task_tags RESTART IDENTITY CASCADE;

-- 1. Сотрудники (employees)
INSERT INTO employees (first_name, last_name, email, hire_date, is_active) VALUES
('Иван', 'Иванов', 'ivan@company.com', '2023-01-15', true),
('Петр', 'Петров', 'petr@company.com', '2023-03-20', true),
('Мария', 'Сидорова', 'maria@company.com', '2024-01-10', true);

-- 2. Проекты (projects)
INSERT INTO projects (name, start_date, deadline, status, description) VALUES
('Разработка сайта', '2024-01-15', '2024-06-30', 'active', 'Корпоративный сайт на Django'),
('Мобильное приложение', '2024-03-01', '2024-09-15', 'active', 'Приложение для доставки');

-- 3. Теги (tags)
INSERT INTO tags (name) VALUES
('бэкенд'),
('фронтенд'),
('дизайн');

-- 4. Задачи (tasks)
INSERT INTO tasks (project_id, assignee_id, title, description, status, priority, estimated_hours, created_date) VALUES
(1, 1, 'Разработать макет', 'Главная страница и каталог', 'in_progress', 'high', 40, '2024-01-20'),
(1, 2, 'Настроить сервер', 'Подготовка продакшн-окружения', 'done', 'medium', 8, '2024-01-25'),
(2, 3, 'Дизайн экранов', 'Фigma-макеты для iOS', 'new', 'high', 32, '2024-03-05');

-- 5. Связь задач и тегов (task_tags)
INSERT INTO task_tags (task_id, tag_id) VALUES
(1, 1), 
(1, 2), 
(2, 3);
