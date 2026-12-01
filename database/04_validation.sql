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
