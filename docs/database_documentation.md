# Деректер қорының құжаттамасы (Database Dictionary)

Деректер қоры: `event_management` · PostgreSQL · 15 кесте · 3NF. ER-диаграмма: [erd.png](erd.png) (өңделетін нұсқасы: [erd.drawio](erd.drawio)).

![ERD](erd.png)

## Кестелер тізімі

| № | Кесте | Мақсаты | Жол |
|---|---|---|---|
| 1 | `event_categories` | Іс-шара санаттарының анықтамалығы (концерт, конференция, форум …). | 10 |
| 2 | `venues` | Өткізу орындары (ғимараттар): қала, мекенжай, сыйымдылық, жалдау бағасы. | 12 |
| 3 | `halls` | Ғимараттағы залдар: орын саны, түрі, сахнасы (venues → halls 1:M). | 31 |
| 4 | `employees` | Ұйымдастырушы компанияның қызметкерлері (менеджер, үйлестіруші, техник …). | 30 |
| 5 | `events` | Іс-шаралар: санаты, өтетін залы, менеджері, уақыты, статусы, бюджеті. | 40 |
| 6 | `ticket_types` | Әр іс-шараның билет түрлері мен бағалары (Standard, VIP, Student, Early Bird). | 133 |
| 7 | `participants` | Қатысушылар (клиенттер) — тіркелген адамдар базасы. | 250 |
| 8 | `registrations` | Тіркелу: қатысушы ⇄ іс-шара (M:M), рөлі (тыңдаушы/спикер/волонтер), статусы. | 863 |
| 9 | `tickets` | Сатылған билеттер: билет түрі, жеңілдік, төленген баға, қолданылғаны. | 746 |
| 10 | `payments` | Билет төлемдері және статусы (төленді / күтілуде / қайтарылды). | 746 |
| 11 | `sponsors` | Демеуші компаниялар анықтамалығы. | 25 |
| 12 | `event_sponsors` | Демеушілік келісімдер: іс-шара ⇄ демеуші (M:M), деңгейі, салым сомасы. | 72 |
| 13 | `event_expenses` | Іс-шара шығыстары: түрі, сомасы, күні, жеткізушісі. | 186 |
| 14 | `event_staff` | Қызметкерлерді іс-шараға бекіту: іс-шара ⇄ қызметкер (M:M), рөлі, сағаты. | 155 |
| 15 | `feedback` | Қатысқан адамдардың пікірі мен бағасы (1–5). | 282 |

## Деректер сөздігі

Шектеулер: PK, FK → (database/03_constraints.sql), NOT NULL, UNIQUE, DEFAULT, CHECK.

### 1. `event_categories`

Іс-шара санаттарының анықтамалығы (концерт, конференция, форум …).

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `category_id` | SERIAL | PK | Санаттың нөмірі |
| `category_name` | VARCHAR(50) | NOT NULL, UNIQUE | Санат атауы |
| `description` | TEXT |  | Сипаттамасы |
| `is_active` | BOOLEAN | NOT NULL, DEFAULT true | Қолданыста ма |

### 2. `venues`

Өткізу орындары (ғимараттар): қала, мекенжай, сыйымдылық, жалдау бағасы.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `venue_id` | SERIAL | PK | Орынның нөмірі |
| `venue_name` | VARCHAR(100) | NOT NULL, UNIQUE | Атауы |
| `city` | VARCHAR(50) | NOT NULL | Қала |
| `address` | VARCHAR(150) | NOT NULL | Мекенжайы |
| `total_capacity` | INT | NOT NULL, total_capacity > 0 | Жалпы сыйымдылығы |
| `rent_per_day` | NUMERIC(12,2) | NOT NULL, rent_per_day >= 0 | Тәуліктік жалдау, ₸ |
| `contact_phone` | VARCHAR(20) | NOT NULL, UNIQUE | Байланыс телефоны |

### 3. `halls`

Ғимараттағы залдар: орын саны, түрі, сахнасы (venues → halls 1:M).

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `hall_id` | SERIAL | PK | Залдың нөмірі |
| `venue_id` | INT | FK → venues, NOT NULL | Қай ғимаратта |
| `hall_name` | VARCHAR(60) | NOT NULL | Зал атауы |
| `capacity` | INT | NOT NULL, capacity > 0 | Орын саны |
| `hall_type` | VARCHAR(15) | NOT NULL, hall_type IN ('concert', 'conference', 'exhibition', 'meeting') | concert / conference / exhibition / meeting |
| `has_stage` | BOOLEAN | NOT NULL, DEFAULT false | Сахна бар ма |

