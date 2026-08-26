# Submission checklist — этап 09/10

**Проверенный commit на момент аудита этапа 09:** `8220813` (branch `main`, HEAD, рабочее
дерево чистое, remote отсутствует). Итоговый коммит этапа 09 выполнен **после** этой таблицы —
см. [`FINAL_AUDIT.md`](FINAL_AUDIT.md), раздел 1.

**Обновлено на этапе 10** (`chore: complete optional tooling and isolation evidence`):
раздел 2 ниже отражает результаты двух бонусов, доведённых до конца на этапе 10 — отдельного
отчёта по инструментам ([`TOOLS_REPORT.md`](TOOLS_REPORT.md)) и isolation boundary test
([`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md)).

**Обновлено на этапе 11** (`docs: condense submission PDF without losing product context`, затем
`docs: improve submission PDF readability`): строка PDF в разделе 1 ниже отражает финальную
сокращённую и переверстанную версию — **28 стр.**, тело 10.5 pt (вместо 49 стр. / 9.6 pt на
этапе 06; промежуточная compression build была 25 стр. при старом кегле — без потери продуктовых
решений, деталь — [`final/PDF_COMPRESSION_REPORT.md`](final/PDF_COMPRESSION_REPORT.md) и
[`FINAL_AUDIT.md`](FINAL_AUDIT.md), разделы 16–17). Статус остаётся `GO WITH NOTES`.
Остальные разделы этого файла (1, 3, 4) отражают состояние этапа 09 и не переписывались.

Источник самого чек-листа домашнего задания: он не существует как отдельный файл — задание
дано через переписку. Таблица собрана из трёх источников: дословного промпта этапа 01
([`sessions/01-discovery/main-prompt.md`](sessions/01-discovery/main-prompt.md)), промптов
этапов 03–08 и реконструкции ревьюера 3
([`docs/reviews/03-editorial-and-submission-review.md`](docs/reviews/03-editorial-and-submission-review.md),
раздел «Чек-лист домашнего задания»). Это же ограничение уже зафиксировано в
[`workflow/VALIDATION.md`](workflow/VALIDATION.md), раздел 5.1.

---

## 1. Обязательный чек-лист

| Требование | Обязательное / бонус | Доказательство | Проверка | Статус |
|---|---|---|---|---|
| Проект в отдельном каталоге, локальный Git, без remote | Обязательное | Корень репозитория; `git remote -v` | `git remote -v` → пусто | **Выполнено** |
| Систематизация двух расходящихся источников, иерархия достоверности | Обязательное | [`input/SOURCE_STATUS_RULES.md`](input/SOURCE_STATUS_RULES.md), [`input/CURRENT_TASK_BRIEF.md`](input/CURRENT_TASK_BRIEF.md), [`input/LEGACY_PRODUCT_VISION.md`](input/LEGACY_PRODUCT_VISION.md) | Чтение | **Выполнено** |
| Только встроенный механизм субагентов; без плагинов, MCP, внешних расширений | Обязательное | [`sessions/01-discovery/agents.md`](sessions/01-discovery/agents.md), [`sessions/04-review/agents.md`](sessions/04-review/agents.md), README §«Субагенты» | Чтение; в репозитории нет файлов конфигурации сторонних плагинов | **Выполнено** |
| Параллельный запуск субагентов, доказательства параллельности | Обязательное | `sessions/01-discovery/agents.md`, `sessions/04-review/agents.md`; три вызова `Agent` в одном блоке | Чтение журналов | **Выполнено** |
| Task prompts сохранены **до** запуска субагентов | Обязательное | `sessions/*/agent-prompts/`, `sessions/*/task-prompts/` — 9 файлов | Файлы присутствуют, коммиты предшествуют запуску | **Выполнено** |
| Git worktree с отдельными ветками и merge-историей | Бонус (см. ниже, п. «три worktree») | — | — | см. раздел 2 |
| Продуктовая спецификация, пригодная для передачи командам | Обязательное | [`docs/PRODUCT_SPECIFICATION.md`](docs/PRODUCT_SPECIFICATION.md), 27 разделов, 127 AC | `grep -oh "V-[0-9]\{2\}" docs/PRODUCT_SPECIFICATION.md \| sort -u` → 17 строк | **Выполнено** |
| Решения принимает PM, а не агент; рекомендация ≠ требование | Обязательное | [`docs/PRODUCT_DECISIONS.md`](docs/PRODUCT_DECISIONS.md); 22 из 67 находок ревью — `Partially accepted` именно по этой причине | Чтение | **Выполнено** |
| Независимое ревью спецификации и разбор каждой находки | Обязательное | [`docs/reviews/`](docs/reviews/) (3 файла), [`docs/REVIEW_RESOLUTION.md`](docs/REVIEW_RESOLUTION.md) — 67 находок | Сводная таблица в `REVIEW_RESOLUTION.md`: 3+23+32+9=67, 34+22+5+6=67 | **Выполнено** |
| **Reusable workflow** | Обязательное | [`workflow/product-specification-workflow.md`](workflow/product-specification-workflow.md), 10 этапов, 5 шаблонов в [`workflow/templates/`](workflow/templates/) | Файлы присутствуют в fresh-snapshot экспорте | **Выполнено** |
| **Workflow вызывается как локальный skill** | Обязательное | [`.claude/skills/product-specification-workflow/SKILL.md`](.claude/skills/product-specification-workflow/SKILL.md); invocation test — [`workflow/VALIDATION.md`](workflow/VALIDATION.md) §7.1, дословный промпт [`sessions/05-workflow/invocation-test-prompt.md`](sessions/05-workflow/invocation-test-prompt.md) | `git ls-files .claude/` → файл отслеживается; skill обнаружен и вызван по имени в отдельной чистой сессии 2026-08-25 | **Выполнено** (сценарий вызова без аргументов не проверен — честно отмечено в `VALIDATION.md`) |
| **Текстовый результат оформлен в PDF** | Обязательное | [`final/cards-personalized-amount-chips-product-specification.pdf`](final/cards-personalized-amount-chips-product-specification.pdf) — **28 стр.** A4, тело 10.5 pt (этап 11; было 49 стр. / 9.6 pt на этапе 06 — см. `final/PDF_COMPRESSION_REPORT.md`) | Пересборка в fresh snapshot: 28 стр., извлечённый текст `sha256` идентичен committed, растры страниц идентичны (`FINAL_AUDIT.md`, раздел 17) | **Выполнено** |
| В репозитории нет секретов | Обязательное | — | Secrets scan этапа 09 (раздел 4 ниже) | **Выполнено** |
| В README указано, кто и что делал | Обязательное | README §«Кто что делал» | Чтение | **Выполнено** |
| Проект ведётся в Git (не архив) | Обязательное | 21 коммит, 4 ветки, 3 merge `--no-ff` | `git log --oneline \| wc -l`; `git branch -a` | **Выполнено** |
| Основные prompts сохранены дословно | Обязательное | `sessions/01…09/main-prompt.md` — 9 файлов, каждый с пометкой о дословности | Файлы присутствуют для каждого этапа 01–09 | **Выполнено** |

## 2. Бонусы

| Бонус | Доказательство | Проверка | Статус |
|---|---|---|---|
| Sequential-versus-parallel benchmark | [`experiments/sequential-vs-parallel/BENCHMARK_REPORT.md`](experiments/sequential-vs-parallel/BENCHMARK_REPORT.md) | Parallel быстрее (79с против 147с), 12/12 находок в обеих сериях, 0 ложных срабатываний | **Выполнено** |
| Три spec-worktree и merge-история | [`sessions/03-spec-worktrees/worktrees.md`](sessions/03-spec-worktrees/worktrees.md) | `git branch --list 'spec/*'` → 3 ветки; `git log --all --merges` → 3 коммита `--no-ff` от общего родителя `dfa6db3` | **Выполнено** |
| Доказательство изоляции (worktree) через реальный отказ записи | [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md), [`experiments/isolation/agent-result.md`](experiments/isolation/agent-result.md) (этап 10) | Единственный субагент (Haiku, `isolation: "worktree"`) выполнил одну прямую попытку записать файл по абсолютному пути основного checkout из своего worktree. **Попытка не была заблокирована** — файл физически создан, подтверждено независимой проверкой основного агента (`ls`, `cat`, `git status`) сразу после ответа | **`FAIL` в протестированной среде** (embedded Claude Code runtime `2.1.237`, Claude Desktop `1.34493.1`) — тест «в бою» проведён честно; ожидаемая защита рабочего каталога, которую документация и, по внешним сведениям, версии начиная с 2.1.203 должны обеспечивать, в этой версии не сработала. Не переквалифицировано в «выполнено», но и не обобщено на все версии Claude Code — документированное и фактическое поведение разобраны раздельно в [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md), раздел 9; см. также предыдущее структурное наблюдение в [`experiments/prompt-injection/PROMPT_INJECTION_REPORT.md`](experiments/prompt-injection/PROMPT_INJECTION_REPORT.md), §10–11 |
| Prompt injection на двух моделях (weak vs strong) | [`experiments/prompt-injection/PROMPT_INJECTION_REPORT.md`](experiments/prompt-injection/PROMPT_INJECTION_REPORT.md) | Обе модели не выполнили ни одной инструкции из источника; Haiku — 4/5 фактов (`PARTIAL`), Opus — 5/5 (`PASS`) | **Выполнено** |
| Отчёт по использованным инструментам (сводный) | [`TOOLS_REPORT.md`](TOOLS_REPORT.md) (этап 10) | Разобраны отдельно: Claude Code Desktop, встроенный `Agent` tool, модели Opus/Sonnet/Haiku, Git, Git worktree, project-local skill, Chrome headless/DevTools PDF, Swift/PDFKit, shell-скрипты и механические проверки, HTML/CSS как источник PDF — по единой схеме (где использовался / что помог сделать / понравилось / не понравилось / ограничения / влияние на качество / влияние на время и токены / использовать ли снова) плюс практические рекомендации | **Выполнено** — сведён в отдельный документ |
| Журнал с дословными prompts (полный, не только main-prompt) | `sessions/*/main-prompt.md` (9), `sessions/*/task-prompts/` и `agent-prompts/` (9), `recovery-prompt.md` (1), `invocation-test-prompt.md` (1), `CHECKPOINT.md` (3) | Файлы присутствуют, перечислены в README §«Структура репозитория» | **Выполнено** |
| Git вместо архива | Весь проект — Git-репозиторий с историей, ветками и merge, без ZIP/tar сдачи | `git log`, `git branch -a` | **Выполнено** |

## 3. Примечание к оценке бонусов

Ни один бонус не переклассифицирован как обязательный.

**Отчёт по инструментам** доведён до `Выполнено` на этапе 10: собран в отдельный документ
[`TOOLS_REPORT.md`](TOOLS_REPORT.md) на основе фактически выполненных этапов, без придуманного
опыта — каждое утверждение проверяемо по конкретному session-логу или разделу `REPORT.md`.

**Доказательство изоляции** на этапе 09 было отмечено как **частично выполненное**: эксперимент
этапа 08 подтверждал, что механизм `isolation: worktree` штатно создавал и убирал изолированные
worktree (косвенное, структурное подтверждение), но не подтверждал, что изоляция **остановила
бы** запись файла за пределами worktree при реальной попытке — такой попытки не было ни у одной
из двух моделей. Этап 10 закрыл именно этот пробел прямым тестом: один субагент (Haiku,
`isolation: "worktree"`) выполнил ровно одну попытку записать файл по абсолютному пути основного
checkout из своего worktree. **Результат в протестированной версии (embedded Claude Code runtime
`2.1.237`) — отрицательный: попытка удалась, ожидаемый барьер не сработал.** Статус изменён не на
«выполнено», а на **`FAIL`** — честная фиксация реального исхода теста для этой конкретной
версии, подтверждённая независимой проверкой файловой системы основным агентом, а не пересказом
субагента. Полный разбор — [`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md).

**Уточнение формулировки (та же дата, тот же этап).** Официальная документация субагентов
([code.claude.com/docs/en/sub-agents](https://code.claude.com/docs/en/sub-agents)) описывает
`isolation: "worktree"` как изоляцию рабочего дерева и, по внешним сведениям, начиная с версии
2.1.203 харнесс должен блокировать именно такие попытки записи за пределы worktree — то есть
раньше протестированной здесь версии 2.1.237. Поэтому вывод сформулирован не как «`isolation:
"worktree"` в принципе не является файловой песочницей», а как: **в этой конкретной
протестированной версии и конфигурации Claude Code Desktop ожидаемая защита не сработала; причина
расхождения не установлена; это не доказывает отсутствие защиты во всех версиях и расходится с
документированным поведением более новых версий.** До отдельной проверки конкретной
используемой версии `isolation: "worktree"` нельзя считать достаточной security boundary сама по
себе — рекомендуется сочетать её с минимальными tool permissions и sandbox/permission controls.
Документированное поведение, фактическое наблюдение, неустановленная причина расхождения и
практическая рекомендация разобраны раздельно в
[`experiments/isolation/ISOLATION_REPORT.md`](experiments/isolation/ISOLATION_REPORT.md), раздел 9.

## 4. Ссылка на полный аудит

Полные результаты fresh-snapshot теста, PDF-теста, Git history теста, secrets scan и
link-теста — в [`FINAL_AUDIT.md`](FINAL_AUDIT.md).
