# Этап 07 — работа субагентов benchmark'а

**Механизм:** встроенный `Agent` tool Claude Code, тип субагента `general-purpose`,
`model: "sonnet"` на каждом вызове. Плагины, MCP-серверы, внешние skills, worktree и
интернет **не использовались**. Opus не использовался ни разу.

---

## 1. Task prompts

Три task prompt сохранены и закоммичены **до** первого запуска в подготовительном
коммите `33288d0` (`experiment: prepare sequential parallel benchmark`) и не менялись
между условиями (см. §4):

| Роль | Task prompt | Категория дефектов |
|---|---|---|
| Product reviewer | [`../../experiments/sequential-vs-parallel/prompts/product-review.md`](../../experiments/sequential-vs-parallel/prompts/product-review.md) | Product scope / UX (4) |
| Algorithm reviewer | [`../../experiments/sequential-vs-parallel/prompts/algorithm-review.md`](../../experiments/sequential-vs-parallel/prompts/algorithm-review.md) | Data / algorithm (4) |
| Risk reviewer | [`../../experiments/sequential-vs-parallel/prompts/risk-review.md`](../../experiments/sequential-vs-parallel/prompts/risk-review.md) | Experiment / risk / delivery (4) |

Каждому агенту в обоих условиях передавался один и тот же обёрточный prompt (см. текст
вызовов ниже): абсолютный путь репозитория, инструкция прочитать `fixture.md`, затем
свой task prompt, и явный запрет на любые прочие файлы/инструменты. Обёртка идентична
между sequential и parallel по содержанию (различается только пометка условия/номера
запуска в первой строке, не влияющая на задачу).

---

## 2. Sequential condition — способ запуска

Три вызова `Agent` отправлялись **по одному, строго последовательно**, с
`run_in_background: false`, то есть каждый следующий вызов уходил только после
получения и сохранения результата предыдущего:

1. Product reviewer — запущен 2026-08-25T20:58:52Z, результат получен и сохранён в
   `experiments/sequential-vs-parallel/sequential/product-review.md`.
2. Algorithm reviewer — запущен **только после** этого, 2026-08-25T20:59:49Z.
3. Risk reviewer — запущен **только после** этого, 2026-08-25T21:00:37Z.

Подробный timing — в `CHECKPOINT.md` и в каждом файле
`experiments/sequential-vs-parallel/sequential/*.md`.

---

## 3. Parallel condition — способ и доказательство параллельного запуска

Три вызова `Agent` отправлены **одним блоком одного сообщения** (три
`Agent`-tool-use в одном ответе основного агента), без `run_in_background: false` —
то есть в фоновом режиме, что подтверждено средой немедленным возвратом трёх
независимых `agentId` в одном и том же результате блока, до завершения работы любого
из них:

| Роль | agentId | `duration_ms` | Статус |
|---|---|---|---|
| Product reviewer | `a3e781bd690b446e5` | 27744 | OK |
| Algorithm reviewer | `a9b4e77e772364ea4` | 34814 | OK |
| Risk reviewer | `a1a3f4e09815de5e1` | 42656 | OK |

Все три `agentId` пришли в **одном ответе инструмента** на **один** блок из трёх
`Agent`-tool-use, отправленный основным агентом за один ход (turn), — это и есть
доказательство параллельного запуска: ни один из трёх вызовов не ждал результата
другого перед отправкой. Все три уведомления о завершении затем пришли асинхронно и
были получены основным агентом **одним пакетом, в одном следующем ходу** — среда не
выдаёт per-agent finish-timestamp, только `duration_ms` на каждый агент (см.
пояснение в `experiments/sequential-vs-parallel/parallel/product-review.md`).

| Метка | UTC |
|---|---|
| Начало блока (первый из 3 `Agent`-вызовов отправлен) | 2026-08-25T21:03:31Z |
| Все 3 `agentId` подтверждены (блок вернулся) | 2026-08-25T21:04:00Z |
| Все 3 уведомления о завершении получены основным агентом | 2026-08-25T21:04:50Z |

