#!/usr/bin/env python3
"""
スクリーンショットに外枠と背景を追加するスクリプト

使い方:
    python add_screenshot_frame.py input.png output.png
    python add_screenshot_frame.py input.png output.png --title "世界時計" --description "タイムゾーン検索"
    python add_screenshot_frame.py input.png output.png --preset google-play
"""

import argparse
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import sys
import os
from pathlib import Path


# プリセット設定
PRESETS = {
    'google-play': {
        'background_color': (26, 26, 46),
        'use_gradient': True,
        'frame_width': 20,
        'corner_radius': 40,
        'shadow': True,
        'padding': 120,
        'title_size': 72,
        'description_size': 48,
    },
    'app-store': {
        'background_color': (245, 245, 247),
        'use_gradient': False,
        'frame_width': 15,
        'corner_radius': 35,
        'shadow': True,
        'padding': 100,
        'title_size': 64,
        'description_size': 42,
    },
    'minimal': {
        'background_color': (255, 255, 255),
        'use_gradient': False,
        'frame_width': 10,
        'corner_radius': 20,
        'shadow': False,
        'padding': 80,
        'title_size': 56,
        'description_size': 36,
    },
}


def create_gradient_background(width, height, color1=(26, 26, 46), color2=(16, 16, 30)):
    """グラデーション背景を作成"""
    image = Image.new('RGB', (width, height), color1)
    draw = ImageDraw.Draw(image)
    
    for y in range(height):
        # 線形グラデーション
        ratio = y / height
        r = int(color1[0] * (1 - ratio) + color2[0] * ratio)
        g = int(color1[1] * (1 - ratio) + color2[1] * ratio)
        b = int(color1[2] * (1 - ratio) + color2[2] * ratio)
        draw.line([(0, y), (width, y)], fill=(r, g, b))
    
    return image


def hex_to_rgb(hex_color):
    """16進数カラーコードをRGBタプルに変換"""
    hex_color = hex_color.lstrip('#')
    return tuple(int(hex_color[i:i+2], 16) for i in (0, 2, 4))


def get_font(size, bold=False):
    """フォントを取得（システムフォントを優先的に使用）"""
    font_paths = [
        # 日本語対応フォント
        '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc',
        '/usr/share/fonts/truetype/noto/NotoSansCJK-Bold.ttc',
        '/System/Library/Fonts/ヒラギノ角ゴシック W6.ttc',
        'C:\\Windows\\Fonts\\msgothic.ttc',
        # 英語フォント
        '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
        '/System/Library/Fonts/Helvetica.ttc',
        'C:\\Windows\\Fonts\\arial.ttf',
    ]
    
    for font_path in font_paths:
        if os.path.exists(font_path):
            try:
                return ImageFont.truetype(font_path, size)
            except Exception:
                continue
    
    # フォールバック: デフォルトフォント
    try:
        return ImageFont.truetype("DejaVuSans.ttf", size)
    except Exception:
        return ImageFont.load_default()


