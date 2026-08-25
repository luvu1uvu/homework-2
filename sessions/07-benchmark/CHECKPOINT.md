# Этап 07 — checkpoint

## Статус

- Подготовка: выполнена, коммит `33288d0` (`experiment: prepare sequential parallel
  benchmark`).
- Порядок условий: определён по последнему hex-символу подготовительного коммита
  `33288d03cb147895ddd3f4c18ef827f1d049b114` → последний символ `4` → **чётный →
  sequential первым**.
- **Sequential condition: завершено, все три запуска valid.**
- Parallel condition: ещё не запущен.

## Sequential condition — сводка

| Роль | Запуск | Статус | UTC start | UTC finish | duration_ms | tokens | tool_uses |
|---|---|---|---|---|---|---|---|
| Product reviewer | 1/3 | OK | 2026-08-25T20:58:52Z | 2026-08-25T20:59:28Z | 26796 | 44969 | 2 |
| Algorithm reviewer | 2/3 | OK | 2026-08-25T20:59:49Z | 2026-08-25T21:00:19Z | 21617 | 44564 | 2 |
| Risk reviewer | 3/3 | OK | 2026-08-25T21:00:37Z | 2026-08-25T21:01:19Z | 34466 | 45916 | 2 |

**Общий wall-clock sequential:** 2026-08-25T20:58:52Z → 2026-08-25T21:01:19Z = **147 с**.
**Сумма duration_ms:** 82 879 мс ≈ 82.9 с.

Каждый запуск выполнялся строго по одному: следующий `Agent`-вызов отправлялся только
после того, как результат предыдущего был получен и сохранён в
`experiments/sequential-vs-parallel/sequential/*.md`. Ни один запуск не прерывался.

## Проверка неизменности fixture/gold-standard/prompts

sha256 всех пяти файлов (`fixture.md`, `gold-standard.md`, три `prompts/*.md`) сверены
после sequential condition с исходными хешами из подготовительного коммита —
**совпадают полностью**, изменений не было.

## Stop rule

Не применялся — ни один из трёх запусков sequential condition не прерывался (session
limit, sleep, API error, ручное вмешательство). Все три статуса — `OK`.

## Следующий шаг

Запустить parallel condition: три тех же `Agent`-вызова одним блоком одного сообщения,
без промежуточных действий, с теми же task prompts (проверены на неизменность выше).
