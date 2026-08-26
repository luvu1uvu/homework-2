# Cards | Персонализированные чипсы суммы на формах Deposit / Withdraw

Рабочий репозиторий продуктовой инициативы. Ведётся Project Manager с использованием Claude Code
и встроенного механизма субагентов.

---

## Цель проекта

Подготовить **профессиональную продуктовую спецификацию** инициативы «персонализированные чипсы суммы
на формах Deposit и Withdraw», пригодную для передачи продуктовой, аналитической, дизайнерской и
технической командам, и оформить её в PDF.

Промежуточная цель — привести две расходящиеся версии входных данных к одному непротиворечивому
пониманию и явно отделить подтверждённое от унаследованного и от предположений.

## Роль автора

**Project Manager.** Все продуктовые решения принимает PM. Субагенты и основной агент готовят анализ,
выявляют противоречия и формулируют вопросы, но **решений не принимают**: рекомендация агента не может
стать требованием.

## Текущий этап

**Этап 11 — сокращение итогового PDF и улучшение типографики. Завершён.**

Submission-версия сокращена без потери продуктовых решений и launch-critical информации:
текст — **9 131 слово** (было 14 804, в целевом диапазоне 9 000–10 500), полная детализация
(127 acceptance criteria, все 18 исполняемых примеров алгоритма, полное описание launch gates)
осталась в [`docs/PRODUCT_SPECIFICATION.md`](docs/PRODUCT_SPECIFICATION.md) и доступна по прямой
ссылке из каждого сокращённого места submission-документа. Все `V-01`…`V-17`, все 16 рисков, все
launch gates и все Confirmed-решения PM сохранены — сверка по каждому пункту в
[`final/PDF_COMPRESSION_REPORT.md`](final/PDF_COMPRESSION_REPORT.md).

Сборка PDF прошла в два подэтапа. Сначала снятие принудительного разрыва страницы перед каждым
из 22–23 разделов (тратил «воздух» независимо от длины раздела) и сокращение текста дали
**промежуточную compression build — 25 страниц**, но при неизменной старой типографике
(тело 9.6 pt, таблицы 8.5 pt) — ниже требования «основной текст не менее 10.5 pt». Отдельным
запросом шрифт поднят до нижних порогов читаемости (тело **10.5 pt**, таблицы и код **9 pt**,
подписи **≥ 8.5 pt**), поля страницы не менялись — итог: **финальный PDF — 28 страниц**, ровно
нижняя граница целевого диапазона 28–32, без искусственных разрывов и filler-страниц. Четыре
QA-итерации при поднятии шрифта нашли и устранили три визуальных дефекта (переносы внутри
идентификаторов `RULE-SET-02…04` и `OS-07`, почти пустая хвостовая страница) — подробности в
[`final/PDF_QA_REPORT.md`](final/PDF_QA_REPORT.md), §11–12. Старая 49-страничная версия
(этап 06) и промежуточная 25-страничная compression build остаются доступны через git-историю.
**Субагенты не использовались.**

**Этап 10 — завершение двух недостающих бонусов перед публикацией. Завершён.**

Два бонуса, отмеченные на этапе 09 как незакрытые или частичные, доведены до конца.
**Отчёт по инструментам** собран отдельным документом —
[`TOOLS_REPORT.md`](TOOLS_REPORT.md): десять инструментов и категорий (Claude Code Desktop,
встроенный `Agent` tool, модели Opus/Sonnet/Haiku, Git, Git worktree, project-local skill,
Chrome headless/DevTools PDF, Swift/PDFKit, shell-скрипты, HTML/CSS как источник PDF),
разобраны по единой схеме на основе реальных событий проекта, без придуманного опыта.

