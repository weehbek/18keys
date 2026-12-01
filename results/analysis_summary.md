# Аналитикалық қорытынды есеп (Event Management System)

Барлық сандар `event_management` деректер қорында (PostgreSQL 18.6) `queries/` файлдарын нақты орындау нәтижесі. Әр сұраныстың толық нәтижесі — `query_results/` папкасында (CSV + сурет).

## Негізгі көрсеткіштер

| Көрсеткіш | Мәні | Сұраныс |
|---|---|---|
| Іс-шаралар / өткені / тіркелулер | 40 / 32 / 863 | Q09, Q13 |
| Билет табысы | 11.04 млн ₸ | Q10 |
| Демеушілік | 135.75 млн ₸ | Q10 |
| Шығыстар | 99.55 млн ₸ | Q10 |
| Пайда | 47.24 млн ₸ | Q10 |
| Рентабельді / шығынды | 19 / 13 | Q37 |
| Орташа баға | 4.11 / 5 | Q11 |

## CASE 18 аналитикалық есептері

### 1. Іс-шаралардың рентабельділігі — ROI (Q37)

| event_name | ticket_revenue | sponsorship | expenses | profit | roi_percent |
|---|---|---|---|---|---|
| Agro Investment Forum | 427800.00 | 14500000.00 | 3700000.00 | 11227800.00 | 303.5 |
| Tech Steppe Conference 2026 | 621000.00 | 7300000.00 | 2000000.00 | 5921000.00 | 296.1 |
| GameDev Jam | 149760.00 | 8250000.00 | 2420000.00 | 5979760.00 | 247.1 |
| «Ақан сері» қойылымы | 184800.00 | 7900000.00 | 2410000.00 | 5674800.00 | 235.5 |
| SMM және маркетинг семинары | 35200.00 | 6000000.00 | 2140000.00 | 3895200.00 | 182.0 |
| Build Expo Kazakhstan | 89700.00 | 5850000.00 | 2250000.00 | 3689700.00 | 164.0 |
| FinTech Hackathon | 60000.00 | 4050000.00 | 1630000.00 | 2480000.00 | 152.1 |
| Jazz Evening Astana | 417900.00 | 8600000.00 | 3880000.00 | 5137900.00 | 132.4 |
| Дала үні этно-концерті | 613700.00 | 7050000.00 | 3360000.00 | 4303700.00 | 128.1 |
| Шахмат турнирі | 275400.00 | 4400000.00 | 2300000.00 | 2375400.00 | 103.3 |

_…барлығы 32 жол — [Q37.csv](query_results/Q37.csv)_

### 2. Билеттер сатылымының динамикасы (Q38)

| sale_month | tickets_paid | revenue |
|---|---|---|
| 2025-11 | 7 | 133200.00 |
| 2025-12 | 44 | 1066100.00 |
| 2026-01 | 51 | 944450.00 |
| 2026-02 | 43 | 718000.00 |
| 2026-03 | 64 | 1134850.00 |
| 2026-04 | 42 | 539920.00 |
| 2026-05 | 58 | 872250.00 |
| 2026-06 | 71 | 1360000.00 |
| 2026-07 | 63 | 1060920.00 |
| 2026-08 | 67 | 1390740.00 |
| 2026-09 | 46 | 635400.00 |
| 2026-10 | 25 | 392900.00 |
| 2026-11 | 11 | 266500.00 |
| 2026-12 | 13 | 463500.00 |
| 2027-01 | 4 | 63900.00 |

### 3. Демеушілер үлесі (Q39)

| company_name | industry | total_contribution | share_percent |
|---|---|---|---|
| Ulytau Mining | Тау-кен | 19050000.00 | 14.0 |
| Zhasyl Agro | Агроөнеркәсіп | 18200000.00 | 13.4 |
| Samruk Build | Құрылыс | 12700000.00 | 9.4 |
| Kazakh Coffee Co | Тамақ өнеркәсібі | 12450000.00 | 9.2 |
| Nomad Foods | Тамақ өнеркәсібі | 12200000.00 | 9.0 |
| Altai Tourism | Туризм | 11550000.00 | 8.5 |
| Tulpar Logistics | Логистика | 9300000.00 | 6.9 |
| Steppe Bank | Қаржы | 7900000.00 | 5.8 |
| Jibek Textile | Тоқыма | 7150000.00 | 5.3 |
| Қазақ Телеком Плюс | Телекоммуникация | 6000000.00 | 4.4 |

