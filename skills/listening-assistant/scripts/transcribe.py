"""Transcribe with a local whisper.cpp CLI and the model shipped with this skill."""
import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SEGMENT = re.compile(r"^\s*\[\d+:\d\d:\d\d\.\d+\s+-->\s+\d+:\d\d:\d\d\.\d+\]\s*\S")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("audio", type=Path)
    parser.add_argument("--cli", help="Path to a compatible native whisper-cli")
    args = parser.parse_args()
    model = ROOT / "models" / "ggml-base.en.bin"
    if not args.audio.is_file() or not args.audio.stat().st_size:
        parser.exit(1, "Expected a non-empty audio file.\n")
    if not model.is_file():
        parser.exit(1, "Missing bundled ggml-base.en.bin.\n")
    default = ROOT / "tools" / "whisper-cli.exe" if os.name == "nt" else shutil.which("whisper-cli")
    cli = args.cli or default
    if not cli:
        parser.exit(1, "No native whisper-cli on PATH. Supply its path with --cli.\n")
    try:
        result = subprocess.run(
            [str(Path(cli).resolve()) if args.cli else str(cli), "-m", "models/ggml-base.en.bin", "-l", "en", "-ng", "-np", "-f", str(args.audio.resolve())],
            cwd=ROOT, stdout=subprocess.PIPE, check=False,
        )
    except OSError as exc:
        parser.exit(1, f"Cannot start whisper-cli: {exc}\n")
    if result.returncode:
        parser.exit(1, f"whisper-cli failed (exit {result.returncode}).\n")
    segments = [line for line in result.stdout.decode("utf-8", errors="replace").splitlines() if SEGMENT.match(line)]
    if not segments:
        parser.exit(1, "No timestamped speech returned. Check the recording and decoder.\n")
    print("\n".join(segments))


if __name__ == "__main__":
    main()
