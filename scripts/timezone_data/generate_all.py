#!/usr/bin/env python3
"""
generate_all.py
全ステップを順番に実行
"""
import subprocess
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).parent

STEPS = [
    "01_parse_zone_tab.py",
    "02_enrich_with_pytz.py",
    "03_translate_with_claude.py",
    "04_generate_output.py",
]


def main():
    for step in STEPS:
        script = SCRIPT_DIR / step
        print(f"\n{'='*60}")
        print(f"Running: {step}")
        print('='*60)
        
        result = subprocess.run(
            [sys.executable, str(script)],
            cwd=str(SCRIPT_DIR),
        )
        
        if result.returncode != 0:
            print(f"Error: {step} failed with code {result.returncode}")
            sys.exit(1)
    
    print(f"\n{'='*60}")
    print("All steps completed successfully!")
    print('='*60)


if __name__ == "__main__":
    main()
