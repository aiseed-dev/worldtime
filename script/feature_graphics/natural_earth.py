import geopandas as gpd
from PIL import Image, ImageDraw
import math


def draw_clock_from_svg(draw, cx, cy, size, color):
    """
    SVGアイコンの時計をPILで描画
    元サイズ: 1024x1024 (中心512, 半径360)
    """
    # スケール係数
    scale = size / 1024

    # 線の太さもスケール
    tick_width = max(2, int(24 * scale))
    hour_hand_width = max(3, int(48 * scale))
    minute_hand_width = max(2, int(40 * scale))

    # 12時間の目盛り
    for i in range(0, 360, 30):
        x1, y1 = rotate_point(0, -320 * scale, i)
        x2, y2 = rotate_point(0, -360 * scale, i)
        draw.line(
            [(cx + x1, cy + y1), (cx + x2, cy + y2)],
            fill=color,
            width=tick_width
        )

    # 時針（10時10分 = -55度）
    hx, hy = rotate_point(0, -180 * scale, -55)
    draw.line(
        [(cx, cy), (cx + hx, cy + hy)],
        fill=color,
        width=hour_hand_width
    )

    # 分針（10分 = 60度）
    mx, my = rotate_point(0, -260 * scale, 60)
    draw.line(
        [(cx, cy), (cx + mx, cy + my)],
        fill=color,
        width=minute_hand_width
    )

    # 中心の円
    center_r = max(3, int(56 * scale))
    draw.ellipse(
        [cx - center_r, cy - center_r, cx + center_r, cy + center_r],
        fill=color
    )

    # 外側の円
    r = 440 * scale
    line_width = max(4, size // 18)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=line_width)


def rotate_point(x, y, angle_degrees):
    """点を回転"""
    angle_radians = math.radians(angle_degrees)
    x_new = x * math.cos(angle_radians) - y * math.sin(angle_radians)
    y_new = x * math.sin(angle_radians) + y * math.cos(angle_radians)
    return x_new, y_new


def load_natural_earth_data(shapefile_path):
    """
    Natural Earthのシェープファイルを読み込む

    Args:
        shapefile_path: .shpファイルへのパス
        例: 'ne_110m_land/ne_110m_land.shp'

    Returns:
        GeoDataFrame
    """
    gdf = gpd.read_file(shapefile_path)
    return gdf


def lonlat_to_pixel(lon, lat, width, height, padding=20):
    """
    経度緯度をピクセル座標に変換（メルカトル図法風）

    Args:
        lon: 経度 (-180 ~ 180)
        lat: 緯度 (-90 ~ 90)
        width: 画像の幅
        height: 画像の高さ
        padding: 余白

    Returns:
        (x, y) ピクセル座標
    """
    # 経度: -180 ~ 180 → 0 ~ width
    shifted_lon = (lon + 30) % 360 - 180
    x = (shifted_lon + 180)/ 360 * (width - 2 * padding) + padding

    # 緯度: 90 ~ -90 → 0 ~ height (y軸反転)
    y = (90 - lat) / 180 * (height - 2 * padding) + padding

    return (int(x), int(y))


def draw_geometry(draw, geometry, width, height, color, padding=20, outline=None):
    """
    Shapelyのジオメトリを描画

    Args:
        draw: PIL ImageDraw オブジェクト
        geometry: Shapely geometry (Polygon, MultiPolygon, etc.)
        width: 画像の幅
        height: 画像の高さ
        color: 塗りつぶし色 (R, G, B)
        padding: 余白
        outline: 輪郭線の色（オプション）
    """
    if geometry.geom_type == 'Polygon':
        # ポリゴンの外周を取得
        coords = list(geometry.exterior.coords)
        pixels = [lonlat_to_pixel(lon, lat, width, height, padding)
                  for lon, lat in coords]

        if len(pixels) >= 3:
            draw.polygon(pixels, fill=color, outline=outline)

        # 内部の穴（湖など）を描画（背景色で塗る場合）
        # for interior in geometry.interiors:
        #     hole_coords = list(interior.coords)
        #     hole_pixels = [lonlat_to_pixel(lon, lat, width, height, padding)
        #                    for lon, lat in hole_coords]
        #     if len(hole_pixels) >= 3:
        #         draw.polygon(hole_pixels, fill=bg_color)

    elif geometry.geom_type == 'MultiPolygon':
        # 複数のポリゴンを個別に描画
        for polygon in geometry.geoms:
            draw_geometry(draw, polygon, width, height, color, padding, outline)

def draw_world_map_from_natural_earth(draw, gdf, width, height, color, padding=20):
    """
    Natural Earthデータから世界地図を描画

    Args:
        draw: PIL ImageDraw オブジェクト
        gdf: GeoDataFrame (Natural Earthデータ)
        width: 画像の幅
        height: 画像の高さ
        color: 陸地の色
        padding: 余白
    """
    for idx, row in gdf.iterrows():
        geometry = row.geometry
        draw_geometry(draw, geometry, width, height, color, padding)


def create_feature_graphic_with_natural_earth(shapefile_path):
    """
    Natural Earthデータを使用してフィーチャーグラフィックを作成

    Args:
        shapefile_path: Natural Earthの.shpファイルパス
    """
    width, height = 1024, 500

    # カラーパレット
    bg_color = (70, 110, 180)  # 背景（海）
    map_color = (100, 145, 210)  # 陸地
    band_color = (130, 170, 230)  # 中央帯
    icon_color = (200, 225, 255)  # アイコン（ほぼ白に近い）

    # 画像作成
    img = Image.new('RGB', (width, height), bg_color)
    draw = ImageDraw.Draw(img)

    # Natural Earthデータを読み込み
    print(f"Loading Natural Earth data from: {shapefile_path}")
    gdf = load_natural_earth_data(shapefile_path)
    print(f"Loaded {len(gdf)} features")

    # 世界地図を描画
    draw_world_map_from_natural_earth(draw, gdf, width, height, map_color, padding=10)

    # 中央の横帯
    band_top = 150
    band_bottom = 350
    # draw.rectangle([0, band_top, width, band_bottom], fill=band_color)

    # メインの時計アイコン（中央）
    # draw_clock_icon(draw, 512, 250, 180, icon_color)
    draw_clock_from_svg(draw, 512, 250, 300, icon_color)

    # 周囲のアイコン
    icon_size = 70
    draw_globe_icon(draw, 130, 95, icon_size, icon_color)
    draw_bell_icon(draw, 894, 95, icon_size, icon_color)
    draw_timezone_icon(draw, 330, 85, icon_size - 5, icon_color)
    draw_star_icon(draw, 694, 85, icon_size - 5, icon_color)
    draw_hourglass_icon(draw, 130, 405, icon_size, icon_color)
    draw_globe_icon(draw, 894, 405, icon_size, icon_color)

    return img


# アイコン描画関数（前回と同じ）
def draw_clock_icon(draw, cx, cy, size, color):
    r = size // 2
    line_width = max(4, size // 15)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=line_width)
    hour_angle = math.radians(-60)
    hour_length = r * 0.5
    hx = cx + hour_length * math.cos(hour_angle)
    hy = cy + hour_length * math.sin(hour_angle)
    draw.line([(cx, cy), (hx, hy)], fill=color, width=line_width + 2)
    minute_angle = math.radians(-30)
    minute_length = r * 0.75
    mx = cx + minute_length * math.cos(minute_angle)
    my = cy + minute_length * math.sin(minute_angle)
    draw.line([(cx, cy), (mx, my)], fill=color, width=line_width)


def draw_globe_icon(draw, cx, cy, size, color):
    r = size // 2
    line_width = max(3, size // 20)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=line_width)
    draw.ellipse([cx - r // 2, cy - r, cx + r // 2, cy + r], outline=color, width=line_width)
    draw.line([(cx - r, cy), (cx + r, cy)], fill=color, width=line_width)
    draw.arc([cx - r, cy - r // 2, cx + r, cy + r // 2], 0, 180, fill=color, width=line_width)
    draw.arc([cx - r, cy - r // 2, cx + r, cy + r // 2], 180, 360, fill=color, width=line_width)


def draw_bell_icon(draw, cx, cy, size, color):
    line_width = max(3, size // 20)
    bell_width = size * 0.7
    bell_height = size * 0.6
    draw.arc([cx - bell_width // 2, cy - bell_height // 2,
              cx + bell_width // 2, cy + bell_height // 3], 180, 360, fill=color, width=line_width)
    draw.line([(cx - bell_width // 2, cy - bell_height // 6),
               (cx - bell_width // 2 - 5, cy + bell_height // 3)], fill=color, width=line_width)
    draw.line([(cx + bell_width // 2, cy - bell_height // 6),
               (cx + bell_width // 2 + 5, cy + bell_height // 3)], fill=color, width=line_width)
    draw.arc([cx - bell_width // 2 - 8, cy + bell_height // 6,
              cx + bell_width // 2 + 8, cy + bell_height // 2], 0, 180, fill=color, width=line_width)
    draw.arc([cx - size // 8, cy - bell_height // 2 - size // 8,
              cx + size // 8, cy - bell_height // 2 + size // 8], 180, 360, fill=color, width=line_width)
    draw.ellipse([cx - size // 10, cy + bell_height // 3,
                  cx + size // 10, cy + bell_height // 2 + size // 10], outline=color, width=line_width)


def draw_timezone_icon(draw, cx, cy, size, color):
    line_width = max(3, size // 20)
    r = size // 2 - 5
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=line_width)
    plus_size = r // 2
    draw.line([(cx - plus_size, cy), (cx + plus_size, cy)], fill=color, width=line_width)
    draw.line([(cx, cy - plus_size), (cx, cy + plus_size)], fill=color, width=line_width)


def draw_star_icon(draw, cx, cy, size, color):
    line_width = max(3, size // 20)
    r_outer = size // 2
    r_inner = r_outer * 0.4
    points = []
    for i in range(10):
        angle = math.radians(i * 36 - 90)
        r = r_outer if i % 2 == 0 else r_inner
        x = cx + r * math.cos(angle)
        y = cy + r * math.sin(angle)
        points.append((x, y))
    draw.polygon(points, outline=color, width=line_width)


def draw_hourglass_icon(draw, cx, cy, size, color):
    line_width = max(3, size // 20)
    w = size * 0.5
    h = size * 0.8
    draw.polygon([(cx - w // 2, cy - h // 2), (cx + w // 2, cy - h // 2), (cx, cy)],
                 outline=color, width=line_width)
    draw.polygon([(cx, cy), (cx - w // 2, cy + h // 2), (cx + w // 2, cy + h // 2)],
                 outline=color, width=line_width)
    draw.line([(cx - w // 2 - 10, cy - h // 2), (cx + w // 2 + 10, cy - h // 2)],
              fill=color, width=line_width)
    draw.line([(cx - w // 2 - 10, cy + h // 2), (cx + w // 2 + 10, cy + h // 2)],
              fill=color, width=line_width)


if __name__ == "__main__":
    # Natural Earthデータのパスを指定
    # ダウンロード: https://www.naturalearthdata.com/downloads/

    # 110m版（軽量）
    shapefile_path = "110m_physical/ne_110m_land.shp"

    # または50m版（より詳細）
    # shapefile_path = "ne_50m_land/ne_50m_land.shp"

    # または10m版（最高解像度）
    # shapefile_path = "ne_10m_land/ne_10m_land.shp"

    # try:
    img = create_feature_graphic_with_natural_earth(shapefile_path)
    output_path = "world_clock_feature_graphic_ne.png"
    img.save(output_path, "PNG")
    print(f"Feature graphic saved to: {output_path}")
    print(f"Size: {img.size[0]} x {img.size[1]} pixels")
# except FileNotFoundError:
    #    print(f"Error: Shapefile not found at {shapefile_path}")
    #    print("\nPlease download Natural Earth data from:")
    #    print("https://www.naturalearthdata.com/downloads/110m-physical-vectors/")
    #    print("\nExtract the zip file and update the shapefile_path variable.")