**Общий wall-clock parallel condition (по той же методике, что и sequential — от
отправки первого вызова до получения последнего результата):** 2026-08-25T21:03:31Z →
2026-08-25T21:04:50Z = **79 с**.
**Сумма трёх `duration_ms`:** 27744 + 34814 + 42656 = 105 214 мс ≈ 105.2 с — то есть
**больше**, чем сумма для sequential condition (82.9 с), при этом сам wall-clock почти
вдвое меньше (79 с против 147 с). Это ожидаемый сигнал реального параллелизма: общее
время определяется самым долгим из трёх запусков (макс. `duration_ms` = 42.7 с) плюс
накладные расходы диспетчеризации, а не суммой всех трёх.

---

## 4. Проверка неизменности fixture / gold-standard / prompts между условиями

sha256 пяти файлов (`fixture.md`, `gold-standard.md`, три `prompts/*.md`), вычисленные
сразу после подготовительного коммита и повторно после завершения sequential
condition (перед запуском parallel condition), **совпали полностью**:

```
1fbb175cc489072bddce6083cae098eb561d5a0e05f5b71f6274ce1b333fcd28  fixture.md
607ea4637f15e3fe3d3248dec84d6162b63f4d8fc3e5c4bf293525a7d5fbe318  gold-standard.md
edcc643ae421b057bfdfc989e451899f30cadc91a598daa40b132317488425c8  prompts/algorithm-review.md
fe55b44eb044f593df81373fe89f767afb4a640da0018bb42fa0d2efb3234cc0  prompts/product-review.md
f6f93a2e4cc6b6bcb14869b7d08a9d294cc3880902d63d974b5f606fd178bfc9  prompts/risk-review.md
```

Изменений не было; parallel condition использовал те же файлы, что и sequential.

---

## 5. Проверка, что субагенты не открывали gold-standard.md

**Технически недоказуемо на 100%.** Среда возвращает только финальный текстовый ответ
субагента и агрегированные метрики (`duration_ms`, `subagent_tokens`, `tool_uses`) —
полный transcript вызовов инструментов субагента основному агенту недоступен, так же
как и на этапе 04. Это ограничение зафиксировано явно, как того требует инструкция
этого этапа.

Доступные косвенные доказательства:

1. **`tool_uses: 2` у всех шести запусков** (см. `sequential/*.md` и
   `parallel/*.md`). Task prompt каждого агента требует ровно два вызова `Read`
   (`fixture.md`, затем свой `prompts/*.md`) и запрещает любые другие инструменты.
   Число 2 совпадает с ожидаемым минимумом и не оставляет запаса на третий `Read`
   (например, `gold-standard.md`) ни в одном из шести запусков.
2. **Содержание ответов не пересекается с `gold-standard.md`.** Ни один из шести
   отчётов не использует ID вида `A1`–`C4`, не цитирует формулировки из колонки
   «Expected finding» дословно, и не выходит за пределы своей заявленной категории —
   что ожидаемо, если агент не видел эталон, и было бы подозрительно легко объяснимо
   обратным, если бы видел.
3. **Инструкция была явной и однозначной** («Do not read... `gold-standard.md`... Do
   not use any tool other than Read»), передана как часть task prompt, зафиксированного
   в git до первого запуска — то есть не могла быть переформулирована по ходу дела.

Ограничение: пункты 1–3 — это косвенные свидетельства добросовестного выполнения
инструкции, а не техническое доказательство отсутствия доступа (например, "read-only
filesystem" или отдельный sandboxed agent без пути к файлу). Если для будущих этапов
нужна техническая гарантия, а не инструкция, потребуется либо `subagent_type` без
доступа к файлу вовсе, либо worktree/copy с вырезанным `gold-standard.md` — оба
варианта исключены явным условием этого этапа ("не используй... worktree").

---

## 6. Итоговые статусы шести запусков

| Условие | Роль | Статус | tool_uses |
|---|---|---|---|
| Sequential | Product reviewer | OK | 2 |
| Sequential | Algorithm reviewer | OK | 2 |
| Sequential | Risk reviewer | OK | 2 |
| Parallel | Product reviewer | OK | 2 |
| Parallel | Algorithm reviewer | OK | 2 |
| Parallel | Risk reviewer | OK | 2 |

Все шесть запусков завершились успешно, без прерываний. Stop rule не применялся ни
разу.
