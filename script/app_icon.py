import math
import cairosvg


def rotate_point(x, y, angle_degrees):
    """
    点(x, y)を点(cx, cy)を中心に指定された角度(度数法)だけ回転させる
    """
    angle_radians = math.radians(angle_degrees)
    x_new = x * math.cos(angle_radians) - y * math.sin(angle_radians)
    y_new = x * math.sin(angle_radians) + y * math.cos(angle_radians)
    return x_new, y_new

def kaiten():
    # --- 回転処理 ---
    x0, y0 = 512, 512
    for i in range(0, 360, 30):
        x1, y1 = rotate_point(0, -320, i)
        x2, y2 = rotate_point(0, -360, i)
        print(f'<line x1="{round(x0+x1)}" y1="{round(y0+y1)}" x2="{round(x0+x2)}" y2="{round(y0+y2)}"/>')

def main():
    cairosvg.svg2png(
        url='app_icon_android.svg',
        write_to='app_icon_android.png',
        output_width=1024,
        output_height=1024,
    )
    cairosvg.svg2png(
        url='app_icon_iphone.svg',
        write_to='app_icon_iphone.png',
        output_width=1024,
        output_height=1024,
    )


if __name__ == '__main__':
    main()