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
