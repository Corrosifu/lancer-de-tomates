#!/usr/bin/env python3
"""Dessine toutes les images du jeu en SVG. Usage : python3 art/make_svg.py
Les personnages partagent un même canevas de 440 x 760 (pieds en bas) : corps, visage et accessoire se superposent sans réglage."""
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "game/art"
K = "#1d1a26"  # contour


def save(name: str, w: int, h: int, body: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n'
        f'<g stroke="{K}" stroke-width="10" stroke-linejoin="round" stroke-linecap="round" fill="none">\n{body.strip()}\n</g>\n</svg>\n',
        encoding="utf-8", newline="\n")


def p(d: str, fill: str = "none", extra: str = "") -> str:
    return f'<path d="{d}" fill="{fill}" {extra}/>\n'


def c(x: float, y: float, r: float, fill: str, extra: str = "") -> str:
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" {extra}/>\n'


def e(x: float, y: float, rx: float, ry: float, fill: str, extra: str = "") -> str:
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" {extra}/>\n'


FLAT = 'stroke="none"'


def eyes(x: float, y: float, gap: float, look: float = 0, rx: float = 17, ry: float = 21) -> str:
    return "".join(e(x + s * gap, y, rx, ry, "#fff", 'stroke-width="7"') + c(x + s * gap + look, y + 2, 8, K, FLAT) for s in (-1, 1))


def shut(x: float, y: float, gap: float) -> str:  # yeux plissés > <
    return p(f"M{x-gap-17} {y-15} L{x-gap+13} {y} L{x-gap-17} {y+15}") + p(f"M{x+gap+17} {y-15} L{x+gap-13} {y} L{x+gap+17} {y+15}")


def brows(x: float, y: float, gap: float, tilt: float) -> str:  # tilt > 0 : colère
    return p(f"M{x-gap-22} {y-tilt} L{x-gap+20} {y+tilt}", extra='stroke-width="13"') + p(f"M{x+gap+22} {y-tilt} L{x+gap-20} {y+tilt}", extra='stroke-width="13"')


def steam(x: float, y: float, w: float) -> str:
    return "".join(p(f"M{x+s*w} {y} q{s*26} -8 {s*22} -30 q{s*30} 0 {s*24} -28", extra='stroke="#fff" stroke-width="9"') for s in (-1, 1))


# --- Le Tribun : large, carré, poings levés, cravate rouge ---
SKIN = "#f2c49b"
save("tribun_corps", 440, 760,
     p("M150 560 L140 745 L205 745 L220 600 L235 745 L300 745 L290 560 Z", "#3b3f56")
     + p("M60 330 L24 210 L78 190 L128 300 Z", "#565c7d") + p("M380 330 L416 210 L362 190 L312 300 Z", "#565c7d")
     + c(48, 178, 36, SKIN) + c(392, 178, 36, SKIN)
     + p("M30 172 h34 M34 190 h30 M376 172 h34 M376 190 h30", extra='stroke-width="6"')
     + p("M40 320 Q60 275 170 268 L270 268 Q380 275 400 320 L318 590 L122 590 Z", "#565c7d")
     + p("M170 268 L220 400 L270 268 Z", "#fff")
     + p("M203 282 L237 282 L230 312 L252 440 L220 478 L188 440 L210 312 Z", "#d92b3a")
     + p("M124 292 L196 450 M316 292 L244 450", extra='stroke-width="7"')
     + p("M132 180 Q128 262 220 268 Q312 262 308 180 Q312 88 220 86 Q128 88 132 180 Z", SKIN)
     + p("M130 168 Q116 84 196 72 Q258 54 302 96 Q322 126 308 170 Q286 124 220 122 Q152 124 130 168 Z", "#8d8f9c"))
save("tribun_neutre", 440, 760, brows(220, 150, 40, 5) + eyes(220, 180, 40) + p("M214 190 q18 14 2 20", extra='stroke-width="7"') + p("M188 234 Q220 224 252 234"))
save("tribun_touche", 440, 760, brows(220, 142, 40, -7) + shut(220, 182, 42) + e(220, 234, 24, 20, "#7a1f2b"))
save("tribun_furieux", 440, 760, steam(220, 170, 104) + brows(220, 156, 40, 12) + eyes(220, 184, 40, 0, 17, 17)
     + p("M176 220 Q220 204 264 220 L256 254 Q220 264 184 254 Z", "#7a1f2b") + p("M186 226 Q220 214 254 226 L252 234 L188 234 Z", "#fff", 'stroke-width="5"'))
save("tribun_accessoire", 440, 760, e(220, 40, 84, 22, "none", 'stroke-width="26"') + e(220, 40, 84, 22, "none", 'stroke="#ffd23f" stroke-width="12"'))

