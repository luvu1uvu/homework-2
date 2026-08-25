#!/usr/bin/env bash
#
# Визуальная и текстовая проверка собранного PDF.
#
# В системе нет Poppler (pdfinfo / pdftotext / pdftoppm), поэтому те же функции
# берутся из системных фреймворков macOS через final/tools/pdfqa.swift:
# PDFKit читает метаданные и текст, AppKit растеризует страницы.
#
# Что делает:
#   1. печатает метаданные и число страниц;
#   2. извлекает текст и проверяет основные разделы, V-01…V-17 и кириллицу;
#   3. рендерит каждую страницу в PNG;
#   4. собирает contact sheets партиями по 12 страниц.
#
# Все изображения складываются в final/.build/qa — каталог исключён из Git.
#
# Запуск:  ./final/render_for_qa.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

PDF="${1:-final/cards-personalized-amount-chips-product-specification.pdf}"
BUILD_DIR="final/.build"
QA_DIR="${BUILD_DIR}/qa"
SCALE="${SCALE:-2}"        # множитель растеризации страниц
BATCH="${BATCH:-12}"       # страниц на один contact sheet
COLS="${COLS:-4}"          # колонок в contact sheet
THUMB="${THUMB:-460}"      # ширина миниатюры, px

if [ ! -s "${PDF}" ]; then
  echo "ОШИБКА: нет файла ${PDF} или он пуст." >&2
  echo "Сначала соберите PDF: ./final/build_pdf.sh" >&2
  exit 1
fi

if ! command -v swiftc >/dev/null 2>&1; then
  cat >&2 <<'MSG'
ОШИБКА: не найден swiftc — растеризовать страницы нечем.

Инструмент проверки собирается из final/tools/pdfqa.swift и использует
системные фреймворки PDFKit и AppKit. Нужны Xcode Command Line Tools.
Скрипт ничего не устанавливает.
MSG
  exit 1
fi

mkdir -p "${QA_DIR}"
PDFQA="${BUILD_DIR}/pdfqa"

echo "Сборка инструмента проверки…"
swiftc -O final/tools/pdfqa.swift -o "${PDFQA}"

echo
echo "=================== МЕТАДАННЫЕ ==================="
"${PDFQA}" info "${PDF}"

PAGES="$("${PDFQA}" info "${PDF}" | awk '/^страниц:/ {print $2}')"

echo
echo "=================== ТЕКСТОВЫЕ ПРОВЕРКИ ==================="
TXT="${QA_DIR}/text.txt"
"${PDFQA}" text "${PDF}" > "${TXT}"
echo "Извлечено символов: $(wc -c < "${TXT}" | tr -d ' ')"

echo
echo "-- Незакрытые проверки V-01…V-17 --"
MISSING_V=0
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17; do
  if grep -q "V-${i}" "${TXT}"; then
    printf '  V-%s: есть\n' "${i}"
  else
    printf '  V-%s: ОТСУТСТВУЕТ\n' "${i}"
    MISSING_V=$((MISSING_V + 1))
  fi
done
echo "  Отсутствует: ${MISSING_V} из 17"

echo
echo "-- Основные разделы --"
MISSING_S=0
while IFS= read -r section; do
  [ -z "${section}" ] && continue
  if grep -qF "${section}" "${TXT}"; then
    printf '  есть:        %s\n' "${section}"
  else
    printf '  ОТСУТСТВУЕТ: %s\n' "${section}"
    MISSING_S=$((MISSING_S + 1))
  fi
done <<'SECTIONS'
Условные обозначения
Executive summary
Проблема и гипотеза
Цели и ожидаемый эффект
Scope и out of scope
Пользовательские сценарии
UX и состояния блока чипсов
Ключ персонализации
Источники и правила отбора истории
Алгоритм формирования чипсов
Псевдокод
Основные и пограничные примеры
Fallback
Лимиты и available balance
Аналитика и события
Эксперимент и метрики
Риски и guardrails
Rollout, rollback и мониторинг
Ключевые acceptance criteria
Незакрытые проверки
Launch gates
Открытые решения
Как подготовлена и проверена спецификация
Полный source of truth
SECTIONS
echo "  Отсутствует разделов: ${MISSING_S}"

