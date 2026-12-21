#!/bin/sh
# 取 ctc-crease-31 的 model.tflite 并校验 sha256。
# 用法: sh fetch.sh [输出目录，默认当前目录]
set -eu
OUT="${1:-.}"
URL="https://aka.doubaocdn.com/s/WHOoikRMaY"
WANT="0a2987d54454a50126157ff1a2737936d8650c1567059d62dcbb27ce97a7bac4"

mkdir -p "$OUT"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

echo "[1/3] 下载 $URL"
curl -fL --retry 2 -o "$TMP/pkg.zip" "$URL"

echo "[2/3] 解出 model.tflite"
unzip -j -o "$TMP/pkg.zip" 'pkg_cr31/assets/model.tflite' -d "$TMP" >/dev/null
cp "$TMP/model.tflite" "$OUT/model.tflite"

echo "[3/3] 校验 sha256"
GOT=$(sha256sum "$OUT/model.tflite" | cut -d' ' -f1)
SIZE=$(wc -c < "$OUT/model.tflite" | tr -d ' ')
if [ "$GOT" = "$WANT" ]; then
  echo "OK  $SIZE B  $GOT"
else
  echo "FAIL 期望 $WANT / 实得 $GOT" >&2
  exit 1
fi