### 4. Санаттар бойынша қаржылық нәтиже (Q40)

| category_name | events | ticket_revenue | sponsorship | expenses | profit |
|---|---|---|---|---|---|
| Форум | 5 | 2784000.00 | 27600000.00 | 20270000.00 | 10114000.00 |
| Конференция | 5 | 2374740.00 | 16950000.00 | 9290000.00 | 10034740.00 |
| Концерт | 5 | 2494600.00 | 28150000.00 | 20860000.00 | 9784600.00 |
| Театр қойылымы | 3 | 500000.00 | 15400000.00 | 7080000.00 | 8820000.00 |
| Хакатон | 3 | 301760.00 | 12900000.00 | 7090000.00 | 6111760.00 |
| Көрме | 4 | 220740.00 | 8850000.00 | 6200000.00 | 2870740.00 |
| Спорттық іс-шара | 4 | 405000.00 | 5600000.00 | 4433333.00 | 1571667.00 |
| Семинар | 3 | 388200.00 | 7150000.00 | 6080000.00 | 1458200.00 |
| Бизнес-тренинг | 4 | 1108750.00 | 8300000.00 | 9000000.00 | 408750.00 |
| Фестиваль | 4 | 464840.00 | 4850000.00 | 9250000.00 | -3935160.00 |

### 5. Залдардың толуы (Q41)

| venue_name | city | events | tickets_sold | seats_offered | fill_percent |
|---|---|---|---|---|---|
| Тянь-Шань Loft | Алматы | 2 | 37 | 170 | 21.8 |
| Сарыарқа Форум | Астана | 2 | 40 | 320 | 12.5 |
| Қарағанды Арена Холл | Қарағанды | 4 | 74 | 620 | 11.9 |
| Жетісу Экспо | Алматы | 8 | 143 | 1370 | 10.4 |
| Байтерек Холл | Астана | 3 | 50 | 490 | 10.2 |
| Есіл Event Center | Астана | 4 | 91 | 1050 | 8.7 |
| Медеу Арт-Орталығы | Алматы | 3 | 46 | 540 | 8.5 |
| Шымкент Сити Холл | Шымкент | 3 | 55 | 780 | 7.1 |
| Нұрлы Жол Коворкинг | Астана | 1 | 10 | 180 | 5.6 |
| Алатау Конгресс-холл | Алматы | 2 | 25 | 580 | 4.3 |

### 6. Ең көп қатысушы жиналған іс-шаралар (Q42)

| event_name | category_name | attended | avg_rating |
|---|---|---|---|
| Көктем этнофестивалі | Фестиваль | 29 | 4.12 |
| Классикалық музыка кеші | Концерт | 28 | 4.75 |
| Qazaq Startup Forum | Форум | 27 | 4.36 |
| Дала үні этно-концерті | Концерт | 25 | 4.23 |
| AI in Business Conference | Конференция | 24 | 4.40 |
| HR Conference Central Asia | Конференция | 24 | 3.08 |
| Python үшін семинар | Семинар | 23 | 4.29 |
| Шахмат турнирі | Спорттық іс-шара | 23 | 4.11 |
| Kids Science Festival | Фестиваль | 23 | 4.09 |
| Сату шеберлігі тренингі | Бизнес-тренинг | 23 | 3.11 |

### 7. Бюджет пен нақты шығыс (Q43)

| event_name | budget | actual_expenses | difference | budget_used_percent |
|---|---|---|---|---|
| Qazaq Startup Forum | 3100000.00 | 5410000.00 | 2310000.00 | 174.5 |
| Тұрақты даму форумы | 3700000.00 | 4920000.00 | 1220000.00 | 133.0 |
| Jazz Evening Astana | 3400000.00 | 3880000.00 | 480000.00 | 114.1 |
| Women in Business Forum | 5000000.00 | 4720000.00 | -280000.00 | 94.4 |
| Дала үні этно-концерті | 3600000.00 | 3360000.00 | -240000.00 | 93.3 |
| Rock Night Karaganda | 7400000.00 | 6280000.00 | -1120000.00 | 84.9 |
| Көшбасшылық тренингі | 3100000.00 | 2580000.00 | -520000.00 | 83.2 |
| Классикалық музыка кеші | 5600000.00 | 4480000.00 | -1120000.00 | 80.0 |
| Python үшін семинар | 3100000.00 | 2450000.00 | -650000.00 | 79.0 |
| «Абай жолы» қойылымы | 4800000.00 | 3610000.00 | -1190000.00 | 75.2 |

