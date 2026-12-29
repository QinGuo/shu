#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ZIP_PATH="$REPO_ROOT/.local/build/chapter1-web/itch/shu-itch-web.zip"
BUTLER_BIN="${BUTLER_BIN:-$HOME/.local/bin/butler}"
USER_VERSION="${USER_VERSION:-0.6.0-web-pwa}"
ITCH_DIR="$REPO_ROOT/.local/build/chapter1-web/itch"
WEB_DIR="$REPO_ROOT/.local/build/chapter1-web/web"

if [[ "${1:-}" == "--check" ]]; then
  echo "=== itch.io Release Candidate Preflight Check ($USER_VERSION) ==="
  REQUIRED_ASSETS=(
    "$ZIP_PATH"
    "$ITCH_DIR/itch_cover_630x500.png"
    "$ITCH_DIR/itch_store_description.html"
    "$ITCH_DIR/xiaohongshu_launch_copy.md"
    "$WEB_DIR/itch-kit/index.html"
  )
  for f in "${REQUIRED_ASSETS[@]}"; do
    if [[ ! -f "$f" ]]; then
      echo "ERROR: missing release asset: $f"
      exit 1
    fi
    echo "  [OK] $(basename "$f") ($(du -h "$f" | cut -f1))"
  done

  python3 - "$ZIP_PATH" <<'PY'
import sys, zipfile
zip_path = sys.argv[1]
required = [
    "index.html", "index.js", "index.wasm", "index.pck",
    "chengdu.pck", "hangzhou.pck", "sword_arts.pck",
    "manifest.webmanifest", "sw.js",
]
with zipfile.ZipFile(zip_path, "r") as zf:
    bad = zf.testzip()
    if bad is not None:
        raise SystemExit(f"ERROR: corrupt zip entry: {bad}")
    names = {info.filename: info.file_size for info in zf.infolist()}
    missing = [r for r in required if r not in names]
    if missing:
        raise SystemExit(f"ERROR: missing files inside zip: {missing}")
    idx_mb = names["index.pck"] / 1e6
    hz_mb = names["hangzhou.pck"] / 1e6
    cd_mb = names["chengdu.pck"] / 1e6
    sa_mb = names["sword_arts.pck"] / 1e6
    print(f"  [OK] ZIP CRC valid ({len(names)} entries)")
    print(f"  [OK] index.pck={idx_mb:.2f}/36.00 MB, hangzhou.pck={hz_mb:.2f}/68.50 MB, chengdu.pck={cd_mb:.2f} MB, sword_arts.pck={sa_mb:.2f} MB")
    if idx_mb > 36.00:
        raise SystemExit(f"ERROR: index.pck exceeds 36.00 MB budget ({idx_mb:.2f} MB)")
    if hz_mb > 68.50:
        raise SystemExit(f"ERROR: hangzhou.pck exceeds 68.50 MB budget ({hz_mb:.2f} MB)")
PY

  if [[ -x "$BUTLER_BIN" ]]; then
    echo "  [OK] butler: $("$BUTLER_BIN" --version 2>&1 | head -n1)"
  else
    echo "  [WARN] butler binary not found at $BUTLER_BIN"
  fi
  CREDS_FILE="${HOME}/.config/itch/butler_creds"
  if [[ -n "${BUTLER_API_KEY:-}" || -f "$CREDS_FILE" ]]; then
    echo "  [OK] itch.io credentials: ready"
  else
    echo "  [INFO] itch.io credentials: unauthenticated — awaiting user 'butler login' or BUTLER_API_KEY"
  fi
  echo "PREFLIGHT_OK"
  exit 0
fi

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <itch-username>/<game-slug> [channel=html5]"
  echo "       $0 --check"
  echo "Example: $0 qinguo/shu-sword-scroll html5"
  exit 2
fi

TARGET="$1"
CHANNEL="${2:-html5}"

if [[ ! -x "$BUTLER_BIN" ]]; then
  echo "Error: butler binary not found at $BUTLER_BIN"
  exit 1
fi

if [[ ! -f "$ZIP_PATH" ]]; then
  echo "Error: clean itch ZIP missing at $ZIP_PATH"
  echo "Run: python3 $REPO_ROOT/tools/build_chapter1_web.py"
  exit 1
fi

CREDS_FILE="${HOME}/.config/itch/butler_creds"
if [[ -z "${BUTLER_API_KEY:-}" && ! -f "$CREDS_FILE" ]]; then
  echo "itch.io 尚未授权登录。请二选一完成一次绑定："
  echo "  1) 浏览器扫码/登录授权：$BUTLER_BIN login"
  echo "  2) 从 https://itch.io/user/settings/api-keys 复制 API Key 后运行："
  echo "     export BUTLER_API_KEY='<你的API_Key>' && $0 $TARGET $CHANNEL"
  exit 1
fi

exec "$BUTLER_BIN" push "$ZIP_PATH" "${TARGET}:${CHANNEL}" --userversion "$USER_VERSION"
