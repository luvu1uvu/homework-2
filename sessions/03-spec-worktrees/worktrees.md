# Доказательства worktree и параллельности — этап 03

Все данные ниже получены из среды фактически. Отметки времени измерены командой `date`;
hash, пути и вывод `git worktree list` скопированы без изменений. Ничего не додумано.

---

## 1. Исходный commit

| Параметр | Значение |
|---|---|
| Подготовительный commit | `dfa6db36754d14d83bd50599f4b86e49d8d22923` (`dfa6db3`) |
| Сообщение | `chore: prepare stage 03 worktree task prompts` |
| Родитель | `4f5bd1f` — коммит этапа 02 |
| Время создания (UTC) | `2026-08-24T14:13:02Z` |

**Все три субагента стартовали от этого коммита.** Проверено: родитель каждого из трёх
branch-коммитов равен `dfa6db3` (см. раздел 6).

## 2. Способ запуска субагентов

| Параметр | Значение |
|---|---|
| Механизм | Встроенный `Agent` tool Claude Code |
| Тип субагента | `general-purpose` (все три) |
| Изоляция | **`isolation: worktree`** — указана явно для каждого из трёх вызовов |
| Режим | `run_in_background: false` — основной агент ожидал завершения всех трёх |
| Плагины / MCP / skills / внешние расширения | Не устанавливались и не использовались |
| Интернет | Не использовался; каждому субагенту он был запрещён в task prompt |
| Вложенные субагенты | Запрещены в task prompt; фактов запуска не зафиксировано |

Task prompts сохранены **до** запуска в `sessions/03-spec-worktrees/task-prompts/`.

## 3. Параллельность: три вызова одним блоком

Три вызова `Agent` находились в **одном** блоке вызовов инструментов одного сообщения основного
агента, и среда вернула три результата одним ответом.

| Доказательство | Данные |
|---|---|
| Структурное | Один блок → три результата в одном ответе среды. В отличие от этапа 01, повторных попыток не потребовалось: блок с первого раза содержал три вызова |
| Арифметическое | Сумма длительностей: 389 008 + 507 167 + 434 550 = **1 330 725 мс ≈ 22,2 мин**. Фактическое окно блока: с `14:13:02Z` (подготовительный коммит, непосредственно перед запуском) до `14:23:13Z` (измерено сразу после возврата) = **≈ 10,2 мин**. Это меньше суммы и близко к длительности самого долгого субагента (507 167 мс ≈ 8,5 мин) плюс накладные расходы |
| Структура истории Git | Три коммита имеют **общего родителя** `dfa6db3` и образуют три независимые ветви. При последовательном запуске второй агент видел бы коммит первого |

## 4. Ветки, worktree и коммиты

| Роль | Ветка | Commit | Путь worktree | Выходной файл | Длительность | Tool uses | Результат |
|---|---|---|---|---|---|---|---|
| Субагент 1 — Product scope и UX | `spec/01-product-ux` | `4c500e808a8b5ef9340a40763ec91a0247f3ac3d` | `…/.claude/worktrees/agent-ab2293b36f93535ed` | `docs/spec-drafts/01-product-ux.md` (889 строк) | 389 008 мс | 9 | Успех |
| Субагент 2 — Data, алгоритм и аналитика | `spec/02-data-algorithm-analytics` | `f8edef928064537355e14f89fe6e2e3f3e4dddac` | `…/.claude/worktrees/agent-ae99e1e71bab30107` | `docs/spec-drafts/02-data-algorithm-analytics.md` (781 строка) | 507 167 мс | 9 | Успех |
| Субагент 3 — Эксперимент, риски и delivery | `spec/03-experiment-risk-delivery` | `585e111e046dd729590dba7c183c1b7d643d3630` | `…/.claude/worktrees/agent-ac56c243a003d0871` | `docs/spec-drafts/03-experiment-risk-delivery.md` (716 строк) | 434 550 мс | 10 | Успех |

Полный префикс путей worktree:
`/Users/ranis/Documents/AI/Homework-2/cards-personalized-amount-chips/.claude/worktrees/`

Идентификаторы задач, выданные средой: `ab2293b36f93535ed`, `ae99e1e71bab30107`, `ac56c243a003d0871`.

### 4.1 Замечание о именах веток

Среда создала для каждого worktree служебную ветку `worktree-agent-<id>`. Task prompt предписывал
каждому субагенту привести имя ветки к каноническому виду `spec/NN-...`; все три сделали это
(субагент 2 явно сообщил, что использовал `git branch -m`). Итоговые имена веток — в таблице выше;
служебных веток `worktree-agent-*` в репозитории не осталось.

## 5. `git worktree list --porcelain`

Снято **до** удаления временных каталогов, при живых worktree:

```
worktree /Users/ranis/Documents/AI/Homework-2/cards-personalized-amount-chips
HEAD dfa6db36754d14d83bd50599f4b86e49d8d22923
branch refs/heads/main

worktree /Users/ranis/Documents/AI/Homework-2/cards-personalized-amount-chips/.claude/worktrees/agent-ab2293b36f93535ed
HEAD 4c500e808a8b5ef9340a40763ec91a0247f3ac3d
branch refs/heads/spec/01-product-ux

worktree /Users/ranis/Documents/AI/Homework-2/cards-personalized-amount-chips/.claude/worktrees/agent-ac56c243a003d0871
HEAD 585e111e046dd729590dba7c183c1b7d643d3630
branch refs/heads/spec/03-experiment-risk-delivery

worktree /Users/ranis/Documents/AI/Homework-2/cards-personalized-amount-chips/.claude/worktrees/agent-ae99e1e71bab30107
HEAD f8edef928064537355e14f89fe6e2e3f3e4dddac
branch refs/heads/spec/02-data-algorithm-analytics
```

