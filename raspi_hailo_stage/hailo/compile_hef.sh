#!/usr/bin/env bash
set -euo pipefail

# Hailo E4 compile template.
# This script intentionally defaults to dry-run because local WSL may not have
# Hailo DFC/Model Zoo installed.
#
# Usage:
#   bash hailo/compile_hef.sh \
#     --onnx derived/hailo/onnx/<name>_full.onnx \
#     --calib-dir derived/hailo/calib/fold0_train_1024 \
#     --out-dir derived/hailo/build/<name> \
#     --network-name <name> \
#     [--execute]

ONNX_PATH=""
CALIB_DIR=""
OUT_DIR=""
NETWORK_NAME=""
EXECUTE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --onnx) ONNX_PATH="$2"; shift 2 ;;
    --calib-dir) CALIB_DIR="$2"; shift 2 ;;
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    --network-name) NETWORK_NAME="$2"; shift 2 ;;
    --execute) EXECUTE=1; shift ;;
    *) echo "[ERROR] Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$ONNX_PATH" || -z "$CALIB_DIR" || -z "$OUT_DIR" || -z "$NETWORK_NAME" ]]; then
  echo "[ERROR] Missing required args. See script header."
  exit 1
fi

mkdir -p "$OUT_DIR"
HAR_PATH="$OUT_DIR/${NETWORK_NAME}.har"
HEF_PATH="$OUT_DIR/${NETWORK_NAME}.hef"
CALIB_NPY_DIR="$CALIB_DIR/audio"

if ! command -v hailomz >/dev/null 2>&1; then
  echo "[ERROR] 'hailomz' not found. Run this script on x86 host with Hailo Model Zoo/DFC."
  exit 2
fi

PARSE_CMD=(
  hailomz parse
  --hw-arch hailo8l
  --ckpt "$ONNX_PATH"
  --network-name "$NETWORK_NAME"
  --har-path "$HAR_PATH"
)

OPTIMIZE_CMD=(
  hailomz optimize
  --hw-arch hailo8l
  --har "$HAR_PATH"
  --calib-path "$CALIB_NPY_DIR"
)

COMPILE_CMD=(
  hailomz compile
  --hw-arch hailo8l
  --har "$HAR_PATH"
  --output "$HEF_PATH"
)

echo "[INFO] parse   : ${PARSE_CMD[*]}"
echo "[INFO] optimize: ${OPTIMIZE_CMD[*]}"
echo "[INFO] compile : ${COMPILE_CMD[*]}"

if [[ "$EXECUTE" -ne 1 ]]; then
  echo "[INFO] Dry-run mode. Add --execute to run commands."
  exit 0
fi

"${PARSE_CMD[@]}"
"${OPTIMIZE_CMD[@]}"
"${COMPILE_CMD[@]}"

echo "[OK] HEF generated: $HEF_PATH"

