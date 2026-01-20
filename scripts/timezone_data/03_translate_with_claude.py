#!/usr/bin/env python3
"""
03_translate_with_claude.py
Claude Agent SDKを使用してregion_enを日本語に翻訳
差分処理：既存の翻訳を保持し、新規・変更分のみ翻訳
"""
import json
import asyncio
from pathlib import Path

# パス設定
SCRIPT_DIR = Path(__file__).parent
INPUT_FILE = SCRIPT_DIR / "data" / "intermediate" / "enriched.json"
OUTPUT_FILE = SCRIPT_DIR / "data" / "intermediate" / "translated.json"

# Claude Agent SDKを使用するかどうか（Falseの場合は手動翻訳用にスキップ）
USE_CLAUDE = True


def load_existing_translations() -> dict:
    """既存の翻訳データを読み込む"""
    if OUTPUT_FILE.exists():
        with open(OUTPUT_FILE, 'r', encoding='utf-8') as f:
            return json.load(f)
    return {}


def find_items_to_translate(new_data: dict, existing_data: dict) -> list:
    """
    翻訳が必要な項目を特定
    - 新規タイムゾーン
    - region_enが変更された
    - region_jaがNullのまま
    """
    items_to_translate = []
    
    for tz_name, data in new_data.items():
        region_en = data.get('region_en')
        if not region_en:
            continue
            
        existing = existing_data.get(tz_name, {})
        existing_region_en = existing.get('region_en')
        existing_region_ja = existing.get('region_ja')
        
        # 翻訳が必要な条件
        needs_translation = (
            tz_name not in existing_data or  # 新規
            region_en != existing_region_en or  # region_enが変更
            existing_region_ja is None  # 翻訳がまだない
        )
        
        if needs_translation:
            items_to_translate.append((tz_name, region_en))
    
    return items_to_translate


async def translate_with_claude(texts: list[str]) -> list[str]:
    """Claude Agent SDKを使用して翻訳"""
    try:
        from claude_agent_sdk import query, ClaudeAgentOptions
    except ImportError:
        print("Warning: claude-agent-sdk not installed. Skipping translation.")
        return [None] * len(texts)
    
    if not texts:
        return []
    
    prompt = f"""
以下の英語テキストを日本語に翻訳してください。
これらはタイムゾーンの地域を説明するテキストです。
自然で簡潔な日本語にしてください。

入力（JSON配列）:
{json.dumps(texts, ensure_ascii=False)}

出力形式: 翻訳結果をJSON配列で返してください。入力と同じ順序で。
例: ["翻訳1", "翻訳2", ...]
"""
    
    options = ClaudeAgentOptions(
        system_prompt="あなたは専門的な翻訳者です。地理的な用語を正確に翻訳してください。",
    )
    
    result_text = ""
    async for message in query(prompt=prompt, options=options):
        if hasattr(message, 'content'):
            for block in message.content:
                if hasattr(block, 'text'):
                    result_text += block.text
    
    # JSON部分を抽出
    try:
        start = result_text.find('[')
        end = result_text.rfind(']') + 1
        if start >= 0 and end > start:
            return json.loads(result_text[start:end])
        else:
            print(f"Warning: Could not parse Claude response")
            return [None] * len(texts)
    except json.JSONDecodeError as e:
        print(f"Warning: JSON decode error: {e}")
        return [None] * len(texts)


def main():
    if not INPUT_FILE.exists():
        print(f"Error: {INPUT_FILE} not found")
        return
    
    # 新規データを読み込み
    with open(INPUT_FILE, 'r', encoding='utf-8') as f:
        new_data = json.load(f)
    
    # 既存の翻訳を読み込み
    existing_data = load_existing_translations()
    
    # 翻訳が必要な項目を特定
    items_to_translate = find_items_to_translate(new_data, existing_data)
    
    # 既存データをベースにして新規データをマージ
    result = {}
    for tz_name, data in new_data.items():
        existing = existing_data.get(tz_name, {})
        result[tz_name] = {
            **data,
            'region_ja': existing.get('region_ja'),  # 既存の翻訳を保持
        }
    
    if items_to_translate:
        if USE_CLAUDE:
            print(f"Translating {len(items_to_translate)} items (new/modified)...")
            texts = [text for _, text in items_to_translate]
            translations = asyncio.run(translate_with_claude(texts))
            
            # 翻訳結果を適用
            for (tz_name, _), translation in zip(items_to_translate, translations):
                if translation:
                    result[tz_name]['region_ja'] = translation
        else:
            print(f"Skipping Claude translation. {len(items_to_translate)} items need translation.")
            for tz_name, region_en in items_to_translate:
                print(f"  - {tz_name}: {region_en}")
    else:
        print("No new translations needed.")
    
    # 出力
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        json.dump(result, f, ensure_ascii=False, indent=2)
    
    print(f"Done: {len(result)} timezones, {len(items_to_translate)} translated")


if __name__ == "__main__":
    main()
