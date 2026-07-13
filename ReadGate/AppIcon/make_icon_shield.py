from PIL import Image, ImageDraw
import numpy as np

S = 4
W = 1024 * S

TOP = np.array([86, 148, 214])
BOT = np.array([17, 55, 110])
X_BLUE = (37, 96, 165)
WHITE = (250, 252, 255)

yy, xx = np.mgrid[0:W, 0:W].astype(np.float32)
t = ((W - xx) + yy) / (2 * W)
grad = (TOP[None, None, :] * (1 - t[..., None]) + BOT[None, None, :] * t[..., None]).astype(np.uint8)
img = Image.fromarray(grad, "RGB")

def qbez(p0, c, p1, n=120):
    ts = np.linspace(0, 1, n)
    return [((1 - u) ** 2 * p0[0] + 2 * (1 - u) * u * c[0] + u ** 2 * p1[0],
             (1 - u) ** 2 * p0[1] + 2 * (1 - u) * u * c[1] + u ** 2 * p1[1]) for u in ts]

def shield_path(cx, apex_y, corner_y, half_w, tip_y):
    tl = (cx - half_w, corner_y)
    tr = (cx + half_w, corner_y)
    apex = (cx, apex_y)
    tip = (cx, tip_y)
    pts = [tl, apex, tr]
    pts += qbez(tr, (cx + half_w + 8 * S, corner_y + 0.62 * (tip_y - corner_y)), tip)
    pts += qbez(tip, (cx - half_w - 8 * S, corner_y + 0.62 * (tip_y - corner_y)), tl)
    return pts

cx = 512 * S
outer = shield_path(cx, 138 * S, 186 * S, 300 * S, 830 * S)
inner = shield_path(cx, 178 * S, 222 * S, 262 * S, 782 * S)

ring = Image.new("L", (W, W), 0)
rd = ImageDraw.Draw(ring)
rd.polygon(outer, fill=255)
rd.polygon(inner, fill=0)
img.paste(WHITE, (0, 0), ring)

sh_cy = 456 * S
R1, R2 = 86 * S, 48 * S
body_t = 492 * S
shackle = Image.new("L", (W, W), 0)
sd = ImageDraw.Draw(shackle)
sd.ellipse([cx - R1, sh_cy - R1, cx + R1, sh_cy + R1], fill=255)
sd.ellipse([cx - R2, sh_cy - R2, cx + R2, sh_cy + R2], fill=0)
sd.rectangle([0, sh_cy, W, W], fill=0)
sd.rectangle([cx - R1, sh_cy - 2, cx - R2, body_t + 20 * S], fill=255)
sd.rectangle([cx + R2, sh_cy - 2, cx + R1, body_t + 20 * S], fill=255)
img.paste(WHITE, (0, 0), shackle)

d = ImageDraw.Draw(img)
d.rounded_rectangle([378 * S, body_t, 646 * S, 700 * S], radius=46 * S, fill=WHITE)

def capsule_layer(length, thick, angle_deg):
    pad = length
    layer = Image.new("L", (2 * pad, 2 * pad), 0)
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle(
        [pad - length // 2, pad - thick // 2, pad + length // 2, pad + thick // 2],
        radius=thick // 2, fill=255)
    return layer.rotate(angle_deg, resample=Image.BICUBIC, center=(pad, pad))

x_cy = 596 * S
bar_len, bar_th = 136 * S, 34 * S
for ang in (45, -45):
    cap = capsule_layer(bar_len, bar_th, ang)
    img.paste(X_BLUE, (cx - cap.width // 2, x_cy - cap.height // 2), cap)

icon = img.resize((1024, 1024), Image.LANCZOS)
icon.save("/sessions/festive-admiring-knuth/mnt/outputs/MathGate/AppIcon/AppIcon-shield-1024.png")

def rounded(im, frac=0.2237):
    r = int(im.width * frac)
    m = Image.new("L", (im.width * 4, im.height * 4), 0)
    md = ImageDraw.Draw(m)
    md.rounded_rectangle([0, 0, m.width, m.height], radius=r * 4, fill=255)
    m = m.resize(im.size, Image.LANCZOS)
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0), m)
    return out

sheet = Image.new("RGB", (1024, 560), (244, 241, 235))
y0 = 120
for size, x in [(360, 80), (180, 520), (120, 760), (60, 930)]:
    ic = rounded(icon.resize((size, size), Image.LANCZOS))
    sheet.paste(ic, (x, y0 + (360 - size) // 2), ic)
sheet.save("/sessions/festive-admiring-knuth/mnt/outputs/MathGate/AppIcon/AppIcon-shield-preview.png")
print("done")