**Четыре различных worktree, три различных пути у субагентов, три различные ветки.**
Изоляция подтверждена средой, а не только инструкцией в prompt — это отличие от этапа 01,
где изоляция обеспечивалась только текстом задачи.

## 6. Проверка: каждый агент изменил только свой файл

```
--- spec/01-product-ux
    commit: 4c500e808a8b5ef9340a40763ec91a0247f3ac3d
    parent: dfa6db36754d14d83bd50599f4b86e49d8d22923  (= подготовительный dfa6db3 ✓)
    файлов в коммите: 1 -> docs/spec-drafts/01-product-ux.md
--- spec/02-data-algorithm-analytics
    commit: f8edef928064537355e14f89fe6e2e3f3e4dddac
    parent: dfa6db36754d14d83bd50599f4b86e49d8d22923  (= подготовительный dfa6db3 ✓)
    файлов в коммите: 1 -> docs/spec-drafts/02-data-algorithm-analytics.md
--- spec/03-experiment-risk-delivery
    commit: 585e111e046dd729590dba7c183c1b7d643d3630
    parent: dfa6db36754d14d83bd50599f4b86e49d8d22923  (= подготовительный dfa6db3 ✓)
    файлов в коммите: 1 -> docs/spec-drafts/03-experiment-risk-delivery.md
```

Ни один агент не тронул общие документы, файлы другого агента, `input/`, `sessions/`,
`README.md` или `REPORT.md`. Все три merge прошли **без конфликтов**, что независимо подтверждает
разделение файлов.

## 7. Merge

Выполнено из основного worktree на ветке `main`, тремя отдельными `git merge --no-ff`.
Squash и cherry-pick не применялись.

| # | Ветка | Merge commit |
|---|---|---|
| 1 | `spec/01-product-ux` | `8731331` |
| 2 | `spec/02-data-algorithm-analytics` | `5645017` |
| 3 | `spec/03-experiment-risk-delivery` | `a28f0a7` |

**Конфликтов не возникло** — каждый агент работал со своим файлом.

### 7.1 `git log --graph --oneline --decorate --all` после merge

```
*   a28f0a7 (HEAD -> main) Merge branch 'spec/03-experiment-risk-delivery' into main
|\
| * 585e111 (spec/03-experiment-risk-delivery) docs(spec): experiment, risk and delivery draft
* |   5645017 Merge branch 'spec/02-data-algorithm-analytics' into main
|\ \
| * | f8edef9 (spec/02-data-algorithm-analytics) docs(spec): data, algorithm and analytics draft
| |/
* |   8731331 Merge branch 'spec/01-product-ux' into main
|\ \
| |/
|/|
| * 4c500e8 (spec/01-product-ux) docs(spec): product scope and UX draft
|/
* dfa6db3 chore: prepare stage 03 worktree task prompts
* 4f5bd1f docs: record product decisions and validation items
* 75f8392 chore: bootstrap project and complete multi-agent discovery
```

Три отдельные ветви и три merge-коммита сохранены в истории, как и требовалось.

## 8. Ошибки и повторные попытки

| Что | Итог |
|---|---|
| Повторные запуски субагентов | **Не потребовались.** Все три отработали с первой попытки |
| Ошибка параллельности этапа 01 (одиночные блоки вместо одного) | **Не повторилась.** Блок с первого раза содержал три вызова |
| Конфликты merge | Отсутствовали |
| Отчёты субагентов об ошибках | Субагенты 1 и 2 — ошибок нет. Субагент 3 сообщил об одной правке опечатки до коммита (внутри своего файла) |
| Служебные ветки `worktree-agent-*` | Переименованы субагентами в канонические `spec/NN-...`; остатков не осталось |
| Каталог `.claude/worktrees/` | Добавлен в `.gitignore`: это служебный каталог среды, в репозиторий не коммитится |

## 9. Ограничения этого доказательства

1. **Полный transcript субагентов недоступен** — среда возвращает финальный ответ и агрегированные
   метрики (`agentId`, длительность, число tool uses, объём токенов). Пошаговый лог не отдаётся.
   Основные доказательства — сохранённые до запуска task prompts, коммиты в отдельных ветках
   и вывод `git worktree list`.
2. **Отметки старта и финиша отдельных субагентов средой не выдаются** — доступны только
   длительности. Границы окна блока измерены в основной сессии командой `date`.
3. **Изоляция worktree обеспечена средой** (отдельный каталог и отдельная ветка на агента),
   но ограничение «править только свой файл» задавалось prompt-ом. Фактическое соблюдение
   проверено постфактум по составу коммитов (раздел 6), а не гарантировано песочницей.
4. **Удаление временных каталогов worktree выполнено только после** фиксации всех доказательств
   в этом файле. Ветки `spec/*` **не удалялись**.
