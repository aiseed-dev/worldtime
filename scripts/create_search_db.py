#!/usr/bin/env python3
"""
search.json から SQLite データベースを作成するスクリプト

使い方:
    python create_search_db.py
"""

import json
import sqlite3
import sys
from pathlib import Path


def create_database(json_path: str, db_path: str):
    """
    JSONファイルからSQLiteデータベースを作成
    
    Args:
        json_path: 入力JSONファイルのパス
        db_path: 出力SQLiteデータベースのパス
    """
    print(f"📖 JSONファイルを読み込み中: {json_path}")
    
    # JSONファイルを読み込み
    try:
        with open(json_path, 'r', encoding='utf-8') as f:
            locations = json.load(f)
        print(f"✓ {len(locations)}件のロケーションを読み込みました")
    except FileNotFoundError:
        print(f"❌ エラー: ファイルが見つかりません: {json_path}", file=sys.stderr)
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"❌ エラー: JSONのパースに失敗しました: {e}", file=sys.stderr)
        sys.exit(1)
    
    # 既存のデータベースファイルを削除
    db_file = Path(db_path)
    if db_file.exists():
        db_file.unlink()
        print(f"🗑️  既存のデータベースを削除しました: {db_path}")
    
    # データベースに接続
    print(f"📝 データベースを作成中: {db_path}")
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    
    # テーブルを作成
    cursor.execute('''
        CREATE TABLE searchable_locations (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            country_code TEXT NOT NULL,
            country_name TEXT NOT NULL,
            name_en TEXT NOT NULL,
            country_name_en TEXT NOT NULL
        )
    ''')
    
    # インデックスを作成（検索パフォーマンス向上）
    print("🔍 インデックスを作成中...")
    cursor.execute('CREATE INDEX idx_name ON searchable_locations(name)')
    cursor.execute('CREATE INDEX idx_name_en ON searchable_locations(name_en)')
    cursor.execute('CREATE INDEX idx_country_code ON searchable_locations(country_code)')
    
    # データを挿入
    print("💾 データを挿入中...")
    insert_count = 0
    for location in locations:
        try:
            cursor.execute('''
                INSERT INTO searchable_locations 
                (id, name, country_code, country_name, name_en, country_name_en)
                VALUES (?, ?, ?, ?, ?, ?)
            ''', (
                location['id'],
                location['name'],
                location['country_code'],
                location['country_name'],
                location['name_en'],
                location['country_name_en']
            ))
            insert_count += 1
        except KeyError as e:
            print(f"⚠️  警告: 必須フィールドが不足しています: {e} in {location.get('id', 'unknown')}")
        except sqlite3.IntegrityError as e:
            print(f"⚠️  警告: データの挿入に失敗しました: {e} for {location.get('id', 'unknown')}")
    
    # コミットして接続を閉じる
    conn.commit()
    
    # 統計情報を表示
    cursor.execute('SELECT COUNT(*) FROM searchable_locations')
    total_count = cursor.fetchone()[0]
    
    conn.close()
    
    print(f"\n✅ 完了!")
    print(f"   挿入件数: {insert_count}/{len(locations)}")
    print(f"   データベース: {db_path}")
    print(f"   ファイルサイズ: {db_file.stat().st_size:,} bytes")
    
    # データベースの内容を確認
    print(f"\n📊 データベースの内容を確認:")
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    
    # サンプルデータを表示
    cursor.execute('SELECT * FROM searchable_locations LIMIT 3')
    rows = cursor.fetchall()
    print("\n   サンプルデータ（最初の3件）:")
    for row in rows:
        print(f"   - {row[1]} ({row[4]}) - {row[2]}")
    
    # 国別の件数を表示
    cursor.execute('''
        SELECT country_code, country_name, COUNT(*) as count 
        FROM searchable_locations 
        GROUP BY country_code 
        ORDER BY count DESC 
        LIMIT 5
    ''')
    print("\n   国別ロケーション数（上位5件）:")
    for row in cursor.fetchall():
        print(f"   - {row[0]} ({row[1]}): {row[2]}件")
    
    conn.close()


def main():
    # パスの設定
    script_dir = Path(__file__).parent
    json_path = script_dir.parent / 'assets' / 'locations' / 'search.json'
    db_path = script_dir.parent / 'assets' / 'databases' / 'searchable_locations.db'
    
    # 出力ディレクトリを作成
    db_path.parent.mkdir(parents=True, exist_ok=True)
    
    print("=" * 60)
    print("  検索用データベース作成スクリプト")
    print("=" * 60)
    print()
    
    # データベースを作成
    create_database(str(json_path), str(db_path))
    
    print()
    print("=" * 60)
    print("  次のステップ:")
    print("  1. Flutter側でデータベースを読み込むコードを実装")
    print("  2. LocationServiceを更新してSQLiteから読み込むように変更")
    print("=" * 60)


if __name__ == '__main__':
    main()
