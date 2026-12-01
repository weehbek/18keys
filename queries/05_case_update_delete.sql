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