# --- La Guetteuse : haute et en cloche, grand manteau, chapeau de vigie, longue-vue ---
SKIN = "#e9b48c"
save("guetteuse_corps", 440, 760,
     p("M176 690 L170 745 L212 745 L214 690 Z M228 690 L230 745 L272 745 L266 690 Z", "#2c2540")
     + p("M184 262 Q130 420 84 700 Q220 736 356 700 Q310 420 256 262 Z", "#1f9e8f")
     + p("M220 280 V712", extra='stroke-width="7"') + "".join(c(240, y, 7, "#ffd23f", 'stroke-width="5"') for y in (360, 440, 520, 600))
     + p("M182 280 Q132 330 124 440 Q150 470 176 446 Q180 380 204 330 Z", "#178377") + c(150, 462, 24, SKIN)
     + p("M176 258 Q220 306 264 258 L276 296 Q220 336 164 296 Z", "#f4a72c")
     + p("M142 128 Q124 262 164 270 Q220 288 276 270 Q316 262 298 128 Z", "#6d3d2a")
     + p("M156 170 Q156 256 220 262 Q284 256 284 170 Q284 120 220 118 Q156 120 156 170 Z", SKIN)
     + p("M94 128 Q220 78 346 128 Q220 156 94 128 Z", "#28305e") + p("M150 112 Q156 40 220 38 Q284 40 290 112 Q220 94 150 112 Z", "#28305e")
     + p("M151 104 Q220 84 289 104", extra='stroke="#ffd23f" stroke-width="8"'))
save("guetteuse_neutre", 440, 760, eyes(222, 182, 32, 8, 18, 22) + p("M200 232 Q222 242 246 230"))
save("guetteuse_touche", 440, 760, shut(222, 184, 34) + e(222, 234, 16, 18, "#7a1f2b"))
save("guetteuse_furieux", 440, 760, steam(220, 176, 84) + brows(222, 160, 32, 9) + eyes(222, 188, 32, 8, 17, 17) + p("M194 240 L208 228 L222 240 L236 228 L250 240"))
save("guetteuse_accessoire", 440, 760,
     p("M250 288 Q312 300 352 236 L322 206 Q296 246 262 254 Z", "#178377")
     + p("M296 172 L352 160 L356 200 L300 206 Z", "#c98a2b") + p("M350 154 L420 138 L426 208 L356 206 Z", "#e6b04a") + c(334, 214, 25, SKIN))

# --- Le Sortant : fin, cintré, main sur la hanche, valise ---
SKIN = "#f5cda6"
save("sortant_corps", 440, 760,
     p("M176 520 L162 745 L212 745 L222 570 L238 745 L288 745 L268 520 Z", "#1c2b57")
     + p("M166 306 L78 410 L160 500 L178 460 L130 412 L180 370 Z", "#27407f")
     + p("M276 306 Q330 380 336 494 L298 500 Q290 420 258 372 Z", "#27407f") + c(318, 514, 24, SKIN)
     + p("M160 296 Q220 262 280 296 L262 430 L276 560 L166 560 L180 430 Z", "#27407f")
     + p("M194 276 L220 370 L246 276 Z", "#fff") + p("M212 286 h18 l8 74 l-18 24 l-16 -24 Z", "#55b4e8")
     + p("M200 256 V284 Q220 302 240 284 V256 Z", SKIN)
     + p("M152 168 Q150 262 220 270 Q290 262 288 168 Q286 96 220 94 Q154 96 152 168 Z", SKIN)
     + p("M150 172 Q138 92 200 74 Q276 54 304 108 Q262 96 214 116 Q172 132 150 172 Z", "#5d3b23"))
save("sortant_neutre", 440, 760, p("M172 144 Q190 130 208 142 M236 146 L268 146", extra='stroke-width="11"') + eyes(222, 176, 32, 3, 15, 17) + p("M194 226 Q228 246 256 218") + p("M252 212 l12 4", extra='stroke-width="7"'))
save("sortant_touche", 440, 760, brows(222, 140, 32, -8) + eyes(222, 178, 32, 0, 20, 25) + e(222, 236, 13, 17, "#7a1f2b"))
save("sortant_furieux", 440, 760, steam(220, 170, 82) + brows(222, 152, 32, 10) + eyes(222, 180, 32, 0, 15, 15) + p("M188 222 H256 V244 H188 Z M211 222 V244 M234 222 V244", "#fff", 'stroke-width="7"'))
save("sortant_accessoire", 440, 760,
     p("M296 548 V526 Q296 512 318 512 Q340 512 340 526 V548", extra='stroke-width="12"')
     + p("M242 548 H396 Q408 548 408 562 V666 Q408 680 396 680 H242 Q230 680 230 666 V562 Q230 548 242 548 Z", "#b5652f")
     + p("M264 548 V680 M374 548 V680", extra='stroke="#7c3f18" stroke-width="12"') + p("M306 604 h26 v22 h-26 Z", "#ffd23f", 'stroke-width="7"'))

# --- Objets et taches ---
save("tomate", 160, 160, p("M80 38 Q150 26 148 90 Q144 150 80 148 Q16 150 12 90 Q10 26 80 38 Z", "#e5352b")
     + p("M80 40 L52 22 M80 40 L108 20 M80 40 L80 12 M80 40 L42 46 M80 40 L118 46", extra='stroke="#1d1a26" stroke-width="18"')
     + p("M80 40 L52 22 M80 40 L108 20 M80 40 L80 12 M80 40 L42 46 M80 40 L118 46", extra='stroke="#4caf3d" stroke-width="9"')
     + p("M34 84 Q34 62 50 58", extra='stroke="#fff" stroke-width="9"'))