### 4. `employees`

Ұйымдастырушы компанияның қызметкерлері (менеджер, үйлестіруші, техник …).

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `employee_id` | SERIAL | PK | Қызметкер нөмірі |
| `last_name` | VARCHAR(50) | NOT NULL | Тегі |
| `first_name` | VARCHAR(50) | NOT NULL | Аты |
| `position` | VARCHAR(30) | NOT NULL, ("position") = ANY ((ARRAY['Event Manager', 'Coordinator', 'Marketing', 'Technician', 'Accountant', 'Security'])) | Лауазымы (6 мән) |
| `phone` | VARCHAR(20) | NOT NULL, UNIQUE | Телефоны |
| `email` | VARCHAR(100) | NOT NULL, UNIQUE | Поштасы |
| `hire_date` | DATE | NOT NULL | Жұмысқа қабылданған күні |
| `salary` | NUMERIC(10,2) | NOT NULL, salary > 0 | Айлығы, ₸ |
| `is_active` | BOOLEAN | NOT NULL, DEFAULT true | Қазір жұмыс істей ме |

### 5. `events`

Іс-шаралар: санаты, өтетін залы, менеджері, уақыты, статусы, бюджеті.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `event_id` | SERIAL | PK | Іс-шара нөмірі |
| `event_name` | VARCHAR(150) | NOT NULL | Атауы |
| `category_id` | INT | FK → event_categories, NOT NULL | Санаты |
| `hall_id` | INT | FK → halls, NOT NULL | Өтетін зал (орнын белгілеу) |
| `manager_id` | INT | FK → employees, NOT NULL | Жауапты менеджер |
| `start_datetime` | TIMESTAMP | NOT NULL | Басталуы |
| `end_datetime` | TIMESTAMP | NOT NULL | Аяқталуы |
| `status` | VARCHAR(10) | NOT NULL, DEFAULT 'planned', status IN ('planned', 'open', 'completed', 'cancelled') | planned / open / completed / cancelled |
| `budget` | NUMERIC(12,2) | NOT NULL, budget >= 0 | Жоспарланған бюджет, ₸ |
| `description` | TEXT |  | Сипаттамасы |

### 6. `ticket_types`

Әр іс-шараның билет түрлері мен бағалары (Standard, VIP, Student, Early Bird).

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `ticket_type_id` | SERIAL | PK | Билет түрінің нөмірі |
| `event_id` | INT | FK → events, NOT NULL | Іс-шара |
| `type_name` | VARCHAR(20) | NOT NULL, type_name IN ('Standard', 'VIP', 'Student', 'Early Bird') | Standard / VIP / Student / Early Bird |
| `price` | NUMERIC(10,2) | NOT NULL, price >= 0 | Бағасы, ₸ |
| `quantity_available` | INT | NOT NULL, quantity_available > 0 | Сатылымға шыққан саны |

### 7. `participants`

Қатысушылар (клиенттер) — тіркелген адамдар базасы.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `participant_id` | SERIAL | PK | Қатысушы нөмірі |
| `last_name` | VARCHAR(50) | NOT NULL | Тегі |
| `first_name` | VARCHAR(50) | NOT NULL | Аты |
| `gender` | CHAR(1) | NOT NULL, gender IN ('M', 'F') | Жынысы M/F |
| `birth_date` | DATE | NOT NULL, (birth_date >= '1940-01-01') AND (birth_date <= '2012-12-31') | Туған күні |
| `phone` | VARCHAR(20) | NOT NULL, UNIQUE | Телефоны |
| `email` | VARCHAR(100) | NOT NULL, UNIQUE | Поштасы |
| `city` | VARCHAR(50) | NOT NULL | Қаласы |
| `registered_at` | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Тіркелген уақыты |

### 8. `registrations`

