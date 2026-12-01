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