echo
echo "-- Кириллица и целостность текста --"
/usr/bin/python3 - "${TXT}" <<'PY'
import re, sys, unicodedata
raw = open(sys.argv[1], encoding="utf-8").read()
cyr = len(re.findall(r"[А-Яа-яЁё]", raw))
lat = len(re.findall(r"[A-Za-z]", raw))
print("  кириллических букв: %d" % cyr)
print("  латинских букв:     %d" % lat)

# Признаки повреждённого текста: replacement character, нулевые байты,
# управляющие символы вне переводов строки и табуляции.
bad = {
    "U+FFFD (replacement)": raw.count("�"),
    "нулевой байт":         raw.count("\x00"),
}
ctrl = sum(1 for ch in raw
           if unicodedata.category(ch) == "Cc" and ch not in "\n\r\t")
bad["управляющие символы"] = ctrl
for name, n in bad.items():
    print("  %-22s %d %s" % (name + ":", n, "OK" if n == 0 else "<-- ПРОБЛЕМА"))

# Незаполненный шаблонный текст.
placeholders = ["TODO", "TBD", "FIXME", "Lorem ipsum", "XXXX", "PLACEHOLDER",
                "{{", "}}", "%s", "заглушка"]
hits = [p for p in placeholders if p in raw]
print("  placeholder-текст:     %s" % (", ".join(hits) if hits else "не найден — OK"))

# Проверка кириллической выборки ключевых терминов: если бы шрифт
# не содержал кириллицы, эти строки не извлеклись бы.
for probe in ["персонализаци", "чипс", "медиан", "ЗАПРЕЩЁН", "Withdraw"]:
    print("  проба «%s»: %s" % (probe, "найдена" if probe in raw else "НЕ НАЙДЕНА"))

# Идентификаторы с подчёркиванием сверяются по нормализованному тексту.
# Chrome позиционирует каждый глиф отдельным оператором, а PDFKit при
# группировке вставляет перевод строки перед подчёркиванием: «card_id»
# извлекается как «card» + перевод строки + «id». На отображение это
# не влияет — только на посимвольный поиск по извлечённому тексту.
flat = re.sub(r"[\s_]+", "", raw)
print()
print("  -- идентификаторы (сверка по нормализованному тексту) --")
for ident in ["user_id", "card_id", "operation_type", "currency",
              "fallback_reason", "history_size", "available_balance"]:
    needle = re.sub(r"[\s_]+", "", ident)
    print("  %-20s %s" % (ident + ":", "есть" if needle in flat else "ОТСУТСТВУЕТ"))

key = re.sub(r"[\s_+]+", "", "user_id + card_id + operation_type + currency")
flat_key = re.sub(r"[\s_+]+", "", raw)
print("  ключ персонализации целиком: %s"
      % ("есть" if key in flat_key else "ОТСУТСТВУЕТ"))
PY

echo
echo "=================== РЕНДЕР СТРАНИЦ ==================="
rm -f "${QA_DIR}"/page-*.png "${QA_DIR}"/contact-*.png
"${PDFQA}" render "${PDF}" "${QA_DIR}" "${SCALE}"

echo
echo "=================== CONTACT SHEETS ==================="
first=1
while [ "${first}" -le "${PAGES}" ]; do
  last=$((first + BATCH - 1))
  [ "${last}" -gt "${PAGES}" ] && last="${PAGES}"
  out="$(printf '%s/contact-%03d-%03d.png' "${QA_DIR}" "${first}" "${last}")"
  "${PDFQA}" contact "${PDF}" "${out}" "${first}" "${last}" "${COLS}" "${THUMB}"
  first=$((last + 1))
done

echo
echo "Страниц: ${PAGES}"
echo "PNG и contact sheets: ${QA_DIR} (каталог исключён из Git)"
echo "Текст: ${TXT}"
