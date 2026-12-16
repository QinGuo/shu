#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ZIP_PATH="$REPO_ROOT/.local/build/chapter1-web/itch/shu-itch-web.zip"
BUTLER_BIN="${BUTLER_BIN:-$HOME/.local/bin/butler}"
USER_VERSION="${USER_VERSION:-0.5.0-web-pwa}"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <itch-username>/<game-slug> [channel=html5]"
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
