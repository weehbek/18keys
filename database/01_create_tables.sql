-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM (Іс-шаралар ұйымдастыру)
-- database/01_create_tables.sql — кестелерді құру (DDL)
-- ---------------------------------------------------------------------
-- ІСКЕ ҚОСУ РЕТІ: 01_create_tables.sql -> 02_insert_data.sql -> 03_constraints.sql
--
-- 0-ҚАДАМ (тек бір рет): pgAdmin-де "postgres" базасын таңдап, Query Tool-да
-- төмендегі жолды белгілеп, F5 басыңыз. Содан кейін Databases -> Refresh,
-- "event_management" базасын таңдап, жаңа Query Tool ашыңыз.
--
--   CREATE DATABASE event_management WITH ENCODING = 'UTF8';
--
-- Бұл файлда кестелер тек PRIMARY KEY, NOT NULL, UNIQUE және DEFAULT
-- шектеулерімен құрылады. FOREIGN KEY және CHECK шектеулері
-- 03_constraints.sql файлында ALTER TABLE арқылы қосылады.
-- =====================================================================

-- Файлды қайта іске қосқанда қате болмас үшін бұрынғы кестелерді өшіреміз.
DROP TABLE IF EXISTS feedback          CASCADE;
DROP TABLE IF EXISTS payments          CASCADE;
DROP TABLE IF EXISTS tickets           CASCADE;
DROP TABLE IF EXISTS registrations     CASCADE;
DROP TABLE IF EXISTS ticket_types      CASCADE;
DROP TABLE IF EXISTS event_sponsors    CASCADE;
DROP TABLE IF EXISTS event_expenses    CASCADE;
DROP TABLE IF EXISTS event_staff       CASCADE;
DROP TABLE IF EXISTS events            CASCADE;
DROP TABLE IF EXISTS sponsors          CASCADE;
DROP TABLE IF EXISTS participants      CASCADE;
DROP TABLE IF EXISTS employees         CASCADE;
DROP TABLE IF EXISTS halls             CASCADE;
DROP TABLE IF EXISTS venues            CASCADE;
DROP TABLE IF EXISTS event_categories  CASCADE;

-- 1. event_categories — іс-шара санаттары (концерт, конференция, форум ...)
CREATE TABLE event_categories (
    category_id   SERIAL       PRIMARY KEY,
    category_name VARCHAR(50)  NOT NULL UNIQUE,            -- санат атауы
    description   TEXT,                                    -- сипаттамасы
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE       -- қолданыста ма
);

-- 2. venues — өткізу орындары (ғимараттар)
CREATE TABLE venues (
    venue_id         SERIAL        PRIMARY KEY,
    venue_name       VARCHAR(100)  NOT NULL UNIQUE,        -- орын атауы
    city             VARCHAR(50)   NOT NULL,               -- қала
    address          VARCHAR(150)  NOT NULL,               -- мекенжайы
    total_capacity   INT           NOT NULL,               -- жалпы сыйымдылығы
    rent_per_day     NUMERIC(12,2) NOT NULL,               -- тәуліктік жалға алу бағасы, ₸
    contact_phone    VARCHAR(20)   NOT NULL UNIQUE
);

-- 3. halls — залдар (бір орында бірнеше зал болады: 1:M)
CREATE TABLE halls (
    hall_id    SERIAL       PRIMARY KEY,
    venue_id   INT          NOT NULL,                      -- қай ғимаратта
    hall_name  VARCHAR(60)  NOT NULL,                      -- зал атауы
    capacity   INT          NOT NULL,                      -- орын саны
    hall_type  VARCHAR(15)  NOT NULL,                      -- concert / conference / exhibition / meeting
    has_stage  BOOLEAN      NOT NULL DEFAULT FALSE,        -- сахна бар ма
    UNIQUE (venue_id, hall_name)
);

-- 4. employees — ұйымдастырушы компанияның қызметкерлері
CREATE TABLE employees (
    employee_id SERIAL        PRIMARY KEY,
    last_name   VARCHAR(50)   NOT NULL,
    first_name  VARCHAR(50)   NOT NULL,
    position    VARCHAR(30)   NOT NULL,                    -- лауазымы
    phone       VARCHAR(20)   NOT NULL UNIQUE,
    email       VARCHAR(100)  NOT NULL UNIQUE,
    hire_date   DATE          NOT NULL,
    salary      NUMERIC(10,2) NOT NULL,                    -- айлық жалақы, ₸
    is_active   BOOLEAN       NOT NULL DEFAULT TRUE
);

-- 5. events — іс-шаралар (орнын белгілеу: hall_id, жауапты менеджер: manager_id)
CREATE TABLE events (
    event_id       SERIAL        PRIMARY KEY,
    event_name     VARCHAR(150)  NOT NULL,
    category_id    INT           NOT NULL,                 -- санаты
    hall_id        INT           NOT NULL,                 -- өтетін зал
    manager_id     INT           NOT NULL,                 -- жауапты менеджер (employees)
    start_datetime TIMESTAMP     NOT NULL,
    end_datetime   TIMESTAMP     NOT NULL,
    status         VARCHAR(10)   NOT NULL DEFAULT 'planned', -- planned / open / completed / cancelled
    budget         NUMERIC(12,2) NOT NULL,                 -- жоспарланған бюджет, ₸
    description    TEXT,
    UNIQUE (event_name, start_datetime)
);

