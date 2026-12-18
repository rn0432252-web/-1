import threading
import time
from sqlalchemy import create_engine, text
from sqlalchemy.exc import OperationalError

DATABASE_URL = "postgresql+psycopg://postgres:postgres@localhost:5432/demo"
engine = create_engine(DATABASE_URL, pool_size=10, max_overflow=20)

# Подготовка таблицы
def setup_table():
    with engine.begin() as conn:
        conn.execute(text("DROP TABLE IF EXISTS seminar_tickets"))
        conn.execute(text("""
            CREATE TABLE seminar_tickets (
                id INT PRIMARY KEY,
                status TEXT,
                version INT DEFAULT 0
            )
        """))
        conn.execute(text("INSERT INTO seminar_tickets (id, status, version) VALUES (1, 'free', 0)"))

# Пессимистичное бронирование
def book_ticket_pessimistic(ticket_id: int, user_name: str):
    try:
        with engine.begin() as conn:
            conn.execute(text("SET LOCAL lock_timeout = '2s'"))
            row = conn.execute(
                text("SELECT status, version FROM seminar_tickets WHERE id = :id FOR UPDATE"),
                {"id": ticket_id}
            ).fetchone()
            if not row:
                print(f"[PESSIMISTIC] {user_name}: билет {ticket_id} не найден")
                return
            status, version = row
            if status != 'free':
                print(f"[PESSIMISTIC] {user_name}: билет {ticket_id} уже занят ({status})")
                return
            conn.execute(
                text("UPDATE seminar_tickets SET status = :status, version = version + 1 WHERE id = :id"),
                {"status": f"booked_by_{user_name}", "id": ticket_id}
            )
            print(f"[PESSIMISTIC] {user_name}: успешно забронировал билет {ticket_id}")
    except OperationalError as e:
        print(f"[PESSIMISTIC] {user_name}: ошибка (таймаут/deadlock): {e}")

# Оптимистичное бронирование
def book_ticket_optimistic(ticket_id: int, user_name: str):
    for attempt in range(1, 4):
        try:
            with engine.begin() as conn:
                row = conn.execute(
                    text("SELECT status, version FROM seminar_tickets WHERE id = :id"),
                    {"id": ticket_id}
                ).fetchone()
                if not row:
                    print(f"[OPTIMISTIC] {user_name}: билет не найден")
                    return
                status, version = row
                if status != 'free':
                    print(f"[OPTIMISTIC] {user_name}: билет уже занят ({status})")
                    return
                res = conn.execute(
                    text("""
                        UPDATE seminar_tickets
                        SET status = :status, version = version + 1
                        WHERE id = :id AND version = :old_version
                    """),
                    {"status": f"booked_by_{user_name}", "id": ticket_id, "old_version": version}
                )
                if res.rowcount == 1:
                    print(f"[OPTIMISTIC] {user_name}: успешно забронировал билет {ticket_id} (попытка {attempt})")
                    return
                else:
                    print(f"[OPTIMISTIC] {user_name}: конфликт версий, повторная попытка {attempt}")
        except OperationalError as e:
            print(f"[OPTIMISTIC] {user_name}: ошибка БД: {e}")

# Тест конкурентности
def run_test(mode: str):
    print(f"\n=== Тест: {mode} ===")
    threads = []
    for i in range(1, 6):
        user = f"user_{i}"
        if mode == "pessimistic":
            t = threading.Thread(target=book_ticket_pessimistic, args=(1, user))
        else:
            t = threading.Thread(target=book_ticket_optimistic, args=(1, user))
        threads.append(t)
    for t in threads:
        t.start()
    for t in threads:
        t.join()

if __name__ == "__main__":
    setup_table()
    run_test("pessimistic")
    setup_table()
    run_test("optimistic")
