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
