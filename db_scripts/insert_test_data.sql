-- 1. Роли
INSERT INTO core_role (role_name) VALUES
('employee'),
('admin');

-- 2. Пользователи
INSERT INTO core_user (full_name, email, password, phone, department, role_id) VALUES
('Иванов Иван Иванович', 'ivanov@example.com', '123456', '+79001234567', 'Отдел продаж', 1),
('Петрова Анна Сергеевна', 'petrova@example.com', '123456', '+79007654321', 'Маркетинг', 1),
('Сидоров Дмитрий Владимирович', 'sidorov@example.com', '123456', '+79001112233', 'IT', 2);

-- 3. Переговорные комнаты
INSERT INTO core_room (room_name, floor, capacity, has_video, has_board, description) VALUES
('Комната Альфа', 1, 6, TRUE, TRUE, 'Основная переговорка с видеосвязью'),
('Комната Бета', 2, 4, FALSE, TRUE, 'Для небольших встреч'),
('Комната Гамма', 3, 10, TRUE, TRUE, 'Зал для презентаций');

-- 4. Бронирования (с created_at = NOW())
INSERT INTO core_booking (room_id, user_id, start_time, end_time, purpose, status, created_at) VALUES
(1, 1, '2026-02-12 10:00:00', '2026-02-12 11:30:00', 'Презентация нового продукта', 'active', NOW()),
(2, 2, '2026-02-12 14:00:00', '2026-02-12 15:00:00', 'Совещание по маркетингу', 'active', NOW()),
(1, 3, '2026-02-13 09:00:00', '2026-02-13 10:00:00', 'Техническая встреча', 'completed', NOW()),
(3, 1, '2026-02-15 16:00:00', '2026-02-15 17:30:00', 'Встреча с инвесторами', 'cancelled', NOW());