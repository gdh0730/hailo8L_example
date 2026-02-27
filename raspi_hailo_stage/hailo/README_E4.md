# Hailo E4 Starter (Current Repository)

This folder contains the first executable bridge from current FP32 results to E4 (PTQ/QAT preparation).

## What is implemented now

- `hailo/export_onnx.py`
  - exports ONNX from FP32 checkpoint:
    - full multitask model (`*_full.onnx`)
    - audio encoder (`*_audio_encoder.onnx`)
    - video encoder (`*_video_encoder.onnx`)
- `hailo/calib_dump_npy_dir.py`
  - builds representative calibration samples from cached features (`audio/*.npy`, `video/*.npy`, `pairs/*.npz`)
- `hailo/compile_hef.sh`
  - compile template for Hailo Model Zoo/DFC host (dry-run by default)

## Quick start (local, current environment)

```bash
bash scripts/run_e4_hailo_prep.sh
```

Outputs:

- `derived/hailo/onnx/*`
- `derived/hailo/calib/fold0_train_1024/*`

## Then on Hailo DFC/Model Zoo host (x86)

```bash
bash hailo/compile_hef.sh \
  --onnx derived/hailo/onnx/fp32_multitask_phase35_v8_hubert_gated_wide_tune4_fold0_full.onnx \
  --calib-dir derived/hailo/calib/fold0_train_1024 \
  --out-dir derived/hailo/build/fp32_v8_fold0 \
  --network-name fp32_v8_fold0 \
  --execute
```

## Notes

- `compile_hef.sh` uses generic `hailomz parse/optimize/compile` commands.
- Option names may differ by Model Zoo/DFC version. If so, run `hailomz --help` on that host and adjust flags.
- Current local WSL environment does not include Hailo toolchain.

