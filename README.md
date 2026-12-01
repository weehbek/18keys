# Event Management System (Іс-шараларды ұйымдастыру жүйесі)

**CASE 18** · Пән: SQL және деректер қорын басқару · ALT University
Орындаған: **Пернебек Ақбота** (ИС 25-5к) · Тексерген: **Зупар Абдрахман** · Алматы, 2026

Бұл жоба — концерттер, конференциялар, форумдар мен фестивальдар ұйымдастыратын компанияға арналған **PostgreSQL** реляциялық деректер қоры.
Жүйе іс-шараларды, өткізу орындары мен залдарды, қатысушылар мен спикерлерді, билет сатылымы мен төлемдерді, демеушілік келісімдерді,
шығыстарды, қызметкерлерді және пікірлерді бір жерде сақтайды. Аналитикалық SQL сұраныстар басшылыққа іс-шаралардың рентабельділігі (ROI),
билет сатылымының динамикасы және демеушілер үлесі бойынша нақты жауап береді. Барлық деректер ойдан шығарылған.

**15 кесте · 3NF · 16 FK · 3 581 тест жолы · 54 SQL сұраныс · 18 валидациялық тексеру (0 қате)**

## Жоба құрылымы

```
event-management-system/
│
├── README.md
├── run_all_in_one.sql              — барлық SQL код бір файлда (жылдам іске қосу)
│
├── docs/
│   ├── project_brief.md            — жобаның мақсаты, бизнес-сценарий, модульдер
│   ├── database_documentation.md   — 15 кестенің деректер сөздігі, байланыстар, 3NF
│   ├── erd.png                     — ER-диаграмма
│   ├── erd.drawio                  — ER-диаграмманың өңделетін нұсқасы (draw.io)
│   ├── technical_documentation.docx/.pdf — техникалық есеп (қазақ тілінде)
│   └── final_report.pdf            — қорытынды бизнес-есеп (графиктер, 10 қорытынды, ұсыныстар)
│
├── database/
│   ├── 01_create_tables.sql        — CREATE TABLE (PK, NOT NULL, UNIQUE, DEFAULT)
│   ├── 02_insert_data.sql          — тестілік деректер (INSERT INTO)
│   ├── 03_constraints.sql          — ALTER TABLE: 16 FOREIGN KEY, 28 CHECK, индекстер
│   └── 04_validation.sql           — деректер мен құрылымды тексеру
│
├── queries/
│   ├── 01_basic_queries.sql        — Q01–Q04: SELECT, DISTINCT, BETWEEN, IN, LIKE
│   ├── 02_filtering.sql            — Q05–Q08: AND, OR, NOT, көп шартты сүзу, LIMIT
│   ├── 03_aggregation.sql          — Q09–Q23: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
│   ├── 04_joins.sql                — Q24–Q31: INNER, LEFT, RIGHT, FULL OUTER JOIN, UNION
│   ├── 05_case_update_delete.sql   — Q32–Q36: CASE WHEN; Q47–Q54: UPDATE, DELETE, ALTER, DROP
│   └── 06_business_analysis.sql    — Q37–Q46: ROI, сатылым динамикасы, демеушілер үлесі т.б.
│
├── results/
│   ├── query_results/              — әр сұраныстың нақты нәтижесі: Qxx.csv және Qxx.png
│   ├── execution_screenshots.pdf   — барлық сұраныстың коды + нәтижесі
│   └── analysis_summary.md         — аналитикалық қорытынды есеп
│
└── presentation/
    ├── final_presentation.pptx/.pdf — 10 слайдты презентация
    └── defense_kz.pdf               — қорғауға дайындық: сөз, 30 сұрақ, 10 практикалық тапсырма
```

## Іске қосу (pgAdmin 4)

1. **postgres** базасын таңдап → **Tools → Query Tool** → мына командаға **F5**:
   ```sql
   CREATE DATABASE event_management WITH ENCODING = 'UTF8';
   ```
   Содан кейін **Databases → Refresh**.
2. **event_management** базасын таңдап → **Tools → Query Tool**. Файлдарды **File → Open** арқылы ашып, кезекпен **F5**:
   1. `database/01_create_tables.sql` — 15 кесте құрылады;
   2. `database/02_insert_data.sql` — тест деректері (соңында 15 кестенің жолдар саны шығады);
   3. `database/03_constraints.sql` — FK және CHECK қосылады (соңында: PK 15, FK 16, UNIQUE 20, CHECK 28);
   4. `database/04_validation.sql` — тексеру (V5 нәтижесінде барлық 18 жолда `violations = 0`).
