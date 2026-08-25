#!/usr/bin/env bash
#
# Воспроизводимая сборка PDF продуктовой спецификации из committed source.
#
# Источник:    final/product-specification.html + final/assets/pdf.css
# Результат:   final/cards-personalized-amount-chips-product-specification.pdf
#
# Скрипт работает из любого каталога: пути вычисляются относительно него самого,
# абсолютных пользовательских путей внутри нет. Ничего не скачивается
# и не устанавливается: используются только уже установленные Chrome и Python 3.
#
# Сборка идёт в два прохода. Первый даёт разбиение на страницы, из него
# извлекаются номера страниц для оглавления; второй печатает финальный PDF.
# Ширина ячейки номера в CSS фиксирована, поэтому раскладка между проходами
# не меняется.
#
# Запуск:  ./final/build_pdf.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

SRC_HTML="final/product-specification.html"
SRC_CSS="final/assets/pdf.css"
OUT_PDF="final/cards-personalized-amount-chips-product-specification.pdf"
BUILD_DIR="final/.build"

# --- Проверка исходников ----------------------------------------------------

for f in "${SRC_HTML}" "${SRC_CSS}" final/tools/print_pdf.py final/tools/toc_pages.py; do
  if [ ! -f "${f}" ]; then
    echo "ОШИБКА: не найден исходный файл ${f}" >&2
    echo "Скрипт должен запускаться в репозитории проекта." >&2
    exit 1
  fi
done

# --- Проверка Python 3 ------------------------------------------------------

PYTHON="${PYTHON:-python3}"
if ! command -v "${PYTHON}" >/dev/null 2>&1; then
  echo "ОШИБКА: не найден python3." >&2
  echo "Нужен интерпретатор Python 3 (используется только стандартная библиотека)." >&2
  echo "Укажите его через переменную окружения PYTHON=/путь/к/python3." >&2
  exit 1
fi

# --- Поиск установленного Chrome или Chromium -------------------------------

find_chrome() {
  if [ -n "${CHROME:-}" ]; then
    if [ -x "${CHROME}" ]; then printf '%s' "${CHROME}"; return 0; fi
    echo "ОШИБКА: путь из переменной CHROME не является исполняемым: ${CHROME}" >&2
    return 1
  fi

  local candidates=(
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    "/Applications/Chromium.app/Contents/MacOS/Chromium"
    "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary"
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
    "${HOME}/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  )
  local c
  for c in "${candidates[@]}"; do
    [ -x "${c}" ] && { printf '%s' "${c}"; return 0; }
  done
  for c in google-chrome google-chrome-stable chromium chromium-browser microsoft-edge; do
    if command -v "${c}" >/dev/null 2>&1; then
      printf '%s' "$(command -v "${c}")"; return 0
    fi
  done
  return 1
}

if ! CHROME_BIN="$(find_chrome)"; then
  cat >&2 <<'MSG'
ОШИБКА: не найден Chrome или Chromium — печатать PDF нечем.

PDF собирается печатью HTML установленным браузером в headless-режиме.
Скрипт ничего не устанавливает и не скачивает.

Что можно сделать:
  * установить Google Chrome или Chromium доступным в системе способом;
  * либо указать путь к уже установленному браузеру:
        CHROME="/путь/к/chrome" ./final/build_pdf.sh

Проверенная конфигурация: Google Chrome 151 в режиме --headless=new.
MSG
  exit 1
fi

echo "Renderer: ${CHROME_BIN}"
"${CHROME_BIN}" --version 2>/dev/null || true

# --- Подготовка каталога сборки ---------------------------------------------
# Каталог временный и исключён из Git (см. .gitignore).

rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}/assets"
cp "${SRC_CSS}" "${BUILD_DIR}/assets/pdf.css"

# --- Проход 1: разбиение на страницы ----------------------------------------

echo "Проход 1/2: предварительная печать для нумерации оглавления…"
cp "${SRC_HTML}" "${BUILD_DIR}/pass1.html"
"${PYTHON}" final/tools/print_pdf.py \
  "${BUILD_DIR}/pass1.html" "${BUILD_DIR}/pass1.pdf" "${CHROME_BIN}"

# Извлечение постраничного текста требует инструмента QA; собираем его
# при наличии swiftc. Без него сборка не падает — оглавление просто
# останется без номеров страниц.
PDFQA=""
if command -v swiftc >/dev/null 2>&1; then
  if swiftc -O final/tools/pdfqa.swift -o "${BUILD_DIR}/pdfqa" 2>/dev/null; then
    PDFQA="${BUILD_DIR}/pdfqa"
  fi
fi

if [ -n "${PDFQA}" ]; then
  "${PDFQA}" text "${BUILD_DIR}/pass1.pdf" > "${BUILD_DIR}/pass1.txt"
  "${PYTHON}" final/tools/toc_pages.py \
    "${SRC_HTML}" "${BUILD_DIR}/pass1.txt" "${BUILD_DIR}/pass2.html"
else
  echo "ПРЕДУПРЕЖДЕНИЕ: swiftc недоступен — номера страниц в оглавлении не проставлены." >&2
  cp "${SRC_HTML}" "${BUILD_DIR}/pass2.html"
fi

# --- Проход 2: финальный PDF -------------------------------------------------

echo "Проход 2/2: финальная печать…"
"${PYTHON}" final/tools/print_pdf.py \
  "${BUILD_DIR}/pass2.html" "${OUT_PDF}" "${CHROME_BIN}"

if [ ! -s "${OUT_PDF}" ]; then
  echo "ОШИБКА: PDF не создан или имеет нулевой размер." >&2
  exit 1
fi

echo
echo "Готово: ${OUT_PDF}"
if [ -n "${PDFQA}" ]; then
  "${PDFQA}" info "${OUT_PDF}" | sed 's/^/  /'
else
  ls -la "${OUT_PDF}"
fi
echo
echo "Визуальная проверка: ./final/render_for_qa.sh"
