#!/usr/bin/env bash
# 仮 UI（OnGUI）用の日本語フォント Noto Sans JP（SIL Open Font License）を取ってきて、
# Assets/LunarTrails/Resources/Fonts/NotoSansJP-Regular.ttf に置く。
# ブラウザ版の譜面エディタでは、これがないと日本語が表示されない（docs/chart-editor-web.md）。
# フォントは大きい（約 5.7 MB）ので、リポジトリには入れず、書き出す前にこのスクリプトで用意する。
# Windows では Git Bash で動かす。
set -euo pipefail

cd "$(dirname "$0")/.."
DEST="Assets/LunarTrails/Resources/Fonts/NotoSansJP-Regular.ttf"
URL="https://registry.npmjs.org/@expo-google-fonts/noto-sans-jp/-/noto-sans-jp-0.4.4.tgz"
SHA256="6255ea4692e97ef27330304fb96fd650f9111f868cd585fcf2802d42823930e5"

if [ -f "$DEST" ] && echo "$SHA256  $DEST" | sha256sum -c --status 2>/dev/null; then
  echo "すでにあります：$DEST"
  exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
curl -fsSL -o "$work/font.tgz" "$URL"
tar -xzf "$work/font.tgz" -C "$work" package/400Regular/NotoSansJP_400Regular.ttf
echo "$SHA256  $work/package/400Regular/NotoSansJP_400Regular.ttf" | sha256sum -c --status \
  || { echo "フォントの中身が想定と違います（$URL）" >&2; exit 1; }
mkdir -p "$(dirname "$DEST")"
cp "$work/package/400Regular/NotoSansJP_400Regular.ttf" "$DEST"
echo "置きました：$DEST"
