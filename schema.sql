-- Прокат фильмов на дисках. Схема базы данных (вариант ДЗ 2).
-- Скрипт создаёт шесть таблиц: сотрудники, клиенты, фильмы, экземпляры,
-- выдачи и позиции выдачи.

BEGIN;

CREATE TABLE employees (
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    phone     VARCHAR(20)  NOT NULL UNIQUE,
    position  VARCHAR(50)  NOT NULL CHECK (position IN ('администратор', 'менеджер')),
    hired_at  DATE         NOT NULL CHECK (hired_at <= CURRENT_DATE)
);

CREATE TABLE clients (
    id            SERIAL PRIMARY KEY,
    full_name     VARCHAR(120) NOT NULL,
    phone         VARCHAR(20)  NOT NULL UNIQUE,
    email         VARCHAR(120) CHECK (email IS NULL OR email LIKE '%_@_%._%'),
    registered_at DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE films (
    id               SERIAL PRIMARY KEY,
    title            VARCHAR(120) NOT NULL UNIQUE,
    genre            VARCHAR(40)  NOT NULL,
    release_year     SMALLINT     NOT NULL CHECK (release_year BETWEEN 1950 AND 2026),
    duration_minutes SMALLINT     NOT NULL CHECK (duration_minutes BETWEEN 40 AND 240),
    age_rating       VARCHAR(5)   NOT NULL CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+'))
);

CREATE TABLE copies (
    id          SERIAL PRIMARY KEY,
    film_id     INTEGER      NOT NULL REFERENCES films(id),
    barcode     VARCHAR(20)  NOT NULL UNIQUE,
    condition   VARCHAR(20)  NOT NULL CHECK (condition IN ('отличное', 'хорошее', 'удовлетворительное')),
    arrived_at  DATE         NOT NULL
);

-- Выдача. У открытой выдачи returned_at равен NULL.
CREATE TABLE rentals (
    id          SERIAL PRIMARY KEY,
    client_id   INTEGER        NOT NULL REFERENCES clients(id),
    employee_id INTEGER        NOT NULL REFERENCES employees(id),
    issued_at   TIMESTAMP      NOT NULL,
    due_date    DATE           NOT NULL CHECK (due_date >= issued_at::date),
    returned_at DATE,
    total_cost  NUMERIC(10,2)  NOT NULL CHECK (total_cost >= 0),
    CHECK (returned_at IS NULL OR returned_at >= issued_at::date)
);

-- Связующая таблица M:N: экземпляры внутри выдачи.
CREATE TABLE rental_items (
    id        SERIAL PRIMARY KEY,
    rental_id INTEGER       NOT NULL REFERENCES rentals(id) ON DELETE CASCADE,
    copy_id   INTEGER       NOT NULL REFERENCES copies(id),
    price     NUMERIC(8,2)  NOT NULL CHECK (price >= 0),
    UNIQUE (rental_id, copy_id)
);

COMMIT;