_…барлығы 15 жол — [Q43.csv](query_results/Q43.csv)_

### 8. Қызметкерлер жүктемесі (Q44)

| employee | position | events | total_hours |
|---|---|---|---|
| Аманова Әсем | Event Manager | 10 | 105.0 |
| Хамитов Темірлан | Event Manager | 11 | 83.0 |
| Әбенов Алдияр | Coordinator | 7 | 82.0 |
| Әлиева Айзере | Event Manager | 11 | 82.0 |
| Сейітов Бауыржан | Marketing | 7 | 70.0 |
| Сәрсенбаева Жұлдыз | Event Manager | 6 | 65.0 |
| Рахымов Ақжол | Technician | 3 | 61.0 |
| Жұмабаев Әлібек | Event Manager | 7 | 59.0 |
| Жұмабаева Жұлдыз | Marketing | 7 | 53.0 |
| Мұратова Айдана | Event Manager | 7 | 53.0 |

_…барлығы 15 жол — [Q44.csv](query_results/Q44.csv)_

### 9. Келмеу және бас тарту (Q45)

| category_name | attendee_registrations | no_show_percent | cancel_percent |
|---|---|---|---|
| Семинар | 37 | 13.5 | 8.1 |
| Көрме | 49 | 12.2 | 10.2 |
| Форум | 84 | 11.9 | 10.7 |
| Бизнес-тренинг | 55 | 10.9 | 5.5 |
| Концерт | 104 | 9.6 | 5.8 |
| Театр қойылымы | 43 | 9.3 | 4.7 |
| Спорттық іс-шара | 45 | 8.9 | 4.4 |
| Конференция | 82 | 7.3 | 9.8 |
| Фестиваль | 77 | 5.2 | 3.9 |
| Хакатон | 36 | 2.8 | 0.0 |

### 10. Билет түрлері бойынша табыс (Q46)

| type_name | tickets_paid | revenue | revenue_share_percent |
|---|---|---|---|
| Standard | 368 | 6177200.00 | 55.9 |
| VIP | 76 | 3228900.00 | 29.2 |
| Student | 118 | 967250.00 | 8.8 |
| Early Bird | 47 | 669280.00 | 6.1 |

## 10 бизнес-қорытынды

1. Іс-шаралардың негізгі табыс көзі — демеушілік: 135.75 млн ₸, ал билеттен түскен табыс тек 11.04 млн ₸ (жалпы табыстың 7.5%-ы). Компания демеушілерге қатты тәуелді (Q10).
2. 32 өткен іс-шараның 19-і рентабельді (ROI ≥ 0), 13-і шығынды. Ең жоғары ROI — «Agro Investment Forum» (303.5%), ең төмені — «Көшбасшылық тренингі» (-86.7%) (Q37).
3. Санаттар бойынша ең пайдалы — Форум (10.11 млн ₸ пайда) және Конференция (10.03 млн ₸); ең шығынды — Фестиваль (-3.94 млн ₸) (Q40).
4. Демеушілік шоғырланған: үш ірі демеуші (Ulytau Mining, Zhasyl Agro, Samruk Build) жалпы демеушілік қаржының 36.8%-ын береді; 6 іс-шараның бірде-бір демеушісі болмады (Q25, Q39).
5. Билет сатылымы маусымдық: ең көп түсім — 2026-08 (1.39 млн ₸, 67 билет), ең азы — 2026-11 (0.27 млн ₸) — 2026 жылдың толық айлары ішінде (Q38).
6. Табыс құрылымында Standard билеттері 55.9%, VIP — 29.2% құрайды; ақылы билеттің орташа бағасы — 17 508 ₸ (Q11, Q46).
7. Залдарды толтыру төмен: ең жақсы көрсеткіш — Тянь-Шань Loft (21.8%), ең төмені — Алатау Конгресс-холл (4.3%). Іс-шаралар қажетінен үлкен залдарда өтеді (Q33, Q41).
8. Төлемдер: 609 төленді, 123 қайтарылды (1.60 млн ₸), 14 күтілуде. Келмеу (no-show) ең жоғары — Семинар санатында (13.5%) (Q34, Q45).
9. Шығыстардың ең үлкен бабы — жабдық (20.8%) және персонал (17.8%); 3 іс-шара бюджеттен асып кетті, ең көп асқаны — «Qazaq Startup Forum» (174.5%) (Q17, Q43).
10. Қатысушылардың орташа бағасы — 4.11/5; 21 тұрақты қатысушы 5 және одан көп іс-шараға келген. Ең жоғары оң пікір — Семинар (89.5%), ең төмені — Бизнес-тренинг (60.0%) (Q11, Q20, Q36).

