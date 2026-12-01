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
