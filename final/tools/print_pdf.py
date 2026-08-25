#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Печать локального HTML-файла в PDF через уже установленный Chrome в headless-режиме.

Зачем не `chrome --print-to-pdf`: CLI-режим не позволяет задать собственные
header/footer, а встроенный по умолчанию футер печатает URL файла — то есть
абсолютный путь пользователя. Поэтому используется DevTools Protocol
(`Page.printToPDF`) с явными шаблонами колонтитулов.

Зависимости: только стандартная библиотека Python 3 и сам Chrome.
Ничего не скачивается и не устанавливается.

Использование:
    print_pdf.py <input.html> <output.pdf> <chrome-binary>
"""

import base64
import json
import os
import shutil
import socket
import struct
import subprocess
import sys
import tempfile
import time
import urllib.request
from os import urandom

# --- Параметры страницы: A4, поля под колонтитулы -------------------------
PAPER_WIDTH_IN = 8.27
PAPER_HEIGHT_IN = 11.69
MARGIN_TOP_IN = 0.75
MARGIN_BOTTOM_IN = 0.70
MARGIN_SIDE_IN = 0.63

# Колонтитулы. Персональных данных, путей и внешних URL не содержат.
HEADER_HTML = """
<div style="-webkit-print-color-adjust:exact;width:100%;font-size:7.5pt;
     font-family:'Helvetica Neue',Helvetica,Arial,sans-serif;color:#8a8f98;
     padding:0 12mm 0 12mm;margin:0;border:0;">
  <div style="display:flex;justify-content:space-between;
       border-bottom:0.4pt solid #d8dbe0;padding-bottom:2.5pt;">
    <span>Cards &middot; Персонализированные чипсы суммы</span>
    <span>Продуктовая спецификация &middot; submission-версия</span>
  </div>
</div>
"""

FOOTER_HTML = """
<div style="-webkit-print-color-adjust:exact;width:100%;font-size:7.5pt;
     font-family:'Helvetica Neue',Helvetica,Arial,sans-serif;color:#8a8f98;
     padding:0 12mm 0 12mm;margin:0;border:0;">
  <div style="display:flex;justify-content:space-between;
       border-top:0.4pt solid #d8dbe0;padding-top:2.5pt;">
    <span>Запуск заблокирован: V-01…V-17 не закрыты</span>
    <span><span class="pageNumber"></span> / <span class="totalPages"></span></span>
  </div>
