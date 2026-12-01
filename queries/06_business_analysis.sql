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