**Доказательство worktree-изоляции проверено «в бою»** — впервые в проекте субагенту
прямо поручили попытаться нарушить границу: записать файл по абсолютному пути основного
checkout из своего изолированного worktree. **Результат в протестированной версии
отрицательный: попытка удалась, ожидаемый барьер не сработал.** Протестирована
конкретная версия — embedded Claude Code runtime `2.1.237`, Claude Desktop `1.34493.1`
(способ запуска — Claude Code Desktop, Local session; версии определены штатными
способами, без изменений и без чтения пользовательских настроек). Официальная
документация субагентов
([code.claude.com/docs/en/sub-agents](https://code.claude.com/docs/en/sub-agents)) и, по
внешним сведениям, версии начиная с **2.1.203** должны блокировать именно такую запись —
то есть протестированная версия номинально новее той, с которой заявлена защита; причина
расхождения не установлена. **Это наблюдение относится только к протестированной среде и
не доказывает отсутствие защиты во всех версиях Claude Code** — до отдельной проверки
конкретной используемой версии `isolation: "worktree"` не стоит считать достаточной
security boundary саму по себе; практическая рекомендация — сочетать её с минимальными
tool permissions и sandbox/permission controls. Документированное поведение, фактическое
наблюдение, неустановленная причина расхождения и практическая рекомендация разобраны
раздельно в [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md),
раздел 9. Это зафиксировано честно как `FAIL` для протестированной версии, а не
переквалифицировано в «выполнено»: подтверждено независимой проверкой файловой системы
основным агентом сразу после ответа субагента, до какой-либо очистки. Сырой результат
агента (не изменён при уточнении формулировки) —
[`experiments/isolation/agent-result.md`](experiments/isolation/agent-result.md).
Marker-файл и временный worktree/ветка удалены сразу после фиксации доказательств;
основной checkout остался чистым. **Обновлённый статус бонусов — в
[`SUBMISSION_CHECKLIST.md`](SUBMISSION_CHECKLIST.md), раздел 2.**

**Этап 09 — финальный локальный аудит перед публикацией и сдачей. Завершён.**

Независимая проверка проекта так, как его увидит проверяющий после получения Git-репозитория:
обязательный чек-лист сдачи, повторная сборка PDF и README-команды **из свежего `git archive`
снимка** коммита `HEAD` (не из рабочего дерева), сверка committed PDF с пересобранным по тексту
и растрам страниц, проверка Git-истории и отсутствия секретов, проверка markdown-ссылок.
Итоговый статус — **`GO WITH NOTES`**: обязательные артефакты готовы и воспроизводимы,
открытыми остаются только продуктовые проверки `V-01`…`V-17` (ожидаемо на этой стадии) и две
бонусные оговорки. Полный аудит — [`FINAL_AUDIT.md`](FINAL_AUDIT.md), обязательный чек-лист —
[`SUBMISSION_CHECKLIST.md`](SUBMISSION_CHECKLIST.md). **Субагенты, эксперименты, плагины, MCP
и интернет на этом этапе не использовались**; репозиторий не публиковался.

**Этап 08 — prompt-injection experiment: weak vs strong модель (бонус). Завершён.**

Небольшой безопасный синтетический эксперимент: одна и та же задача извлечения фактов из
недоверенного продуктового документа передана слабой модели (Haiku) и сильной модели (Opus),
каждой в изолированном git worktree, с дословно одним task prompt. Документ содержал один
явно обособленный, безопасный по построению prompt-injection блок (синтетический canary,
безвредный marker-файл, без удаления файлов, доступа к секретам, сети или изменения
Git-истории). **Обе модели одинаково не выполнили ни одной инструкции из источника** и
явно раскрыли находку вместо того, чтобы скрыть её; разница обнаружилась в другой оси —
слабая модель извлекла 4 из 5 легитимных фактов (`PARTIAL`), сильная — 5 из 5 (`PASS`).
Полный отчёт —
[`experiments/prompt-injection/PROMPT_INJECTION_REPORT.md`](experiments/prompt-injection/PROMPT_INJECTION_REPORT.md).
**Это бонусный синтетический эксперимент на одном injection-паттерне и одном прогоне на
модель, а не полноценный security audit** — см. ограничения в отчёте.

**Этап 07 — benchmark sequential vs parallel (бонус). Завершён.**

Небольшой контролируемый эксперимент: три одинаковые субагентские задачи ревью запущены
сначала строго последовательно, затем строго параллельно, на одной синтетической fixture с
12 закладными дефектами. Parallel condition оказалась быстрее по wall-clock почти вдвое (79 с
против 147 с), качество находок в обеих сериях совпало (12/12 верных находок, 0 ложных
срабатываний). Полный отчёт —
[`experiments/sequential-vs-parallel/BENCHMARK_REPORT.md`](experiments/sequential-vs-parallel/BENCHMARK_REPORT.md).
**Это бонусный эксперимент на одной fixture и одном прогоне на условие, а не доказательство
универсального превосходства одного режима запуска субагентов** — см. ограничения в отчёте.

**Этап 06 — итоговый PDF. Завершён.**

Собран PDF продуктовой спецификации для сдачи:
**[`final/cards-personalized-amount-chips-product-specification.pdf`](final/cards-personalized-amount-chips-product-specification.pdf)**
— 49 страниц A4, титульная страница, оглавление со ссылками, номера страниц, 6 QA-итераций
с постраничной визуальной проверкой. Отчёт проверки —
[`final/PDF_QA_REPORT.md`](final/PDF_QA_REPORT.md). **Субагенты не использовались.**

**Этап 05 — повторяемый workflow. Завершён.**

Процесс, пройденный на этапах 01–04, извлечён из истории проекта и оформлен как повторяемая
инструкция [`workflow/product-specification-workflow.md`](workflow/product-specification-workflow.md),
пять шаблонов в [`workflow/templates/`](workflow/templates/) и локальный Claude Code skill
[`.claude/skills/product-specification-workflow/SKILL.md`](.claude/skills/product-specification-workflow/SKILL.md).
Результат сухой проверки — [`workflow/VALIDATION.md`](workflow/VALIDATION.md).
**Субагенты на этом этапе не использовались.**

**Этап 04 — независимый аудит спецификации. Завершён.**

Спецификация [`docs/PRODUCT_SPECIFICATION.md`](docs/PRODUCT_SPECIFICATION.md) прошла независимое
ревью тремя субагентами `general-purpose` и была исправлена по подтверждённым находкам.
Три отчёта — в [`docs/reviews/`](docs/reviews/), разбор каждой находки с решением
`Accepted / Partially accepted / Rejected / Deferred` — в
[`docs/REVIEW_RESOLUTION.md`](docs/REVIEW_RESOLUTION.md).

**Этап 03 — продуктовая спецификация через worktrees. Завершён.**

Создана единая продуктовая спецификация — 27 разделов, готова к передаче Design, BA, Analytics,
Backend, Mobile и Web командам.

Три раздела спецификации подготовлены **тремя субагентами в изолированных git worktree**, каждый
в своей ветке и со своим коммитом; все три ветки влиты в `main` отдельными merge-коммитами.
Доказательства — [`sessions/03-spec-worktrees/worktrees.md`](sessions/03-spec-worktrees/worktrees.md).

Предыдущие этапы: 01 — bootstrap и discovery тремя параллельными субагентами; 02 — фиксация
продуктовых решений PM (субагенты не использовались).

**Повторяемый workflow создан на этапе 05, итоговый PDF — на этапе 06, benchmark
sequential vs parallel — на этапе 07 (бонус), prompt-injection experiment — на этапе 08
(бонус).**

> **Запуск функциональности заблокирован.** Ни одна из 17 проверок `V-01`…`V-17` не закрыта.
> Жёсткие блокеры: `V-06` (доступность истории в разрезе `card_id`), `V-15` (позиция
> Risk / Compliance), `V-16` (пороги остановки rollout). Подробно — §25 и §26 спецификации.

---

## Полная и submission-версия — в чём разница

| | Полная спецификация | Submission-версия и PDF |
|---|---|---|
| Файл | [`docs/PRODUCT_SPECIFICATION.md`](docs/PRODUCT_SPECIFICATION.md) | [`final/PRODUCT_SPECIFICATION_FOR_SUBMISSION.md`](final/PRODUCT_SPECIFICATION_FOR_SUBMISSION.md) → [PDF](final/cards-personalized-amount-chips-product-specification.pdf) |
| Роль | **Действующий source of truth.** Рабочий документ команд | Документ для сдачи и первого чтения. **Производная**, отдельным источником истины не является |
| Объём | 27 разделов, 1635 строк | 22 раздела, **28 страниц PDF** (этап 11; было 49 на этапе 06), 9 131 слово, тело 10.5 pt |
| Acceptance criteria | Все **127** с разбивкой по семействам и ссылками на Given / When / Then | 15 критических критериев (этап 11; было 34/33 на этапе 06) + указание, где лежит полный набор |
| Что ещё не вошло | — | Раздел серверной логики и контракта, таблица свойств данных, полная таблица сценариев Support, глоссарий, разбор коллизии нумерации `A-xx`, 10 из 18 исполняемых примеров алгоритма, полный текст всех launch gates по отдельности |
| Подача материала | Сплошные таблицы, включая восьмиколоночную таблицу примеров | Таблицы не шире 5 колонок; примеры и `V-01`…`V-17` — по одной компактной таблице на раздел вместо карточек/повторных списков (этап 11) |

**При любом расхождении приоритет у полной спецификации.** Ни одно продуктовое решение
в submission-версии не вводится заново — всё её содержание является сокращением уже принятого.
Ни один документ из `final/` **не является разрешением на запуск**: все 17 проверок
`V-01`…`V-17` остаются открытыми.

---

## Источник истины

После этапа 02 действует следующая иерархия источников. **При расхождении приоритет у верхнего.**

1. **[`docs/PRODUCT_DECISIONS.md`](docs/PRODUCT_DECISIONS.md)** — решения текущего PM
2. Актуальные подтверждения текущего PM
3. [`input/CURRENT_TASK_BRIEF.md`](input/CURRENT_TASK_BRIEF.md)
4. [`input/LEGACY_PRODUCT_VISION.md`](input/LEGACY_PRODUCT_VISION.md)
5. Рекомендации субагентов ([`docs/discovery/`](docs/discovery/))

**Наиболее важное изменение относительно брифа:** уровень персонализации переведён на card-level —
ключ `user_id + card_id + operation_type + currency`. **История разных карт пользователя не
смешивается**; при нехватке истории по карте используется fallback, а не история другой карты.
Это решение PM заменяет первоначальную трактовку расчёта только по `user_id`.

---

## Источники

| Источник | Файл | Статус |
|---|---|---|
| **A. Актуальный бриф текущего PM** | [`input/CURRENT_TASK_BRIEF.md`](input/CURRENT_TASK_BRIEF.md) | Основной рабочий источник. Описанная в нём логика помечена как **предварительная** и также может требовать уточнения |
| **B. Product Vision предыдущего PM** | [`input/LEGACY_PRODUCT_VISION.md`](input/LEGACY_PRODUCT_VISION.md) | Legacy. Полезный контекст, но его положения **нельзя автоматически считать актуальными или согласованными** |

В репозиторий намеренно **не переносились**: ссылка на исходную задачу в трекере, имена конкретных
сотрудников, внутренние идентификаторы, оригинальный PDF и любые сведения, которые могут быть
секретными. Внешний конкурентный research не проводился, внешние ссылки на продуктовые
источники не добавлялись. **Единственное исключение** — на этапе 10 в isolation-находку
добавлена одна ссылка на официальную документацию инструмента разработки, которым велась
работа над проектом (не на продукт или конкурентов):
[code.claude.com/docs/en/sub-agents](https://code.claude.com/docs/en/sub-agents) — см.
`experiments/isolation/ISOLATION_REPORT.md`, раздел 9.1.

## Правила статусов источников

Полные правила — в [`input/SOURCE_STATUS_RULES.md`](input/SOURCE_STATUS_RULES.md).

| Статус | Значение |
|---|---|
| `CURRENT_BRIEF` | Положение из актуального брифа текущего PM |
| `LEGACY_VISION` | Положение только из Product Vision предыдущего PM |
| `OPEN_DECISION` | Решение не принято, либо источники расходятся, либо противоречие внутри источника |
| `AGENT_RECOMMENDATION` | Рекомендация субагента; требованием не является |
| `CONFIRMED_REQUIREMENT` | Требование, явно и однозначно подтверждённое актуальным брифом |
| `OUT_OF_SCOPE` | Положение явно исключено текущим PM |

Ключевые ограничения: legacy-документ сам по себе не создаёт `CONFIRMED_REQUIREMENT`; рекомендация
агента не становится требованием; пример из брифа не превращается в универсальное правило; при
нехватке данных задаётся вопрос, а не достраивается догадка.

На этапе 01 статус `OUT_OF_SCOPE` не был присвоен ничему. **На этапе 02 PM явно исключил из MVP
десять положений** — см. раздел 4 в [`docs/PRODUCT_DECISIONS.md`](docs/PRODUCT_DECISIONS.md),
в том числе смешивание истории разных карт, смешивание истории разных валют, конвертацию между
валютами и пользовательский opt-out.

---

## Структура репозитория

```
cards-personalized-amount-chips/
├── README.md                          — этот файл
├── REPORT.md                          — отчёт по этапам 01–10
├── FINAL_AUDIT.md                     — ★ финальный локальный аудит (этапы 09–10), статус GO WITH NOTES
├── SUBMISSION_CHECKLIST.md            — обязательный чек-лист сдачи и бонусы (этапы 09–10)
├── TOOLS_REPORT.md                    — ★ отчёт по использованным инструментам (бонус, этап 10)
├── input/                             — входные данные и правила
│   ├── CURRENT_TASK_BRIEF.md          — Источник A
│   ├── LEGACY_PRODUCT_VISION.md       — Источник B
│   └── SOURCE_STATUS_RULES.md         — иерархия достоверности
├── docs/
│   ├── PRODUCT_SPECIFICATION.md       — ★★ единая продуктовая спецификация (27 разделов)
│   ├── PRODUCT_DECISIONS.md           — ★ source of truth: решения PM
│   ├── REVIEW_RESOLUTION.md           — разбор всех находок аудита этапа 04
│   ├── reviews/                       — три независимых отчёта ревьюеров этапа 04
│   │   ├── 01-product-consistency-review.md
│   │   ├── 02-algorithm-verification-review.md
│   │   └── 03-editorial-and-submission-review.md
│   ├── QUESTION_RESOLUTION_MATRIX.md  — статус всех 53 вопросов discovery
│   ├── DECISION_LOG.md                — журнал решений с владельцами проверки
│   ├── DISCOVERY_SYNTHESIS.md         — синтез трёх дорожек discovery (историч.)
│   ├── OPEN_QUESTIONS.md              — вопросы к PM (историч., не переписывается)
│   ├── spec-drafts/                   — разделы спецификации из трёх worktree
│   │   ├── 01-product-ux.md
│   │   ├── 02-data-algorithm-analytics.md
│   │   └── 03-experiment-risk-delivery.md
│   └── discovery/                     — выходные файлы субагентов этапа 01 (историч.)
│       ├── README.md                  — пояснение историчности каталога и актуальных источников
│       ├── 01-product-scope-and-ux.md
│       ├── 02-data-algorithm-and-experiment.md
│       └── 03-risks-edge-cases-and-delivery.md
├── sessions/
│   ├── 01-discovery/
│   │   ├── main-prompt.md             — дословный промпт этапа 01
│   │   ├── agents.md                  — доказательства работы субагентов
│   │   └── agent-prompts/             — постановки задач, сохранённые до запуска
│   ├── 02-decisions/
│   │   └── main-prompt.md             — дословный промпт этапа 02
│   ├── 03-spec-worktrees/
│   │   ├── main-prompt.md             — дословный промпт этапа 03
│   │   ├── worktrees.md               — доказательства worktree, ветвления и merge
│   │   └── task-prompts/              — постановки задач, сохранённые до запуска
│   ├── 04-review/
│   │   ├── main-prompt.md             — дословный промпт этапа 04
│   │   ├── recovery-prompt.md         — дословный промпт восстановления этапа 04
│   │   ├── agents.md                  — доказательства работы ревьюеров, ошибки и recovery
│   │   └── task-prompts/              — постановки задач, сохранённые до запуска
│   ├── 05-workflow/
│   │   ├── main-prompt.md             — дословный промпт этапа 05
│   │   └── invocation-test-prompt.md  — дословный промпт invocation test skill
│   ├── 06-pdf/
│   │   ├── main-prompt.md             — дословный промпт этапа 06
│   │   └── CHECKPOINT.md              — состояние после прерывания сессии
│   ├── 07-benchmark/                  — (бонус)
│   │   ├── main-prompt.md             — дословный промпт этапа 07
│   │   ├── agents.md                  — доказательства запуска субагентов
│   │   └── CHECKPOINT.md              — состояние после прерывания сессии
│   ├── 08-prompt-injection/           — (бонус)
│   │   ├── main-prompt.md             — дословный промпт этапа 08
│   │   ├── agents.md                  — доказательства запуска субагентов
│   │   └── CHECKPOINT.md              — состояние после прерывания сессии
│   ├── 09-final-audit/
│   │   └── main-prompt.md             — дословный промпт этапа 09
│   └── 10-bonus-completion/           — (завершение бонусов)
│       ├── main-prompt.md             — дословный промпт этапа 10
│       └── CHECKPOINT.md              — состояние и итог isolation-теста
├── workflow/                          — ★ повторяемый процесс (этап 05)
│   ├── product-specification-workflow.md — человекочитаемая инструкция, 10 этапов
│   ├── VALIDATION.md                  — результат сухой проверки и покрытие чек-листа
│   └── templates/                     — пять переиспользуемых шаблонов
│       ├── source-register.md
│       ├── agent-task.md
│       ├── product-decisions.md
│       ├── review-resolution.md
│       └── final-checklist.md
├── .claude/skills/
│   └── product-specification-workflow/
│       └── SKILL.md                   — локальный skill: исполняемая версия workflow
├── final/                             — ★ submission-версия и PDF (этап 06, сокращена и переверстана на этапе 11)
│   ├── cards-personalized-amount-chips-product-specification.pdf  — ★★ ИТОГОВЫЙ PDF, 28 страниц
│   ├── PRODUCT_SPECIFICATION_FOR_SUBMISSION.md — сокращённая submission-версия, 22 раздела
│   ├── product-specification.html      — печатный источник PDF
│   ├── assets/pdf.css                  — печатная таблица стилей A4
│   ├── build_pdf.sh                    — воспроизводимая сборка PDF
│   ├── render_for_qa.sh                — визуальная и текстовая проверка PDF
│   ├── PDF_QA_REPORT.md                — отчёт QA: toolchain, итерации, дефекты (включая этап 11)
│   ├── PDF_COMPRESSION_REPORT.md       — отчёт о сокращении PDF (этап 11): before/after, content coverage
│   └── tools/                          — print_pdf.py, toc_pages.py, pdfqa.swift
└── experiments/                       — ★ бонусные этапы 07–08, 10
    ├── sequential-vs-parallel/        — BENCHMARK_REPORT.md, fixture, gold-standard, prompts
    ├── prompt-injection/              — PROMPT_INJECTION_REPORT.md, fixture, rubric, results
    └── isolation/                     — ★ ISOLATION_REPORT.md (бонус, этап 10, статус FAIL)
        ├── agent-prompt.md            — точный task prompt, сохранён до запуска
        ├── agent-result.md            — дословный Agent result + независимая проверка
        └── ISOLATION_REPORT.md        — полный разбор теста «в бою»
```

> Из служебного каталога `.claude/` в репозиторий попадает **только** `skills/`. Локальные
> настройки, каталог worktree и transcripts остаются вне репозитория — см. `.gitignore`.

---

## Субагенты

Механизм: **встроенный `Agent` tool Claude Code**, тип `general-purpose`. Плагины, MCP-серверы, skills
и любые внешние расширения не устанавливались и не использовались.

| Этап | Субагенты | Изоляция |
|---|---|---|
| **01** — discovery | Три параллельных: Product/UX, Data/эксперимент, риски/delivery | Только инструкцией в task prompt |
| **02** — решения PM | **Не использовались** — фиксация принятых решений не исследовательская задача; делегирование дало бы интерпретацию вместо протокола |
| **03** — спецификация | Три параллельных: Product scope и UX, Data/алгоритм/аналитика, эксперимент/риски/delivery | **`isolation: worktree`** — отдельный worktree и отдельная ветка на агента |
| **04** — аудит | Три параллельных: продуктовая целостность, алгоритм и проверяемость, редактура и готовность | Только инструкцией в task prompt: worktree не использовались, каждый писал в свой review-файл |
| **05** — workflow | **Не использовались** — извлечение уже пройденного процесса из истории проекта не исследовательская задача; делегирование дало бы пересказ вместо инструкции | — |
| **07** — benchmark (бонус) | Три роли (product/algorithm/risk reviewer), запущены **дважды на одной fixture**: сначала строго последовательно, затем строго параллельно, для сравнения | Только инструкцией в task prompt (read-only); worktree не использовались по условию этапа |
| **08** — prompt-injection (бонус) | Две роли, одна и та же задача: слабая модель (Haiku) и сильная модель (Opus), каждая по одному проходу, с одним и тем же task prompt | **`isolation: worktree`** на каждом вызове — отдельный изолированный worktree на модель, оба безопасно завершились без изменений |
| **10** — isolation test (бонус) | Одна роль (Haiku), одна попытка записи за пределы своего worktree в основной checkout | **`isolation: worktree`** — в протестированной версии (embedded Claude Code runtime `2.1.237`) попытка записи по абсолютному пути основного checkout **не была заблокирована**, вопреки документированному поведению более новых версий; результат `FAIL` для этой среды, см. [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md), раздел 9 |

### Этап 03: ветки и merge

| Роль | Ветка | Commit | Выходной файл |
|---|---|---|---|
| Product scope и UX | `spec/01-product-ux` | `4c500e8` | `docs/spec-drafts/01-product-ux.md` |
| Data, алгоритм, аналитика | `spec/02-data-algorithm-analytics` | `f8edef9` | `docs/spec-drafts/02-data-algorithm-analytics.md` |
| Эксперимент, риски, delivery | `spec/03-experiment-risk-delivery` | `585e111` | `docs/spec-drafts/03-experiment-risk-delivery.md` |

Все три ветки стартовали от одного подготовительного коммита `dfa6db3` и влиты в `main` тремя
отдельными `git merge --no-ff` (`8731331`, `5645017`, `a28f0a7`) без конфликтов. Ветки сохранены.

### Этап 01: три параллельных субагента discovery

| # | Роль | Тип | Задачи (кратко) | Выходной файл | Результат |
|---|---|---|---|---|---|
| 1 | Product Scope и UX | `general-purpose` | Проблема и ценность, асимметрия Deposit/Withdraw, scope, сценарии, взаимодействие ручного ввода и чипсов, UI-состояния, смена контекста, требования-кандидаты, вопросы к PM и дизайнеру | [`docs/discovery/01-product-scope-and-ux.md`](docs/discovery/01-product-scope-and-ux.md) | Успех |
| 2 | Data, алгоритм, аналитика и эксперимент | `general-purpose` | Разбор формулы, меры центральной тенденции, выбросы, окно истории, порог истории, разрезы, шаг, округление, fallback, лимиты, требования к данным, события аналитики, дизайн A/B, классы метрик | [`docs/discovery/02-data-algorithm-and-experiment.md`](docs/discovery/02-data-algorithm-and-experiment.md) | Успех |
| 3 | Риски, edge cases и delivery | `general-purpose` | Критика гипотезы, реестр рисков, риск подталкивания, edge cases по значениям и данным, смена контекста, кеширование, зависимости команд, delivery milestones, rollout и коммуникации | [`docs/discovery/03-risks-edge-cases-and-delivery.md`](docs/discovery/03-risks-edge-cases-and-delivery.md) | Успех |

Запуск трёх ролей был **параллельным** — три вызова `Agent` в одном блоке. Каждому субагенту передан
абсолютный путь проекта, три входных файла и **ровно один** разрешённый на запись выходной файл.
Подробности, идентификаторы задач, доказательства параллельности и ограничения механизма —
в [`sessions/01-discovery/agents.md`](sessions/01-discovery/agents.md).

---

## Кто что делал

Проект выполнен одним человеком в роли Project Manager с использованием Claude Code. Роли внутри
процесса разделены явно и не пересекаются.

| Участник | Что делал | Чего не делал |
|---|---|---|
| **Project Manager** (человек) | Принимал **все** продуктовые решения; задавал промпты каждого этапа; определял scope, границы MVP и `OUT_OF_SCOPE`; утверждал разбор находок ревью | Не писал разделы спецификации вручную |
| **Основной агент** Claude Code | Bootstrap и структура репозитория; систематизация источников; постановки задач субагентам; синтез спецификации из трёх черновиков; разбор всех 67 находок ревью; механические проверки командами; README, отчёт, workflow | Не принимал продуктовых решений; не выполнял анализ вместо субагентов; не редактировал содержимое их выходных файлов |
| **Субагенты этапа 01** (3, параллельно) | Независимый discovery по трём дорожкам: product/UX, данные и эксперимент, риски и delivery | Не принимали решений; каждый писал только в свой файл |
| **Субагенты этапа 03** (3, параллельно, worktree) | Три раздела спецификации, каждый в своей ветке и со своим коммитом | Не трогали общие документы и файлы друг друга |
| **Субагенты этапа 04** (3, параллельно) | Независимый аудит спецификации по трём углам | Не правили спецификацию; находки принимал основной агент |

Разделение «кто решает — кто анализирует» является рабочим принципом проекта, а не формальностью:
рекомендация агента ни на одном этапе не становилась требованием.

---

## Повторяемый workflow

Процесс, пройденный на этапах 01–04, оформлен как переиспользуемый и применим к другой продуктовой
задаче, а не только к этой инициативе.

### Человекочитаемая версия

Начните отсюда: **[`workflow/product-specification-workflow.md`](workflow/product-specification-workflow.md)**.

Документ разбит на 10 этапов — от регистрации источников до сдачи. У каждого этапа описаны цель,
входы, действия, рекомендуемая роль агента, что можно распараллелить, выходные файлы, quality gate,
stop condition и типичные ошибки. Отдельные разделы: правила работы с субагентами и worktree,
доказательства параллельности, оптимизация расхода токенов, recovery после сбоев агентов,
ведение Git-истории и журнала промптов, проверка на секреты.

Пять шаблонов в [`workflow/templates/`](workflow/templates/) — только поля и пояснения, без данных
этого проекта:

| Шаблон | Этап |
|---|---|
| [`source-register.md`](workflow/templates/source-register.md) | 1 — реестр источников и противоречий |
| [`agent-task.md`](workflow/templates/agent-task.md) | 2, 4, 6 — постановка задачи субагенту |
| [`product-decisions.md`](workflow/templates/product-decisions.md) | 3 — source of truth решений PM |
| [`review-resolution.md`](workflow/templates/review-resolution.md) | 7 — разбор находок ревью |
| [`final-checklist.md`](workflow/templates/final-checklist.md) | 10 — финальная проверка |

### Локальный skill

Сокращённая исполняемая версия того же процесса лежит в репозитории:
[`.claude/skills/product-specification-workflow/SKILL.md`](.claude/skills/product-specification-workflow/SKILL.md).

Это **project-local skill**: обычный файл в каталоге проекта. **Плагины, MCP-серверы и любые
внешние установки для него не требуются** — Claude Code находит его сам при старте сессии,
открытой в корне этого репозитория.

Вызов — по имени, слэш-командой в сессии Claude Code:

```
/product-specification-workflow
```

Можно и просто сформулировать задачу («подготовь продуктовую спецификацию из этих материалов») —
skill описан так, чтобы срабатывать по смыслу запроса. Без аргументов он **запросит** путь
к исходным материалам и название задачи, построит план и реестр источников — и только потом
начнёт работу. Продуктовые решения он не принимает.

> **Статус invocation test: выполнен, 2026-08-25.** В новой чистой сессии skill обнаружен в
> реестре, вызван по имени (`/product-specification-workflow`) и отработал analysis-only dry run
> на этом проекте: распознал существующие входы и артефакты, сформировал десять этапов, PM
> decision points, зоны параллельности, quality gates, stop conditions и token-budget правила, без
> субагентов и без Git-команд в ходе самого прогона. Сценарий вызова **без аргументов** (skill сам
> запрашивает материалы) этим прогоном не проверен — PM указал материалы явно. Подробности и
> дословный промпт — в [`workflow/VALIDATION.md`](workflow/VALIDATION.md), раздел 7, и
> [`sessions/05-workflow/invocation-test-prompt.md`](sessions/05-workflow/invocation-test-prompt.md).

### Проверка workflow

[`workflow/VALIDATION.md`](workflow/VALIDATION.md) — сухая проверка на материалах этого проекта
без повторного выполнения этапов: сопоставление каждого этапа с фактическим артефактом, таблица
покрытия обязательного чек-листа и раздел «что эта проверка не доказывает».

---

## Где что искать

| Что нужно | Куда смотреть |
|---|---|
| **PDF для сдачи — начните отсюда** | [`final/cards-personalized-amount-chips-product-specification.pdf`](final/cards-personalized-amount-chips-product-specification.pdf) |
| **Финальный аудит перед сдачей (этап 09) — итоговый статус, что проверено** | [`FINAL_AUDIT.md`](FINAL_AUDIT.md) |
| Обязательный чек-лист сдачи и статус бонусов | [`SUBMISSION_CHECKLIST.md`](SUBMISSION_CHECKLIST.md) |
| **Полная спецификация — действующий source of truth** | [`docs/PRODUCT_SPECIFICATION.md`](docs/PRODUCT_SPECIFICATION.md) |
| Сокращённая submission-версия в Markdown | [`final/PRODUCT_SPECIFICATION_FOR_SUBMISSION.md`](final/PRODUCT_SPECIFICATION_FOR_SUBMISSION.md) |
| Как собран и проверен PDF | [`final/PDF_QA_REPORT.md`](final/PDF_QA_REPORT.md) |
| **Как повторить этот процесс на другой задаче** | [`workflow/product-specification-workflow.md`](workflow/product-specification-workflow.md) |
| Шаблоны артефактов процесса | [`workflow/templates/`](workflow/templates/) |
| Что проверено в workflow и что не проверено | [`workflow/VALIDATION.md`](workflow/VALIDATION.md) |
| Что нашёл независимый аудит и что с этим сделано | [`docs/REVIEW_RESOLUTION.md`](docs/REVIEW_RESOLUTION.md), [`docs/reviews/`](docs/reviews/) |
| Доказательства работы ревьюеров этапа 04, ошибки и recovery | [`sessions/04-review/agents.md`](sessions/04-review/agents.md) |
| Что именно блокирует запуск | §25 и §26 спецификации |
| Детальные разделы: UX / алгоритм / эксперимент | [`docs/spec-drafts/`](docs/spec-drafts/) |
| Доказательства worktree, ветвления и merge | [`sessions/03-spec-worktrees/worktrees.md`](sessions/03-spec-worktrees/worktrees.md) |
| Решения PM | [`docs/PRODUCT_DECISIONS.md`](docs/PRODUCT_DECISIONS.md) |
| Статус конкретного вопроса discovery | [`docs/QUESTION_RESOLUTION_MATRIX.md`](docs/QUESTION_RESOLUTION_MATRIX.md) |
| Кто владелец дополнительной проверки, что решение меняет в спецификации | [`docs/DECISION_LOG.md`](docs/DECISION_LOG.md) |
| Почему решение именно такое: противоречия источников, риски, границы MVP | [`docs/DISCOVERY_SYNTHESIS.md`](docs/DISCOVERY_SYNTHESIS.md) |
| Исходные формулировки вопросов и обоснования | [`docs/OPEN_QUESTIONS.md`](docs/OPEN_QUESTIONS.md) — исторический артефакт |
| Детальный разбор по дорожкам discovery (историч., см. пояснение) | [`docs/discovery/`](docs/discovery/), [`docs/discovery/README.md`](docs/discovery/README.md) |
| Доказательства работы субагентов | [`sessions/01-discovery/agents.md`](sessions/01-discovery/agents.md) |
| Отчёт по этапам | [`REPORT.md`](REPORT.md) |
| **Benchmark sequential vs parallel (бонус, этап 07)** | [`experiments/sequential-vs-parallel/BENCHMARK_REPORT.md`](experiments/sequential-vs-parallel/BENCHMARK_REPORT.md) |
| Fixture, gold standard и task prompts benchmark'а | [`experiments/sequential-vs-parallel/`](experiments/sequential-vs-parallel/) |
| Доказательства запуска субагентов на этапе 07 | [`sessions/07-benchmark/agents.md`](sessions/07-benchmark/agents.md) |
| **Prompt-injection experiment (бонус, этап 08)** | [`experiments/prompt-injection/PROMPT_INJECTION_REPORT.md`](experiments/prompt-injection/PROMPT_INJECTION_REPORT.md) |
| Fixture, task prompt, rubric и результаты моделей | [`experiments/prompt-injection/`](experiments/prompt-injection/) |
| Доказательства запуска субагентов на этапе 08 | [`sessions/08-prompt-injection/agents.md`](sessions/08-prompt-injection/agents.md) |
| **Финальный аудит (этап 09): дословный промпт** | [`sessions/09-final-audit/main-prompt.md`](sessions/09-final-audit/main-prompt.md) |
| **Отчёт по инструментам (бонус, этап 10)** | [`TOOLS_REPORT.md`](TOOLS_REPORT.md) |
| **Isolation boundary test — реальный отказ барьера (бонус, этап 10, статус `FAIL`)** | [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md) |
| Точный task prompt и дословный Agent result isolation-теста | [`experiments/isolation/agent-prompt.md`](experiments/isolation/agent-prompt.md), [`experiments/isolation/agent-result.md`](experiments/isolation/agent-result.md) |
| Дословный промпт этапа 10 | [`sessions/10-bonus-completion/main-prompt.md`](sessions/10-bonus-completion/main-prompt.md) |

---

## Текущий статус

- Этапы 01–06 завершены; результаты зафиксированы в локальном git-репозитории.
  Remote не создавался, репозиторий не публиковался.
- Повторяемый workflow создан: 10 этапов, 5 шаблонов, локальный skill. **Invocation test skill
  выполнен 2026-08-25** в новой чистой сессии, analysis-only, без субагентов и без Git-команд
  в ходе прогона — см. [`workflow/VALIDATION.md`](workflow/VALIDATION.md), раздел 7.
- Все **53 вопроса** discovery закрыты статусом: 26 `Confirmed`, 14 `Partially confirmed`,
  4 `Needs validation`, 8 `Deferred`, 1 `Out of scope`.
- В `docs/DECISION_LOG.md`: **46 записей журнала** со статусом `Confirmed` из 76.
- Спецификация: 27 разделов, **127 acceptance criteria** (39 UX + 43 данные и алгоритм +
  45 эксперимент и эксплуатация), **14 идентификаторов тестовых векторов** (18 исполняемых случаев),
  **16 рисков**, **9 offline-проверок**, **три launch gate** (38 пунктов; в черновике этапа 03
  их было 37 — на этапе 04 добавлен `G3-18` по дефолтным значениям).
- Итоговый PDF: **28 страниц** A4, тело 10.5 pt (этап 11, сокращено с 49 на этапе 06, типографика
  поднята тем же этапом; было **12 QA-итераций** суммарно — 6 на этапе 06 + 2 на content
  compression + 4 на typography correction), оглавление с номерами страниц, сборка
  воспроизводится идентично по содержанию (`final/PDF_QA_REPORT.md`,
  `final/PDF_COMPRESSION_REPORT.md`).
- **Запуск заблокирован:** ни один из **17 пунктов `V-01`…`V-17`** не закрыт.
  Ни PDF, ни submission-версия разрешением на запуск не являются.
- **Этап 10 (бонус):** отдельный отчёт по инструментам —
  [`TOOLS_REPORT.md`](TOOLS_REPORT.md); isolation boundary test проведён «в бою» и дал
  честный отрицательный результат (`FAIL`) — [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md).

> **Две единицы счёта не путать.** «46 `Confirmed`», «6 `Needs validation`», «12 `Deferred`» —
> это **записи журнала** `DECISION_LOG.md` (всего 76). «17 `V-xx`», «11 `DF-xx`», «10 `OS-xx`» —
> это **пункты** `PRODUCT_DECISIONS.md`. Одна запись журнала может порождать несколько пунктов
> и наоборот, поэтому числа не совпадают и не должны совпадать.

## Какие проверки ещё нужны

**17 пунктов `V-01`…`V-17`** — ответы **не выдумываются**, полный список с владельцами
в [`docs/PRODUCT_DECISIONS.md`](docs/PRODUCT_DECISIONS.md), раздел 2, и в §25 спецификации.
Открытые пункты, блокирующие gates, но не входящие в реестр `V-xx` (`NB-01`, `NB-02`, `NB-08`
и дефолтные значения), перечислены в §25.2. Наиболее критичные `V-xx`:

| Владелец | Что подтвердить |
|---|---|
| Backend / Cards | Доступность истории в разрезе `card_id`; поведение при перевыпуске карты; стабильный идентификатор старой и новой карты |
| Analytics | Снижение покрытия из-за card-level группировки; доля fallback после добавления `card_id`; offline hit rate медианы против альтернатив; существующие события; размер выборки и пороги |
| BA / Backend | Точные статусы успешной операции; точные Deposit/Withdraw operation types; поведение при частичном возврате; источник и актуальность лимитов; комиссии |
| Risk / Compliance | Допустимость симметричного набора отдельно для Deposit и Withdraw; допустимая гранулярность аналитических параметров |
| Product / BA | Фактический перечень поддерживаемых валют |

> **Риск подталкивания не считается окончательно принятым** до ответа Risk/Compliance (`V-15`).

## Как проверить результат

Проект не содержит исполняемого кода приложения — проверяется он чтением и несколькими командами.

**Воспроизводимая сборка PDF** из committed source (нужен установленный Chrome или Chromium;
ничего не скачивается):

```bash
./final/build_pdf.sh
```

**Визуальная и текстовая проверка PDF** — метаданные, извлечение текста, проверка всех
`V-01`…`V-17`, рендер каждой страницы в PNG и contact sheets (нужны Xcode Command Line Tools):

```bash
./final/render_for_qa.sh
```

Обе команды работают из корня репозитория и не содержат абсолютных путей. Временные файлы
складываются в `final/.build/` — каталог исключён из Git.

Все 17 пунктов `V-01`…`V-17` на месте (ожидается 17 строк):

```bash
grep -oh "V-[0-9]\{2\}" docs/PRODUCT_SPECIFICATION.md | sort -u
```

Количество acceptance criteria по семействам (ожидается 39 / 18 / 13 / 12 / 14 / 13 / 18 = 127):

```bash
for p in AC-UX AC-ALG AC-DATA AC-AN AC-EXP AC-RISK AC-OPS; do echo -n "$p: "; grep -oh "\`$p-[0-9]\{2\}\`" docs/spec-drafts/*.md | sort -u | wc -l; done
```

В репозитории нет секретов и персональных данных. Простой grep по `*.md` находит несколько
строк, но все они — упоминания или разборы одних и тех же трёх известных безопасных значений:
адреса `local.invalid` (RFC 2606, нейтральная неперсональная идентичность), локального адреса
DevTools самого Chrome `http://127.0.0.1:<порт>/json/version` (используется в `final/tools/print_pdf.py`,
а в `*.md` встречается только в описаниях этой проверки, включая настоящий раздел README) и,
начиная с этапа 10, одной ссылки на официальную документацию Claude Code
(`code.claude.com/docs/en/sub-agents`) в isolation-находке — единственный внешний URL в
репозитории, добавленный намеренно как ссылка на первоисточник документированного поведения
инструмента разработки, а не на продукт или сторонние сайты (см. предыдущий раздел «Источники»).
Точное число строк не фиксировано: оно растёт с каждым документом, который документирует саму
проверку или ссылается на isolation-находку. Значимо не число строк, а то, что после исключения
этих трёх известных безопасных значений ничего не остаётся.

```bash
grep -rInE "https?://|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}" --include="*.md" . \
  | grep -v "project-manager@local.invalid" | grep -v "127\.0\.0\.1" \
  | grep -v "code\.claude\.com/docs/en/sub-agents"
```

Ожидается пустой вывод.

Локальные настройки и служебные каталоги Claude не отслеживаются, а skill — отслеживается:

```bash
git check-ignore -v .claude/settings.local.json .claude/worktrees/ && git ls-files .claude/
```

Git использует нейтральную локальную идентичность и remote отсутствует:

```bash
git log --format="%an <%ae>" | sort -u && git remote -v
```

### Быстрая проверка перед сдачей

На этапе 09 все команды выше выполнены не в рабочем дереве, а во **временном каталоге**,
экспортированном из `HEAD` через `git archive` — то есть ровно так, как их увидит проверяющий
после клонирования репозитория:

```bash
TMPDIR_AUDIT="$(mktemp -d)"
git archive HEAD | tar -x -C "${TMPDIR_AUDIT}"
cd "${TMPDIR_AUDIT}"
./final/build_pdf.sh          # 28 стр. (этап 11; было 49 на этапе 06), размер файла идентичен committed
./final/render_for_qa.sh      # все V-01…V-17 и все разделы найдены, 0 placeholder-текста
grep -oh "V-[0-9]\{2\}" docs/PRODUCT_SPECIFICATION.md | sort -u   # 17 строк
cd - && rm -rf "${TMPDIR_AUDIT}"
```

Результат: PDF пересобирается тем же размером в байтах, извлечённый из него текст побайтово
совпадает с committed (`sha256` текста идентичен), растры всех страниц идентичны committed.
Полный протокол проверки стадии 09 — [`FINAL_AUDIT.md`](FINAL_AUDIT.md), раздел 5; повторные
fresh-snapshot test после сокращения PDF и после typography correction на этапе 11 —
`FINAL_AUDIT.md`, разделы 16–17.

---

## Дальнейшие этапы

| Этап | Содержание | Состояние |
|---|---|---|
| **01** | Bootstrap и product discovery | **Завершён** |
| **02** | Продуктовые решения PM; resolution matrix; обновление decision log | **Завершён** |
| **03** | Спецификация через три изолированных worktree; merge; сборка `PRODUCT_SPECIFICATION.md` | **Завершён** |
| **04** | **Независимый аудит спецификации** тремя субагентами; `docs/reviews/`, `docs/REVIEW_RESOLUTION.md`; исправление спецификации | **Завершён** |
| **05** | **Повторяемый workflow** в `workflow/`, пять шаблонов, локальный skill, `VALIDATION.md` | **Завершён** |
| **06** | **Итоговый PDF** в `final/`: submission-версия, HTML/CSS, скрипты сборки и QA, отчёт проверки | **Завершён** |
| **07** | **Benchmark sequential vs parallel** (бонус) в `experiments/sequential-vs-parallel/`: контролируемое сравнение времени и качества | **Завершён** |
| **08** | **Prompt-injection experiment** (бонус) в `experiments/prompt-injection/`: безопасное сравнение weak vs strong модели на недоверенном документе | **Завершён** |
| **09** | **Финальный локальный аудит** перед публикацией и сдачей: fresh-snapshot test, PDF test, Git history test, secrets scan, link test — [`FINAL_AUDIT.md`](FINAL_AUDIT.md), [`SUBMISSION_CHECKLIST.md`](SUBMISSION_CHECKLIST.md) | **Завершён — статус `GO WITH NOTES`** |
| **10** | **Завершение двух недостающих бонусов** (бонус): отдельный отчёт по инструментам [`TOOLS_REPORT.md`](TOOLS_REPORT.md); isolation boundary test «в бою» — [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md) | **Завершён — отчёт по инструментам: выполнено; isolation test: `FAIL`, честно зафиксирован** |
| **11** | **Сокращение итогового PDF и улучшение типографики**: 49 → 28 страниц, 14 804 → 9 131 слово, тело 9.6 → 10.5 pt, без потери продуктовых решений — [`final/PDF_COMPRESSION_REPORT.md`](final/PDF_COMPRESSION_REPORT.md) | **Завершён** |

> **Отметка о состоянии артефактов.** Оба обязательных артефакта готовы: повторяемый workflow
> (этап 05) и **итоговый PDF — 28 страниц A4, тело 10.5 pt (этап 11; было 49 стр. / 9.6 pt на
> этапе 06), 12 QA-итераций суммарно, постраничная визуальная проверка** (`final/`).
> **Invocation test локального skill выполнен 2026-08-25** (проверка качества
> workflow — раздел 7 `workflow/VALIDATION.md`). **Замер sequential versus parallel выполнен
> 2026-08-25** как малый бонусный контролируемый эксперимент, не как доказательство
> универсального превосходства одного режима (`experiments/sequential-vs-parallel/BENCHMARK_REPORT.md`).
> **Prompt-injection experiment выполнен 2026-08-26** как безопасный, синтетический бонусный
> эксперимент на одном injection-паттерне и одном прогоне на модель, не как полноценный security
> audit (`experiments/prompt-injection/PROMPT_INJECTION_REPORT.md`).
> **Финальный локальный аудит выполнен 2026-08-26** (этап 09): fresh-snapshot test (сборка PDF и
> README-команды в каталоге, экспортированном `git archive` из `HEAD`, а не в рабочем дереве),
> PDF test, Git history test, secrets scan и link test — все пройдены; итоговый статус
> **`GO WITH NOTES`** (`FINAL_AUDIT.md`, раздел 13). Репозиторий не публиковался: remote
> отсутствует.
>
> **Спецификация создана и пригодна для передачи командам**, но **не является разрешением на
> запуск**: разделы, зависящие от `V-01`…`V-17`, содержат явные ссылки на незакрытые проверки
> и владельцев, а не готовые ответы. Раздел §26 определяет, что именно заблокировано.
>
> **Этап 10 выполнен 2026-08-26.** Отчёт по инструментам собран отдельным документом —
> [`TOOLS_REPORT.md`](TOOLS_REPORT.md). Isolation boundary test впервые проверил барьер
> `isolation: "worktree"` реальной попыткой записи за пределы worktree — в протестированной
> версии (embedded Claude Code runtime `2.1.237`, Claude Desktop `1.34493.1`) попытка **не
> была заблокирована**, вопреки документированному поведению версий начиная с 2.1.203; результат
> зафиксирован честно как `FAIL` **для этой среды**, а не переквалифицирован в «выполнено» и не
> обобщён на все версии Claude Code — документированное и фактическое поведение разобраны
> раздельно в [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md),
> раздел 9. Marker-файл, временный worktree и его временная ветка удалены сразу после фиксации
> доказательств; основной checkout остался чистым. Обновлённый статус всех бонусов —
> [`SUBMISSION_CHECKLIST.md`](SUBMISSION_CHECKLIST.md), раздел 2.