</div>
"""


# --- Минимальный WebSocket-клиент (RFC 6455), только то, что нужно CDP ----

class WS(object):
    def __init__(self, url, timeout=120):
        assert url.startswith("ws://")
        rest = url[len("ws://"):]
        hostport, _, path = rest.partition("/")
        path = "/" + path
        host, _, port = hostport.partition(":")
        port = int(port or 80)
        self.sock = socket.create_connection((host, port), timeout=timeout)
        self.sock.settimeout(timeout)
        key = base64.b64encode(urandom(16)).decode()
        req = (
            "GET %s HTTP/1.1\r\n"
            "Host: %s\r\n"
            "Upgrade: websocket\r\n"
            "Connection: Upgrade\r\n"
            "Sec-WebSocket-Key: %s\r\n"
            "Sec-WebSocket-Version: 13\r\n\r\n" % (path, hostport, key)
        )
        self.sock.sendall(req.encode())
        self.buf = b""
        while b"\r\n\r\n" not in self.buf:
            chunk = self.sock.recv(4096)
            if not chunk:
                raise RuntimeError("Chrome закрыл соединение во время WebSocket handshake")
            self.buf += chunk
        head, _, tail = self.buf.partition(b"\r\n\r\n")
        if b"101" not in head.split(b"\r\n")[0]:
            raise RuntimeError("WebSocket handshake не удался: %r" % head.split(b"\r\n")[0])
        self.buf = tail

    def _read(self, n):
        while len(self.buf) < n:
            chunk = self.sock.recv(65536)
            if not chunk:
                raise RuntimeError("Соединение с Chrome разорвано")
            self.buf += chunk
        out, self.buf = self.buf[:n], self.buf[n:]
        return out

    def send(self, text):
        payload = text.encode("utf-8")
        n = len(payload)
        header = bytearray([0x81])
        if n < 126:
            header.append(0x80 | n)
        elif n < 65536:
            header.append(0x80 | 126)
            header += struct.pack(">H", n)
        else:
            header.append(0x80 | 127)
            header += struct.pack(">Q", n)
        mask = urandom(4)
        header += mask
        masked = bytearray(payload)
        for i in range(n):
            masked[i] ^= mask[i % 4]
        self.sock.sendall(bytes(header) + bytes(masked))

    def recv(self):
        """Возвращает одно полное текстовое сообщение (со склейкой фрагментов)."""
        parts = []
        while True:
            b0, b1 = self._read(2)
            fin = b0 & 0x80
            opcode = b0 & 0x0F
            length = b1 & 0x7F
            if length == 126:
                length = struct.unpack(">H", self._read(2))[0]
            elif length == 127:
                length = struct.unpack(">Q", self._read(8))[0]
            data = self._read(length) if length else b""
            if opcode == 0x9:          # ping -> pong
                self.sock.sendall(b"\x8a\x80" + urandom(4))
                continue
            if opcode == 0x8:
                raise RuntimeError("Chrome закрыл WebSocket")
            if opcode in (0x0, 0x1, 0x2):
                parts.append(data)
                if fin:
                    return b"".join(parts).decode("utf-8")

    def close(self):
        try:
            self.sock.close()
        except Exception:
            pass


class CDP(object):
    """Клиент DevTools Protocol поверх одного browser-соединения.

    Страница создаётся явно через `Target.createTarget` и адресуется
    `sessionId` (flatten-режим). Так работа не зависит от того, какие
    служебные target'ы Chrome успел завести к моменту подключения.
    """

    def __init__(self, ws):
        self.ws = ws
        self.next_id = 0
        self.events = []

    def call(self, method, params=None, session=None, timeout_s=180):
        self.next_id += 1
        mid = self.next_id
        msg = {"id": mid, "method": method, "params": params or {}}
        if session:
            msg["sessionId"] = session
        self.ws.send(json.dumps(msg))
        deadline = time.time() + timeout_s
        while time.time() < deadline:
            got = json.loads(self.ws.recv())
            if got.get("id") == mid:
                if "error" in got:
                    raise RuntimeError("CDP %s: %s" % (method, got["error"]))
                return got.get("result", {})
            if "method" in got:
                self.events.append(got)
        raise RuntimeError("CDP %s: таймаут ответа" % method)

    def wait_event(self, method, session=None, timeout_s=120):
        def match(e):
            return (e.get("method") == method
                    and (session is None or e.get("sessionId") == session))
        for e in self.events:
            if match(e):
                return e
        deadline = time.time() + timeout_s
        while time.time() < deadline:
            got = json.loads(self.ws.recv())
            if match(got):
                return got
            self.events.append(got)
        raise RuntimeError("Событие %s не получено" % method)


def browser_ws_url(port, attempts=150):
    for _ in range(attempts):
        try:
            raw = urllib.request.urlopen(
                "http://127.0.0.1:%d/json/version" % port, timeout=2).read()
            url = json.loads(raw.decode()).get("webSocketDebuggerUrl")
            if url:
                return url
        except Exception:
            pass
        time.sleep(0.2)
    raise RuntimeError("DevTools на порту %d не отвечает" % port)


def read_devtools_port(profile_dir, attempts=150):
    path = os.path.join(profile_dir, "DevToolsActivePort")
    for _ in range(attempts):
        if os.path.exists(path):
            try:
                with open(path) as fh:
                    return int(fh.readline().strip())
            except Exception:
                pass
        time.sleep(0.1)
    raise RuntimeError("Chrome не сообщил порт DevTools (файл DevToolsActivePort отсутствует)")


def main():
    if len(sys.argv) != 4:
        sys.stderr.write(__doc__)
        return 2
    html_path = os.path.abspath(sys.argv[1])
    pdf_path = os.path.abspath(sys.argv[2])
    chrome = sys.argv[3]

    if not os.path.isfile(html_path):
        sys.stderr.write("ОШИБКА: нет входного файла %s\n" % html_path)
        return 1

    file_url = "file://" + urllib.request.pathname2url(html_path)
    profile = tempfile.mkdtemp(prefix="chrome-print-profile-")
    proc = None
    ws = None
    try:
        proc = subprocess.Popen(
            [chrome,
             "--headless=new",
             "--disable-gpu",
             "--no-first-run",
             "--no-default-browser-check",
             "--hide-scrollbars",
             "--force-device-scale-factor=1",
             "--user-data-dir=" + profile,
             "--remote-debugging-port=0",
             "about:blank"],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        port = read_devtools_port(profile)
        ws = WS(browser_ws_url(port))
        cdp = CDP(ws)

        target = cdp.call("Target.createTarget", {"url": "about:blank"})["targetId"]
        sid = cdp.call("Target.attachToTarget",
                       {"targetId": target, "flatten": True})["sessionId"]

        cdp.call("Page.enable", session=sid)
        cdp.call("Page.navigate", {"url": file_url}, session=sid)
        cdp.wait_event("Page.loadEventFired", session=sid)
        # Ждём готовности шрифтов и завершения раскладки перед печатью.
        cdp.call("Runtime.evaluate", {
            "expression": "document.fonts.ready.then(()=>{"
                          "document.body.getBoundingClientRect();return true;})",
            "awaitPromise": True, "returnByValue": True}, session=sid)

        res = cdp.call("Page.printToPDF", {
            "printBackground": True,
            "preferCSSPageSize": False,
            "paperWidth": PAPER_WIDTH_IN,
            "paperHeight": PAPER_HEIGHT_IN,
            "marginTop": MARGIN_TOP_IN,
            "marginBottom": MARGIN_BOTTOM_IN,
            "marginLeft": MARGIN_SIDE_IN,
            "marginRight": MARGIN_SIDE_IN,
            "displayHeaderFooter": True,
            "headerTemplate": HEADER_HTML,
            "footerTemplate": FOOTER_HTML,
            "scale": 1.0,
            "transferMode": "ReturnAsStream",
        }, session=sid)

        handle = res["stream"]
        with open(pdf_path, "wb") as out:
            while True:
                chunk = cdp.call("IO.read", {"handle": handle, "size": 524288},
                                 session=sid)
                data = chunk.get("data", "")
                if data:
                    out.write(base64.b64decode(data) if chunk.get("base64Encoded")
                              else data.encode("latin-1"))
                if chunk.get("eof"):
                    break
        cdp.call("IO.close", {"handle": handle}, session=sid)
        try:
            cdp.call("Browser.close", timeout_s=10)
        except Exception:
            pass
    finally:
        if ws:
            ws.close()
        if proc:
            try:
                proc.wait(timeout=10)
            except Exception:
                proc.kill()
        shutil.rmtree(profile, ignore_errors=True)

    size = os.path.getsize(pdf_path)
    if size <= 0:
        sys.stderr.write("ОШИБКА: получен пустой PDF\n")
        return 1
    print("PDF записан: %s (%d байт)" % (pdf_path, size))
    return 0


if __name__ == "__main__":
    sys.exit(main())
