#!/usr/bin/env python3
"""Isolated headless Google Chrome WebGL2 + Web Audio Ogg decode verifier.

Uses pure Python 3 stdlib (RFC-6455 WebSocket client over CDP) with an isolated
temporary --user-data-dir so the user's desktop Chrome profile is never touched.
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import shutil
import socket
import struct
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request
from pathlib import Path

DEFAULT_CHROME = "/usr/bin/google-chrome"
TEST_VOICES = [
    "/voices/bark_xiaotang_duet.ogg",
    "/voices/bark_hongying_liuhuo.ogg",
    "/voices/gd_8416d24f1064.ogg",
    "/voices/ch4_03_b00.ogg",
    "/voices/ch2_02_b00.ogg",
]
ITCH_REQUIRED_TEXT = [
    "26 座宋韵水墨 3D 立体名景棋盘",
    "39 MB",
    "852 条离线角色配音",
]


def find_free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return int(s.getsockname()[1])


class CdpClient:
    """Minimal synchronous RFC-6455 WebSocket client for Chrome DevTools Protocol."""

    def __init__(self, ws_url: str, timeout: float = 30.0) -> None:
        parsed = urllib.parse.urlparse(ws_url)
        host = parsed.hostname or "127.0.0.1"
        port = parsed.port or 80
        path = parsed.path or "/"
        if parsed.query:
            path += "?" + parsed.query
        self.sock = socket.create_connection((host, port), timeout=timeout)
        self.sock.settimeout(timeout)
        key = base64.b64encode(os.urandom(16)).decode("ascii")
        req = (
            f"GET {path} HTTP/1.1\r\n"
            f"Host: {host}:{port}\r\n"
            "Upgrade: websocket\r\n"
            "Connection: Upgrade\r\n"
            f"Sec-WebSocket-Key: {key}\r\n"
            "Sec-WebSocket-Version: 13\r\n\r\n"
        )
        self.sock.sendall(req.encode("ascii"))
        buf = b""
        while b"\r\n\r\n" not in buf:
            chunk = self.sock.recv(4096)
            if not chunk:
                raise RuntimeError("WebSocket handshake closed early")
            buf += chunk
        header, rest = buf.split(b"\r\n\r\n", 1)
        if b"101 " not in header.split(b"\r\n", 1)[0]:
            raise RuntimeError(f"WebSocket handshake failed: {header!r}")
        expected = base64.b64encode(
            hashlib.sha1((key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").encode("ascii")).digest()
        ).decode("ascii")
        if expected.encode("ascii") not in header:
            raise RuntimeError("Invalid Sec-WebSocket-Accept header")
        self._buf = bytearray(rest)
        self._next_id = 1
        self.events: list[dict] = []

    def _read_exact(self, n: int) -> bytes:
        while len(self._buf) < n:
            chunk = self.sock.recv(65536)
            if not chunk:
                raise RuntimeError("WebSocket EOF")
            self._buf.extend(chunk)
        out = bytes(self._buf[:n])
        del self._buf[:n]
        return out

    def _send_frame(self, opcode: int, payload: bytes) -> None:
        mask = os.urandom(4)
        length = len(payload)
        header = bytearray([0x80 | opcode])
        if length < 126:
            header.append(0x80 | length)
        elif length < 65536:
            header.append(0x80 | 126)
            header.extend(struct.pack("!H", length))
        else:
            header.append(0x80 | 127)
            header.extend(struct.pack("!Q", length))
        header.extend(mask)
        masked = bytes(b ^ mask[i % 4] for i, b in enumerate(payload))
        self.sock.sendall(bytes(header) + masked)

    def _recv_message(self) -> str:
        fragments: list[bytes] = []
        while True:
            b0, b1 = self._read_exact(2)
            fin = (b0 & 0x80) != 0
            opcode = b0 & 0x0F
            masked = (b1 & 0x80) != 0
            length = b1 & 0x7F
            if length == 126:
                length = struct.unpack("!H", self._read_exact(2))[0]
            elif length == 127:
                length = struct.unpack("!Q", self._read_exact(8))[0]
            mask = self._read_exact(4) if masked else b""
            data = self._read_exact(length)
            if masked:
                data = bytes(b ^ mask[i % 4] for i, b in enumerate(data))
            if opcode == 0x8:
                raise RuntimeError("WebSocket closed by Chrome")
            if opcode == 0x9:
                self._send_frame(0xA, data)
                continue
            if opcode == 0xA:
                continue
            fragments.append(data)
            if fin:
                return b"".join(fragments).decode("utf-8", errors="replace")

    def call(self, method: str, params: dict | None = None, timeout: float | None = None) -> dict:
        cid = self._next_id
        self._next_id += 1
        old_to = self.sock.gettimeout()
        if timeout is not None:
            self.sock.settimeout(timeout)
        try:
            msg = {"id": cid, "method": method}
            if params:
                msg["params"] = params
            self._send_frame(0x1, json.dumps(msg).encode("utf-8"))
            while True:
                raw = self._recv_message()
                obj = json.loads(raw)
                if obj.get("id") == cid:
                    if "error" in obj:
                        raise RuntimeError(f"CDP {method} error: {obj['error']}")
                    return obj.get("result", {})
                self.events.append(obj)
        finally:
            self.sock.settimeout(old_to)

    def evaluate(self, expression: str, await_promise: bool = False, timeout: float = 30.0):
        res = self.call(
            "Runtime.evaluate",
            {
                "expression": expression,
                "returnByValue": True,
                "awaitPromise": await_promise,
            },
            timeout=timeout,
        )
        if "exceptionDetails" in res:
            raise RuntimeError(f"JS exception: {res['exceptionDetails']}")
        return res.get("result", {}).get("value")

    def close(self) -> None:
        try:
            self._send_frame(0x8, b"")
        except Exception:
            pass
        try:
            self.sock.close()
        except Exception:
            pass


def wait_for_cdp_page(port: int, timeout: float = 15.0) -> str:
    deadline = time.monotonic() + timeout
    url = f"http://127.0.0.1:{port}/json/list"
    while time.monotonic() < deadline:
        try:
            with urllib.request.urlopen(url, timeout=2.0) as resp:
                targets = json.loads(resp.read().decode("utf-8"))
            for t in targets:
                if t.get("type") == "page" and t.get("webSocketDebuggerUrl"):
                    return str(t["webSocketDebuggerUrl"])
        except Exception:
            pass
        time.sleep(0.15)
    raise RuntimeError(f"Timed out waiting for Chrome DevTools page target on port {port}")


def collect_errors(events: list[dict]) -> list[str]:
    errs: list[str] = []
    for ev in events:
        m = ev.get("method", "")
        p = ev.get("params", {}) or {}
        if m == "Runtime.exceptionThrown":
            d = p.get("exceptionDetails", {}) or {}
            txt = d.get("text", "")
            exc = (d.get("exception", {}) or {}).get("description", "")
            errs.append(f"EXCEPTION: {txt} {exc}".strip())
        elif m == "Runtime.consoleAPICalled" and p.get("type") == "error":
            args = [str(a.get("value", a.get("description", ""))) for a in p.get("args", [])]
            errs.append("CONSOLE_ERROR: " + " ".join(args))
        elif m == "Log.entryAdded":
            entry = p.get("entry", {}) or {}
            if entry.get("level") == "error":
                errs.append(f"LOG_ERROR: {entry.get('text', '')} ({entry.get('url', '')})")
    return errs


def run_audit(args: argparse.Namespace) -> dict:
    chrome_bin = args.chrome
    if not shutil.which(chrome_bin) and not Path(chrome_bin).is_file():
        raise FileNotFoundError(f"Chrome binary not found: {chrome_bin}")

    port = find_free_port()
    with tempfile.TemporaryDirectory(prefix="shu_chrome_qa_", ignore_cleanup_errors=True) as tmp_dir:
        cmd = [
            chrome_bin,
            "--headless=new",
            f"--user-data-dir={tmp_dir}",
            f"--remote-debugging-port={port}",
            "--remote-allow-origins=*",
            "--no-first-run",
            "--no-default-browser-check",
            "--disable-extensions",
            "--disable-background-networking",
            "--mute-audio",
            "--autoplay-policy=no-user-gesture-required",
            "--ignore-gpu-blocklist",
            "--enable-webgl",
            "--use-gl=angle",
            f"--use-angle={args.angle}",
            "--enable-unsafe-swiftshader",
            "--window-size=1600,900",
            "about:blank",
        ]
        proc = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        cdp: CdpClient | None = None
        try:
            ws_url = wait_for_cdp_page(port, timeout=15.0)
            cdp = CdpClient(ws_url, timeout=max(30.0, args.timeout))
            cdp.call("Page.enable")
            cdp.call("Runtime.enable")
            cdp.call("Log.enable")
            ver = cdp.call("Browser.getVersion")

            t0 = time.monotonic()
            cdp.call("Page.navigate", {"url": args.url})
            ready_info = None
            deadline = t0 + args.timeout
            while time.monotonic() < deadline:
                try:
                    probe = cdp.evaluate(
                        """(() => {
                            const cv = document.getElementById('canvas');
                            const st = document.getElementById('status');
                            const stText = st ? (st.innerText || '').trim().slice(0, 120) : '';
                            const stHidden = !st || st.hidden || st.style.display === 'none' || getComputedStyle(st).display === 'none' || getComputedStyle(st).visibility === 'hidden';
                            const resNames = performance.getEntriesByType('resource').map(r => r.name);
                            const gotWasm = resNames.some(n => /\\/index\\.wasm(\\?|$)/.test(n));
                            const gotPck = resNames.some(n => /\\/index\\.pck(\\?|$)/.test(n));
                            const ready = Boolean(cv && cv.width > 300 && cv.height > 150 && stHidden && gotWasm && gotPck);
                            return {ready, hasCanvas: Boolean(cv), cw: cv ? cv.width : 0, ch: cv ? cv.height : 0, stHidden, gotWasm, gotPck, stText, now: Math.round(performance.now())};
                        })()""",
                        timeout=10.0,
                    )
                    if isinstance(probe, dict) and probe.get("ready"):
                        ready_info = probe
                        break
                    if isinstance(probe, dict):
                        ready_info = probe
                except Exception:
                    pass
                time.sleep(0.25)

            wall_ready_ms = round((time.monotonic() - t0) * 1000.0)
            if not (isinstance(ready_info, dict) and ready_info.get("ready")):
                raise RuntimeError(f"Game canvas did not become ready within {args.timeout}s: last_probe={ready_info}")

            time.sleep(1.5)
            js_metrics = f"""(async () => {{
                const cv = document.getElementById('canvas');
                let glInfo = {{webgl2: false}};
                try {{
                    const probeCv = document.createElement('canvas');
                    const gl = probeCv.getContext('webgl2');
                    if (gl) {{
                        const ext = gl.getExtension('WEBGL_debug_renderer_info');
                        glInfo = {{
                            webgl2: true,
                            version: gl.getParameter(gl.VERSION),
                            renderer: ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER),
                        }};
                    }}
                }} catch (e) {{
                    glInfo = {{webgl2: false, error: String(e)}};
                }}
                const resources = performance.getEntriesByType('resource')
                    .filter(r => /\\/(index\\.js|index\\.wasm|index\\.pck)(\\?|$)/.test(r.name))
                    .map(r => ({{
                        name: r.name.split('/').pop().split('?')[0],
                        transferSize: r.transferSize,
                        encodedBodySize: r.encodedBodySize,
                        decodedBodySize: r.decodedBodySize,
                        duration_ms: Math.round(r.duration),
                    }}));
                const urls = {json.dumps(TEST_VOICES)};
                const audio_decodes = [];
                for (const u of urls) {{
                    const tf0 = performance.now();
                    try {{
                        const resp = await fetch(u, {{cache: 'no-store'}});
                        const buf = await resp.arrayBuffer();
                        const fetch_ms = Math.round((performance.now() - tf0) * 10) / 10;
                        const td0 = performance.now();
                        const ctx = new OfflineAudioContext(2, 48000, 48000);
                        const decoded = await ctx.decodeAudioData(buf.slice(0));
                        const decode_ms = Math.round((performance.now() - td0) * 10) / 10;
                        audio_decodes.push({{
                            url: u,
                            status: resp.status,
                            bytes: buf.byteLength,
                            fetch_ms,
                            decode_ms,
                            duration_s: Math.round(decoded.duration * 100) / 100,
                            sample_rate: decoded.sampleRate,
                            channels: decoded.numberOfChannels,
                        }});
                    }} catch (err) {{
                        audio_decodes.push({{url: u, error: String(err)}});
                    }}
                }}
                return {{
                    nav_to_ready_ms: Math.round(performance.now()),
                    canvas_size: cv ? [cv.width, cv.height] : [0, 0],
                    webgl_info: glInfo,
                    resources,
                    audio_decodes,
                }};
            }})()"""
            metrics = cdp.evaluate(js_metrics, await_promise=True, timeout=45.0)
            metrics["browser"] = ver.get("product", "")
            metrics["url"] = args.url
            metrics["wall_ready_ms"] = wall_ready_ms
            metrics["ready_probe"] = ready_info
            metrics["errors"] = collect_errors(cdp.events)

            if args.screenshot:
                shot = cdp.call("Page.captureScreenshot", {"format": "png"}, timeout=20.0)
                Path(args.screenshot).write_bytes(base64.b64decode(shot["data"]))
                metrics["screenshot"] = args.screenshot

            if args.itch_kit_url:
                cdp.events.clear()
                cdp.call("Page.navigate", {"url": args.itch_kit_url})
                dl = time.monotonic() + 15.0
                while time.monotonic() < dl:
                    rs = cdp.evaluate("document.readyState", timeout=5.0)
                    if rs == "complete":
                        break
                    time.sleep(0.2)
                time.sleep(0.4)
                body_text = cdp.evaluate(
                    "document.body.innerText + '\\n' + Array.from(document.querySelectorAll('textarea')).map(t => t.value).join('\\n')",
                    timeout=5.0,
                ) or ""
                missing = [t for t in ITCH_REQUIRED_TEXT if t not in body_text]
                metrics["itch_kit"] = {
                    "url": args.itch_kit_url,
                    "missing_texts": missing,
                    "errors": collect_errors(cdp.events),
                }
                if args.itch_screenshot:
                    shot2 = cdp.call("Page.captureScreenshot", {"format": "png"}, timeout=20.0)
                    Path(args.itch_screenshot).write_bytes(base64.b64decode(shot2["data"]))
                    metrics["itch_kit"]["screenshot"] = args.itch_screenshot

            return metrics
        finally:
            if cdp is not None:
                cdp.close()
            proc.terminate()
            try:
                proc.wait(timeout=5.0)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait(timeout=3.0)


def main() -> None:
    parser = argparse.ArgumentParser(description="Verify Shu WebGL2 boot and Web Audio Ogg decode in headless Chrome.")
    parser.add_argument("--url", default="http://127.0.0.1:18825/", help="Game Web preview URL.")
    parser.add_argument("--itch-kit-url", default="", help="Optional itch-kit workbench URL to verify.")
    parser.add_argument("--screenshot", default="", help="Optional PNG output path for the game canvas.")
    parser.add_argument("--itch-screenshot", default="", help="Optional PNG output path for the itch-kit page.")
    parser.add_argument("--timeout", type=float, default=45.0, help="Boot timeout in seconds.")
    parser.add_argument("--angle", default="swiftshader", help="ANGLE backend for headless Chrome (default: swiftshader).")
    parser.add_argument("--chrome", default=DEFAULT_CHROME, help="Path to Google Chrome executable.")
    args = parser.parse_args()

    report = run_audit(args)
    print(json.dumps(report, ensure_ascii=False, indent=2))
    bad_audio = [a for a in report.get("audio_decodes", []) if "error" in a or a.get("status") != 200]
    missing_itch = (report.get("itch_kit") or {}).get("missing_texts", [])
    if not report.get("webgl_info", {}).get("webgl2"):
        sys.exit(2)
    if bad_audio or missing_itch:
        sys.exit(1)


if __name__ == "__main__":
    main()
