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
