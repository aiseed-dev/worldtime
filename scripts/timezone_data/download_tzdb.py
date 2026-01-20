#!/usr/bin/env python3
"""
download_tzdb.py
IANA Time Zone Database をGitHubからダウンロード

使い方:
    python download_tzdb.py          # 最新版をダウンロード
    python download_tzdb.py 2024a    # 特定のバージョンをダウンロード
"""
import subprocess
import sys
import shutil
from pathlib import Path

# パス設定
SCRIPT_DIR = Path(__file__).parent
TZDB_DIR = SCRIPT_DIR / "data" / "tzdb"
INPUT_DIR = SCRIPT_DIR / "data" / "input"

# GitHubリポジトリ
TZDB_REPO = "https://github.com/eggert/tz.git"


def download_tzdb(version: str = None):
    """TZDBをダウンロード"""
    
    # 既存のディレクトリを削除
    if TZDB_DIR.exists():
        print(f"Removing existing: {TZDB_DIR}")
        shutil.rmtree(TZDB_DIR)
    
    TZDB_DIR.parent.mkdir(parents=True, exist_ok=True)
    
    # git clone
    print(f"Cloning {TZDB_REPO}...")
    if version:
        # 特定のタグをチェックアウト
        subprocess.run([
            "git", "clone", "--depth", "1", "--branch", version,
            TZDB_REPO, str(TZDB_DIR)
        ], check=True)
    else:
        # 最新版
        subprocess.run([
            "git", "clone", "--depth", "1",
            TZDB_REPO, str(TZDB_DIR)
        ], check=True)
    
    print(f"Downloaded to: {TZDB_DIR}")
    
    # 主要ファイルをinputディレクトリにコピー
    INPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    files_to_copy = [
        "zone.tab",
        "zone1970.tab",
        "iso3166.tab",
        "backward",
        "leap-seconds.list",
    ]
    
    for filename in files_to_copy:
        src = TZDB_DIR / filename
        if src.exists():
            dst = INPUT_DIR / filename
            shutil.copy(src, dst)
            print(f"Copied: {filename}")
    
    print(f"\nInput files available in: {INPUT_DIR}")
    print("\nAvailable TZDB files:")
    for f in sorted(TZDB_DIR.glob("*")):
        if f.is_file():
            print(f"  {f.name}")


def main():
    version = sys.argv[1] if len(sys.argv) > 1 else None
    
    if version:
        print(f"Downloading TZDB version: {version}")
    else:
        print("Downloading latest TZDB...")
    
    download_tzdb(version)
    print("\nDone!")


if __name__ == "__main__":
    main()
