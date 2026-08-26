# Этап 11 — checkpoint

## Baseline (до изменений)

Зафиксировано до правки контента, сверено независимо от `sessions/11-pdf-compression/main-prompt.md`.

| Показатель | Значение |
|---|---|
| Ветка | `main` |
| `HEAD` на старте | `ec8953966336be65fa6ab586777fe2c109f84733` (`ec89539`) |
| Рабочее дерево | чистое (`git status` — nothing to commit) |
| Remote | отсутствует |
| PDF | `final/cards-personalized-amount-chips-product-specification.pdf` |
| PDF hash (SHA-256) | `25438358a3195389b1709d9bb625bf41b4ea8738fa2a7c926771f62b5efe8d16` |
| PDF страниц | 49 (`mdls -name kMDItemNumberOfPages`, PDFKit) |
| PDF байт | 2 512 177 |
| Submission MD | `final/PRODUCT_SPECIFICATION_FOR_SUBMISSION.md` |
| Submission MD слов | 14 804 (`wc -w`) |
| Submission MD строк | 1 614 |
| Submission HTML слов | 13 170 (`wc -w`, включая разметку/атрибуты — не прямое сравнение с MD) |
| Основных разделов (`## `/`<h2>`) | 23 (§1…§23, плюс «Условные обозначения» перед §1) |
| Acceptance criteria в submission (§18) | 33 репрезентативных пункта из заявленных 127 в `docs/PRODUCT_SPECIFICATION.md` |
| Примеров алгоритма (§11) | 14 ID (`E-01`…`E-14`), 18 исполняемых случаев (`E-07` разложен на `E-07a`…`E-07e`) |
| `V-01`–`V-17` | все 17 присутствуют (раздел 19, таблица 19.1) |
| Toolchain | Chrome 151 headless, `final/tools/print_pdf.py`, Swift/PDFKit (`final/tools/pdfqa.swift`), `final/build_pdf.sh`, `final/render_for_qa.sh` — не менялся |

## Ключевое структурное наблюдение

`final/assets/pdf.css` заставляет **каждый** `<section class="sec">` начинаться с новой страницы
(`section.sec { break-before: page; }`) — то есть все 23 раздела принудительно разбиты по страницам
независимо от их фактической длины. Это источник значительной части «воздуха» в текущих 49 страницах:
короткие разделы (например §3 «Цели и ожидаемый эффект», §21 «Открытые решения») всё равно съедают
почти целую страницу. Устранение этого принудительного разрыва — низкорисковый рычаг сокращения
страниц, не требующий уменьшения шрифта или удаления контента. План: убрать `break-before: page`
у `section.sec`, оставить `break-after: avoid` у заголовков (уже есть), заменить page break на
визуальный отступ/разделитель.

Второй рычаг — плотность текста: submission-текст (14 804 слова) уже во многих местах повторяет
одну и ту же логику в прозе, в псевдокоде и в примерах (см. §9, §10, §11). Задача — оставить один
непротиворечивый источник на каждое правило.

## Статус

- [x] Baseline зафиксирован (эта таблица).
- [x] `sessions/11-pdf-compression/main-prompt.md` сохранён дословно.
- [x] `final/PDF_COMPRESSION_REPORT.md` создан (skeleton).
- [ ] Подготовительный коммit `chore: prepare submission PDF compression`.
- [ ] Сокращение `final/PRODUCT_SPECIFICATION_FOR_SUBMISSION.md`.
- [ ] Синхронное сокращение `final/product-specification.html`.
- [ ] Правка `final/assets/pdf.css` (снятие forced page break на уровне раздела).
- [ ] Content-coverage сверка.
- [ ] Checkpoint-коммит `docs: checkpoint condensed submission source`.
- [ ] Пересборка PDF, QA (текст + визуально, ≥2 прохода).
- [ ] Обновление `final/PDF_QA_REPORT.md`, `final/PDF_COMPRESSION_REPORT.md`.
- [ ] Обновление актуальных ссылок в `README.md`, `REPORT.md` (часть XI), `FINAL_AUDIT.md`, `SUBMISSION_CHECKLIST.md`.
- [ ] Финальный коммит.
- [ ] Fresh-snapshot test.
