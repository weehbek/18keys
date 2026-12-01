-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- run_all_in_one.sql — БАРЛЫҚ SQL КОД БІР ФАЙЛДА
-- ---------------------------------------------------------------------
-- 1) "postgres" базасында: CREATE DATABASE event_management WITH ENCODING = 'UTF8';
--    (бөлек орындалады — pgAdmin Query Tool сол терезеде жаңа базаға ауыса алмайды)
-- 2) Databases -> Refresh -> event_management -> Tools -> Query Tool
-- 3) Осы файлды ашып, F5. Data Output тек соңғы сұраныстың нәтижесін көрсетеді.
-- Құрамы: database/01_create_tables.sql, database/02_insert_data.sql, database/03_constraints.sql, queries/01_basic_queries.sql, queries/02_filtering.sql, queries/03_aggregation.sql, queries/04_joins.sql, queries/05_case_update_delete.sql, queries/06_business_analysis.sql, database/04_validation.sql
-- =====================================================================


-- #####################################################################
-- ###  database/01_create_tables.sql
-- #####################################################################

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


-- #####################################################################
-- ###  database/02_insert_data.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- database/02_insert_data.sql — тестілік деректерді енгізу (DML — INSERT INTO)
-- ---------------------------------------------------------------------
-- ІСКЕ ҚОСУ: event_management -> Query Tool -> осы файл -> F5.
-- Реті: 01_create_tables.sql -> 02_insert_data.sql -> 03_constraints.sql
--
-- Барлық компаниялар, орындар мен адамдар — ОЙДАН ШЫҒАРЫЛҒАН.
-- Телефондар "555" сериясымен, email-дар example.com доменімен берілген.
-- Кезең: 2026 жылғы іс-шаралар (қаңтар–қараша өтті, 4 іс-шара болдырылмады,
-- желтоқсан 2026 – ақпан 2027 аралығындағы 4 іс-шараға билет сатылымы ашық).
-- Деректер логикалық байланысқан: билет тек өз іс-шарасының билет түрінен,
-- сатылған билет залдың орын санынан аспайды, болдырылмаған тіркелулердің
-- төлемі қайтарылған (refunded), пікірді тек қатысқан адам қалдырады.
-- =====================================================================

-- Файлды қайта іске қосуға болады: алдымен барлық кестелерді тазалаймыз.
-- RESTART IDENTITY — SERIAL нөмірлерін 1-ден бастайды.
TRUNCATE feedback, payments, tickets, registrations, ticket_types, event_sponsors,
         event_expenses, event_staff, events, sponsors, participants, employees,
         halls, venues, event_categories
RESTART IDENTITY CASCADE;

-- 1. event_categories — 10 санат
INSERT INTO event_categories (category_name, description, is_active) VALUES
('Концерт', 'Музыкалық концерттер мен шоу-бағдарламалар', TRUE),
('Конференция', 'Ғылыми және IT конференциялар', TRUE),
('Форум', 'Бизнес және іскерлік форумдар', TRUE),
('Көрме', 'Тауарлар мен технологиялар көрмесі', TRUE),
('Фестиваль', 'Мәдени және этно-фестивальдар', TRUE),
('Семинар', 'Қысқа оқыту семинарлары', TRUE),
('Хакатон', 'Бағдарламалау жарыстары', TRUE),
('Спорттық іс-шара', 'Жарыстар мен марафондар', TRUE),
('Театр қойылымы', 'Театр және сахналық қойылымдар', TRUE),
('Бизнес-тренинг', 'Кәсіби дағдылар бойынша тренингтер', TRUE);

-- 2. venues — 12 өткізу орны
INSERT INTO venues (venue_name, city, address, total_capacity, rent_per_day, contact_phone) VALUES
('Алатау Конгресс-холл', 'Алматы', 'Әл-Фараби даңғ., 101 (шартты)', 560, 180000, '+7 727 555 1001'),
('Медеу Арт-Орталығы', 'Алматы', 'Достық даңғ., 210 (шартты)', 610, 120000, '+7 727 555 1002'),
('Жетісу Экспо', 'Алматы', 'Тимирязев к-сі, 45 (шартты)', 440, 150000, '+7 727 555 1003'),
('Есіл Event Center', 'Астана', 'Мәңгілік Ел даңғ., 30 (шартты)', 840, 200000, '+7 727 555 1004'),
('Байтерек Холл', 'Астана', 'Қабанбай батыр даңғ., 12 (шартты)', 490, 140000, '+7 727 555 1005'),
('Сарыарқа Форум', 'Астана', 'Тұран даңғ., 55 (шартты)', 590, 110000, '+7 727 555 1006'),
('Шымкент Сити Холл', 'Шымкент', 'Тәуке хан даңғ., 8 (шартты)', 420, 90000, '+7 727 555 1007'),
('Оңтүстік Сахнасы', 'Шымкент', 'Республика даңғ., 77 (шартты)', 320, 70000, '+7 727 555 1008'),
('Қарағанды Арена Холл', 'Қарағанды', 'Бұқар жырау даңғ., 40 (шартты)', 310, 80000, '+7 727 555 1009'),
('Ақтөбе Мәдениет Үйі', 'Ақтөбе', 'Әбілқайыр хан даңғ., 21 (шартты)', 460, 60000, '+7 727 555 1010'),
('Тянь-Шань Loft', 'Алматы', 'Жандосов к-сі, 60 (шартты)', 170, 50000, '+7 727 555 1011'),
('Нұрлы Жол Коворкинг', 'Астана', 'Сығанақ к-сі, 18 (шартты)', 220, 40000, '+7 727 555 1012');

-- 3. halls — 31 зал
INSERT INTO halls (venue_id, hall_name, capacity, hall_type, has_stage) VALUES
(1, 'Үлкен зал', 290, 'concert', TRUE),
(1, 'Конференц-зал', 210, 'conference', TRUE),
(1, 'Кіші зал', 60, 'meeting', FALSE),
(2, 'Үлкен зал', 380, 'concert', TRUE),
(2, 'Конференц-зал', 180, 'conference', TRUE),
(2, 'Кіші зал', 50, 'meeting', FALSE),
(3, 'Көрме залы', 180, 'exhibition', FALSE),
(3, 'Конференц-зал', 210, 'conference', TRUE),
(3, 'Кіші зал', 50, 'meeting', FALSE),
(4, 'Үлкен зал', 280, 'concert', TRUE),
(4, 'Конференц-зал', 210, 'conference', TRUE),
(4, 'Көрме залы', 280, 'exhibition', FALSE),
(4, 'Кіші зал', 70, 'meeting', FALSE),
(5, 'Үлкен зал', 270, 'concert', TRUE),
(5, 'Конференц-зал', 160, 'conference', TRUE),
(5, 'Кіші зал', 60, 'meeting', FALSE),
(6, 'Үлкен зал', 370, 'concert', TRUE),
(6, 'Конференц-зал', 160, 'conference', TRUE),
(6, 'Кіші зал', 60, 'meeting', FALSE),
(7, 'Үлкен зал', 360, 'concert', TRUE),
(7, 'Кіші зал', 60, 'meeting', FALSE),
(8, 'Үлкен зал', 250, 'concert', TRUE),
(8, 'Кіші зал', 70, 'meeting', FALSE),
(9, 'Үлкен зал', 260, 'concert', TRUE),
(9, 'Кіші зал', 50, 'meeting', FALSE),
(10, 'Үлкен зал', 380, 'concert', TRUE),
(10, 'Кіші зал', 80, 'meeting', FALSE),
(11, 'Конференц-зал', 130, 'conference', TRUE),
(11, 'Кіші зал', 40, 'meeting', FALSE),
(12, 'Конференц-зал', 180, 'conference', TRUE),
(12, 'Кіші зал', 40, 'meeting', FALSE);

-- 4. employees — 30 қызметкер (30-шы — жұмыстан кеткен)
INSERT INTO employees (last_name, first_name, position, phone, email, hire_date, salary, is_active) VALUES
('Серікбаев', 'Әлібек', 'Event Manager', '+7 701 555 2001', 'staff01@example.com', '2016-02-04', 660000, TRUE),
('Әлиева', 'Айзере', 'Event Manager', '+7 701 555 2002', 'staff02@example.com', '2017-03-07', 670000, TRUE),
('Қалиев', 'Мирас', 'Event Manager', '+7 701 555 2003', 'staff03@example.com', '2018-04-10', 680000, TRUE),
('Сәрсенбаева', 'Жұлдыз', 'Event Manager', '+7 701 555 2004', 'staff04@example.com', '2019-05-13', 690000, TRUE),
('Жұмабаев', 'Әлібек', 'Event Manager', '+7 701 555 2005', 'staff05@example.com', '2020-06-16', 650000, TRUE),
('Мұратова', 'Айдана', 'Event Manager', '+7 701 555 2006', 'staff06@example.com', '2021-07-19', 660000, TRUE),
('Хамитов', 'Темірлан', 'Event Manager', '+7 701 555 2007', 'staff07@example.com', '2022-08-22', 670000, TRUE),
('Аманова', 'Әсем', 'Event Manager', '+7 701 555 2008', 'staff08@example.com', '2023-09-25', 680000, TRUE),
('Иманов', 'Ерназар', 'Coordinator', '+7 701 555 2009', 'staff09@example.com', '2024-10-01', 460000, TRUE),
('Тоқтарова', 'Ақбота', 'Coordinator', '+7 701 555 2010', 'staff10@example.com', '2015-11-04', 420000, TRUE),
('Сапаров', 'Данияр', 'Coordinator', '+7 701 555 2011', 'staff11@example.com', '2016-12-07', 430000, TRUE),
('Хамитова', 'Ақерке', 'Coordinator', '+7 701 555 2012', 'staff12@example.com', '2017-01-10', 440000, TRUE),
('Ахметов', 'Ерлан', 'Coordinator', '+7 701 555 2013', 'staff13@example.com', '2018-02-13', 450000, TRUE),
('Бақытова', 'Айгерім', 'Coordinator', '+7 701 555 2014', 'staff14@example.com', '2019-03-16', 460000, TRUE),
('Әбенов', 'Алдияр', 'Coordinator', '+7 701 555 2015', 'staff15@example.com', '2020-04-19', 420000, TRUE),
('Оспанова', 'Аида', 'Coordinator', '+7 701 555 2016', 'staff16@example.com', '2021-05-22', 430000, TRUE),
('Сәрсенбаев', 'Ерасыл', 'Marketing', '+7 701 555 2017', 'staff17@example.com', '2022-06-25', 470000, TRUE),
('Жұмабаева', 'Жұлдыз', 'Marketing', '+7 701 555 2018', 'staff18@example.com', '2023-07-01', 480000, TRUE),
('Сейітов', 'Бауыржан', 'Marketing', '+7 701 555 2019', 'staff19@example.com', '2024-08-04', 490000, TRUE),
('Сұлтанова', 'Інжу', 'Marketing', '+7 701 555 2020', 'staff20@example.com', '2015-09-07', 450000, TRUE),
('Бейсенов', 'Ерлан', 'Technician', '+7 701 555 2021', 'staff21@example.com', '2016-10-10', 390000, TRUE),
('Ермекова', 'Ақерке', 'Technician', '+7 701 555 2022', 'staff22@example.com', '2017-11-13', 400000, TRUE),
('Мұратов', 'Нұрсұлтан', 'Technician', '+7 701 555 2023', 'staff23@example.com', '2018-12-16', 410000, TRUE),
('Сұлтанова', 'Аяулым', 'Technician', '+7 701 555 2024', 'staff24@example.com', '2019-01-19', 420000, TRUE),
('Рахымов', 'Ақжол', 'Technician', '+7 701 555 2025', 'staff25@example.com', '2020-02-22', 380000, TRUE),
('Бектұрова', 'Арайлым', 'Accountant', '+7 701 555 2026', 'staff26@example.com', '2021-03-25', 490000, TRUE),
('Орынбаев', 'Дастан', 'Accountant', '+7 701 555 2027', 'staff27@example.com', '2022-04-01', 500000, TRUE),
('Ахметова', 'Медина', 'Security', '+7 701 555 2028', 'staff28@example.com', '2023-05-04', 330000, TRUE),
('Тоқтаров', 'Айдос', 'Security', '+7 701 555 2029', 'staff29@example.com', '2024-06-07', 340000, TRUE),
('Орынбаева', 'Арайлым', 'Security', '+7 701 555 2030', 'staff30@example.com', '2015-07-10', 300000, FALSE);

-- 5. events — 40 іс-шара (орнын белгілеу: hall_id)
INSERT INTO events (event_name, category_id, hall_id, manager_id, start_datetime, end_datetime, status, budget, description) VALUES
('Дала үні этно-концерті', 1, 24, 2, '2026-01-15 11:00:00', '2026-01-15 14:00:00', 'completed', 3600000, 'Концерт санатындағы іс-шара'),
('Tech Steppe Conference 2026', 2, 28, 3, '2026-01-23 18:00:00', '2026-01-24 02:00:00', 'completed', 3400000, 'Конференция санатындағы іс-шара'),
('Qazaq Startup Forum', 3, 18, 4, '2026-01-31 19:00:00', '2026-02-01 03:00:00', 'completed', 3100000, 'Форум санатындағы іс-шара'),
('EduTech Көрмесі', 4, 7, 5, '2026-02-08 10:00:00', '2026-02-08 18:00:00', 'completed', 6100000, 'Көрме санатындағы іс-шара'),
('Наурыз Fest', 5, 12, 6, '2026-02-16 11:00:00', '2026-02-16 20:00:00', 'completed', 8900000, 'Фестиваль санатындағы іс-шара'),
('Data Analytics Семинары', 6, 21, 7, '2026-02-24 18:00:00', '2026-02-24 21:00:00', 'completed', 5100000, 'Семинар санатындағы іс-шара'),
('Almaty Code Hackathon', 7, 5, 8, '2026-03-04 19:00:00', '2026-03-06 01:00:00', 'completed', 5100000, 'Хакатон санатындағы іс-шара'),
('Түнгі жүгіру марафоны', 8, 7, 1, '2026-03-12 10:00:00', '2026-03-12 13:00:00', 'cancelled', 3900000, 'Спорттық іс-шара санатындағы іс-шара'),
('«Абай жолы» қойылымы', 9, 1, 2, '2026-03-20 11:00:00', '2026-03-20 14:00:00', 'completed', 4800000, 'Театр қойылымы санатындағы іс-шара'),
('Сату шеберлігі тренингі', 10, 29, 3, '2026-03-28 18:00:00', '2026-03-28 21:00:00', 'completed', 6200000, 'Бизнес-тренинг санатындағы іс-шара'),
('Jazz Evening Astana', 1, 20, 4, '2026-04-06 19:00:00', '2026-04-06 22:00:00', 'completed', 3400000, 'Концерт санатындағы іс-шара'),
('AI in Business Conference', 2, 15, 5, '2026-04-14 10:00:00', '2026-04-14 18:00:00', 'completed', 8900000, 'Конференция санатындағы іс-шара'),
('Agro Investment Forum', 3, 11, 6, '2026-04-22 11:00:00', '2026-04-22 19:00:00', 'completed', 7700000, 'Форум санатындағы іс-шара'),
('Build Expo Kazakhstan', 4, 7, 7, '2026-04-30 18:00:00', '2026-05-01 02:00:00', 'completed', 7800000, 'Көрме санатындағы іс-шара'),
('Көктем этнофестивалі', 5, 12, 8, '2026-05-08 19:00:00', '2026-05-09 04:00:00', 'completed', 7400000, 'Фестиваль санатындағы іс-шара'),
('SMM және маркетинг семинары', 6, 16, 1, '2026-05-16 10:00:00', '2026-05-16 13:00:00', 'completed', 5300000, 'Семинар санатындағы іс-шара'),
('FinTech Hackathon', 7, 30, 2, '2026-05-24 11:00:00', '2026-05-25 17:00:00', 'completed', 5700000, 'Хакатон санатындағы іс-шара'),
('Шымкент велошеруі', 8, 7, 3, '2026-06-01 18:00:00', '2026-06-01 21:00:00', 'cancelled', 8300000, 'Спорттық іс-шара санатындағы іс-шара'),
('Жастар театры: «Қыз Жібек»', 9, 24, 4, '2026-06-09 19:00:00', '2026-06-09 22:00:00', 'completed', 5300000, 'Театр қойылымы санатындағы іс-шара'),
('Көшбасшылық тренингі', 10, 25, 5, '2026-06-17 10:00:00', '2026-06-17 13:00:00', 'completed', 3100000, 'Бизнес-тренинг санатындағы іс-шара'),
('Rock Night Karaganda', 1, 14, 6, '2026-06-26 11:00:00', '2026-06-26 14:00:00', 'completed', 7400000, 'Концерт санатындағы іс-шара'),
('Cyber Security Summit', 2, 8, 7, '2026-07-04 18:00:00', '2026-07-05 02:00:00', 'completed', 4300000, 'Конференция санатындағы іс-шара'),
('Women in Business Forum', 3, 5, 8, '2026-07-12 19:00:00', '2026-07-13 03:00:00', 'completed', 5000000, 'Форум санатындағы іс-шара'),
('Auto Show Astana', 4, 7, 1, '2026-07-20 10:00:00', '2026-07-20 18:00:00', 'completed', 5900000, 'Көрме санатындағы іс-шара'),
('Street Food Festival', 5, 12, 2, '2026-07-28 11:00:00', '2026-07-28 20:00:00', 'cancelled', 3600000, 'Фестиваль санатындағы іс-шара'),
('Python үшін семинар', 6, 9, 3, '2026-08-05 18:00:00', '2026-08-05 21:00:00', 'completed', 3100000, 'Семинар санатындағы іс-шара'),
('GameDev Jam', 7, 18, 4, '2026-08-13 19:00:00', '2026-08-15 01:00:00', 'completed', 4700000, 'Хакатон санатындағы іс-шара'),
('Тау марафоны', 8, 7, 5, '2026-08-21 10:00:00', '2026-08-21 13:00:00', 'completed', 3900000, 'Спорттық іс-шара санатындағы іс-шара'),
('Классикалық музыка кеші', 1, 20, 6, '2026-08-29 11:00:00', '2026-08-29 14:00:00', 'completed', 5600000, 'Концерт санатындағы іс-шара'),
('HR Conference Central Asia', 2, 8, 7, '2026-09-06 18:00:00', '2026-09-07 02:00:00', 'completed', 8400000, 'Конференция санатындағы іс-шара'),
('Тұрақты даму форумы', 3, 5, 8, '2026-09-15 19:00:00', '2026-09-16 03:00:00', 'completed', 3700000, 'Форум санатындағы іс-шара'),
('Қаржылық сауаттылық тренингі', 10, 25, 1, '2026-09-23 10:00:00', '2026-09-23 13:00:00', 'completed', 7300000, 'Бизнес-тренинг санатындағы іс-шара'),
('Күзгі кітап көрмесі', 4, 12, 2, '2026-10-01 11:00:00', '2026-10-01 19:00:00', 'cancelled', 5900000, 'Көрме санатындағы іс-шара'),
('Kids Science Festival', 5, 7, 3, '2026-10-09 18:00:00', '2026-10-10 03:00:00', 'completed', 8000000, 'Фестиваль санатындағы іс-шара'),
('Шахмат турнирі', 8, 12, 4, '2026-10-17 19:00:00', '2026-10-17 22:00:00', 'completed', 5300000, 'Спорттық іс-шара санатындағы іс-шара'),
('«Ақан сері» қойылымы', 9, 1, 5, '2026-10-25 10:00:00', '2026-10-25 13:00:00', 'completed', 5900000, 'Театр қойылымы санатындағы іс-шара'),
('New Year Gala Concert', 1, 24, 6, '2026-12-05 11:00:00', '2026-12-05 14:00:00', 'open', 4500000, 'Концерт санатындағы іс-шара'),
('Winter Tech Meetup', 2, 8, 7, '2026-12-22 18:00:00', '2026-12-23 02:00:00', 'open', 5600000, 'Конференция санатындағы іс-шара'),
('Қысқы бизнес форумы', 3, 5, 8, '2027-01-08 19:00:00', '2027-01-09 03:00:00', 'open', 4800000, 'Форум санатындағы іс-шара'),
('Тайм-менеджмент тренингі', 10, 16, 1, '2027-01-25 10:00:00', '2027-01-25 13:00:00', 'open', 7500000, 'Бизнес-тренинг санатындағы іс-шара');

-- 6. ticket_types — 133 билет түрі
INSERT INTO ticket_types (event_id, type_name, price, quantity_available) VALUES
(1, 'Standard', 19000, 86),
(1, 'VIP', 57000, 86),
(1, 'Student', 9500, 86),
(2, 'Standard', 27000, 43),
(2, 'VIP', 81000, 43),
(2, 'Student', 13500, 43),
(3, 'Standard', 33000, 40),
(3, 'VIP', 99000, 40),
(3, 'Student', 16500, 40),
(3, 'Early Bird', 26400, 40),
(4, 'Standard', 4000, 60),
(4, 'VIP', 12000, 60),
(4, 'Student', 2000, 60),
(5, 'Standard', 4000, 93),
(5, 'VIP', 12000, 93),
(5, 'Student', 2000, 93),
(6, 'Standard', 10000, 15),
(6, 'VIP', 30000, 15),
(6, 'Student', 5000, 15),
(6, 'Early Bird', 8000, 15),
(7, 'Standard', 8000, 60),
(7, 'VIP', 24000, 60),
(7, 'Student', 4000, 60),
(8, 'Standard', 6000, 60),
(8, 'VIP', 18000, 60),
(8, 'Student', 3000, 60),
(9, 'Standard', 13000, 72),
(9, 'VIP', 39000, 72),
(9, 'Student', 6500, 72),
(9, 'Early Bird', 10400, 72),
(10, 'Standard', 17000, 13),
(10, 'VIP', 51000, 13),
(10, 'Student', 8500, 13),
(11, 'Standard', 21000, 120),
(11, 'VIP', 63000, 120),
(11, 'Student', 10500, 120),
(12, 'Standard', 25000, 40),
(12, 'VIP', 75000, 40),
(12, 'Student', 12500, 40),
(12, 'Early Bird', 20000, 40),
(13, 'Standard', 31000, 70),
(13, 'VIP', 93000, 70),
(13, 'Student', 15500, 70),
(14, 'Standard', 6000, 60),
(14, 'VIP', 18000, 60),
(14, 'Student', 3000, 60),
(15, 'Standard', 6000, 70),
(15, 'VIP', 18000, 70),
(15, 'Student', 3000, 70),
(15, 'Early Bird', 4800, 70),
(16, 'Standard', 8000, 20),
(16, 'VIP', 24000, 20),
(16, 'Student', 4000, 20),
(17, 'Standard', 6000, 60),
(17, 'VIP', 18000, 60),
(17, 'Student', 3000, 60),
(18, 'Standard', 8000, 45),
(18, 'VIP', 24000, 45),
(18, 'Student', 4000, 45),
(18, 'Early Bird', 6400, 45),
(19, 'Standard', 15000, 86),
(19, 'VIP', 45000, 86),
(19, 'Student', 7500, 86),
(20, 'Standard', 15000, 16),
(20, 'VIP', 45000, 16),
(20, 'Student', 7500, 16),
(21, 'Standard', 19000, 67),
(21, 'VIP', 57000, 67),
(21, 'Student', 9500, 67),
(21, 'Early Bird', 15200, 67),
(22, 'Standard', 27000, 70),
(22, 'VIP', 81000, 70),
(22, 'Student', 13500, 70),
(23, 'Standard', 33000, 60),
(23, 'VIP', 99000, 60),
(23, 'Student', 16500, 60),
(24, 'Standard', 4000, 45),
(24, 'VIP', 12000, 45),
(24, 'Student', 2000, 45),
(24, 'Early Bird', 3200, 45),
(25, 'Standard', 4000, 93),
(25, 'VIP', 12000, 93),
(25, 'Student', 2000, 93),
(26, 'Standard', 10000, 16),
(26, 'VIP', 30000, 16),
(26, 'Student', 5000, 16),
(27, 'Standard', 8000, 40),
(27, 'VIP', 24000, 40),
(27, 'Student', 4000, 40),
(27, 'Early Bird', 6400, 40),
(28, 'Standard', 6000, 60),
(28, 'VIP', 18000, 60),
(28, 'Student', 3000, 60),
(29, 'Standard', 19000, 120),
(29, 'VIP', 57000, 120),
(29, 'Student', 9500, 120),
(30, 'Standard', 27000, 52),
(30, 'VIP', 81000, 52),
(30, 'Student', 13500, 52),
(30, 'Early Bird', 21600, 52),
(31, 'Standard', 33000, 60),
(31, 'VIP', 99000, 60),
(31, 'Student', 16500, 60),
(32, 'Standard', 15000, 16),
(32, 'VIP', 45000, 16),
(32, 'Student', 7500, 16),
(33, 'Standard', 5000, 70),
(33, 'VIP', 15000, 70),
(33, 'Student', 2500, 70),
(33, 'Early Bird', 4000, 70),
(34, 'Standard', 5000, 60),
(34, 'VIP', 15000, 60),
(34, 'Student', 2500, 60),
(35, 'Standard', 9000, 93),
(35, 'VIP', 27000, 93),
(35, 'Student', 4500, 93),
(36, 'Standard', 12000, 72),
(36, 'VIP', 36000, 72),
(36, 'Student', 6000, 72),
(36, 'Early Bird', 9600, 72),
(37, 'Standard', 19000, 86),
(37, 'VIP', 57000, 86),
(37, 'Student', 9500, 86),
(38, 'Standard', 27000, 70),
(38, 'VIP', 81000, 70),
(38, 'Student', 13500, 70),
(39, 'Standard', 33000, 45),
(39, 'VIP', 99000, 45),
(39, 'Student', 16500, 45),
(39, 'Early Bird', 26400, 45),
(40, 'Standard', 15000, 20),
(40, 'VIP', 45000, 20),
(40, 'Student', 7500, 20);

-- 7. participants — 250 қатысушы
INSERT INTO participants (last_name, first_name, gender, birth_date, phone, email, city, registered_at) VALUES
('Мұратова', 'Әсем', 'F', '2007-11-15', '+7 705 555 0001', 'guest001@example.com', 'Астана', '2026-01-21 16:00:00'),
('Исаев', 'Тимур', 'M', '1980-05-28', '+7 705 555 0002', 'guest002@example.com', 'Шымкент', '2025-10-24 13:00:00'),
('Жолдасов', 'Тимур', 'M', '1995-06-16', '+7 705 555 0003', 'guest003@example.com', 'Ақтөбе', '2025-10-07 18:00:00'),
('Дәулетова', 'Жұлдыз', 'F', '2006-01-14', '+7 705 555 0004', 'guest004@example.com', 'Шымкент', '2025-12-07 19:00:00'),
('Әбенов', 'Дастан', 'M', '1995-08-07', '+7 705 555 0005', 'guest005@example.com', 'Алматы', '2025-11-20 11:00:00'),
('Бақытова', 'Меруерт', 'F', '1991-04-11', '+7 705 555 0006', 'guest006@example.com', 'Алматы', '2025-11-28 08:00:00'),
('Рысбеков', 'Амир', 'M', '1969-03-07', '+7 705 555 0007', 'guest007@example.com', 'Алматы', '2025-10-24 14:00:00'),
('Бектұрова', 'Арайлым', 'F', '1996-05-23', '+7 705 555 0008', 'guest008@example.com', 'Шымкент', '2026-01-11 18:00:00'),
('Есенова', 'Айзере', 'F', '1975-01-28', '+7 705 555 0009', 'guest009@example.com', 'Ақтөбе', '2025-11-17 14:00:00'),
('Тасболатова', 'Назерке', 'F', '2007-08-22', '+7 705 555 0010', 'guest010@example.com', 'Алматы', '2026-01-04 09:00:00'),
('Сағынов', 'Әлібек', 'M', '1992-11-16', '+7 705 555 0011', 'guest011@example.com', 'Алматы', '2026-01-08 16:00:00'),
('Төлеуова', 'Аружан', 'F', '2003-10-02', '+7 705 555 0012', 'guest012@example.com', 'Астана', '2025-11-26 13:00:00'),
('Тұрсынов', 'Асқар', 'M', '1980-12-13', '+7 705 555 0013', 'guest013@example.com', 'Астана', '2025-12-18 12:00:00'),
('Тұрсынова', 'Арайлым', 'F', '1976-07-04', '+7 705 555 0014', 'guest014@example.com', 'Алматы', '2025-12-24 11:00:00'),
('Есенов', 'Мағжан', 'M', '1969-08-23', '+7 705 555 0015', 'guest015@example.com', 'Алматы', '2026-01-06 15:00:00'),
('Әбенов', 'Асқар', 'M', '1988-10-13', '+7 705 555 0016', 'guest016@example.com', 'Астана', '2025-10-05 12:00:00'),
('Жұмабаева', 'Айдана', 'F', '1974-04-25', '+7 705 555 0017', 'guest017@example.com', 'Алматы', '2025-10-21 11:00:00'),
('Жолдасова', 'Аружан', 'F', '1984-01-05', '+7 705 555 0018', 'guest018@example.com', 'Астана', '2025-12-02 20:00:00'),
('Ахметов', 'Асқар', 'M', '1989-08-18', '+7 705 555 0019', 'guest019@example.com', 'Астана', '2025-11-22 17:00:00'),
('Нұрланов', 'Ерлан', 'M', '1967-03-03', '+7 705 555 0020', 'guest020@example.com', 'Астана', '2025-11-24 12:00:00'),
('Жақсылықова', 'Ақерке', 'F', '1984-09-23', '+7 705 555 0021', 'guest021@example.com', 'Астана', '2025-12-08 14:00:00'),
('Есенова', 'Інжу', 'F', '1989-12-06', '+7 705 555 0022', 'guest022@example.com', 'Алматы', '2026-01-29 09:00:00'),
('Тасболатов', 'Ислам', 'M', '1994-01-01', '+7 705 555 0023', 'guest023@example.com', 'Ақтөбе', '2025-11-09 20:00:00'),
('Хамитов', 'Бауыржан', 'M', '1999-08-09', '+7 705 555 0024', 'guest024@example.com', 'Алматы', '2025-11-18 16:00:00'),
('Мақсатова', 'Сәуле', 'F', '2005-11-09', '+7 705 555 0025', 'guest025@example.com', 'Астана', '2025-10-22 08:00:00'),
('Рахымов', 'Данияр', 'M', '2006-12-17', '+7 705 555 0026', 'guest026@example.com', 'Астана', '2026-01-21 08:00:00'),
('Тоқтаров', 'Асқар', 'M', '1976-07-17', '+7 705 555 0027', 'guest027@example.com', 'Алматы', '2025-10-01 12:00:00'),
('Бейсенов', 'Ерасыл', 'M', '1971-12-14', '+7 705 555 0028', 'guest028@example.com', 'Астана', '2025-10-13 10:00:00'),
('Ақылбекова', 'Назерке', 'F', '1966-04-10', '+7 705 555 0029', 'guest029@example.com', 'Астана', '2025-10-29 17:00:00'),
('Бектұров', 'Жандос', 'M', '1971-10-15', '+7 705 555 0030', 'guest030@example.com', 'Қарағанды', '2025-12-24 12:00:00'),
('Мамырова', 'Салтанат', 'F', '1965-08-27', '+7 705 555 0031', 'guest031@example.com', 'Алматы', '2026-01-26 15:00:00'),
('Иманов', 'Бекзат', 'M', '1967-02-26', '+7 705 555 0032', 'guest032@example.com', 'Алматы', '2026-01-02 17:00:00'),
('Төлегенов', 'Нұрсұлтан', 'M', '2005-04-23', '+7 705 555 0033', 'guest033@example.com', 'Астана', '2025-11-21 20:00:00'),
('Дүйсенова', 'Меруерт', 'F', '1994-07-09', '+7 705 555 0034', 'guest034@example.com', 'Астана', '2025-11-16 08:00:00'),
('Кенжебаева', 'Інжу', 'F', '1989-08-26', '+7 705 555 0035', 'guest035@example.com', 'Алматы', '2025-10-19 20:00:00'),
('Сапаров', 'Ақжол', 'M', '1985-05-06', '+7 705 555 0036', 'guest036@example.com', 'Шымкент', '2025-12-12 16:00:00'),
('Оспанова', 'Сабина', 'F', '1976-05-27', '+7 705 555 0037', 'guest037@example.com', 'Астана', '2025-10-27 12:00:00'),
('Бектұрова', 'Інжу', 'F', '1987-08-06', '+7 705 555 0038', 'guest038@example.com', 'Алматы', '2025-11-01 16:00:00'),
('Ыдырысова', 'Жұлдыз', 'F', '2002-03-18', '+7 705 555 0039', 'guest039@example.com', 'Астана', '2025-11-04 18:00:00'),
('Әбенова', 'Жансая', 'F', '1993-09-04', '+7 705 555 0040', 'guest040@example.com', 'Алматы', '2026-01-24 12:00:00'),
('Ақылбеков', 'Ерназар', 'M', '1966-08-15', '+7 705 555 0041', 'guest041@example.com', 'Алматы', '2025-10-09 09:00:00'),
('Мақсатова', 'Әсем', 'F', '1986-03-01', '+7 705 555 0042', 'guest042@example.com', 'Астана', '2025-11-08 16:00:00'),
('Балтабаев', 'Ерасыл', 'M', '1995-02-19', '+7 705 555 0043', 'guest043@example.com', 'Алматы', '2025-10-02 17:00:00'),
('Сейітов', 'Рауан', 'M', '1983-02-15', '+7 705 555 0044', 'guest044@example.com', 'Алматы', '2026-01-22 16:00:00'),
('Мақсатова', 'Аяулым', 'F', '1994-09-20', '+7 705 555 0045', 'guest045@example.com', 'Астана', '2026-01-09 18:00:00'),
('Шәкенов', 'Айдос', 'M', '1985-06-12', '+7 705 555 0046', 'guest046@example.com', 'Алматы', '2025-11-10 11:00:00'),
('Әбенова', 'Айдана', 'F', '1971-02-10', '+7 705 555 0047', 'guest047@example.com', 'Астана', '2025-10-28 08:00:00'),
('Ермекова', 'Медина', 'F', '1976-07-18', '+7 705 555 0048', 'guest048@example.com', 'Астана', '2025-11-25 11:00:00'),
('Исаева', 'Сабина', 'F', '1982-07-26', '+7 705 555 0049', 'guest049@example.com', 'Қарағанды', '2025-11-02 11:00:00'),
('Әлиева', 'Балнұр', 'F', '1987-04-11', '+7 705 555 0050', 'guest050@example.com', 'Ақтөбе', '2025-10-02 18:00:00'),
('Ғалымова', 'Жансая', 'F', '1990-09-28', '+7 705 555 0051', 'guest051@example.com', 'Алматы', '2025-12-28 17:00:00'),
('Жұмабаева', 'Айша', 'F', '1988-12-25', '+7 705 555 0052', 'guest052@example.com', 'Ақтөбе', '2025-10-29 15:00:00'),
('Рысбекова', 'Балнұр', 'F', '1999-11-14', '+7 705 555 0053', 'guest053@example.com', 'Астана', '2026-01-05 13:00:00'),
('Сейітов', 'Нұрлан', 'M', '1973-01-01', '+7 705 555 0054', 'guest054@example.com', 'Астана', '2026-01-27 12:00:00'),
('Нұрланова', 'Нұрай', 'F', '1991-02-03', '+7 705 555 0055', 'guest055@example.com', 'Алматы', '2025-11-25 16:00:00'),
('Балтабаев', 'Темірлан', 'M', '1993-04-20', '+7 705 555 0056', 'guest056@example.com', 'Астана', '2025-10-08 17:00:00'),
('Аманова', 'Медина', 'F', '1996-10-27', '+7 705 555 0057', 'guest057@example.com', 'Алматы', '2025-10-18 08:00:00'),
('Оспанова', 'Динара', 'F', '1980-10-12', '+7 705 555 0058', 'guest058@example.com', 'Астана', '2025-11-08 17:00:00'),
('Ахметов', 'Нұрлан', 'M', '2000-11-06', '+7 705 555 0059', 'guest059@example.com', 'Ақтөбе', '2025-12-11 09:00:00'),
('Кенжебаева', 'Дана', 'F', '1998-12-06', '+7 705 555 0060', 'guest060@example.com', 'Алматы', '2025-12-20 12:00:00'),
('Сапарова', 'Назерке', 'F', '1972-04-17', '+7 705 555 0061', 'guest061@example.com', 'Қарағанды', '2025-11-30 19:00:00'),
('Сапарова', 'Інжу', 'F', '1998-08-04', '+7 705 555 0062', 'guest062@example.com', 'Астана', '2025-12-13 16:00:00'),
('Сағынов', 'Арман', 'M', '1977-01-14', '+7 705 555 0063', 'guest063@example.com', 'Қарағанды', '2025-11-14 20:00:00'),
('Мамыров', 'Нұрсұлтан', 'M', '1970-10-26', '+7 705 555 0064', 'guest064@example.com', 'Қарағанды', '2025-12-14 20:00:00'),
('Омаров', 'Нұрсұлтан', 'M', '1998-04-27', '+7 705 555 0065', 'guest065@example.com', 'Алматы', '2026-01-14 11:00:00'),
('Қасымов', 'Рауан', 'M', '1975-05-17', '+7 705 555 0066', 'guest066@example.com', 'Алматы', '2025-11-29 13:00:00'),
('Әлиева', 'Дильназ', 'F', '1977-10-13', '+7 705 555 0067', 'guest067@example.com', 'Қарағанды', '2026-01-17 18:00:00'),
('Есенов', 'Темірлан', 'M', '1965-11-16', '+7 705 555 0068', 'guest068@example.com', 'Астана', '2025-12-17 09:00:00'),
('Садықова', 'Жанерке', 'F', '1965-02-14', '+7 705 555 0069', 'guest069@example.com', 'Алматы', '2025-10-20 09:00:00'),
('Мұратова', 'Сабина', 'F', '1973-11-19', '+7 705 555 0070', 'guest070@example.com', 'Алматы', '2025-10-12 19:00:00'),
('Тұрсынова', 'Інжу', 'F', '1995-08-12', '+7 705 555 0071', 'guest071@example.com', 'Алматы', '2025-10-27 20:00:00'),
('Қасымова', 'Динара', 'F', '1981-10-20', '+7 705 555 0072', 'guest072@example.com', 'Астана', '2025-10-27 17:00:00'),
('Рысбеков', 'Ақжол', 'M', '2007-03-01', '+7 705 555 0073', 'guest073@example.com', 'Шымкент', '2025-10-15 14:00:00'),
('Есенов', 'Мирас', 'M', '1979-06-25', '+7 705 555 0074', 'guest074@example.com', 'Қарағанды', '2025-10-12 08:00:00'),
('Иманов', 'Ерасыл', 'M', '1968-02-20', '+7 705 555 0075', 'guest075@example.com', 'Алматы', '2025-10-04 20:00:00'),
('Ақылбекова', 'Камила', 'F', '1979-06-17', '+7 705 555 0076', 'guest076@example.com', 'Астана', '2025-12-28 11:00:00'),
('Жолдасова', 'Салтанат', 'F', '1966-12-15', '+7 705 555 0077', 'guest077@example.com', 'Алматы', '2025-12-02 08:00:00'),
('Төлегенова', 'Айдана', 'F', '2005-07-15', '+7 705 555 0078', 'guest078@example.com', 'Астана', '2025-12-28 15:00:00'),
('Дәулетов', 'Нұрсұлтан', 'M', '1991-01-02', '+7 705 555 0079', 'guest079@example.com', 'Шымкент', '2025-12-26 09:00:00'),
('Тоқтарова', 'Меруерт', 'F', '1980-08-08', '+7 705 555 0080', 'guest080@example.com', 'Алматы', '2025-11-05 08:00:00'),
('Мамырова', 'Томирис', 'F', '2007-08-20', '+7 705 555 0081', 'guest081@example.com', 'Шымкент', '2025-11-01 19:00:00'),
('Жолдасов', 'Самат', 'M', '1986-11-07', '+7 705 555 0082', 'guest082@example.com', 'Алматы', '2025-12-07 16:00:00'),
('Серікбаева', 'Айдана', 'F', '1965-10-01', '+7 705 555 0083', 'guest083@example.com', 'Астана', '2025-11-19 10:00:00'),
('Аманов', 'Бекзат', 'M', '1977-08-05', '+7 705 555 0084', 'guest084@example.com', 'Астана', '2025-11-21 16:00:00'),
('Серікбаев', 'Ерназар', 'M', '2005-02-22', '+7 705 555 0085', 'guest085@example.com', 'Астана', '2026-01-12 12:00:00'),
('Әлиев', 'Самат', 'M', '1994-04-24', '+7 705 555 0086', 'guest086@example.com', 'Алматы', '2026-01-29 08:00:00'),
('Шәкенов', 'Мағжан', 'M', '1996-06-23', '+7 705 555 0087', 'guest087@example.com', 'Алматы', '2025-10-07 16:00:00'),
('Мұратов', 'Айдос', 'M', '1991-11-18', '+7 705 555 0088', 'guest088@example.com', 'Алматы', '2025-12-10 19:00:00'),
('Қалиев', 'Нұрлан', 'M', '1972-06-11', '+7 705 555 0089', 'guest089@example.com', 'Астана', '2025-12-19 08:00:00'),
('Ермекова', 'Аружан', 'F', '2004-07-19', '+7 705 555 0090', 'guest090@example.com', 'Астана', '2025-12-21 20:00:00'),
('Ыдырысов', 'Рауан', 'M', '1974-10-15', '+7 705 555 0091', 'guest091@example.com', 'Алматы', '2026-01-29 15:00:00'),
('Әлиев', 'Мағжан', 'M', '1991-02-26', '+7 705 555 0092', 'guest092@example.com', 'Алматы', '2025-10-03 11:00:00'),
('Рахымова', 'Айгерім', 'F', '1980-09-18', '+7 705 555 0093', 'guest093@example.com', 'Алматы', '2025-10-23 16:00:00'),
('Рысбеков', 'Нұрлан', 'M', '2002-02-25', '+7 705 555 0094', 'guest094@example.com', 'Қарағанды', '2026-01-09 13:00:00'),
('Жақсылықов', 'Ерасыл', 'M', '1990-01-14', '+7 705 555 0095', 'guest095@example.com', 'Шымкент', '2025-12-22 15:00:00'),
('Төлегенова', 'Салтанат', 'F', '1994-08-06', '+7 705 555 0096', 'guest096@example.com', 'Астана', '2025-10-26 13:00:00'),
('Тоқтарова', 'Сабина', 'F', '1976-12-18', '+7 705 555 0097', 'guest097@example.com', 'Астана', '2026-01-01 08:00:00'),
('Қайратов', 'Ерлан', 'M', '2006-03-15', '+7 705 555 0098', 'guest098@example.com', 'Алматы', '2025-11-28 17:00:00'),
('Тасболатов', 'Жандос', 'M', '2007-02-27', '+7 705 555 0099', 'guest099@example.com', 'Шымкент', '2025-10-07 17:00:00'),
('Дәулетова', 'Салтанат', 'F', '1966-04-01', '+7 705 555 0100', 'guest100@example.com', 'Астана', '2025-11-16 14:00:00'),
('Сейітов', 'Әлібек', 'M', '1986-03-22', '+7 705 555 0101', 'guest101@example.com', 'Алматы', '2025-12-04 13:00:00'),
('Төлеуов', 'Айдос', 'M', '1981-09-09', '+7 705 555 0102', 'guest102@example.com', 'Қарағанды', '2026-01-11 18:00:00'),
('Сұлтанова', 'Медина', 'F', '1991-04-14', '+7 705 555 0103', 'guest103@example.com', 'Ақтөбе', '2025-11-15 19:00:00'),
('Тоқтарова', 'Айша', 'F', '1971-09-03', '+7 705 555 0104', 'guest104@example.com', 'Астана', '2025-10-24 19:00:00'),
('Кәрімов', 'Ақжол', 'M', '1990-12-23', '+7 705 555 0105', 'guest105@example.com', 'Алматы', '2025-10-24 19:00:00'),
('Кенжебаев', 'Ерлан', 'M', '1992-04-19', '+7 705 555 0106', 'guest106@example.com', 'Алматы', '2025-12-18 18:00:00'),
('Тұрсынов', 'Санжар', 'M', '2005-10-28', '+7 705 555 0107', 'guest107@example.com', 'Қарағанды', '2025-10-22 16:00:00'),
('Тоқтарова', 'Балнұр', 'F', '2001-05-25', '+7 705 555 0108', 'guest108@example.com', 'Алматы', '2025-12-07 17:00:00'),
('Кенжебаев', 'Алдияр', 'M', '1980-09-12', '+7 705 555 0109', 'guest109@example.com', 'Алматы', '2025-12-25 16:00:00'),
('Ғалымова', 'Дильназ', 'F', '2007-09-19', '+7 705 555 0110', 'guest110@example.com', 'Алматы', '2026-01-09 18:00:00'),
('Ғалымов', 'Әлібек', 'M', '1984-07-17', '+7 705 555 0111', 'guest111@example.com', 'Алматы', '2025-11-09 11:00:00'),
('Сейітов', 'Темірлан', 'M', '1981-01-10', '+7 705 555 0112', 'guest112@example.com', 'Ақтөбе', '2026-01-23 13:00:00'),
('Тоқтаров', 'Ақжол', 'M', '1983-01-03', '+7 705 555 0113', 'guest113@example.com', 'Алматы', '2025-11-25 08:00:00'),
('Ермекова', 'Айша', 'F', '1999-02-26', '+7 705 555 0114', 'guest114@example.com', 'Алматы', '2026-01-13 15:00:00'),
('Сапаров', 'Нұрлан', 'M', '1982-10-05', '+7 705 555 0115', 'guest115@example.com', 'Астана', '2025-11-30 18:00:00'),
('Қалиева', 'Аяулым', 'F', '1969-04-16', '+7 705 555 0116', 'guest116@example.com', 'Астана', '2025-11-09 11:00:00'),
('Хамитова', 'Томирис', 'F', '1977-04-03', '+7 705 555 0117', 'guest117@example.com', 'Астана', '2025-10-11 13:00:00'),
('Хамитова', 'Ақбота', 'F', '1998-10-06', '+7 705 555 0118', 'guest118@example.com', 'Алматы', '2025-12-15 09:00:00'),
('Байжанов', 'Асқар', 'M', '1984-05-16', '+7 705 555 0119', 'guest119@example.com', 'Астана', '2025-12-19 19:00:00'),
('Байжанов', 'Мағжан', 'M', '1980-04-03', '+7 705 555 0120', 'guest120@example.com', 'Ақтөбе', '2025-12-09 10:00:00'),
('Төлегенов', 'Алихан', 'M', '1973-08-12', '+7 705 555 0121', 'guest121@example.com', 'Ақтөбе', '2025-10-01 20:00:00'),
('Сұлтанова', 'Сабина', 'F', '1999-10-16', '+7 705 555 0122', 'guest122@example.com', 'Астана', '2025-11-30 15:00:00'),
('Төлегенов', 'Ансар', 'M', '1996-10-02', '+7 705 555 0123', 'guest123@example.com', 'Астана', '2025-11-20 15:00:00'),
('Мамыров', 'Жандос', 'M', '1977-12-05', '+7 705 555 0124', 'guest124@example.com', 'Алматы', '2025-11-17 15:00:00'),
('Ақылбеков', 'Амир', 'M', '2004-02-10', '+7 705 555 0125', 'guest125@example.com', 'Астана', '2025-11-22 08:00:00'),
('Балтабаева', 'Айша', 'F', '1971-10-14', '+7 705 555 0126', 'guest126@example.com', 'Алматы', '2026-01-17 20:00:00'),
('Орынбаева', 'Аружан', 'F', '1982-04-17', '+7 705 555 0127', 'guest127@example.com', 'Алматы', '2025-11-05 12:00:00'),
('Қасымов', 'Тимур', 'M', '1966-10-19', '+7 705 555 0128', 'guest128@example.com', 'Алматы', '2025-10-06 14:00:00'),
('Дәулетова', 'Динара', 'F', '1977-10-09', '+7 705 555 0129', 'guest129@example.com', 'Алматы', '2025-11-24 10:00:00'),
('Ғалымов', 'Ерасыл', 'M', '1994-03-23', '+7 705 555 0130', 'guest130@example.com', 'Қарағанды', '2025-11-13 19:00:00'),
('Кенжебаев', 'Ақжол', 'M', '1982-06-15', '+7 705 555 0131', 'guest131@example.com', 'Шымкент', '2025-11-06 12:00:00'),
('Бақытова', 'Ақбота', 'F', '1973-04-23', '+7 705 555 0132', 'guest132@example.com', 'Алматы', '2025-11-23 09:00:00'),
('Есенов', 'Ерназар', 'M', '1975-12-13', '+7 705 555 0133', 'guest133@example.com', 'Астана', '2026-01-17 16:00:00'),
('Сейітов', 'Ерасыл', 'M', '1992-02-10', '+7 705 555 0134', 'guest134@example.com', 'Алматы', '2025-12-25 20:00:00'),
('Бейсенов', 'Ерназар', 'M', '1985-03-28', '+7 705 555 0135', 'guest135@example.com', 'Алматы', '2025-12-06 17:00:00'),
('Сәрсенбаев', 'Амир', 'M', '1973-01-12', '+7 705 555 0136', 'guest136@example.com', 'Астана', '2026-01-27 16:00:00'),
('Тасболатова', 'Дана', 'F', '1972-02-10', '+7 705 555 0137', 'guest137@example.com', 'Алматы', '2025-11-03 13:00:00'),
('Орынбаева', 'Меруерт', 'F', '2003-12-02', '+7 705 555 0138', 'guest138@example.com', 'Астана', '2025-11-20 10:00:00'),
('Садықова', 'Ақерке', 'F', '2003-12-11', '+7 705 555 0139', 'guest139@example.com', 'Алматы', '2026-01-29 19:00:00'),
('Шәкенова', 'Камила', 'F', '1971-08-25', '+7 705 555 0140', 'guest140@example.com', 'Алматы', '2026-01-13 11:00:00'),
('Ғалымов', 'Тимур', 'M', '2005-02-10', '+7 705 555 0141', 'guest141@example.com', 'Қарағанды', '2026-01-24 10:00:00'),
('Рысбеков', 'Жандос', 'M', '2003-02-06', '+7 705 555 0142', 'guest142@example.com', 'Алматы', '2025-10-07 16:00:00'),
('Жолдасов', 'Санжар', 'M', '1967-05-28', '+7 705 555 0143', 'guest143@example.com', 'Алматы', '2025-12-12 14:00:00'),
('Исаева', 'Жұлдыз', 'F', '1973-11-08', '+7 705 555 0144', 'guest144@example.com', 'Алматы', '2025-11-03 12:00:00'),
('Иманов', 'Темірлан', 'M', '2000-04-24', '+7 705 555 0145', 'guest145@example.com', 'Астана', '2025-11-29 18:00:00'),
('Кенжебаева', 'Аяулым', 'F', '1993-09-18', '+7 705 555 0146', 'guest146@example.com', 'Астана', '2026-01-29 13:00:00'),
('Кәрімова', 'Аида', 'F', '1991-12-20', '+7 705 555 0147', 'guest147@example.com', 'Алматы', '2025-10-15 18:00:00'),
('Омарова', 'Меруерт', 'F', '1991-04-13', '+7 705 555 0148', 'guest148@example.com', 'Астана', '2025-10-17 15:00:00'),
('Кәрімов', 'Ансар', 'M', '2002-04-19', '+7 705 555 0149', 'guest149@example.com', 'Шымкент', '2025-10-24 11:00:00'),
('Сағынова', 'Арайлым', 'F', '2006-06-20', '+7 705 555 0150', 'guest150@example.com', 'Шымкент', '2025-10-06 18:00:00'),
('Сұлтанов', 'Тимур', 'M', '1970-05-09', '+7 705 555 0151', 'guest151@example.com', 'Алматы', '2025-11-09 14:00:00'),
('Дәулетова', 'Меруерт', 'F', '1993-10-17', '+7 705 555 0152', 'guest152@example.com', 'Астана', '2026-01-13 16:00:00'),
('Жұмабаев', 'Олжас', 'M', '1979-11-06', '+7 705 555 0153', 'guest153@example.com', 'Қарағанды', '2026-01-03 12:00:00'),
('Жақсылықова', 'Інжу', 'F', '1998-01-01', '+7 705 555 0154', 'guest154@example.com', 'Ақтөбе', '2025-10-25 17:00:00'),
('Жолдасов', 'Мирас', 'M', '1989-05-19', '+7 705 555 0155', 'guest155@example.com', 'Алматы', '2025-10-14 17:00:00'),
('Сапаров', 'Бекзат', 'M', '1967-06-26', '+7 705 555 0156', 'guest156@example.com', 'Шымкент', '2025-11-02 11:00:00'),
('Төлеуова', 'Ақерке', 'F', '1978-12-10', '+7 705 555 0157', 'guest157@example.com', 'Астана', '2025-12-09 08:00:00'),
('Тоқтаров', 'Ерлан', 'M', '1993-01-23', '+7 705 555 0158', 'guest158@example.com', 'Алматы', '2025-12-12 19:00:00'),
('Есенова', 'Гүлназ', 'F', '1978-01-25', '+7 705 555 0159', 'guest159@example.com', 'Астана', '2026-01-13 17:00:00'),
('Қалиев', 'Олжас', 'M', '2006-05-06', '+7 705 555 0160', 'guest160@example.com', 'Алматы', '2025-11-11 20:00:00'),
('Орынбаева', 'Әсем', 'F', '1973-06-14', '+7 705 555 0161', 'guest161@example.com', 'Шымкент', '2026-01-11 19:00:00'),
('Исаева', 'Дана', 'F', '1997-08-12', '+7 705 555 0162', 'guest162@example.com', 'Алматы', '2025-12-12 15:00:00'),
('Ақылбеков', 'Бауыржан', 'M', '1990-06-22', '+7 705 555 0163', 'guest163@example.com', 'Шымкент', '2025-11-26 18:00:00'),
('Бектұров', 'Ансар', 'M', '1982-04-17', '+7 705 555 0164', 'guest164@example.com', 'Алматы', '2025-11-29 19:00:00'),
('Нұрланов', 'Нұрсұлтан', 'M', '1997-01-28', '+7 705 555 0165', 'guest165@example.com', 'Алматы', '2025-10-09 12:00:00'),
('Иманов', 'Олжас', 'M', '1973-03-04', '+7 705 555 0166', 'guest166@example.com', 'Шымкент', '2025-10-31 16:00:00'),
('Дүйсенова', 'Дильназ', 'F', '1990-10-14', '+7 705 555 0167', 'guest167@example.com', 'Астана', '2025-10-12 11:00:00'),
('Аманов', 'Асқар', 'M', '1990-11-10', '+7 705 555 0168', 'guest168@example.com', 'Алматы', '2025-11-15 15:00:00'),
('Дүйсенова', 'Нұрай', 'F', '2003-12-06', '+7 705 555 0169', 'guest169@example.com', 'Алматы', '2025-12-04 19:00:00'),
('Иманов', 'Данияр', 'M', '1981-04-17', '+7 705 555 0170', 'guest170@example.com', 'Астана', '2025-10-03 13:00:00'),
('Қайратов', 'Бекзат', 'M', '1974-11-11', '+7 705 555 0171', 'guest171@example.com', 'Астана', '2025-10-17 18:00:00'),
('Жұмабаев', 'Дастан', 'M', '1972-03-23', '+7 705 555 0172', 'guest172@example.com', 'Шымкент', '2025-10-16 13:00:00'),
('Қасымова', 'Інжу', 'F', '2007-08-14', '+7 705 555 0173', 'guest173@example.com', 'Алматы', '2025-11-09 10:00:00'),
('Ыдырысова', 'Томирис', 'F', '2003-12-25', '+7 705 555 0174', 'guest174@example.com', 'Шымкент', '2026-01-19 14:00:00'),
('Бектұров', 'Әлібек', 'M', '2007-12-10', '+7 705 555 0175', 'guest175@example.com', 'Қарағанды', '2026-01-23 14:00:00'),
('Жақсылықова', 'Балнұр', 'F', '1993-04-20', '+7 705 555 0176', 'guest176@example.com', 'Алматы', '2025-10-27 20:00:00'),
('Дәулетов', 'Темірлан', 'M', '2003-02-20', '+7 705 555 0177', 'guest177@example.com', 'Астана', '2025-11-20 18:00:00'),
('Бейсенов', 'Темірлан', 'M', '1985-11-28', '+7 705 555 0178', 'guest178@example.com', 'Алматы', '2025-12-22 11:00:00'),
('Тоқтарова', 'Әсем', 'F', '1983-04-18', '+7 705 555 0179', 'guest179@example.com', 'Ақтөбе', '2025-11-21 14:00:00'),
('Омарова', 'Дильназ', 'F', '2001-01-05', '+7 705 555 0180', 'guest180@example.com', 'Алматы', '2025-10-14 17:00:00'),
('Исаев', 'Арман', 'M', '1968-07-18', '+7 705 555 0181', 'guest181@example.com', 'Шымкент', '2026-01-28 09:00:00'),
('Жақсылықов', 'Амир', 'M', '2007-05-13', '+7 705 555 0182', 'guest182@example.com', 'Алматы', '2025-12-12 09:00:00'),
('Сағынов', 'Жандос', 'M', '1992-07-05', '+7 705 555 0183', 'guest183@example.com', 'Астана', '2025-10-31 13:00:00'),
('Бақытова', 'Балнұр', 'F', '1968-10-20', '+7 705 555 0184', 'guest184@example.com', 'Астана', '2025-12-17 16:00:00'),
('Балтабаева', 'Балнұр', 'F', '1980-03-01', '+7 705 555 0185', 'guest185@example.com', 'Ақтөбе', '2025-12-24 16:00:00'),
('Жақсылықова', 'Дана', 'F', '1967-10-10', '+7 705 555 0186', 'guest186@example.com', 'Астана', '2025-12-02 13:00:00'),
('Жолдасов', 'Әлібек', 'M', '1980-05-01', '+7 705 555 0187', 'guest187@example.com', 'Астана', '2025-11-09 10:00:00'),
('Мамырова', 'Медина', 'F', '1971-10-19', '+7 705 555 0188', 'guest188@example.com', 'Астана', '2025-11-20 17:00:00'),
('Нұрланова', 'Сәуле', 'F', '1989-04-02', '+7 705 555 0189', 'guest189@example.com', 'Ақтөбе', '2026-01-23 11:00:00'),
('Аманова', 'Салтанат', 'F', '1994-03-02', '+7 705 555 0190', 'guest190@example.com', 'Алматы', '2025-12-06 08:00:00'),
('Орынбаева', 'Балнұр', 'F', '1971-03-12', '+7 705 555 0191', 'guest191@example.com', 'Астана', '2025-12-07 12:00:00'),
('Сағынова', 'Сабина', 'F', '1999-12-08', '+7 705 555 0192', 'guest192@example.com', 'Алматы', '2025-12-02 13:00:00'),
('Тұрсынова', 'Гүлназ', 'F', '1974-11-19', '+7 705 555 0193', 'guest193@example.com', 'Ақтөбе', '2025-11-28 15:00:00'),
('Тасболатов', 'Дастан', 'M', '1983-09-23', '+7 705 555 0194', 'guest194@example.com', 'Алматы', '2026-01-07 12:00:00'),
('Сағынова', 'Інжу', 'F', '2001-08-15', '+7 705 555 0195', 'guest195@example.com', 'Алматы', '2025-11-15 12:00:00'),
('Сәрсенбаев', 'Мағжан', 'M', '1975-11-19', '+7 705 555 0196', 'guest196@example.com', 'Ақтөбе', '2025-12-25 12:00:00'),
('Төлегенов', 'Бауыржан', 'M', '1971-01-27', '+7 705 555 0197', 'guest197@example.com', 'Алматы', '2025-12-16 10:00:00'),
('Әбенов', 'Ержан', 'M', '1990-06-28', '+7 705 555 0198', 'guest198@example.com', 'Алматы', '2025-11-22 11:00:00'),
('Нұрланова', 'Гүлназ', 'F', '1982-01-06', '+7 705 555 0199', 'guest199@example.com', 'Алматы', '2025-11-21 15:00:00'),
('Сейітов', 'Ерлан', 'M', '1965-12-27', '+7 705 555 0200', 'guest200@example.com', 'Алматы', '2025-12-17 17:00:00'),
('Ермеков', 'Жандос', 'M', '2002-04-04', '+7 705 555 0201', 'guest201@example.com', 'Шымкент', '2026-01-02 18:00:00'),
('Тұрсынов', 'Ерасыл', 'M', '1984-11-14', '+7 705 555 0202', 'guest202@example.com', 'Алматы', '2026-01-10 08:00:00'),
('Мақсатова', 'Айгерім', 'F', '1986-07-17', '+7 705 555 0203', 'guest203@example.com', 'Алматы', '2025-12-19 09:00:00'),
('Ыдырысов', 'Нұрлан', 'M', '1984-07-20', '+7 705 555 0204', 'guest204@example.com', 'Астана', '2025-12-02 10:00:00'),
('Бектұров', 'Әділет', 'M', '1980-05-20', '+7 705 555 0205', 'guest205@example.com', 'Шымкент', '2025-11-25 19:00:00'),
('Жақсылықова', 'Медина', 'F', '1965-01-26', '+7 705 555 0206', 'guest206@example.com', 'Шымкент', '2025-12-28 11:00:00'),
('Ыдырысов', 'Ержан', 'M', '1997-04-20', '+7 705 555 0207', 'guest207@example.com', 'Астана', '2025-11-28 09:00:00'),
('Кәрімова', 'Назерке', 'F', '1969-12-10', '+7 705 555 0208', 'guest208@example.com', 'Шымкент', '2025-12-28 09:00:00'),
('Шәкенова', 'Салтанат', 'F', '1993-02-02', '+7 705 555 0209', 'guest209@example.com', 'Алматы', '2025-11-27 17:00:00'),
('Төлеуова', 'Динара', 'F', '1979-09-07', '+7 705 555 0210', 'guest210@example.com', 'Алматы', '2025-12-24 10:00:00'),
('Бейсенова', 'Айша', 'F', '2007-05-07', '+7 705 555 0211', 'guest211@example.com', 'Алматы', '2025-12-07 17:00:00'),
('Сейітова', 'Салтанат', 'F', '1989-01-03', '+7 705 555 0212', 'guest212@example.com', 'Қарағанды', '2026-01-08 20:00:00'),
('Омаров', 'Тимур', 'M', '1987-12-17', '+7 705 555 0213', 'guest213@example.com', 'Шымкент', '2025-12-12 18:00:00'),
('Бейсенов', 'Нұрлан', 'M', '2000-05-13', '+7 705 555 0214', 'guest214@example.com', 'Астана', '2025-11-26 20:00:00'),
('Тоқтарова', 'Аружан', 'F', '1996-03-17', '+7 705 555 0215', 'guest215@example.com', 'Астана', '2025-11-26 10:00:00'),
('Жұмабаева', 'Сабина', 'F', '1974-08-04', '+7 705 555 0216', 'guest216@example.com', 'Астана', '2025-12-28 11:00:00'),
('Хамитов', 'Олжас', 'M', '1984-11-11', '+7 705 555 0217', 'guest217@example.com', 'Астана', '2026-01-27 15:00:00'),
('Сейітова', 'Жұлдыз', 'F', '1998-11-04', '+7 705 555 0218', 'guest218@example.com', 'Астана', '2025-10-31 09:00:00'),
('Жақсылықов', 'Айдос', 'M', '2002-10-27', '+7 705 555 0219', 'guest219@example.com', 'Астана', '2025-12-23 11:00:00'),
('Қасымов', 'Темірлан', 'M', '1996-01-22', '+7 705 555 0220', 'guest220@example.com', 'Шымкент', '2025-11-24 10:00:00'),
('Садықова', 'Дильназ', 'F', '2006-03-10', '+7 705 555 0221', 'guest221@example.com', 'Шымкент', '2025-10-06 08:00:00'),
('Қайратова', 'Камила', 'F', '1997-10-16', '+7 705 555 0222', 'guest222@example.com', 'Шымкент', '2025-12-10 17:00:00'),
('Мұратова', 'Айша', 'F', '1982-09-05', '+7 705 555 0223', 'guest223@example.com', 'Астана', '2026-01-25 12:00:00'),
('Сәрсенбаева', 'Жансая', 'F', '1990-08-12', '+7 705 555 0224', 'guest224@example.com', 'Астана', '2025-11-27 11:00:00'),
('Тұрсынов', 'Нұрлан', 'M', '1992-06-01', '+7 705 555 0225', 'guest225@example.com', 'Астана', '2025-10-13 18:00:00'),
('Серікбаева', 'Медина', 'F', '1965-08-14', '+7 705 555 0226', 'guest226@example.com', 'Шымкент', '2026-01-25 15:00:00'),
('Дәулетов', 'Бекзат', 'M', '1979-07-14', '+7 705 555 0227', 'guest227@example.com', 'Алматы', '2025-11-14 15:00:00'),
('Сапаров', 'Рауан', 'M', '1977-11-22', '+7 705 555 0228', 'guest228@example.com', 'Астана', '2025-10-15 08:00:00'),
('Орынбаева', 'Назерке', 'F', '1993-10-23', '+7 705 555 0229', 'guest229@example.com', 'Астана', '2025-10-28 11:00:00'),
('Бақытова', 'Аружан', 'F', '1985-11-17', '+7 705 555 0230', 'guest230@example.com', 'Алматы', '2025-11-27 09:00:00'),
('Мамыров', 'Данияр', 'M', '2004-07-17', '+7 705 555 0231', 'guest231@example.com', 'Алматы', '2025-12-24 12:00:00'),
('Бақытов', 'Алихан', 'M', '1968-12-26', '+7 705 555 0232', 'guest232@example.com', 'Алматы', '2026-01-14 11:00:00'),
('Жолдасова', 'Динара', 'F', '1967-06-28', '+7 705 555 0233', 'guest233@example.com', 'Шымкент', '2026-01-26 12:00:00'),
('Ақылбеков', 'Мирас', 'M', '1985-09-20', '+7 705 555 0234', 'guest234@example.com', 'Алматы', '2025-11-23 19:00:00'),
('Жақсылықова', 'Аружан', 'F', '1970-05-13', '+7 705 555 0235', 'guest235@example.com', 'Алматы', '2026-01-04 13:00:00'),
('Әбенов', 'Арман', 'M', '1988-11-15', '+7 705 555 0236', 'guest236@example.com', 'Алматы', '2025-12-26 10:00:00'),
('Тасболатова', 'Айзере', 'F', '1966-08-22', '+7 705 555 0237', 'guest237@example.com', 'Алматы', '2026-01-17 16:00:00'),
('Қайратов', 'Ислам', 'M', '1973-11-28', '+7 705 555 0238', 'guest238@example.com', 'Алматы', '2025-10-18 13:00:00'),
('Әбенов', 'Бауыржан', 'M', '2000-10-10', '+7 705 555 0239', 'guest239@example.com', 'Астана', '2025-12-04 16:00:00'),
('Тасболатова', 'Жанерке', 'F', '1985-01-19', '+7 705 555 0240', 'guest240@example.com', 'Астана', '2025-11-18 10:00:00'),
('Иманова', 'Ақерке', 'F', '1965-07-02', '+7 705 555 0241', 'guest241@example.com', 'Алматы', '2026-01-23 16:00:00'),
('Орынбаева', 'Аяулым', 'F', '1997-02-25', '+7 705 555 0242', 'guest242@example.com', 'Астана', '2025-11-03 08:00:00'),
('Серікбаев', 'Ержан', 'M', '1988-07-19', '+7 705 555 0243', 'guest243@example.com', 'Алматы', '2026-01-28 17:00:00'),
('Мұратов', 'Ержан', 'M', '1977-06-06', '+7 705 555 0244', 'guest244@example.com', 'Шымкент', '2025-12-19 14:00:00'),
('Нұрланова', 'Жұлдыз', 'F', '1976-07-28', '+7 705 555 0245', 'guest245@example.com', 'Қарағанды', '2025-10-15 08:00:00'),
('Аманов', 'Алихан', 'M', '1991-08-16', '+7 705 555 0246', 'guest246@example.com', 'Астана', '2026-01-22 12:00:00'),
('Әбенова', 'Інжу', 'F', '2003-07-15', '+7 705 555 0247', 'guest247@example.com', 'Алматы', '2025-10-29 08:00:00'),
('Сағынов', 'Асқар', 'M', '1971-11-01', '+7 705 555 0248', 'guest248@example.com', 'Ақтөбе', '2026-01-26 08:00:00'),
('Исаева', 'Арайлым', 'F', '2007-05-19', '+7 705 555 0249', 'guest249@example.com', 'Алматы', '2025-11-02 17:00:00'),
('Қасымова', 'Ақерке', 'F', '1968-05-14', '+7 705 555 0250', 'guest250@example.com', 'Астана', '2025-12-15 12:00:00');

-- 8. registrations — 863 тіркелу (role='speaker' — спикерлерді белгілеу)
INSERT INTO registrations (event_id, participant_id, registration_date, role, status) VALUES
(1, 41, '2026-01-13', 'volunteer', 'attended'),
(1, 7, '2025-11-30', 'volunteer', 'attended'),
(1, 55, '2025-11-26', 'attendee', 'attended'),
(1, 75, '2026-01-05', 'attendee', 'attended'),
(1, 67, '2026-01-07', 'attendee', 'attended'),
(1, 178, '2025-12-20', 'attendee', 'attended'),
(1, 175, '2025-12-12', 'attendee', 'attended'),
(1, 117, '2026-01-01', 'attendee', 'no_show'),
(1, 19, '2026-01-11', 'attendee', 'cancelled'),
(1, 168, '2025-12-05', 'attendee', 'attended'),
(1, 126, '2025-12-29', 'attendee', 'attended'),
(1, 203, '2025-12-15', 'attendee', 'attended'),
(1, 231, '2026-01-11', 'attendee', 'attended'),
(1, 66, '2026-01-04', 'attendee', 'attended'),
(1, 130, '2025-11-25', 'attendee', 'attended'),
(1, 129, '2026-01-09', 'attendee', 'attended'),
(1, 154, '2025-12-31', 'attendee', 'attended'),
(1, 63, '2025-11-30', 'attendee', 'attended'),
(1, 4, '2025-12-14', 'attendee', 'attended'),
(1, 87, '2025-12-12', 'attendee', 'attended'),
(1, 59, '2026-01-12', 'attendee', 'attended'),
(1, 185, '2026-01-07', 'attendee', 'attended'),
(1, 85, '2026-01-04', 'attendee', 'attended'),
(1, 57, '2026-01-07', 'attendee', 'no_show'),
(1, 208, '2025-11-19', 'attendee', 'attended'),
(1, 193, '2025-11-21', 'attendee', 'attended'),
(1, 143, '2025-12-27', 'attendee', 'attended'),
(1, 11, '2025-11-30', 'attendee', 'attended'),
(2, 236, '2025-12-16', 'speaker', 'attended'),
(2, 176, '2025-12-20', 'speaker', 'attended'),
(2, 171, '2025-12-06', 'speaker', 'attended'),
(2, 51, '2025-12-22', 'volunteer', 'attended'),
(2, 194, '2025-12-02', 'volunteer', 'attended'),
(2, 200, '2025-12-17', 'attendee', 'no_show'),
(2, 214, '2025-12-31', 'attendee', 'attended'),
(2, 114, '2025-12-17', 'attendee', 'attended'),
(2, 1, '2026-01-15', 'attendee', 'cancelled'),
(2, 91, '2025-11-29', 'attendee', 'attended'),
(2, 28, '2026-01-16', 'attendee', 'attended'),
(2, 43, '2025-12-25', 'attendee', 'attended'),
(2, 45, '2025-12-11', 'attendee', 'attended'),
(2, 221, '2025-12-11', 'attendee', 'attended'),
(2, 167, '2025-12-14', 'attendee', 'attended'),
(2, 188, '2025-12-29', 'attendee', 'cancelled'),
(2, 44, '2025-12-09', 'attendee', 'attended'),
(2, 230, '2025-11-30', 'attendee', 'cancelled'),
(2, 195, '2026-01-12', 'attendee', 'attended'),
(2, 246, '2026-01-04', 'attendee', 'cancelled'),
(2, 207, '2025-12-08', 'attendee', 'no_show'),
(2, 119, '2026-01-21', 'attendee', 'attended'),
(2, 48, '2025-12-10', 'attendee', 'attended'),
(2, 138, '2025-12-31', 'attendee', 'attended'),
(2, 238, '2025-12-17', 'attendee', 'cancelled'),
(2, 202, '2025-12-10', 'attendee', 'attended'),
(2, 185, '2026-01-13', 'attendee', 'attended'),
(2, 159, '2025-12-31', 'attendee', 'attended'),
(3, 121, '2026-01-30', 'speaker', 'attended'),
(3, 119, '2025-12-22', 'speaker', 'attended'),
(3, 241, '2026-01-18', 'speaker', 'attended'),
(3, 49, '2025-12-02', 'speaker', 'attended'),
(3, 98, '2025-12-16', 'volunteer', 'attended'),
(3, 226, '2025-12-05', 'volunteer', 'attended'),
(3, 216, '2025-12-28', 'attendee', 'attended'),
(3, 19, '2025-12-18', 'attendee', 'attended'),
(3, 186, '2025-12-17', 'attendee', 'attended'),
(3, 230, '2026-01-20', 'attendee', 'no_show'),
(3, 229, '2025-12-27', 'attendee', 'attended'),
(3, 232, '2025-12-19', 'attendee', 'attended'),
(3, 174, '2026-01-23', 'attendee', 'attended'),
(3, 102, '2026-01-10', 'attendee', 'attended'),
(3, 99, '2026-01-30', 'attendee', 'attended'),
(3, 54, '2025-12-08', 'attendee', 'no_show'),
(3, 228, '2025-12-08', 'attendee', 'attended'),
(3, 181, '2025-12-06', 'attendee', 'attended'),
(3, 129, '2025-12-30', 'attendee', 'attended'),
(3, 2, '2025-12-21', 'attendee', 'attended'),
(3, 139, '2025-12-14', 'attendee', 'attended'),
(3, 246, '2025-12-05', 'attendee', 'attended'),
(3, 136, '2026-01-01', 'attendee', 'attended'),
(3, 116, '2025-12-09', 'attendee', 'attended'),
(3, 134, '2025-12-22', 'attendee', 'cancelled'),
(3, 34, '2025-12-14', 'attendee', 'cancelled'),
(3, 123, '2026-01-11', 'attendee', 'attended'),
(3, 82, '2025-12-20', 'attendee', 'attended'),
(3, 66, '2025-12-05', 'attendee', 'attended'),
(3, 239, '2025-12-16', 'attendee', 'no_show'),
(3, 112, '2025-12-29', 'attendee', 'attended'),
(3, 211, '2026-01-18', 'attendee', 'attended'),
(4, 211, '2026-01-19', 'volunteer', 'attended'),
(4, 231, '2026-01-02', 'volunteer', 'attended'),
(4, 38, '2026-01-19', 'attendee', 'attended'),
(4, 14, '2026-01-30', 'attendee', 'attended'),
(4, 83, '2026-01-23', 'attendee', 'no_show'),
(4, 199, '2026-01-12', 'attendee', 'attended'),
(4, 159, '2026-02-06', 'attendee', 'attended'),
(4, 60, '2026-02-02', 'attendee', 'attended'),
(4, 50, '2026-01-11', 'attendee', 'attended'),
(4, 181, '2026-01-18', 'attendee', 'attended'),
(4, 196, '2026-01-05', 'attendee', 'attended'),
(4, 39, '2026-01-06', 'attendee', 'attended'),
(4, 179, '2026-01-21', 'attendee', 'attended'),
(5, 40, '2026-01-30', 'volunteer', 'attended'),
(5, 70, '2026-02-09', 'attendee', 'attended'),
(5, 156, '2025-12-24', 'attendee', 'attended'),
(5, 176, '2025-12-27', 'attendee', 'no_show'),
(5, 75, '2026-02-12', 'attendee', 'attended'),
(5, 12, '2025-12-28', 'attendee', 'attended'),
(5, 190, '2026-02-09', 'attendee', 'attended'),
(5, 114, '2026-01-12', 'attendee', 'attended'),
(5, 133, '2026-01-10', 'attendee', 'attended'),
(5, 108, '2025-12-26', 'attendee', 'attended'),
(5, 56, '2026-01-31', 'attendee', 'attended'),
(5, 43, '2026-02-02', 'attendee', 'attended'),
(5, 140, '2025-12-18', 'attendee', 'attended'),
(5, 234, '2026-02-15', 'attendee', 'attended'),
(5, 194, '2026-01-24', 'attendee', 'attended'),
(5, 100, '2026-01-11', 'attendee', 'attended'),
(5, 191, '2026-01-08', 'attendee', 'attended'),
(5, 64, '2026-01-29', 'attendee', 'attended'),
(5, 213, '2026-02-14', 'attendee', 'attended'),
(5, 83, '2026-02-07', 'attendee', 'attended'),
(5, 231, '2026-01-15', 'attendee', 'attended'),
(5, 71, '2026-02-09', 'attendee', 'attended'),
(5, 205, '2026-01-08', 'attendee', 'attended'),
(6, 93, '2026-01-30', 'speaker', 'attended'),
(6, 51, '2025-12-30', 'speaker', 'attended'),
(6, 142, '2026-02-05', 'speaker', 'attended'),
(6, 108, '2026-01-27', 'volunteer', 'attended'),
(6, 88, '2026-01-08', 'volunteer', 'attended'),
(6, 177, '2026-01-18', 'attendee', 'attended'),
(6, 227, '2026-02-13', 'attendee', 'cancelled'),
(6, 40, '2026-02-01', 'attendee', 'no_show'),
(6, 46, '2026-02-20', 'attendee', 'attended'),
(6, 172, '2026-01-06', 'attendee', 'attended'),
(6, 119, '2026-02-22', 'attendee', 'cancelled'),
(6, 200, '2026-01-13', 'attendee', 'attended'),
(6, 115, '2026-01-25', 'attendee', 'attended'),
(6, 19, '2026-01-19', 'attendee', 'attended'),
(7, 138, '2026-02-25', 'speaker', 'attended'),
(7, 246, '2026-01-09', 'speaker', 'attended'),
(7, 46, '2026-01-17', 'volunteer', 'attended'),
(7, 238, '2026-02-19', 'attendee', 'attended'),
(7, 131, '2026-02-21', 'attendee', 'attended'),
(7, 29, '2026-02-12', 'attendee', 'attended'),
(7, 232, '2026-02-21', 'attendee', 'attended'),
(7, 155, '2026-01-12', 'attendee', 'attended'),
(7, 84, '2026-01-09', 'attendee', 'attended'),
(7, 42, '2026-02-21', 'attendee', 'attended'),
(7, 142, '2026-02-04', 'attendee', 'attended'),
(7, 148, '2026-02-22', 'attendee', 'attended'),
(7, 36, '2026-01-19', 'attendee', 'attended'),
(8, 3, '2026-03-09', 'volunteer', 'cancelled'),
(8, 236, '2026-02-24', 'attendee', 'cancelled'),
(8, 154, '2026-01-12', 'attendee', 'cancelled'),
(8, 228, '2026-02-16', 'attendee', 'cancelled'),
(8, 80, '2026-01-29', 'attendee', 'cancelled'),
(8, 226, '2026-01-31', 'attendee', 'cancelled'),
(8, 240, '2026-01-22', 'attendee', 'cancelled'),
(8, 145, '2026-03-03', 'attendee', 'cancelled'),
(8, 126, '2026-01-18', 'attendee', 'cancelled'),
(8, 217, '2026-03-04', 'attendee', 'cancelled'),
(8, 56, '2026-02-15', 'attendee', 'cancelled'),
(8, 184, '2026-02-19', 'attendee', 'cancelled'),
(8, 102, '2026-02-16', 'attendee', 'cancelled'),
(8, 191, '2026-01-14', 'attendee', 'cancelled'),
(8, 197, '2026-01-11', 'attendee', 'cancelled'),
(8, 174, '2026-01-18', 'attendee', 'cancelled'),
(8, 47, '2026-01-23', 'attendee', 'cancelled'),
(8, 4, '2026-03-02', 'attendee', 'cancelled'),
(8, 170, '2026-01-19', 'attendee', 'cancelled'),
(8, 225, '2026-01-27', 'attendee', 'cancelled'),
(8, 243, '2026-01-27', 'attendee', 'cancelled'),
(8, 73, '2026-01-27', 'attendee', 'cancelled'),
(8, 130, '2026-01-17', 'attendee', 'cancelled'),
(8, 167, '2026-01-19', 'attendee', 'cancelled'),
(8, 51, '2026-02-22', 'attendee', 'cancelled'),
(8, 165, '2026-02-06', 'attendee', 'cancelled'),
(8, 65, '2026-02-24', 'attendee', 'cancelled'),
(8, 25, '2026-02-13', 'attendee', 'cancelled'),
(9, 78, '2026-03-04', 'volunteer', 'attended'),
(9, 65, '2026-01-24', 'volunteer', 'attended'),
(9, 51, '2026-02-24', 'attendee', 'cancelled'),
(9, 131, '2026-01-19', 'attendee', 'attended'),
(9, 15, '2026-03-07', 'attendee', 'attended'),
(9, 168, '2026-01-19', 'attendee', 'attended'),
(9, 189, '2026-01-27', 'attendee', 'attended'),
(9, 238, '2026-03-02', 'attendee', 'attended'),
(9, 152, '2026-01-29', 'attendee', 'attended'),
(9, 250, '2026-02-24', 'attendee', 'attended'),
(9, 240, '2026-03-14', 'attendee', 'attended'),
(9, 247, '2026-02-12', 'attendee', 'no_show'),
(9, 183, '2026-02-12', 'attendee', 'attended'),
(10, 91, '2026-03-13', 'speaker', 'attended'),
(10, 248, '2026-03-05', 'speaker', 'attended'),
(10, 106, '2026-03-20', 'speaker', 'attended'),
(10, 18, '2026-02-17', 'volunteer', 'attended'),
(10, 228, '2026-03-05', 'volunteer', 'attended'),
(10, 1, '2026-03-01', 'attendee', 'attended'),
(10, 57, '2026-03-12', 'attendee', 'attended'),
(10, 203, '2026-03-26', 'attendee', 'attended'),
(10, 77, '2026-03-27', 'attendee', 'attended'),
(10, 235, '2026-02-10', 'attendee', 'attended'),
(10, 43, '2026-02-04', 'attendee', 'cancelled'),
(10, 236, '2026-02-20', 'attendee', 'attended'),
(10, 147, '2026-03-20', 'attendee', 'attended'),
(10, 109, '2026-02-14', 'attendee', 'attended'),
(10, 211, '2026-02-28', 'attendee', 'attended'),
(10, 75, '2026-03-06', 'attendee', 'cancelled'),
(10, 101, '2026-02-26', 'attendee', 'attended'),
(10, 133, '2026-02-10', 'attendee', 'attended'),
(10, 194, '2026-02-03', 'attendee', 'no_show'),
(10, 199, '2026-03-05', 'attendee', 'attended'),
(10, 12, '2026-03-22', 'attendee', 'attended'),
(10, 174, '2026-03-11', 'attendee', 'attended'),
(10, 37, '2026-03-16', 'attendee', 'attended'),
(10, 30, '2026-03-15', 'attendee', 'attended'),
(10, 63, '2026-03-12', 'attendee', 'attended'),
(10, 238, '2026-03-03', 'attendee', 'attended'),
(11, 65, '2026-02-08', 'volunteer', 'attended'),
(11, 59, '2026-02-14', 'attendee', 'attended'),
(11, 67, '2026-03-08', 'attendee', 'cancelled'),
(11, 156, '2026-03-26', 'attendee', 'attended'),
(11, 141, '2026-04-03', 'attendee', 'attended'),
(11, 101, '2026-03-22', 'attendee', 'attended'),
(11, 221, '2026-03-02', 'attendee', 'attended'),
(11, 66, '2026-03-03', 'attendee', 'attended'),
(11, 181, '2026-03-31', 'attendee', 'attended'),
(11, 245, '2026-02-12', 'attendee', 'attended'),
(11, 78, '2026-03-18', 'attendee', 'attended'),
(11, 22, '2026-03-23', 'attendee', 'attended'),
(11, 164, '2026-02-08', 'attendee', 'attended'),
(11, 24, '2026-02-08', 'attendee', 'attended'),
(11, 250, '2026-02-08', 'attendee', 'attended'),
(11, 136, '2026-03-24', 'attendee', 'attended'),
(11, 56, '2026-03-10', 'attendee', 'cancelled'),
(11, 207, '2026-03-29', 'attendee', 'attended'),
(11, 82, '2026-04-02', 'attendee', 'attended'),
(11, 180, '2026-03-13', 'attendee', 'attended'),
(11, 137, '2026-02-07', 'attendee', 'attended'),
(12, 57, '2026-02-13', 'speaker', 'attended'),
(12, 13, '2026-03-05', 'speaker', 'attended'),
(12, 39, '2026-04-09', 'speaker', 'attended'),
(12, 112, '2026-04-10', 'speaker', 'attended'),
(12, 160, '2026-04-06', 'volunteer', 'attended'),
(12, 233, '2026-02-19', 'volunteer', 'attended'),
(12, 215, '2026-02-22', 'attendee', 'attended'),
(12, 92, '2026-03-04', 'attendee', 'no_show'),
(12, 235, '2026-03-10', 'attendee', 'attended'),
(12, 137, '2026-04-09', 'attendee', 'attended'),
(12, 44, '2026-03-13', 'attendee', 'attended'),
(12, 209, '2026-02-15', 'attendee', 'attended'),
(12, 175, '2026-02-25', 'attendee', 'cancelled'),
(12, 6, '2026-03-09', 'attendee', 'attended'),
(12, 236, '2026-04-05', 'attendee', 'attended'),
(12, 207, '2026-03-06', 'attendee', 'no_show'),
(12, 217, '2026-03-23', 'attendee', 'attended'),
(12, 192, '2026-03-05', 'attendee', 'attended'),
(12, 189, '2026-03-27', 'attendee', 'attended'),
(12, 106, '2026-02-23', 'attendee', 'attended'),
(12, 125, '2026-03-10', 'attendee', 'attended'),
(12, 60, '2026-03-19', 'attendee', 'attended'),
(12, 211, '2026-02-25', 'attendee', 'attended'),
(12, 182, '2026-02-24', 'attendee', 'attended'),
(12, 17, '2026-04-07', 'attendee', 'attended'),
(12, 40, '2026-03-16', 'attendee', 'attended'),
(12, 66, '2026-03-26', 'attendee', 'attended'),
(13, 16, '2026-03-16', 'speaker', 'attended'),
(13, 50, '2026-03-29', 'speaker', 'attended'),
(13, 209, '2026-02-26', 'speaker', 'attended'),
(13, 49, '2026-04-20', 'volunteer', 'attended'),
(13, 26, '2026-03-23', 'attendee', 'attended'),
(13, 174, '2026-03-04', 'attendee', 'no_show'),
(13, 29, '2026-02-26', 'attendee', 'attended'),
(13, 188, '2026-03-05', 'attendee', 'cancelled'),
(13, 177, '2026-04-19', 'attendee', 'attended'),
(13, 222, '2026-03-11', 'attendee', 'attended'),
(13, 126, '2026-03-31', 'attendee', 'attended'),
(13, 229, '2026-02-24', 'attendee', 'attended'),
(13, 185, '2026-04-10', 'attendee', 'no_show'),
(13, 193, '2026-04-08', 'attendee', 'attended'),
(13, 54, '2026-04-18', 'attendee', 'cancelled'),
(13, 93, '2026-03-07', 'attendee', 'cancelled'),
(13, 237, '2026-03-03', 'attendee', 'attended'),
(13, 148, '2026-03-15', 'attendee', 'attended'),
(13, 95, '2026-03-28', 'attendee', 'no_show'),
(13, 45, '2026-03-09', 'attendee', 'attended'),
(13, 120, '2026-02-21', 'attendee', 'attended'),
(13, 103, '2026-03-03', 'attendee', 'attended'),
(14, 76, '2026-03-13', 'volunteer', 'attended'),
(14, 119, '2026-04-07', 'attendee', 'attended'),
(14, 215, '2026-03-21', 'attendee', 'attended'),
(14, 148, '2026-03-27', 'attendee', 'no_show'),
(14, 125, '2026-04-10', 'attendee', 'attended'),
(14, 179, '2026-04-02', 'attendee', 'attended'),
(14, 245, '2026-03-23', 'attendee', 'attended'),
(14, 110, '2026-03-17', 'attendee', 'no_show'),
(14, 244, '2026-04-26', 'attendee', 'no_show'),
(14, 140, '2026-04-22', 'attendee', 'cancelled'),
(14, 64, '2026-03-06', 'attendee', 'attended'),
(14, 144, '2026-04-22', 'attendee', 'attended'),
(14, 152, '2026-03-15', 'attendee', 'cancelled'),
(14, 126, '2026-04-16', 'attendee', 'attended'),
(14, 136, '2026-03-03', 'attendee', 'attended'),
(14, 9, '2026-04-03', 'attendee', 'attended'),
(15, 107, '2026-03-26', 'volunteer', 'attended'),
(15, 123, '2026-05-06', 'attendee', 'attended'),
(15, 76, '2026-05-06', 'attendee', 'attended'),
(15, 244, '2026-03-17', 'attendee', 'attended'),
(15, 184, '2026-04-23', 'attendee', 'attended'),
(15, 52, '2026-04-22', 'attendee', 'attended'),
(15, 170, '2026-03-26', 'attendee', 'attended'),
(15, 4, '2026-04-05', 'attendee', 'attended'),
(15, 126, '2026-03-17', 'attendee', 'attended'),
(15, 156, '2026-05-06', 'attendee', 'attended'),
(15, 205, '2026-03-18', 'attendee', 'attended'),
(15, 177, '2026-03-26', 'attendee', 'attended'),
(15, 140, '2026-03-12', 'attendee', 'attended'),
(15, 125, '2026-04-27', 'attendee', 'attended'),
(15, 81, '2026-04-11', 'attendee', 'attended'),
(15, 24, '2026-04-23', 'attendee', 'attended'),
(15, 165, '2026-04-18', 'attendee', 'attended'),
(15, 215, '2026-04-09', 'attendee', 'attended'),
(15, 7, '2026-03-13', 'attendee', 'no_show'),
(15, 148, '2026-05-06', 'attendee', 'attended'),
(15, 48, '2026-04-30', 'attendee', 'attended'),
(15, 245, '2026-04-15', 'attendee', 'attended'),
(15, 21, '2026-04-28', 'attendee', 'attended'),
(15, 116, '2026-05-01', 'attendee', 'attended'),
(15, 65, '2026-05-02', 'attendee', 'no_show'),
(15, 141, '2026-03-19', 'attendee', 'attended'),
(15, 28, '2026-04-11', 'attendee', 'attended'),
(15, 237, '2026-05-05', 'attendee', 'attended'),
(15, 113, '2026-03-15', 'attendee', 'attended'),
(15, 83, '2026-03-20', 'attendee', 'attended'),
(15, 15, '2026-03-14', 'attendee', 'attended'),
(15, 87, '2026-03-31', 'attendee', 'cancelled'),
(16, 222, '2026-03-21', 'speaker', 'attended'),
(16, 237, '2026-04-23', 'speaker', 'attended'),
(16, 2, '2026-04-16', 'speaker', 'attended'),
(16, 142, '2026-04-10', 'speaker', 'attended'),
(16, 194, '2026-03-18', 'volunteer', 'attended'),
(16, 246, '2026-04-12', 'volunteer', 'attended'),
(16, 122, '2026-03-21', 'attendee', 'attended'),
(16, 229, '2026-04-24', 'attendee', 'cancelled'),
(16, 31, '2026-04-11', 'attendee', 'attended'),
(16, 49, '2026-05-05', 'attendee', 'attended'),
(16, 209, '2026-05-09', 'attendee', 'attended'),
(16, 186, '2026-04-25', 'attendee', 'attended'),
(17, 14, '2026-04-27', 'speaker', 'attended'),
(17, 56, '2026-03-27', 'speaker', 'attended'),
(17, 1, '2026-04-29', 'volunteer', 'attended'),
(17, 50, '2026-04-20', 'volunteer', 'attended'),
(17, 73, '2026-05-21', 'attendee', 'attended'),
(17, 134, '2026-05-19', 'attendee', 'attended'),
(17, 69, '2026-04-13', 'attendee', 'attended'),
(17, 158, '2026-05-10', 'attendee', 'attended'),
(17, 28, '2026-05-11', 'attendee', 'attended'),
(17, 150, '2026-05-10', 'attendee', 'attended'),
(17, 234, '2026-05-13', 'attendee', 'attended'),
(17, 189, '2026-05-23', 'attendee', 'attended'),
(17, 224, '2026-04-12', 'attendee', 'attended'),
(17, 218, '2026-04-02', 'attendee', 'attended'),
(18, 96, '2026-05-02', 'volunteer', 'cancelled'),
(18, 79, '2026-04-27', 'attendee', 'cancelled'),
(18, 4, '2026-05-19', 'attendee', 'cancelled'),
(18, 125, '2026-04-09', 'attendee', 'cancelled'),
(18, 204, '2026-04-26', 'attendee', 'cancelled'),
(18, 152, '2026-05-27', 'attendee', 'cancelled'),
(18, 215, '2026-05-31', 'attendee', 'cancelled'),
(18, 231, '2026-05-25', 'attendee', 'cancelled'),
(18, 192, '2026-05-11', 'attendee', 'cancelled'),
(18, 69, '2026-04-11', 'attendee', 'cancelled'),
(18, 213, '2026-05-02', 'attendee', 'cancelled'),
(18, 75, '2026-05-12', 'attendee', 'cancelled'),
(18, 249, '2026-05-26', 'attendee', 'cancelled'),
(18, 169, '2026-04-09', 'attendee', 'cancelled'),
(18, 214, '2026-05-25', 'attendee', 'cancelled'),
(19, 45, '2026-05-12', 'volunteer', 'attended'),
(19, 175, '2026-05-02', 'attendee', 'attended'),
(19, 33, '2026-05-22', 'attendee', 'attended'),
(19, 183, '2026-05-22', 'attendee', 'no_show'),
(19, 98, '2026-04-10', 'attendee', 'no_show'),
(19, 231, '2026-04-16', 'attendee', 'attended'),
(19, 51, '2026-04-10', 'attendee', 'attended'),
(19, 82, '2026-05-16', 'attendee', 'attended'),
(19, 91, '2026-05-12', 'attendee', 'attended'),
(19, 244, '2026-05-25', 'attendee', 'attended'),
(19, 180, '2026-06-06', 'attendee', 'attended'),
(19, 193, '2026-05-04', 'attendee', 'attended'),
(19, 54, '2026-05-11', 'attendee', 'attended'),
(19, 20, '2026-05-31', 'attendee', 'attended'),
(19, 234, '2026-05-04', 'attendee', 'attended'),
(19, 224, '2026-05-02', 'attendee', 'attended'),
(19, 157, '2026-05-19', 'attendee', 'attended'),
(20, 229, '2026-06-08', 'speaker', 'attended'),
(20, 5, '2026-04-24', 'speaker', 'attended'),
(20, 65, '2026-05-31', 'speaker', 'attended'),
(20, 193, '2026-06-13', 'speaker', 'attended'),
(20, 166, '2026-04-26', 'volunteer', 'attended'),
(20, 4, '2026-06-15', 'attendee', 'no_show'),
(20, 78, '2026-05-31', 'attendee', 'attended'),
(20, 96, '2026-04-18', 'attendee', 'attended'),
(20, 77, '2026-05-21', 'attendee', 'no_show'),
(20, 17, '2026-04-19', 'attendee', 'attended'),
(20, 170, '2026-06-09', 'attendee', 'no_show'),
(20, 191, '2026-05-27', 'attendee', 'attended'),
(20, 244, '2026-06-13', 'attendee', 'no_show'),
(20, 33, '2026-05-04', 'attendee', 'cancelled'),
(20, 133, '2026-05-21', 'attendee', 'attended'),
(20, 75, '2026-06-08', 'attendee', 'attended'),
(20, 165, '2026-06-03', 'attendee', 'attended'),
(20, 110, '2026-05-17', 'attendee', 'attended'),
(20, 68, '2026-06-08', 'attendee', 'attended'),
(20, 67, '2026-06-16', 'attendee', 'attended'),
(20, 172, '2026-06-03', 'attendee', 'attended'),
(20, 6, '2026-04-25', 'attendee', 'attended'),
(20, 192, '2026-04-28', 'attendee', 'attended'),
(20, 195, '2026-04-20', 'attendee', 'attended'),
(20, 44, '2026-06-07', 'attendee', 'attended'),
(20, 156, '2026-05-18', 'attendee', 'attended'),
(21, 133, '2026-06-09', 'volunteer', 'attended'),
(21, 225, '2026-05-14', 'attendee', 'attended'),
(21, 248, '2026-06-23', 'attendee', 'attended'),
(21, 20, '2026-05-19', 'attendee', 'attended'),
(21, 180, '2026-06-03', 'attendee', 'attended'),
(21, 205, '2026-06-13', 'attendee', 'attended'),
(21, 81, '2026-06-10', 'attendee', 'attended'),
(21, 207, '2026-04-27', 'attendee', 'attended'),
(21, 238, '2026-05-01', 'attendee', 'attended'),
(21, 94, '2026-04-29', 'attendee', 'no_show'),
(21, 9, '2026-06-23', 'attendee', 'attended'),
(21, 32, '2026-06-25', 'attendee', 'attended'),
(21, 208, '2026-06-04', 'attendee', 'no_show'),
(21, 216, '2026-05-15', 'attendee', 'attended'),
(21, 55, '2026-05-24', 'attendee', 'attended'),
(21, 25, '2026-05-02', 'attendee', 'attended'),
(21, 47, '2026-05-08', 'attendee', 'attended'),
(21, 214, '2026-06-18', 'attendee', 'no_show'),
(21, 90, '2026-06-08', 'attendee', 'attended'),
(21, 52, '2026-06-16', 'attendee', 'attended'),
(21, 64, '2026-05-29', 'attendee', 'no_show'),
(21, 158, '2026-05-04', 'attendee', 'attended'),
(21, 89, '2026-06-11', 'attendee', 'attended'),
(21, 250, '2026-05-29', 'attendee', 'attended'),
(21, 142, '2026-05-25', 'attendee', 'cancelled'),
(21, 150, '2026-05-21', 'attendee', 'attended'),
(21, 222, '2026-06-21', 'attendee', 'attended'),
(21, 176, '2026-05-03', 'attendee', 'cancelled'),
(22, 47, '2026-05-16', 'speaker', 'attended'),
(22, 147, '2026-05-30', 'speaker', 'attended'),
(22, 164, '2026-06-15', 'speaker', 'attended'),
(22, 153, '2026-06-21', 'speaker', 'attended'),
(22, 20, '2026-06-03', 'volunteer', 'attended'),
(22, 16, '2026-06-28', 'attendee', 'attended'),
(22, 103, '2026-06-26', 'attendee', 'attended'),
(22, 165, '2026-05-28', 'attendee', 'attended'),
(22, 150, '2026-05-07', 'attendee', 'attended'),
(22, 173, '2026-06-28', 'attendee', 'attended'),
(22, 208, '2026-06-08', 'attendee', 'attended'),
(22, 162, '2026-06-30', 'attendee', 'attended'),
(22, 189, '2026-05-25', 'attendee', 'attended'),
(22, 115, '2026-06-27', 'attendee', 'cancelled'),
(22, 154, '2026-05-06', 'attendee', 'attended'),
(22, 64, '2026-06-30', 'attendee', 'attended'),
(22, 88, '2026-05-17', 'attendee', 'attended'),
(22, 32, '2026-06-03', 'attendee', 'attended'),
(22, 217, '2026-05-16', 'attendee', 'attended'),
(22, 146, '2026-06-14', 'attendee', 'attended'),
(22, 12, '2026-06-17', 'attendee', 'attended'),
(23, 135, '2026-05-23', 'speaker', 'attended'),
(23, 85, '2026-05-14', 'speaker', 'attended'),
(23, 205, '2026-07-06', 'volunteer', 'attended'),
(23, 117, '2026-05-14', 'volunteer', 'attended'),
(23, 171, '2026-06-09', 'attendee', 'attended'),
(23, 115, '2026-06-17', 'attendee', 'attended'),
(23, 201, '2026-07-03', 'attendee', 'attended'),
(23, 140, '2026-06-15', 'attendee', 'attended'),
(23, 7, '2026-06-22', 'attendee', 'attended'),
(23, 245, '2026-05-24', 'attendee', 'cancelled'),
(23, 105, '2026-06-30', 'attendee', 'attended'),
(23, 238, '2026-06-21', 'attendee', 'attended'),
(23, 111, '2026-05-30', 'attendee', 'attended'),
(23, 211, '2026-06-08', 'attendee', 'attended'),
(23, 156, '2026-07-09', 'attendee', 'attended'),
(23, 162, '2026-07-08', 'attendee', 'attended'),
(23, 219, '2026-06-12', 'attendee', 'attended'),
(23, 55, '2026-06-18', 'attendee', 'attended'),
(23, 180, '2026-07-06', 'attendee', 'attended'),
(23, 209, '2026-06-24', 'attendee', 'attended'),
(23, 5, '2026-06-12', 'attendee', 'attended'),
(23, 122, '2026-05-25', 'attendee', 'attended'),
(23, 107, '2026-06-02', 'attendee', 'attended'),
(24, 58, '2026-05-23', 'volunteer', 'attended'),
(24, 19, '2026-06-27', 'volunteer', 'attended'),
(24, 217, '2026-07-17', 'attendee', 'attended'),
(24, 11, '2026-05-21', 'attendee', 'attended'),
(24, 35, '2026-07-13', 'attendee', 'no_show'),
(24, 201, '2026-06-26', 'attendee', 'attended'),
(24, 182, '2026-07-04', 'attendee', 'cancelled'),
(24, 60, '2026-07-18', 'attendee', 'attended'),
(24, 55, '2026-06-13', 'attendee', 'attended'),
(24, 168, '2026-07-01', 'attendee', 'attended'),
(24, 176, '2026-05-21', 'attendee', 'attended'),
(24, 33, '2026-05-22', 'attendee', 'attended'),
(24, 133, '2026-07-09', 'attendee', 'cancelled'),
(24, 234, '2026-06-16', 'attendee', 'attended'),
(24, 150, '2026-06-17', 'attendee', 'attended'),
(24, 229, '2026-07-16', 'attendee', 'no_show'),
(24, 193, '2026-06-07', 'attendee', 'cancelled'),
(24, 160, '2026-05-31', 'attendee', 'attended'),
(24, 194, '2026-07-19', 'attendee', 'attended'),
(24, 210, '2026-06-06', 'attendee', 'attended'),
(24, 225, '2026-06-04', 'attendee', 'attended'),
(24, 178, '2026-07-06', 'attendee', 'attended'),
(24, 82, '2026-05-29', 'attendee', 'attended'),
(24, 45, '2026-06-13', 'attendee', 'attended'),
(24, 129, '2026-06-27', 'attendee', 'attended'),
(25, 225, '2026-07-09', 'volunteer', 'cancelled'),
(25, 207, '2026-06-02', 'attendee', 'cancelled'),
(25, 89, '2026-07-04', 'attendee', 'cancelled'),
(25, 245, '2026-05-31', 'attendee', 'cancelled'),
(25, 163, '2026-06-17', 'attendee', 'cancelled'),
(25, 74, '2026-06-30', 'attendee', 'cancelled'),
(25, 29, '2026-06-04', 'attendee', 'cancelled'),
(25, 231, '2026-06-20', 'attendee', 'cancelled'),
(25, 223, '2026-07-15', 'attendee', 'cancelled'),
(25, 172, '2026-06-17', 'attendee', 'cancelled'),
(25, 190, '2026-06-18', 'attendee', 'cancelled'),
(25, 212, '2026-06-28', 'attendee', 'cancelled'),
(25, 20, '2026-07-07', 'attendee', 'cancelled'),
(25, 198, '2026-07-25', 'attendee', 'cancelled'),
(25, 165, '2026-07-18', 'attendee', 'cancelled'),
(25, 39, '2026-06-17', 'attendee', 'cancelled'),
(25, 9, '2026-06-14', 'attendee', 'cancelled'),
(25, 41, '2026-07-26', 'attendee', 'cancelled'),
(25, 139, '2026-06-27', 'attendee', 'cancelled'),
(25, 117, '2026-07-05', 'attendee', 'cancelled'),
(25, 65, '2026-05-30', 'attendee', 'cancelled'),
(25, 150, '2026-07-03', 'attendee', 'cancelled'),
(25, 116, '2026-06-12', 'attendee', 'cancelled'),
(25, 62, '2026-07-26', 'attendee', 'cancelled'),
(26, 112, '2026-07-22', 'speaker', 'attended'),
(26, 157, '2026-06-18', 'speaker', 'attended'),
(26, 233, '2026-08-03', 'speaker', 'attended'),
(26, 87, '2026-07-28', 'volunteer', 'attended'),
(26, 116, '2026-06-12', 'volunteer', 'attended'),
(26, 215, '2026-07-15', 'attendee', 'attended'),
(26, 80, '2026-07-10', 'attendee', 'attended'),
(26, 26, '2026-06-25', 'attendee', 'no_show'),
(26, 190, '2026-07-09', 'attendee', 'attended'),
(26, 24, '2026-06-11', 'attendee', 'attended'),
(26, 49, '2026-07-08', 'attendee', 'attended'),
(26, 212, '2026-06-16', 'attendee', 'attended'),
(26, 19, '2026-06-29', 'attendee', 'attended'),
(26, 65, '2026-06-26', 'attendee', 'no_show'),
(26, 118, '2026-06-23', 'attendee', 'attended'),
(26, 10, '2026-06-14', 'attendee', 'attended'),
(26, 241, '2026-06-27', 'attendee', 'attended'),
(26, 154, '2026-07-20', 'attendee', 'attended'),
(26, 126, '2026-06-21', 'attendee', 'attended'),
(26, 5, '2026-07-25', 'attendee', 'attended'),
(26, 95, '2026-07-19', 'attendee', 'attended'),
(26, 108, '2026-08-04', 'attendee', 'attended'),
(26, 244, '2026-07-06', 'attendee', 'attended'),
(26, 52, '2026-06-10', 'attendee', 'attended'),
(26, 2, '2026-07-28', 'attendee', 'attended'),
(26, 191, '2026-07-30', 'attendee', 'no_show'),
(26, 221, '2026-06-27', 'attendee', 'no_show'),
(27, 192, '2026-08-06', 'speaker', 'attended'),
(27, 4, '2026-07-12', 'speaker', 'attended'),
(27, 239, '2026-06-23', 'volunteer', 'attended'),
(27, 38, '2026-07-09', 'attendee', 'attended'),
(27, 229, '2026-06-23', 'attendee', 'attended'),
(27, 36, '2026-06-22', 'attendee', 'attended'),
(27, 218, '2026-06-28', 'attendee', 'no_show'),
(27, 250, '2026-06-26', 'attendee', 'attended'),
(27, 161, '2026-07-20', 'attendee', 'attended'),
(27, 87, '2026-07-07', 'attendee', 'attended'),
(27, 21, '2026-07-16', 'attendee', 'attended'),
(27, 220, '2026-06-16', 'attendee', 'attended'),
(27, 47, '2026-07-16', 'attendee', 'attended'),
(27, 240, '2026-07-01', 'attendee', 'attended'),
(27, 235, '2026-07-21', 'attendee', 'attended'),
(27, 206, '2026-06-30', 'attendee', 'attended'),
(27, 150, '2026-08-05', 'attendee', 'attended'),
(27, 118, '2026-06-20', 'attendee', 'attended'),
(27, 26, '2026-06-14', 'attendee', 'attended'),
(28, 196, '2026-06-24', 'volunteer', 'attended'),
(28, 28, '2026-07-15', 'attendee', 'attended'),
(28, 108, '2026-07-28', 'attendee', 'attended'),
(28, 194, '2026-07-25', 'attendee', 'attended'),
(28, 23, '2026-07-31', 'attendee', 'attended'),
(28, 130, '2026-07-23', 'attendee', 'attended'),
(28, 73, '2026-06-28', 'attendee', 'attended'),
(28, 176, '2026-08-20', 'attendee', 'attended'),
(28, 248, '2026-07-11', 'attendee', 'attended'),
(28, 76, '2026-07-27', 'attendee', 'no_show'),
(28, 20, '2026-08-11', 'attendee', 'attended'),
(28, 216, '2026-08-19', 'attendee', 'attended'),
(28, 99, '2026-08-08', 'attendee', 'attended'),
(28, 48, '2026-08-07', 'attendee', 'attended'),
(28, 220, '2026-07-16', 'attendee', 'cancelled'),
(28, 8, '2026-07-26', 'attendee', 'attended'),
(28, 91, '2026-07-14', 'attendee', 'attended'),
(28, 171, '2026-08-19', 'attendee', 'attended'),
(28, 185, '2026-08-10', 'attendee', 'cancelled'),
(28, 118, '2026-07-08', 'attendee', 'attended'),
(28, 181, '2026-07-22', 'attendee', 'attended'),
(28, 136, '2026-08-16', 'attendee', 'no_show'),
(29, 146, '2026-08-17', 'volunteer', 'attended'),
(29, 223, '2026-08-05', 'volunteer', 'attended'),
(29, 29, '2026-07-23', 'attendee', 'attended'),
(29, 239, '2026-08-15', 'attendee', 'attended'),
(29, 72, '2026-07-31', 'attendee', 'attended'),
(29, 193, '2026-08-28', 'attendee', 'attended'),
(29, 229, '2026-07-21', 'attendee', 'attended'),
(29, 73, '2026-08-06', 'attendee', 'attended'),
(29, 44, '2026-08-21', 'attendee', 'attended'),
(29, 74, '2026-07-03', 'attendee', 'attended'),
(29, 50, '2026-08-09', 'attendee', 'attended'),
(29, 36, '2026-07-14', 'attendee', 'attended'),
(29, 59, '2026-08-24', 'attendee', 'attended'),
(29, 207, '2026-08-06', 'attendee', 'attended'),
(29, 226, '2026-08-09', 'attendee', 'attended'),
(29, 220, '2026-07-10', 'attendee', 'attended'),
(29, 113, '2026-08-02', 'attendee', 'attended'),
(29, 126, '2026-08-15', 'attendee', 'no_show'),
(29, 108, '2026-07-03', 'attendee', 'attended'),
(29, 89, '2026-07-24', 'attendee', 'attended'),
(29, 237, '2026-08-21', 'attendee', 'cancelled'),
(29, 191, '2026-08-18', 'attendee', 'no_show'),
(29, 25, '2026-07-30', 'attendee', 'attended'),
(29, 225, '2026-08-21', 'attendee', 'attended'),
(29, 215, '2026-07-28', 'attendee', 'no_show'),
(29, 53, '2026-08-15', 'attendee', 'attended'),
(29, 12, '2026-07-28', 'attendee', 'attended'),
(29, 100, '2026-08-22', 'attendee', 'attended'),
(29, 210, '2026-08-18', 'attendee', 'attended'),
(29, 221, '2026-07-23', 'attendee', 'no_show'),
(29, 86, '2026-08-26', 'attendee', 'attended'),
(29, 114, '2026-08-19', 'attendee', 'attended'),
(29, 233, '2026-07-21', 'attendee', 'attended'),
(30, 132, '2026-07-17', 'speaker', 'attended'),
(30, 172, '2026-07-19', 'speaker', 'attended'),
(30, 20, '2026-07-30', 'speaker', 'attended'),
(30, 24, '2026-08-06', 'volunteer', 'attended'),
(30, 213, '2026-08-12', 'volunteer', 'attended'),
(30, 209, '2026-08-21', 'attendee', 'no_show'),
(30, 78, '2026-07-31', 'attendee', 'attended'),
(30, 44, '2026-08-25', 'attendee', 'attended'),
(30, 182, '2026-08-28', 'attendee', 'attended'),
(30, 69, '2026-07-21', 'attendee', 'attended'),
(30, 157, '2026-08-11', 'attendee', 'attended'),
(30, 96, '2026-09-01', 'attendee', 'attended'),
(30, 99, '2026-08-23', 'attendee', 'attended'),
(30, 61, '2026-07-12', 'attendee', 'attended'),
(30, 229, '2026-07-13', 'attendee', 'attended'),
(30, 126, '2026-08-07', 'attendee', 'attended'),
(30, 156, '2026-07-20', 'attendee', 'attended'),
(30, 204, '2026-08-23', 'attendee', 'attended'),
(30, 71, '2026-08-23', 'attendee', 'attended'),
(30, 179, '2026-08-25', 'attendee', 'attended'),
(30, 98, '2026-07-08', 'attendee', 'attended'),
(30, 45, '2026-08-08', 'attendee', 'attended'),
(30, 137, '2026-08-03', 'attendee', 'attended'),
(30, 131, '2026-08-06', 'attendee', 'attended'),
(30, 46, '2026-07-26', 'attendee', 'cancelled'),
(30, 33, '2026-07-25', 'attendee', 'no_show'),
(30, 77, '2026-08-10', 'attendee', 'attended'),
(31, 72, '2026-08-10', 'speaker', 'attended'),
(31, 98, '2026-09-07', 'speaker', 'attended'),
(31, 18, '2026-08-23', 'volunteer', 'attended'),
(31, 53, '2026-08-09', 'attendee', 'no_show'),
(31, 240, '2026-07-18', 'attendee', 'no_show'),
(31, 11, '2026-08-17', 'attendee', 'attended'),
(31, 125, '2026-09-08', 'attendee', 'attended'),
(31, 152, '2026-08-18', 'attendee', 'attended'),
(31, 10, '2026-07-30', 'attendee', 'attended'),
(31, 67, '2026-08-29', 'attendee', 'attended'),
(31, 167, '2026-08-04', 'attendee', 'attended'),
(31, 102, '2026-07-23', 'attendee', 'attended'),
(31, 101, '2026-07-29', 'attendee', 'attended'),
(31, 173, '2026-09-04', 'attendee', 'attended'),
(31, 211, '2026-07-27', 'attendee', 'cancelled'),
(31, 34, '2026-08-29', 'attendee', 'cancelled'),
(31, 223, '2026-08-11', 'attendee', 'attended'),
(31, 192, '2026-09-11', 'attendee', 'cancelled'),
(31, 22, '2026-08-16', 'attendee', 'attended'),
(31, 106, '2026-08-29', 'attendee', 'no_show'),
(31, 37, '2026-08-26', 'attendee', 'no_show'),
(31, 176, '2026-08-06', 'attendee', 'attended'),
(31, 48, '2026-08-04', 'attendee', 'attended'),
(31, 90, '2026-08-05', 'attendee', 'attended'),
(32, 147, '2026-08-21', 'speaker', 'attended'),
(32, 225, '2026-09-14', 'speaker', 'attended'),
(32, 248, '2026-08-05', 'volunteer', 'attended'),
(32, 148, '2026-09-22', 'attendee', 'attended'),
(32, 94, '2026-09-02', 'attendee', 'attended'),
(32, 207, '2026-08-29', 'attendee', 'attended'),
(32, 228, '2026-08-19', 'attendee', 'attended'),
(32, 151, '2026-08-27', 'attendee', 'attended'),
(32, 120, '2026-09-06', 'attendee', 'attended'),
(32, 51, '2026-08-12', 'attendee', 'attended'),
(32, 235, '2026-09-08', 'attendee', 'attended'),
(32, 227, '2026-09-04', 'attendee', 'attended'),
(32, 170, '2026-09-14', 'attendee', 'no_show'),
(32, 18, '2026-09-16', 'attendee', 'attended'),
(32, 3, '2026-09-15', 'attendee', 'attended'),
(32, 164, '2026-08-09', 'attendee', 'attended'),
(33, 224, '2026-08-03', 'volunteer', 'cancelled'),
(33, 11, '2026-09-16', 'volunteer', 'cancelled'),
(33, 1, '2026-08-08', 'attendee', 'cancelled'),
(33, 84, '2026-08-28', 'attendee', 'cancelled'),
(33, 240, '2026-09-06', 'attendee', 'cancelled'),
(33, 184, '2026-09-01', 'attendee', 'cancelled'),
(33, 117, '2026-09-25', 'attendee', 'cancelled'),
(33, 101, '2026-09-21', 'attendee', 'cancelled'),
(33, 130, '2026-08-19', 'attendee', 'cancelled'),
(33, 158, '2026-09-16', 'attendee', 'cancelled'),
(33, 250, '2026-08-10', 'attendee', 'cancelled'),
(33, 36, '2026-09-19', 'attendee', 'cancelled'),
(33, 174, '2026-09-05', 'attendee', 'cancelled'),
(33, 138, '2026-08-07', 'attendee', 'cancelled'),
(33, 62, '2026-08-11', 'attendee', 'cancelled'),
(33, 177, '2026-08-27', 'attendee', 'cancelled'),
(33, 129, '2026-09-18', 'attendee', 'cancelled'),
(33, 218, '2026-08-09', 'attendee', 'cancelled'),
(33, 16, '2026-09-08', 'attendee', 'cancelled'),
(34, 96, '2026-09-24', 'volunteer', 'attended'),
(34, 116, '2026-09-14', 'volunteer', 'attended'),
(34, 84, '2026-09-14', 'attendee', 'attended'),
(34, 210, '2026-09-24', 'attendee', 'attended'),
(34, 136, '2026-08-12', 'attendee', 'attended'),
(34, 152, '2026-09-19', 'attendee', 'attended'),
(34, 131, '2026-09-02', 'attendee', 'attended'),
(34, 75, '2026-09-27', 'attendee', 'attended'),
(34, 25, '2026-08-14', 'attendee', 'cancelled'),
(34, 59, '2026-08-18', 'attendee', 'attended'),
(34, 105, '2026-09-10', 'attendee', 'attended'),
(34, 2, '2026-08-31', 'attendee', 'attended'),
(34, 26, '2026-08-12', 'attendee', 'attended'),
(34, 44, '2026-09-02', 'attendee', 'attended'),
(34, 233, '2026-08-17', 'attendee', 'attended'),
(34, 63, '2026-08-22', 'attendee', 'attended'),
(34, 189, '2026-09-26', 'attendee', 'attended'),
(34, 101, '2026-10-03', 'attendee', 'attended'),
(34, 185, '2026-08-20', 'attendee', 'attended'),
(34, 28, '2026-09-05', 'attendee', 'attended'),
(34, 148, '2026-09-06', 'attendee', 'attended'),
(34, 122, '2026-08-18', 'attendee', 'no_show'),
(34, 9, '2026-09-17', 'attendee', 'attended'),
(34, 240, '2026-10-04', 'attendee', 'cancelled'),
(34, 5, '2026-09-06', 'attendee', 'attended'),
(34, 215, '2026-09-13', 'attendee', 'attended'),
(35, 126, '2026-09-21', 'volunteer', 'attended'),
(35, 72, '2026-09-06', 'attendee', 'attended'),
(35, 246, '2026-09-28', 'attendee', 'attended'),
(35, 208, '2026-09-17', 'attendee', 'attended'),
(35, 161, '2026-09-20', 'attendee', 'attended'),
(35, 52, '2026-08-18', 'attendee', 'attended'),
(35, 250, '2026-08-18', 'attendee', 'attended'),
(35, 219, '2026-10-04', 'attendee', 'attended'),
(35, 45, '2026-10-03', 'attendee', 'attended'),
(35, 79, '2026-09-27', 'attendee', 'attended'),
(35, 237, '2026-10-15', 'attendee', 'attended'),
(35, 209, '2026-10-04', 'attendee', 'attended'),
(35, 244, '2026-09-05', 'attendee', 'attended'),
(35, 167, '2026-09-08', 'attendee', 'attended'),
(35, 62, '2026-09-26', 'attendee', 'attended'),
(35, 71, '2026-09-18', 'attendee', 'attended'),
(35, 73, '2026-10-05', 'attendee', 'attended'),
(35, 31, '2026-10-06', 'attendee', 'attended'),
(35, 173, '2026-09-07', 'attendee', 'attended'),
(35, 229, '2026-10-01', 'attendee', 'no_show'),
(35, 159, '2026-08-28', 'attendee', 'attended'),
(35, 172, '2026-09-19', 'attendee', 'attended'),
(35, 178, '2026-09-29', 'attendee', 'no_show'),
(35, 213, '2026-09-16', 'attendee', 'attended'),
(35, 56, '2026-09-15', 'attendee', 'attended'),
(36, 27, '2026-10-10', 'volunteer', 'attended'),
(36, 29, '2026-09-09', 'volunteer', 'attended'),
(36, 109, '2026-09-17', 'attendee', 'attended'),
(36, 113, '2026-10-14', 'attendee', 'attended'),
(36, 131, '2026-09-26', 'attendee', 'no_show'),
(36, 233, '2026-10-14', 'attendee', 'attended'),
(36, 124, '2026-09-18', 'attendee', 'attended'),
(36, 4, '2026-09-05', 'attendee', 'attended'),
(36, 1, '2026-09-03', 'attendee', 'attended'),
(36, 229, '2026-09-14', 'attendee', 'attended'),
(36, 150, '2026-10-01', 'attendee', 'attended'),
(36, 101, '2026-09-22', 'attendee', 'attended'),
(36, 17, '2026-09-08', 'attendee', 'attended'),
(36, 239, '2026-10-13', 'attendee', 'attended'),
(36, 211, '2026-09-28', 'attendee', 'cancelled'),
(36, 237, '2026-10-22', 'attendee', 'attended'),
(36, 117, '2026-10-02', 'attendee', 'attended'),
(36, 155, '2026-10-06', 'attendee', 'attended'),
(37, 237, '2026-10-17', 'volunteer', 'confirmed'),
(37, 221, '2026-11-27', 'volunteer', 'confirmed'),
(37, 149, '2026-10-29', 'attendee', 'confirmed'),
(37, 28, '2026-11-03', 'attendee', 'confirmed'),
(37, 157, '2026-10-08', 'attendee', 'confirmed'),
(37, 229, '2026-11-09', 'attendee', 'confirmed'),
(37, 85, '2026-10-29', 'attendee', 'confirmed'),
(37, 202, '2026-11-27', 'attendee', 'confirmed'),
(37, 220, '2026-12-03', 'attendee', 'confirmed'),
(37, 117, '2026-12-03', 'attendee', 'confirmed'),
(37, 102, '2026-10-30', 'attendee', 'confirmed'),
(37, 3, '2026-10-26', 'attendee', 'confirmed'),
(37, 165, '2026-11-07', 'attendee', 'confirmed'),
(37, 111, '2026-10-11', 'attendee', 'confirmed'),
(37, 54, '2026-11-08', 'attendee', 'confirmed'),
(37, 94, '2026-10-15', 'attendee', 'confirmed'),
(37, 199, '2026-11-22', 'attendee', 'confirmed'),
(38, 79, '2026-12-20', 'speaker', 'confirmed'),
(38, 230, '2026-12-17', 'speaker', 'confirmed'),
(38, 113, '2026-12-21', 'volunteer', 'confirmed'),
(38, 153, '2026-12-15', 'volunteer', 'confirmed'),
(38, 221, '2026-10-25', 'attendee', 'confirmed'),
(38, 46, '2026-12-07', 'attendee', 'confirmed'),
(38, 5, '2026-11-05', 'attendee', 'confirmed'),
(38, 17, '2026-11-17', 'attendee', 'confirmed'),
(38, 171, '2026-10-30', 'attendee', 'confirmed'),
(38, 16, '2026-10-23', 'attendee', 'confirmed'),
(38, 133, '2026-12-07', 'attendee', 'confirmed'),
(38, 52, '2026-12-08', 'attendee', 'confirmed'),
(38, 89, '2026-10-29', 'attendee', 'confirmed'),
(38, 213, '2026-11-20', 'attendee', 'confirmed'),
(38, 63, '2026-10-29', 'attendee', 'confirmed'),
(38, 212, '2026-11-12', 'attendee', 'confirmed'),
(38, 64, '2026-10-30', 'attendee', 'confirmed'),
(38, 202, '2026-12-21', 'attendee', 'confirmed'),
(39, 210, '2026-12-24', 'speaker', 'confirmed'),
(39, 124, '2026-12-12', 'speaker', 'confirmed'),
(39, 33, '2026-11-09', 'volunteer', 'confirmed'),
(39, 113, '2026-12-30', 'attendee', 'confirmed'),
(39, 147, '2026-11-14', 'attendee', 'cancelled'),
(39, 214, '2027-01-04', 'attendee', 'confirmed'),
(39, 191, '2026-11-30', 'attendee', 'confirmed'),
(39, 78, '2026-11-23', 'attendee', 'confirmed'),
(39, 10, '2026-11-25', 'attendee', 'confirmed'),
(39, 226, '2026-11-28', 'attendee', 'confirmed'),
(39, 87, '2026-12-15', 'attendee', 'confirmed'),
(39, 188, '2026-11-13', 'attendee', 'confirmed'),
(39, 19, '2026-12-19', 'attendee', 'confirmed'),
(39, 208, '2026-12-09', 'attendee', 'confirmed'),
(39, 126, '2026-12-10', 'attendee', 'confirmed'),
(39, 135, '2027-01-03', 'attendee', 'confirmed'),
(39, 224, '2026-12-06', 'attendee', 'confirmed'),
(39, 171, '2026-11-30', 'attendee', 'confirmed'),
(39, 217, '2026-12-16', 'attendee', 'confirmed'),
(39, 34, '2026-11-29', 'attendee', 'confirmed'),
(40, 184, '2026-12-30', 'speaker', 'cancelled'),
(40, 243, '2027-01-05', 'speaker', 'confirmed'),
(40, 80, '2027-01-10', 'volunteer', 'confirmed'),
(40, 86, '2026-12-21', 'volunteer', 'confirmed'),
(40, 191, '2027-01-06', 'attendee', 'confirmed'),
(40, 218, '2027-01-23', 'attendee', 'confirmed'),
(40, 57, '2026-12-31', 'attendee', 'confirmed'),
(40, 186, '2026-12-04', 'attendee', 'confirmed'),
(40, 84, '2027-01-24', 'attendee', 'confirmed'),
(40, 121, '2026-12-01', 'attendee', 'confirmed'),
(40, 142, '2026-12-28', 'attendee', 'confirmed');

-- 9. tickets — 746 билет (билет сату)
INSERT INTO tickets (registration_id, ticket_type_id, ticket_code, discount_percent, price_paid, issued_at, is_used) VALUES
(3, 3, 'EV01-00001', 10, 8550, '2025-11-26 18:06:00', TRUE),
(4, 3, 'EV01-00002', 0, 9500, '2026-01-05 16:15:00', TRUE),
(5, 2, 'EV01-00003', 0, 57000, '2026-01-07 09:44:00', TRUE),
(6, 1, 'EV01-00004', 0, 19000, '2025-12-20 12:59:00', TRUE),
(7, 1, 'EV01-00005', 0, 19000, '2025-12-12 11:19:00', TRUE),
(8, 1, 'EV01-00006', 0, 19000, '2026-01-01 18:11:00', FALSE),
(9, 1, 'EV01-00007', 0, 19000, '2026-01-11 12:09:00', FALSE),
(10, 1, 'EV01-00008', 0, 19000, '2025-12-05 16:20:00', TRUE),
(11, 1, 'EV01-00009', 0, 19000, '2025-12-29 19:24:00', TRUE),
(12, 3, 'EV01-00010', 0, 9500, '2025-12-15 19:34:00', TRUE),
(13, 3, 'EV01-00011', 0, 9500, '2026-01-11 12:43:00', TRUE),
(14, 3, 'EV01-00012', 0, 9500, '2026-01-04 13:47:00', TRUE),
(15, 1, 'EV01-00013', 10, 17100, '2025-11-25 12:25:00', TRUE),
(16, 2, 'EV01-00014', 0, 57000, '2026-01-09 21:08:00', TRUE),
(17, 1, 'EV01-00015', 0, 19000, '2025-12-31 13:25:00', TRUE),
(18, 3, 'EV01-00016', 0, 9500, '2025-11-30 11:20:00', TRUE),
(19, 1, 'EV01-00017', 0, 19000, '2025-12-14 19:01:00', TRUE),
(20, 3, 'EV01-00018', 0, 9500, '2025-12-12 21:44:00', TRUE),
(21, 2, 'EV01-00019', 0, 57000, '2026-01-12 12:52:00', TRUE),
(22, 2, 'EV01-00020', 0, 57000, '2026-01-07 12:22:00', TRUE),
(23, 1, 'EV01-00021', 0, 19000, '2026-01-04 16:21:00', TRUE),
(24, 3, 'EV01-00022', 0, 9500, '2026-01-07 17:28:00', FALSE),
(25, 1, 'EV01-00023', 0, 19000, '2025-11-19 12:44:00', TRUE),
(26, 3, 'EV01-00024', 10, 8550, '2025-11-21 19:33:00', TRUE),
(27, 2, 'EV01-00025', 0, 57000, '2025-12-27 12:15:00', TRUE),
(28, 2, 'EV01-00026', 0, 57000, '2025-11-30 13:02:00', TRUE),
(34, 4, 'EV02-00027', 0, 27000, '2025-12-17 15:01:00', FALSE),
(35, 4, 'EV02-00028', 0, 27000, '2025-12-31 21:40:00', TRUE),
(36, 6, 'EV02-00029', 0, 13500, '2025-12-17 20:36:00', TRUE),
(37, 4, 'EV02-00030', 0, 27000, '2026-01-15 15:13:00', FALSE),
(38, 6, 'EV02-00031', 0, 13500, '2025-11-29 09:34:00', TRUE),
(39, 4, 'EV02-00032', 0, 27000, '2026-01-16 15:10:00', TRUE),
(40, 4, 'EV02-00033', 0, 27000, '2025-12-25 21:49:00', TRUE),
(41, 4, 'EV02-00034', 0, 27000, '2025-12-11 13:13:00', TRUE),
(42, 6, 'EV02-00035', 0, 13500, '2025-12-11 10:06:00', TRUE),
(43, 4, 'EV02-00036', 0, 27000, '2025-12-14 18:53:00', TRUE),
(44, 4, 'EV02-00037', 0, 27000, '2025-12-29 20:54:00', FALSE),
(45, 6, 'EV02-00038', 0, 13500, '2025-12-09 18:25:00', TRUE),
(46, 6, 'EV02-00039', 0, 13500, '2025-11-30 11:11:00', FALSE),
(47, 5, 'EV02-00040', 0, 81000, '2026-01-12 18:00:00', TRUE),
(48, 4, 'EV02-00041', 0, 27000, '2026-01-04 09:07:00', FALSE),
(49, 5, 'EV02-00042', 0, 81000, '2025-12-08 20:22:00', FALSE),
(50, 4, 'EV02-00043', 0, 27000, '2026-01-21 18:03:00', TRUE),
(51, 6, 'EV02-00044', 0, 13500, '2025-12-10 12:32:00', TRUE),
(52, 5, 'EV02-00045', 0, 81000, '2025-12-31 09:47:00', TRUE),
(53, 4, 'EV02-00046', 0, 27000, '2025-12-17 21:47:00', FALSE),
(54, 6, 'EV02-00047', 0, 13500, '2025-12-10 12:43:00', TRUE),
(55, 5, 'EV02-00048', 0, 81000, '2026-01-13 11:53:00', TRUE),
(56, 4, 'EV02-00049', 0, 27000, '2025-12-31 21:50:00', TRUE),
(63, 9, 'EV03-00050', 0, 16500, '2025-12-28 13:23:00', TRUE),
(64, 7, 'EV03-00051', 0, 33000, '2025-12-18 20:45:00', TRUE),
(65, 7, 'EV03-00052', 0, 33000, '2025-12-17 09:20:00', TRUE),
(66, 7, 'EV03-00053', 0, 33000, '2026-01-20 18:38:00', FALSE),
(67, 10, 'EV03-00054', 0, 26400, '2025-12-27 11:11:00', TRUE),
(68, 7, 'EV03-00055', 0, 33000, '2025-12-19 11:09:00', TRUE),
(69, 7, 'EV03-00056', 0, 33000, '2026-01-23 15:03:00', TRUE),
(70, 10, 'EV03-00057', 0, 26400, '2026-01-10 13:59:00', TRUE),
(71, 7, 'EV03-00058', 0, 33000, '2026-01-30 14:03:00', TRUE),
(72, 9, 'EV03-00059', 0, 16500, '2025-12-08 15:26:00', FALSE),
(73, 7, 'EV03-00060', 0, 33000, '2025-12-08 14:14:00', TRUE),
(74, 7, 'EV03-00061', 0, 33000, '2025-12-06 11:46:00', TRUE),
(75, 7, 'EV03-00062', 0, 33000, '2025-12-30 18:27:00', TRUE),
(76, 7, 'EV03-00063', 0, 33000, '2025-12-21 16:17:00', TRUE),
(77, 7, 'EV03-00064', 0, 33000, '2025-12-14 18:30:00', TRUE),
(78, 9, 'EV03-00065', 0, 16500, '2025-12-05 17:10:00', TRUE),
(79, 7, 'EV03-00066', 0, 33000, '2026-01-01 20:26:00', TRUE),
(80, 10, 'EV03-00067', 0, 26400, '2025-12-09 20:02:00', TRUE),
(81, 8, 'EV03-00068', 0, 99000, '2025-12-22 15:11:00', FALSE),
(82, 7, 'EV03-00069', 0, 33000, '2025-12-14 19:25:00', FALSE),
(83, 7, 'EV03-00070', 0, 33000, '2026-01-11 12:36:00', TRUE),
(84, 10, 'EV03-00071', 0, 26400, '2025-12-20 10:44:00', TRUE),
(85, 9, 'EV03-00072', 0, 16500, '2025-12-05 19:39:00', TRUE),
(86, 7, 'EV03-00073', 0, 33000, '2025-12-16 21:19:00', FALSE),
(87, 10, 'EV03-00074', 0, 26400, '2025-12-29 20:01:00', TRUE),
(88, 10, 'EV03-00075', 0, 26400, '2026-01-18 10:41:00', TRUE),
(91, 13, 'EV04-00076', 0, 2000, '2026-01-19 20:41:00', TRUE),
(92, 11, 'EV04-00077', 0, 4000, '2026-01-30 21:06:00', TRUE),
(93, 11, 'EV04-00078', 0, 4000, '2026-01-23 18:44:00', FALSE),
(94, 12, 'EV04-00079', 0, 12000, '2026-01-12 17:00:00', TRUE),
(95, 11, 'EV04-00080', 10, 3600, '2026-02-06 16:57:00', TRUE),
(96, 11, 'EV04-00081', 0, 4000, '2026-02-02 11:00:00', TRUE),
(97, 11, 'EV04-00082', 0, 4000, '2026-01-11 12:57:00', TRUE),
(98, 13, 'EV04-00083', 10, 1800, '2026-01-18 13:45:00', TRUE),
(99, 11, 'EV04-00084', 0, 4000, '2026-01-05 16:00:00', TRUE),
(100, 11, 'EV04-00085', 0, 4000, '2026-01-06 20:01:00', TRUE),
(101, 13, 'EV04-00086', 0, 2000, '2026-01-21 18:08:00', TRUE),
(103, 14, 'EV05-00087', 0, 4000, '2026-02-09 15:09:00', TRUE),
(104, 14, 'EV05-00088', 0, 4000, '2025-12-24 10:51:00', TRUE),
(105, 16, 'EV05-00089', 0, 2000, '2025-12-27 14:12:00', FALSE),
(106, 16, 'EV05-00090', 0, 2000, '2026-02-12 14:59:00', TRUE),
(107, 14, 'EV05-00091', 0, 4000, '2025-12-28 11:37:00', TRUE),
(108, 15, 'EV05-00092', 0, 12000, '2026-02-09 17:21:00', TRUE),
(109, 14, 'EV05-00093', 0, 4000, '2026-01-12 12:07:00', TRUE),
(110, 14, 'EV05-00094', 0, 4000, '2026-01-10 14:00:00', TRUE),
(111, 16, 'EV05-00095', 0, 2000, '2025-12-26 10:57:00', TRUE),
(112, 14, 'EV05-00096', 0, 4000, '2026-01-31 17:06:00', TRUE),
(113, 14, 'EV05-00097', 0, 4000, '2026-02-02 10:13:00', TRUE),
(114, 14, 'EV05-00098', 0, 4000, '2025-12-18 20:23:00', TRUE),
(115, 14, 'EV05-00099', 0, 4000, '2026-02-15 15:08:00', TRUE),
(116, 14, 'EV05-00100', 0, 4000, '2026-01-24 14:21:00', TRUE),
(117, 14, 'EV05-00101', 10, 3600, '2026-01-11 14:32:00', TRUE),
(118, 14, 'EV05-00102', 0, 4000, '2026-01-08 15:57:00', TRUE),
(119, 14, 'EV05-00103', 0, 4000, '2026-01-29 19:59:00', TRUE),
(120, 14, 'EV05-00104', 0, 4000, '2026-02-14 19:41:00', TRUE),
(121, 14, 'EV05-00105', 10, 3600, '2026-02-07 21:53:00', TRUE),
(122, 15, 'EV05-00106', 0, 12000, '2026-01-15 14:54:00', TRUE),
(123, 15, 'EV05-00107', 0, 12000, '2026-02-09 16:40:00', TRUE),
(124, 14, 'EV05-00108', 0, 4000, '2026-01-08 11:17:00', TRUE),
(130, 20, 'EV06-00109', 0, 8000, '2026-01-18 14:59:00', TRUE),
(131, 20, 'EV06-00110', 0, 8000, '2026-02-13 14:03:00', FALSE),
(132, 19, 'EV06-00111', 0, 5000, '2026-02-01 16:57:00', FALSE),
(133, 18, 'EV06-00112', 0, 30000, '2026-02-20 17:32:00', TRUE),
(134, 17, 'EV06-00113', 0, 10000, '2026-01-06 12:08:00', TRUE),
(135, 18, 'EV06-00114', 0, 30000, '2026-02-22 21:55:00', FALSE),
(136, 17, 'EV06-00115', 10, 9000, '2026-01-13 19:01:00', TRUE),
(137, 17, 'EV06-00116', 0, 10000, '2026-01-25 15:55:00', TRUE),
(138, 17, 'EV06-00117', 0, 10000, '2026-01-19 13:01:00', TRUE),
(142, 21, 'EV07-00118', 0, 8000, '2026-02-19 20:45:00', TRUE),
(143, 21, 'EV07-00119', 0, 8000, '2026-02-21 17:10:00', TRUE),
(144, 21, 'EV07-00120', 0, 8000, '2026-02-12 10:31:00', TRUE),
(145, 21, 'EV07-00121', 0, 8000, '2026-02-21 11:57:00', TRUE),
(146, 23, 'EV07-00122', 0, 4000, '2026-01-12 16:28:00', TRUE),
(147, 21, 'EV07-00123', 0, 8000, '2026-01-09 21:59:00', TRUE),
(148, 21, 'EV07-00124', 0, 8000, '2026-02-21 20:34:00', TRUE),
(149, 21, 'EV07-00125', 0, 8000, '2026-02-04 10:07:00', TRUE),
(150, 21, 'EV07-00126', 0, 8000, '2026-02-22 14:55:00', TRUE),
(151, 22, 'EV07-00127', 0, 24000, '2026-01-19 18:39:00', TRUE),
(153, 24, 'EV08-00128', 0, 6000, '2026-02-24 16:27:00', FALSE),
(154, 25, 'EV08-00129', 10, 16200, '2026-01-12 20:11:00', FALSE),
(155, 24, 'EV08-00130', 0, 6000, '2026-02-16 16:06:00', FALSE),
(156, 25, 'EV08-00131', 0, 18000, '2026-01-29 09:53:00', FALSE),
(157, 24, 'EV08-00132', 0, 6000, '2026-01-31 11:54:00', FALSE),
(158, 24, 'EV08-00133', 0, 6000, '2026-01-22 09:08:00', FALSE),
(159, 24, 'EV08-00134', 0, 6000, '2026-03-03 16:15:00', FALSE),
(160, 24, 'EV08-00135', 0, 6000, '2026-01-18 11:02:00', FALSE),
(161, 26, 'EV08-00136', 10, 2700, '2026-03-04 17:59:00', FALSE),
(162, 24, 'EV08-00137', 0, 6000, '2026-02-15 20:22:00', FALSE),
(163, 24, 'EV08-00138', 0, 6000, '2026-02-19 10:13:00', FALSE),
(164, 24, 'EV08-00139', 0, 6000, '2026-02-16 17:25:00', FALSE),
(165, 24, 'EV08-00140', 0, 6000, '2026-01-14 17:52:00', FALSE),
(166, 26, 'EV08-00141', 10, 2700, '2026-01-11 19:51:00', FALSE),
(167, 24, 'EV08-00142', 0, 6000, '2026-01-18 10:41:00', FALSE),
(168, 24, 'EV08-00143', 0, 6000, '2026-01-23 20:51:00', FALSE),
(169, 25, 'EV08-00144', 0, 18000, '2026-03-02 11:14:00', FALSE),
(170, 26, 'EV08-00145', 0, 3000, '2026-01-19 21:41:00', FALSE),
(171, 26, 'EV08-00146', 0, 3000, '2026-01-27 13:20:00', FALSE),
(172, 26, 'EV08-00147', 0, 3000, '2026-01-27 12:35:00', FALSE),
(173, 24, 'EV08-00148', 0, 6000, '2026-01-27 16:01:00', FALSE),
(174, 24, 'EV08-00149', 0, 6000, '2026-01-17 19:54:00', FALSE),
(175, 26, 'EV08-00150', 0, 3000, '2026-01-19 17:16:00', FALSE),
(176, 26, 'EV08-00151', 0, 3000, '2026-02-22 09:36:00', FALSE),
(177, 26, 'EV08-00152', 0, 3000, '2026-02-06 13:40:00', FALSE),
(178, 24, 'EV08-00153', 0, 6000, '2026-02-24 20:22:00', FALSE),
(179, 26, 'EV08-00154', 0, 3000, '2026-02-13 12:42:00', FALSE),
(182, 29, 'EV09-00155', 0, 6500, '2026-02-24 19:03:00', FALSE),
(183, 29, 'EV09-00156', 10, 5850, '2026-01-19 09:21:00', TRUE),
(184, 30, 'EV09-00157', 0, 10400, '2026-03-07 10:27:00', TRUE),
(185, 27, 'EV09-00158', 0, 13000, '2026-01-19 16:34:00', TRUE),
(186, 27, 'EV09-00159', 0, 13000, '2026-01-27 09:24:00', TRUE),
(187, 29, 'EV09-00160', 0, 6500, '2026-03-02 13:54:00', TRUE),
(188, 30, 'EV09-00161', 0, 10400, '2026-01-29 21:34:00', TRUE),
(189, 27, 'EV09-00162', 10, 11700, '2026-02-24 14:46:00', TRUE),
(190, 30, 'EV09-00163', 0, 10400, '2026-03-14 19:36:00', TRUE),
(191, 27, 'EV09-00164', 10, 11700, '2026-02-12 14:55:00', FALSE),
(192, 27, 'EV09-00165', 0, 13000, '2026-02-12 13:18:00', TRUE),
(198, 31, 'EV10-00166', 0, 17000, '2026-03-01 09:21:00', TRUE),
(199, 31, 'EV10-00167', 0, 17000, '2026-03-12 09:16:00', TRUE),
(200, 33, 'EV10-00168', 0, 8500, '2026-03-26 11:39:00', TRUE),
(201, 31, 'EV10-00169', 0, 17000, '2026-03-27 20:12:00', TRUE),
(202, 31, 'EV10-00170', 0, 17000, '2026-02-10 17:31:00', TRUE),
(203, 31, 'EV10-00171', 0, 17000, '2026-02-04 11:55:00', FALSE),
(204, 31, 'EV10-00172', 10, 15300, '2026-02-20 19:13:00', TRUE),
(205, 31, 'EV10-00173', 0, 17000, '2026-03-20 21:54:00', TRUE),
(206, 32, 'EV10-00174', 0, 51000, '2026-02-14 12:12:00', TRUE),
(207, 31, 'EV10-00175', 0, 17000, '2026-02-28 13:13:00', TRUE),
(208, 31, 'EV10-00176', 0, 17000, '2026-03-06 16:37:00', FALSE),
(209, 31, 'EV10-00177', 10, 15300, '2026-02-26 20:22:00', TRUE),
(210, 31, 'EV10-00178', 0, 17000, '2026-02-10 11:07:00', TRUE),
(211, 31, 'EV10-00179', 0, 17000, '2026-02-03 11:58:00', FALSE),
(212, 33, 'EV10-00180', 0, 8500, '2026-03-05 13:48:00', TRUE),
(213, 31, 'EV10-00181', 0, 17000, '2026-03-22 11:26:00', TRUE),
(214, 32, 'EV10-00182', 0, 51000, '2026-03-11 17:43:00', TRUE),
(215, 32, 'EV10-00183', 10, 45900, '2026-03-16 16:37:00', TRUE),
(216, 33, 'EV10-00184', 0, 8500, '2026-03-15 10:22:00', TRUE),
(217, 33, 'EV10-00185', 0, 8500, '2026-03-12 19:50:00', TRUE),
(218, 32, 'EV10-00186', 0, 51000, '2026-03-03 18:55:00', TRUE),
(220, 35, 'EV11-00187', 0, 63000, '2026-02-14 15:06:00', TRUE),
(221, 34, 'EV11-00188', 0, 21000, '2026-03-08 18:55:00', FALSE),
(222, 34, 'EV11-00189', 0, 21000, '2026-03-26 09:35:00', TRUE),
(223, 36, 'EV11-00190', 0, 10500, '2026-04-03 11:00:00', TRUE),
(224, 34, 'EV11-00191', 0, 21000, '2026-03-22 09:34:00', TRUE),
(225, 36, 'EV11-00192', 0, 10500, '2026-03-02 20:23:00', TRUE),
(226, 34, 'EV11-00193', 0, 21000, '2026-03-03 18:02:00', TRUE),
(227, 34, 'EV11-00194', 0, 21000, '2026-03-31 12:56:00', TRUE),
(228, 35, 'EV11-00195', 0, 63000, '2026-02-12 13:27:00', TRUE),
(229, 36, 'EV11-00196', 0, 10500, '2026-03-18 17:05:00', TRUE),
(230, 34, 'EV11-00197', 0, 21000, '2026-03-23 12:13:00', TRUE),
(231, 36, 'EV11-00198', 0, 10500, '2026-02-08 14:29:00', TRUE),
(232, 34, 'EV11-00199', 0, 21000, '2026-02-08 12:48:00', TRUE),
(233, 34, 'EV11-00200', 0, 21000, '2026-02-08 16:45:00', TRUE),
(234, 34, 'EV11-00201', 0, 21000, '2026-03-24 10:00:00', TRUE),
(235, 34, 'EV11-00202', 10, 18900, '2026-03-10 09:30:00', FALSE),
(236, 34, 'EV11-00203', 0, 21000, '2026-03-29 21:06:00', TRUE),
(237, 34, 'EV11-00204', 0, 21000, '2026-04-02 19:10:00', TRUE),
(238, 34, 'EV11-00205', 0, 21000, '2026-03-13 20:46:00', TRUE),
(239, 34, 'EV11-00206', 10, 18900, '2026-02-07 19:09:00', TRUE),
(246, 40, 'EV12-00207', 0, 20000, '2026-02-22 10:22:00', TRUE),
(247, 40, 'EV12-00208', 0, 20000, '2026-03-04 20:50:00', FALSE),
(248, 39, 'EV12-00209', 0, 12500, '2026-03-10 15:09:00', TRUE),
(249, 40, 'EV12-00210', 0, 20000, '2026-04-09 18:59:00', TRUE),
(250, 37, 'EV12-00211', 10, 22500, '2026-03-13 21:20:00', TRUE),
(251, 40, 'EV12-00212', 10, 18000, '2026-02-15 21:40:00', TRUE),
(252, 40, 'EV12-00213', 0, 20000, '2026-02-25 15:09:00', FALSE),
(253, 38, 'EV12-00214', 0, 75000, '2026-03-09 15:01:00', TRUE),
(254, 38, 'EV12-00215', 0, 75000, '2026-04-05 13:50:00', TRUE),
(255, 37, 'EV12-00216', 0, 25000, '2026-03-06 17:01:00', FALSE),
(256, 39, 'EV12-00217', 0, 12500, '2026-03-23 20:16:00', TRUE),
(257, 39, 'EV12-00218', 10, 11250, '2026-03-05 20:01:00', TRUE),
(258, 39, 'EV12-00219', 0, 12500, '2026-03-27 16:01:00', TRUE),
(259, 37, 'EV12-00220', 0, 25000, '2026-02-23 20:57:00', TRUE),
(260, 37, 'EV12-00221', 0, 25000, '2026-03-10 18:36:00', TRUE),
(261, 40, 'EV12-00222', 0, 20000, '2026-03-19 16:07:00', TRUE),
(262, 39, 'EV12-00223', 0, 12500, '2026-02-25 11:51:00', TRUE),
(263, 37, 'EV12-00224', 0, 25000, '2026-02-24 20:04:00', TRUE),
(264, 40, 'EV12-00225', 0, 20000, '2026-04-07 16:41:00', TRUE),
(265, 37, 'EV12-00226', 0, 25000, '2026-03-16 10:55:00', TRUE),
(266, 37, 'EV12-00227', 0, 25000, '2026-03-26 10:07:00', TRUE),
(271, 41, 'EV13-00228', 0, 31000, '2026-03-23 12:32:00', TRUE),
(272, 43, 'EV13-00229', 0, 15500, '2026-03-04 10:35:00', FALSE),
(273, 41, 'EV13-00230', 0, 31000, '2026-02-26 18:57:00', TRUE),
(274, 42, 'EV13-00231', 0, 93000, '2026-03-05 11:53:00', FALSE),
(275, 41, 'EV13-00232', 0, 31000, '2026-04-19 19:10:00', TRUE),
(276, 41, 'EV13-00233', 10, 27900, '2026-03-11 15:18:00', TRUE),
(277, 43, 'EV13-00234', 0, 15500, '2026-03-31 15:43:00', TRUE),
(278, 41, 'EV13-00235', 10, 27900, '2026-02-24 09:15:00', TRUE),
(279, 41, 'EV13-00236', 0, 31000, '2026-04-10 09:43:00', FALSE),
(280, 41, 'EV13-00237', 0, 31000, '2026-04-08 14:17:00', TRUE),
(281, 42, 'EV13-00238', 0, 93000, '2026-04-18 15:59:00', FALSE),
(282, 42, 'EV13-00239', 0, 93000, '2026-03-07 13:50:00', FALSE),
(283, 41, 'EV13-00240', 0, 31000, '2026-03-03 21:07:00', TRUE),
(284, 41, 'EV13-00241', 0, 31000, '2026-03-15 19:32:00', TRUE),
(285, 41, 'EV13-00242', 0, 31000, '2026-03-28 19:08:00', FALSE),
(286, 41, 'EV13-00243', 0, 31000, '2026-03-09 11:36:00', TRUE),
(287, 41, 'EV13-00244', 0, 31000, '2026-02-21 11:47:00', TRUE),
(288, 41, 'EV13-00245', 0, 31000, '2026-03-03 19:22:00', TRUE),
(290, 46, 'EV14-00246', 0, 3000, '2026-04-07 13:11:00', TRUE),
(291, 45, 'EV14-00247', 0, 18000, '2026-03-21 14:27:00', TRUE),
(292, 44, 'EV14-00248', 0, 6000, '2026-03-27 13:11:00', FALSE),
(293, 44, 'EV14-00249', 0, 6000, '2026-04-10 21:05:00', TRUE),
(294, 44, 'EV14-00250', 0, 6000, '2026-04-02 11:27:00', TRUE),
(295, 46, 'EV14-00251', 0, 3000, '2026-03-23 14:35:00', TRUE),
(296, 44, 'EV14-00252', 0, 6000, '2026-03-17 20:26:00', FALSE),
(297, 46, 'EV14-00253', 0, 3000, '2026-04-26 18:40:00', FALSE),
(298, 46, 'EV14-00254', 0, 3000, '2026-04-22 12:11:00', FALSE),
(299, 46, 'EV14-00255', 10, 2700, '2026-03-06 20:20:00', TRUE),
(300, 45, 'EV14-00256', 0, 18000, '2026-04-22 16:07:00', TRUE),
(301, 44, 'EV14-00257', 0, 6000, '2026-03-15 21:33:00', FALSE),
(302, 44, 'EV14-00258', 0, 6000, '2026-04-16 21:45:00', TRUE),
(303, 44, 'EV14-00259', 0, 6000, '2026-03-03 09:05:00', TRUE),
(304, 44, 'EV14-00260', 0, 6000, '2026-04-03 12:22:00', TRUE),
(306, 47, 'EV15-00261', 0, 6000, '2026-05-06 19:01:00', TRUE),
(307, 50, 'EV15-00262', 0, 4800, '2026-05-06 21:25:00', TRUE),
(308, 47, 'EV15-00263', 0, 6000, '2026-03-17 17:35:00', TRUE),
(309, 47, 'EV15-00264', 0, 6000, '2026-04-23 16:38:00', TRUE),
(310, 50, 'EV15-00265', 0, 4800, '2026-04-22 14:28:00', TRUE),
(311, 47, 'EV15-00266', 0, 6000, '2026-03-26 18:50:00', TRUE),
(312, 50, 'EV15-00267', 10, 4320, '2026-04-05 20:16:00', TRUE),
(313, 49, 'EV15-00268', 0, 3000, '2026-03-17 09:53:00', TRUE),
(314, 47, 'EV15-00269', 0, 6000, '2026-05-06 13:21:00', TRUE),
(315, 50, 'EV15-00270', 0, 4800, '2026-03-18 10:18:00', TRUE),
(316, 47, 'EV15-00271', 0, 6000, '2026-03-26 09:25:00', TRUE),
(317, 50, 'EV15-00272', 0, 4800, '2026-03-12 10:56:00', TRUE),
(318, 47, 'EV15-00273', 0, 6000, '2026-04-27 10:45:00', TRUE),
(319, 49, 'EV15-00274', 0, 3000, '2026-04-11 10:35:00', TRUE),
(320, 48, 'EV15-00275', 0, 18000, '2026-04-23 16:12:00', TRUE),
(321, 47, 'EV15-00276', 0, 6000, '2026-04-18 11:20:00', TRUE),
(322, 47, 'EV15-00277', 0, 6000, '2026-04-09 09:02:00', TRUE),
(323, 50, 'EV15-00278', 0, 4800, '2026-03-13 21:57:00', FALSE),
(324, 50, 'EV15-00279', 10, 4320, '2026-05-06 21:07:00', TRUE),
(325, 50, 'EV15-00280', 0, 4800, '2026-04-30 21:05:00', TRUE),
(326, 47, 'EV15-00281', 0, 6000, '2026-04-15 15:05:00', TRUE),
(327, 50, 'EV15-00282', 0, 4800, '2026-04-28 11:59:00', TRUE),
(328, 49, 'EV15-00283', 0, 3000, '2026-05-01 21:19:00', TRUE),
(329, 47, 'EV15-00284', 0, 6000, '2026-05-02 20:30:00', FALSE),
(330, 47, 'EV15-00285', 10, 5400, '2026-03-19 17:02:00', TRUE),
(331, 47, 'EV15-00286', 0, 6000, '2026-04-11 20:31:00', TRUE),
(332, 49, 'EV15-00287', 0, 3000, '2026-05-05 20:55:00', TRUE),
(333, 47, 'EV15-00288', 0, 6000, '2026-03-15 14:47:00', TRUE),
(334, 48, 'EV15-00289', 0, 18000, '2026-03-20 13:56:00', TRUE),
(335, 47, 'EV15-00290', 0, 6000, '2026-03-14 15:00:00', TRUE),
(336, 48, 'EV15-00291', 0, 18000, '2026-03-31 14:00:00', FALSE),
(343, 51, 'EV16-00292', 0, 8000, '2026-03-21 12:27:00', TRUE),
(344, 51, 'EV16-00293', 0, 8000, '2026-04-24 13:54:00', FALSE),
(345, 51, 'EV16-00294', 10, 7200, '2026-04-11 20:15:00', TRUE),
(346, 51, 'EV16-00295', 0, 8000, '2026-05-05 15:47:00', TRUE),
(347, 51, 'EV16-00296', 0, 8000, '2026-05-09 10:47:00', TRUE),
(348, 53, 'EV16-00297', 0, 4000, '2026-04-25 12:49:00', TRUE),
(353, 54, 'EV17-00298', 0, 6000, '2026-05-21 20:40:00', TRUE),
(354, 54, 'EV17-00299', 0, 6000, '2026-05-19 20:59:00', TRUE),
(355, 56, 'EV17-00300', 0, 3000, '2026-04-13 16:13:00', TRUE),
(356, 56, 'EV17-00301', 0, 3000, '2026-05-10 19:20:00', TRUE),
(357, 56, 'EV17-00302', 0, 3000, '2026-05-11 10:30:00', TRUE),
(358, 54, 'EV17-00303', 0, 6000, '2026-05-10 12:04:00', TRUE),
(359, 54, 'EV17-00304', 0, 6000, '2026-05-13 13:23:00', TRUE),
(360, 54, 'EV17-00305', 0, 6000, '2026-05-23 20:41:00', TRUE),
(361, 56, 'EV17-00306', 0, 3000, '2026-04-12 12:31:00', TRUE),
(362, 55, 'EV17-00307', 0, 18000, '2026-04-02 18:17:00', TRUE),
(364, 58, 'EV18-00308', 0, 24000, '2026-04-27 16:17:00', FALSE),
(365, 60, 'EV18-00309', 0, 6400, '2026-05-19 20:10:00', FALSE),
(366, 60, 'EV18-00310', 0, 6400, '2026-04-09 13:05:00', FALSE),
(367, 59, 'EV18-00311', 0, 4000, '2026-04-26 17:43:00', FALSE),
(368, 57, 'EV18-00312', 0, 8000, '2026-05-27 21:33:00', FALSE),
(369, 58, 'EV18-00313', 0, 24000, '2026-05-31 20:08:00', FALSE),
(370, 57, 'EV18-00314', 0, 8000, '2026-05-25 17:42:00', FALSE),
(371, 60, 'EV18-00315', 0, 6400, '2026-05-11 17:56:00', FALSE),
(372, 59, 'EV18-00316', 0, 4000, '2026-04-11 14:01:00', FALSE),
(373, 57, 'EV18-00317', 0, 8000, '2026-05-02 11:10:00', FALSE),
(374, 60, 'EV18-00318', 0, 6400, '2026-05-12 15:12:00', FALSE),
(375, 59, 'EV18-00319', 0, 4000, '2026-05-26 14:39:00', FALSE),
(376, 60, 'EV18-00320', 0, 6400, '2026-04-09 11:20:00', FALSE),
(377, 57, 'EV18-00321', 0, 8000, '2026-05-25 13:15:00', FALSE),
(379, 61, 'EV19-00322', 0, 15000, '2026-05-02 18:15:00', TRUE),
(380, 61, 'EV19-00323', 0, 15000, '2026-05-22 20:31:00', TRUE),
(381, 61, 'EV19-00324', 0, 15000, '2026-05-22 11:07:00', FALSE),
(382, 61, 'EV19-00325', 0, 15000, '2026-04-10 14:12:00', FALSE),
(383, 61, 'EV19-00326', 0, 15000, '2026-04-16 09:00:00', TRUE),
(384, 63, 'EV19-00327', 0, 7500, '2026-04-10 12:15:00', TRUE),
(385, 61, 'EV19-00328', 0, 15000, '2026-05-16 09:21:00', TRUE),
(386, 61, 'EV19-00329', 0, 15000, '2026-05-12 14:23:00', TRUE),
(387, 63, 'EV19-00330', 10, 6750, '2026-05-25 11:00:00', TRUE),
(388, 63, 'EV19-00331', 0, 7500, '2026-06-06 14:47:00', TRUE),
(389, 61, 'EV19-00332', 0, 15000, '2026-05-04 19:14:00', TRUE),
(390, 61, 'EV19-00333', 0, 15000, '2026-05-11 18:50:00', TRUE),
(391, 61, 'EV19-00334', 0, 15000, '2026-05-31 11:21:00', TRUE),
(392, 61, 'EV19-00335', 0, 15000, '2026-05-04 21:31:00', TRUE),
(393, 61, 'EV19-00336', 0, 15000, '2026-05-02 13:37:00', TRUE),
(394, 63, 'EV19-00337', 0, 7500, '2026-05-19 10:42:00', TRUE),
(400, 65, 'EV20-00338', 0, 45000, '2026-06-15 17:56:00', FALSE),
(401, 64, 'EV20-00339', 10, 13500, '2026-05-31 20:24:00', TRUE),
(402, 66, 'EV20-00340', 0, 7500, '2026-04-18 09:51:00', TRUE),
(403, 64, 'EV20-00341', 0, 15000, '2026-05-21 15:44:00', FALSE),
(404, 64, 'EV20-00342', 0, 15000, '2026-04-19 09:13:00', TRUE),
(405, 64, 'EV20-00343', 0, 15000, '2026-06-09 10:19:00', FALSE),
(406, 66, 'EV20-00344', 0, 7500, '2026-05-27 11:52:00', TRUE),
(407, 64, 'EV20-00345', 0, 15000, '2026-06-13 19:57:00', FALSE),
(408, 64, 'EV20-00346', 0, 15000, '2026-05-04 12:37:00', FALSE),
(409, 64, 'EV20-00347', 0, 15000, '2026-05-21 21:20:00', TRUE),
(410, 65, 'EV20-00348', 0, 45000, '2026-06-08 17:59:00', TRUE),
(411, 66, 'EV20-00349', 0, 7500, '2026-06-03 16:50:00', TRUE),
(412, 64, 'EV20-00350', 0, 15000, '2026-05-17 21:57:00', TRUE),
(413, 64, 'EV20-00351', 0, 15000, '2026-06-08 14:38:00', TRUE),
(414, 65, 'EV20-00352', 10, 40500, '2026-06-16 21:15:00', TRUE),
(415, 64, 'EV20-00353', 0, 15000, '2026-06-03 14:28:00', TRUE),
(416, 64, 'EV20-00354', 0, 15000, '2026-04-25 21:00:00', TRUE),
(417, 64, 'EV20-00355', 0, 15000, '2026-04-28 21:10:00', TRUE),
(418, 64, 'EV20-00356', 10, 13500, '2026-04-20 16:48:00', TRUE),
(419, 66, 'EV20-00357', 0, 7500, '2026-06-07 13:10:00', TRUE),
(420, 66, 'EV20-00358', 10, 6750, '2026-05-18 09:37:00', TRUE),
(422, 67, 'EV21-00359', 0, 19000, '2026-05-14 12:38:00', TRUE),
(423, 67, 'EV21-00360', 10, 17100, '2026-06-23 12:05:00', TRUE),
(424, 67, 'EV21-00361', 0, 19000, '2026-05-19 14:34:00', TRUE),
(425, 67, 'EV21-00362', 0, 19000, '2026-06-03 18:31:00', TRUE),
(426, 70, 'EV21-00363', 0, 15200, '2026-06-13 19:12:00', TRUE),
(427, 67, 'EV21-00364', 0, 19000, '2026-06-10 18:00:00', TRUE),
(428, 67, 'EV21-00365', 0, 19000, '2026-04-27 10:41:00', TRUE),
(429, 67, 'EV21-00366', 0, 19000, '2026-05-01 18:18:00', TRUE),
(430, 67, 'EV21-00367', 0, 19000, '2026-04-29 20:19:00', FALSE),
(431, 67, 'EV21-00368', 0, 19000, '2026-06-23 10:44:00', TRUE),
(432, 67, 'EV21-00369', 0, 19000, '2026-06-25 20:44:00', TRUE),
(433, 68, 'EV21-00370', 0, 57000, '2026-06-04 10:04:00', FALSE),
(434, 69, 'EV21-00371', 0, 9500, '2026-05-15 12:18:00', TRUE),
(435, 70, 'EV21-00372', 0, 15200, '2026-05-24 10:38:00', TRUE),
(436, 67, 'EV21-00373', 0, 19000, '2026-05-02 21:59:00', TRUE),
(437, 67, 'EV21-00374', 0, 19000, '2026-05-08 20:30:00', TRUE),
(438, 67, 'EV21-00375', 0, 19000, '2026-06-18 13:59:00', FALSE),
(439, 68, 'EV21-00376', 10, 51300, '2026-06-08 13:57:00', TRUE),
(440, 67, 'EV21-00377', 0, 19000, '2026-06-16 18:11:00', TRUE),
(441, 70, 'EV21-00378', 0, 15200, '2026-05-29 13:18:00', FALSE),
(442, 68, 'EV21-00379', 10, 51300, '2026-05-04 16:37:00', TRUE),
(443, 67, 'EV21-00380', 0, 19000, '2026-06-11 21:24:00', TRUE),
(444, 69, 'EV21-00381', 0, 9500, '2026-05-29 21:30:00', TRUE),
(445, 69, 'EV21-00382', 0, 9500, '2026-05-25 10:13:00', FALSE),
(446, 69, 'EV21-00383', 0, 9500, '2026-05-21 14:26:00', TRUE),
(447, 70, 'EV21-00384', 0, 15200, '2026-06-21 13:35:00', TRUE),
(448, 67, 'EV21-00385', 0, 19000, '2026-05-03 09:04:00', FALSE),
(454, 71, 'EV22-00386', 0, 27000, '2026-06-28 20:14:00', TRUE),
(455, 71, 'EV22-00387', 10, 24300, '2026-06-26 11:53:00', TRUE),
(456, 71, 'EV22-00388', 0, 27000, '2026-05-28 10:04:00', TRUE),
(457, 73, 'EV22-00389', 10, 12150, '2026-05-07 19:49:00', TRUE),
(458, 71, 'EV22-00390', 0, 27000, '2026-06-28 13:52:00', TRUE),
(459, 71, 'EV22-00391', 0, 27000, '2026-06-08 13:36:00', TRUE),
(460, 71, 'EV22-00392', 0, 27000, '2026-06-30 17:22:00', TRUE),
(461, 72, 'EV22-00393', 0, 81000, '2026-05-25 15:11:00', TRUE),
(462, 71, 'EV22-00394', 0, 27000, '2026-06-27 14:44:00', FALSE),
(463, 71, 'EV22-00395', 0, 27000, '2026-05-06 16:22:00', TRUE),
(464, 71, 'EV22-00396', 0, 27000, '2026-06-30 11:46:00', TRUE),
(465, 71, 'EV22-00397', 0, 27000, '2026-05-17 17:33:00', TRUE),
(466, 71, 'EV22-00398', 0, 27000, '2026-06-03 18:30:00', TRUE),
(467, 71, 'EV22-00399', 10, 24300, '2026-05-16 12:26:00', TRUE),
(468, 71, 'EV22-00400', 0, 27000, '2026-06-14 14:00:00', TRUE),
(469, 71, 'EV22-00401', 0, 27000, '2026-06-17 21:12:00', TRUE),
(474, 76, 'EV23-00402', 0, 16500, '2026-06-09 09:04:00', TRUE),
(475, 74, 'EV23-00403', 0, 33000, '2026-06-17 14:35:00', TRUE),
(476, 74, 'EV23-00404', 10, 29700, '2026-07-03 20:17:00', TRUE),
(477, 74, 'EV23-00405', 0, 33000, '2026-06-15 12:58:00', TRUE),
(478, 74, 'EV23-00406', 0, 33000, '2026-06-22 18:14:00', TRUE),
(479, 74, 'EV23-00407', 10, 29700, '2026-05-24 19:49:00', FALSE),
(480, 76, 'EV23-00408', 0, 16500, '2026-06-30 16:34:00', TRUE),
(481, 74, 'EV23-00409', 0, 33000, '2026-06-21 17:42:00', TRUE),
(482, 74, 'EV23-00410', 0, 33000, '2026-05-30 10:59:00', TRUE),
(483, 74, 'EV23-00411', 0, 33000, '2026-06-08 20:55:00', TRUE),
(484, 76, 'EV23-00412', 0, 16500, '2026-07-09 13:29:00', TRUE),
(485, 74, 'EV23-00413', 0, 33000, '2026-07-08 14:30:00', TRUE),
(486, 74, 'EV23-00414', 0, 33000, '2026-06-12 20:58:00', TRUE),
(487, 74, 'EV23-00415', 0, 33000, '2026-06-18 21:04:00', TRUE),
(488, 74, 'EV23-00416', 0, 33000, '2026-07-06 21:37:00', TRUE),
(489, 74, 'EV23-00417', 0, 33000, '2026-06-24 13:06:00', TRUE),
(490, 76, 'EV23-00418', 0, 16500, '2026-06-12 14:57:00', TRUE),
(491, 75, 'EV23-00419', 0, 99000, '2026-05-25 18:03:00', TRUE),
(492, 74, 'EV23-00420', 0, 33000, '2026-06-02 16:22:00', TRUE),
(495, 77, 'EV24-00421', 0, 4000, '2026-07-17 16:41:00', TRUE),
(496, 79, 'EV24-00422', 0, 2000, '2026-05-21 09:10:00', TRUE),
(497, 77, 'EV24-00423', 0, 4000, '2026-07-13 10:44:00', FALSE),
(498, 77, 'EV24-00424', 0, 4000, '2026-06-26 21:16:00', TRUE),
(499, 80, 'EV24-00425', 0, 3200, '2026-07-04 21:20:00', FALSE),
(500, 77, 'EV24-00426', 0, 4000, '2026-07-18 14:51:00', TRUE),
(501, 79, 'EV24-00427', 10, 1800, '2026-06-13 13:10:00', TRUE),
(502, 77, 'EV24-00428', 0, 4000, '2026-07-01 12:21:00', TRUE),
(503, 77, 'EV24-00429', 0, 4000, '2026-05-21 19:51:00', TRUE),
(504, 77, 'EV24-00430', 10, 3600, '2026-05-22 10:12:00', TRUE),
(505, 77, 'EV24-00431', 0, 4000, '2026-07-09 19:32:00', FALSE),
(506, 78, 'EV24-00432', 0, 12000, '2026-06-16 19:04:00', TRUE),
(507, 77, 'EV24-00433', 0, 4000, '2026-06-17 15:44:00', TRUE),
(508, 80, 'EV24-00434', 10, 2880, '2026-07-16 09:10:00', FALSE),
(509, 80, 'EV24-00435', 0, 3200, '2026-06-07 11:14:00', FALSE),
(510, 79, 'EV24-00436', 0, 2000, '2026-05-31 18:46:00', TRUE),
(511, 80, 'EV24-00437', 10, 2880, '2026-07-19 14:28:00', TRUE),
(512, 77, 'EV24-00438', 0, 4000, '2026-06-06 11:57:00', TRUE),
(513, 77, 'EV24-00439', 0, 4000, '2026-06-04 12:27:00', TRUE),
(514, 78, 'EV24-00440', 0, 12000, '2026-07-06 21:12:00', TRUE),
(515, 80, 'EV24-00441', 10, 2880, '2026-05-29 21:00:00', TRUE),
(516, 77, 'EV24-00442', 0, 4000, '2026-06-13 12:32:00', TRUE),
(517, 77, 'EV24-00443', 10, 3600, '2026-06-27 10:16:00', TRUE),
(519, 81, 'EV25-00444', 0, 4000, '2026-06-02 14:58:00', FALSE),
(520, 81, 'EV25-00445', 0, 4000, '2026-07-04 21:23:00', FALSE),
(521, 81, 'EV25-00446', 0, 4000, '2026-05-31 10:41:00', FALSE),
(522, 81, 'EV25-00447', 0, 4000, '2026-06-17 20:39:00', FALSE),
(523, 82, 'EV25-00448', 0, 12000, '2026-06-30 13:00:00', FALSE),
(524, 83, 'EV25-00449', 0, 2000, '2026-06-04 21:39:00', FALSE),
(525, 83, 'EV25-00450', 0, 2000, '2026-06-20 18:41:00', FALSE),
(526, 81, 'EV25-00451', 0, 4000, '2026-07-15 16:47:00', FALSE),
(527, 82, 'EV25-00452', 0, 12000, '2026-06-17 11:17:00', FALSE),
(528, 81, 'EV25-00453', 0, 4000, '2026-06-18 12:56:00', FALSE),
(529, 81, 'EV25-00454', 0, 4000, '2026-06-28 15:12:00', FALSE),
(530, 81, 'EV25-00455', 10, 3600, '2026-07-07 09:05:00', FALSE),
(531, 81, 'EV25-00456', 0, 4000, '2026-07-25 13:43:00', FALSE),
(532, 83, 'EV25-00457', 0, 2000, '2026-07-18 18:25:00', FALSE),
(533, 81, 'EV25-00458', 0, 4000, '2026-06-17 09:32:00', FALSE),
(534, 82, 'EV25-00459', 0, 12000, '2026-06-14 12:38:00', FALSE),
(535, 81, 'EV25-00460', 0, 4000, '2026-07-26 19:13:00', FALSE),
(536, 81, 'EV25-00461', 0, 4000, '2026-06-27 13:39:00', FALSE),
(537, 81, 'EV25-00462', 0, 4000, '2026-07-05 11:29:00', FALSE),
(538, 81, 'EV25-00463', 0, 4000, '2026-05-30 09:56:00', FALSE),
(539, 81, 'EV25-00464', 0, 4000, '2026-07-03 10:53:00', FALSE),
(540, 81, 'EV25-00465', 0, 4000, '2026-06-12 09:17:00', FALSE),
(541, 83, 'EV25-00466', 0, 2000, '2026-07-26 12:45:00', FALSE),
(547, 85, 'EV26-00467', 0, 30000, '2026-07-15 19:32:00', TRUE),
(548, 86, 'EV26-00468', 0, 5000, '2026-07-10 21:38:00', TRUE),
(549, 84, 'EV26-00469', 0, 10000, '2026-06-25 20:11:00', FALSE),
(550, 84, 'EV26-00470', 0, 10000, '2026-07-09 11:17:00', TRUE),
(551, 85, 'EV26-00471', 0, 30000, '2026-06-11 21:48:00', TRUE),
(552, 84, 'EV26-00472', 0, 10000, '2026-07-08 15:14:00', TRUE),
(553, 84, 'EV26-00473', 0, 10000, '2026-06-16 12:34:00', TRUE),
(554, 86, 'EV26-00474', 0, 5000, '2026-06-29 09:38:00', TRUE),
(555, 84, 'EV26-00475', 0, 10000, '2026-06-26 14:16:00', FALSE),
(556, 84, 'EV26-00476', 0, 10000, '2026-06-23 15:48:00', TRUE),
(557, 86, 'EV26-00477', 0, 5000, '2026-06-14 20:01:00', TRUE),
(558, 85, 'EV26-00478', 10, 27000, '2026-06-27 10:08:00', TRUE),
(559, 84, 'EV26-00479', 0, 10000, '2026-07-20 09:13:00', TRUE),
(560, 84, 'EV26-00480', 0, 10000, '2026-06-21 15:47:00', TRUE),
(561, 86, 'EV26-00481', 0, 5000, '2026-07-25 09:31:00', TRUE),
(562, 86, 'EV26-00482', 0, 5000, '2026-07-19 16:04:00', TRUE),
(563, 84, 'EV26-00483', 0, 10000, '2026-08-04 21:21:00', TRUE),
(564, 84, 'EV26-00484', 0, 10000, '2026-07-06 20:16:00', TRUE),
(565, 85, 'EV26-00485', 0, 30000, '2026-06-10 16:23:00', TRUE),
(566, 84, 'EV26-00486', 0, 10000, '2026-07-28 13:57:00', TRUE),
(567, 84, 'EV26-00487', 0, 10000, '2026-07-30 13:20:00', FALSE),
(568, 84, 'EV26-00488', 10, 9000, '2026-06-27 13:08:00', FALSE),
(572, 88, 'EV27-00489', 0, 24000, '2026-07-09 16:20:00', TRUE),
(573, 87, 'EV27-00490', 0, 8000, '2026-06-23 17:14:00', TRUE),
(574, 87, 'EV27-00491', 0, 8000, '2026-06-22 14:13:00', TRUE),
(575, 87, 'EV27-00492', 0, 8000, '2026-06-28 15:14:00', FALSE),
(576, 87, 'EV27-00493', 0, 8000, '2026-06-26 19:43:00', TRUE),
(577, 90, 'EV27-00494', 0, 6400, '2026-07-20 19:53:00', TRUE),
(578, 87, 'EV27-00495', 0, 8000, '2026-07-07 19:35:00', TRUE),
(579, 90, 'EV27-00496', 10, 5760, '2026-07-16 20:52:00', TRUE),
(580, 87, 'EV27-00497', 0, 8000, '2026-06-16 09:27:00', TRUE),
(581, 87, 'EV27-00498', 10, 7200, '2026-07-16 18:26:00', TRUE),
(582, 90, 'EV27-00499', 0, 6400, '2026-07-01 15:31:00', TRUE),
(583, 87, 'EV27-00500', 0, 8000, '2026-07-21 19:42:00', TRUE),
(584, 87, 'EV27-00501', 0, 8000, '2026-06-30 20:43:00', TRUE),
(585, 88, 'EV27-00502', 0, 24000, '2026-08-05 10:47:00', TRUE),
(586, 87, 'EV27-00503', 0, 8000, '2026-06-20 19:32:00', TRUE),
(587, 89, 'EV27-00504', 0, 4000, '2026-06-14 17:25:00', TRUE),
(589, 93, 'EV28-00505', 0, 3000, '2026-07-15 19:43:00', TRUE),
(590, 93, 'EV28-00506', 0, 3000, '2026-07-28 10:38:00', TRUE),
(591, 93, 'EV28-00507', 0, 3000, '2026-07-25 14:33:00', TRUE),
(592, 93, 'EV28-00508', 0, 3000, '2026-07-31 12:58:00', TRUE),
(593, 91, 'EV28-00509', 0, 6000, '2026-07-23 17:49:00', TRUE),
(594, 92, 'EV28-00510', 0, 18000, '2026-06-28 16:44:00', TRUE),
(595, 91, 'EV28-00511', 10, 5400, '2026-08-20 09:39:00', TRUE),
(596, 91, 'EV28-00512', 0, 6000, '2026-07-11 09:05:00', TRUE),
(597, 93, 'EV28-00513', 0, 3000, '2026-07-27 09:11:00', FALSE),
(598, 92, 'EV28-00514', 10, 16200, '2026-08-11 18:43:00', TRUE),
(599, 91, 'EV28-00515', 0, 6000, '2026-08-19 21:26:00', TRUE),
(600, 91, 'EV28-00516', 0, 6000, '2026-08-08 12:10:00', TRUE),
(601, 91, 'EV28-00517', 0, 6000, '2026-08-07 14:45:00', TRUE),
(602, 91, 'EV28-00518', 0, 6000, '2026-07-16 20:26:00', FALSE),
(603, 92, 'EV28-00519', 0, 18000, '2026-07-26 12:19:00', TRUE),
(604, 93, 'EV28-00520', 0, 3000, '2026-07-14 10:46:00', TRUE),
(605, 91, 'EV28-00521', 0, 6000, '2026-08-19 10:33:00', TRUE),
(606, 92, 'EV28-00522', 0, 18000, '2026-08-10 10:11:00', FALSE),
(607, 91, 'EV28-00523', 0, 6000, '2026-07-08 16:46:00', TRUE),
(608, 91, 'EV28-00524', 0, 6000, '2026-07-22 12:03:00', TRUE),
(609, 91, 'EV28-00525', 0, 6000, '2026-08-16 15:59:00', FALSE),
(612, 95, 'EV29-00526', 10, 51300, '2026-07-23 20:43:00', TRUE),
(613, 94, 'EV29-00527', 0, 19000, '2026-08-15 15:25:00', TRUE),
(614, 94, 'EV29-00528', 0, 19000, '2026-07-31 16:24:00', TRUE),
(615, 94, 'EV29-00529', 0, 19000, '2026-08-28 21:20:00', TRUE),
(616, 96, 'EV29-00530', 0, 9500, '2026-07-21 16:26:00', TRUE),
(617, 94, 'EV29-00531', 0, 19000, '2026-08-06 14:22:00', TRUE),
(618, 94, 'EV29-00532', 0, 19000, '2026-08-21 12:13:00', TRUE),
(619, 95, 'EV29-00533', 0, 57000, '2026-07-03 19:43:00', TRUE),
(620, 94, 'EV29-00534', 10, 17100, '2026-08-09 12:48:00', TRUE),
(621, 94, 'EV29-00535', 0, 19000, '2026-07-14 20:19:00', TRUE),
(622, 96, 'EV29-00536', 0, 9500, '2026-08-24 12:53:00', TRUE),
(623, 94, 'EV29-00537', 10, 17100, '2026-08-06 11:38:00', TRUE),
(624, 94, 'EV29-00538', 0, 19000, '2026-08-09 09:47:00', TRUE),
(625, 95, 'EV29-00539', 0, 57000, '2026-07-10 17:16:00', TRUE),
(626, 94, 'EV29-00540', 0, 19000, '2026-08-02 16:28:00', TRUE),
(627, 94, 'EV29-00541', 0, 19000, '2026-08-15 20:43:00', FALSE),
(628, 94, 'EV29-00542', 10, 17100, '2026-07-03 11:43:00', TRUE),
(629, 96, 'EV29-00543', 0, 9500, '2026-07-24 19:11:00', TRUE),
(630, 94, 'EV29-00544', 0, 19000, '2026-08-21 12:42:00', FALSE),
(631, 95, 'EV29-00545', 0, 57000, '2026-08-18 15:25:00', FALSE),
(632, 94, 'EV29-00546', 0, 19000, '2026-07-30 10:37:00', TRUE),
(633, 94, 'EV29-00547', 0, 19000, '2026-08-21 12:53:00', TRUE),
(634, 95, 'EV29-00548', 0, 57000, '2026-07-28 13:05:00', FALSE),
(635, 94, 'EV29-00549', 0, 19000, '2026-08-15 14:49:00', TRUE),
(636, 96, 'EV29-00550', 0, 9500, '2026-07-28 10:06:00', TRUE),
(637, 95, 'EV29-00551', 0, 57000, '2026-08-22 18:52:00', TRUE),
(638, 96, 'EV29-00552', 0, 9500, '2026-08-18 16:27:00', TRUE),
(639, 94, 'EV29-00553', 0, 19000, '2026-07-23 21:22:00', FALSE),
(640, 94, 'EV29-00554', 10, 17100, '2026-08-26 14:06:00', TRUE),
(641, 94, 'EV29-00555', 0, 19000, '2026-08-19 17:45:00', TRUE),
(642, 94, 'EV29-00556', 0, 19000, '2026-07-21 13:52:00', TRUE),
(648, 100, 'EV30-00557', 0, 21600, '2026-08-21 17:37:00', FALSE),
(649, 97, 'EV30-00558', 10, 24300, '2026-07-31 12:19:00', TRUE),
(650, 97, 'EV30-00559', 0, 27000, '2026-08-25 21:50:00', TRUE),
(651, 97, 'EV30-00560', 0, 27000, '2026-08-28 13:58:00', TRUE),
(652, 100, 'EV30-00561', 0, 21600, '2026-07-21 13:39:00', TRUE),
(653, 97, 'EV30-00562', 0, 27000, '2026-08-11 17:42:00', TRUE),
(654, 99, 'EV30-00563', 0, 13500, '2026-09-01 11:22:00', TRUE),
(655, 100, 'EV30-00564', 0, 21600, '2026-08-23 18:56:00', TRUE),
(656, 97, 'EV30-00565', 0, 27000, '2026-07-12 09:15:00', TRUE),
(657, 97, 'EV30-00566', 0, 27000, '2026-07-13 17:26:00', TRUE),
(658, 97, 'EV30-00567', 0, 27000, '2026-08-07 15:15:00', TRUE),
(659, 97, 'EV30-00568', 0, 27000, '2026-07-20 13:24:00', TRUE),
(660, 97, 'EV30-00569', 0, 27000, '2026-08-23 14:37:00', TRUE),
(661, 97, 'EV30-00570', 0, 27000, '2026-08-23 15:16:00', TRUE),
(662, 100, 'EV30-00571', 10, 19440, '2026-08-25 13:07:00', TRUE),
(663, 100, 'EV30-00572', 0, 21600, '2026-07-08 17:47:00', TRUE),
(664, 97, 'EV30-00573', 0, 27000, '2026-08-08 18:45:00', TRUE),
(665, 97, 'EV30-00574', 0, 27000, '2026-08-03 12:56:00', TRUE),
(666, 99, 'EV30-00575', 0, 13500, '2026-08-06 11:20:00', TRUE),
(667, 97, 'EV30-00576', 0, 27000, '2026-07-26 19:36:00', FALSE),
(668, 97, 'EV30-00577', 10, 24300, '2026-07-25 16:27:00', FALSE),
(669, 97, 'EV30-00578', 0, 27000, '2026-08-10 14:32:00', TRUE),
(673, 101, 'EV31-00579', 10, 29700, '2026-08-09 15:53:00', FALSE),
(674, 102, 'EV31-00580', 0, 99000, '2026-07-18 18:45:00', FALSE),
(675, 103, 'EV31-00581', 0, 16500, '2026-08-17 15:43:00', TRUE),
(676, 101, 'EV31-00582', 0, 33000, '2026-09-08 16:04:00', TRUE),
(677, 101, 'EV31-00583', 0, 33000, '2026-08-18 10:37:00', TRUE),
(678, 103, 'EV31-00584', 0, 16500, '2026-07-30 14:45:00', TRUE),
(679, 101, 'EV31-00585', 0, 33000, '2026-08-29 17:51:00', TRUE),
(680, 102, 'EV31-00586', 0, 99000, '2026-08-04 21:17:00', TRUE),
(681, 103, 'EV31-00587', 0, 16500, '2026-07-23 18:08:00', TRUE),
(682, 103, 'EV31-00588', 0, 16500, '2026-07-29 13:29:00', TRUE),
(683, 101, 'EV31-00589', 0, 33000, '2026-09-04 20:28:00', TRUE),
(684, 103, 'EV31-00590', 0, 16500, '2026-07-27 10:30:00', FALSE),
(685, 102, 'EV31-00591', 0, 99000, '2026-08-29 17:24:00', FALSE),
(686, 101, 'EV31-00592', 0, 33000, '2026-08-11 17:21:00', TRUE),
(687, 101, 'EV31-00593', 0, 33000, '2026-09-11 20:07:00', FALSE),
(688, 101, 'EV31-00594', 0, 33000, '2026-08-16 21:50:00', TRUE),
(689, 101, 'EV31-00595', 0, 33000, '2026-08-29 09:24:00', FALSE),
(690, 103, 'EV31-00596', 0, 16500, '2026-08-26 12:08:00', FALSE),
(691, 101, 'EV31-00597', 0, 33000, '2026-08-06 12:11:00', TRUE),
(692, 101, 'EV31-00598', 0, 33000, '2026-08-04 13:08:00', TRUE),
(693, 101, 'EV31-00599', 0, 33000, '2026-08-05 18:23:00', TRUE),
(697, 104, 'EV32-00600', 0, 15000, '2026-09-22 21:19:00', TRUE),
(698, 104, 'EV32-00601', 0, 15000, '2026-09-02 20:35:00', TRUE),
(699, 104, 'EV32-00602', 0, 15000, '2026-08-29 20:35:00', TRUE),
(700, 104, 'EV32-00603', 0, 15000, '2026-08-19 21:26:00', TRUE),
(701, 104, 'EV32-00604', 0, 15000, '2026-08-27 14:41:00', TRUE),
(702, 104, 'EV32-00605', 10, 13500, '2026-09-06 14:10:00', TRUE),
(703, 105, 'EV32-00606', 10, 40500, '2026-08-12 20:52:00', TRUE),
(704, 105, 'EV32-00607', 10, 40500, '2026-09-08 16:47:00', TRUE),
(705, 104, 'EV32-00608', 0, 15000, '2026-09-04 10:39:00', TRUE),
(706, 105, 'EV32-00609', 0, 45000, '2026-09-14 16:59:00', FALSE),
(707, 104, 'EV32-00610', 10, 13500, '2026-09-16 09:42:00', TRUE),
(708, 104, 'EV32-00611', 0, 15000, '2026-09-15 11:24:00', TRUE),
(709, 104, 'EV32-00612', 0, 15000, '2026-08-09 09:35:00', TRUE),
(712, 109, 'EV33-00613', 0, 2500, '2026-08-08 11:07:00', FALSE),
(713, 107, 'EV33-00614', 0, 5000, '2026-08-28 16:34:00', FALSE),
(714, 107, 'EV33-00615', 0, 5000, '2026-09-06 12:11:00', FALSE),
(715, 108, 'EV33-00616', 0, 15000, '2026-09-01 16:14:00', FALSE),
(716, 107, 'EV33-00617', 0, 5000, '2026-09-25 17:23:00', FALSE),
(717, 107, 'EV33-00618', 0, 5000, '2026-09-21 21:23:00', FALSE),
(718, 107, 'EV33-00619', 0, 5000, '2026-08-19 18:57:00', FALSE),
(719, 107, 'EV33-00620', 0, 5000, '2026-09-16 19:14:00', FALSE),
(720, 110, 'EV33-00621', 0, 4000, '2026-08-10 14:01:00', FALSE),
(721, 110, 'EV33-00622', 0, 4000, '2026-09-19 16:11:00', FALSE),
(722, 110, 'EV33-00623', 0, 4000, '2026-09-05 20:32:00', FALSE),
(723, 108, 'EV33-00624', 0, 15000, '2026-08-07 20:09:00', FALSE),
(724, 107, 'EV33-00625', 10, 4500, '2026-08-11 09:10:00', FALSE),
(725, 107, 'EV33-00626', 0, 5000, '2026-08-27 15:02:00', FALSE),
(726, 107, 'EV33-00627', 0, 5000, '2026-09-18 17:56:00', FALSE),
(727, 107, 'EV33-00628', 0, 5000, '2026-08-09 09:16:00', FALSE),
(728, 107, 'EV33-00629', 0, 5000, '2026-09-08 17:40:00', FALSE),
(731, 113, 'EV34-00630', 0, 2500, '2026-09-14 21:22:00', TRUE),
(732, 112, 'EV34-00631', 0, 15000, '2026-09-24 18:57:00', TRUE),
(733, 112, 'EV34-00632', 0, 15000, '2026-08-12 18:05:00', TRUE),
(734, 111, 'EV34-00633', 0, 5000, '2026-09-19 12:10:00', TRUE),
(735, 112, 'EV34-00634', 0, 15000, '2026-09-02 12:13:00', TRUE),
(736, 111, 'EV34-00635', 0, 5000, '2026-09-27 16:06:00', TRUE),
(737, 111, 'EV34-00636', 0, 5000, '2026-08-14 17:08:00', FALSE),
(738, 112, 'EV34-00637', 0, 15000, '2026-08-18 11:29:00', TRUE),
(739, 113, 'EV34-00638', 0, 2500, '2026-09-10 12:09:00', TRUE),
(740, 111, 'EV34-00639', 0, 5000, '2026-08-31 17:06:00', TRUE),
(741, 112, 'EV34-00640', 0, 15000, '2026-08-12 20:09:00', TRUE),
(742, 111, 'EV34-00641', 0, 5000, '2026-09-02 14:26:00', TRUE),
(743, 111, 'EV34-00642', 0, 5000, '2026-08-17 15:43:00', TRUE),
(744, 111, 'EV34-00643', 0, 5000, '2026-08-22 18:25:00', TRUE),
(745, 111, 'EV34-00644', 0, 5000, '2026-09-26 11:34:00', TRUE),
(746, 112, 'EV34-00645', 0, 15000, '2026-10-03 09:32:00', TRUE),
(747, 111, 'EV34-00646', 0, 5000, '2026-08-20 18:41:00', TRUE),
(748, 112, 'EV34-00647', 0, 15000, '2026-09-05 21:18:00', TRUE),
(749, 112, 'EV34-00648', 0, 15000, '2026-09-06 17:03:00', TRUE),
(750, 113, 'EV34-00649', 0, 2500, '2026-08-18 15:10:00', FALSE),
(751, 111, 'EV34-00650', 0, 5000, '2026-09-17 10:22:00', TRUE),
(752, 113, 'EV34-00651', 0, 2500, '2026-10-04 16:04:00', FALSE),
(753, 113, 'EV34-00652', 0, 2500, '2026-09-06 10:40:00', TRUE),
(754, 111, 'EV34-00653', 0, 5000, '2026-09-13 16:19:00', TRUE),
(756, 114, 'EV35-00654', 0, 9000, '2026-09-06 14:39:00', TRUE),
(757, 114, 'EV35-00655', 0, 9000, '2026-09-28 20:53:00', TRUE),
(758, 115, 'EV35-00656', 0, 27000, '2026-09-17 20:55:00', TRUE),
(759, 114, 'EV35-00657', 0, 9000, '2026-09-20 14:37:00', TRUE),
(760, 116, 'EV35-00658', 0, 4500, '2026-08-18 20:21:00', TRUE),
(761, 116, 'EV35-00659', 0, 4500, '2026-08-18 20:52:00', TRUE),
(762, 114, 'EV35-00660', 0, 9000, '2026-10-04 17:53:00', TRUE),
(763, 114, 'EV35-00661', 10, 8100, '2026-10-03 21:29:00', TRUE),
(764, 114, 'EV35-00662', 0, 9000, '2026-09-27 10:29:00', TRUE),
(765, 114, 'EV35-00663', 10, 8100, '2026-10-15 10:40:00', TRUE),
(766, 115, 'EV35-00664', 0, 27000, '2026-10-04 13:49:00', TRUE),
(767, 115, 'EV35-00665', 0, 27000, '2026-09-05 17:14:00', TRUE),
(768, 114, 'EV35-00666', 0, 9000, '2026-09-08 11:12:00', TRUE),
(769, 116, 'EV35-00667', 0, 4500, '2026-09-26 11:21:00', TRUE),
(770, 116, 'EV35-00668', 10, 4050, '2026-09-18 20:19:00', TRUE),
(771, 116, 'EV35-00669', 0, 4500, '2026-10-05 10:13:00', TRUE),
(772, 114, 'EV35-00670', 0, 9000, '2026-10-06 11:49:00', TRUE),
(773, 114, 'EV35-00671', 10, 8100, '2026-09-07 19:24:00', TRUE),
(774, 114, 'EV35-00672', 0, 9000, '2026-10-01 15:01:00', FALSE),
(775, 114, 'EV35-00673', 0, 9000, '2026-08-28 20:14:00', TRUE),
(776, 115, 'EV35-00674', 0, 27000, '2026-09-19 17:06:00', TRUE),
(777, 115, 'EV35-00675', 0, 27000, '2026-09-29 12:34:00', FALSE),
(778, 114, 'EV35-00676', 0, 9000, '2026-09-16 19:45:00', TRUE),
(779, 116, 'EV35-00677', 10, 4050, '2026-09-15 17:03:00', TRUE),
(782, 117, 'EV36-00678', 0, 12000, '2026-09-17 12:43:00', TRUE),
(783, 117, 'EV36-00679', 0, 12000, '2026-10-14 10:40:00', TRUE),
(784, 120, 'EV36-00680', 0, 9600, '2026-09-26 18:34:00', FALSE),
(785, 117, 'EV36-00681', 0, 12000, '2026-10-14 14:36:00', TRUE),
(786, 120, 'EV36-00682', 0, 9600, '2026-09-18 11:08:00', TRUE),
(787, 117, 'EV36-00683', 0, 12000, '2026-09-05 13:09:00', TRUE),
(788, 117, 'EV36-00684', 0, 12000, '2026-09-03 18:53:00', TRUE),
(789, 120, 'EV36-00685', 0, 9600, '2026-09-14 17:26:00', TRUE),
(790, 117, 'EV36-00686', 0, 12000, '2026-10-01 17:09:00', TRUE),
(791, 119, 'EV36-00687', 0, 6000, '2026-09-22 21:59:00', TRUE),
(792, 118, 'EV36-00688', 10, 32400, '2026-09-08 21:06:00', TRUE),
(793, 117, 'EV36-00689', 0, 12000, '2026-10-13 12:09:00', TRUE),
(794, 119, 'EV36-00690', 0, 6000, '2026-09-28 21:30:00', FALSE),
(795, 120, 'EV36-00691', 0, 9600, '2026-10-22 19:18:00', TRUE),
(796, 117, 'EV36-00692', 0, 12000, '2026-10-02 10:10:00', TRUE),
(797, 117, 'EV36-00693', 0, 12000, '2026-10-06 17:24:00', TRUE),
(800, 121, 'EV37-00694', 10, 17100, '2026-10-29 10:00:00', FALSE),
(801, 121, 'EV37-00695', 0, 19000, '2026-11-03 16:04:00', FALSE),
(802, 121, 'EV37-00696', 0, 19000, '2026-10-08 17:00:00', FALSE),
(803, 123, 'EV37-00697', 0, 9500, '2026-11-09 10:51:00', FALSE),
(804, 122, 'EV37-00698', 0, 57000, '2026-10-29 10:30:00', FALSE),
(805, 121, 'EV37-00699', 0, 19000, '2026-11-27 18:36:00', FALSE),
(806, 122, 'EV37-00700', 0, 57000, '2026-12-03 14:54:00', FALSE),
(807, 121, 'EV37-00701', 0, 19000, '2026-12-03 15:53:00', FALSE),
(808, 121, 'EV37-00702', 0, 19000, '2026-10-30 09:22:00', FALSE),
(809, 121, 'EV37-00703', 10, 17100, '2026-10-26 17:05:00', FALSE),
(810, 121, 'EV37-00704', 0, 19000, '2026-11-07 20:29:00', FALSE),
(811, 121, 'EV37-00705', 0, 19000, '2026-10-11 11:31:00', FALSE),
(812, 121, 'EV37-00706', 0, 19000, '2026-11-08 13:26:00', FALSE),
(813, 121, 'EV37-00707', 10, 17100, '2026-10-15 20:49:00', FALSE),
(814, 122, 'EV37-00708', 0, 57000, '2026-11-22 15:20:00', FALSE),
(819, 124, 'EV38-00709', 0, 27000, '2026-10-25 10:12:00', FALSE),
(820, 126, 'EV38-00710', 0, 13500, '2026-12-07 19:15:00', FALSE),
(821, 124, 'EV38-00711', 0, 27000, '2026-11-05 17:23:00', FALSE),
(822, 124, 'EV38-00712', 0, 27000, '2026-11-17 11:01:00', FALSE),
(823, 124, 'EV38-00713', 10, 24300, '2026-10-30 21:31:00', FALSE),
(824, 124, 'EV38-00714', 0, 27000, '2026-10-23 09:21:00', FALSE),
(825, 124, 'EV38-00715', 0, 27000, '2026-12-07 15:23:00', FALSE),
(826, 124, 'EV38-00716', 0, 27000, '2026-12-08 16:43:00', FALSE),
(827, 124, 'EV38-00717', 0, 27000, '2026-10-29 17:01:00', FALSE),
(828, 124, 'EV38-00718', 0, 27000, '2026-11-20 18:59:00', FALSE),
(829, 124, 'EV38-00719', 0, 27000, '2026-10-29 13:20:00', FALSE),
(830, 124, 'EV38-00720', 0, 27000, '2026-11-12 16:59:00', FALSE),
(831, 124, 'EV38-00721', 0, 27000, '2026-10-30 13:22:00', FALSE),
(832, 125, 'EV38-00722', 0, 81000, '2026-12-21 14:41:00', FALSE),
(836, 130, 'EV39-00723', 0, 26400, '2026-12-30 16:00:00', FALSE),
(837, 127, 'EV39-00724', 0, 33000, '2026-11-14 11:15:00', FALSE),
(838, 127, 'EV39-00725', 10, 29700, '2027-01-04 09:11:00', FALSE),
(839, 129, 'EV39-00726', 0, 16500, '2026-11-30 09:09:00', FALSE),
(840, 127, 'EV39-00727', 0, 33000, '2026-11-23 12:58:00', FALSE),
(841, 127, 'EV39-00728', 0, 33000, '2026-11-25 16:18:00', FALSE),
(842, 129, 'EV39-00729', 0, 16500, '2026-11-28 21:58:00', FALSE),
(843, 127, 'EV39-00730', 0, 33000, '2026-12-15 17:11:00', FALSE),
(844, 127, 'EV39-00731', 0, 33000, '2026-11-13 21:15:00', FALSE),
(845, 127, 'EV39-00732', 0, 33000, '2026-12-19 19:02:00', FALSE),
(846, 130, 'EV39-00733', 0, 26400, '2026-12-09 21:26:00', FALSE),
(847, 128, 'EV39-00734', 0, 99000, '2026-12-10 17:01:00', FALSE),
(848, 130, 'EV39-00735', 0, 26400, '2027-01-03 20:25:00', FALSE),
(849, 127, 'EV39-00736', 10, 29700, '2026-12-06 17:25:00', FALSE),
(850, 127, 'EV39-00737', 0, 33000, '2026-11-30 17:17:00', FALSE),
(851, 127, 'EV39-00738', 10, 29700, '2026-12-16 20:50:00', FALSE),
(852, 129, 'EV39-00739', 0, 16500, '2026-11-29 12:46:00', FALSE),
(857, 131, 'EV40-00740', 0, 15000, '2027-01-06 09:58:00', FALSE),
(858, 131, 'EV40-00741', 0, 15000, '2027-01-23 11:18:00', FALSE),
(859, 133, 'EV40-00742', 0, 7500, '2026-12-31 21:58:00', FALSE),
(860, 131, 'EV40-00743', 0, 15000, '2026-12-04 17:57:00', FALSE),
(861, 133, 'EV40-00744', 0, 7500, '2027-01-24 16:46:00', FALSE),
(862, 132, 'EV40-00745', 0, 45000, '2026-12-01 16:14:00', FALSE),
(863, 131, 'EV40-00746', 0, 15000, '2026-12-28 20:46:00', FALSE);

-- 10. payments — 746 төлем
INSERT INTO payments (ticket_id, amount, payment_date, payment_method, status) VALUES
(1, 8550, '2025-11-26 18:31:00', 'mobile_app', 'paid'),
(2, 9500, '2026-01-05 16:25:00', 'card', 'paid'),
(3, 57000, '2026-01-07 10:09:00', 'mobile_app', 'paid'),
(4, 19000, '2025-12-20 13:17:00', 'mobile_app', 'paid'),
(5, 19000, '2025-12-12 11:29:00', 'card', 'paid'),
(6, 19000, '2026-01-01 18:25:00', 'card', 'paid'),
(7, 19000, '2026-01-11 12:22:00', 'mobile_app', 'refunded'),
(8, 19000, '2025-12-05 16:39:00', 'bank_transfer', 'paid'),
(9, 19000, '2025-12-29 19:28:00', 'cash', 'paid'),
(10, 9500, '2025-12-15 19:53:00', 'card', 'paid'),
(11, 9500, '2026-01-11 12:46:00', 'mobile_app', 'paid'),
(12, 9500, '2026-01-04 14:08:00', 'cash', 'paid'),
(13, 17100, '2025-11-25 12:37:00', 'bank_transfer', 'paid'),
(14, 57000, '2026-01-09 21:31:00', 'bank_transfer', 'paid'),
(15, 19000, '2025-12-31 13:52:00', 'mobile_app', 'paid'),
(16, 9500, '2025-11-30 11:49:00', 'bank_transfer', 'paid'),
(17, 19000, '2025-12-14 19:13:00', 'mobile_app', 'paid'),
(18, 9500, '2025-12-12 22:11:00', 'mobile_app', 'paid'),
(19, 57000, '2026-01-12 13:15:00', 'card', 'paid'),
(20, 57000, '2026-01-07 12:27:00', 'card', 'paid'),
(21, 19000, '2026-01-04 16:24:00', 'mobile_app', 'paid'),
(22, 9500, '2026-01-07 17:29:00', 'mobile_app', 'paid'),
(23, 19000, '2025-11-19 13:01:00', 'mobile_app', 'paid'),
(24, 8550, '2025-11-21 19:36:00', 'bank_transfer', 'paid'),
(25, 57000, '2025-12-27 12:21:00', 'mobile_app', 'paid'),
(26, 57000, '2025-11-30 13:30:00', 'mobile_app', 'paid'),
(27, 27000, '2025-12-17 15:08:00', 'card', 'paid'),
(28, 27000, '2025-12-31 22:09:00', 'mobile_app', 'paid'),
(29, 13500, '2025-12-17 20:48:00', 'card', 'paid'),
(30, 27000, '2026-01-15 15:41:00', 'card', 'refunded'),
(31, 13500, '2025-11-29 09:51:00', 'mobile_app', 'paid'),
(32, 27000, '2026-01-16 15:33:00', 'mobile_app', 'paid'),
(33, 27000, '2025-12-25 21:50:00', 'card', 'paid'),
(34, 27000, '2025-12-11 13:27:00', 'mobile_app', 'paid'),
(35, 13500, '2025-12-11 10:29:00', 'mobile_app', 'paid'),
(36, 27000, '2025-12-14 19:14:00', 'bank_transfer', 'paid'),
(37, 27000, '2025-12-29 21:12:00', 'card', 'refunded'),
(38, 13500, '2025-12-09 18:27:00', 'cash', 'paid'),
(39, 13500, '2025-11-30 11:36:00', 'card', 'refunded'),
(40, 81000, '2026-01-12 18:03:00', 'card', 'paid'),
(41, 27000, '2026-01-04 09:27:00', 'card', 'refunded'),
(42, 81000, '2025-12-08 20:38:00', 'card', 'paid'),
(43, 27000, '2026-01-21 18:28:00', 'cash', 'paid'),
(44, 13500, '2025-12-10 12:56:00', 'card', 'paid'),
(45, 81000, '2025-12-31 10:00:00', 'card', 'paid'),
(46, 27000, '2025-12-17 22:04:00', 'card', 'refunded'),
(47, 13500, '2025-12-10 13:02:00', 'card', 'paid'),
(48, 81000, '2026-01-13 12:17:00', 'mobile_app', 'paid'),
(49, 27000, '2025-12-31 22:03:00', 'bank_transfer', 'paid'),
(50, 16500, '2025-12-28 13:25:00', 'card', 'paid'),
(51, 33000, '2025-12-18 21:12:00', 'bank_transfer', 'paid'),
(52, 33000, '2025-12-17 09:50:00', 'card', 'paid'),
(53, 33000, '2026-01-20 19:04:00', 'bank_transfer', 'paid'),
(54, 26400, '2025-12-27 11:33:00', 'cash', 'paid'),
(55, 33000, '2025-12-19 11:12:00', 'mobile_app', 'paid'),
(56, 33000, '2026-01-23 15:12:00', 'card', 'paid'),
(57, 26400, '2026-01-10 14:13:00', 'mobile_app', 'paid'),
(58, 33000, '2026-01-30 14:28:00', 'card', 'paid'),
(59, 16500, '2025-12-08 15:29:00', 'mobile_app', 'paid'),
(60, 33000, '2025-12-08 14:29:00', 'mobile_app', 'paid'),
(61, 33000, '2025-12-06 11:56:00', 'cash', 'paid'),
(62, 33000, '2025-12-30 18:38:00', 'mobile_app', 'paid'),
(63, 33000, '2025-12-21 16:43:00', 'mobile_app', 'paid'),
(64, 33000, '2025-12-14 18:49:00', 'card', 'paid'),
(65, 16500, '2025-12-05 17:40:00', 'card', 'paid'),
(66, 33000, '2026-01-01 20:38:00', 'bank_transfer', 'paid'),
(67, 26400, '2025-12-09 20:29:00', 'mobile_app', 'paid'),
(68, 99000, '2025-12-22 15:34:00', 'mobile_app', 'refunded'),
(69, 33000, '2025-12-14 19:37:00', 'card', 'refunded'),
(70, 33000, '2026-01-11 12:42:00', 'bank_transfer', 'paid'),
(71, 26400, '2025-12-20 10:51:00', 'mobile_app', 'paid'),
(72, 16500, '2025-12-05 20:07:00', 'mobile_app', 'paid'),
(73, 33000, '2025-12-16 21:40:00', 'card', 'paid'),
(74, 26400, '2025-12-29 20:13:00', 'card', 'paid'),
(75, 26400, '2026-01-18 11:08:00', 'bank_transfer', 'paid'),
(76, 2000, '2026-01-19 21:04:00', 'card', 'paid'),
(77, 4000, '2026-01-30 21:29:00', 'mobile_app', 'paid'),
(78, 4000, '2026-01-23 19:05:00', 'mobile_app', 'paid'),
(79, 12000, '2026-01-12 17:05:00', 'card', 'paid'),
(80, 3600, '2026-02-06 17:07:00', 'card', 'paid'),
(81, 4000, '2026-02-02 11:21:00', 'card', 'paid'),
(82, 4000, '2026-01-11 13:06:00', 'card', 'paid'),
(83, 1800, '2026-01-18 14:08:00', 'bank_transfer', 'paid'),
(84, 4000, '2026-01-05 16:19:00', 'mobile_app', 'paid'),
(85, 4000, '2026-01-06 20:12:00', 'card', 'paid'),
(86, 2000, '2026-01-21 18:35:00', 'card', 'paid'),
(87, 4000, '2026-02-09 15:35:00', 'card', 'paid'),
(88, 4000, '2025-12-24 11:04:00', 'cash', 'paid'),
(89, 2000, '2025-12-27 14:18:00', 'mobile_app', 'paid'),
(90, 2000, '2026-02-12 15:11:00', 'cash', 'paid'),
(91, 4000, '2025-12-28 11:46:00', 'card', 'paid'),
(92, 12000, '2026-02-09 17:30:00', 'card', 'paid'),
(93, 4000, '2026-01-12 12:35:00', 'cash', 'paid'),
(94, 4000, '2026-01-10 14:03:00', 'card', 'paid'),
(95, 2000, '2025-12-26 11:23:00', 'mobile_app', 'paid'),
(96, 4000, '2026-01-31 17:12:00', 'mobile_app', 'paid'),
(97, 4000, '2026-02-02 10:36:00', 'mobile_app', 'paid'),
(98, 4000, '2025-12-18 20:47:00', 'mobile_app', 'paid'),
(99, 4000, '2026-02-15 15:27:00', 'mobile_app', 'paid'),
(100, 4000, '2026-01-24 14:48:00', 'card', 'paid'),
(101, 3600, '2026-01-11 15:01:00', 'mobile_app', 'paid'),
(102, 4000, '2026-01-08 16:27:00', 'card', 'paid'),
(103, 4000, '2026-01-29 20:05:00', 'card', 'paid'),
(104, 4000, '2026-02-14 19:52:00', 'cash', 'paid'),
(105, 3600, '2026-02-07 21:59:00', 'cash', 'paid'),
(106, 12000, '2026-01-15 14:57:00', 'mobile_app', 'paid'),
(107, 12000, '2026-02-09 16:44:00', 'mobile_app', 'paid'),
(108, 4000, '2026-01-08 11:37:00', 'card', 'paid'),
(109, 8000, '2026-01-18 15:06:00', 'cash', 'paid'),
(110, 8000, '2026-02-13 14:33:00', 'mobile_app', 'refunded'),
(111, 5000, '2026-02-01 17:13:00', 'bank_transfer', 'paid'),
(112, 30000, '2026-02-20 17:40:00', 'card', 'paid'),
(113, 10000, '2026-01-06 12:12:00', 'card', 'paid'),
(114, 30000, '2026-02-22 22:22:00', 'card', 'refunded'),
(115, 9000, '2026-01-13 19:30:00', 'mobile_app', 'paid'),
(116, 10000, '2026-01-25 16:12:00', 'mobile_app', 'paid'),
(117, 10000, '2026-01-19 13:08:00', 'card', 'paid'),
(118, 8000, '2026-02-19 20:53:00', 'card', 'paid'),
(119, 8000, '2026-02-21 17:12:00', 'mobile_app', 'paid'),
(120, 8000, '2026-02-12 10:34:00', 'card', 'paid'),
(121, 8000, '2026-02-21 12:22:00', 'bank_transfer', 'paid'),
(122, 4000, '2026-01-12 16:47:00', 'mobile_app', 'paid'),
(123, 8000, '2026-01-09 22:16:00', 'bank_transfer', 'paid'),
(124, 8000, '2026-02-21 20:47:00', 'card', 'paid'),
(125, 8000, '2026-02-04 10:28:00', 'mobile_app', 'paid'),
(126, 8000, '2026-02-22 15:20:00', 'mobile_app', 'paid'),
(127, 24000, '2026-01-19 19:01:00', 'cash', 'paid'),
(128, 6000, '2026-02-24 16:47:00', 'mobile_app', 'refunded'),
(129, 16200, '2026-01-12 20:14:00', 'card', 'refunded'),
(130, 6000, '2026-02-16 16:33:00', 'mobile_app', 'refunded'),
(131, 18000, '2026-01-29 10:15:00', 'card', 'refunded'),
(132, 6000, '2026-01-31 12:01:00', 'card', 'refunded'),
(133, 6000, '2026-01-22 09:20:00', 'card', 'refunded'),
(134, 6000, '2026-03-03 16:42:00', 'card', 'refunded'),
(135, 6000, '2026-01-18 11:26:00', 'mobile_app', 'refunded'),
(136, 2700, '2026-03-04 18:09:00', 'mobile_app', 'refunded'),
(137, 6000, '2026-02-15 20:25:00', 'card', 'refunded'),
(138, 6000, '2026-02-19 10:20:00', 'card', 'refunded'),
(139, 6000, '2026-02-16 17:47:00', 'bank_transfer', 'refunded'),
(140, 6000, '2026-01-14 18:19:00', 'card', 'refunded'),
(141, 2700, '2026-01-11 20:00:00', 'mobile_app', 'refunded'),
(142, 6000, '2026-01-18 11:02:00', 'mobile_app', 'refunded'),
(143, 6000, '2026-01-23 21:04:00', 'card', 'refunded'),
(144, 18000, '2026-03-02 11:26:00', 'bank_transfer', 'refunded'),
(145, 3000, '2026-01-19 21:51:00', 'card', 'refunded'),
(146, 3000, '2026-01-27 13:45:00', 'card', 'refunded'),
(147, 3000, '2026-01-27 12:49:00', 'card', 'refunded'),
(148, 6000, '2026-01-27 16:24:00', 'card', 'refunded'),
(149, 6000, '2026-01-17 20:12:00', 'mobile_app', 'refunded'),
(150, 3000, '2026-01-19 17:40:00', 'bank_transfer', 'refunded'),
(151, 3000, '2026-02-22 10:05:00', 'card', 'refunded'),
(152, 3000, '2026-02-06 14:04:00', 'mobile_app', 'refunded'),
(153, 6000, '2026-02-24 20:49:00', 'card', 'refunded'),
(154, 3000, '2026-02-13 13:07:00', 'card', 'refunded'),
(155, 6500, '2026-02-24 19:23:00', 'cash', 'refunded'),
(156, 5850, '2026-01-19 09:34:00', 'mobile_app', 'paid'),
(157, 10400, '2026-03-07 10:44:00', 'card', 'paid'),
(158, 13000, '2026-01-19 16:58:00', 'mobile_app', 'paid'),
(159, 13000, '2026-01-27 09:37:00', 'card', 'paid'),
(160, 6500, '2026-03-02 14:07:00', 'cash', 'paid'),
(161, 10400, '2026-01-29 21:51:00', 'card', 'paid'),
(162, 11700, '2026-02-24 14:53:00', 'mobile_app', 'paid'),
(163, 10400, '2026-03-14 19:39:00', 'card', 'paid'),
(164, 11700, '2026-02-12 15:07:00', 'card', 'paid'),
(165, 13000, '2026-02-12 13:28:00', 'cash', 'paid'),
(166, 17000, '2026-03-01 09:31:00', 'bank_transfer', 'paid'),
(167, 17000, '2026-03-12 09:40:00', 'bank_transfer', 'paid'),
(168, 8500, '2026-03-26 12:00:00', 'card', 'paid'),
(169, 17000, '2026-03-27 20:17:00', 'mobile_app', 'paid'),
(170, 17000, '2026-02-10 18:01:00', 'card', 'paid'),
(171, 17000, '2026-02-04 12:20:00', 'card', 'refunded'),
(172, 15300, '2026-02-20 19:32:00', 'bank_transfer', 'paid'),
(173, 17000, '2026-03-20 22:05:00', 'mobile_app', 'paid'),
(174, 51000, '2026-02-14 12:26:00', 'mobile_app', 'paid'),
(175, 17000, '2026-02-28 13:22:00', 'bank_transfer', 'paid'),
(176, 17000, '2026-03-06 16:59:00', 'card', 'refunded'),
(177, 15300, '2026-02-26 20:27:00', 'mobile_app', 'paid'),
(178, 17000, '2026-02-10 11:33:00', 'cash', 'paid'),
(179, 17000, '2026-02-03 12:21:00', 'card', 'paid'),
(180, 8500, '2026-03-05 14:12:00', 'mobile_app', 'paid'),
(181, 17000, '2026-03-22 11:43:00', 'cash', 'paid'),
(182, 51000, '2026-03-11 17:52:00', 'mobile_app', 'paid'),
(183, 45900, '2026-03-16 16:49:00', 'card', 'paid'),
(184, 8500, '2026-03-15 10:50:00', 'bank_transfer', 'paid'),
(185, 8500, '2026-03-12 20:00:00', 'card', 'paid'),
(186, 51000, '2026-03-03 19:24:00', 'mobile_app', 'paid'),
(187, 63000, '2026-02-14 15:14:00', 'mobile_app', 'paid'),
(188, 21000, '2026-03-08 19:07:00', 'mobile_app', 'refunded'),
(189, 21000, '2026-03-26 10:01:00', 'card', 'paid'),
(190, 10500, '2026-04-03 11:15:00', 'card', 'paid'),
(191, 21000, '2026-03-22 10:01:00', 'card', 'paid'),
(192, 10500, '2026-03-02 20:44:00', 'mobile_app', 'paid'),
(193, 21000, '2026-03-03 18:24:00', 'mobile_app', 'paid'),
(194, 21000, '2026-03-31 12:58:00', 'cash', 'paid'),
(195, 63000, '2026-02-12 13:46:00', 'card', 'paid'),
(196, 10500, '2026-03-18 17:23:00', 'card', 'paid'),
(197, 21000, '2026-03-23 12:23:00', 'card', 'paid'),
(198, 10500, '2026-02-08 14:54:00', 'bank_transfer', 'paid'),
(199, 21000, '2026-02-08 13:00:00', 'card', 'paid'),
(200, 21000, '2026-02-08 17:08:00', 'card', 'paid'),
(201, 21000, '2026-03-24 10:20:00', 'card', 'paid'),
(202, 18900, '2026-03-10 09:46:00', 'mobile_app', 'refunded'),
(203, 21000, '2026-03-29 21:33:00', 'card', 'paid'),
(204, 21000, '2026-04-02 19:17:00', 'mobile_app', 'paid'),
(205, 21000, '2026-03-13 21:03:00', 'bank_transfer', 'paid'),
(206, 18900, '2026-02-07 19:30:00', 'cash', 'paid'),
(207, 20000, '2026-02-22 10:42:00', 'mobile_app', 'paid'),
(208, 20000, '2026-03-04 21:05:00', 'cash', 'paid'),
(209, 12500, '2026-03-10 15:17:00', 'mobile_app', 'paid'),
(210, 20000, '2026-04-09 19:24:00', 'bank_transfer', 'paid'),
(211, 22500, '2026-03-13 21:22:00', 'mobile_app', 'paid'),
(212, 18000, '2026-02-15 21:48:00', 'cash', 'paid'),
(213, 20000, '2026-02-25 15:16:00', 'mobile_app', 'refunded'),
(214, 75000, '2026-03-09 15:09:00', 'cash', 'paid'),
(215, 75000, '2026-04-05 14:18:00', 'cash', 'paid'),
(216, 25000, '2026-03-06 17:02:00', 'card', 'paid'),
(217, 12500, '2026-03-23 20:36:00', 'card', 'paid'),
(218, 11250, '2026-03-05 20:26:00', 'card', 'paid'),
(219, 12500, '2026-03-27 16:30:00', 'bank_transfer', 'paid'),
(220, 25000, '2026-02-23 21:10:00', 'mobile_app', 'paid'),
(221, 25000, '2026-03-10 18:39:00', 'card', 'paid'),
(222, 20000, '2026-03-19 16:15:00', 'cash', 'paid'),
(223, 12500, '2026-02-25 12:17:00', 'card', 'paid'),
(224, 25000, '2026-02-24 20:26:00', 'card', 'paid'),
(225, 20000, '2026-04-07 16:52:00', 'mobile_app', 'paid'),
(226, 25000, '2026-03-16 11:05:00', 'card', 'paid'),
(227, 25000, '2026-03-26 10:13:00', 'card', 'paid'),
(228, 31000, '2026-03-23 12:57:00', 'card', 'paid'),
(229, 15500, '2026-03-04 10:42:00', 'card', 'paid'),
(230, 31000, '2026-02-26 19:13:00', 'cash', 'paid'),
(231, 93000, '2026-03-05 11:54:00', 'card', 'refunded'),
(232, 31000, '2026-04-19 19:36:00', 'bank_transfer', 'paid'),
(233, 27900, '2026-03-11 15:39:00', 'mobile_app', 'paid'),
(234, 15500, '2026-03-31 16:03:00', 'card', 'paid'),
(235, 27900, '2026-02-24 09:21:00', 'bank_transfer', 'paid'),
(236, 31000, '2026-04-10 09:47:00', 'card', 'paid'),
(237, 31000, '2026-04-08 14:40:00', 'card', 'paid'),
(238, 93000, '2026-04-18 16:08:00', 'mobile_app', 'refunded'),
(239, 93000, '2026-03-07 14:05:00', 'card', 'refunded'),
(240, 31000, '2026-03-03 21:30:00', 'card', 'paid'),
(241, 31000, '2026-03-15 19:51:00', 'card', 'paid'),
(242, 31000, '2026-03-28 19:24:00', 'card', 'paid'),
(243, 31000, '2026-03-09 11:46:00', 'card', 'paid'),
(244, 31000, '2026-02-21 11:52:00', 'card', 'paid'),
(245, 31000, '2026-03-03 19:38:00', 'card', 'paid'),
(246, 3000, '2026-04-07 13:24:00', 'card', 'paid'),
(247, 18000, '2026-03-21 14:37:00', 'card', 'paid'),
(248, 6000, '2026-03-27 13:39:00', 'card', 'paid'),
(249, 6000, '2026-04-10 21:22:00', 'mobile_app', 'paid'),
(250, 6000, '2026-04-02 11:35:00', 'card', 'paid'),
(251, 3000, '2026-03-23 14:46:00', 'mobile_app', 'paid'),
(252, 6000, '2026-03-17 20:38:00', 'mobile_app', 'paid'),
(253, 3000, '2026-04-26 19:05:00', 'card', 'paid'),
(254, 3000, '2026-04-22 12:35:00', 'mobile_app', 'refunded'),
(255, 2700, '2026-03-06 20:43:00', 'mobile_app', 'paid'),
(256, 18000, '2026-04-22 16:30:00', 'card', 'paid'),
(257, 6000, '2026-03-15 21:38:00', 'card', 'refunded'),
(258, 6000, '2026-04-16 22:08:00', 'card', 'paid'),
(259, 6000, '2026-03-03 09:16:00', 'mobile_app', 'paid'),
(260, 6000, '2026-04-03 12:46:00', 'mobile_app', 'paid'),
(261, 6000, '2026-05-06 19:25:00', 'cash', 'paid'),
(262, 4800, '2026-05-06 21:29:00', 'mobile_app', 'paid'),
(263, 6000, '2026-03-17 17:50:00', 'mobile_app', 'paid'),
(264, 6000, '2026-04-23 16:56:00', 'card', 'paid'),
(265, 4800, '2026-04-22 14:46:00', 'mobile_app', 'paid'),
(266, 6000, '2026-03-26 19:02:00', 'card', 'paid'),
(267, 4320, '2026-04-05 20:43:00', 'bank_transfer', 'paid'),
(268, 3000, '2026-03-17 10:20:00', 'bank_transfer', 'paid'),
(269, 6000, '2026-05-06 13:36:00', 'card', 'paid'),
(270, 4800, '2026-03-18 10:34:00', 'bank_transfer', 'paid'),
(271, 6000, '2026-03-26 09:48:00', 'card', 'paid'),
(272, 4800, '2026-03-12 10:58:00', 'card', 'paid'),
(273, 6000, '2026-04-27 10:55:00', 'cash', 'paid'),
(274, 3000, '2026-04-11 10:46:00', 'mobile_app', 'paid'),
(275, 18000, '2026-04-23 16:16:00', 'card', 'paid'),
(276, 6000, '2026-04-18 11:45:00', 'card', 'paid'),
(277, 6000, '2026-04-09 09:30:00', 'bank_transfer', 'paid'),
(278, 4800, '2026-03-13 21:58:00', 'mobile_app', 'paid'),
(279, 4320, '2026-05-06 21:25:00', 'card', 'paid'),
(280, 4800, '2026-04-30 21:08:00', 'mobile_app', 'paid'),
(281, 6000, '2026-04-15 15:20:00', 'mobile_app', 'paid'),
(282, 4800, '2026-04-28 12:25:00', 'cash', 'paid'),
(283, 3000, '2026-05-01 21:23:00', 'mobile_app', 'paid'),
(284, 6000, '2026-05-02 20:58:00', 'card', 'paid'),
(285, 5400, '2026-03-19 17:29:00', 'mobile_app', 'paid'),
(286, 6000, '2026-04-11 20:32:00', 'mobile_app', 'paid'),
(287, 3000, '2026-05-05 21:13:00', 'bank_transfer', 'paid'),
(288, 6000, '2026-03-15 15:08:00', 'mobile_app', 'paid'),
(289, 18000, '2026-03-20 14:00:00', 'card', 'paid'),
(290, 6000, '2026-03-14 15:11:00', 'cash', 'paid'),
(291, 18000, '2026-03-31 14:07:00', 'card', 'refunded'),
(292, 8000, '2026-03-21 12:53:00', 'cash', 'paid'),
(293, 8000, '2026-04-24 14:04:00', 'mobile_app', 'refunded'),
(294, 7200, '2026-04-11 20:29:00', 'bank_transfer', 'paid'),
(295, 8000, '2026-05-05 16:12:00', 'mobile_app', 'paid'),
(296, 8000, '2026-05-09 11:11:00', 'card', 'paid'),
(297, 4000, '2026-04-25 13:07:00', 'card', 'paid'),
(298, 6000, '2026-05-21 21:07:00', 'card', 'paid'),
(299, 6000, '2026-05-19 21:08:00', 'mobile_app', 'paid'),
(300, 3000, '2026-04-13 16:26:00', 'mobile_app', 'paid'),
(301, 3000, '2026-05-10 19:44:00', 'bank_transfer', 'paid'),
(302, 3000, '2026-05-11 10:52:00', 'card', 'paid'),
(303, 6000, '2026-05-10 12:07:00', 'mobile_app', 'paid'),
(304, 6000, '2026-05-13 13:46:00', 'card', 'paid'),
(305, 6000, '2026-05-23 20:47:00', 'cash', 'paid'),
(306, 3000, '2026-04-12 12:32:00', 'bank_transfer', 'paid'),
(307, 18000, '2026-04-02 18:44:00', 'cash', 'paid'),
(308, 24000, '2026-04-27 16:35:00', 'card', 'refunded'),
(309, 6400, '2026-05-19 20:20:00', 'card', 'refunded'),
(310, 6400, '2026-04-09 13:32:00', 'bank_transfer', 'refunded'),
(311, 4000, '2026-04-26 18:03:00', 'card', 'refunded'),
(312, 8000, '2026-05-27 21:46:00', 'mobile_app', 'refunded'),
(313, 24000, '2026-05-31 20:27:00', 'bank_transfer', 'refunded'),
(314, 8000, '2026-05-25 18:01:00', 'card', 'refunded'),
(315, 6400, '2026-05-11 18:04:00', 'card', 'refunded'),
(316, 4000, '2026-04-11 14:12:00', 'mobile_app', 'refunded'),
(317, 8000, '2026-05-02 11:13:00', 'card', 'refunded'),
(318, 6400, '2026-05-12 15:13:00', 'card', 'refunded'),
(319, 4000, '2026-05-26 14:53:00', 'bank_transfer', 'refunded'),
(320, 6400, '2026-04-09 11:39:00', 'bank_transfer', 'refunded'),
(321, 8000, '2026-05-25 13:34:00', 'card', 'refunded'),
(322, 15000, '2026-05-02 18:44:00', 'card', 'paid'),
(323, 15000, '2026-05-22 20:34:00', 'card', 'paid'),
(324, 15000, '2026-05-22 11:14:00', 'card', 'paid'),
(325, 15000, '2026-04-10 14:42:00', 'cash', 'paid'),
(326, 15000, '2026-04-16 09:10:00', 'mobile_app', 'paid'),
(327, 7500, '2026-04-10 12:38:00', 'cash', 'paid'),
(328, 15000, '2026-05-16 09:42:00', 'card', 'paid'),
(329, 15000, '2026-05-12 14:52:00', 'card', 'paid'),
(330, 6750, '2026-05-25 11:18:00', 'card', 'paid'),
(331, 7500, '2026-06-06 15:12:00', 'mobile_app', 'paid'),
(332, 15000, '2026-05-04 19:37:00', 'card', 'paid'),
(333, 15000, '2026-05-11 19:16:00', 'mobile_app', 'paid'),
(334, 15000, '2026-05-31 11:28:00', 'mobile_app', 'paid'),
(335, 15000, '2026-05-04 21:55:00', 'mobile_app', 'paid'),
(336, 15000, '2026-05-02 13:43:00', 'bank_transfer', 'paid'),
(337, 7500, '2026-05-19 11:01:00', 'mobile_app', 'paid'),
(338, 45000, '2026-06-15 18:24:00', 'mobile_app', 'paid'),
(339, 13500, '2026-05-31 20:25:00', 'mobile_app', 'paid'),
(340, 7500, '2026-04-18 09:58:00', 'mobile_app', 'paid'),
(341, 15000, '2026-05-21 15:47:00', 'card', 'paid'),
(342, 15000, '2026-04-19 09:26:00', 'card', 'paid'),
(343, 15000, '2026-06-09 10:40:00', 'cash', 'paid'),
(344, 7500, '2026-05-27 11:54:00', 'cash', 'paid'),
(345, 15000, '2026-06-13 20:04:00', 'card', 'paid'),
(346, 15000, '2026-05-04 12:41:00', 'card', 'refunded'),
(347, 15000, '2026-05-21 21:25:00', 'mobile_app', 'paid'),
(348, 45000, '2026-06-08 18:20:00', 'card', 'paid'),
(349, 7500, '2026-06-03 16:51:00', 'mobile_app', 'paid'),
(350, 15000, '2026-05-17 22:25:00', 'bank_transfer', 'paid'),
(351, 15000, '2026-06-08 14:49:00', 'card', 'paid'),
(352, 40500, '2026-06-16 21:21:00', 'card', 'paid'),
(353, 15000, '2026-06-03 14:47:00', 'mobile_app', 'paid'),
(354, 15000, '2026-04-25 21:30:00', 'mobile_app', 'paid'),
(355, 15000, '2026-04-28 21:23:00', 'bank_transfer', 'paid'),
(356, 13500, '2026-04-20 17:14:00', 'card', 'paid'),
(357, 7500, '2026-06-07 13:17:00', 'card', 'paid'),
(358, 6750, '2026-05-18 09:42:00', 'card', 'paid'),
(359, 19000, '2026-05-14 12:41:00', 'mobile_app', 'paid'),
(360, 17100, '2026-06-23 12:16:00', 'mobile_app', 'paid'),
(361, 19000, '2026-05-19 14:51:00', 'mobile_app', 'paid'),
(362, 19000, '2026-06-03 18:33:00', 'card', 'paid'),
(363, 15200, '2026-06-13 19:26:00', 'mobile_app', 'paid'),
(364, 19000, '2026-06-10 18:26:00', 'mobile_app', 'paid'),
(365, 19000, '2026-04-27 10:51:00', 'bank_transfer', 'paid'),
(366, 19000, '2026-05-01 18:34:00', 'bank_transfer', 'paid'),
(367, 19000, '2026-04-29 20:26:00', 'cash', 'paid'),
(368, 19000, '2026-06-23 10:47:00', 'mobile_app', 'paid'),
(369, 19000, '2026-06-25 20:50:00', 'mobile_app', 'paid'),
(370, 57000, '2026-06-04 10:06:00', 'mobile_app', 'paid'),
(371, 9500, '2026-05-15 12:35:00', 'card', 'paid'),
(372, 15200, '2026-05-24 10:49:00', 'mobile_app', 'paid'),
(373, 19000, '2026-05-02 22:19:00', 'cash', 'paid'),
(374, 19000, '2026-05-08 20:44:00', 'card', 'paid'),
(375, 19000, '2026-06-18 14:12:00', 'mobile_app', 'paid'),
(376, 51300, '2026-06-08 13:59:00', 'card', 'paid'),
(377, 19000, '2026-06-16 18:28:00', 'card', 'paid'),
(378, 15200, '2026-05-29 13:26:00', 'mobile_app', 'paid'),
(379, 51300, '2026-05-04 16:58:00', 'card', 'paid'),
(380, 19000, '2026-06-11 21:43:00', 'mobile_app', 'paid'),
(381, 9500, '2026-05-29 21:59:00', 'bank_transfer', 'paid'),
(382, 9500, '2026-05-25 10:19:00', 'card', 'refunded'),
(383, 9500, '2026-05-21 14:43:00', 'card', 'paid'),
(384, 15200, '2026-06-21 13:39:00', 'mobile_app', 'paid'),
(385, 19000, '2026-05-03 09:09:00', 'card', 'refunded'),
(386, 27000, '2026-06-28 20:23:00', 'card', 'paid'),
(387, 24300, '2026-06-26 11:55:00', 'card', 'paid'),
(388, 27000, '2026-05-28 10:08:00', 'card', 'paid'),
(389, 12150, '2026-05-07 20:17:00', 'mobile_app', 'paid'),
(390, 27000, '2026-06-28 13:56:00', 'mobile_app', 'paid'),
(391, 27000, '2026-06-08 13:51:00', 'card', 'paid'),
(392, 27000, '2026-06-30 17:38:00', 'card', 'paid'),
(393, 81000, '2026-05-25 15:33:00', 'mobile_app', 'paid'),
(394, 27000, '2026-06-27 14:54:00', 'card', 'refunded'),
(395, 27000, '2026-05-06 16:35:00', 'card', 'paid'),
(396, 27000, '2026-06-30 12:10:00', 'card', 'paid'),
(397, 27000, '2026-05-17 18:01:00', 'bank_transfer', 'paid'),
(398, 27000, '2026-06-03 18:38:00', 'card', 'paid'),
(399, 24300, '2026-05-16 12:42:00', 'card', 'paid'),
(400, 27000, '2026-06-14 14:19:00', 'mobile_app', 'paid'),
(401, 27000, '2026-06-17 21:24:00', 'card', 'paid'),
(402, 16500, '2026-06-09 09:08:00', 'bank_transfer', 'paid'),
(403, 33000, '2026-06-17 14:38:00', 'bank_transfer', 'paid'),
(404, 29700, '2026-07-03 20:40:00', 'mobile_app', 'paid'),
(405, 33000, '2026-06-15 13:09:00', 'mobile_app', 'paid'),
(406, 33000, '2026-06-22 18:36:00', 'mobile_app', 'paid'),
(407, 29700, '2026-05-24 20:07:00', 'bank_transfer', 'refunded'),
(408, 16500, '2026-06-30 16:57:00', 'card', 'paid'),
(409, 33000, '2026-06-21 18:05:00', 'mobile_app', 'paid'),
(410, 33000, '2026-05-30 11:26:00', 'cash', 'paid'),
(411, 33000, '2026-06-08 21:23:00', 'mobile_app', 'paid'),
(412, 16500, '2026-07-09 13:56:00', 'mobile_app', 'paid'),
(413, 33000, '2026-07-08 14:47:00', 'card', 'paid'),
(414, 33000, '2026-06-12 21:08:00', 'mobile_app', 'paid'),
(415, 33000, '2026-06-18 21:33:00', 'card', 'paid'),
(416, 33000, '2026-07-06 21:56:00', 'card', 'paid'),
(417, 33000, '2026-06-24 13:21:00', 'card', 'paid'),
(418, 16500, '2026-06-12 15:18:00', 'cash', 'paid'),
(419, 99000, '2026-05-25 18:10:00', 'card', 'paid'),
(420, 33000, '2026-06-02 16:30:00', 'card', 'paid'),
(421, 4000, '2026-07-17 16:52:00', 'mobile_app', 'paid'),
(422, 2000, '2026-05-21 09:31:00', 'mobile_app', 'paid'),
(423, 4000, '2026-07-13 10:57:00', 'mobile_app', 'paid'),
(424, 4000, '2026-06-26 21:40:00', 'mobile_app', 'paid'),
(425, 3200, '2026-07-04 21:50:00', 'mobile_app', 'refunded'),
(426, 4000, '2026-07-18 15:21:00', 'card', 'paid'),
(427, 1800, '2026-06-13 13:40:00', 'mobile_app', 'paid'),
(428, 4000, '2026-07-01 12:32:00', 'mobile_app', 'paid'),
(429, 4000, '2026-05-21 20:02:00', 'card', 'paid'),
(430, 3600, '2026-05-22 10:15:00', 'bank_transfer', 'paid'),
(431, 4000, '2026-07-09 19:59:00', 'bank_transfer', 'refunded'),
(432, 12000, '2026-06-16 19:07:00', 'bank_transfer', 'paid'),
(433, 4000, '2026-06-17 16:07:00', 'card', 'paid'),
(434, 2880, '2026-07-16 09:38:00', 'card', 'paid'),
(435, 3200, '2026-06-07 11:29:00', 'bank_transfer', 'refunded'),
(436, 2000, '2026-05-31 18:58:00', 'card', 'paid'),
(437, 2880, '2026-07-19 14:30:00', 'card', 'paid'),
(438, 4000, '2026-06-06 12:10:00', 'mobile_app', 'paid'),
(439, 4000, '2026-06-04 12:46:00', 'mobile_app', 'paid'),
(440, 12000, '2026-07-06 21:34:00', 'mobile_app', 'paid'),
(441, 2880, '2026-05-29 21:15:00', 'cash', 'paid'),
(442, 4000, '2026-06-13 12:53:00', 'card', 'paid'),
(443, 3600, '2026-06-27 10:42:00', 'cash', 'paid'),
(444, 4000, '2026-06-02 15:26:00', 'card', 'refunded'),
(445, 4000, '2026-07-04 21:25:00', 'mobile_app', 'refunded'),
(446, 4000, '2026-05-31 10:52:00', 'bank_transfer', 'refunded'),
(447, 4000, '2026-06-17 20:53:00', 'mobile_app', 'refunded'),
(448, 12000, '2026-06-30 13:11:00', 'mobile_app', 'refunded'),
(449, 2000, '2026-06-04 21:51:00', 'card', 'refunded'),
(450, 2000, '2026-06-20 18:58:00', 'mobile_app', 'refunded'),
(451, 4000, '2026-07-15 16:56:00', 'card', 'refunded'),
(452, 12000, '2026-06-17 11:22:00', 'card', 'refunded'),
(453, 4000, '2026-06-18 13:23:00', 'bank_transfer', 'refunded'),
(454, 4000, '2026-06-28 15:22:00', 'cash', 'refunded'),
(455, 3600, '2026-07-07 09:22:00', 'mobile_app', 'refunded'),
(456, 4000, '2026-07-25 14:09:00', 'card', 'refunded'),
(457, 2000, '2026-07-18 18:38:00', 'card', 'refunded'),
(458, 4000, '2026-06-17 09:40:00', 'cash', 'refunded'),
(459, 12000, '2026-06-14 13:00:00', 'card', 'refunded'),
(460, 4000, '2026-07-26 19:25:00', 'bank_transfer', 'refunded'),
(461, 4000, '2026-06-27 14:07:00', 'cash', 'refunded'),
(462, 4000, '2026-07-05 11:36:00', 'cash', 'refunded'),
(463, 4000, '2026-05-30 10:13:00', 'bank_transfer', 'refunded'),
(464, 4000, '2026-07-03 11:17:00', 'cash', 'refunded'),
(465, 4000, '2026-06-12 09:39:00', 'card', 'refunded'),
(466, 2000, '2026-07-26 13:10:00', 'cash', 'refunded'),
(467, 30000, '2026-07-15 19:43:00', 'mobile_app', 'paid'),
(468, 5000, '2026-07-10 21:59:00', 'card', 'paid'),
(469, 10000, '2026-06-25 20:33:00', 'mobile_app', 'paid'),
(470, 10000, '2026-07-09 11:33:00', 'card', 'paid'),
(471, 30000, '2026-06-11 22:06:00', 'card', 'paid'),
(472, 10000, '2026-07-08 15:18:00', 'card', 'paid'),
(473, 10000, '2026-06-16 13:04:00', 'card', 'paid'),
(474, 5000, '2026-06-29 10:07:00', 'card', 'paid'),
(475, 10000, '2026-06-26 14:34:00', 'card', 'paid'),
(476, 10000, '2026-06-23 16:00:00', 'card', 'paid'),
(477, 5000, '2026-06-14 20:14:00', 'mobile_app', 'paid'),
(478, 27000, '2026-06-27 10:36:00', 'card', 'paid'),
(479, 10000, '2026-07-20 09:16:00', 'mobile_app', 'paid'),
(480, 10000, '2026-06-21 16:14:00', 'mobile_app', 'paid'),
(481, 5000, '2026-07-25 09:36:00', 'card', 'paid'),
(482, 5000, '2026-07-19 16:28:00', 'card', 'paid'),
(483, 10000, '2026-08-04 21:45:00', 'mobile_app', 'paid'),
(484, 10000, '2026-07-06 20:30:00', 'mobile_app', 'paid'),
(485, 30000, '2026-06-10 16:49:00', 'cash', 'paid'),
(486, 10000, '2026-07-28 14:04:00', 'mobile_app', 'paid'),
(487, 10000, '2026-07-30 13:33:00', 'cash', 'paid'),
(488, 9000, '2026-06-27 13:09:00', 'mobile_app', 'paid'),
(489, 24000, '2026-07-09 16:40:00', 'card', 'paid'),
(490, 8000, '2026-06-23 17:25:00', 'mobile_app', 'paid'),
(491, 8000, '2026-06-22 14:43:00', 'bank_transfer', 'paid'),
(492, 8000, '2026-06-28 15:21:00', 'card', 'paid'),
(493, 8000, '2026-06-26 19:44:00', 'card', 'paid'),
(494, 6400, '2026-07-20 20:00:00', 'mobile_app', 'paid'),
(495, 8000, '2026-07-07 19:39:00', 'cash', 'paid'),
(496, 5760, '2026-07-16 21:05:00', 'card', 'paid'),
(497, 8000, '2026-06-16 09:39:00', 'mobile_app', 'paid'),
(498, 7200, '2026-07-16 18:47:00', 'mobile_app', 'paid'),
(499, 6400, '2026-07-01 15:56:00', 'mobile_app', 'paid'),
(500, 8000, '2026-07-21 20:04:00', 'mobile_app', 'paid'),
(501, 8000, '2026-06-30 21:05:00', 'card', 'paid'),
(502, 24000, '2026-08-05 11:17:00', 'bank_transfer', 'paid'),
(503, 8000, '2026-06-20 19:52:00', 'mobile_app', 'paid'),
(504, 4000, '2026-06-14 17:31:00', 'mobile_app', 'paid'),
(505, 3000, '2026-07-15 20:11:00', 'bank_transfer', 'paid'),
(506, 3000, '2026-07-28 10:54:00', 'bank_transfer', 'paid'),
(507, 3000, '2026-07-25 14:47:00', 'card', 'paid'),
(508, 3000, '2026-07-31 13:13:00', 'bank_transfer', 'paid'),
(509, 6000, '2026-07-23 17:51:00', 'mobile_app', 'paid'),
(510, 18000, '2026-06-28 16:50:00', 'card', 'paid'),
(511, 5400, '2026-08-20 09:56:00', 'mobile_app', 'paid'),
(512, 6000, '2026-07-11 09:25:00', 'mobile_app', 'paid'),
(513, 3000, '2026-07-27 09:22:00', 'card', 'paid'),
(514, 16200, '2026-08-11 18:53:00', 'mobile_app', 'paid'),
(515, 6000, '2026-08-19 21:41:00', 'card', 'paid'),
(516, 6000, '2026-08-08 12:14:00', 'card', 'paid'),
(517, 6000, '2026-08-07 14:59:00', 'card', 'paid'),
(518, 6000, '2026-07-16 20:55:00', 'mobile_app', 'refunded'),
(519, 18000, '2026-07-26 12:31:00', 'mobile_app', 'paid'),
(520, 3000, '2026-07-14 10:59:00', 'mobile_app', 'paid'),
(521, 6000, '2026-08-19 10:34:00', 'card', 'paid'),
(522, 18000, '2026-08-10 10:41:00', 'card', 'refunded'),
(523, 6000, '2026-07-08 16:58:00', 'bank_transfer', 'paid'),
(524, 6000, '2026-07-22 12:12:00', 'card', 'paid'),
(525, 6000, '2026-08-16 16:07:00', 'card', 'paid'),
(526, 51300, '2026-07-23 20:59:00', 'card', 'paid'),
(527, 19000, '2026-08-15 15:38:00', 'card', 'paid'),
(528, 19000, '2026-07-31 16:44:00', 'cash', 'paid'),
(529, 19000, '2026-08-28 21:34:00', 'card', 'paid'),
(530, 9500, '2026-07-21 16:52:00', 'cash', 'paid'),
(531, 19000, '2026-08-06 14:23:00', 'card', 'paid'),
(532, 19000, '2026-08-21 12:29:00', 'card', 'paid'),
(533, 57000, '2026-07-03 19:45:00', 'mobile_app', 'paid'),
(534, 17100, '2026-08-09 12:57:00', 'mobile_app', 'paid'),
(535, 19000, '2026-07-14 20:41:00', 'mobile_app', 'paid'),
(536, 9500, '2026-08-24 13:11:00', 'cash', 'paid'),
(537, 17100, '2026-08-06 11:40:00', 'card', 'paid'),
(538, 19000, '2026-08-09 10:02:00', 'card', 'paid'),
(539, 57000, '2026-07-10 17:41:00', 'bank_transfer', 'paid'),
(540, 19000, '2026-08-02 16:51:00', 'card', 'paid'),
(541, 19000, '2026-08-15 20:47:00', 'mobile_app', 'paid'),
(542, 17100, '2026-07-03 12:08:00', 'mobile_app', 'paid'),
(543, 9500, '2026-07-24 19:17:00', 'card', 'paid'),
(544, 19000, '2026-08-21 13:03:00', 'mobile_app', 'refunded'),
(545, 57000, '2026-08-18 15:48:00', 'card', 'paid'),
(546, 19000, '2026-07-30 11:03:00', 'mobile_app', 'paid'),
(547, 19000, '2026-08-21 12:55:00', 'mobile_app', 'paid'),
(548, 57000, '2026-07-28 13:16:00', 'mobile_app', 'paid'),
(549, 19000, '2026-08-15 15:05:00', 'mobile_app', 'paid'),
(550, 9500, '2026-07-28 10:31:00', 'card', 'paid'),
(551, 57000, '2026-08-22 19:01:00', 'card', 'paid'),
(552, 9500, '2026-08-18 16:35:00', 'card', 'paid'),
(553, 19000, '2026-07-23 21:48:00', 'mobile_app', 'paid'),
(554, 17100, '2026-08-26 14:09:00', 'mobile_app', 'paid'),
(555, 19000, '2026-08-19 18:14:00', 'mobile_app', 'paid'),
(556, 19000, '2026-07-21 14:22:00', 'card', 'paid'),
(557, 21600, '2026-08-21 17:51:00', 'card', 'paid'),
(558, 24300, '2026-07-31 12:28:00', 'card', 'paid'),
(559, 27000, '2026-08-25 22:08:00', 'bank_transfer', 'paid'),
(560, 27000, '2026-08-28 14:23:00', 'card', 'paid'),
(561, 21600, '2026-07-21 14:04:00', 'mobile_app', 'paid'),
(562, 27000, '2026-08-11 17:55:00', 'mobile_app', 'paid'),
(563, 13500, '2026-09-01 11:45:00', 'cash', 'paid'),
(564, 21600, '2026-08-23 18:58:00', 'mobile_app', 'paid'),
(565, 27000, '2026-07-12 09:27:00', 'mobile_app', 'paid'),
(566, 27000, '2026-07-13 17:36:00', 'card', 'paid'),
(567, 27000, '2026-08-07 15:45:00', 'card', 'paid'),
(568, 27000, '2026-07-20 13:31:00', 'mobile_app', 'paid'),
(569, 27000, '2026-08-23 14:46:00', 'card', 'paid'),
(570, 27000, '2026-08-23 15:30:00', 'bank_transfer', 'paid'),
(571, 19440, '2026-08-25 13:14:00', 'mobile_app', 'paid'),
(572, 21600, '2026-07-08 17:48:00', 'card', 'paid'),
(573, 27000, '2026-08-08 19:06:00', 'card', 'paid'),
(574, 27000, '2026-08-03 13:01:00', 'card', 'paid'),
(575, 13500, '2026-08-06 11:45:00', 'mobile_app', 'paid'),
(576, 27000, '2026-07-26 20:03:00', 'card', 'refunded'),
(577, 24300, '2026-07-25 16:37:00', 'card', 'paid'),
(578, 27000, '2026-08-10 14:43:00', 'cash', 'paid'),
(579, 29700, '2026-08-09 16:05:00', 'mobile_app', 'paid'),
(580, 99000, '2026-07-18 18:57:00', 'cash', 'paid'),
(581, 16500, '2026-08-17 15:57:00', 'card', 'paid'),
(582, 33000, '2026-09-08 16:31:00', 'mobile_app', 'paid'),
(583, 33000, '2026-08-18 10:48:00', 'mobile_app', 'paid'),
(584, 16500, '2026-07-30 15:11:00', 'bank_transfer', 'paid'),
(585, 33000, '2026-08-29 17:53:00', 'card', 'paid'),
(586, 99000, '2026-08-04 21:23:00', 'card', 'paid'),
(587, 16500, '2026-07-23 18:22:00', 'mobile_app', 'paid'),
(588, 16500, '2026-07-29 13:42:00', 'card', 'paid'),
(589, 33000, '2026-09-04 20:41:00', 'card', 'paid'),
(590, 16500, '2026-07-27 10:44:00', 'card', 'refunded'),
(591, 99000, '2026-08-29 17:30:00', 'mobile_app', 'refunded'),
(592, 33000, '2026-08-11 17:31:00', 'card', 'paid'),
(593, 33000, '2026-09-11 20:11:00', 'mobile_app', 'refunded'),
(594, 33000, '2026-08-16 21:55:00', 'mobile_app', 'paid'),
(595, 33000, '2026-08-29 09:30:00', 'cash', 'paid'),
(596, 16500, '2026-08-26 12:28:00', 'mobile_app', 'paid'),
(597, 33000, '2026-08-06 12:27:00', 'card', 'paid'),
(598, 33000, '2026-08-04 13:35:00', 'bank_transfer', 'paid'),
(599, 33000, '2026-08-05 18:32:00', 'card', 'paid'),
(600, 15000, '2026-09-22 21:23:00', 'mobile_app', 'paid'),
(601, 15000, '2026-09-02 20:58:00', 'cash', 'paid'),
(602, 15000, '2026-08-29 20:59:00', 'bank_transfer', 'paid'),
(603, 15000, '2026-08-19 21:43:00', 'card', 'paid'),
(604, 15000, '2026-08-27 14:46:00', 'bank_transfer', 'paid'),
(605, 13500, '2026-09-06 14:24:00', 'card', 'paid'),
(606, 40500, '2026-08-12 20:58:00', 'card', 'paid'),
(607, 40500, '2026-09-08 17:04:00', 'card', 'paid'),
(608, 15000, '2026-09-04 11:08:00', 'bank_transfer', 'paid'),
(609, 45000, '2026-09-14 17:16:00', 'card', 'paid'),
(610, 13500, '2026-09-16 09:54:00', 'card', 'paid'),
(611, 15000, '2026-09-15 11:46:00', 'card', 'paid'),
(612, 15000, '2026-08-09 10:01:00', 'cash', 'paid'),
(613, 2500, '2026-08-08 11:10:00', 'card', 'refunded'),
(614, 5000, '2026-08-28 16:37:00', 'card', 'refunded'),
(615, 5000, '2026-09-06 12:37:00', 'card', 'refunded'),
(616, 15000, '2026-09-01 16:32:00', 'mobile_app', 'refunded'),
(617, 5000, '2026-09-25 17:49:00', 'card', 'refunded'),
(618, 5000, '2026-09-21 21:39:00', 'card', 'refunded'),
(619, 5000, '2026-08-19 19:12:00', 'mobile_app', 'refunded'),
(620, 5000, '2026-09-16 19:29:00', 'card', 'refunded'),
(621, 4000, '2026-08-10 14:20:00', 'mobile_app', 'refunded'),
(622, 4000, '2026-09-19 16:23:00', 'card', 'refunded'),
(623, 4000, '2026-09-05 20:57:00', 'cash', 'refunded'),
(624, 15000, '2026-08-07 20:14:00', 'card', 'refunded'),
(625, 4500, '2026-08-11 09:39:00', 'mobile_app', 'refunded'),
(626, 5000, '2026-08-27 15:25:00', 'card', 'refunded'),
(627, 5000, '2026-09-18 18:05:00', 'mobile_app', 'refunded'),
(628, 5000, '2026-08-09 09:37:00', 'card', 'refunded'),
(629, 5000, '2026-09-08 18:00:00', 'mobile_app', 'refunded'),
(630, 2500, '2026-09-14 21:24:00', 'card', 'paid'),
(631, 15000, '2026-09-24 19:06:00', 'card', 'paid'),
(632, 15000, '2026-08-12 18:11:00', 'card', 'paid'),
(633, 5000, '2026-09-19 12:18:00', 'cash', 'paid'),
(634, 15000, '2026-09-02 12:40:00', 'card', 'paid'),
(635, 5000, '2026-09-27 16:12:00', 'card', 'paid'),
(636, 5000, '2026-08-14 17:26:00', 'mobile_app', 'refunded'),
(637, 15000, '2026-08-18 11:47:00', 'card', 'paid'),
(638, 2500, '2026-09-10 12:18:00', 'cash', 'paid'),
(639, 5000, '2026-08-31 17:34:00', 'card', 'paid'),
(640, 15000, '2026-08-12 20:37:00', 'card', 'paid'),
(641, 5000, '2026-09-02 14:56:00', 'card', 'paid'),
(642, 5000, '2026-08-17 15:57:00', 'card', 'paid'),
(643, 5000, '2026-08-22 18:38:00', 'cash', 'paid'),
(644, 5000, '2026-09-26 11:35:00', 'bank_transfer', 'paid'),
(645, 15000, '2026-10-03 09:42:00', 'card', 'paid'),
(646, 5000, '2026-08-20 19:07:00', 'card', 'paid'),
(647, 15000, '2026-09-05 21:43:00', 'card', 'paid'),
(648, 15000, '2026-09-06 17:29:00', 'card', 'paid'),
(649, 2500, '2026-08-18 15:15:00', 'card', 'paid'),
(650, 5000, '2026-09-17 10:47:00', 'card', 'paid'),
(651, 2500, '2026-10-04 16:07:00', 'card', 'refunded'),
(652, 2500, '2026-09-06 11:08:00', 'mobile_app', 'paid'),
(653, 5000, '2026-09-13 16:36:00', 'mobile_app', 'paid'),
(654, 9000, '2026-09-06 15:07:00', 'mobile_app', 'paid'),
(655, 9000, '2026-09-28 20:58:00', 'card', 'paid'),
(656, 27000, '2026-09-17 21:25:00', 'mobile_app', 'paid'),
(657, 9000, '2026-09-20 14:47:00', 'mobile_app', 'paid'),
(658, 4500, '2026-08-18 20:50:00', 'card', 'paid'),
(659, 4500, '2026-08-18 21:00:00', 'card', 'paid'),
(660, 9000, '2026-10-04 18:03:00', 'card', 'paid'),
(661, 8100, '2026-10-03 21:58:00', 'card', 'paid'),
(662, 9000, '2026-09-27 10:50:00', 'card', 'paid'),
(663, 8100, '2026-10-15 10:44:00', 'card', 'paid'),
(664, 27000, '2026-10-04 14:07:00', 'card', 'paid'),
(665, 27000, '2026-09-05 17:19:00', 'mobile_app', 'paid'),
(666, 9000, '2026-09-08 11:21:00', 'card', 'paid'),
(667, 4500, '2026-09-26 11:48:00', 'mobile_app', 'paid'),
(668, 4050, '2026-09-18 20:45:00', 'mobile_app', 'paid'),
(669, 4500, '2026-10-05 10:34:00', 'bank_transfer', 'paid'),
(670, 9000, '2026-10-06 12:01:00', 'mobile_app', 'paid'),
(671, 8100, '2026-09-07 19:35:00', 'card', 'paid'),
(672, 9000, '2026-10-01 15:25:00', 'card', 'paid'),
(673, 9000, '2026-08-28 20:28:00', 'card', 'paid'),
(674, 27000, '2026-09-19 17:22:00', 'mobile_app', 'paid'),
(675, 27000, '2026-09-29 12:52:00', 'card', 'paid'),
(676, 9000, '2026-09-16 19:47:00', 'card', 'paid'),
(677, 4050, '2026-09-15 17:23:00', 'card', 'paid'),
(678, 12000, '2026-09-17 13:06:00', 'card', 'paid'),
(679, 12000, '2026-10-14 11:04:00', 'card', 'paid'),
(680, 9600, '2026-09-26 18:41:00', 'cash', 'paid'),
(681, 12000, '2026-10-14 14:49:00', 'cash', 'paid'),
(682, 9600, '2026-09-18 11:20:00', 'bank_transfer', 'paid'),
(683, 12000, '2026-09-05 13:24:00', 'card', 'paid'),
(684, 12000, '2026-09-03 19:14:00', 'mobile_app', 'paid'),
(685, 9600, '2026-09-14 17:42:00', 'mobile_app', 'paid'),
(686, 12000, '2026-10-01 17:38:00', 'card', 'paid'),
(687, 6000, '2026-09-22 22:12:00', 'card', 'paid'),
(688, 32400, '2026-09-08 21:07:00', 'card', 'paid'),
(689, 12000, '2026-10-13 12:25:00', 'card', 'paid'),
(690, 6000, '2026-09-28 21:36:00', 'card', 'refunded'),
(691, 9600, '2026-10-22 19:42:00', 'card', 'paid'),
(692, 12000, '2026-10-02 10:26:00', 'mobile_app', 'paid'),
(693, 12000, '2026-10-06 17:25:00', 'bank_transfer', 'paid'),
(694, 17100, '2026-10-29 10:22:00', 'mobile_app', 'paid'),
(695, 19000, '2026-11-03 16:10:00', 'card', 'paid'),
(696, 19000, '2026-10-08 17:12:00', 'card', 'paid'),
(697, 9500, '2026-11-09 11:12:00', 'cash', 'paid'),
(698, 57000, '2026-10-29 10:43:00', 'cash', 'pending'),
(699, 19000, '2026-11-27 18:40:00', 'mobile_app', 'paid'),
(700, 57000, '2026-12-03 14:58:00', 'cash', 'paid'),
(701, 19000, '2026-12-03 16:09:00', 'bank_transfer', 'pending'),
(702, 19000, '2026-10-30 09:23:00', 'cash', 'pending'),
(703, 17100, '2026-10-26 17:10:00', 'mobile_app', 'paid'),
(704, 19000, '2026-11-07 20:33:00', 'mobile_app', 'pending'),
(705, 19000, '2026-10-11 11:45:00', 'mobile_app', 'paid'),
(706, 19000, '2026-11-08 13:41:00', 'mobile_app', 'pending'),
(707, 17100, '2026-10-15 21:19:00', 'mobile_app', 'paid'),
(708, 57000, '2026-11-22 15:28:00', 'card', 'pending'),
(709, 27000, '2026-10-25 10:28:00', 'card', 'paid'),
(710, 13500, '2026-12-07 19:28:00', 'bank_transfer', 'paid'),
(711, 27000, '2026-11-05 17:41:00', 'card', 'pending'),
(712, 27000, '2026-11-17 11:22:00', 'mobile_app', 'paid'),
(713, 24300, '2026-10-30 21:36:00', 'mobile_app', 'paid'),
(714, 27000, '2026-10-23 09:35:00', 'cash', 'paid'),
(715, 27000, '2026-12-07 15:40:00', 'cash', 'paid'),
(716, 27000, '2026-12-08 16:49:00', 'card', 'pending'),
(717, 27000, '2026-10-29 17:11:00', 'card', 'paid'),
(718, 27000, '2026-11-20 19:14:00', 'card', 'pending'),
(719, 27000, '2026-10-29 13:49:00', 'bank_transfer', 'pending'),
(720, 27000, '2026-11-12 17:20:00', 'card', 'paid'),
(721, 27000, '2026-10-30 13:30:00', 'bank_transfer', 'paid'),
(722, 81000, '2026-12-21 14:44:00', 'card', 'paid'),
(723, 26400, '2026-12-30 16:24:00', 'mobile_app', 'paid'),
(724, 33000, '2026-11-14 11:41:00', 'cash', 'refunded'),
(725, 29700, '2027-01-04 09:28:00', 'cash', 'pending'),
(726, 16500, '2026-11-30 09:28:00', 'card', 'paid'),
(727, 33000, '2026-11-23 13:07:00', 'bank_transfer', 'paid'),
(728, 33000, '2026-11-25 16:48:00', 'bank_transfer', 'paid'),
(729, 16500, '2026-11-28 22:14:00', 'cash', 'paid'),
(730, 33000, '2026-12-15 17:39:00', 'card', 'paid'),
(731, 33000, '2026-11-13 21:18:00', 'cash', 'paid'),
(732, 33000, '2026-12-19 19:29:00', 'card', 'paid'),
(733, 26400, '2026-12-09 21:54:00', 'card', 'paid'),
(734, 99000, '2026-12-10 17:10:00', 'mobile_app', 'paid'),
(735, 26400, '2027-01-03 20:40:00', 'mobile_app', 'paid'),
(736, 29700, '2026-12-06 17:35:00', 'card', 'paid'),
(737, 33000, '2026-11-30 17:38:00', 'card', 'paid'),
(738, 29700, '2026-12-16 21:19:00', 'cash', 'pending'),
(739, 16500, '2026-11-29 13:11:00', 'card', 'pending'),
(740, 15000, '2027-01-06 10:23:00', 'cash', 'paid'),
(741, 15000, '2027-01-23 11:26:00', 'card', 'paid'),
(742, 7500, '2026-12-31 22:02:00', 'mobile_app', 'paid'),
(743, 15000, '2026-12-04 18:01:00', 'mobile_app', 'paid'),
(744, 7500, '2027-01-24 17:13:00', 'cash', 'paid'),
(745, 45000, '2026-12-01 16:20:00', 'card', 'pending'),
(746, 15000, '2026-12-28 21:01:00', 'cash', 'paid');

-- 11. sponsors — 25 демеуші компания (ойдан шығарылған)
INSERT INTO sponsors (company_name, industry, contact_person, phone, email, city) VALUES
('Қазақ Телеком Плюс', 'Телекоммуникация', 'Иманов Ақбота', '+7 777 555 3001', 'partner01@example.com', 'Алматы'),
('Steppe Bank', 'Қаржы', 'Мақсатов Әсем', '+7 777 555 3002', 'partner02@example.com', 'Астана'),
('Altyn Energy', 'Энергетика', 'Шәкенов Аида', '+7 777 555 3003', 'partner03@example.com', 'Шымкент'),
('Nomad Foods', 'Тамақ өнеркәсібі', 'Серікбаев Ақбота', '+7 777 555 3004', 'partner04@example.com', 'Астана'),
('QazSoft Solutions', 'IT', 'Бекенов Ақжол', '+7 777 555 3005', 'partner05@example.com', 'Шымкент'),
('Astana Motors Group', 'Автокөлік', 'Сәрсенбаев Балнұр', '+7 777 555 3006', 'partner06@example.com', 'Астана'),
('Jibek Textile', 'Тоқыма', 'Исаев Ислам', '+7 777 555 3007', 'partner07@example.com', 'Шымкент'),
('Kokshe Water', 'Сусындар', 'Дәулетов Әлібек', '+7 777 555 3008', 'partner08@example.com', 'Астана'),
('Tulpar Logistics', 'Логистика', 'Ахметов Ақжол', '+7 777 555 3009', 'partner09@example.com', 'Алматы'),
('Zhasyl Agro', 'Агроөнеркәсіп', 'Дүйсенов Асқар', '+7 777 555 3010', 'partner10@example.com', 'Астана'),
('Aspan Airlines', 'Авиация', 'Есенов Салтанат', '+7 777 555 3011', 'partner11@example.com', 'Шымкент'),
('Bilim Media', 'БАҚ', 'Мақсатов Айша', '+7 777 555 3012', 'partner12@example.com', 'Шымкент'),
('Samruk Build', 'Құрылыс', 'Әлиев Гүлназ', '+7 777 555 3013', 'partner13@example.com', 'Алматы'),
('Ulytau Mining', 'Тау-кен', 'Рысбеков Ислам', '+7 777 555 3014', 'partner14@example.com', 'Астана'),
('Medeu Pharma', 'Фармацевтика', 'Нұрланов Динара', '+7 777 555 3015', 'partner15@example.com', 'Астана'),
('Silk Road Hotels', 'Қонақүй', 'Балтабаев Рауан', '+7 777 555 3016', 'partner16@example.com', 'Шымкент'),
('Kazakh Coffee Co', 'Тамақ өнеркәсібі', 'Қалиев Салтанат', '+7 777 555 3017', 'partner17@example.com', 'Алматы'),
('Digital Nomads Lab', 'IT', 'Қайратов Жансая', '+7 777 555 3018', 'partner18@example.com', 'Шымкент'),
('Tengri Insurance', 'Сақтандыру', 'Садықов Айзере', '+7 777 555 3019', 'partner19@example.com', 'Астана'),
('Baiterek Realty', 'Жылжымайтын мүлік', 'Сапаров Санжар', '+7 777 555 3020', 'partner20@example.com', 'Шымкент'),
('Arman Sport', 'Спорт тауарлары', 'Кәрімов Ансар', '+7 777 555 3021', 'partner21@example.com', 'Астана'),
('Shanyrak Furniture', 'Жиһаз', 'Мұратов Нұрсұлтан', '+7 777 555 3022', 'partner22@example.com', 'Астана'),
('Qyzylorda Oil Service', 'Мұнай-газ', 'Сұлтанов Амир', '+7 777 555 3023', 'partner23@example.com', 'Алматы'),
('Altai Tourism', 'Туризм', 'Кенжебаев Ақбота', '+7 777 555 3024', 'partner24@example.com', 'Шымкент'),
('Mirage Cosmetics', 'Косметика', 'Ахметов Ислам', '+7 777 555 3025', 'partner25@example.com', 'Шымкент');

-- 12. event_sponsors — 72 демеушілік келісім (M:M)
INSERT INTO event_sponsors (event_id, sponsor_id, sponsorship_level, contribution_amount, agreement_date) VALUES
(1, 14, 'Platinum', 5500000, '2025-10-28'),
(2, 9, 'Silver', 1300000, '2025-11-04'),
(1, 24, 'Bronze', 550000, '2025-11-05'),
(4, 2, 'Silver', 1400000, '2025-11-10'),
(2, 23, 'Bronze', 500000, '2025-11-17'),
(2, 14, 'Platinum', 5500000, '2025-11-18'),
(5, 15, 'Bronze', 700000, '2025-11-26'),
(3, 10, 'Bronze', 500000, '2025-11-29'),
(1, 6, 'Silver', 1000000, '2025-12-19'),
(9, 10, 'Gold', 3500000, '2026-01-02'),
(9, 17, 'Gold', 3000000, '2026-01-19'),
(6, 9, 'Bronze', 650000, '2026-01-31'),
(12, 17, 'Gold', 3000000, '2026-02-01'),
(11, 13, 'Silver', 1000000, '2026-02-03'),
(13, 14, 'Gold', 2500000, '2026-02-06'),
(7, 4, 'Bronze', 600000, '2026-02-11'),
(11, 4, 'Gold', 3250000, '2026-02-12'),
(15, 17, 'Bronze', 650000, '2026-02-13'),
(13, 10, 'Platinum', 6500000, '2026-02-19'),
(14, 18, 'Bronze', 700000, '2026-02-19'),
(16, 13, 'Platinum', 5000000, '2026-02-20'),
(11, 1, 'Gold', 3250000, '2026-02-22'),
(14, 12, 'Bronze', 600000, '2026-02-27'),
(10, 4, 'Bronze', 650000, '2026-03-01'),
(11, 3, 'Silver', 1100000, '2026-03-04'),
(17, 9, 'Bronze', 550000, '2026-03-15'),
(14, 24, 'Gold', 3500000, '2026-03-17'),
(13, 13, 'Platinum', 5500000, '2026-03-21'),
(19, 16, 'Silver', 1000000, '2026-03-24'),
(17, 2, 'Gold', 3500000, '2026-03-30'),
(14, 8, 'Bronze', 550000, '2026-03-31'),
(14, 7, 'Bronze', 500000, '2026-04-07'),
(16, 14, 'Silver', 1000000, '2026-04-22'),
(21, 4, 'Platinum', 7000000, '2026-04-23'),
(24, 19, 'Bronze', 600000, '2026-05-11'),
(21, 18, 'Gold', 2500000, '2026-05-21'),
(21, 7, 'Silver', 1100000, '2026-05-22'),
(26, 20, 'Bronze', 500000, '2026-05-23'),
(23, 1, 'Gold', 2750000, '2026-05-28'),
(30, 8, 'Silver', 1100000, '2026-06-08'),
(23, 10, 'Silver', 1200000, '2026-06-19'),
(27, 14, 'Silver', 1100000, '2026-06-19'),
(24, 17, 'Silver', 1000000, '2026-06-21'),
(27, 15, 'Bronze', 650000, '2026-06-21'),
(31, 14, 'Bronze', 700000, '2026-06-28'),
(32, 7, 'Bronze', 650000, '2026-07-07'),
(27, 10, 'Platinum', 6500000, '2026-07-08'),
(29, 14, 'Silver', 1200000, '2026-07-11'),
(30, 14, 'Bronze', 550000, '2026-07-12'),
(31, 22, 'Bronze', 550000, '2026-07-17'),
(35, 6, 'Bronze', 600000, '2026-07-27'),
(36, 17, 'Silver', 1000000, '2026-07-27'),
(28, 12, 'Silver', 1200000, '2026-07-29'),
(36, 7, 'Bronze', 700000, '2026-07-31'),
(36, 9, 'Platinum', 5500000, '2026-08-01'),
(34, 7, 'Gold', 3500000, '2026-08-07'),
(35, 24, 'Gold', 2500000, '2026-08-10'),
(32, 2, 'Gold', 3000000, '2026-08-12'),
(31, 7, 'Bronze', 700000, '2026-08-18'),
(36, 15, 'Bronze', 700000, '2026-08-21'),
(31, 24, 'Platinum', 5000000, '2026-08-26'),
(35, 17, 'Silver', 1300000, '2026-09-18'),
(37, 4, 'Bronze', 700000, '2026-09-27'),
(38, 13, 'Silver', 1200000, '2026-10-14'),
(38, 9, 'Silver', 1300000, '2026-10-22'),
(38, 17, 'Gold', 2500000, '2026-11-19'),
(39, 22, 'Silver', 1100000, '2026-11-26'),
(40, 6, 'Bronze', 500000, '2026-11-29'),
(39, 23, 'Bronze', 600000, '2026-12-01'),
(40, 12, 'Silver', 1400000, '2026-12-01'),
(40, 25, 'Silver', 1100000, '2026-12-25'),
(40, 14, 'Silver', 1000000, '2026-12-28');

-- 13. event_expenses — 186 шығыс жазбасы (шығыстарды бақылау)
INSERT INTO event_expenses (event_id, expense_category, amount, expense_date, vendor, description) VALUES
(1, 'venue', 160000, '2026-01-03', 'Қарағанды Арена Холл', 'Зал жалдау'),
(1, 'staff', 400000, '2026-01-06', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(1, 'other', 500000, '2026-01-04', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(1, 'marketing', 1500000, '2025-12-19', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(1, 'equipment', 500000, '2026-01-01', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(1, 'security', 300000, '2025-12-18', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(2, 'venue', 50000, '2026-01-11', 'Тянь-Шань Loft', 'Зал жалдау'),
(2, 'equipment', 250000, '2026-01-08', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(2, 'security', 800000, '2026-01-11', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(2, 'staff', 200000, '2026-01-13', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(2, 'other', 550000, '2026-01-20', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(2, 'marketing', 150000, '2025-12-29', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(3, 'venue', 110000, '2026-01-10', 'Сарыарқа Форум', 'Зал жалдау'),
(3, 'security', 1800000, '2026-01-16', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(3, 'equipment', 800000, '2026-01-07', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(3, 'marketing', 900000, '2026-01-07', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(3, 'catering', 500000, '2026-01-24', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(3, 'other', 1300000, '2026-01-09', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(4, 'venue', 150000, '2026-01-18', 'Жетісу Экспо', 'Зал жалдау'),
(4, 'catering', 550000, '2026-02-01', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(4, 'security', 400000, '2026-01-31', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(4, 'other', 150000, '2026-01-31', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(4, 'staff', 450000, '2026-01-28', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(4, 'marketing', 300000, '2026-01-16', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(5, 'venue', 400000, '2026-02-09', 'Есіл Event Center', 'Зал жалдау'),
(5, 'catering', 500000, '2026-01-21', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(5, 'marketing', 400000, '2026-02-04', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(5, 'other', 300000, '2026-01-26', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(5, 'equipment', 1000000, '2026-01-27', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(6, 'venue', 90000, '2026-02-22', 'Шымкент Сити Холл', 'Зал жалдау'),
(6, 'catering', 750000, '2026-02-18', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(6, 'security', 100000, '2026-02-03', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(6, 'marketing', 150000, '2026-02-22', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(6, 'staff', 400000, '2026-02-23', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(7, 'venue', 240000, '2026-02-24', 'Медеу Арт-Орталығы', 'Зал жалдау'),
(7, 'security', 800000, '2026-02-14', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(7, 'equipment', 100000, '2026-02-27', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(7, 'marketing', 400000, '2026-02-09', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(7, 'staff', 750000, '2026-02-13', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(7, 'other', 750000, '2026-02-08', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(8, 'venue', 150000, '2026-02-21', 'Жетісу Экспо', 'Зал жалдау'),
(8, 'equipment', 233333, '2026-02-10', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(9, 'venue', 360000, '2026-02-28', 'Алатау Конгресс-холл', 'Зал жалдау'),
(9, 'staff', 900000, '2026-02-19', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(9, 'equipment', 700000, '2026-03-13', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(9, 'security', 800000, '2026-03-09', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(9, 'marketing', 850000, '2026-02-20', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(10, 'venue', 50000, '2026-03-04', 'Тянь-Шань Loft', 'Зал жалдау'),
(10, 'security', 600000, '2026-03-24', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(10, 'equipment', 650000, '2026-03-23', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(10, 'catering', 650000, '2026-03-12', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(10, 'staff', 750000, '2026-02-27', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(11, 'venue', 180000, '2026-03-14', 'Шымкент Сити Холл', 'Зал жалдау'),
(11, 'equipment', 1400000, '2026-03-15', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(11, 'marketing', 1300000, '2026-03-14', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(11, 'catering', 1000000, '2026-03-27', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(12, 'venue', 140000, '2026-03-18', 'Байтерек Холл', 'Зал жалдау'),
(12, 'security', 800000, '2026-04-07', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(12, 'staff', 850000, '2026-04-13', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(12, 'marketing', 200000, '2026-03-19', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(13, 'venue', 400000, '2026-04-08', 'Есіл Event Center', 'Зал жалдау'),
(13, 'security', 700000, '2026-04-01', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(13, 'equipment', 800000, '2026-04-11', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(13, 'staff', 1800000, '2026-04-15', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(14, 'venue', 150000, '2026-04-11', 'Жетісу Экспо', 'Зал жалдау'),
(14, 'equipment', 200000, '2026-04-25', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(14, 'security', 550000, '2026-04-06', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(14, 'staff', 500000, '2026-04-07', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(14, 'marketing', 650000, '2026-04-14', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(14, 'other', 200000, '2026-04-20', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(15, 'venue', 400000, '2026-04-08', 'Есіл Event Center', 'Зал жалдау'),
(15, 'other', 600000, '2026-04-12', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(15, 'security', 1000000, '2026-05-07', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(15, 'equipment', 300000, '2026-04-20', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(15, 'marketing', 500000, '2026-04-26', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(16, 'venue', 140000, '2026-04-16', 'Байтерек Холл', 'Зал жалдау'),
(16, 'marketing', 350000, '2026-05-03', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(16, 'equipment', 850000, '2026-04-25', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(16, 'security', 800000, '2026-04-30', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(17, 'venue', 80000, '2026-05-23', 'Нұрлы Жол Коворкинг', 'Зал жалдау'),
(17, 'security', 300000, '2026-05-23', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(17, 'other', 450000, '2026-05-01', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(17, 'staff', 350000, '2026-05-03', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(17, 'equipment', 450000, '2026-04-27', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(18, 'venue', 150000, '2026-05-29', 'Жетісу Экспо', 'Зал жалдау'),
(18, 'catering', 200000, '2026-05-05', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(19, 'venue', 160000, '2026-05-28', 'Қарағанды Арена Холл', 'Зал жалдау'),
(19, 'equipment', 500000, '2026-06-01', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(19, 'catering', 300000, '2026-05-24', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(19, 'staff', 100000, '2026-06-05', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(20, 'venue', 80000, '2026-06-01', 'Қарағанды Арена Холл', 'Зал жалдау'),
(20, 'equipment', 150000, '2026-05-22', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(20, 'catering', 850000, '2026-05-20', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(20, 'staff', 650000, '2026-06-09', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(20, 'marketing', 650000, '2026-06-01', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(20, 'other', 200000, '2026-05-19', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(21, 'venue', 280000, '2026-06-05', 'Байтерек Холл', 'Зал жалдау'),
(21, 'catering', 900000, '2026-06-01', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(21, 'other', 300000, '2026-06-13', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(21, 'staff', 1800000, '2026-06-25', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(21, 'equipment', 1600000, '2026-06-24', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(21, 'security', 1400000, '2026-06-18', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(22, 'venue', 300000, '2026-06-20', 'Жетісу Экспо', 'Зал жалдау'),
(22, 'other', 550000, '2026-06-10', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(22, 'marketing', 300000, '2026-07-02', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(22, 'equipment', 500000, '2026-06-06', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(22, 'security', 350000, '2026-06-07', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(22, 'catering', 450000, '2026-06-27', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(23, 'venue', 120000, '2026-07-01', 'Медеу Арт-Орталығы', 'Зал жалдау'),
(23, 'equipment', 400000, '2026-06-21', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(23, 'security', 400000, '2026-06-26', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(23, 'catering', 900000, '2026-06-22', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(23, 'marketing', 1400000, '2026-06-15', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(23, 'staff', 1500000, '2026-06-20', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(24, 'venue', 150000, '2026-07-11', 'Жетісу Экспо', 'Зал жалдау'),
(24, 'security', 300000, '2026-06-26', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(24, 'marketing', 650000, '2026-07-05', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(24, 'catering', 300000, '2026-07-12', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(25, 'venue', 400000, '2026-07-13', 'Есіл Event Center', 'Зал жалдау'),
(25, 'catering', 100000, '2026-07-14', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(26, 'venue', 150000, '2026-07-26', 'Жетісу Экспо', 'Зал жалдау'),
(26, 'marketing', 300000, '2026-07-14', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(26, 'staff', 450000, '2026-07-23', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(26, 'catering', 600000, '2026-07-22', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(26, 'equipment', 250000, '2026-07-12', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(26, 'security', 700000, '2026-08-04', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(27, 'venue', 220000, '2026-07-20', 'Сарыарқа Форум', 'Зал жалдау'),
(27, 'equipment', 900000, '2026-07-27', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(27, 'other', 150000, '2026-07-31', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(27, 'staff', 250000, '2026-08-05', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(27, 'catering', 750000, '2026-08-07', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(27, 'marketing', 150000, '2026-08-03', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(28, 'venue', 150000, '2026-08-14', 'Жетісу Экспо', 'Зал жалдау'),
(28, 'staff', 650000, '2026-08-10', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(28, 'security', 200000, '2026-08-07', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(28, 'catering', 400000, '2026-07-29', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(29, 'venue', 180000, '2026-08-16', 'Шымкент Сити Холл', 'Зал жалдау'),
(29, 'staff', 400000, '2026-08-13', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(29, 'catering', 1200000, '2026-08-19', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(29, 'marketing', 500000, '2026-08-23', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(29, 'security', 1000000, '2026-08-17', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(29, 'equipment', 1200000, '2026-08-07', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(30, 'venue', 300000, '2026-08-15', 'Жетісу Экспо', 'Зал жалдау'),
(30, 'staff', 450000, '2026-08-28', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(30, 'catering', 450000, '2026-08-16', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(30, 'security', 600000, '2026-09-02', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(30, 'equipment', 200000, '2026-08-25', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(31, 'venue', 120000, '2026-08-23', 'Медеу Арт-Орталығы', 'Зал жалдау'),
(31, 'other', 300000, '2026-08-17', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(31, 'catering', 1300000, '2026-09-13', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(31, 'equipment', 1300000, '2026-09-03', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(31, 'security', 1000000, '2026-08-28', '«Қорған» күзет агенттігі', 'Күзет қызметі'),
(31, 'staff', 900000, '2026-09-05', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(32, 'venue', 80000, '2026-09-12', 'Қарағанды Арена Холл', 'Зал жалдау'),
(32, 'equipment', 650000, '2026-09-02', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(32, 'other', 250000, '2026-09-03', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(32, 'catering', 550000, '2026-08-27', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(32, 'staff', 300000, '2026-09-05', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(32, 'marketing', 800000, '2026-09-15', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(33, 'venue', 400000, '2026-09-24', 'Есіл Event Center', 'Зал жалдау'),
(33, 'marketing', 150000, '2026-09-20', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(34, 'venue', 150000, '2026-09-11', 'Жетісу Экспо', 'Зал жалдау'),
(34, 'catering', 600000, '2026-10-08', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(34, 'marketing', 1300000, '2026-09-15', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(34, 'equipment', 1300000, '2026-09-09', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(35, 'venue', 400000, '2026-09-25', 'Есіл Event Center', 'Зал жалдау'),
(35, 'other', 100000, '2026-09-19', '«Print House» ЖК', 'Басып шығару және кеңсе'),
(35, 'staff', 250000, '2026-10-04', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(35, 'equipment', 650000, '2026-10-09', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(35, 'catering', 900000, '2026-09-23', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(36, 'venue', 360000, '2026-10-15', 'Алатау Конгресс-холл', 'Зал жалдау'),
(36, 'staff', 850000, '2026-10-11', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(36, 'catering', 800000, '2026-09-28', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(36, 'marketing', 400000, '2026-10-05', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(37, 'venue', 160000, '2026-12-03', 'Қарағанды Арена Холл', 'Зал жалдау'),
(37, 'staff', 1300000, '2026-11-23', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(37, 'equipment', 1400000, '2026-11-30', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(38, 'venue', 300000, '2026-12-19', 'Жетісу Экспо', 'Зал жалдау'),
(38, 'equipment', 400000, '2026-12-02', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(38, 'marketing', 150000, '2026-12-19', '«Promo Steppe» агенттігі', 'Жарнама және SMM'),
(39, 'venue', 120000, '2026-12-30', 'Медеу Арт-Орталығы', 'Зал жалдау'),
(39, 'catering', 700000, '2026-12-15', '«Дастархан Кейтеринг» ЖШС', 'Кофе-брейк және тамақ'),
(39, 'equipment', 700000, '2027-01-07', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы'),
(40, 'venue', 140000, '2027-01-03', 'Байтерек Холл', 'Зал жалдау'),
(40, 'staff', 550000, '2027-01-07', '«Hands Up» персонал агенттігі', 'Уақытша персонал'),
(40, 'equipment', 400000, '2026-12-26', '«Sound Pro KZ» ЖШС', 'Дыбыс және жарық жабдығы');

-- 14. event_staff — 155 жұмыс бекітуі (M:M)
INSERT INTO event_staff (event_id, employee_id, staff_role, hours_worked) VALUES
(1, 2, 'host', 6.0),
(1, 19, 'registration', 7.0),
(1, 29, 'security', 7.0),
(2, 2, 'coordinator', 12.0),
(2, 3, 'coordinator', 10.0),
(2, 9, 'coordinator', 10.0),
(2, 14, 'coordinator', 11.0),
(2, 18, 'registration', 10.0),
(3, 4, 'coordinator', 12.0),
(3, 5, 'coordinator', 10.0),
(3, 28, 'security', 12.0),
(4, 2, 'coordinator', 10.0),
(4, 4, 'coordinator', 11.0),
(4, 5, 'coordinator', 12.0),
(4, 21, 'technician', 10.0),
(5, 6, 'host', 12.0),
(5, 7, 'coordinator', 11.0),
(5, 15, 'coordinator', 12.0),
(5, 27, 'registration', 12.0),
(6, 7, 'coordinator', 6.0),
(6, 19, 'registration', 5.0),
(6, 22, 'technician', 6.0),
(6, 27, 'registration', 7.0),
(7, 8, 'coordinator', 24),
(7, 15, 'coordinator', 24),
(7, 24, 'technician', 24),
(7, 25, 'technician', 24),
(8, 1, 'coordinator', 0),
(8, 10, 'coordinator', 0),
(8, 13, 'coordinator', 0),
(8, 18, 'registration', 0),
(9, 2, 'coordinator', 6.0),
(9, 7, 'coordinator', 5.0),
(9, 18, 'registration', 7.0),
(9, 29, 'security', 6.0),
(10, 2, 'coordinator', 7.0),
(10, 3, 'coordinator', 7.0),
(10, 19, 'registration', 5.0),
(11, 4, 'host', 7.0),
(11, 9, 'coordinator', 6.0),
(11, 12, 'coordinator', 7.0),
(11, 13, 'coordinator', 5.0),
(11, 23, 'technician', 5.0),
(12, 5, 'coordinator', 11.0),
(12, 8, 'coordinator', 12.0),
(12, 15, 'coordinator', 10.0),
(12, 22, 'technician', 11.0),
(12, 29, 'security', 10.0),
(13, 6, 'coordinator', 12.0),
(13, 13, 'coordinator', 10.0),
(13, 16, 'coordinator', 11.0),
(13, 20, 'registration', 11.0),
(13, 26, 'registration', 12.0),
(14, 7, 'coordinator', 10.0),
(14, 15, 'coordinator', 11.0),
(14, 18, 'registration', 12.0),
(15, 8, 'host', 11.0),
(15, 18, 'registration', 13.0),
(15, 25, 'technician', 13.0),
(15, 27, 'registration', 11.0),
(16, 1, 'coordinator', 7.0),
(16, 12, 'coordinator', 6.0),
(16, 24, 'technician', 6.0),
(16, 28, 'security', 6.0),
(17, 1, 'coordinator', 24),
(17, 2, 'coordinator', 24),
(17, 21, 'technician', 24),
(17, 25, 'technician', 24),
(18, 1, 'coordinator', 0),
(18, 3, 'coordinator', 0),
(18, 13, 'coordinator', 0),
(18, 21, 'technician', 0),
(19, 3, 'coordinator', 5.0),
(19, 4, 'coordinator', 5.0),
(19, 7, 'coordinator', 5.0),
(20, 1, 'coordinator', 5.0),
(20, 5, 'coordinator', 5.0),
(20, 17, 'registration', 5.0),
(20, 22, 'technician', 5.0),
(20, 29, 'security', 5.0),
(21, 6, 'host', 6.0),
(21, 22, 'technician', 5.0),
(21, 29, 'security', 5.0),
(22, 7, 'coordinator', 12.0),
(22, 15, 'coordinator', 12.0),
(22, 19, 'registration', 11.0),
(22, 28, 'security', 10.0),
(23, 7, 'coordinator', 10.0),
(23, 8, 'coordinator', 11.0),
(23, 29, 'security', 10.0),
(24, 1, 'coordinator', 12.0),
(24, 2, 'coordinator', 11.0),
(24, 11, 'coordinator', 12.0),
(24, 13, 'coordinator', 12.0),
(24, 29, 'security', 10.0),
(25, 2, 'host', 0),
(25, 3, 'coordinator', 0),
(25, 14, 'coordinator', 0),
(25, 29, 'security', 0),
(26, 3, 'coordinator', 5.0),
(26, 6, 'coordinator', 6.0),
(26, 7, 'coordinator', 5.0),
(26, 15, 'coordinator', 6.0),
(27, 4, 'coordinator', 24),
(27, 8, 'coordinator', 24),
(27, 10, 'coordinator', 24),
(27, 19, 'registration', 24),
(28, 5, 'coordinator', 5.0),
(28, 11, 'coordinator', 7.0),
(28, 16, 'coordinator', 5.0),
(28, 28, 'security', 7.0),
(29, 6, 'host', 5.0),
(29, 8, 'coordinator', 6.0),
(29, 13, 'coordinator', 5.0),
(29, 14, 'coordinator', 7.0),
(30, 7, 'coordinator', 12.0),
(30, 11, 'coordinator', 12.0),
(30, 14, 'coordinator', 11.0),
(30, 18, 'registration', 11.0),
(31, 5, 'coordinator', 10.0),
(31, 6, 'coordinator', 12.0),
(31, 8, 'coordinator', 10.0),
(31, 12, 'coordinator', 12.0),
(31, 16, 'coordinator', 11.0),
(32, 1, 'coordinator', 5.0),
(32, 15, 'coordinator', 7.0),
(32, 19, 'registration', 6.0),
(33, 2, 'coordinator', 0),
(33, 23, 'technician', 0),
(33, 24, 'technician', 0),
(34, 3, 'host', 13.0),
(34, 19, 'registration', 12.0),
(34, 28, 'security', 11.0),
(35, 2, 'coordinator', 6.0),
(35, 4, 'coordinator', 6.0),
(35, 7, 'coordinator', 7.0),
(35, 13, 'coordinator', 5.0),
(35, 16, 'coordinator', 7.0),
(36, 5, 'coordinator', 6.0),
(36, 8, 'coordinator', 7.0),
(36, 21, 'technician', 5.0),
(37, 2, 'coordinator', 0),
(37, 6, 'host', 0),
(37, 8, 'coordinator', 0),
(38, 7, 'coordinator', 0),
(38, 13, 'coordinator', 0),
(38, 18, 'registration', 0),
(38, 20, 'registration', 0),
(39, 8, 'coordinator', 0),
(39, 17, 'registration', 0),
(39, 20, 'registration', 0),
(39, 29, 'security', 0),
(40, 1, 'coordinator', 0),
(40, 22, 'technician', 0),
(40, 27, 'registration', 0);

-- 15. feedback — 282 пікір (тек қатысқандардан)
INSERT INTO feedback (registration_id, rating, comment, submitted_at) VALUES
(3, 4, 'Жақсы, бәрі ұнады', '2026-01-15 19:00:00'),
(4, 4, 'Жақсы, бәрі ұнады', '2026-01-16 04:00:00'),
(5, 3, 'Орташа, кейбір кемшіліктер бар', '2026-01-15 17:00:00'),
(7, 3, 'Орташа, кейбір кемшіліктер бар', '2026-01-18 05:00:00'),
(11, 4, 'Жақсы, бәрі ұнады', '2026-01-15 21:00:00'),
(12, 5, 'Керемет ұйымдастырылды!', '2026-01-16 09:00:00'),
(14, 5, 'Керемет ұйымдастырылды!', '2026-01-18 13:00:00'),
(18, 5, 'Керемет ұйымдастырылды!', '2026-01-18 02:00:00'),
(19, 4, 'Жақсы, бәрі ұнады', '2026-01-16 06:00:00'),
(20, 4, 'Жақсы, бәрі ұнады', '2026-01-17 00:00:00'),
(21, 5, 'Керемет ұйымдастырылды!', '2026-01-16 01:00:00'),
(23, 5, 'Керемет ұйымдастырылды!', '2026-01-15 21:00:00'),
(27, 4, 'Жақсы, бәрі ұнады', '2026-01-15 18:00:00'),
(30, 5, 'Керемет ұйымдастырылды!', '2026-01-25 13:00:00'),
(31, 3, 'Орташа, кейбір кемшіліктер бар', '2026-01-25 02:00:00'),
(35, 5, 'Керемет ұйымдастырылды!', '2026-01-27 00:00:00'),
(39, 5, 'Керемет ұйымдастырылды!', '2026-01-27 00:00:00'),
(40, 5, 'Керемет ұйымдастырылды!', '2026-01-26 11:00:00'),
(41, 2, 'Ұйымдастыру әлсіз', '2026-01-25 23:00:00'),
(42, 4, 'Жақсы, бәрі ұнады', '2026-01-26 04:00:00'),
(45, 4, 'Жақсы, бәрі ұнады', '2026-01-26 12:00:00'),
(47, 4, 'Жақсы, бәрі ұнады', '2026-01-26 22:00:00'),
(51, 5, 'Керемет ұйымдастырылды!', '2026-01-25 07:00:00'),
(56, 4, 'Жақсы, бәрі ұнады', '2026-01-27 02:00:00'),
(57, 4, 'Жақсы, бәрі ұнады', '2026-02-03 01:00:00'),
(58, 5, 'Керемет ұйымдастырылды!', '2026-02-01 17:00:00'),
(62, 4, 'Жақсы, бәрі ұнады', '2026-02-03 23:00:00'),
(63, 4, 'Жақсы, бәрі ұнады', '2026-02-01 09:00:00'),
(69, 3, 'Орташа, кейбір кемшіліктер бар', '2026-02-04 03:00:00'),
(73, 4, 'Жақсы, бәрі ұнады', '2026-02-02 03:00:00'),
(74, 5, 'Керемет ұйымдастырылды!', '2026-02-01 08:00:00'),
(75, 3, 'Орташа, кейбір кемшіліктер бар', '2026-02-01 09:00:00'),
(76, 5, 'Керемет ұйымдастырылды!', '2026-02-03 22:00:00'),
(78, 5, 'Керемет ұйымдастырылды!', '2026-02-03 20:00:00'),
(79, 5, 'Керемет ұйымдастырылды!', '2026-02-01 17:00:00'),
(80, 4, 'Жақсы, бәрі ұнады', '2026-02-02 13:00:00'),
(84, 5, 'Керемет ұйымдастырылды!', '2026-02-03 05:00:00'),
(85, 5, 'Керемет ұйымдастырылды!', '2026-02-02 21:00:00'),
(92, 5, 'Керемет ұйымдастырылды!', '2026-02-10 21:00:00'),
(94, 5, 'Керемет ұйымдастырылды!', '2026-02-11 05:00:00'),
(95, 4, 'Жақсы, бәрі ұнады', '2026-02-10 06:00:00'),
(98, 4, 'Жақсы, бәрі ұнады', '2026-02-11 07:00:00'),
(99, 4, 'Жақсы, бәрі ұнады', '2026-02-11 07:00:00'),
(103, 4, 'Жақсы, бәрі ұнады', '2026-02-17 14:00:00'),
(104, 4, 'Жақсы, бәрі ұнады', '2026-02-18 07:00:00'),
(110, 5, 'Керемет ұйымдастырылды!', '2026-02-17 14:00:00'),
(111, 5, 'Керемет ұйымдастырылды!', '2026-02-19 03:00:00'),
(119, 5, 'Керемет ұйымдастырылды!', '2026-02-17 05:00:00'),
(123, 4, 'Жақсы, бәрі ұнады', '2026-02-19 03:00:00'),
(125, 5, 'Керемет ұйымдастырылды!', '2026-02-27 11:00:00'),
(127, 3, 'Орташа, кейбір кемшіліктер бар', '2026-02-25 11:00:00'),
(128, 5, 'Керемет ұйымдастырылды!', '2026-02-26 19:00:00'),
(130, 5, 'Керемет ұйымдастырылды!', '2026-02-25 06:00:00'),
(140, 5, 'Керемет ұйымдастырылды!', '2026-03-08 02:00:00'),
(141, 3, 'Орташа, кейбір кемшіліктер бар', '2026-03-07 08:00:00'),
(143, 5, 'Керемет ұйымдастырылды!', '2026-03-06 05:00:00'),
(144, 4, 'Жақсы, бәрі ұнады', '2026-03-06 23:00:00'),
(145, 4, 'Жақсы, бәрі ұнады', '2026-03-07 19:00:00'),
(180, 3, 'Орташа, кейбір кемшіліктер бар', '2026-03-22 17:00:00'),
(184, 4, 'Жақсы, бәрі ұнады', '2026-03-20 19:00:00'),
(186, 5, 'Керемет ұйымдастырылды!', '2026-03-21 05:00:00'),
(187, 5, 'Керемет ұйымдастырылды!', '2026-03-20 21:00:00'),
(188, 5, 'Керемет ұйымдастырылды!', '2026-03-21 07:00:00'),
(190, 4, 'Жақсы, бәрі ұнады', '2026-03-21 15:00:00'),
(199, 2, 'Ұйымдастыру әлсіз', '2026-03-30 16:00:00'),
(200, 4, 'Жақсы, бәрі ұнады', '2026-03-31 10:00:00'),
(202, 3, 'Орташа, кейбір кемшіліктер бар', '2026-03-31 12:00:00'),
(207, 3, 'Орташа, кейбір кемшіліктер бар', '2026-03-30 16:00:00'),
(209, 3, 'Орташа, кейбір кемшіліктер бар', '2026-03-30 03:00:00'),
(210, 3, 'Орташа, кейбір кемшіліктер бар', '2026-03-29 13:00:00'),
(213, 2, 'Ұйымдастыру әлсіз', '2026-03-30 18:00:00'),
(215, 4, 'Жақсы, бәрі ұнады', '2026-03-31 20:00:00'),
(218, 4, 'Жақсы, бәрі ұнады', '2026-03-30 23:00:00'),
(223, 5, 'Керемет ұйымдастырылды!', '2026-04-08 17:00:00'),
(228, 5, 'Керемет ұйымдастырылды!', '2026-04-08 06:00:00'),
(231, 5, 'Керемет ұйымдастырылды!', '2026-04-08 12:00:00'),
(232, 5, 'Керемет ұйымдастырылды!', '2026-04-09 20:00:00'),
(233, 5, 'Керемет ұйымдастырылды!', '2026-04-07 04:00:00'),
(234, 5, 'Керемет ұйымдастырылды!', '2026-04-07 07:00:00'),
(238, 3, 'Орташа, кейбір кемшіліктер бар', '2026-04-08 03:00:00'),
(239, 5, 'Керемет ұйымдастырылды!', '2026-04-07 07:00:00'),
(242, 5, 'Керемет ұйымдастырылды!', '2026-04-17 09:00:00'),
(243, 4, 'Жақсы, бәрі ұнады', '2026-04-16 11:00:00'),
(245, 3, 'Орташа, кейбір кемшіліктер бар', '2026-04-16 00:00:00'),
(246, 5, 'Керемет ұйымдастырылды!', '2026-04-15 10:00:00'),
(248, 5, 'Керемет ұйымдастырылды!', '2026-04-15 06:00:00'),
(251, 3, 'Орташа, кейбір кемшіліктер бар', '2026-04-17 06:00:00'),
(253, 5, 'Керемет ұйымдастырылды!', '2026-04-16 07:00:00'),
(254, 5, 'Керемет ұйымдастырылды!', '2026-04-15 20:00:00'),
(256, 5, 'Керемет ұйымдастырылды!', '2026-04-15 08:00:00'),
(258, 4, 'Жақсы, бәрі ұнады', '2026-04-15 06:00:00'),
(260, 5, 'Керемет ұйымдастырылды!', '2026-04-17 17:00:00'),
(261, 4, 'Жақсы, бәрі ұнады', '2026-04-16 16:00:00'),
(263, 4, 'Жақсы, бәрі ұнады', '2026-04-14 23:00:00'),
(264, 5, 'Керемет ұйымдастырылды!', '2026-04-17 07:00:00'),
(266, 4, 'Жақсы, бәрі ұнады', '2026-04-16 08:00:00'),
(267, 4, 'Жақсы, бәрі ұнады', '2026-04-25 19:00:00'),
(268, 5, 'Керемет ұйымдастырылды!', '2026-04-24 15:00:00'),
(273, 4, 'Жақсы, бәрі ұнады', '2026-04-25 00:00:00'),
(276, 5, 'Керемет ұйымдастырылды!', '2026-04-25 04:00:00'),
(277, 4, 'Жақсы, бәрі ұнады', '2026-04-23 05:00:00'),
(284, 5, 'Керемет ұйымдастырылды!', '2026-04-25 17:00:00'),
(287, 4, 'Жақсы, бәрі ұнады', '2026-04-25 02:00:00'),
(288, 4, 'Жақсы, бәрі ұнады', '2026-04-25 11:00:00'),
(290, 4, 'Жақсы, бәрі ұнады', '2026-05-03 12:00:00'),
(293, 3, 'Орташа, кейбір кемшіліктер бар', '2026-05-01 20:00:00'),
(294, 4, 'Жақсы, бәрі ұнады', '2026-05-02 15:00:00'),
(300, 4, 'Жақсы, бәрі ұнады', '2026-05-02 11:00:00'),
(302, 3, 'Орташа, кейбір кемшіліктер бар', '2026-05-01 23:00:00'),
(306, 4, 'Жақсы, бәрі ұнады', '2026-05-10 08:00:00'),
(307, 5, 'Керемет ұйымдастырылды!', '2026-05-10 23:00:00'),
(311, 5, 'Керемет ұйымдастырылды!', '2026-05-11 22:00:00'),
(316, 3, 'Орташа, кейбір кемшіліктер бар', '2026-05-10 21:00:00'),
(317, 5, 'Керемет ұйымдастырылды!', '2026-05-10 12:00:00'),
(318, 3, 'Орташа, кейбір кемшіліктер бар', '2026-05-09 14:00:00'),
(319, 5, 'Керемет ұйымдастырылды!', '2026-05-10 13:00:00'),
(320, 5, 'Керемет ұйымдастырылды!', '2026-05-10 01:00:00'),
(321, 5, 'Керемет ұйымдастырылды!', '2026-05-10 13:00:00'),
(325, 3, 'Орташа, кейбір кемшіліктер бар', '2026-05-10 23:00:00'),
(326, 3, 'Орташа, кейбір кемшіліктер бар', '2026-05-10 03:00:00'),
(328, 4, 'Жақсы, бәрі ұнады', '2026-05-11 16:00:00'),
(331, 4, 'Жақсы, бәрі ұнады', '2026-05-10 08:00:00'),
(332, 4, 'Жақсы, бәрі ұнады', '2026-05-09 13:00:00'),
(333, 4, 'Жақсы, бәрі ұнады', '2026-05-10 00:00:00'),
(334, 4, 'Жақсы, бәрі ұнады', '2026-05-10 13:00:00'),
(335, 4, 'Жақсы, бәрі ұнады', '2026-05-09 17:00:00'),
(338, 5, 'Керемет ұйымдастырылды!', '2026-05-17 18:00:00'),
(339, 4, 'Жақсы, бәрі ұнады', '2026-05-18 01:00:00'),
(340, 5, 'Керемет ұйымдастырылды!', '2026-05-18 21:00:00'),
(341, 4, 'Жақсы, бәрі ұнады', '2026-05-18 04:00:00'),
(342, 5, 'Керемет ұйымдастырылды!', '2026-05-18 02:00:00'),
(345, 5, 'Керемет ұйымдастырылды!', '2026-05-17 18:00:00'),
(347, 5, 'Керемет ұйымдастырылды!', '2026-05-16 22:00:00'),
(348, 4, 'Жақсы, бәрі ұнады', '2026-05-17 05:00:00'),
(349, 4, 'Жақсы, бәрі ұнады', '2026-05-27 14:00:00'),
(350, 5, 'Керемет ұйымдастырылды!', '2026-05-27 16:00:00'),
(353, 2, 'Ұйымдастыру әлсіз', '2026-05-26 13:00:00'),
(356, 4, 'Жақсы, бәрі ұнады', '2026-05-26 08:00:00'),
(385, 3, 'Орташа, кейбір кемшіліктер бар', '2026-06-11 11:00:00'),
(386, 2, 'Ұйымдастыру әлсіз', '2026-06-12 20:00:00'),
(389, 2, 'Ұйымдастыру әлсіз', '2026-06-11 18:00:00'),
(392, 4, 'Жақсы, бәрі ұнады', '2026-06-11 15:00:00'),
(393, 4, 'Жақсы, бәрі ұнады', '2026-06-10 21:00:00'),
(395, 3, 'Орташа, кейбір кемшіліктер бар', '2026-06-19 15:00:00'),
(397, 4, 'Жақсы, бәрі ұнады', '2026-06-18 22:00:00'),
(398, 5, 'Керемет ұйымдастырылды!', '2026-06-17 22:00:00'),
(399, 4, 'Жақсы, бәрі ұнады', '2026-06-18 09:00:00'),
(402, 4, 'Жақсы, бәрі ұнады', '2026-06-19 12:00:00'),
(404, 4, 'Жақсы, бәрі ұнады', '2026-06-19 11:00:00'),
(406, 5, 'Керемет ұйымдастырылды!', '2026-06-18 16:00:00'),
(409, 4, 'Жақсы, бәрі ұнады', '2026-06-18 04:00:00'),
(410, 3, 'Орташа, кейбір кемшіліктер бар', '2026-06-20 12:00:00'),
(411, 4, 'Жақсы, бәрі ұнады', '2026-06-18 19:00:00'),
(412, 5, 'Керемет ұйымдастырылды!', '2026-06-17 21:00:00'),
(414, 5, 'Керемет ұйымдастырылды!', '2026-06-18 15:00:00'),
(416, 4, 'Жақсы, бәрі ұнады', '2026-06-17 17:00:00'),
(417, 4, 'Жақсы, бәрі ұнады', '2026-06-20 01:00:00'),
(421, 4, 'Жақсы, бәрі ұнады', '2026-06-28 10:00:00'),
(424, 3, 'Орташа, кейбір кемшіліктер бар', '2026-06-28 18:00:00'),
(426, 4, 'Жақсы, бәрі ұнады', '2026-06-28 23:00:00'),
(428, 4, 'Жақсы, бәрі ұнады', '2026-06-29 07:00:00'),
(429, 5, 'Керемет ұйымдастырылды!', '2026-06-27 11:00:00'),
(437, 3, 'Орташа, кейбір кемшіліктер бар', '2026-06-26 22:00:00'),
(443, 3, 'Орташа, кейбір кемшіліктер бар', '2026-06-27 08:00:00'),
(451, 4, 'Жақсы, бәрі ұнады', '2026-07-06 11:00:00'),
(455, 5, 'Керемет ұйымдастырылды!', '2026-07-05 05:00:00'),
(456, 5, 'Керемет ұйымдастырылды!', '2026-07-07 13:00:00'),
(457, 4, 'Жақсы, бәрі ұнады', '2026-07-06 07:00:00'),
(458, 4, 'Жақсы, бәрі ұнады', '2026-07-07 09:00:00'),
(463, 4, 'Жақсы, бәрі ұнады', '2026-07-06 02:00:00'),
(467, 5, 'Керемет ұйымдастырылды!', '2026-07-06 23:00:00'),
(469, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-07 18:00:00'),
(470, 5, 'Керемет ұйымдастырылды!', '2026-07-15 18:00:00'),
(474, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-15 23:00:00'),
(476, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-15 23:00:00'),
(478, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-13 22:00:00'),
(481, 4, 'Жақсы, бәрі ұнады', '2026-07-15 14:00:00'),
(486, 5, 'Керемет ұйымдастырылды!', '2026-07-15 14:00:00'),
(496, 4, 'Жақсы, бәрі ұнады', '2026-07-21 11:00:00'),
(498, 4, 'Жақсы, бәрі ұнады', '2026-07-22 20:00:00'),
(502, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-21 15:00:00'),
(503, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-22 14:00:00'),
(504, 5, 'Керемет ұйымдастырылды!', '2026-07-21 10:00:00'),
(510, 5, 'Керемет ұйымдастырылды!', '2026-07-23 18:00:00'),
(511, 4, 'Жақсы, бәрі ұнады', '2026-07-22 12:00:00'),
(512, 3, 'Орташа, кейбір кемшіліктер бар', '2026-07-21 23:00:00'),
(516, 4, 'Жақсы, бәрі ұнады', '2026-07-21 06:00:00'),
(544, 5, 'Керемет ұйымдастырылды!', '2026-08-06 00:00:00'),
(548, 4, 'Жақсы, бәрі ұнады', '2026-08-07 17:00:00'),
(552, 3, 'Орташа, кейбір кемшіліктер бар', '2026-08-07 04:00:00'),
(553, 4, 'Жақсы, бәрі ұнады', '2026-08-07 20:00:00'),
(556, 5, 'Керемет ұйымдастырылды!', '2026-08-08 07:00:00'),
(560, 5, 'Керемет ұйымдастырылды!', '2026-08-07 16:00:00'),
(565, 4, 'Жақсы, бәрі ұнады', '2026-08-07 15:00:00'),
(569, 5, 'Керемет ұйымдастырылды!', '2026-08-17 01:00:00'),
(570, 5, 'Керемет ұйымдастырылды!', '2026-08-15 09:00:00'),
(573, 5, 'Керемет ұйымдастырылды!', '2026-08-16 03:00:00'),
(576, 4, 'Жақсы, бәрі ұнады', '2026-08-15 05:00:00'),
(577, 5, 'Керемет ұйымдастырылды!', '2026-08-17 21:00:00'),
(579, 4, 'Жақсы, бәрі ұнады', '2026-08-16 15:00:00'),
(582, 4, 'Жақсы, бәрі ұнады', '2026-08-17 01:00:00'),
(586, 3, 'Орташа, кейбір кемшіліктер бар', '2026-08-15 11:00:00'),
(587, 4, 'Жақсы, бәрі ұнады', '2026-08-17 21:00:00'),
(588, 5, 'Керемет ұйымдастырылды!', '2026-08-23 18:00:00'),
(589, 4, 'Жақсы, бәрі ұнады', '2026-08-23 18:00:00'),
(590, 3, 'Орташа, кейбір кемшіліктер бар', '2026-08-23 13:00:00'),
(592, 4, 'Жақсы, бәрі ұнады', '2026-08-23 17:00:00'),
(594, 4, 'Жақсы, бәрі ұнады', '2026-08-23 14:00:00'),
(599, 2, 'Ұйымдастыру әлсіз', '2026-08-22 11:00:00'),
(600, 3, 'Орташа, кейбір кемшіліктер бар', '2026-08-22 22:00:00'),
(601, 4, 'Жақсы, бәрі ұнады', '2026-08-24 04:00:00'),
(605, 5, 'Керемет ұйымдастырылды!', '2026-08-23 22:00:00'),
(612, 5, 'Керемет ұйымдастырылды!', '2026-09-01 10:00:00'),
(615, 5, 'Керемет ұйымдастырылды!', '2026-09-01 03:00:00'),
(617, 5, 'Керемет ұйымдастырылды!', '2026-08-31 00:00:00'),
(619, 5, 'Керемет ұйымдастырылды!', '2026-08-30 04:00:00'),
(620, 5, 'Керемет ұйымдастырылды!', '2026-08-30 13:00:00'),
(622, 5, 'Керемет ұйымдастырылды!', '2026-08-31 21:00:00'),
(623, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-01 07:00:00'),
(624, 5, 'Керемет ұйымдастырылды!', '2026-08-30 11:00:00'),
(626, 5, 'Керемет ұйымдастырылды!', '2026-08-31 13:00:00'),
(632, 5, 'Керемет ұйымдастырылды!', '2026-08-30 03:00:00'),
(637, 5, 'Керемет ұйымдастырылды!', '2026-08-30 17:00:00'),
(640, 4, 'Жақсы, бәрі ұнады', '2026-09-01 04:00:00'),
(645, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-08 03:00:00'),
(652, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-07 19:00:00'),
(653, 4, 'Жақсы, бәрі ұнады', '2026-09-07 23:00:00'),
(654, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-08 03:00:00'),
(655, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-07 09:00:00'),
(656, 4, 'Жақсы, бәрі ұнады', '2026-09-07 09:00:00'),
(657, 4, 'Жақсы, бәрі ұнады', '2026-09-09 20:00:00'),
(659, 2, 'Ұйымдастыру әлсіз', '2026-09-09 21:00:00'),
(660, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-07 10:00:00'),
(661, 2, 'Ұйымдастыру әлсіз', '2026-09-07 18:00:00'),
(662, 2, 'Ұйымдастыру әлсіз', '2026-09-08 20:00:00'),
(664, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-08 10:00:00'),
(669, 4, 'Жақсы, бәрі ұнады', '2026-09-08 23:00:00'),
(670, 5, 'Керемет ұйымдастырылды!', '2026-09-19 01:00:00'),
(671, 5, 'Керемет ұйымдастырылды!', '2026-09-16 11:00:00'),
(672, 4, 'Жақсы, бәрі ұнады', '2026-09-17 16:00:00'),
(675, 5, 'Керемет ұйымдастырылды!', '2026-09-17 21:00:00'),
(676, 5, 'Керемет ұйымдастырылды!', '2026-09-16 10:00:00'),
(677, 5, 'Керемет ұйымдастырылды!', '2026-09-16 23:00:00'),
(679, 5, 'Керемет ұйымдастырылды!', '2026-09-16 16:00:00'),
(682, 5, 'Керемет ұйымдастырылды!', '2026-09-17 22:00:00'),
(688, 5, 'Керемет ұйымдастырылды!', '2026-09-18 01:00:00'),
(692, 5, 'Керемет ұйымдастырылды!', '2026-09-17 00:00:00'),
(694, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-26 01:00:00'),
(697, 4, 'Жақсы, бәрі ұнады', '2026-09-24 20:00:00'),
(700, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-25 03:00:00'),
(702, 3, 'Орташа, кейбір кемшіліктер бар', '2026-09-25 14:00:00'),
(703, 1, 'Көңілім толмады', '2026-09-25 06:00:00'),
(705, 5, 'Керемет ұйымдастырылды!', '2026-09-26 08:00:00'),
(709, 5, 'Керемет ұйымдастырылды!', '2026-09-25 14:00:00'),
(731, 4, 'Жақсы, бәрі ұнады', '2026-10-10 12:00:00'),
(732, 4, 'Жақсы, бәрі ұнады', '2026-10-11 18:00:00'),
(734, 5, 'Керемет ұйымдастырылды!', '2026-10-12 03:00:00'),
(738, 5, 'Керемет ұйымдастырылды!', '2026-10-12 23:00:00'),
(739, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-10 20:00:00'),
(740, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-10 10:00:00'),
(742, 4, 'Жақсы, бәрі ұнады', '2026-10-12 21:00:00'),
(743, 5, 'Керемет ұйымдастырылды!', '2026-10-10 16:00:00'),
(744, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-10 19:00:00'),
(747, 5, 'Керемет ұйымдастырылды!', '2026-10-12 06:00:00'),
(751, 4, 'Жақсы, бәрі ұнады', '2026-10-12 00:00:00'),
(757, 5, 'Керемет ұйымдастырылды!', '2026-10-18 17:00:00'),
(759, 5, 'Керемет ұйымдастырылды!', '2026-10-18 12:00:00'),
(762, 5, 'Керемет ұйымдастырылды!', '2026-10-20 11:00:00'),
(763, 4, 'Жақсы, бәрі ұнады', '2026-10-20 08:00:00'),
(766, 4, 'Жақсы, бәрі ұнады', '2026-10-20 11:00:00'),
(771, 4, 'Жақсы, бәрі ұнады', '2026-10-19 05:00:00'),
(772, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-20 11:00:00'),
(775, 4, 'Жақсы, бәрі ұнады', '2026-10-19 19:00:00'),
(776, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-19 11:00:00'),
(780, 4, 'Жақсы, бәрі ұнады', '2026-10-25 23:00:00'),
(781, 4, 'Жақсы, бәрі ұнады', '2026-10-26 21:00:00'),
(782, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-26 23:00:00'),
(785, 5, 'Керемет ұйымдастырылды!', '2026-10-27 06:00:00'),
(786, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-26 18:00:00'),
(790, 4, 'Жақсы, бәрі ұнады', '2026-10-28 09:00:00'),
(793, 4, 'Жақсы, бәрі ұнады', '2026-10-25 19:00:00'),
(797, 3, 'Орташа, кейбір кемшіліктер бар', '2026-10-25 18:00:00');

-- =====================================================================
-- Тексеру: әр кестедегі жолдар саны
-- =====================================================================
SELECT 'event_categories' AS table_name, COUNT(*) AS row_count FROM event_categories
UNION ALL SELECT 'venues', COUNT(*) FROM venues
UNION ALL SELECT 'halls', COUNT(*) FROM halls
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'events', COUNT(*) FROM events
UNION ALL SELECT 'ticket_types', COUNT(*) FROM ticket_types
UNION ALL SELECT 'participants', COUNT(*) FROM participants
UNION ALL SELECT 'registrations', COUNT(*) FROM registrations
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'sponsors', COUNT(*) FROM sponsors
UNION ALL SELECT 'event_sponsors', COUNT(*) FROM event_sponsors
UNION ALL SELECT 'event_expenses', COUNT(*) FROM event_expenses
UNION ALL SELECT 'event_staff', COUNT(*) FROM event_staff
UNION ALL SELECT 'feedback', COUNT(*) FROM feedback;


-- #####################################################################
-- ###  database/03_constraints.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- database/03_constraints.sql — сыртқы кілттер (FK), CHECK шектеулері, индекстер
-- ---------------------------------------------------------------------
-- ІСКЕ ҚОСУ: 01_create_tables.sql және 02_insert_data.sql орындалғаннан кейін.
-- PostgreSQL әр шектеуді қосқанда бар деректерді тексереді: егер бір жол
-- ережені бұзса, ALTER TABLE қате береді. Файл қатесіз орындалса —
-- тест деректері барлық ережеге сәйкес.
-- Атау беру: fk_<кесте>_<баған> — сыртқы кілт, chk_<кесте>_<мағына> — CHECK.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. FOREIGN KEYS (Сыртқы кілттер) — 16 байланыс
-- ---------------------------------------------------------------------

-- halls -> venues (1:M: бір ғимаратта бірнеше зал)
ALTER TABLE halls ADD CONSTRAINT fk_halls_venue
    FOREIGN KEY (venue_id) REFERENCES venues(venue_id);

-- events -> санат, зал (орнын белгілеу), жауапты менеджер
ALTER TABLE events ADD CONSTRAINT fk_events_category
    FOREIGN KEY (category_id) REFERENCES event_categories(category_id);
ALTER TABLE events ADD CONSTRAINT fk_events_hall
    FOREIGN KEY (hall_id) REFERENCES halls(hall_id);
ALTER TABLE events ADD CONSTRAINT fk_events_manager
    FOREIGN KEY (manager_id) REFERENCES employees(employee_id);

-- ticket_types -> events (1:M: бір іс-шарада бірнеше билет түрі)
ALTER TABLE ticket_types ADD CONSTRAINT fk_ticket_types_event
    FOREIGN KEY (event_id) REFERENCES events(event_id);

-- registrations: participants <-> events (M:M аралық кесте)
ALTER TABLE registrations ADD CONSTRAINT fk_registrations_event
    FOREIGN KEY (event_id) REFERENCES events(event_id);
ALTER TABLE registrations ADD CONSTRAINT fk_registrations_participant
    FOREIGN KEY (participant_id) REFERENCES participants(participant_id);

-- tickets -> тіркелу (UNIQUE болғандықтан 1:1) және билет түрі
ALTER TABLE tickets ADD CONSTRAINT fk_tickets_registration
    FOREIGN KEY (registration_id) REFERENCES registrations(registration_id);
ALTER TABLE tickets ADD CONSTRAINT fk_tickets_ticket_type
    FOREIGN KEY (ticket_type_id) REFERENCES ticket_types(ticket_type_id);

-- payments -> tickets (1:1)
ALTER TABLE payments ADD CONSTRAINT fk_payments_ticket
    FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id);

-- event_sponsors: events <-> sponsors (M:M)
ALTER TABLE event_sponsors ADD CONSTRAINT fk_event_sponsors_event
    FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE;
ALTER TABLE event_sponsors ADD CONSTRAINT fk_event_sponsors_sponsor
    FOREIGN KEY (sponsor_id) REFERENCES sponsors(sponsor_id);

-- event_expenses -> events (1:M)
ALTER TABLE event_expenses ADD CONSTRAINT fk_event_expenses_event
    FOREIGN KEY (event_id) REFERENCES events(event_id);

-- event_staff: events <-> employees (M:M)
ALTER TABLE event_staff ADD CONSTRAINT fk_event_staff_event
    FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE;
ALTER TABLE event_staff ADD CONSTRAINT fk_event_staff_employee
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id);

-- feedback -> registrations (1:1)
ALTER TABLE feedback ADD CONSTRAINT fk_feedback_registration
    FOREIGN KEY (registration_id) REFERENCES registrations(registration_id);


-- ---------------------------------------------------------------------
-- 2. CHECK CONSTRAINTS (Тексеру шектеулері) — 28 шектеу
-- ---------------------------------------------------------------------

-- venues
ALTER TABLE venues ADD CONSTRAINT chk_venues_capacity CHECK (total_capacity > 0);
ALTER TABLE venues ADD CONSTRAINT chk_venues_rent     CHECK (rent_per_day >= 0);

-- halls
ALTER TABLE halls ADD CONSTRAINT chk_halls_capacity CHECK (capacity > 0);
ALTER TABLE halls ADD CONSTRAINT chk_halls_type     CHECK (hall_type IN ('concert', 'conference', 'exhibition', 'meeting'));

-- employees
ALTER TABLE employees ADD CONSTRAINT chk_employees_position
    CHECK (position IN ('Event Manager', 'Coordinator', 'Marketing', 'Technician', 'Accountant', 'Security'));
ALTER TABLE employees ADD CONSTRAINT chk_employees_salary CHECK (salary > 0);

-- events
ALTER TABLE events ADD CONSTRAINT chk_events_status CHECK (status IN ('planned', 'open', 'completed', 'cancelled'));
ALTER TABLE events ADD CONSTRAINT chk_events_dates  CHECK (end_datetime > start_datetime);
ALTER TABLE events ADD CONSTRAINT chk_events_budget CHECK (budget >= 0);

-- ticket_types
ALTER TABLE ticket_types ADD CONSTRAINT chk_ticket_types_name     CHECK (type_name IN ('Standard', 'VIP', 'Student', 'Early Bird'));
ALTER TABLE ticket_types ADD CONSTRAINT chk_ticket_types_price    CHECK (price >= 0);
ALTER TABLE ticket_types ADD CONSTRAINT chk_ticket_types_quantity CHECK (quantity_available > 0);

-- participants
ALTER TABLE participants ADD CONSTRAINT chk_participants_gender CHECK (gender IN ('M', 'F'));
ALTER TABLE participants ADD CONSTRAINT chk_participants_birth  CHECK (birth_date BETWEEN DATE '1940-01-01' AND DATE '2012-12-31');

-- registrations
ALTER TABLE registrations ADD CONSTRAINT chk_registrations_role   CHECK (role IN ('attendee', 'speaker', 'volunteer'));
ALTER TABLE registrations ADD CONSTRAINT chk_registrations_status CHECK (status IN ('confirmed', 'attended', 'no_show', 'cancelled'));

-- tickets
ALTER TABLE tickets ADD CONSTRAINT chk_tickets_discount CHECK (discount_percent BETWEEN 0 AND 100);
ALTER TABLE tickets ADD CONSTRAINT chk_tickets_price    CHECK (price_paid >= 0);

-- payments
ALTER TABLE payments ADD CONSTRAINT chk_payments_amount CHECK (amount > 0);
ALTER TABLE payments ADD CONSTRAINT chk_payments_method CHECK (payment_method IN ('card', 'cash', 'bank_transfer', 'mobile_app'));
ALTER TABLE payments ADD CONSTRAINT chk_payments_status CHECK (status IN ('paid', 'pending', 'refunded'));

-- event_sponsors
ALTER TABLE event_sponsors ADD CONSTRAINT chk_event_sponsors_level  CHECK (sponsorship_level IN ('Bronze', 'Silver', 'Gold', 'Platinum'));
ALTER TABLE event_sponsors ADD CONSTRAINT chk_event_sponsors_amount CHECK (contribution_amount > 0);

-- event_expenses
ALTER TABLE event_expenses ADD CONSTRAINT chk_event_expenses_category
    CHECK (expense_category IN ('venue', 'catering', 'marketing', 'equipment', 'staff', 'security', 'other'));
ALTER TABLE event_expenses ADD CONSTRAINT chk_event_expenses_amount CHECK (amount > 0);

-- event_staff
ALTER TABLE event_staff ADD CONSTRAINT chk_event_staff_role  CHECK (staff_role IN ('coordinator', 'technician', 'host', 'security', 'registration'));
ALTER TABLE event_staff ADD CONSTRAINT chk_event_staff_hours CHECK (hours_worked BETWEEN 0 AND 24);

-- feedback
ALTER TABLE feedback ADD CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5);


-- ---------------------------------------------------------------------
-- 3. ИНДЕКСТЕР — FK бағандары бойынша JOIN-ді жылдамдату үшін
-- ---------------------------------------------------------------------
CREATE INDEX idx_events_category       ON events(category_id);
CREATE INDEX idx_registrations_event   ON registrations(event_id);
CREATE INDEX idx_tickets_type          ON tickets(ticket_type_id);
CREATE INDEX idx_event_expenses_event  ON event_expenses(event_id);
CREATE INDEX idx_event_sponsors_event  ON event_sponsors(event_id);


-- ---------------------------------------------------------------------
-- 4. ТЕКСЕРУ: шектеулер саны
-- ---------------------------------------------------------------------
SELECT constraint_type, COUNT(*) AS constraints
FROM information_schema.table_constraints
WHERE table_schema = 'public'
  AND constraint_name NOT LIKE '%_not_null'
GROUP BY constraint_type
ORDER BY constraint_type;


-- #####################################################################
-- ###  queries/01_basic_queries.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- queries/01_basic_queries.sql — негізгі SELECT сұраныстары (Q01–Q04)
-- ---------------------------------------------------------------------
-- Деректер қоры: event_management (database/ файлдары орындалғаннан кейін).
-- Бір сұранысты орындау: оны тінтуірмен белгілеп, F5 басыңыз.
-- =====================================================================

-- Q01. DISTINCT: қатысушылар келген қайталанбайтын қалалар тізімі.
SELECT DISTINCT city
FROM participants
ORDER BY city;

-- Q02. BETWEEN: 2026 жылдың көктемінде (наурыз–мамыр) өткен іс-шаралар.
SELECT event_id, event_name, start_datetime, status
FROM events
WHERE start_datetime BETWEEN TIMESTAMP '2026-03-01 00:00' AND TIMESTAMP '2026-05-31 23:59'
ORDER BY start_datetime, event_id;

-- Q03. IN: IT, қаржы және телекоммуникация саласындағы демеушілер.
SELECT sponsor_id, company_name, industry, city
FROM sponsors
WHERE industry IN ('IT', 'Қаржы', 'Телекоммуникация')
ORDER BY industry, company_name;

-- Q04. LIKE: атауында "Forum" немесе "форум" сөзі бар іс-шаралар.
--      % — кез келген символдар тізбегі.
SELECT event_id, event_name, start_datetime
FROM events
WHERE event_name LIKE '%Forum%' OR event_name LIKE '%форум%'
ORDER BY event_name;


-- #####################################################################
-- ###  queries/02_filtering.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- queries/02_filtering.sql — көп шартты сүзу (Q05–Q08)
-- ---------------------------------------------------------------------
-- Деректер қоры: event_management. Бір сұранысты белгілеп, F5 басыңыз.
-- =====================================================================

-- Q05. Көп шарт (AND + OR): қолма-қол немесе банк аударымымен төленген,
--      сомасы 20 000 ₸-ден жоғары төлемдер. Жақша OR шартын топтайды.
SELECT payment_id, ticket_id, amount, payment_method, payment_date
FROM payments
WHERE status = 'paid'
  AND (payment_method = 'cash' OR payment_method = 'bank_transfer')
  AND amount > 20000
ORDER BY amount DESC, payment_id
LIMIT 15;

-- Q06. Көп шарт (NOT + AND + BETWEEN): кездесу залы ЕМЕС, сахнасы бар,
--      орын саны 150–300 аралығындағы залдар.
SELECT hall_id, venue_id, hall_name, hall_type, capacity
FROM halls
WHERE NOT hall_type = 'meeting'
  AND has_stage = TRUE
  AND capacity BETWEEN 150 AND 300
ORDER BY capacity DESC, hall_id;

-- Q07. IN + AND: Gold және Platinum деңгейіндегі 2 млн ₸-ден ірі демеушілік келісімдер.
SELECT event_sponsor_id, event_id, sponsor_id, sponsorship_level, contribution_amount
FROM event_sponsors
WHERE sponsorship_level IN ('Gold', 'Platinum')
  AND contribution_amount > 2000000
ORDER BY contribution_amount DESC, event_sponsor_id
LIMIT 10;

-- Q08. BETWEEN + AND + ORDER BY + LIMIT: 1995–2005 жылдары туған алматылық қатысушылар (ең жастары).
SELECT participant_id, last_name, first_name, birth_date, city
FROM participants
WHERE birth_date BETWEEN DATE '1995-01-01' AND DATE '2005-12-31'
  AND city = 'Алматы'
ORDER BY birth_date DESC, participant_id
LIMIT 10;


-- #####################################################################
-- ###  queries/03_aggregation.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- queries/03_aggregation.sql — агрегаттау, GROUP BY, HAVING (Q09–Q23)
-- ---------------------------------------------------------------------
-- Деректер қоры: event_management. Бір сұранысты белгілеп, F5 басыңыз.
-- =====================================================================


-- ---------------------------------------------------------------------
-- Агрегат функциялары: COUNT, SUM, AVG, MIN, MAX
-- ---------------------------------------------------------------------

-- Q09. COUNT: тіркелулер саны, бірегей қатысушылар және іс-шаралар саны.
--      COUNT(DISTINCT ...) — қайталанбайтын мәндерді ғана санайды.
SELECT COUNT(*)                       AS registrations_total,
       COUNT(DISTINCT participant_id) AS unique_participants,
       COUNT(DISTINCT event_id)       AS events_with_registrations
FROM registrations;

-- Q10. SUM: билет табысы, қайтарылған сома, демеушілік және шығыстар (теңге).
SELECT (SELECT SUM(amount) FROM payments WHERE status = 'paid')     AS ticket_revenue,
       (SELECT SUM(amount) FROM payments WHERE status = 'refunded') AS refunded,
       (SELECT SUM(contribution_amount) FROM event_sponsors)        AS sponsorship,
       (SELECT SUM(amount) FROM event_expenses)                     AS expenses;

-- Q11. AVG: пікірлердің орташа бағасы және ақылы билеттің орташа бағасы.
SELECT ROUND(AVG(rating), 2) AS avg_rating,
       (SELECT ROUND(AVG(price_paid), 0) FROM tickets WHERE price_paid > 0) AS avg_ticket_price
FROM feedback;

-- Q12. MIN, MAX, AVG: билет түрлерінің ең арзан, ең қымбат және орташа бағасы.
SELECT MIN(price)           AS min_price,
       MAX(price)           AS max_price,
       ROUND(AVG(price), 0) AS avg_price
FROM ticket_types;

-- Q13. MIN, MAX, COUNT: өткен іс-шаралардың кезеңі және саны.
SELECT MIN(start_datetime) AS first_event,
       MAX(start_datetime) AS last_event,
       COUNT(*)            AS completed_events
FROM events
WHERE status = 'completed';


-- ---------------------------------------------------------------------
-- GROUP BY — жолдарды топтау
-- ---------------------------------------------------------------------

-- Q14. Санаттар бойынша іс-шаралар саны (өткен және болдырылмаған бөлек).
SELECT c.category_name,
       COUNT(e.event_id) AS events,
       SUM(CASE WHEN e.status = 'completed' THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN e.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM event_categories c
JOIN events e ON e.category_id = c.category_id
GROUP BY c.category_name
ORDER BY events DESC, c.category_name;

-- Q15. Тіркелулер рөл және статус бойынша.
SELECT role, status, COUNT(*) AS registrations
FROM registrations
GROUP BY role, status
ORDER BY role, registrations DESC, status;

-- Q16. Төлем тәсілдері бойынша төленген төлемдер саны мен сомасы.
SELECT payment_method,
       COUNT(*)    AS payments_count,
       SUM(amount) AS total_amount
FROM payments
WHERE status = 'paid'
GROUP BY payment_method
ORDER BY total_amount DESC, payment_method;

-- Q17. Шығыс түрлері бойынша жалпы сома және үлесі (%).
SELECT expense_category,
       COUNT(*)    AS records,
       SUM(amount) AS total_amount,
       ROUND(100 * SUM(amount) / (SELECT SUM(amount) FROM event_expenses), 1) AS share_percent
FROM event_expenses
GROUP BY expense_category
ORDER BY total_amount DESC;

-- Q18. Қалалар бойынша қатысушылар саны.
SELECT city, COUNT(*) AS participants
FROM participants
GROUP BY city
ORDER BY participants DESC, city;


-- ---------------------------------------------------------------------
-- HAVING — топтарды сүзу.
-- WHERE — топтауға ДЕЙІН жеке жолдарды сүзеді;
-- HAVING — топтаудан КЕЙІН топтарды (агрегат нәтижесін) сүзеді.
-- ---------------------------------------------------------------------

-- Q19. HAVING: орташа бағасы 4.3-тен жоғары іс-шаралар (кемінде 5 пікір).
SELECT e.event_name,
       COUNT(f.feedback_id)  AS reviews,
       ROUND(AVG(f.rating), 2) AS avg_rating
FROM feedback f
JOIN registrations r ON r.registration_id = f.registration_id
JOIN events e        ON e.event_id = r.event_id
GROUP BY e.event_id, e.event_name
HAVING AVG(f.rating) > 4.3 AND COUNT(f.feedback_id) >= 5
ORDER BY avg_rating DESC, e.event_name;

-- Q20. WHERE + HAVING: 5 және одан көп іс-шараға нақты қатысқан белсенді қатысушылар.
--      WHERE тек 'attended' жолдарын қалдырады, HAVING — 5+ рет қатысқандарды.
SELECT p.participant_id, p.last_name, p.first_name,
       COUNT(*) AS events_attended
FROM registrations r
JOIN participants p ON p.participant_id = r.participant_id
WHERE r.status = 'attended'
GROUP BY p.participant_id, p.last_name, p.first_name
HAVING COUNT(*) >= 5
ORDER BY events_attended DESC, p.participant_id;

-- Q21. HAVING: жалпы шығысы 15 млн ₸-ден асатын санаттар.
SELECT c.category_name,
       SUM(x.amount) AS total_expenses
FROM event_expenses x
JOIN events e           ON e.event_id = x.event_id
JOIN event_categories c ON c.category_id = e.category_id
GROUP BY c.category_name
HAVING SUM(x.amount) > 15000000
ORDER BY total_expenses DESC;

-- Q22. WHERE + HAVING: Gold/Platinum деңгейінде жалпы 4 млн ₸-ден көп салған демеушілер.
SELECT s.company_name,
       COUNT(*)                   AS agreements,
       SUM(es.contribution_amount) AS total_contribution
FROM event_sponsors es
JOIN sponsors s ON s.sponsor_id = es.sponsor_id
WHERE es.sponsorship_level IN ('Gold', 'Platinum')
GROUP BY s.company_name
HAVING SUM(es.contribution_amount) > 4000000
ORDER BY total_contribution DESC, s.company_name;

-- Q23. WHERE + HAVING: 4 және одан көп «келмеген» немесе бас тартқан қатысушысы бар іс-шаралар.
SELECT e.event_name,
       COUNT(*) AS lost_attendees
FROM registrations r
JOIN events e ON e.event_id = r.event_id
WHERE r.role = 'attendee'
  AND r.status IN ('no_show', 'cancelled')
  AND e.status = 'completed'
GROUP BY e.event_id, e.event_name
HAVING COUNT(*) >= 4
ORDER BY lost_attendees DESC, e.event_name;


-- #####################################################################
-- ###  queries/04_joins.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- queries/04_joins.sql — JOIN және UNION (Q24–Q31)
-- ---------------------------------------------------------------------
-- Деректер қоры: event_management. Бір сұранысты белгілеп, F5 басыңыз.
-- =====================================================================


-- ---------------------------------------------------------------------
-- INNER, LEFT, RIGHT, FULL OUTER JOIN және UNION
-- ---------------------------------------------------------------------

-- Q24. INNER JOIN (4 кесте): іс-шара, санаты, залы және қаласы.
--      INNER JOIN — екі кестеде де сәйкестігі бар жолдарды ғана шығарады.
SELECT e.event_id,
       e.event_name,
       c.category_name,
       h.hall_name,
       v.venue_name,
       v.city
FROM events e
INNER JOIN event_categories c ON c.category_id = e.category_id
INNER JOIN halls  h ON h.hall_id  = e.hall_id
INNER JOIN venues v ON v.venue_id = h.venue_id
ORDER BY e.start_datetime, e.event_id
LIMIT 20;

-- Q25. LEFT JOIN: бірде-бір демеушісі жоқ іс-шаралар.
--      LEFT JOIN сол жақ кестенің (events) БАРЛЫҚ жолын қалдырады;
--      сәйкестік болмаса, оң жақ бағандар NULL болады.
SELECT e.event_id, e.event_name, e.status
FROM events e
LEFT JOIN event_sponsors es ON es.event_id = e.event_id
WHERE es.event_sponsor_id IS NULL
ORDER BY e.event_id;

-- Q26. RIGHT JOIN: ешбір іс-шараға бекітілмеген қызметкерлер.
--      RIGHT JOIN оң жақ кестенің (employees) барлық жолын қалдырады.
SELECT em.employee_id, em.last_name, em.first_name, em.position, em.is_active
FROM event_staff s
RIGHT JOIN employees em ON em.employee_id = s.employee_id
WHERE s.event_staff_id IS NULL
ORDER BY em.employee_id;

-- Q27. FULL OUTER JOIN: залдар және оларда өткен іс-шаралар.
--      Екі жақтың да сәйкессіз жолдары шығады: іс-шара өтпеген зал -> event_name NULL.
SELECT h.hall_id, h.hall_name, h.capacity, e.event_name
FROM halls h
FULL OUTER JOIN events e ON e.hall_id = h.hall_id
ORDER BY e.event_name NULLS FIRST, h.hall_id;

-- Q28. UNION: іс-шара күні байланысатын тұлғалардың бірыңғай тізімі
--      (белсенді қызметкерлер + демеушілердің өкілдері).
--      UNION қайталанған жолдарды алып тастайды (UNION ALL — алып тастамайды).
SELECT 'Қызметкер' AS contact_type, last_name || ' ' || first_name AS name, phone
FROM employees
WHERE is_active = TRUE
UNION
SELECT 'Демеуші', company_name || ' (' || contact_person || ')', phone
FROM sponsors
ORDER BY contact_type, name;


-- ---------------------------------------------------------------------
-- Күрделі JOIN: 3 және одан көп кестені біріктіру
-- ---------------------------------------------------------------------

-- Q29. КҮРДЕЛІ JOIN №1 (6 кесте): "Tech Steppe Conference 2026" іс-шарасының
--      билет сатылымы: кім, қандай билет, қанша төледі, төлем статусы.
--      Жол: tickets -> registrations -> participants, tickets -> ticket_types,
--           registrations -> events, tickets -> payments
SELECT p.last_name || ' ' || p.first_name AS participant,
       tt.type_name,
       t.discount_percent,
       t.price_paid,
       pay.status AS payment_status,
       r.status   AS registration_status
FROM tickets t
JOIN registrations r ON r.registration_id = t.registration_id
JOIN participants  p ON p.participant_id  = r.participant_id
JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
JOIN events        e ON e.event_id        = r.event_id
LEFT JOIN payments pay ON pay.ticket_id   = t.ticket_id
WHERE e.event_name = 'Tech Steppe Conference 2026'
ORDER BY t.price_paid DESC, participant;

-- Q30. КҮРДЕЛІ JOIN №2 (6 кесте): іс-шара спикерлері — қай іс-шарада,
--      қай санатта, қай қалада сөз сөйлейді.
--      Жол: registrations -> participants, registrations -> events -> event_categories,
--           events -> halls -> venues
SELECT e.event_name,
       c.category_name,
       p.last_name || ' ' || p.first_name AS speaker,
       v.city,
       e.start_datetime::DATE AS event_date
FROM registrations r
JOIN participants     p ON p.participant_id = r.participant_id
JOIN events           e ON e.event_id       = r.event_id
JOIN event_categories c ON c.category_id    = e.category_id
JOIN halls            h ON h.hall_id        = e.hall_id
JOIN venues           v ON v.venue_id       = h.venue_id
WHERE r.role = 'speaker'
ORDER BY e.start_datetime, speaker
LIMIT 20;

-- Q31. КҮРДЕЛІ JOIN №3 (4 кесте): демеушілер портфелі — қанша іс-шараға,
--      қандай санаттарға және қанша қаржы салды.
--      Жол: event_sponsors -> sponsors, event_sponsors -> events -> event_categories
SELECT s.company_name,
       s.industry,
       COUNT(DISTINCT es.event_id)                        AS events,
       STRING_AGG(DISTINCT c.category_name, ', ')          AS categories,
       SUM(es.contribution_amount)                        AS total_contribution
FROM event_sponsors es
JOIN sponsors         s ON s.sponsor_id  = es.sponsor_id
JOIN events           e ON e.event_id    = es.event_id
JOIN event_categories c ON c.category_id = e.category_id
GROUP BY s.sponsor_id, s.company_name, s.industry
ORDER BY total_contribution DESC, s.company_name
LIMIT 15;


-- #####################################################################
-- ###  queries/05_case_update_delete.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- queries/05_case_update_delete.sql — CASE WHEN, UPDATE, DELETE, ALTER, DROP (Q32–Q36, Q47–Q54)
-- ---------------------------------------------------------------------
-- Деректер қоры: event_management. Бір сұранысты белгілеп, F5 басыңыз.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1-БӨЛІМ. CASE WHEN — шартты логика (Q32–Q36)
-- ---------------------------------------------------------------------

-- Q32. Қатысушыларды жас тобы бойынша сегменттеу (2026 жылғы жасы).
--      Ішкі сұраныс әр қатысушыға топ береді, сыртқы сұраныс санайды.
SELECT age_group, COUNT(*) AS participants
FROM (
    SELECT participant_id,
           CASE
               WHEN 2026 - EXTRACT(YEAR FROM birth_date) < 25 THEN '1. 25 жасқа дейін'
               WHEN 2026 - EXTRACT(YEAR FROM birth_date) < 35 THEN '2. 25–34 жас'
               WHEN 2026 - EXTRACT(YEAR FROM birth_date) < 45 THEN '3. 35–44 жас'
               ELSE                                                '4. 45 және одан үлкен'
           END AS age_group
    FROM participants
) AS t
GROUP BY age_group
ORDER BY age_group;

-- Q33. Іс-шараның залды толтыру деңгейі (сатылған билет / орын саны).
SELECT e.event_name,
       h.capacity,
       COUNT(t.ticket_id) AS tickets_sold,
       ROUND(100.0 * COUNT(t.ticket_id) / h.capacity, 1) AS fill_percent,
       CASE
           WHEN 100.0 * COUNT(t.ticket_id) / h.capacity >= 30 THEN 'Жоғары'
           WHEN 100.0 * COUNT(t.ticket_id) / h.capacity >= 15 THEN 'Орташа'
           ELSE 'Төмен'
       END AS fill_level
FROM events e
JOIN halls h ON h.hall_id = e.hall_id
LEFT JOIN registrations r ON r.event_id = e.event_id AND r.status <> 'cancelled'
LEFT JOIN tickets t       ON t.registration_id = r.registration_id
WHERE e.status = 'completed'
GROUP BY e.event_id, e.event_name, h.capacity
ORDER BY fill_percent DESC, e.event_name
LIMIT 15;

-- Q34. Төлем статусы (қазақша атау) — саны мен сомасы.
SELECT CASE status
           WHEN 'paid'     THEN 'Төленді'
           WHEN 'pending'  THEN 'Күтілуде'
           WHEN 'refunded' THEN 'Қайтарылды'
       END          AS payment_status,
       COUNT(*)     AS payments_count,
       SUM(amount)  AS total_amount
FROM payments
GROUP BY status
ORDER BY payments_count DESC, payment_status;

-- Q35. Демеушілерді салым көлемі бойынша сегменттеу (серіктестік мәртебесі).
SELECT s.company_name,
       SUM(es.contribution_amount) AS total_contribution,
       CASE
           WHEN SUM(es.contribution_amount) >= 10000000 THEN 'Стратегиялық серіктес'
           WHEN SUM(es.contribution_amount) >= 5000000  THEN 'Негізгі серіктес'
           WHEN SUM(es.contribution_amount) >= 2000000  THEN 'Тұрақты серіктес'
           ELSE                                              'Бастапқы серіктес'
       END AS partner_status
FROM sponsors s
JOIN event_sponsors es ON es.sponsor_id = s.sponsor_id
GROUP BY s.sponsor_id, s.company_name
ORDER BY total_contribution DESC, s.company_name;

-- Q36. Пікірлердің көңіл-күйі санаттар бойынша (5–4 оң, 3 бейтарап, 1–2 теріс).
SELECT c.category_name,
       SUM(CASE WHEN f.rating >= 4 THEN 1 ELSE 0 END) AS positive,
       SUM(CASE WHEN f.rating = 3  THEN 1 ELSE 0 END) AS neutral,
       SUM(CASE WHEN f.rating <= 2 THEN 1 ELSE 0 END) AS negative,
       ROUND(100.0 * SUM(CASE WHEN f.rating >= 4 THEN 1 ELSE 0 END) / COUNT(*), 1) AS positive_percent
FROM feedback f
JOIN registrations r    ON r.registration_id = f.registration_id
JOIN events e           ON e.event_id = r.event_id
JOIN event_categories c ON c.category_id = e.category_id
GROUP BY c.category_name
ORDER BY positive_percent DESC, c.category_name;


-- ===== DATA MANAGEMENT =====
-- ---------------------------------------------------------------------
-- 2-БӨЛІМ. UPDATE, DELETE, ALTER TABLE, DROP TABLE (Q47–Q54)
-- ҚАУІПСІЗДІК: UPDATE және DELETE тек арнайы құрылған «Демо Қатысушыға» қолданылады;
-- ALTER TABLE participants кестесіне уақытша баған қосып, соңында алып тастайды;
-- DROP TABLE тек демонстрациялық event_archive_demo кестесіне қолданылады.
-- 2-бөлімді бірнеше рет қайта іске қосуға болады.
-- ---------------------------------------------------------------------

-- 0-қадам. Тазалау: алдыңғы іске қосудан қалған демо-деректерді өшіреміз.
DELETE FROM payments WHERE ticket_id IN (SELECT t.ticket_id FROM tickets t JOIN registrations r ON r.registration_id = t.registration_id
                                          JOIN participants p ON p.participant_id = r.participant_id WHERE p.last_name = 'Демо');
DELETE FROM tickets WHERE registration_id IN (SELECT r.registration_id FROM registrations r JOIN participants p ON p.participant_id = r.participant_id
                                               WHERE p.last_name = 'Демо');
DELETE FROM registrations WHERE participant_id IN (SELECT participant_id FROM participants WHERE last_name = 'Демо');
DELETE FROM participants WHERE last_name = 'Демо';
DROP TABLE IF EXISTS event_archive_demo;
ALTER TABLE participants DROP COLUMN IF EXISTS instagram;

-- 1-қадам. Демо-қатысушы "New Year Gala Concert" (ашық іс-шара) концертіне тіркеліп,
-- Standard билет алады; төлем әзірге 'pending' (күтілуде).
INSERT INTO participants (last_name, first_name, gender, birth_date, phone, email, city)
VALUES ('Демо', 'Қатысушы', 'F', DATE '2000-05-15', '+7 705 555 9999', 'demo@example.com', 'Алматы');

INSERT INTO registrations (event_id, participant_id, registration_date, role, status)
SELECT e.event_id, p.participant_id, DATE '2026-11-30', 'attendee', 'confirmed'
FROM events e, participants p
WHERE e.event_name = 'New Year Gala Concert' AND p.last_name = 'Демо';

INSERT INTO tickets (registration_id, ticket_type_id, ticket_code, discount_percent, price_paid, issued_at)
SELECT r.registration_id, tt.ticket_type_id, 'DEMO-00001', 0, tt.price, TIMESTAMP '2026-11-30 12:00'
FROM registrations r
JOIN participants p  ON p.participant_id = r.participant_id
JOIN ticket_types tt ON tt.event_id = r.event_id AND tt.type_name = 'Standard'
WHERE p.last_name = 'Демо';

INSERT INTO payments (ticket_id, amount, payment_date, payment_method, status)
SELECT ticket_id, price_paid, TIMESTAMP '2026-11-30 12:05', 'card', 'pending'
FROM tickets WHERE ticket_code = 'DEMO-00001';

-- Q47. UPDATE №1: демо-төлемді растау — статусы 'pending' -> 'paid'.
--      RETURNING — өзгерген жолды бірден көрсетеді.
UPDATE payments
SET status = 'paid'
WHERE ticket_id = (SELECT ticket_id FROM tickets WHERE ticket_code = 'DEMO-00001')
RETURNING payment_id, ticket_id, amount, status;

-- Q48. UPDATE №2: демо-билетке 10% студенттік жеңілдік беру —
--      бір UPDATE-те бірнеше баған және есептелген мән.
UPDATE tickets
SET discount_percent = 10,
    price_paid       = ROUND(price_paid * 0.9)
WHERE ticket_code = 'DEMO-00001'
RETURNING ticket_id, ticket_code, discount_percent, price_paid;

-- Q49. DELETE: демо-қатысушының тіркелуін толық жою.
--      FK тәртібі бойынша: алдымен төлем, сосын билет, тіркелу және қатысушы
--      (ата-кестеден сілтемесі бар жолды FK жойғызбайды — деректер қорғалған).
DELETE FROM payments WHERE ticket_id = (SELECT ticket_id FROM tickets WHERE ticket_code = 'DEMO-00001');
DELETE FROM tickets  WHERE ticket_code = 'DEMO-00001';
DELETE FROM registrations WHERE participant_id = (SELECT participant_id FROM participants WHERE last_name = 'Демо');
DELETE FROM participants WHERE last_name = 'Демо'
RETURNING participant_id, last_name, first_name;

-- Тексеру: демо-деректер қалмады (нәтиже 0).
SELECT COUNT(*) AS demo_left FROM participants WHERE last_name = 'Демо';

-- Q50. ALTER TABLE №1: participants кестесіне жаңа баған қосу (instagram).
ALTER TABLE participants ADD COLUMN instagram VARCHAR(50);

-- Q51. ALTER TABLE №2: жаңа бағанға CHECK шектеуін қосу — '@' белгісінен басталуы тиіс.
ALTER TABLE participants
ADD CONSTRAINT chk_participants_instagram CHECK (instagram IS NULL OR instagram LIKE '@%');

-- Тексеру: жаңа баған құрылымда пайда болды.
SELECT column_name, data_type, character_maximum_length
FROM information_schema.columns
WHERE table_name = 'participants'
ORDER BY ordinal_position;

-- Q52. ALTER TABLE №3: құрылымды бастапқы күйге қайтару — бағанды алып тастау
--      (онымен бірге CHECK шектеуі де өшеді). ERD-мен сәйкестік сақталады.
ALTER TABLE participants DROP COLUMN instagram;

-- Q53. Демонстрациялық кесте: құру, толтыру және ALTER арқылы өзгерту.
CREATE TABLE event_archive_demo (
    archive_id  SERIAL       PRIMARY KEY,
    event_name  VARCHAR(150) NOT NULL,
    archived_at DATE         NOT NULL
);

INSERT INTO event_archive_demo (event_name, archived_at)
SELECT event_name, DATE '2026-12-01'
FROM events
WHERE status = 'cancelled';

ALTER TABLE event_archive_demo RENAME COLUMN event_name TO title;

SELECT * FROM event_archive_demo ORDER BY archive_id;

-- Q54. DROP TABLE: демонстрациялық кестені толық жою.
--      Міндетті 15 кестенің ешқайсысы өшірілмейді.
DROP TABLE event_archive_demo;

-- Соңғы тексеру: деректер қорында тек 15 міндетті кесте қалды.
SELECT COUNT(*) AS tables_count
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';


-- #####################################################################
-- ###  queries/06_business_analysis.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- queries/06_business_analysis.sql — CASE 18 бизнес-аналитикасы, басшылыққа 10 есеп (Q37–Q46)
-- ---------------------------------------------------------------------
-- Деректер қоры: event_management. Бір сұранысты белгілеп, F5 басыңыз.
-- WITH ... AS (...) — уақытша атаулы нәтиже (CTE): күрделі есепті қадамдарға бөледі.
-- =====================================================================


-- ---------------------------------------------------------------------
-- Аналитикалық есептер
-- ---------------------------------------------------------------------

-- Q37. ЕСЕП 1. Іс-шаралардың рентабельділігі (ROI).
--      Табыс = төленген билеттер + демеушілік; ROI = (табыс - шығыс) / шығыс * 100.
--      Үш CTE әр іс-шара бойынша билет табысын, демеушілікті және шығысты бөлек есептейді.
WITH ticket_rev AS (
    SELECT r.event_id, SUM(p.amount) AS revenue
    FROM payments p
    JOIN tickets t       ON t.ticket_id = p.ticket_id
    JOIN registrations r ON r.registration_id = t.registration_id
    WHERE p.status = 'paid'
    GROUP BY r.event_id
), sponsor_rev AS (
    SELECT event_id, SUM(contribution_amount) AS sponsorship
    FROM event_sponsors GROUP BY event_id
), costs AS (
    SELECT event_id, SUM(amount) AS expenses
    FROM event_expenses GROUP BY event_id
)
SELECT e.event_name,
       COALESCE(tr.revenue, 0)     AS ticket_revenue,
       COALESCE(sr.sponsorship, 0) AS sponsorship,
       c.expenses,
       COALESCE(tr.revenue, 0) + COALESCE(sr.sponsorship, 0) - c.expenses AS profit,
       ROUND(100 * (COALESCE(tr.revenue, 0) + COALESCE(sr.sponsorship, 0) - c.expenses) / c.expenses, 1) AS roi_percent
FROM events e
JOIN costs c            ON c.event_id  = e.event_id
LEFT JOIN ticket_rev tr ON tr.event_id = e.event_id
LEFT JOIN sponsor_rev sr ON sr.event_id = e.event_id
WHERE e.status = 'completed'
ORDER BY roi_percent DESC, e.event_name;

-- Q38. ЕСЕП 2. Билеттер сатылымының динамикасы (айлар бойынша).
--      TO_CHAR(күн, 'YYYY-MM') — күнді "жыл-ай" мәтініне айналдырады.
SELECT TO_CHAR(p.payment_date, 'YYYY-MM') AS sale_month,
       COUNT(*)                           AS tickets_paid,
       SUM(p.amount)                      AS revenue
FROM payments p
WHERE p.status = 'paid'
GROUP BY sale_month
ORDER BY sale_month;

-- Q39. ЕСЕП 3. Демеушілердің үлесі (жалпы демеушілік қаржыдағы %).
SELECT s.company_name,
       s.industry,
       SUM(es.contribution_amount) AS total_contribution,
       ROUND(100 * SUM(es.contribution_amount) / (SELECT SUM(contribution_amount) FROM event_sponsors), 1) AS share_percent
FROM event_sponsors es
JOIN sponsors s ON s.sponsor_id = es.sponsor_id
GROUP BY s.sponsor_id, s.company_name, s.industry
ORDER BY total_contribution DESC, s.company_name
LIMIT 10;

-- Q40. ЕСЕП 4. Санаттар бойынша қаржылық нәтиже (табыс, шығыс, пайда).
WITH ev AS (
    SELECT e.event_id, e.category_id,
           (SELECT COALESCE(SUM(p.amount), 0) FROM payments p
              JOIN tickets t ON t.ticket_id = p.ticket_id
              JOIN registrations r ON r.registration_id = t.registration_id
             WHERE r.event_id = e.event_id AND p.status = 'paid')                         AS ticket_revenue,
           (SELECT COALESCE(SUM(contribution_amount), 0) FROM event_sponsors es WHERE es.event_id = e.event_id) AS sponsorship,
           (SELECT COALESCE(SUM(amount), 0) FROM event_expenses x WHERE x.event_id = e.event_id)            AS expenses
    FROM events e
)
SELECT c.category_name,
       COUNT(*)                      AS events,
       SUM(ev.ticket_revenue)        AS ticket_revenue,
       SUM(ev.sponsorship)           AS sponsorship,
       SUM(ev.expenses)              AS expenses,
       SUM(ev.ticket_revenue + ev.sponsorship - ev.expenses) AS profit
FROM ev
JOIN event_categories c ON c.category_id = ev.category_id
GROUP BY c.category_name
ORDER BY profit DESC, c.category_name;

-- Q41. ЕСЕП 5. Өткізу орындары бойынша залдардың толуы.
--      1-қадам (CTE ev): әр өткен іс-шара үшін сатылған билет пен зал сыйымдылығы.
--      2-қадам: ғимарат бойынша қосып, толу пайызын есептейміз.
WITH ev AS (
    SELECT e.event_id, h.venue_id, h.capacity, COUNT(t.ticket_id) AS sold
    FROM events e
    JOIN halls h ON h.hall_id = e.hall_id
    LEFT JOIN registrations r ON r.event_id = e.event_id AND r.status <> 'cancelled'
    LEFT JOIN tickets t       ON t.registration_id = r.registration_id
    WHERE e.status = 'completed'
    GROUP BY e.event_id, h.venue_id, h.capacity
)
SELECT v.venue_name,
       v.city,
       COUNT(*)          AS events,
       SUM(ev.sold)      AS tickets_sold,
       SUM(ev.capacity)  AS seats_offered,
       ROUND(100.0 * SUM(ev.sold) / SUM(ev.capacity), 1) AS fill_percent
FROM ev
JOIN venues v ON v.venue_id = ev.venue_id
GROUP BY v.venue_id, v.venue_name, v.city
ORDER BY fill_percent DESC, v.venue_name;

-- Q42. ЕСЕП 6. Ең көп қатысушы жиналған 10 іс-шара және олардың бағасы.
SELECT e.event_name,
       c.category_name,
       COUNT(r.registration_id)  AS attended,
       ROUND(AVG(f.rating), 2)   AS avg_rating
FROM events e
JOIN event_categories c ON c.category_id = e.category_id
JOIN registrations r    ON r.event_id = e.event_id AND r.status = 'attended'
LEFT JOIN feedback f    ON f.registration_id = r.registration_id
GROUP BY e.event_id, e.event_name, c.category_name
ORDER BY attended DESC, avg_rating DESC NULLS LAST, e.event_name
LIMIT 10;

-- Q43. ЕСЕП 7. Шығыстарды бақылау: бюджет пен нақты шығыс (бюджеттен асқандар жоғарыда).
SELECT e.event_name,
       e.budget,
       SUM(x.amount)                                    AS actual_expenses,
       SUM(x.amount) - e.budget                         AS difference,
       ROUND(100 * SUM(x.amount) / e.budget, 1)         AS budget_used_percent
FROM events e
JOIN event_expenses x ON x.event_id = e.event_id
WHERE e.status = 'completed'
GROUP BY e.event_id, e.event_name, e.budget
ORDER BY budget_used_percent DESC, e.event_name
LIMIT 15;

-- Q44. ЕСЕП 8. Қызметкерлердің жүктемесі (өткен іс-шаралардағы жұмыс сағаты).
SELECT em.last_name || ' ' || em.first_name AS employee,
       em.position,
       COUNT(s.event_id)                    AS events,
       COALESCE(SUM(s.hours_worked), 0)     AS total_hours
FROM employees em
LEFT JOIN event_staff s ON s.employee_id = em.employee_id
GROUP BY em.employee_id, em.last_name, em.first_name, em.position
ORDER BY total_hours DESC, employee
LIMIT 15;

-- Q45. ЕСЕП 9. Санаттар бойынша келмеу (no-show) және бас тарту пайызы.
SELECT c.category_name,
       COUNT(*) AS attendee_registrations,
       ROUND(100.0 * SUM(CASE WHEN r.status = 'no_show'   THEN 1 ELSE 0 END) / COUNT(*), 1) AS no_show_percent,
       ROUND(100.0 * SUM(CASE WHEN r.status = 'cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancel_percent
FROM registrations r
JOIN events e           ON e.event_id = r.event_id
JOIN event_categories c ON c.category_id = e.category_id
WHERE r.role = 'attendee' AND e.status = 'completed'
GROUP BY c.category_name
ORDER BY no_show_percent DESC, c.category_name;

-- Q46. ЕСЕП 10. Билет түрлері бойынша сатылым құрылымы (табыстағы үлесі).
SELECT tt.type_name,
       COUNT(*)      AS tickets_paid,
       SUM(p.amount) AS revenue,
       ROUND(100 * SUM(p.amount) / (SELECT SUM(amount) FROM payments WHERE status = 'paid'), 1) AS revenue_share_percent
FROM payments p
JOIN tickets t       ON t.ticket_id = p.ticket_id
JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
WHERE p.status = 'paid'
GROUP BY tt.type_name
ORDER BY revenue DESC, tt.type_name;


-- #####################################################################
-- ###  database/04_validation.sql
-- #####################################################################

-- =====================================================================
-- CASE 18 — EVENT MANAGEMENT SYSTEM
-- database/04_validation.sql — деректер қорын тексеру (validation)
-- Реті: 01 -> 02 -> 03 файлдарынан кейін орындалады.
-- Әр логикалық тексеруде "қате жолдар" саны есептеледі — 0 болуы тиіс.
-- =====================================================================

-- V1. 15 міндетті кестенің жолдар саны.
SELECT 'event_categories' AS table_name, COUNT(*) AS row_count FROM event_categories
UNION ALL SELECT 'venues', COUNT(*) FROM venues
UNION ALL SELECT 'halls', COUNT(*) FROM halls
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'events', COUNT(*) FROM events
UNION ALL SELECT 'ticket_types', COUNT(*) FROM ticket_types
UNION ALL SELECT 'participants', COUNT(*) FROM participants
UNION ALL SELECT 'registrations', COUNT(*) FROM registrations
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'sponsors', COUNT(*) FROM sponsors
UNION ALL SELECT 'event_sponsors', COUNT(*) FROM event_sponsors
UNION ALL SELECT 'event_expenses', COUNT(*) FROM event_expenses
UNION ALL SELECT 'event_staff', COUNT(*) FROM event_staff
UNION ALL SELECT 'feedback', COUNT(*) FROM feedback;

-- V2. Әр кестенің PRIMARY KEY-і (15 жол).
SELECT tc.table_name, kcu.column_name AS primary_key
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
     ON kcu.constraint_name = tc.constraint_name AND kcu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'PRIMARY KEY' AND tc.table_schema = 'public'
ORDER BY tc.table_name;

-- V3. Барлық FOREIGN KEY байланыстары.
SELECT tc.table_name                     AS child_table,
       STRING_AGG(kcu.column_name, ', ') AS fk_columns,
       ccu.table_name                    AS parent_table,
       tc.constraint_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
     ON kcu.constraint_name = tc.constraint_name AND kcu.table_schema = tc.table_schema
JOIN (SELECT DISTINCT constraint_name, table_name, constraint_schema
      FROM information_schema.constraint_column_usage) ccu
     ON ccu.constraint_name = tc.constraint_name AND ccu.constraint_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' AND tc.table_schema = 'public'
GROUP BY tc.table_name, ccu.table_name, tc.constraint_name
ORDER BY child_table, parent_table;

-- V4. Шектеулер саны түрлері бойынша.
SELECT constraint_type, COUNT(*) AS constraints
FROM information_schema.table_constraints
WHERE table_schema = 'public' AND constraint_name NOT LIKE '%_not_null'
GROUP BY constraint_type
ORDER BY constraint_type;

-- V5. Логикалық тексерулер (violations = 0 болуы тиіс).
SELECT '01. Билет басқа іс-шараның билет түрінен сатылған' AS check_name, COUNT(*) AS violations
FROM tickets t
JOIN registrations r ON r.registration_id = t.registration_id
JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
WHERE tt.event_id <> r.event_id
UNION ALL
SELECT '02. Спикерге немесе волонтерге билет сатылған', COUNT(*)
FROM tickets t JOIN registrations r ON r.registration_id = t.registration_id
WHERE r.role <> 'attendee'
UNION ALL
SELECT '03. Сатылған билеттер залдың орын санынан көп', COUNT(*)
FROM (SELECT e.event_id FROM events e
      JOIN halls h ON h.hall_id = e.hall_id
      JOIN registrations r ON r.event_id = e.event_id AND r.status <> 'cancelled'
      JOIN tickets t ON t.registration_id = r.registration_id
      GROUP BY e.event_id, h.capacity HAVING COUNT(*) > h.capacity) x
UNION ALL
SELECT '04. Билет түрі quantity_available-тан көп сатылған', COUNT(*)
FROM (SELECT tt.ticket_type_id FROM ticket_types tt JOIN tickets t ON t.ticket_type_id = tt.ticket_type_id
      GROUP BY tt.ticket_type_id, tt.quantity_available HAVING COUNT(*) > tt.quantity_available) x
UNION ALL
SELECT '05. Төлем сомасы билет бағасына тең емес', COUNT(*)
FROM payments p JOIN tickets t ON t.ticket_id = p.ticket_id
WHERE p.amount <> t.price_paid
UNION ALL
SELECT '06. Төлем статусы тіркелу статусына сәйкес емес', COUNT(*)
FROM payments p
JOIN tickets t ON t.ticket_id = p.ticket_id
JOIN registrations r ON r.registration_id = t.registration_id
WHERE (p.status = 'refunded') <> (r.status = 'cancelled')
UNION ALL
SELECT '07. Іс-шараға қатыспаған адамның пікірі', COUNT(*)
FROM feedback f JOIN registrations r ON r.registration_id = f.registration_id
WHERE r.status <> 'attended'
UNION ALL
SELECT '08. is_used белгісі қатысуға сәйкес емес', COUNT(*)
FROM tickets t JOIN registrations r ON r.registration_id = t.registration_id
WHERE t.is_used <> (r.status = 'attended')
UNION ALL
SELECT '09. Болдырылмаған іс-шарада белсенді тіркелу', COUNT(*)
FROM registrations r JOIN events e ON e.event_id = r.event_id
WHERE e.status = 'cancelled' AND r.status <> 'cancelled'
UNION ALL
SELECT '10. Болдырылмаған іс-шараға демеушілік', COUNT(*)
FROM event_sponsors es JOIN events e ON e.event_id = es.event_id
WHERE e.status = 'cancelled'
UNION ALL
SELECT '11. Іс-шара басталғаннан кейін тіркелу', COUNT(*)
FROM registrations r JOIN events e ON e.event_id = r.event_id
WHERE r.registration_date > e.start_datetime::DATE
UNION ALL
SELECT '12. Ашық (open) іс-шарада «қатысты/келмеді» статусы', COUNT(*)
FROM registrations r JOIN events e ON e.event_id = r.event_id
WHERE e.status = 'open' AND r.status IN ('attended', 'no_show')
UNION ALL
SELECT '13. Төленген баға билет түрінің бағасынан жоғары', COUNT(*)
FROM tickets t JOIN ticket_types tt ON tt.ticket_type_id = t.ticket_type_id
WHERE t.price_paid > tt.price
UNION ALL
SELECT '14. Менеджер лауазымы Event Manager емес', COUNT(*)
FROM events e JOIN employees em ON em.employee_id = e.manager_id
WHERE em.position <> 'Event Manager'
UNION ALL
SELECT '15. Жұмыстан кеткен қызметкер іс-шараға бекітілген', COUNT(*)
FROM event_staff s JOIN employees em ON em.employee_id = s.employee_id
WHERE em.is_active = FALSE
UNION ALL
SELECT '16. Пікір іс-шара аяқталмай жатып жазылған', COUNT(*)
FROM feedback f
JOIN registrations r ON r.registration_id = f.registration_id
JOIN events e ON e.event_id = r.event_id
WHERE f.submitted_at < e.end_datetime
UNION ALL
SELECT '17. Шығыс іс-шарадан кейін тіркелген', COUNT(*)
FROM event_expenses x JOIN events e ON e.event_id = x.event_id
WHERE x.expense_date > e.start_datetime::DATE
UNION ALL
SELECT '18. Ақылы билеттің төлемі жоқ', COUNT(*)
FROM tickets t
WHERE t.price_paid > 0 AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.ticket_id = t.ticket_id);
