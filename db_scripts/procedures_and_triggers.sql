-- Хранимая процедура 1: CreateBooking — создание бронирования с проверкой конфликтов
CREATE PROCEDURE CreateBooking(
    IN p_room_id INT,
    IN p_user_id INT,
    IN p_start DATETIME,
    IN p_end DATETIME,
    IN p_purpose VARCHAR(255),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE conflict_count INT DEFAULT 0;

    SELECT COUNT(*) INTO conflict_count
    FROM core_booking
    WHERE room_id = p_room_id
      AND status != 'cancelled'
      AND start_time < p_end
      AND end_time > p_start;

    IF conflict_count > 0 THEN
        SET p_result = 'Ошибка: комната занята в указанный период';
    ELSE
        INSERT INTO core_booking (room_id, user_id, start_time, end_time, purpose, status, created_at)
        VALUES (p_room_id, p_user_id, p_start, p_end, p_purpose, 'active', NOW());
        SET p_result = 'Бронирование успешно создано';
    END IF;
END;

-- Хранимая процедура 2: CancelBooking — отмена бронирования
CREATE PROCEDURE CancelBooking(
    IN p_booking_id INT,
    OUT p_result VARCHAR(100)
)
BEGIN
    UPDATE core_booking
    SET status = 'cancelled'
    WHERE id = p_booking_id
      AND status = 'active';

    IF ROW_COUNT() > 0 THEN
        SET p_result = 'Бронирование отменено';
    ELSE
        SET p_result = 'Бронирование не найдено или уже отменено/завершено';
    END IF;
END;

-- Хранимая процедура 3: GetRoomUtilization — отчёт по загрузке комнаты
CREATE PROCEDURE GetRoomUtilization(
    IN p_room_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        r.room_name,
        COUNT(b.id) AS total_bookings,
        SEC_TO_TIME(SUM(TIME_TO_SEC(TIMEDIFF(b.end_time, b.start_time)))) AS total_duration
    FROM core_room r
    LEFT JOIN core_booking b ON r.id = b.room_id
        AND b.start_time >= p_start_date
        AND b.start_time <= p_end_date
        AND b.status = 'completed'
    WHERE r.id = p_room_id
    GROUP BY r.id, r.room_name;
END;

-- Хранимая процедура 4: CompletePastBookings — завершение прошедших бронирований
CREATE PROCEDURE CompletePastBookings()
BEGIN
    UPDATE core_booking
    SET status = 'completed'
    WHERE status = 'active'
      AND end_time < NOW();
END;

-- Хранимая процедура 5: GetUserBookings — получение бронирований пользователя
CREATE PROCEDURE GetUserBookings(IN p_user_id INT)
BEGIN
    SELECT
        b.id,
        r.room_name,
        b.start_time,
        b.end_time,
        b.purpose,
        b.status
    FROM core_booking b
    JOIN core_room r ON b.room_id = r.id
    WHERE b.user_id = p_user_id
    ORDER BY b.start_time DESC;
END;

-- Триггер 1: trg_after_insert_booking — запись в журнал аудита при создании бронирования
CREATE TRIGGER trg_after_insert_booking
AFTER INSERT ON core_booking
FOR EACH ROW
BEGIN
    INSERT INTO core_audit_log (user_id, action_type, target_table, record_id, details)
    VALUES (NEW.user_id, 'create_booking', 'core_booking', NEW.id,
            JSON_OBJECT('room_id', NEW.room_id, 'start', NEW.start_time));
END;

-- Триггер 2: trg_after_update_booking — запись в журнал при изменении статуса
CREATE TRIGGER trg_after_update_booking
AFTER UPDATE ON core_booking
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO core_audit_log (user_id, action_type, target_table, record_id, details)
        VALUES (NEW.user_id, 'update_status', 'core_booking', NEW.id,
                JSON_OBJECT('old_status', OLD.status, 'new_status', NEW.status));
    END IF;
END;

-- Триггер 3: trg_before_delete_user — запрет удаления пользователя с активными бронированиями
CREATE TRIGGER trg_before_delete_user
BEFORE DELETE ON core_user
FOR EACH ROW
BEGIN
    DECLARE active_count INT;
    SELECT COUNT(*) INTO active_count
    FROM core_booking
    WHERE user_id = OLD.id AND status = 'active';

    IF active_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Нельзя удалить пользователя: есть активные бронирования';
    END IF;
END;

-- Триггер 4: trg_after_insert_notification — автоматическая пометка уведомления как непрочитанного
CREATE TRIGGER trg_after_insert_notification
AFTER INSERT ON core_notification
FOR EACH ROW
BEGIN
    IF NEW.is_read IS NULL OR NEW.is_read != FALSE THEN
        UPDATE core_notification SET is_read = FALSE WHERE id = NEW.id;
    END IF;
END;