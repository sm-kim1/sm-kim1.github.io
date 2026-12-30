#!/usr/bin/env bash
# Linux/macOS용 포트폴리오 PDF 생성 스크립트 (Windows에서는 scripts/make-pdf.ps1 사용)
# 사용: scripts/make-pdf.sh [경로] [출력파일]  -> 기본 /print/ -> portfolio_sangmin.pdf
# 환경변수: BASE_URL (기본 http://127.0.0.1:4000), BROWSER_PATH (Chrome/Chromium 실행 파일 경로)
set -euo pipefail
cd "$(dirname "$0")/.."
PAGE="${1:-/print/}"
OUT="${2:-portfolio_sangmin.pdf}"
BASE_URL="${BASE_URL:-http://127.0.0.1:4000}"

curl -sf -o /dev/null "${BASE_URL}${PAGE}" || {
  echo "jekyll serve 먼저 실행 필요 (bundle exec jekyll serve --host 127.0.0.1 --port 4000)" >&2
  exit 1
}

CHROME="${BROWSER_PATH:-}"
if [ -z "$CHROME" ]; then
  for candidate in google-chrome chromium chromium-browser; do
    if command -v "$candidate" >/dev/null 2>&1; then
      CHROME="$(command -v "$candidate")"
      break
    fi
  done
fi

if [ -z "$CHROME" ]; then
  echo "Chrome 또는 Chromium을 찾을 수 없습니다. BROWSER_PATH를 지정하거나 Windows에서는 scripts/make-pdf.ps1을 사용하세요." >&2
  exit 1
fi

TMPDIR_RUN="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_RUN"' EXIT
TMPPDF="$TMPDIR_RUN/fresh.pdf"
PROFILE="$TMPDIR_RUN/profile"

"$CHROME" --headless=new --disable-gpu --no-first-run --no-default-browser-check \
  --user-data-dir="$PROFILE" \
  --no-pdf-header-footer \
  --run-all-compositor-stages-before-draw \
  --virtual-time-budget=5000 \
  --print-to-pdf="$TMPPDF" \
  "${BASE_URL}${PAGE}"

[ -s "$TMPPDF" ] || { echo "PDF 생성 실패: 브라우저가 파일을 만들지 않았음" >&2; exit 1; }

cp "$TMPPDF" "$OUT"
echo "생성 완료: $OUT ($(du -h "$OUT" | cut -f1))"