save("farine", 160, 160, p("M30 34 L130 34 L142 146 L18 146 Z", "#f6ecd6") + p("M34 34 L26 14 L52 22 L80 12 L108 22 L134 14 L126 34 Z", "#fff")
     + p("M58 118 Q80 40 102 118 M80 118 V70 M80 86 L64 76 M80 86 L96 76 M80 102 L64 92 M80 102 L96 92", extra='stroke="#c98a2b" stroke-width="7"'))
save("assiette", 160, 160, c(80, 80, 68, "#fff") + c(80, 80, 42, "#e8f1fb", 'stroke-width="6"')
     + "".join(p(d, extra='stroke="#3b82d6" stroke-width="8"') for d in ("M80 24 V28", "M80 132 V136", "M24 80 H28", "M132 80 H136", "M40 40 l3 3", "M117 117 l3 3", "M120 40 l-3 3", "M43 117 l-3 3")))
save("tache_tomate", 220, 220, p("M108 40 Q128 12 138 48 Q190 28 172 78 Q214 92 176 118 Q200 168 150 158 Q142 210 114 166 Q74 206 76 154 Q20 164 48 118 Q8 92 54 80 Q40 28 108 40 Z", "#e5352b", 'stroke="#8f1717" stroke-width="7"')
     + "".join(e(x, y, 6, 9, "#ffd98a", FLAT) for x, y in ((90, 90), (130, 84), (112, 124), (146, 122))))
save("tache_farine", 220, 220, p("M60 70 Q70 26 112 46 Q160 26 166 74 Q206 96 170 130 Q168 182 118 166 Q70 186 58 140 Q14 112 60 70 Z", "#fff", 'stroke="#cfc6b4" stroke-width="7"'))
save("tache_assiette", 220, 220, "".join(p(d, "#fff", 'stroke-width="7"') for d in ("M108 100 L60 60 L104 36 Z", "M122 98 L132 40 L176 74 Z", "M126 116 L190 112 L160 160 Z", "M104 124 L118 186 L66 166 Z", "M94 112 L34 130 L42 84 Z")))
save("nuage", 260, 260, p("M60 90 Q64 34 124 46 Q180 18 204 74 Q254 92 232 144 Q240 206 178 208 Q128 248 86 210 Q22 212 32 152 Q6 110 60 90 Z", "#fff", 'stroke="#d8d0c0" stroke-width="8"'))
save("bombe_farine", 260, 300, p("M44 96 Q10 180 40 264 Q130 300 220 264 Q250 180 216 96 Z", "#f6ecd6") + p("M44 96 Q30 40 74 46 Q96 20 130 40 Q164 20 186 46 Q230 40 216 96 Q130 118 44 96 Z", "#fff")
     + p("M50 92 Q130 114 210 92", extra='stroke="#d92b3a" stroke-width="16"') + p("M96 230 Q130 110 164 230 M130 230 V150 M130 176 L106 160 M130 176 L154 160 M130 204 L106 188 M130 204 L154 188", extra='stroke="#c98a2b" stroke-width="9"'))
X = "M20 20 L60 60 M140 20 L100 60 M20 140 L60 100 M140 140 L100 100"
save("hitmarker", 160, 160, p(X, extra='stroke-width="26"') + p(X, extra='stroke="#fff" stroke-width="12"'))

# --- Décor de meeting, plus grand que l'écran pour couvrir tous les formats ---
S = 'stroke-width="8"'
flags = "".join(p(f"M{x} {700 + 26 * (i % 2)} h110 l-55 90 Z", ("#ffd23f", "#ff7f50", "#7fd1c7")[i % 3], S) for i, x in enumerate(range(10, 2000, 118)))
save("decor", 2000, 2800, p("M0 0 H2000 V1560 H0 Z", "#35508a", FLAT)
     + "".join(p(f"M{x} 0 h100 V1560 h-100 Z", "#2f477c", FLAT) for x in range(0, 2000, 200))
     + p("M760 0 L300 1560 H1000 Z M1240 0 L1700 1560 H1000 Z", "#ffffff", 'stroke="none" fill-opacity="0.07"')
     + p("M0 716 Q1000 700 2000 716", extra=S) + flags
     + p("M0 1540 H2000 V2800 H0 Z", "#c98d58", S)
     + "".join(p(f"M{1000 + (x - 1000) * 0.55} 1544 L{1000 + (x - 1000) * 1.6} 2800", extra='stroke="#a86f40" stroke-width="7"') for x in range(-200, 2300, 200))
     + e(1000, 1645, 440, 62, "#000", 'stroke="none" fill-opacity="0.16"')
     + p("M0 1810 H2000 V1850 H0 Z", "#d92b3a", S))
print("Images écrites dans", OUT)