def add_text_to_image(image, title=None, description=None, title_size=72, 
                      description_size=48, text_color=(255, 255, 255),
                      title_position='top', padding=50):
    """
    画像にタイトルと説明文を追加
    
    Args:
        image: PIL Image
        title: タイトルテキスト
        description: 説明文テキスト
        title_size: タイトルのフォントサイズ
        description_size: 説明文のフォントサイズ
        text_color: テキストの色 (RGB tuple)
        title_position: タイトルの位置 ('top' or 'bottom')
        padding: テキストの余白
    """
    if not title and not description:
        return image
    
    draw = ImageDraw.Draw(image)
    
    # フォントを取得
    title_font = get_font(title_size, bold=True)
    description_font = get_font(description_size, bold=False)
    
    # テキストのサイズを計算
    title_height = 0
    description_height = 0
    
    if title:
        title_bbox = draw.textbbox((0, 0), title, font=title_font)
        title_height = title_bbox[3] - title_bbox[1]
    
    if description:
        description_bbox = draw.textbbox((0, 0), description, font=description_font)
        description_height = description_bbox[3] - description_bbox[1]
    
    # テキストを描画
    if title_position == 'top':
        y_offset = padding
        
        if title:
            # タイトルを中央揃えで描画
            title_bbox = draw.textbbox((0, 0), title, font=title_font)
            title_width = title_bbox[2] - title_bbox[0]
            title_x = (image.width - title_width) // 2
            
            # 影を追加（読みやすさ向上）
            shadow_offset = 3
            draw.text((title_x + shadow_offset, y_offset + shadow_offset), 
                     title, font=title_font, fill=(0, 0, 0, 128))
            draw.text((title_x, y_offset), title, font=title_font, fill=text_color)
            
            y_offset += title_height + 20
        
        if description:
            # 説明文を中央揃えで描画
            description_bbox = draw.textbbox((0, 0), description, font=description_font)
            description_width = description_bbox[2] - description_bbox[0]
            description_x = (image.width - description_width) // 2
            
            # 影を追加
            shadow_offset = 2
            draw.text((description_x + shadow_offset, y_offset + shadow_offset), 
                     description, font=description_font, fill=(0, 0, 0, 128))
            draw.text((description_x, y_offset), description, 
                     font=description_font, fill=text_color)
    
    else:  # bottom
        y_offset = image.height - padding
        
        if description:
            y_offset -= description_height
            description_bbox = draw.textbbox((0, 0), description, font=description_font)
            description_width = description_bbox[2] - description_bbox[0]
            description_x = (image.width - description_width) // 2
            
            shadow_offset = 2
            draw.text((description_x + shadow_offset, y_offset + shadow_offset), 
                     description, font=description_font, fill=(0, 0, 0, 128))
            draw.text((description_x, y_offset), description, 
                     font=description_font, fill=text_color)
            
            y_offset -= 20
        
        if title:
            y_offset -= title_height
            title_bbox = draw.textbbox((0, 0), title, font=title_font)
            title_width = title_bbox[2] - title_bbox[0]
            title_x = (image.width - title_width) // 2
            
            shadow_offset = 3
            draw.text((title_x + shadow_offset, y_offset + shadow_offset), 
                     title, font=title_font, fill=(0, 0, 0, 128))
            draw.text((title_x, y_offset), title, font=title_font, fill=text_color)
    
    return image