Тіркелу: қатысушы ⇄ іс-шара (M:M), рөлі (тыңдаушы/спикер/волонтер), статусы.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `registration_id` | SERIAL | PK | Тіркелу нөмірі |
| `event_id` | INT | FK → events, NOT NULL | Іс-шара |
| `participant_id` | INT | FK → participants, NOT NULL | Қатысушы |
| `registration_date` | DATE | NOT NULL, DEFAULT CURRENT_DATE | Тіркелген күні |
| `role` | VARCHAR(10) | NOT NULL, DEFAULT 'attendee', role IN ('attendee', 'speaker', 'volunteer') | attendee / speaker / volunteer |
| `status` | VARCHAR(10) | NOT NULL, DEFAULT 'confirmed', status IN ('confirmed', 'attended', 'no_show', 'cancelled') | confirmed / attended / no_show / cancelled |

### 9. `tickets`

Сатылған билеттер: билет түрі, жеңілдік, төленген баға, қолданылғаны.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `ticket_id` | SERIAL | PK | Билет нөмірі |
| `registration_id` | INT | FK → registrations, NOT NULL, UNIQUE | Тіркелу (бір тіркелуге бір билет) |
| `ticket_type_id` | INT | FK → ticket_types, NOT NULL | Билет түрі |
| `ticket_code` | VARCHAR(20) | NOT NULL, UNIQUE | Билет коды |
| `discount_percent` | SMALLINT | NOT NULL, DEFAULT 0, discount_percent >= 0 AND discount_percent <= 100 | Жеңілдік, % |
| `price_paid` | NUMERIC(10,2) | NOT NULL, price_paid >= 0 | Төленген баға |
| `issued_at` | TIMESTAMP | NOT NULL | Берілген уақыты |
| `is_used` | BOOLEAN | NOT NULL, DEFAULT false | Кіреберісте тексерілді ме |

### 10. `payments`

Билет төлемдері және статусы (төленді / күтілуде / қайтарылды).

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `payment_id` | SERIAL | PK | Төлем нөмірі |
| `ticket_id` | INT | FK → tickets, NOT NULL, UNIQUE | Билет (бір билетке бір төлем) |
| `amount` | NUMERIC(10,2) | NOT NULL, amount > 0 | Сомасы |
| `payment_date` | TIMESTAMP | NOT NULL | Төлем уақыты |
| `payment_method` | VARCHAR(15) | NOT NULL, payment_method IN ('card', 'cash', 'bank_transfer', 'mobile_app') | card / cash / bank_transfer / mobile_app |
| `status` | VARCHAR(10) | NOT NULL, DEFAULT 'paid', status IN ('paid', 'pending', 'refunded') | paid / pending / refunded |

### 11. `sponsors`

Демеуші компаниялар анықтамалығы.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `sponsor_id` | SERIAL | PK | Демеуші нөмірі |
| `company_name` | VARCHAR(100) | NOT NULL, UNIQUE | Компания атауы |
| `industry` | VARCHAR(50) | NOT NULL | Саласы |
| `contact_person` | VARCHAR(100) | NOT NULL | Байланыс тұлғасы |
| `phone` | VARCHAR(20) | NOT NULL, UNIQUE | Телефоны |
| `email` | VARCHAR(100) | NOT NULL, UNIQUE | Поштасы |
| `city` | VARCHAR(50) | NOT NULL | Қаласы |

### 12. `event_sponsors`

Демеушілік келісімдер: іс-шара ⇄ демеуші (M:M), деңгейі, салым сомасы.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `event_sponsor_id` | SERIAL | PK | Келісім нөмірі |
| `event_id` | INT | FK → events, NOT NULL | Іс-шара |
| `sponsor_id` | INT | FK → sponsors, NOT NULL | Демеуші |
| `sponsorship_level` | VARCHAR(10) | NOT NULL, sponsorship_level IN ('Bronze', 'Silver', 'Gold', 'Platinum') | Bronze / Silver / Gold / Platinum |
| `contribution_amount` | NUMERIC(12,2) | NOT NULL, contribution_amount > 0 | Салым сомасы, ₸ |
| `agreement_date` | DATE | NOT NULL | Келісім күні |

### 13. `event_expenses`

