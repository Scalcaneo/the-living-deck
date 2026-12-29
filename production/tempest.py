"""Paint the two moving layers of Tempest's coils at four texels per unit."""
from pathlib import Path
from PIL import Image, ImageDraw

NAVY, NIGHT = "#0a1e2f", "#13364b"
ORANGE, GOLD, SUN = "#e78e34", "#ffc958", "#ffe49d"
LEAF, CYAN, LIGHT, SNOW = "#276f6b", "#79bfb0", "#fff7bd", "#fff5d3"
SCALE = 16
SIZE = 44
CELL = SIZE * SCALE
OUT = Path(__file__).resolve().parents[1] / "assets" / "portraits" / "tempest.webp"


def paint(index, body):
    canvas = Image.new("RGBA", (CELL, CELL))
    draw = ImageDraw.Draw(canvas)
    radius = 6.5 + min(index * .87, 10)

    def point(x, y):
        return round(CELL / 2 + x * SCALE), round(CELL / 2 + y * radius / 16.5 * SCALE)

    def dot(x, y, r, tint):
        a, b = point(x, y)
        d = round(r * SCALE)
        draw.ellipse((a-d, b-d, a+d, b+d), fill=tint)

    def contour(coords, color, border=None):
        path = [point(x, y) for x, y in zip(coords[::2], coords[1::2])]
        draw.polygon(path, fill=color)
        if border:
            draw.line(path+[path[0]], fill=border, width=round(1.4*SCALE), joint="curve")

    if body:
        dot(0, 0, radius+2, NAVY)
        dot(0, 0, radius, NIGHT)
    else:
        contour([-8,-9,-1,-16,8,-13,12,-5,6,0,11,7,7,15,-1,16,-10,6,-6,0],
                ORANGE if index % 3 else LEAF, NAVY)
        contour([-6,-7,-1,-15,8,-12,8,-7,0,-3], SUN)
        contour([-6,7,-3,0,6,-3,3,3,8,8,-1,12], GOLD if index % 3 else CYAN)
        if index % 3 == 0:
            dot(0, 5, 2, NAVY)
            dot(-1, 4, 1.2, LIGHT)
        else:
            draw.line([point(-4,5), point(1,1), point(5,1)], fill=SNOW,
                      width=round(1.2*SCALE), joint="curve")
    return canvas.resize((SIZE*4,SIZE*4),Image.Resampling.LANCZOS)


if __name__ == "__main__":
    # Eleven tapered scales and two full-width scales, jade and gold.
    result = Image.new("RGBA", (SIZE*4*7, SIZE*4*4))
    for n in range(13):
        for layer in (0, 1):
            tile = paint(n+1, layer==0)
            result.paste(tile, (SIZE*4*(n%7), SIZE*4*(2*(n//7)+layer)))
    result.save(OUT, lossless=True)