def add_device_frame(screenshot_path, output_path, background_color=None, use_gradient=False, 
                     frame_color=(50, 50, 50), frame_width=20, corner_radius=40, 
                     shadow=True, padding=100, title=None, description=None,
                     title_size=72, description_size=48, text_color=(255, 255, 255),
                     title_position='top'):
    """
    スクリーンショットにデバイスフレームと背景を追加
    
    Args:
        screenshot_path: 入力スクリーンショットのパス
        output_path: 出力画像のパス
        background_color: 背景色 (RGB tuple or hex string)
        use_gradient: グラデーション背景を使用するか
        frame_color: フレームの色 (RGB tuple)
        frame_width: フレームの幅 (px)
        corner_radius: 角の丸み (px)
        shadow: 影を追加するか
        padding: 背景の余白 (px)
        title: タイトルテキスト
        description: 説明文テキスト
        title_size: タイトルのフォントサイズ
        description_size: 説明文のフォントサイズ
        text_color: テキストの色 (RGB tuple)
        title_position: タイトルの位置 ('top' or 'bottom')
    """
    # スクリーンショットを読み込み
    screenshot = Image.open(screenshot_path)
    
    # 背景色の処理
    if background_color:
        if isinstance(background_color, str):
            background_color = hex_to_rgb(background_color)
    else:
        background_color = (26, 26, 46)  # デフォルトのダークブルー
    
    # テキスト用の追加スペースを計算
    extra_padding = 0
    if title or description:
        extra_padding = 200  # タイトル/説明文用のスペース
    
    # 最終的な画像サイズを計算
    final_width = screenshot.width + padding * 2
    final_height = screenshot.height + padding * 2 + extra_padding
    
    # 背景を作成
    if use_gradient:
        background = create_gradient_background(final_width, final_height)
    else:
        background = Image.new('RGB', (final_width, final_height), background_color)
    
    # フレーム付きスクリーンショットを作成
    frame_size = (
        screenshot.width + frame_width * 2,
        screenshot.height + frame_width * 2
    )
    
    # スクリーンショットの配置位置を計算（テキストのスペースを考慮）
    screenshot_y_offset = padding
    if title_position == 'top' and (title or description):
        screenshot_y_offset += extra_padding
    
    # 影を追加する場合
    if shadow:
        # 影用のレイヤーを作成
        shadow_offset = 20
        shadow_blur = 30
        shadow_layer = Image.new('RGBA', 
                                 (frame_size[0] + shadow_blur * 2, 
                                  frame_size[1] + shadow_blur * 2), 
                                 (0, 0, 0, 0))
        shadow_draw = ImageDraw.Draw(shadow_layer)
        
        # 影の矩形を描画
        shadow_rect = [
            shadow_blur,
            shadow_blur,
            frame_size[0] + shadow_blur,
            frame_size[1] + shadow_blur
        ]
        shadow_draw.rounded_rectangle(
            shadow_rect,
            radius=corner_radius,
            fill=(0, 0, 0, 100)
        )
        
        # 影をぼかす
        shadow_layer = shadow_layer.filter(ImageFilter.GaussianBlur(shadow_blur))
        
        # 影を背景に合成
        shadow_pos = (
            padding - shadow_blur + shadow_offset,
            screenshot_y_offset - shadow_blur + shadow_offset
        )
        background.paste(shadow_layer, shadow_pos, shadow_layer)
    
    # フレームを作成
    frame = Image.new('RGB', frame_size, frame_color)
    
    # 角を丸くするためのマスクを作成
    mask = Image.new('L', frame_size, 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle(
        [0, 0, frame_size[0], frame_size[1]],
        radius=corner_radius,
        fill=255
    )
    
    # フレームに角丸を適用
    frame_with_alpha = Image.new('RGBA', frame_size)
    frame_with_alpha.paste(frame, (0, 0))
    frame_with_alpha.putalpha(mask)
    
    # スクリーンショットをフレームに配置
    screenshot_pos = (frame_width, frame_width)
    frame_with_alpha.paste(screenshot, screenshot_pos)
    
    # フレーム付きスクリーンショットを背景に配置
    frame_pos = (padding, screenshot_y_offset)
    background.paste(frame_with_alpha, frame_pos, frame_with_alpha)
    
    # テキストを追加
    if title or description:
        background = add_text_to_image(
            background, 
            title=title, 
            description=description,
            title_size=title_size,
            description_size=description_size,
            text_color=text_color,
            title_position=title_position,
            padding=padding
        )
    
    # 保存
    background.save(output_path, quality=95)
    print(f"✓ 画像を保存しました: {output_path}")
    print(f"  サイズ: {background.width}x{background.height}")


def batch_process(input_dir, output_dir, **kwargs):
    """
    ディレクトリ内の全画像を一括処理
    
    Args:
        input_dir: 入力ディレクトリ
        output_dir: 出力ディレクトリ
        **kwargs: add_device_frameに渡すその他の引数
    """
    input_path = Path(input_dir)
    output_path = Path(output_dir)
    
    # 出力ディレクトリを作成
    output_path.mkdir(parents=True, exist_ok=True)
    
    # サポートする画像形式
    image_extensions = {'.png', '.jpg', '.jpeg', '.webp'}
    
    # 画像ファイルを検索
    image_files = [
        f for f in input_path.iterdir() 
        if f.suffix.lower() in image_extensions
    ]
    
    if not image_files:
        print(f"エラー: {input_dir} に画像ファイルが見つかりません")
        return
    
    print(f"📁 {len(image_files)}個の画像を処理します...")
    
    for i, image_file in enumerate(image_files, 1):
        output_file = output_path / f"{image_file.stem}_framed{image_file.suffix}"
        print(f"\n[{i}/{len(image_files)}] {image_file.name}")
        
        try:
            add_device_frame(str(image_file), str(output_file), **kwargs)
        except Exception as e:
            print(f"  ✗ エラー: {e}")
    
    print(f"\n✓ 完了! 出力先: {output_dir}")


def main():
    parser = argparse.ArgumentParser(
        description='スクリーンショットに外枠と背景を追加',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
例:
  # 基本的な使い方
  %(prog)s screenshot.png output.png
  
  # タイトルと説明文を追加
  %(prog)s screenshot.png output.png --title "世界時計" --description "タイムゾーン検索"
  
  # プリセットを使用
  %(prog)s screenshot.png output.png --preset google-play
  
  # バッチ処理
  %(prog)s --batch screenshots/ output/ --preset google-play
  
  # カスタマイズ
  %(prog)s screenshot.png output.png --gradient --title "My App" --title-position bottom
        """
    )
    
    parser.add_argument('input', nargs='?', help='入力スクリーンショット（または--batchと併用時は入力ディレクトリ）')
    parser.add_argument('output', nargs='?', help='出力画像（または--batchと併用時は出力ディレクトリ）')
    
    # プリセット
    parser.add_argument('--preset', '-ps', choices=PRESETS.keys(),
                        help='プリセット設定を使用 (google-play, app-store, minimal)')
    
    # バッチ処理
    parser.add_argument('--batch', '-b', action='store_true',
                        help='ディレクトリ内の全画像を一括処理')
    
    # 背景設定
    parser.add_argument('--background-color', '-bg', 
                        help='背景色 (例: "#1a1a2e" or "26,26,46")')
    parser.add_argument('--gradient', '-g', action='store_true',
                        help='グラデーション背景を使用')
    
    # フレーム設定
    parser.add_argument('--frame-color', '-fc', default='50,50,50',
                        help='フレームの色 (例: "50,50,50") デフォルト: 50,50,50')
    parser.add_argument('--frame-width', '-fw', type=int, default=20,
                        help='フレームの幅 (px) デフォルト: 20')
    parser.add_argument('--corner-radius', '-cr', type=int, default=40,
                        help='角の丸み (px) デフォルト: 40')
    parser.add_argument('--no-shadow', action='store_true',
                        help='影を追加しない')
    parser.add_argument('--padding', '-p', type=int, default=100,
                        help='背景の余白 (px) デフォルト: 100')
    
    # テキスト設定
    parser.add_argument('--title', '-t', help='タイトルテキスト')
    parser.add_argument('--description', '-d', help='説明文テキスト')
    parser.add_argument('--title-size', '-ts', type=int, default=72,
                        help='タイトルのフォントサイズ (px) デフォルト: 72')
    parser.add_argument('--description-size', '-ds', type=int, default=48,
                        help='説明文のフォントサイズ (px) デフォルト: 48')
    parser.add_argument('--text-color', '-tc', default='255,255,255',
                        help='テキストの色 (例: "255,255,255") デフォルト: 白')
    parser.add_argument('--title-position', '-tp', choices=['top', 'bottom'], default='top',
                        help='タイトルの位置 デフォルト: top')
    
    args = parser.parse_args()
    
    # 入力/出力の検証
    if not args.batch and (not args.input or not args.output):
        parser.error("input と output を指定してください（または --batch を使用）")
    
    if args.batch and (not args.input or not args.output):
        parser.error("--batch を使用する場合、入力ディレクトリと出力ディレクトリを指定してください")
    
    # プリセットの適用
    if args.preset:
        preset = PRESETS[args.preset]
        # プリセット値をデフォルトとして使用（コマンドライン引数で上書き可能）
        if not args.background_color:
            args.background_color = preset['background_color']
        if not args.gradient:
            args.gradient = preset['use_gradient']
        if args.frame_width == 20:  # デフォルト値の場合
            args.frame_width = preset['frame_width']
        if args.corner_radius == 40:
            args.corner_radius = preset['corner_radius']
        if not args.no_shadow:
            args.no_shadow = not preset['shadow']
        if args.padding == 100:
            args.padding = preset['padding']
        if args.title_size == 72:
            args.title_size = preset['title_size']
        if args.description_size == 48:
            args.description_size = preset['description_size']
    
    # 背景色の処理
    bg_color = None
    if args.background_color:
        if isinstance(args.background_color, str) and args.background_color.startswith('#'):
            bg_color = args.background_color
        elif isinstance(args.background_color, str):
            bg_color = tuple(map(int, args.background_color.split(',')))
        else:
            bg_color = args.background_color
    
    # フレーム色の処理
    frame_color = tuple(map(int, args.frame_color.split(',')))
    
    # テキスト色の処理
    text_color = tuple(map(int, args.text_color.split(',')))
    
    # 共通の引数
    common_kwargs = {
        'background_color': bg_color,
        'use_gradient': args.gradient,
        'frame_color': frame_color,
        'frame_width': args.frame_width,
        'corner_radius': args.corner_radius,
        'shadow': not args.no_shadow,
        'padding': args.padding,
        'title': args.title,
        'description': args.description,
        'title_size': args.title_size,
        'description_size': args.description_size,
        'text_color': text_color,
        'title_position': args.title_position,
    }
    
    try:
        if args.batch:
            batch_process(args.input, args.output, **common_kwargs)
        else:
            add_device_frame(args.input, args.output, **common_kwargs)
    except FileNotFoundError as e:
        print(f"エラー: ファイルが見つかりません: {e}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"エラー: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == '__main__':
    main()
