---
name: ppl_cli
description: Flock pipeline face/image processing CLI tool. When user uploads one or more images for face detection or analysis, run this skill with the image path(s) as positional arguments — all other parameters have sensible defaults. Supports multiple images in one call.
---

# Flock Pipeline CLI

Wrapper for `/project/st/kestrel/studio_flock/cmake-build-debug/bin/flock_pipeline_vps_demo_mm`.

## Quick Usage (Image Upload)

Single image:
```bash
python scripts/run_pipeline.py <image_path>
```

Multiple images:
```bash
python scripts/run_pipeline.py <image1> <image2> <image3>
```

All defaults are pre-configured (no need to manually export LD_LIBRARY_PATH, the script handles it):
- **LD_LIBRARY_PATH**: automatically prepends `install/lib` and `install/lib/modules`
- **config**: `/project/st/kestrel/studio_flock/pipelines/abg_utils/config/studiol4/face/face_stream_all.json`
- **output JSON**: `/project/st/kestrel/studio_flock/output/face_image_output/face_image_output.json`
- **save dir** (`-sid`): `/project/st/kestrel/studio_flock/output/face_image_output`
- **save select** (`-sa`): `/project/st/kestrel/studio_flock/output/face_image_output`
- **crowd mode**: `1` (normal ROI)
- **image mode**: enabled by default

## Full Example

Equivalent to the default:
```bash
/project/st/kestrel/studio_flock/cmake-build-debug/bin/flock_pipeline_vps_demo_mm \
  /project/st/kestrel/studio_flock/pipelines/abg_utils/config/studiol4/face/face_stream_all.json \
  /project/st/kestrel/studio_flock/data/images/20260324-1.png \
  -im \
  -sid /project/st/kestrel/studio_flock/output/face_image_output \
  -o /project/st/kestrel/studio_flock/output/face_image_output/face_image_output.json \
  -sa /project/st/kestrel/studio_flock/output/face_image_output \
  -cm 1
```

## Optional Overrides

| Arg | Flag | Default | Description |
|-----|------|---------|-------------|
| inputs | (positional) | **(required)** | Input image file(s), supports multiple |
| --config | -c | face_stream_all.json | Pipeline JSON config |
| --output | -o | face_image_output.json | Output JSON file |
| --save-dir | -sid | output/face_image_output | Save image directory |
| --save-select | -sa | output/face_image_output | Save selected frames directory |
| --crowd-mode | -cm | 1 | 1=normal roi, 2=crowd, 3=cross_line |
| --video-mode | | off | Switch to video mode (disables -im) |
| --fps | -f | from video | Decode FPS |
| --batch-size | -b | auto | Max batch size |
| --device | -d | 0 | GPU device ID |
| --max-frames | -m | INT_MAX | Max frame number |
| --skip-frames | -s | 0 | Skip frame count |
| --log-level | -l | auto | 0=TRACE, 1=DEBUG, 2=INFO, 3=WARNING, 4=ERROR |

## Output

Results are saved to:
- **JSON**: `/project/st/kestrel/studio_flock/output/face_image_output/face_image_output.json`
- **Images**: `/project/st/kestrel/studio_flock/output/face_image_output/`
