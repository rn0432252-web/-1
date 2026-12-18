import pandas as pd
import numpy as np
from sqlalchemy import create_engine, text
from sqlalchemy.exc import OperationalError

# Подключение к PostgreSQL (контейнер pg16_check, база demo)
# Если база называется demo и пароль postgres
DATABASE_URL = "postgresql+psycopg://postgres:postgres@localhost:5432/demo"
engine = create_engine(DATABASE_URL)

def main():
    try:
        # 1. Генерация синтетических данных
        np.random.seed(42)
        n = 10000
        df = pd.DataFrame({
            'flight_id': np.arange(1, n + 1),
            'airport_code': np.random.choice(['DME', 'SVO', 'LED'], size=n),
            'distance': np.random.randint(100, 5000, size=n)
        })

        # 2. Загрузка через SQLAlchemy Core
        with engine.begin() as conn:
            conn.execute(text("DROP TABLE IF EXISTS flights_synth"))
            conn.execute(text("""
                CREATE TABLE flights_synth (
                    flight_id INT PRIMARY KEY,
                    airport_code VARCHAR(10),
                    distance INT
                )
            """))
            # executemany через список словарей
            records = df.to_dict(orient='records')
            conn.execute(
                text("INSERT INTO flights_synth (flight_id, airport_code, distance) VALUES (:flight_id, :airport_code, :distance)"),
                records
            )

        # 3. Выгрузка и маппинг
        df_db = pd.read_sql("SELECT * FROM flights_synth", engine)
        df_db['flight_type'] = np.select(
            [df_db['distance'] < 1000, df_db['distance'] <= 3000],
            ['short', 'medium'],
            default='long'
        )
        filtered = df_db[(df_db['flight_type'] == 'long') & (df_db['airport_code'] == 'DME')]

        # 4. Агрегация
        result = filtered.groupby('airport_code').agg(
            avg_distance=('distance', 'mean'),
            flights_count=('flight_id', 'count')
        ).reset_index()
        result.to_csv('long_dme_flights.csv', index=False)
        print("ETL completed successfully!")
        print(result)

    except OperationalError as e:
        print(f"Ошибка подключения к БД: {e}")
    except Exception as e:
        print(f"Произошла ошибка: {e}")

if __name__ == "__main__":
    main()
