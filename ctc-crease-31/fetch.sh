#!/bin/sh
# 校验 ctc-crease-31 的三件套；model.tflite 缺失时从本仓库 raw 补拉。
# 用法: sh fetch.sh [目录，默认当前目录]
set -eu
OUT="${1:-.}"
WANT="0a2987d54454a50126157ff1a2737936d8650c1567059d62dcbb27ce97a7bac4"
SIZE=299056
RAW="https://raw.githubusercontent.com/114514010/kcb-ocr-model/main/ctc-crease-31/model.tflite"

mkdir -p "$OUT"
if [ ! -f "$OUT/model.tflite" ]; then
  echo "本地没有 model.tflite，从仓库拉回"
  curl -fLsS --retry 3 --retry-delay 2 -m 180 -o "$OUT/model.tflite" "$RAW"
fi

N=$(wc -c < "$OUT/model.tflite" | tr -d ' ')
GOT=$(sha256sum "$OUT/model.tflite" | cut -d' ' -f1)
if [ "$N" = "$SIZE" ] && [ "$GOT" = "$WANT" ]; then
  echo "OK  model.tflite  $N B  $GOT"
else
  echo "FAIL 期望 ${SIZE} B / ${WANT}" >&2
  echo "     实得 ${N} B / ${GOT}" >&2
  exit 1
fi
