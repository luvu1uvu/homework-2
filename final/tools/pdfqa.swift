// pdfqa — проверка готового PDF средствами macOS (PDFKit + AppKit).
//
// В системе нет Poppler (pdfinfo / pdftotext / pdftoppm) и нет Python-библиотек
// для PDF. Установка запрещена условиями этапа, поэтому те же функции берутся
// из системных фреймворков: PDFKit читает метаданные и текст, AppKit
// растеризует страницы в PNG и собирает contact sheets.
//
// Сборка:  swiftc -O pdfqa.swift -o pdfqa
// Команды:
//   pdfqa info    <pdf>
//   pdfqa text    <pdf> [номер-страницы-с-1]
//   pdfqa render  <pdf> <выходной-каталог> <масштаб>
//   pdfqa contact <pdf> <выходной-png> <первая> <последняя> <колонок> <ширина-миниатюры>

import Foundation
import AppKit
import PDFKit

func die(_ message: String) -> Never {
    FileHandle.standardError.write(("ОШИБКА: " + message + "\n").data(using: .utf8)!)
    exit(1)
}

func writePNG(_ image: NSImage, to path: String) {
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else {
        die("не удалось закодировать PNG: \(path)")
    }
    do { try png.write(to: URL(fileURLWithPath: path)) }
    catch { die("не удалось записать \(path): \(error)") }
}

let args = CommandLine.arguments
guard args.count >= 3 else {
    die("использование: pdfqa <info|text|render|contact> <pdf> [...]")
}
let command = args[1]
let pdfPath = args[2]
guard FileManager.default.fileExists(atPath: pdfPath) else { die("нет файла \(pdfPath)") }
guard let doc = PDFDocument(url: URL(fileURLWithPath: pdfPath)) else {
    die("PDFKit не смог открыть файл \(pdfPath) — файл повреждён или это не PDF")
}

switch command {

case "info":
    let attrs = doc.documentAttributes ?? [:]
    let bytes = ((try? FileManager.default.attributesOfItem(atPath: pdfPath))?[.size] as? Int) ?? 0
    print("файл:            \(pdfPath)")
    print("размер, байт:    \(bytes)")
    print("страниц:         \(doc.pageCount)")
    print("зашифрован:      \(doc.isEncrypted)")
    print("заблокирован:    \(doc.isLocked)")
    print("версия PDF:      \(doc.majorVersion).\(doc.minorVersion)")
    for key in ["Title", "Author", "Subject", "Creator", "Producer", "Keywords"] {
        if let v = attrs[PDFDocumentAttribute(rawValue: key)] {
            print("\(key.padding(toLength: 16, withPad: " ", startingAt: 0))\(v)")
        }
    }
    var sizes = Set<String>()
    for i in 0..<doc.pageCount {
        guard let page = doc.page(at: i) else { continue }
        let b = page.bounds(for: .mediaBox)
        let mmW = b.width * 25.4 / 72.0
        let mmH = b.height * 25.4 / 72.0
        sizes.insert(String(format: "%.0fx%.0f pt (%.0fx%.0f mm) rot=%d",
                            b.width, b.height, mmW, mmH, page.rotation))
    }
    print("размеры страниц: \(sizes.sorted().joined(separator: " | "))")

case "text":
    if args.count >= 4, let n = Int(args[3]) {
        guard n >= 1 && n <= doc.pageCount else { die("страница \(n) вне диапазона 1…\(doc.pageCount)") }
        print(doc.page(at: n - 1)?.string ?? "")
    } else {
        for i in 0..<doc.pageCount {
            print("===== СТРАНИЦА \(i + 1) =====")
            print(doc.page(at: i)?.string ?? "")
        }
    }

case "render":
    guard args.count >= 5 else { die("использование: pdfqa render <pdf> <каталог> <масштаб>") }
    let outDir = args[3]
    let scale = Double(args[4]) ?? 2.0
    try? FileManager.default.createDirectory(atPath: outDir,
                                             withIntermediateDirectories: true)
    for i in 0..<doc.pageCount {
        guard let page = doc.page(at: i) else { continue }
        let b = page.bounds(for: .mediaBox)
        let size = NSSize(width: b.width * CGFloat(scale), height: b.height * CGFloat(scale))
        let thumb = page.thumbnail(of: size, for: .mediaBox)
        let name = String(format: "page-%03d.png", i + 1)
        writePNG(thumb, to: (outDir as NSString).appendingPathComponent(name))
    }
    print("отрендерено страниц: \(doc.pageCount) → \(outDir) (масштаб \(scale))")

case "contact":
    guard args.count >= 8 else {
        die("использование: pdfqa contact <pdf> <png> <первая> <последняя> <колонок> <ширина>")
    }
    let outPath = args[3]
    let first = max(1, Int(args[4]) ?? 1)
    let last = min(doc.pageCount, Int(args[5]) ?? doc.pageCount)
    let cols = max(1, Int(args[6]) ?? 4)
    let thumbW = CGFloat(Int(args[7]) ?? 380)
    guard first <= last else { die("пустой диапазон страниц") }

    let count = last - first + 1
    let rows = Int(ceil(Double(count) / Double(cols)))
    // Пропорции берём с первой страницы диапазона: документ однороден по формату.
    let refBounds = doc.page(at: first - 1)?.bounds(for: .mediaBox)
        ?? CGRect(x: 0, y: 0, width: 595, height: 842)
    let thumbH = thumbW * refBounds.height / refBounds.width
    let gap: CGFloat = 14
    let label: CGFloat = 20
    let sheet = NSSize(width: CGFloat(cols) * thumbW + CGFloat(cols + 1) * gap,
                       height: CGFloat(rows) * (thumbH + label) + CGFloat(rows + 1) * gap)

    let image = NSImage(size: sheet)
    image.lockFocus()
    NSColor(calibratedWhite: 0.90, alpha: 1).setFill()
    NSBezierPath(rect: NSRect(origin: .zero, size: sheet)).fill()

    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 13, weight: .semibold),
        .foregroundColor: NSColor.black,
    ]

    for idx in 0..<count {
        let pageNo = first + idx
        let col = idx % cols
        let row = idx / cols
        let x = gap + CGFloat(col) * (thumbW + gap)
        // Первая строка сетки должна оказаться сверху: ось Y в AppKit направлена вверх.
        let yTop = sheet.height - gap - CGFloat(row) * (thumbH + label + gap)
        let y = yTop - thumbH

        guard let page = doc.page(at: pageNo - 1) else { continue }
        let thumb = page.thumbnail(of: NSSize(width: thumbW * 2, height: thumbH * 2),
                                   for: .mediaBox)
        let frame = NSRect(x: x, y: y, width: thumbW, height: thumbH)
        NSColor.white.setFill()
        NSBezierPath(rect: frame).fill()
        thumb.draw(in: frame)
        NSColor(calibratedWhite: 0.55, alpha: 1).setStroke()
        let border = NSBezierPath(rect: frame)
        border.lineWidth = 1
        border.stroke()
        ("стр. \(pageNo)" as NSString).draw(at: NSPoint(x: x + 2, y: y - label + 3),
                                            withAttributes: attrs)
    }
    image.unlockFocus()
    writePNG(image, to: outPath)
    print("contact sheet: страницы \(first)–\(last) → \(outPath)")

default:
    die("неизвестная команда \(command)")
}
