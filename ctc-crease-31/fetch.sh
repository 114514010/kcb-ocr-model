#!/bin/sh
# 取 ctc-crease-31 的 model.tflite 并强制校验 sha256。
# 用法: sh fetch.sh [输出目录，默认当前目录]
#
# 优先从本仓库 raw 拿（入库后自包含）；raw 不在或 sha 不对，才回退到归档包。
set -eu
OUT="${1:-.}"
WANT="0a2987d54454a50126157ff1a2737936d8650c1567059d62dcbb27ce97a7bac4"
SIZE=299056
RAW="https://raw.githubusercontent.com/114514010/kcb-ocr-model/main/ctc-crease-31/model.tflite"
ARCHIVE="https://aka.doubaocdn.com/s/WHOoikRMaY"

mkdir -p "$OUT"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

check() {
  GOT=$(sha256sum "$1" | cut -d' ' -f1)
  N=$(wc -c < "$1" | tr -d ' ')
  if [ "$N" = "$SIZE" ] && [ "$GOT" = "$WANT" ]; then
    echo "OK  $N B  $GOT"
    return 0
  fi
  echo "不对: $N B  $GOT" >&2
  return 1
}

if curl -fLsS --retry 2 -m 120 -o "$OUT/model.tflite" "$RAW" 2>/dev/null && check "$OUT/model.tflite"; then
  exit 0
fi

echo "仓库 raw 不可用，改从归档包取"
curl -fL --retry 3 --retry-delay 2 -o "$TMP/pkg.zip" "$ARCHIVE"
unzip -j -o "$TMP/pkg.zip" 'pkg_cr31/assets/model.tflite' -d "$TMP" >/dev/null
cp "$TMP/model.tflite" "$OUT/model.tflite"
check "$OUT/model.tflite"
