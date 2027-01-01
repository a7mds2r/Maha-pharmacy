"""Generic medicine package artwork, v4: no text, no brand, real shading.

Same camera, same panel, same framing for every form. Each form carries one
muted colour so it reads as a product at card size rather than a grey smudge,
and each package is shaded as an object with a contact shadow.
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S = 3
OUT = 512
W = OUT * S

# panel (studio backdrop) — pale sage, deliberately not white so a white
# package has something to sit against inside a white card
PANEL_TOP = (226, 238, 231)
PANEL_BOT = (193, 212, 202)

WHITE_TOP = (255, 255, 255)
WHITE_BOT = (231, 238, 234)
SIDE_TOP = (214, 225, 219)
SIDE_BOT = (190, 204, 197)
TOP_TOP = (250, 253, 251)
TOP_BOT = (231, 239, 235)
EDGE = (146, 163, 156)

COLOURS = {
    'teal': ((58, 132, 112), (30, 92, 78)),
    'blue': ((62, 118, 142), (33, 82, 103)),
    'amber': ((186, 132, 55), (146, 96, 30)),
    'green': ((74, 134, 96), (42, 96, 64)),
    'plum': ((124, 74, 106), (92, 48, 76)),
}


def tint(c, f):
    """Mix a colour toward white: f=0 keeps it, f=1 is white."""
    return tuple(int(c[i] + (255 - c[i]) * f) for i in range(3))


def vgrad(w, h, c0, c1):
    t = np.linspace(0, 1, h)[:, None]
    arr = np.array(c0)[None, :] * (1 - t) + np.array(c1)[None, :] * t
    return np.repeat(arr[:, None, :], w, axis=1).astype(np.uint8)


def hgrad(w, h, c0, c1):
    t = np.linspace(0, 1, w)[None, :]
    arr = np.array(c0)[:, None] * (1 - t) + np.array(c1)[:, None] * t
    arr = np.repeat(arr[:, :, None], h, axis=2)
    return np.transpose(arr, (2, 1, 0)).astype(np.uint8)


def panel():
    return Image.fromarray(vgrad(W, W, PANEL_TOP, PANEL_BOT), 'RGB')


def new_mask():
    return Image.new('L', (W, W), 0)


def fill(obj, mask, grad):
    a = np.array(mask) > 0
    obj[a] = grad[a]


def outline(obj, mask, colour=EDGE, width=3):
    edge = mask.filter(ImageFilter.FIND_EDGES).point(lambda v: 255 if v > 40 else 0)
    edge = edge.filter(ImageFilter.MaxFilter(max(3, width if width % 2 else width + 1)))
    a = np.array(edge) > 0
    obj[a] = np.array(colour, dtype=np.uint8)


def drop_shadow(base, alpha_mask, dy, blur, strength=0.55):
    sh = alpha_mask.filter(ImageFilter.GaussianBlur(blur))
    sh = Image.fromarray((np.array(sh).astype(np.float32) * strength).clip(0, 255).astype(np.uint8))
    sh = ImageChops_offset(sh, 0, dy)
    dark = Image.new('RGB', (W, W), (96, 112, 105))
    return Image.composite(dark, base, sh.point(lambda v: int(v * 0.8)))


def ImageChops_offset(img, dx, dy):
    out = Image.new('L', img.size, 0)
    out.paste(img, (dx, dy))
    return out


def compose(base, obj, alpha):
    return Image.composite(obj, base, alpha)


def rounded_mask(box, r):
    m = new_mask()
    ImageDraw.Draw(m).rounded_rectangle(box, radius=r, fill=255)
    return m


def ellipse_mask(box):
    m = new_mask()
    ImageDraw.Draw(m).ellipse(box, fill=255)
    return m


def polygon_mask(pts):
    m = new_mask()
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return m


def rect_mask(box):
    m = new_mask()
    ImageDraw.Draw(m).rectangle(box, fill=255)
    return m


def band(obj, mask, colour):
    """Colour band with a soft sheen: brighter at the top edge."""
    c0, c1 = COLOURS[colour]
    fill(obj, mask, vgrad(W, W, c0, c1))
    sheen = rect_mask((0, 0, W, W))
    del sheen
    top = mask.filter(ImageFilter.GaussianBlur(2))
    a = np.array(top) > 200
    hi = np.array(mask)
    rows = np.where(hi.any(axis=1))[0]
    if len(rows):
        y0 = rows[0]
        line = rect_mask((0, y0, W, y0 + max(2, W // 220)))
        m = Image.fromarray(((np.array(line) > 0) & a).astype(np.uint8) * 255)
        obj[np.array(m) > 0] = np.array([min(255, c0[0] + 34), min(255, c0[1] + 34), min(255, c0[2] + 34)])


def carton(colour='teal'):
    obj = np.zeros((W, W, 3), np.uint8)
    alpha = new_mask()

    fx0, fx1 = W * 0.17, W * 0.58
    fy0, fy1 = W * 0.28, W * 0.83
    dx, dy = W * 0.27, W * 0.13

    top = polygon_mask([(fx0, fy0), (fx0 + dx, fy0 - dy), (fx1 + dx, fy0 - dy), (fx1, fy0)])
    side = polygon_mask([(fx1, fy0), (fx1 + dx, fy0 - dy), (fx1 + dx, fy1 - dy), (fx1, fy1)])
    front = rect_mask((fx0, fy0, fx1, fy1))

    fill(obj, top, vgrad(W, W, TOP_TOP, TOP_BOT))
    c0, c1 = COLOURS[colour]
    fill(obj, side, vgrad(W, W, tint(c0, 0.72), tint(c1, 0.58)))
    fill(obj, front, vgrad(W, W, WHITE_TOP, WHITE_BOT))

    b = rect_mask((fx0, fy0 + W * 0.045, fx1, fy0 + W * 0.125))
    band(obj, b, colour)

    # blank label panel
    lab = rounded_mask((fx0 + W * 0.035, fy0 + W * 0.16, fx1 - W * 0.035, fy1 - W * 0.16), W * 0.012)
    fill(obj, lab, vgrad(W, W, (252, 253, 253), (238, 243, 240)))
    for i in range(4):
        y = fy0 + W * 0.20 + i * W * 0.038
        ln = rect_mask((fx0 + W * 0.055, y, fx1 - W * 0.055 - (0 if i < 3 else W * 0.09), y + W * 0.009))
        obj[np.array(ln) > 0] = np.array((198, 208, 203), np.uint8)

    for m in (top, side, front, lab):
        alpha = Image.fromarray(np.maximum(np.array(alpha), np.array(m)))
    outline(obj, front)
    outline(obj, top)
    outline(obj, side)
    return Image.fromarray(obj, 'RGB'), alpha


def blister(colour='blue'):
    obj = np.zeros((W, W, 3), np.uint8)
    alpha = rounded_mask((W * 0.11, W * 0.25, W * 0.89, W * 0.79), W * 0.035)

    c0, c1 = COLOURS[colour]
    fill(obj, alpha, hgrad(W, W, tint(c0, 0.45), tint(c1, 0.30)))
    inner = rounded_mask((W * 0.125, W * 0.265, W * 0.875, W * 0.775), W * 0.028)
    fill(obj, inner, hgrad(W, W, tint(c0, 0.62), tint(c1, 0.44)))

    b = rect_mask((W * 0.11, W * 0.25, W * 0.89, W * 0.345))
    band(obj, b, colour)

    cols, rows = 4, 3
    pad_x, pad_y = W * 0.045, W * 0.05
    cw = (W * 0.78 - 2 * pad_x) / cols
    ch = (W * 0.54 - 2 * pad_y) / rows
    for r in range(rows):
        for c in range(cols):
            cx = W * 0.11 + pad_x + cw * (c + 0.5)
            cy = W * 0.315 + pad_y + ch * (r + 0.5)
            rw, rh = cw * 0.30, ch * 0.33
            m = ellipse_mask((cx - rw, cy - rh, cx + rw, cy + rh))
            fill(obj, m, vgrad(W, W, (255, 255, 255), (203, 214, 209)))
            outline(obj, m, (176, 190, 184), 2)
            hl = ellipse_mask((cx - rw * 0.55, cy - rh * 0.72, cx - rw * 0.05, cy - rh * 0.16))
            obj[np.array(hl) > 0] = np.array((255, 255, 255), np.uint8)
    outline(obj, alpha)
    return Image.fromarray(obj, 'RGB'), alpha


def bottle(colour='amber'):
    obj = np.zeros((W, W, 3), np.uint8)
    body = rounded_mask((W * 0.25, W * 0.33, W * 0.75, W * 0.85), W * 0.06)
    shoulder = polygon_mask([(W * 0.25, W * 0.40), (W * 0.37, W * 0.235),
                             (W * 0.63, W * 0.235), (W * 0.75, W * 0.40)])
    neck = rect_mask((W * 0.37, W * 0.205, W * 0.63, W * 0.26))
    cap = rounded_mask((W * 0.345, W * 0.095, W * 0.655, W * 0.215), W * 0.022)

    fill(obj, body, hgrad(W, W, (255, 255, 255), (196, 209, 203)))
    fill(obj, shoulder, hgrad(W, W, (255, 255, 255), (200, 213, 207)))
    fill(obj, neck, hgrad(W, W, (250, 252, 251), (206, 218, 212)))
    fill(obj, cap, vgrad(W, W, (150, 168, 161), (104, 122, 116)))

    lab = rounded_mask((W * 0.27, W * 0.42, W * 0.73, W * 0.74), W * 0.018)
    band(obj, lab, colour)
    for i in range(4):
        y = W * 0.50 + i * W * 0.042
        ln = rect_mask((W * 0.31, y, W * 0.69 - (0 if i < 3 else W * 0.08), y + W * 0.010))
        obj[np.array(ln) > 0] = np.array((255, 255, 255), np.uint8)

    alpha = new_mask()
    for m in (body, shoulder, neck, cap, lab):
        alpha = Image.fromarray(np.maximum(np.array(alpha), np.array(m)))
    for m in (body, shoulder, neck, cap, lab):
        outline(obj, m, EDGE if m is not cap else (108, 126, 120), 3)
    return Image.fromarray(obj, 'RGB'), alpha


def tube(colour='green'):
    obj = np.zeros((W, W, 3), np.uint8)
    x0, x1 = W * 0.32, W * 0.68
    cap = rounded_mask((x0 - W * 0.018, W * 0.09, x1 + W * 0.018, W * 0.20), W * 0.02)
    body = rounded_mask((x0, W * 0.20, x1, W * 0.80), W * 0.03)
    crimp = rect_mask((x0, W * 0.80, x1, W * 0.845))

    fill(obj, body, hgrad(W, W, (255, 255, 255), (198, 211, 205)))
    fill(obj, crimp, vgrad(W, W, (232, 238, 235), (204, 216, 210)))
    fill(obj, cap, vgrad(W, W, (150, 168, 161), (104, 122, 116)))

    lab = rounded_mask((x0 + W * 0.016, W * 0.30, x1 - W * 0.016, W * 0.70), W * 0.014)
    band(obj, lab, colour)
    for i in range(4):
        y = W * 0.40 + i * W * 0.05
        ln = rect_mask((x0 + W * 0.045, y, x1 - W * 0.075, y + W * 0.010))
        obj[np.array(ln) > 0] = np.array((255, 255, 255), np.uint8)

    for i in range(9):
        x = x0 + (x1 - x0) * (0.05 + i * 0.112)
        ln = rect_mask((x, W * 0.805, x + 2, W * 0.842))
        obj[np.array(ln) > 0] = np.array((186, 200, 194), np.uint8)

    alpha = new_mask()
    for m in (body, crimp, cap, lab):
        alpha = Image.fromarray(np.maximum(np.array(alpha), np.array(m)))
    for m in (body, crimp, cap, lab):
        outline(obj, m, EDGE if m is not cap else (108, 126, 120), 3)
    return Image.fromarray(obj, 'RGB'), alpha


def sachet(colour='plum'):
    obj = np.zeros((W, W, 3), np.uint8)
    pouch = rounded_mask((W * 0.17, W * 0.16, W * 0.83, W * 0.86), W * 0.022)
    fill(obj, pouch, hgrad(W, W, (255, 255, 255), (206, 218, 212)))

    for y in (W * 0.16, W * 0.81):
        m = rect_mask((W * 0.17, y, W * 0.83, y + W * 0.05))
        fill(obj, m, vgrad(W, W, (236, 242, 239), (206, 218, 212)))
        for i in range(15):
            x = W * 0.17 + (W * 0.66) * (0.03 + i * 0.068)
            ln = rect_mask((x, y + W * 0.006, x + 2, y + W * 0.044))
            obj[np.array(ln) > 0] = np.array((180, 194, 188), np.uint8)

    lab = rounded_mask((W * 0.215, W * 0.28, W * 0.785, W * 0.74), W * 0.014)
    band(obj, lab, colour)
    for i in range(4):
        y = W * 0.38 + i * W * 0.072
        ln = rect_mask((W * 0.255, y, W * 0.745 - (0 if i < 3 else W * 0.08), y + W * 0.012))
        obj[np.array(ln) > 0] = np.array((255, 255, 255), np.uint8)

    outline(obj, pouch)
    return Image.fromarray(obj, 'RGB'), pouch


FORMS = {
    'box': carton,
    'blister': blister,
    'bottle': bottle,
    'tube': tube,
    'sachet': sachet,
}

# Two variants per form: same palette family, same framing, different band
# colour, so a grid of tablets is not the same drawing repeated.
VARIANTS = {
    'box': ['teal', 'blue'],
    'blister': ['blue', 'green'],
    'bottle': ['amber', 'plum'],
    'tube': ['green', 'teal'],
    'sachet': ['plum', 'amber'],
}

ZOOM = 1.14


def zoom(img):
    side = int(W / ZOOM)
    off = (W - side) // 2
    return img.crop((off, off, off + side, off + side)).resize((W, W), Image.LANCZOS)


out_dir = 'assets/images/pack'
os.makedirs(out_dir, exist_ok=True)
total = 0
for name, fn in FORMS.items():
    for i, colour in enumerate(VARIANTS[name]):
        obj, alpha = fn(colour)
        base = drop_shadow(panel(), alpha, int(W * 0.035), int(W * 0.018), 0.75)
        img = compose(base, obj, alpha)
        img = zoom(img).resize((OUT, OUT), Image.LANCZOS)
        path = f'{out_dir}/{name}_{chr(97 + i)}.jpg'
        img.save(path, quality=88, optimize=True, progressive=True)
        size = os.path.getsize(path)
        total += size
        print(path, size, 'bytes')
print('total', total, 'bytes')
