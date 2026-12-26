#!/usr/bin/env python3
"""Run the pinned Bazi standard-library chart script."""

from pathlib import Path
import subprocess
import sys


def main() -> int:
    engine_dir = Path(__file__).resolve().parent / "engines" / "bazi-skill"
    chart_script = engine_dir / "scripts" / "pai_pan.py"
    if not chart_script.is_file():
        print(
            "Bazi engine is not installed. Run setup.ps1 from this directory first.",
            file=sys.stderr,
        )
        return 2

    arguments = sys.argv[1:] or ["--help"]
    result = subprocess.run(
        [sys.executable, str(chart_script), *arguments],
        cwd=str(engine_dir),
        check=False,
    )
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