3. `queries/` папкасындағы файлдарды ашып, керекті сұранысты **белгілеп** F5 басыңыз.

**Жылдам нұсқа:** 1-қадамнан кейін `event_management` базасында `run_all_in_one.sql` файлын ашып, бір рет F5.

**Қайта орнату:** `01 → 02 → 03` файлдарын қайта орындаңыз. `03` файлын жеке қайта іске қоспаңыз — шектеулер бұрыннан бар болады.

## Кестелер

| Топ | Кестелер |
|---|---|
| Анықтамалықтар | `event_categories`, `venues`, `halls`, `sponsors` |
| Адамдар | `participants`, `employees` |
| Іс-шара | `events`, `ticket_types` |
| M:M аралық кестелер | `registrations`, `event_sponsors`, `event_staff` |
| Сату және қаржы | `tickets`, `payments`, `event_expenses`, `feedback` |

Толығырақ: [docs/database_documentation.md](docs/database_documentation.md) · ER-диаграмма: [docs/erd.png](docs/erd.png)

## Негізгі нәтижелер

- Табыс: демеушілік **135.75 млн ₸**, билет **11.04 млн ₸**; шығыстар 99.55 млн ₸ (Q10).
- 32 өткен іс-шараның **19-ы рентабельді**, 13-і шығынды; ең жоғары ROI — Agro Investment Forum (303.5%) (Q37).
- Ең пайдалы санат — Форум (10.11 млн ₸), шығынды — Фестиваль (−3.94 млн ₸) (Q40).
- Үш ірі демеушінің үлесі — 36.8% (Q39); залдардың толуы 4.3–21.8% (Q41).
- Қатысушылардың орташа бағасы — **4.11 / 5** (Q11).

Толық талдау: [results/analysis_summary.md](results/analysis_summary.md) · [docs/final_report.pdf](docs/final_report.pdf)

## Бағалау критерийлеріне сәйкестік (100 балл)

| № | Критерий (балл) | Қайда |
|---|---|---|
| 1 | Бизнес-сценарийді түсіну (5) | docs/project_brief.md; docs/technical_documentation (1–2-бөлім) |
| 2 | Деректер қорын жобалау, 3NF (15) | database/01_create_tables.sql; docs/database_documentation.md |
| 3 | Байланыстар және ERD (10) | database/03_constraints.sql (16 FK); docs/erd.png, docs/erd.drawio |
| 4 | Тестілік деректер (10) | database/02_insert_data.sql; database/04_validation.sql (18 тексеру = 0) |
| 5 | SELECT және сүзу (10) | queries/01_basic_queries.sql, queries/02_filtering.sql (Q01–Q08) |
| 6 | Агрегаттау, GROUP BY, HAVING (15) | queries/03_aggregation.sql (Q09–Q23; WHERE + HAVING: Q20, Q22, Q23) |
| 7 | JOIN түрлері (15) | queries/04_joins.sql (INNER Q24, LEFT Q25, RIGHT Q26, FULL Q27, UNION Q28, 3+ кесте Q29–Q31) |
| 8 | CASE логикасы (5) | queries/05_case_update_delete.sql (Q32–Q36) |
| 9 | UPDATE, DELETE, ALTER, DROP (5) | queries/05_case_update_delete.sql (Q47–Q54) |
| 10 | Аналитикалық қорытынды (5) | queries/06_business_analysis.sql; results/analysis_summary.md; docs/final_report.pdf |
| 11 | Жобаны қорғау (5) | presentation/final_presentation.pptx/.pdf; presentation/defense_kz.pdf |

CASE 18 міндетті аналитикасы: іс-шара рентабельділігі (ROI) — **Q37**, билеттер сатылымының динамикасы — **Q38**, демеушілер үлесі — **Q39**.

## Тексерулер

- Нөлден орнату (PostgreSQL 18.6): `01 → 02 → 03 → queries → 04_validation` және `run_all_in_one.sql` — қатесіз.
- Нөлден қайта орнатқанда барлық сұраныстардың нәтижелері бірдей (ORDER BY бірмәнді).
- `results/query_results/` ішіндегі CSV және суреттер — сұраныстарды нақты орындау нәтижесі. Суреттер pgAdmin терезесінің скриншоты емес,
  нақты нәтижеден жасалған; pgAdmin скриншоттарын алу нұсқаулығы `results/execution_screenshots.pdf` бірінші бетінде.
- `05_case_update_delete.sql` 2-бөлімін қайта іске қосқанда демо-қатысушының `participant_id` мәні өседі — бұл SERIAL-дың қалыпты әрекеті.