## Басшылыққа ұсыныстар

1. **Табыс көздерін әртараптандыру.** Билет табысының үлесін арттыру: Early Bird және топтық билеттер, VIP-пакеттер (кездесу, мерч), онлайн-трансляцияға ақылы қолжетімділік.
2. **Шығынды іс-шараларды қайта қарау.** ROI теріс іс-шаралар үшін бюджетті алдын ала бекіту, шығынды форматтарды (санаттарды) қысқарту немесе бағасын өзгерту; Q37 есебін әр іс-шарадан кейін талдау.
3. **Демеушілер портфелін кеңейту.** Үш ірі демеушіге тәуелділікті азайту: салалар бойынша жаңа серіктестер, ұзақ мерзімді жылдық пакеттер; демеушісі жоқ іс-шараларға арнайы ұсыныс.
4. **Зал таңдауды оңтайландыру.** Күтілетін қатысушы санына сай кішірек залдарды жалға алу — жалдау шығыны азаяды, толу пайызы өседі (Q33, Q41).
5. **Бюджет бақылауы.** Шығыс бюджеттің 90%-ына жеткенде менеджерге автоматты ескерту; жабдық және персонал шығыстарына бірнеше жеткізушіден баға сұрату.
6. **No-show-ды азайту.** Іс-шара алдында 24 сағат бұрын еске салу, қайтарылмайтын билет тарифтері, келмегендерге келесі іс-шараға шектеулі жеңілдік.
7. **Сатылым күнтізбесін жоспарлау.** Сатылым әлсіз айларда жарнаманы күшейту, ірі іс-шараларды сұраныс жоғары маусымға қою (Q38).
8. **Сапаны бақылау.** Орташа бағасы 4.0-тен төмен санаттарға пікірлер негізінде жақсарту жоспары; пікір қалдыру үлесін арттыру (QR-сауалнама).
9. **Тұрақты қатысушыларды ынталандыру.** 5+ іс-шараға келгендерге лоялдық бағдарламасы: жеңілдік, жабық іс-шаралар, ерте қолжетімділік (Q20).
10. **Деректерге негізделген басқару.** Q37–Q46 есептерін ай сайынғы басшылық панеліне айналдыру, іс-шара аяқталғаннан кейін 7 күн ішінде қаржылық есепті жабу.

## Барлық сұраныстардың нәтижелері

