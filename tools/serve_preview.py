"""Serve only the local Web build; no third-party modules or remote binding."""
import argparse
import gzip
import shutil
import webbrowser
from functools import partial
from http import HTTPStatus
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from tempfile import TemporaryDirectory


WEB_ASSETS = ("index.wasm", "index.pck", "index.js")


def prepare_gzip(directory: Path) -> None:
    sources = [directory / name for name in WEB_ASSETS]
    for source in sources:
        if not source.is_file():
            raise SystemExit(f"Web export missing {source}")
    # Stage each whole representation before exposing it to any local request.
    with TemporaryDirectory(dir=directory) as staging:
        for source in sources:
            target = Path(staging) / (source.name + ".gz")
            original = source.stat()
            with source.open("rb") as data, target.open("wb") as output:
                with gzip.GzipFile(filename="", mode="wb", fileobj=output, compresslevel=7, mtime=0) as encoded:
                    shutil.copyfileobj(data, encoded)
            current = source.stat()
            if ((original.st_ino, original.st_size, original.st_mtime_ns)
                    != (current.st_ino, current.st_size, current.st_mtime_ns)):
                raise SystemExit(f"Web export changed while compressing {source}")
            size = target.stat().st_size
            if size < current.st_size:
                target.replace(directory / target.name)
                print(f"{source.name}: {current.st_size:,} -> {size:,} bytes (gzip)")


def client_accepts_gzip(headers) -> bool:
    quality = {}
    for header in headers:
        for preference in header.lower().split(","):
            encoding, _, attribute = preference.strip().partition(";")
            weight = 1.0
            if attribute:
                name, _, value = attribute.strip().partition("=")
                if name.strip() != "q":
                    continue
                try:
                    weight = float(value)
                except ValueError:
                    weight = 0.0
            quality[encoding] = weight if 0.0 <= weight <= 1.0 else 0.0
    gzip_weight = quality.get("gzip", quality.get("*", 0.0))
    return gzip_weight > 0 and gzip_weight >= quality.get("identity", 0.0)


class ExportPreviewHandler(SimpleHTTPRequestHandler):
    # Reset on every request, including HEAD and conditional requests.
    _encoded_path = None
    _vary_encoding = False
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm"}

    def send_head(self):
        self._encoded_path = None
        self._vary_encoding = False
        translated = super().translate_path(self.path)
        original = Path(translated)
        if original.name in WEB_ASSETS and not translated.endswith("/") and original.is_file():
            sidecar = original.with_name(original.name + ".gz")
            self._vary_encoding = (sidecar.is_file()
                                   and sidecar.stat().st_mtime_ns >= original.stat().st_mtime_ns)
            if (self._vary_encoding and "Range" not in self.headers
                    and client_accepts_gzip(self.headers.get_all("Accept-Encoding", []))):
                self._encoded_path = sidecar
        return super().send_head()

    def translate_path(self, path):
        return str(self._encoded_path) if self._encoded_path else super().translate_path(path)

    def guess_type(self, path):
        if self._encoded_path is not None:
            path = path.removesuffix(".gz")
        return super().guess_type(path)

    def send_response(self, code, message=None):
        super().send_response(code, message)
        if self._vary_encoding:
            self.send_header("Vary", "Accept-Encoding")
        if self._encoded_path and code in (HTTPStatus.OK, HTTPStatus.NOT_MODIFIED):
            self.send_header("Content-Encoding", "gzip")


class PreviewHandler(ExportPreviewHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--host', default='127.0.0.1', help='Bind address (default 127.0.0.1; use 0.0.0.0 for LAN/Tailscale preview)')
    parser.add_argument('--port', type=int, default=8765)
    parser.add_argument('--open', action='store_true')
    parser.add_argument('--directory', type=Path, help='An exported Web directory containing index.html')
    parser.add_argument('--precompress-only', action='store_true', help='Prepare gzip files alongside the export and exit')
    args = parser.parse_args()
    root = (args.directory or Path(__file__).resolve().parents[1] / '.local' / 'build' / 'web').resolve()
    if not (root / 'index.html').is_file():
        raise SystemExit('Web build missing. Run tools/build.ps1 with Godot 4.7.2 first.')
    if args.precompress_only:
        prepare_gzip(root)
        return
    display_host = '127.0.0.1' if args.host == '0.0.0.0' else args.host
    url = f'http://{display_host}:{args.port}/'
    handler = ExportPreviewHandler if args.directory is not None else PreviewHandler
    server = ThreadingHTTPServer((args.host, args.port), partial(handler, directory=str(root)))
    print(f'Shu preview ({args.host}:{args.port}): {url}', flush=True)
    if args.open:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == '__main__':
    main()
