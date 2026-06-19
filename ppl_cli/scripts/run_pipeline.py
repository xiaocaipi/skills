#!/usr/bin/env python3
"""
Flock Pipeline CLI Wrapper
Simplified interface for flock_pipeline_vps_demo_mm
"""

import argparse
import subprocess
import sys
import os

BASE_DIR = "/project/st/kestrel/studio_flock"
DEFAULT_BIN = f"{BASE_DIR}/cmake-build-debug/bin/flock_pipeline_vps_demo_mm"
DEFAULT_CONFIG = f"{BASE_DIR}/pipelines/abg_utils/config/studiol4/face/face_stream_all.json"
DEFAULT_OUTPUT_DIR = f"{BASE_DIR}/output/face_image_output"
DEFAULT_OUTPUT_JSON = f"{DEFAULT_OUTPUT_DIR}/face_image_output.json"


def main():
    parser = argparse.ArgumentParser(description="Flock Pipeline Runner")
    parser.add_argument("inputs", nargs="+", help="Input image/video file(s), supports multiple files")
    parser.add_argument("--config", "-c", default=DEFAULT_CONFIG, help="Pipeline JSON config file")
    parser.add_argument("--output", "-o", default=DEFAULT_OUTPUT_JSON, help="Output JSON file")
    parser.add_argument("--save-dir", "-sid", default=DEFAULT_OUTPUT_DIR, help="Save image directory")
    parser.add_argument("--save-select", "-sa", default=DEFAULT_OUTPUT_DIR, help="Save select target frame directory")
    parser.add_argument("--image-mode", "-im", action="store_true", default=True, help="Use image mode (default: True)")
    parser.add_argument("--video-mode", action="store_true", help="Use video mode instead of image mode")
    parser.add_argument("--fps", "-f", type=int, help="Decode FPS")
    parser.add_argument("--batch-size", "-b", type=int, help="Max batch size")
    parser.add_argument("--device", "-d", type=int, default=0, help="GPU device ID")
    parser.add_argument("--max-frames", "-m", type=int, help="Max frame number")
    parser.add_argument("--skip-frames", "-s", type=int, help="Skip frame count")
    parser.add_argument("--crowd-mode", "-cm", type=int, choices=[0, 1, 2, 3], default=1, help="1=normal, 2=crowd, 3=cross_line (default: 1)")
    parser.add_argument("--log-level", "-l", type=int, choices=[0, 1, 2, 3, 4], help="0=TRACE, 4=ERROR")
    parser.add_argument("--binary", default=DEFAULT_BIN, help="Path to binary")

    args = parser.parse_args()

    if args.video_mode:
        args.image_mode = False

    os.makedirs(args.save_dir, exist_ok=True)
    os.makedirs(os.path.dirname(args.output), exist_ok=True)

    lib_dirs = [f"{BASE_DIR}/install/lib", f"{BASE_DIR}/install/lib/modules"]
    existing = os.environ.get("LD_LIBRARY_PATH", "")
    os.environ["LD_LIBRARY_PATH"] = ":".join(lib_dirs + ([existing] if existing else []))

    cmd = [args.binary, args.config] + args.inputs

    if args.image_mode:
        cmd.append("-im")

    cmd.extend(["-sid", args.save_dir])
    cmd.extend(["-o", args.output])
    cmd.extend(["-sa", args.save_select])
    cmd.extend(["-cm", str(args.crowd_mode)])

    if args.fps:
        cmd.extend(["-f", str(args.fps)])
    if args.batch_size:
        cmd.extend(["-b", str(args.batch_size)])
    if args.device:
        cmd.extend(["-d", str(args.device)])
    if args.max_frames:
        cmd.extend(["-m", str(args.max_frames)])
    if args.skip_frames:
        cmd.extend(["-s", str(args.skip_frames)])
    if args.log_level is not None:
        cmd.extend(["-l", str(args.log_level)])

    print(f"Running: {' '.join(cmd)}")
    result = subprocess.run(cmd)
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
