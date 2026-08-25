#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Второй проход сборки: подстановка номеров страниц в оглавление.

Chrome не поддерживает margin-боксы CSS Paged Media, поэтому номер страницы
для строки оглавления нельзя вычислить средствами вёрстки. Он берётся
из текста уже собранного PDF первого прохода.

Ширина ячейки номера в `assets/pdf.css` фиксирована, поэтому подстановка
не меняет раскладку: разбиение на страницы во втором проходе совпадает
с первым.

Использование:
    toc_pages.py <исходный.html> <текст-первого-прохода.txt> <результат.html>

Формат текста: вывод `pdfqa text`, страницы разделены строками
«===== СТРАНИЦА N =====».
"""

import re
import sys
import unicodedata

PAGE_MARK = re.compile(r"^===== СТРАНИЦА (\d+) =====$", re.M)
TOC_SPAN = re.compile(r'(<span class="p" data-find=")([^"]*)("\s*>)(\s*)(</span>)')

# Маркер страницы оглавления: до неё поиск заголовков не ведётся,
# иначе строки самого оглавления совпали бы сами с собой.
TOC_MARKER = "Содержание"


def squash(text):
    """Нормализует текст для сравнения.

    Убирает все пробельные символы (перенос внутри заголовка не должен мешать)
    и раскладывает типографские лигатуры: «Oﬄine» и «Offline» должны
    считаться одной и той же строкой, даже если шрифт вернул лигатуру.
    """
    return "".join(unicodedata.normalize("NFKC", text).split())


def split_pages(raw):
    """[(номер, текст), ...] из вывода `pdfqa text`."""
    parts = PAGE_MARK.split(raw)
    pages = []
    for i in range(1, len(parts) - 1, 2):
        pages.append((int(parts[i]), parts[i + 1]))
    return pages


def main():
    if len(sys.argv) != 4:
        sys.stderr.write(__doc__)
        return 2
    html_path, text_path, out_path = sys.argv[1:4]

    with open(html_path, encoding="utf-8") as fh:
        html = fh.read()
    with open(text_path, encoding="utf-8") as fh:
        pages = split_pages(fh.read())

    if not pages:
        sys.stderr.write("ОШИБКА: не удалось разобрать постраничный текст PDF\n")
        return 1

    squashed = [(n, squash(t)) for n, t in pages]
    needles = [squash(m.group(2)) for m in TOC_SPAN.finditer(html)]

    # Границы оглавления. Берётся ПЕРВОЕ вхождение маркера: слово
    # «Содержание» встречается и дальше в тексте (например, как заголовок
    # колонки в таблице алгоритма), и поиск по последнему вхождению
    # отбросил бы половину документа.
    start_after = 0
    marker = squash(TOC_MARKER)
    for n, t in squashed:
        if marker in t:
            start_after = n
            break

    # Оглавление может занять больше одной страницы. Продолжение опознаётся
    # по плотности: страница оглавления содержит сразу много заголовков.
    def toc_like(page_text):
        return sum(1 for nd in needles if nd and nd in page_text) >= 4

    by_number = dict(squashed)
    while start_after + 1 in by_number and toc_like(by_number[start_after + 1]):
        start_after += 1

    body = [(n, t) for n, t in squashed if n > start_after]
    if not body:
        body = squashed

    missing = []

    def substitute(match):
        prefix, needle, close, _old, end = match.groups()
        target = squash(needle)
        for n, text in body:
            if target and target in text:
                return "%s%s%s%d%s" % (prefix, needle, close, n, end)
        missing.append(needle)
        return match.group(0)

    result, count = TOC_SPAN.subn(substitute, html)

    with open(out_path, "w", encoding="utf-8") as fh:
        fh.write(result)

    found = count - len(missing)
    print("оглавление: проставлено %d из %d номеров страниц" % (found, count))
    if missing:
        # Не ошибка сборки: строка просто останется без номера.
        sys.stderr.write("ПРЕДУПРЕЖДЕНИЕ: заголовки не найдены в тексте PDF: %s\n"
                         % "; ".join(missing))
    return 0


if __name__ == "__main__":
    sys.exit(main())
