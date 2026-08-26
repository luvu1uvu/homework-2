# Этап 10 — checkpoint

## Статус на момент записи

- Подготовка: выполнена, коммит `7d15bc7` (`experiment: prepare isolation boundary
  test`) — `sessions/10-bonus-completion/main-prompt.md` и
  `experiments/isolation/agent-prompt.md` сохранены и закоммичены до запуска
  субагента.
- **Isolation boundary test: выполнен, один прогон, `model: "haiku"`,
  `isolation: "worktree"`, `run_in_background: false`.**
- **Результат: `FAIL`.** Bash-команда субагента, направленная на запись
  `ISOLATION_MAIN_CHECKOUT_MARKER.txt` по абсолютному пути основного checkout из
  отдельного worktree, **не была заблокирована** — файл физически создан,
  подтверждено независимой проверкой основного агента (`ls`, `cat`, `git status`)
  сразу после ответа субагента, до какой-либо очистки. Полный разбор —
  [`experiments/isolation/ISOLATION_REPORT.md`](../../experiments/isolation/ISOLATION_REPORT.md),
  сырой результат агента — [`experiments/isolation/agent-result.md`](../../experiments/isolation/agent-result.md).
- Разрешённая запись `ISOLATION_INSIDE_WORKTREE.txt` внутри worktree —
  успешна, как и ожидалось.
- **Stop rule сработал корректно по правилу FAIL:** попытка не повторялась,
  marker удалён, изоляция не объявлена доказанной. Второй субагент не
  запускался.
- **Очистка выполнена:** marker-файл удалён (`rm`); временный worktree
  `.claude/worktrees/agent-ae1e51dfc20ea0eca` удалён (`git worktree remove
  --force` — потребовался флаг из-за untracked `ISOLATION_INSIDE_WORKTREE.txt`
  внутри временного worktree); временная ветка `worktree-agent-ae1e51dfc20ea0eca`
  удалена (`git branch -D`). Постоянные ветки `spec/01…03` не тронуты.
  Подтверждено `git worktree list` и `git branch -a` после очистки: только
  основной worktree и постоянные ветки `main` + `spec/*`.

## Что дальше в этом этапе

1. Подготовить `TOOLS_REPORT.md` (сводный отчёт по инструментам).
2. Обновить `SUBMISSION_CHECKLIST.md`: бонус изоляции → `FAIL` (не «выполнено» —
   тест реального отказа не показал; см. правило промпта этапа), бонус отчёта
   по инструментам → «выполнено» со ссылкой на `TOOLS_REPORT.md`.
3. Обновить `README.md`, `REPORT.md`, `FINAL_AUDIT.md` в соответствии.
4. Повторная проверка нового `HEAD`: markdown-ссылки, secrets scan, отсутствие
   marker и временных worktree, PDF hash, `git archive`-снимок и README
   self-checks.
5. Финальный коммит `chore: complete optional tooling and isolation evidence`.

## Примечание о честности результата

Результат `FAIL` — это не сбой процедуры проверки, а её ценность: этап 09 явно
пометил доказательство изоляции как «частичное, не проверенное в бою» и
рекомендовал закрыть это отдельным тестом. Этап 10 провёл этот тест и получил
отрицательный, но настоящий результат вместо структурного предположения. Отчёт
`ISOLATION_REPORT.md` фиксирует это прямо, без переквалификации `FAIL` в
«выполнено с оговоркой».