| № | Файл | Мақсаты | Жол / статус | Нәтиже |
|---|---|---|---|---|
| Q01 | queries/01_basic_queries.sql | DISTINCT: қатысушылар келген қайталанбайтын қалалар тізімі. | 5 | [Q01.csv](query_results/Q01.csv) · [Q01.png](query_results/Q01.png) |
| Q02 | queries/01_basic_queries.sql | BETWEEN: 2026 жылдың көктемінде (наурыз–мамыр) өткен іс-шаралар. | 11 | [Q02.csv](query_results/Q02.csv) · [Q02.png](query_results/Q02.png) |
| Q03 | queries/01_basic_queries.sql | IN: IT, қаржы және телекоммуникация саласындағы демеушілер. | 4 | [Q03.csv](query_results/Q03.csv) · [Q03.png](query_results/Q03.png) |
| Q04 | queries/01_basic_queries.sql | LIKE: атауында "Forum" немесе "форум" сөзі бар іс-шаралар | 5 | [Q04.csv](query_results/Q04.csv) · [Q04.png](query_results/Q04.png) |
| Q05 | queries/02_filtering.sql | Көп шарт (AND + OR): қолма-қол немесе банк аударымымен төленген, сомасы 20 000 ₸-ден жоғары төлемдер | 15 | [Q05.csv](query_results/Q05.csv) · [Q05.png](query_results/Q05.png) |
| Q06 | queries/02_filtering.sql | Көп шарт (NOT + AND + BETWEEN): кездесу залы ЕМЕС, сахнасы бар, орын саны 150–300 аралығындағы залдар. | 12 | [Q06.csv](query_results/Q06.csv) · [Q06.png](query_results/Q06.png) |
| Q07 | queries/02_filtering.sql | IN + AND: Gold және Platinum деңгейіндегі 2 млн ₸-ден ірі демеушілік келісімдер. | 10 | [Q07.csv](query_results/Q07.csv) · [Q07.png](query_results/Q07.png) |
| Q08 | queries/02_filtering.sql | BETWEEN + AND + ORDER BY + LIMIT: 1995–2005 жылдары туған алматылық қатысушылар (ең жастары). | 10 | [Q08.csv](query_results/Q08.csv) · [Q08.png](query_results/Q08.png) |
| Q09 | queries/03_aggregation.sql | COUNT: тіркелулер саны, бірегей қатысушылар және іс-шаралар саны | 1 | [Q09.csv](query_results/Q09.csv) · [Q09.png](query_results/Q09.png) |
| Q10 | queries/03_aggregation.sql | SUM: билет табысы, қайтарылған сома, демеушілік және шығыстар (теңге). | 1 | [Q10.csv](query_results/Q10.csv) · [Q10.png](query_results/Q10.png) |
| Q11 | queries/03_aggregation.sql | AVG: пікірлердің орташа бағасы және ақылы билеттің орташа бағасы. | 1 | [Q11.csv](query_results/Q11.csv) · [Q11.png](query_results/Q11.png) |
| Q12 | queries/03_aggregation.sql | MIN, MAX, AVG: билет түрлерінің ең арзан, ең қымбат және орташа бағасы. | 1 | [Q12.csv](query_results/Q12.csv) · [Q12.png](query_results/Q12.png) |
| Q13 | queries/03_aggregation.sql | MIN, MAX, COUNT: өткен іс-шаралардың кезеңі және саны. | 1 | [Q13.csv](query_results/Q13.csv) · [Q13.png](query_results/Q13.png) |
| Q14 | queries/03_aggregation.sql | Санаттар бойынша іс-шаралар саны (өткен және болдырылмаған бөлек). | 10 | [Q14.csv](query_results/Q14.csv) · [Q14.png](query_results/Q14.png) |
| Q15 | queries/03_aggregation.sql | Тіркелулер рөл және статус бойынша. | 10 | [Q15.csv](query_results/Q15.csv) · [Q15.png](query_results/Q15.png) |
| Q16 | queries/03_aggregation.sql | Төлем тәсілдері бойынша төленген төлемдер саны мен сомасы. | 4 | [Q16.csv](query_results/Q16.csv) · [Q16.png](query_results/Q16.png) |
| Q17 | queries/03_aggregation.sql | Шығыс түрлері бойынша жалпы сома және үлесі (%). | 7 | [Q17.csv](query_results/Q17.csv) · [Q17.png](query_results/Q17.png) |
| Q18 | queries/03_aggregation.sql | Қалалар бойынша қатысушылар саны. | 5 | [Q18.csv](query_results/Q18.csv) · [Q18.png](query_results/Q18.png) |
| Q19 | queries/03_aggregation.sql | HAVING: орташа бағасы 4.3-тен жоғары іс-шаралар (кемінде 5 пікір). | 11 | [Q19.csv](query_results/Q19.csv) · [Q19.png](query_results/Q19.png) |
| Q20 | queries/03_aggregation.sql | WHERE + HAVING: 5 және одан көп іс-шараға нақты қатысқан белсенді қатысушылар | 21 | [Q20.csv](query_results/Q20.csv) · [Q20.png](query_results/Q20.png) |
| Q21 | queries/03_aggregation.sql | HAVING: жалпы шығысы 15 млн ₸-ден асатын санаттар. | 2 | [Q21.csv](query_results/Q21.csv) · [Q21.png](query_results/Q21.png) |
| Q22 | queries/03_aggregation.sql | WHERE + HAVING: Gold/Platinum деңгейінде жалпы 4 млн ₸-ден көп салған демеушілер. | 9 | [Q22.csv](query_results/Q22.csv) · [Q22.png](query_results/Q22.png) |
| Q23 | queries/03_aggregation.sql | WHERE + HAVING: 4 және одан көп «келмеген» немесе бас тартқан қатысушысы бар іс-шаралар. | 11 | [Q23.csv](query_results/Q23.csv) · [Q23.png](query_results/Q23.png) |
| Q24 | queries/04_joins.sql | INNER JOIN (4 кесте): іс-шара, санаты, залы және қаласы | 20 | [Q24.csv](query_results/Q24.csv) · [Q24.png](query_results/Q24.png) |
| Q25 | queries/04_joins.sql | LEFT JOIN: бірде-бір демеушісі жоқ іс-шаралар | 6 | [Q25.csv](query_results/Q25.csv) · [Q25.png](query_results/Q25.png) |
| Q26 | queries/04_joins.sql | RIGHT JOIN: ешбір іс-шараға бекітілмеген қызметкерлер | 1 | [Q26.csv](query_results/Q26.csv) · [Q26.png](query_results/Q26.png) |
| Q27 | queries/04_joins.sql | FULL OUTER JOIN: залдар және оларда өткен іс-шаралар | 53 | [Q27.csv](query_results/Q27.csv) · [Q27.png](query_results/Q27.png) |
| Q28 | queries/04_joins.sql | UNION: іс-шара күні байланысатын тұлғалардың бірыңғай тізімі (белсенді қызметкерлер + демеушілердің өкілдері) | 54 | [Q28.csv](query_results/Q28.csv) · [Q28.png](query_results/Q28.png) |
| Q29 | queries/04_joins.sql | КҮРДЕЛІ JOIN №1 (6 кесте): "Tech Steppe Conference 2026" іс-шарасының билет сатылымы: кім, қандай билет, қанша | 23 | [Q29.csv](query_results/Q29.csv) · [Q29.png](query_results/Q29.png) |
| Q30 | queries/04_joins.sql | КҮРДЕЛІ JOIN №2 (6 кесте): іс-шара спикерлері — қай іс-шарада, қай санатта, қай қалада сөз сөйлейді | 20 | [Q30.csv](query_results/Q30.csv) · [Q30.png](query_results/Q30.png) |
| Q31 | queries/04_joins.sql | КҮРДЕЛІ JOIN №3 (4 кесте): демеушілер портфелі — қанша іс-шараға, қандай санаттарға және қанша қаржы салды | 15 | [Q31.csv](query_results/Q31.csv) · [Q31.png](query_results/Q31.png) |
| Q32 | queries/05_case_update_delete.sql | Қатысушыларды жас тобы бойынша сегменттеу (2026 жылғы жасы) | 4 | [Q32.csv](query_results/Q32.csv) · [Q32.png](query_results/Q32.png) |
| Q33 | queries/05_case_update_delete.sql | Іс-шараның залды толтыру деңгейі (сатылған билет / орын саны). | 15 | [Q33.csv](query_results/Q33.csv) · [Q33.png](query_results/Q33.png) |
| Q34 | queries/05_case_update_delete.sql | Төлем статусы (қазақша атау) — саны мен сомасы. | 3 | [Q34.csv](query_results/Q34.csv) · [Q34.png](query_results/Q34.png) |
| Q35 | queries/05_case_update_delete.sql | Демеушілерді салым көлемі бойынша сегменттеу (серіктестік мәртебесі). | 22 | [Q35.csv](query_results/Q35.csv) · [Q35.png](query_results/Q35.png) |
| Q36 | queries/05_case_update_delete.sql | Пікірлердің көңіл-күйі санаттар бойынша (5–4 оң, 3 бейтарап, 1–2 теріс). | 10 | [Q36.csv](query_results/Q36.csv) · [Q36.png](query_results/Q36.png) |
| Q37 | queries/06_business_analysis.sql | ЕСЕП 1 | 32 | [Q37.csv](query_results/Q37.csv) · [Q37.png](query_results/Q37.png) |
| Q38 | queries/06_business_analysis.sql | ЕСЕП 2 | 15 | [Q38.csv](query_results/Q38.csv) · [Q38.png](query_results/Q38.png) |
| Q39 | queries/06_business_analysis.sql | ЕСЕП 3 | 10 | [Q39.csv](query_results/Q39.csv) · [Q39.png](query_results/Q39.png) |
| Q40 | queries/06_business_analysis.sql | ЕСЕП 4 | 10 | [Q40.csv](query_results/Q40.csv) · [Q40.png](query_results/Q40.png) |
| Q41 | queries/06_business_analysis.sql | ЕСЕП 5 | 10 | [Q41.csv](query_results/Q41.csv) · [Q41.png](query_results/Q41.png) |
| Q42 | queries/06_business_analysis.sql | ЕСЕП 6 | 10 | [Q42.csv](query_results/Q42.csv) · [Q42.png](query_results/Q42.png) |
| Q43 | queries/06_business_analysis.sql | ЕСЕП 7 | 15 | [Q43.csv](query_results/Q43.csv) · [Q43.png](query_results/Q43.png) |
| Q44 | queries/06_business_analysis.sql | ЕСЕП 8 | 15 | [Q44.csv](query_results/Q44.csv) · [Q44.png](query_results/Q44.png) |
| Q45 | queries/06_business_analysis.sql | ЕСЕП 9 | 10 | [Q45.csv](query_results/Q45.csv) · [Q45.png](query_results/Q45.png) |
| Q46 | queries/06_business_analysis.sql | ЕСЕП 10 | 4 | [Q46.csv](query_results/Q46.csv) · [Q46.png](query_results/Q46.png) |
| Q47 | queries/05_case_update_delete.sql | UPDATE №1: демо-төлемді растау — статусы 'pending' -> 'paid'. | UPDATE 1 | [Q47.csv](query_results/Q47.csv) · [Q47.png](query_results/Q47.png) |
| Q48 | queries/05_case_update_delete.sql | UPDATE №2: демо-билетке 10% студенттік жеңілдік беру — | UPDATE 1 | [Q48.csv](query_results/Q48.csv) · [Q48.png](query_results/Q48.png) |
| Q49 | queries/05_case_update_delete.sql | DELETE: демо-қатысушының тіркелуін толық жою. | DELETE 1 | [Q49.csv](query_results/Q49.csv) · [Q49.png](query_results/Q49.png) |
| Q50 | queries/05_case_update_delete.sql | ALTER TABLE №1: participants кестесіне жаңа баған қосу (instagram). | ALTER TABLE | [Q50.csv](query_results/Q50.csv) · [Q50.png](query_results/Q50.png) |
| Q51 | queries/05_case_update_delete.sql | ALTER TABLE №2: жаңа бағанға CHECK шектеуін қосу — '@' белгісінен басталуы тиіс. | ALTER TABLE | [Q51.csv](query_results/Q51.csv) · [Q51.png](query_results/Q51.png) |
| Q52 | queries/05_case_update_delete.sql | ALTER TABLE №3: құрылымды бастапқы күйге қайтару — бағанды алып тастау | ALTER TABLE | [Q52.csv](query_results/Q52.csv) · [Q52.png](query_results/Q52.png) |
| Q53 | queries/05_case_update_delete.sql | Демонстрациялық кесте: құру, толтыру және ALTER арқылы өзгерту. | CREATE TABLE | [Q53.csv](query_results/Q53.csv) · [Q53.png](query_results/Q53.png) |
| Q54 | queries/05_case_update_delete.sql | DROP TABLE: демонстрациялық кестені толық жою. | DROP TABLE | [Q54.csv](query_results/Q54.csv) · [Q54.png](query_results/Q54.png) |
| V1 | database/04_validation.sql | 15 міндетті кестенің жолдар саны. | 15 | [V1.csv](query_results/V1.csv) · [V1.png](query_results/V1.png) |
| V5 | database/04_validation.sql | Логикалық тексерулер (violations = 0 болуы тиіс). | 18 | [V5.csv](query_results/V5.csv) · [V5.png](query_results/V5.png) |