-- 6. ticket_types — билет түрлері (әр іс-шараның өз бағалары)
CREATE TABLE ticket_types (
    ticket_type_id     SERIAL        PRIMARY KEY,
    event_id           INT           NOT NULL,
    type_name          VARCHAR(20)   NOT NULL,             -- Standard / VIP / Student / Early Bird
    price              NUMERIC(10,2) NOT NULL,             -- бағасы, ₸
    quantity_available INT           NOT NULL,             -- сатылымға шығарылған саны
    UNIQUE (event_id, type_name)
);

-- 7. participants — қатысушылар (клиенттер)
CREATE TABLE participants (
    participant_id SERIAL       PRIMARY KEY,
    last_name      VARCHAR(50)  NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    gender         CHAR(1)      NOT NULL,                  -- M / F
    birth_date     DATE         NOT NULL,
    phone          VARCHAR(20)  NOT NULL UNIQUE,
    email          VARCHAR(100) NOT NULL UNIQUE,
    city           VARCHAR(50)  NOT NULL,
    registered_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 8. registrations — іс-шараға тіркелу (participants <-> events M:M аралық кестесі)
--    role = 'speaker' — бизнес-функция: іс-шара спикерлерін белгілеу
CREATE TABLE registrations (
    registration_id   SERIAL      PRIMARY KEY,
    event_id          INT         NOT NULL,
    participant_id    INT         NOT NULL,
    registration_date DATE        NOT NULL DEFAULT CURRENT_DATE,
    role              VARCHAR(10) NOT NULL DEFAULT 'attendee', -- attendee / speaker / volunteer
    status            VARCHAR(10) NOT NULL DEFAULT 'confirmed', -- confirmed / attended / no_show / cancelled
    UNIQUE (event_id, participant_id)                          -- бір адам бір іс-шараға бір рет
);

-- 9. tickets — сатылған билеттер (бір тіркелуге бір билет)
CREATE TABLE tickets (
    ticket_id        SERIAL        PRIMARY KEY,
    registration_id  INT           NOT NULL UNIQUE,
    ticket_type_id   INT           NOT NULL,
    ticket_code      VARCHAR(20)   NOT NULL UNIQUE,         -- билеттегі код
    discount_percent SMALLINT      NOT NULL DEFAULT 0,      -- жеңілдік, %
    price_paid       NUMERIC(10,2) NOT NULL,                -- жеңілдіктен кейінгі баға
    issued_at        TIMESTAMP     NOT NULL,
    is_used          BOOLEAN       NOT NULL DEFAULT FALSE   -- кіреберісте тексерілді ме
);

-- 10. payments — билет төлемдері
CREATE TABLE payments (
    payment_id     SERIAL        PRIMARY KEY,
    ticket_id      INT           NOT NULL UNIQUE,           -- бір билетке бір төлем
    amount         NUMERIC(10,2) NOT NULL,
    payment_date   TIMESTAMP     NOT NULL,
    payment_method VARCHAR(15)   NOT NULL,                  -- card / cash / bank_transfer / mobile_app
    status         VARCHAR(10)   NOT NULL DEFAULT 'paid'    -- paid / pending / refunded
);

-- 11. sponsors — демеуші компаниялар
CREATE TABLE sponsors (
    sponsor_id     SERIAL       PRIMARY KEY,
    company_name   VARCHAR(100) NOT NULL UNIQUE,
    industry       VARCHAR(50)  NOT NULL,                   -- саласы
    contact_person VARCHAR(100) NOT NULL,
    phone          VARCHAR(20)  NOT NULL UNIQUE,
    email          VARCHAR(100) NOT NULL UNIQUE,
    city           VARCHAR(50)  NOT NULL
);

-- 12. event_sponsors — іс-шара <-> демеуші (M:M): демеушілік инвестицияларды тіркеу
CREATE TABLE event_sponsors (
    event_sponsor_id    SERIAL        PRIMARY KEY,
    event_id            INT           NOT NULL,
    sponsor_id          INT           NOT NULL,
    sponsorship_level   VARCHAR(10)   NOT NULL,             -- Bronze / Silver / Gold / Platinum
    contribution_amount NUMERIC(12,2) NOT NULL,             -- салым сомасы, ₸
    agreement_date      DATE          NOT NULL,
    UNIQUE (event_id, sponsor_id)
);

-- 13. event_expenses — іс-шара шығыстары (шығыстарды бақылау)
CREATE TABLE event_expenses (
    expense_id       SERIAL        PRIMARY KEY,
    event_id         INT           NOT NULL,
    expense_category VARCHAR(15)   NOT NULL,                -- venue / catering / marketing / equipment / staff / security / other
    amount           NUMERIC(12,2) NOT NULL,
    expense_date     DATE          NOT NULL,
    vendor           VARCHAR(100),                          -- жеткізуші
    description      VARCHAR(200)
);

-- 14. event_staff — іс-шараға бекітілген қызметкерлер (employees <-> events M:M)
CREATE TABLE event_staff (
    event_staff_id SERIAL       PRIMARY KEY,
    event_id       INT          NOT NULL,
    employee_id    INT          NOT NULL,
    staff_role     VARCHAR(15)  NOT NULL,                   -- coordinator / technician / host / security / registration
    hours_worked   NUMERIC(5,1) NOT NULL DEFAULT 0,
    UNIQUE (event_id, employee_id)
);

-- 15. feedback — қатысушылардың пікірі (бір тіркелуге бір пікір)
CREATE TABLE feedback (
    feedback_id     SERIAL       PRIMARY KEY,
    registration_id INT          NOT NULL UNIQUE,
    rating          SMALLINT     NOT NULL,                  -- 1..5
    comment         VARCHAR(300),
    submitted_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Тексеру: 15 кесте құрылды.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