Іс-шара шығыстары: түрі, сомасы, күні, жеткізушісі.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `expense_id` | SERIAL | PK | Шығыс нөмірі |
| `event_id` | INT | FK → events, NOT NULL | Іс-шара |
| `expense_category` | VARCHAR(15) | NOT NULL, expense_category IN ('venue', 'catering', 'marketing', 'equipment', 'staff', 'security', 'other') | venue / catering / marketing / equipment / staff / security / other |
| `amount` | NUMERIC(12,2) | NOT NULL, amount > 0 | Сомасы, ₸ |
| `expense_date` | DATE | NOT NULL | Күні |
| `vendor` | VARCHAR(100) |  | Жеткізуші |
| `description` | VARCHAR(200) |  | Сипаттамасы |

### 14. `event_staff`

Қызметкерлерді іс-шараға бекіту: іс-шара ⇄ қызметкер (M:M), рөлі, сағаты.

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `event_staff_id` | SERIAL | PK | Жазба нөмірі |
| `event_id` | INT | FK → events, NOT NULL | Іс-шара |
| `employee_id` | INT | FK → employees, NOT NULL | Қызметкер |
| `staff_role` | VARCHAR(15) | NOT NULL, staff_role IN ('coordinator', 'technician', 'host', 'security', 'registration') | coordinator / technician / host / security / registration |
| `hours_worked` | NUMERIC(5,1) | NOT NULL, DEFAULT 0, hours_worked >= 0 AND (hours_worked <= (24)) | Жұмыс сағаты |

### 15. `feedback`

Қатысқан адамдардың пікірі мен бағасы (1–5).

| Баған | Типі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `feedback_id` | SERIAL | PK | Пікір нөмірі |
| `registration_id` | INT | FK → registrations, NOT NULL, UNIQUE | Тіркелу (тек қатысқандар) |
| `rating` | SMALLINT | NOT NULL, rating >= 1 AND rating <= 5 | Баға 1–5 |
| `comment` | VARCHAR(300) |  | Пікір мәтіні |
| `submitted_at` | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Жазылған уақыты |

## Байланыстар (16 FOREIGN KEY)

| FK | Сілтейтін PK | Байланыс | ON DELETE |
|---|---|---|---|
| `halls.venue_id` | `venues.venue_id` | 1:M | NO ACTION |
| `events.category_id` | `event_categories.category_id` | 1:M | NO ACTION |
| `events.hall_id` | `halls.hall_id` | 1:M | NO ACTION |
| `events.manager_id` | `employees.employee_id` | 1:M | NO ACTION |
| `ticket_types.event_id` | `events.event_id` | 1:M | NO ACTION |
| `registrations.event_id` | `events.event_id` | M:M бөлігі | NO ACTION |
| `registrations.participant_id` | `participants.participant_id` | M:M бөлігі | NO ACTION |
| `tickets.registration_id` | `registrations.registration_id` | 1:1 | NO ACTION |
| `tickets.ticket_type_id` | `ticket_types.ticket_type_id` | 1:M | NO ACTION |
| `payments.ticket_id` | `tickets.ticket_id` | 1:1 | NO ACTION |
| `event_sponsors.event_id` | `events.event_id` | M:M бөлігі | CASCADE |
| `event_sponsors.sponsor_id` | `sponsors.sponsor_id` | M:M бөлігі | NO ACTION |
| `event_expenses.event_id` | `events.event_id` | 1:M | NO ACTION |
| `event_staff.employee_id` | `employees.employee_id` | M:M бөлігі | NO ACTION |
| `event_staff.event_id` | `events.event_id` | M:M бөлігі | CASCADE |
| `feedback.registration_id` | `registrations.registration_id` | 1:1 | NO ACTION |

**M:M:** events ↔ participants (`registrations`), events ↔ sponsors (`event_sponsors`), events ↔ employees (`event_staff`).

**1:1:** `tickets.registration_id`, `payments.ticket_id`, `feedback.registration_id` (UNIQUE FK).

## Нормализация (3NF)

- **1NF:** әр ұяшықта бір мән; демеушілер мен қызметкерлер аралық кестелерде жеке жолдармен.
- **2NF:** барлық кестеде бір бағанды суррогат PK (`SERIAL`).
- **3NF:** `events` қаланы сақтамайды (hall_id → halls → venues); `tickets` іс-шараны сақтамайды (registration_id арқылы); пайда мен ROI есептеледі.
