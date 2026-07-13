from PIL import Image, ImageDraw
import math

S = 4
W = 1024 * S

TEAL = (14, 116, 90)
TEAL_DEEP = (10, 96, 74)
CREAM = (250, 243, 228)
CORAL = (223, 96, 54)

img = Image.new("RGB", (W, W), TEAL)
d = ImageDraw.Draw(img)

d.ellipse([-0.55 * W, 0.52 * W, 1.55 * W, 2.6 * W], fill=TEAL_DEEP)

cx = 512 * S

body_l, body_r = 236 * S, 788 * S
body_t, body_b = 436 * S, 856 * S
body_rad = 108 * S

sh_cy = 446 * S
R1 = 168 * S
R2 = 92 * S

shackle = Image.new("L", (W, W), 0)
sd = ImageDraw.Draw(shackle)
sd.ellipse([cx - R1, sh_cy - R1, cx + R1, sh_cy + R1], fill=255)
sd.ellipse([cx - R2, sh_cy - R2, cx + R2, sh_cy + R2], fill=0)
sd.rectangle([0, sh_cy, W, W], fill=0)
sd.rectangle([cx - R1, sh_cy - 2, cx - R2, body_t + 30 * S], fill=255)
sd.rectangle([cx + R2, sh_cy - 2, cx + R1, body_t + 30 * S], fill=255)
img.paste(CREAM, (0, 0), shackle)

d.rounded_rectangle([body_l, body_t, body_r, body_b], radius=body_rad, fill=CREAM)

def capsule_layer(length, thick, angle_deg):
    pad = length
    layer = Image.new("L", (2 * pad, 2 * pad), 0)
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle(
        [pad - length // 2, pad - thick // 2, pad + length // 2, pad + thick // 2],
        radius=thick // 2, fill=255)
    return layer.rotate(angle_deg, resample=Image.BICUBIC, center=(pad, pad))

x_cx, x_cy = cx, 646 * S
bar_len, bar_th = 262 * S, 64 * S
for ang in (45, -45):
    cap = capsule_layer(bar_len, bar_th, ang)
    img.paste(CORAL, (x_cx - cap.width // 2, x_cy - cap.height // 2), cap)

icon = img.resize((1024, 1024), Image.LANCZOS)
icon.save("/sessions/festive-admiring-knuth/mnt/outputs/MathGate/AppIcon/AppIcon-1024.png")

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
sheet.save("/sessions/festive-admiring-knuth/mnt/outputs/MathGate/AppIcon/AppIcon-preview.png")
print("done")
