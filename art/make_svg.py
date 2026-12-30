#!/usr/bin/env python3
"""Dessine toutes les images du jeu en SVG, style BD franco-belge : gros contour noir, aplats, une seule ombre nette.
Usage : python3 art/make_svg.py, puis python3 art/declare_assets.py

Personnages : canevas commun de 600 x 820, pieds à y = 750, cou en (300, 280). Les couches bras, corps, visage et accessoire
se superposent sans réglage, et la tête pivote autour du cou."""
import random
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "game/art"
K = "#0d0b10"
SKIN, SKIN_S = "#f2b98c", "#cf8558"
WHITE, WHITE_S = "#ffffff", "#c9cfe0"
MIRROR = "translate(600 0) scale(-1 1)"
count = 0


def save(name: str, w: int, h: int, body: str, view: str = "", scale: float = 1.0) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w * scale:g}" height="{h * scale:g}" viewBox="{view or f"0 0 {w} {h}"}">\n{body}\n</svg>\n',
        encoding="utf-8", newline="\n")


def layer(name: str, body: str) -> None:
    save(name, 600, 820, body, "0 -40 600 820", 0.9)


def shape(d: str, fill: str, shade: str = "", shadow: str = "", w: float = 11) -> str:
    """Aplat, une ombre nette découpée dans la forme, puis contour."""
    global count
    count += 1
    s = f'<path d="{d}" fill="{fill}"/>'
    if shadow:
        parts = "".join(f'<path d="{part} Z" fill="{shade}"/>' for part in shadow.split(" Z") if part.strip())
        s = f'<clipPath id="c{count}"><path d="{d}"/></clipPath>{s}<g clip-path="url(#c{count})">{parts}</g>'
    return s + line(d, w) + "\n"


def line(d: str, w: float = 7, color: str = K) -> str:
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>\n'


def flat(d: str, color: str) -> str:
    return f'<path d="{d}" fill="{color}"/>\n'


def dot(x: float, y: float, r: float, color: str = K) -> str:
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>\n'


def group(transform: str, body: str) -> str:
    return f'<g transform="{transform}">{body}</g>\n'


def both(body: str) -> str:
    return body + group(MIRROR, body)


def crossed(x: float, y: float) -> str:  # yeux fermés sous le choc : > <
    return line(f"M{x-24} {y-20} L{x+20} {y} L{x-24} {y+20}", 11)


def stars() -> str:  # chandelles autour de la tête, code classique de la BD
    star = "M0 -22 L6 -7 L22 -6 L10 4 L14 20 L0 11 L-14 20 L-10 4 L-22 -6 L-6 -7 Z"
    return "".join(group(f"translate({x} {y}) rotate({a})", shape(star, "#ffd21f", w=7)) for x, y, a in ((150, 96, -14), (452, 84, 12), (120, 200, 20)))


def steam() -> str:
    puff = shape("M140 150 C120 152 110 138 118 126 C102 122 100 104 114 98 C116 82 138 80 144 94 C160 92 166 110 156 118 C164 132 156 148 140 150 Z", "#fff", WHITE_S, "M100 128 H170 V160 H100 Z", 8)
    return group("translate(-22 0)", puff) + group("translate(622 0) scale(-1 1)", puff)


# ---------------------------------------------------------------- Le Tribun
SUIT, SUIT_S, PANTS, PANTS_S = "#5b6f96", "#3b4a6d", "#39435c", "#252c40"
HAIR, HAIR_S = "#3a2a26", "#1f1614"
fist = (shape("M36 208 C20 184 14 156 24 138 C28 126 42 122 52 128 C56 112 78 108 86 120 C96 108 116 112 118 126 C132 122 142 134 140 150 C142 176 134 204 122 222 Z", SKIN, SKIN_S,
              "M10 180 C40 204 90 206 146 176 V240 H10 Z M20 130 C28 160 24 180 34 200 L10 200 V130 Z")
        + line("M52 128 C48 142 50 154 56 162") + line("M86 120 C82 136 84 150 88 160") + line("M118 128 C114 140 114 150 118 160")
        + shape("M36 170 C52 158 84 158 104 168 C116 176 110 192 96 192 C76 192 60 190 44 196 Z", SKIN, SKIN_S, "M36 184 H112 V200 H36 Z", 9))
arm = (shape("M190 344 C120 366 66 372 46 330 C32 300 36 262 48 226 L116 238 C108 262 110 284 122 290 C146 292 170 280 214 282 Z", SUIT, SUIT_S, "M40 316 C80 352 130 344 180 318 L190 360 L60 390 Z")
       + line("M112 292 C102 300 96 306 92 316") + line("M60 300 C68 306 76 306 84 302", 6)
       + shape("M42 206 L122 220 L117 246 L38 232 Z", WHITE, WHITE_S, "M38 224 L120 238 V250 H36 Z", 9) + group("translate(-4 0)", fist))
layer("tribun_bras", both(arm))
leg = (shape("M196 540 C188 610 184 650 186 700 L250 700 C252 660 262 620 276 590 L300 540 Z", PANTS, PANTS_S, "M186 540 H214 C204 620 206 660 210 710 H180 Z")
       + shape("M192 694 C160 700 128 712 124 738 C124 748 132 750 144 750 H250 C258 750 256 712 252 694 Z", "#2b2320", "#120d0c", "M120 734 H260 V756 H120 Z") + flat("M146 716 q14 -10 30 -8 q-10 8 -22 12 Z", "#fff"))
layer("tribun_corps", both(leg)
      + shape("M300 262 C250 262 206 266 176 290 C142 318 150 372 164 430 C174 482 176 540 172 592 C214 612 262 612 300 604 C338 612 386 612 428 592 C424 540 426 482 436 430 C450 372 458 318 424 290 C394 266 350 262 300 262 Z", SUIT, SUIT_S,
              "M150 300 C186 360 180 470 206 620 H150 Z M452 300 C408 380 420 480 384 620 H452 Z M190 560 C260 590 340 590 410 560 V630 H190 Z")
      + shape("M246 262 L300 470 L354 262 Z", WHITE, w=9)
      + both(shape("M246 256 L176 290 L210 372 L190 384 L300 566 L290 470 Z", SUIT, SUIT_S, "M190 380 L240 392 L300 540 V570 Z", 10) + line("M190 470 C206 476 226 476 240 470"))
      + shape("M276 304 H326 L336 334 L322 350 C338 410 352 470 366 536 L312 612 L254 550 C266 480 274 410 284 350 L268 334 Z", "#e0251f", "#a01217", "M266 338 H338 L322 364 L284 358 Z M326 350 C330 440 330 500 312 614 L372 560 V350 Z")
      + line("M284 350 H322", 8))


def tribun(mood: str) -> str:
    skin, skin_s = ("#ef8a63", "#c4553a") if mood == "furieux" else (SKIN, SKIN_S)
    s = both(shape("M202 150 C176 132 162 152 170 178 C176 200 194 208 208 200 Z", skin, skin_s, "M196 150 H216 V206 H190 Z", 10) + line("M184 164 C190 170 192 178 188 186", 6))
    s += shape("M204 118 C198 170 196 210 214 246 C230 304 262 326 300 326 C338 326 370 304 386 246 C404 210 402 170 396 118 C380 80 220 80 204 118 Z", skin, skin_s,
               "M400 110 C376 190 384 230 340 276 C300 318 250 306 214 262 L240 340 H410 Z M200 100 H400 V128 C340 114 260 114 204 134 Z")
    s += shape("M242 230 C262 218 338 218 358 230 C368 270 346 306 300 308 C254 306 232 270 242 230 Z", "#6b0f16", w=9) + flat("M258 292 C272 268 328 268 342 292 C320 306 280 306 258 292 Z", "#e8585a")
    if mood != "touche":
        s += shape("M246 236 C276 228 324 228 354 236 L350 258 C320 252 280 252 250 258 Z", WHITE, w=6)
        s += both(shape("M228 162 C230 138 280 138 288 158 C290 186 278 198 258 198 C240 198 228 184 228 162 Z", WHITE, WHITE_S, "M224 134 H292 V162 C270 152 250 154 224 166 Z", 7))
        r = 6 if mood == "furieux" else 9
        s += dot(263, 174, r) + dot(337, 174, r)
        s += both(shape("M212 122 C234 112 270 124 294 148 L286 166 C262 150 236 142 216 146 Z", HAIR, w=7) + line("M292 134 C296 140 296 146 294 150", 5))
    else:
        s += both(crossed(256, 172) + shape("M212 132 C230 108 262 102 286 112 L284 130 C262 124 238 130 220 148 Z", HAIR, w=7))
    s += shape("M300 208 C284 196 252 202 232 218 C214 232 190 232 184 212 C180 200 192 194 198 202 C186 180 162 192 166 216 C172 248 216 256 246 240 C268 232 288 236 300 228 C312 236 332 232 354 240 C384 256 428 248 434 216 C438 192 414 180 402 202 C408 194 420 200 416 212 C410 232 386 232 368 218 C348 202 316 196 300 208 Z",
               HAIR, HAIR_S, "M160 226 C220 250 260 220 300 222 C340 220 380 250 440 226 V262 H160 Z", 8)
    s += shape("M288 160 C286 176 258 182 258 202 C260 216 280 222 300 222 C320 222 340 216 342 202 C342 182 314 176 312 160", skin, skin_s, "M346 176 C336 204 300 212 262 200 L270 230 H350 Z", 9) + flat("M274 192 C278 184 288 184 290 188 C286 194 280 198 274 198 Z", "#ffdcbd")
    s += shape("M198 146 C172 116 182 70 214 62 C226 34 268 26 290 42 C316 22 362 30 372 56 C408 60 426 104 402 146 C396 128 388 116 374 112 C360 122 338 118 330 106 C312 122 284 120 274 106 C258 122 236 122 226 114 C212 118 204 130 198 146 Z", HAIR, HAIR_S,
               "M180 100 C220 110 230 84 262 92 C290 104 300 84 330 88 C360 100 380 90 420 110 V160 H180 Z", 10)
    s += flat("M228 66 C240 52 262 50 272 56 C256 58 242 64 232 76 Z", "#7a5b50") + flat("M318 48 C334 42 350 46 356 54 C344 52 330 52 320 56 Z", "#7a5b50")
    return group("rotate(-5 300 280) translate(0 4)", s) + {"neutre": "", "touche": stars(), "furieux": steam()}[mood]


for m in ("neutre", "touche", "furieux"):
    layer(f"tribun_{m}", tribun(m))
layer("tribun_accessoire", group("rotate(-13 300 14)", f'<ellipse cx="300" cy="14" rx="96" ry="24" fill="none" stroke="{K}" stroke-width="30"/><ellipse cx="300" cy="14" rx="96" ry="24" fill="none" stroke="#c98d10" stroke-width="12"/>'
      + line("M204 12 A96 24 0 0 1 396 12", 12, "#ffd21f") + line("M212 22 A96 24 0 0 0 388 22", 6, "#ffd21f")))

# ---------------------------------------------------------------- La Guetteuse
COAT, COAT_S, BLOND, BLOND_S, BROW = "#3f97e6", "#2263ab", "#f8d254", "#cc9424", "#a8721a"
GS, GS_S = "#f4c39c", "#d28f63"
pump = (shape("M244 590 C242 640 246 680 250 716 L282 716 C288 680 294 640 294 590 Z", GS, GS_S, "M240 580 H262 C258 640 262 690 268 726 H240 Z", 10)
        + shape("M246 700 C226 716 204 724 200 740 C200 748 206 750 214 750 H252 L266 734 L272 750 H286 C290 734 290 716 286 700 C274 716 258 716 246 700 Z", COAT_S, "#143f73", "M196 738 H292 V756 H196 Z", 9))
layer("guetteuse_corps", both(pump)
      + shape("M222 470 C206 520 204 570 212 622 C260 636 340 636 388 622 C396 570 394 520 378 470 Z", COAT, COAT_S, "M200 470 H400 V520 C340 540 260 540 200 512 Z M366 500 C370 550 366 600 356 640 H400 V500 Z")
      + line("M300 566 V626", 6)
      + shape("M262 264 C228 268 206 282 202 310 C204 350 226 384 230 412 C228 446 212 474 204 512 C250 532 350 532 396 512 C388 474 372 446 370 412 C374 384 396 350 398 310 C394 282 372 268 338 264 Z", COAT, COAT_S,
              "M376 290 C350 350 344 400 350 440 C356 480 360 510 362 540 H410 V290 Z M198 490 C250 512 350 512 402 490 V540 H198 Z")
      + shape("M256 262 L300 398 L344 262 Z", WHITE, WHITE_S, "M250 262 H350 L336 292 C312 302 288 302 264 292 Z", 8)
      + shape("M274 240 V276 C284 294 316 294 326 276 V240 Z", GS, GS_S, "M268 236 H332 V274 C312 284 288 284 274 270 Z", 9)
      + both(shape("M258 256 L222 282 L244 340 L232 350 L300 432 L296 390 Z", COAT, COAT_S, "M230 346 L256 352 L300 412 V436 Z", 9))
      + line("M300 432 V518", 8) + dot(316, 452, 10) + dot(316, 452, 5, "#ffd21f") + dot(316, 488, 10) + dot(316, 488, 5, "#ffd21f")
      + line("M226 470 L262 478", 7) + line("M340 478 L374 470", 7)
      + shape("M214 288 C178 312 160 370 154 442 C152 462 154 478 158 492 L200 496 C202 450 212 412 232 380 Z", COAT, COAT_S, "M148 440 C176 460 200 450 212 410 L206 504 H148 Z")
      + shape("M160 492 C150 512 154 540 168 546 C186 552 202 540 202 496 Z", GS, GS_S, "M150 526 C172 534 188 528 206 512 V556 H150 Z", 9)
      + shape("M152 474 L206 480 L204 502 L152 496 Z", WHITE, WHITE_S, "M150 488 L206 494 V506 H150 Z", 8))


def guetteuse(mood: str) -> str:
    s = shape("M204 90 C176 140 170 200 166 240 C164 266 178 284 204 286 C232 288 258 282 268 262 H334 C344 282 370 290 398 286 C424 282 436 264 432 240 C426 200 424 140 396 90 Z", BLOND, BLOND_S, "M160 250 C200 274 400 274 440 246 V300 H160 Z M222 110 C212 170 216 230 250 262 L280 300 H330 C390 240 392 170 380 110 Z")
    s += line("M194 180 C190 208 190 230 198 250", 6, BLOND_S) + line("M410 180 C414 206 414 228 406 250", 6, BLOND_S)
    s += shape("M226 60 C214 160 226 236 258 262 C284 280 318 280 342 262 C374 236 386 160 374 60 Z", GS, GS_S, "M210 50 H390 V140 C330 124 270 126 218 146 Z M384 130 C366 200 360 236 316 262 C290 270 270 266 252 254 L280 296 H400 Z", 10)
    if mood == "touche":
        s += both(crossed(262, 176)) + shape("M282 238 C284 224 322 224 324 238 C326 262 314 270 303 270 C292 270 280 262 282 238 Z", "#6b0f16", w=8)
    else:
        s += both(shape("M232 172 C232 144 288 142 292 170 C294 196 280 208 262 208 C244 208 232 196 232 172 Z", WHITE, WHITE_S, "M226 140 H296 V166 C274 158 250 158 226 170 Z", 7) + line("M236 160 L220 150 M242 150 L230 138", 6))
        s += dot(278, 178, 9) + dot(354, 178, 9)  # regard très à droite
        if mood == "neutre":
            s += line("M272 246 C290 262 322 260 338 242", 8) + line("M334 238 L344 240", 6)
        else:
            s += both(shape("M224 140 C246 136 276 146 296 164 L290 178 C270 164 248 158 228 160 Z", BROW, w=6)) + shape("M264 240 C284 230 324 230 342 240 L336 262 C314 256 292 256 270 262 Z", WHITE, w=8) + line("M288 234 V258 M304 232 V256 M320 234 V258", 5)
    s += shape("M296 160 C300 186 296 200 306 206 C324 216 352 214 362 206 C368 200 362 192 350 190 C332 184 322 176 318 160", GS, GS_S, "M300 200 C324 212 350 206 368 196 V224 H300 Z", 9)  # long nez pointu
    s += shape("M192 172 C176 110 188 46 244 28 C290 8 356 16 388 52 C418 86 420 130 408 172 C400 140 388 118 370 104 C338 112 296 104 268 84 C256 112 218 128 192 172 Z", BLOND, BLOND_S,
               "M180 150 C214 112 244 100 262 72 C300 96 350 98 376 84 C400 100 410 120 420 150 V180 H396 L370 104 L268 86 L192 180 Z", 11)
    s += flat("M230 56 C252 38 290 32 318 38 C292 42 262 50 240 68 Z", "#fff0ae")
    return group("rotate(3 300 280) translate(0 4)", s) + {"neutre": "", "touche": stars(), "furieux": steam()}[mood]


for m in ("neutre", "touche", "furieux"):
    layer(f"guetteuse_{m}", guetteuse(m))
layer("guetteuse_accessoire", shape("M372 296 C430 320 470 296 492 244 L444 222 C430 256 410 262 378 262 C356 270 354 288 372 296 Z", COAT, COAT_S, "M360 286 C420 300 460 280 484 232 L500 250 L460 330 H360 Z")
      + shape("M440 210 L498 236 L488 260 L430 232 Z", WHITE, WHITE_S, "M432 226 L492 252 V266 L426 240 Z", 9)
      + shape("M396 164 L460 150 L466 194 L404 202 Z", "#b0702a", "#7a4712", "M400 186 L468 176 V206 H400 Z") + shape("M456 142 L520 126 L530 206 L464 206 Z", "#e2a73a", "#a8711a", "M460 184 L532 174 V214 H460 Z")
      + shape("M514 116 L540 110 L552 212 L526 214 Z", "#ffd21f", "#c98d10", "M520 184 L554 178 V220 H520 Z")
      + shape("M438 226 C430 204 434 186 450 180 C462 172 486 176 494 188 C508 200 508 226 496 242 Z", GS, GS_S, "M430 218 C460 230 490 220 510 200 V250 H430 Z", 10) + line("M456 182 C454 192 456 200 462 206", 6) + line("M476 180 C474 190 476 198 482 204", 6))

# ---------------------------------------------------------------- Le Sortant
NAVY, NAVY_S, BR, BR_S = "#3667b0", "#22437a", "#8a5528", "#5d3514"
SS, SS_S = "#f7c9a2", "#d69468"
slim = (shape("M250 520 C244 590 238 650 236 702 L280 702 C284 650 290 600 300 552 V520 Z", "#22437a", "#152b52", "M232 520 H262 C256 600 254 650 256 710 H230 Z")
        + shape("M238 696 C212 704 186 716 184 738 C184 748 190 750 200 750 H278 C286 750 284 712 282 696 Z", "#3a2015", "#1d0f08", "M180 736 H290 V756 H180 Z", 10) + flat("M204 720 q12 -9 26 -8 q-8 8 -20 11 Z", "#fff"))
layer("sortant_corps",
      shape("M218 300 C176 340 150 384 146 420 C146 440 190 480 226 502 L244 466 C222 450 206 434 204 420 C212 400 228 384 244 372 Z", NAVY, NAVY_S, "M140 420 C170 440 200 470 230 480 V510 H140 Z")
      + both(slim)
      + shape("M382 300 C424 350 440 420 438 492 L390 496 C388 440 376 400 352 372 Z", NAVY, NAVY_S, "M404 330 C420 400 418 440 414 500 H450 V330 Z")
      + shape("M300 262 C262 262 230 272 214 300 C206 340 232 400 236 440 C234 480 226 520 220 556 C250 574 350 574 380 556 C374 520 366 480 364 440 C368 400 394 340 386 300 C370 272 338 262 300 262 Z", NAVY, NAVY_S,
              "M380 290 C350 380 346 470 356 580 H400 V290 Z M214 530 C260 552 340 552 390 526 V590 H214 Z")
      + shape("M262 262 L300 420 L338 262 Z", WHITE, w=8) + shape("M286 298 H314 L320 318 L310 330 L322 396 L300 424 L278 396 L290 330 L280 318 Z", "#58c0ee", "#2a86b8", "M306 298 H322 V400 L300 426 Z", 8)
      + both(shape("M264 256 L218 284 L246 350 L232 360 L300 478 L294 410 Z", NAVY, NAVY_S, "M230 356 L262 366 L300 450 V480 Z", 9)) + dot(300, 500, 7)
      + shape("M208 470 C222 460 246 466 250 480 C254 498 238 512 222 508 C208 504 200 482 208 470 Z", SS, SS_S, "M204 494 H256 V514 H204 Z", 9))


def sortant(mood: str) -> str:
    s = shape("M270 236 V282 C280 300 320 300 330 282 V236 Z", SS, SS_S, "M264 230 H336 V276 C310 286 290 284 270 270 Z", 9)
    s += both(shape("M228 156 C206 142 198 162 204 184 C210 202 222 208 234 200 Z", SS, SS_S, "M222 150 H240 V206 H218 Z", 9))
    s += shape("M230 96 C222 160 228 214 254 248 C276 274 324 274 346 248 C372 214 378 160 370 96 Z", SS, SS_S, "M376 100 C360 190 356 226 312 256 C290 262 272 256 258 246 L284 290 H396 Z M224 90 H376 V122 C330 108 270 110 226 128 Z", 10)
    if mood == "touche":
        s += both(shape("M238 168 C238 138 290 138 292 166 C292 196 280 206 264 206 C248 206 238 194 238 168 Z", WHITE, w=7) + dot(266, 172, 5) + line("M240 122 C252 110 270 108 284 114", 9))
        s += shape("M284 238 C286 224 318 224 320 238 C322 262 312 266 302 266 C292 266 282 262 284 238 Z", "#6b0f16", w=8)
    elif mood == "furieux":
        s += both(shape("M242 166 C242 146 288 144 292 166 C292 186 282 194 266 194 C252 194 242 184 242 166 Z", WHITE, WHITE_S, "M236 140 H296 V166 H236 Z", 7) + dot(272, 174, 6) + shape("M234 132 C254 130 278 142 296 158 L290 172 C274 158 254 150 236 152 Z", BR_S, w=6))
        s += shape("M262 230 C282 222 322 222 340 230 L334 256 C312 250 290 250 268 256 Z", WHITE, w=8) + line("M286 226 V252 M302 224 V250 M318 226 V252", 5)
    else:
        s += both(shape("M242 170 C242 150 288 148 292 168 C292 188 282 196 266 196 C252 196 242 188 242 170 Z", WHITE, w=7) + shape("M238 168 C240 146 290 142 296 166 C276 160 256 162 238 168 Z", SS_S, w=7))  # paupières mi-closes
        s += dot(272, 178, 8) + dot(332, 178, 8) + line("M236 142 C252 132 274 132 288 140", 10) + line("M312 130 C330 116 352 118 366 130", 10)
        s += line("M268 240 C294 254 326 246 346 224", 9) + line("M340 218 L354 226", 7) + flat("M296 246 C312 246 328 240 340 230 L334 244 C322 250 308 252 296 246 Z", "#fff")
    s += shape("M294 158 C292 180 280 196 284 210 C290 220 316 222 324 212 C332 200 316 180 314 158", SS, SS_S, "M280 206 C300 214 318 208 330 196 V228 H280 Z", 9)
    s += shape("M226 138 C206 86 224 40 276 38 C300 8 380 8 398 52 C402 66 392 76 380 78 C388 96 384 120 374 136 C368 112 360 98 348 90 C318 104 280 98 262 88 C244 100 234 114 226 138 Z", BR, BR_S,
               "M216 110 C240 70 270 76 290 74 C330 78 360 66 400 50 V84 L376 140 L348 92 L262 90 L226 142 Z", 10) + flat("M290 40 C312 26 346 26 362 36 C338 36 314 42 298 52 Z", "#c98a4e")
    return group("rotate(-2 300 280) translate(0 2)", s) + {"neutre": "", "touche": stars(), "furieux": steam()}[mood]


for m in ("neutre", "touche", "furieux"):
    layer(f"sortant_{m}", sortant(m))
layer("sortant_accessoire", line("M386 556 V536 C386 520 394 514 408 514 H430 C444 514 452 520 452 536 V556", 24) + line("M386 556 V536 C386 520 394 514 408 514 H430 C444 514 452 520 452 536 V556", 8, "#7c3f18")
      + shape("M324 552 H510 C522 552 526 558 526 570 V676 C526 690 520 694 510 694 H324 C314 694 308 690 308 676 V570 C308 558 314 552 324 552 Z", "#c97434", "#8f4a19", "M304 652 H530 V700 H304 Z")
      + shape("M344 552 H370 V694 H344 Z", "#7c3f18", w=8) + shape("M464 552 H490 V694 H464 Z", "#7c3f18", w=8) + shape("M400 590 H434 V620 H400 Z", "#ffd21f", w=7)
      + shape("M392 494 L436 490 C446 508 444 530 430 536 C414 542 398 536 392 520 Z", SS, SS_S, "M388 520 H450 V546 H388 Z", 9) + shape("M386 474 L440 470 L442 494 L388 498 Z", WHITE, WHITE_S, "M386 488 H444 V500 H386 Z", 8))

# ---------------------------------------------------------------- Objets, taches, effets
CREAM, CREAM_S = "#f6e7c1", "#cfae74"
wheat = lambda x, y, k: group(f"translate({x} {y}) scale({k})", line("M0 60 V-50 M0 -20 L-22 -42 M0 -20 L22 -42 M0 12 L-24 -10 M0 12 L24 -10 M0 42 L-24 20 M0 42 L24 20", 11, "#b0702a"))
save("tomate", 160, 160, shape("M80 40 C104 18 150 34 150 86 C150 130 118 150 80 150 C42 150 10 130 10 86 C10 34 56 18 80 40 Z", "#ea3323", "#a81613", "M6 96 C50 136 120 128 146 60 L170 160 H6 Z")
     + shape("M80 46 C64 44 46 50 36 60 C38 44 48 34 62 32 C52 24 50 18 46 12 C62 12 72 18 78 28 L82 8 L94 12 C90 20 88 26 90 30 C100 22 112 20 122 24 C114 28 108 34 106 38 C118 42 124 52 124 64 C112 52 96 46 80 46 Z", "#5cb531", "#2f7a1b", "M80 36 H130 V70 H80 Z", 7) + flat("M28 84 C28 68 36 60 46 58 C40 68 38 78 38 90 Z", "#ffb09c"))
save("farine", 160, 160, shape("M28 40 C36 60 18 100 16 134 C16 146 24 150 34 150 H126 C136 150 144 146 144 134 C142 100 124 60 132 40 Z", CREAM, CREAM_S, "M108 36 C104 80 116 110 108 156 H150 V36 Z M10 132 H150 V160 H10 Z")
     + shape("M26 42 C16 30 24 12 40 18 C46 4 68 4 76 14 C88 2 110 4 116 18 C134 10 144 30 134 42 C100 52 60 52 26 42 Z", WHITE, WHITE_S, "M20 34 C60 44 100 44 142 32 V60 H20 Z", 9) + wheat(74, 98, 0.62))
save("assiette", 160, 160, shape("M80 10 A70 70 0 1 1 79.9 10 Z", WHITE, WHITE_S, "M20 116 C70 140 130 110 146 40 L170 160 H10 Z") + shape("M80 38 A42 42 0 1 1 79.9 38 Z", "#e9f1fb", "#b8c6de", "M44 58 C70 40 100 44 116 58 L110 30 H50 Z", 6)
     + "".join(group(f"rotate({a} 80 80)", flat("M80 18 L87 25 L80 32 L73 25 Z", "#2f78d0")) for a in range(0, 360, 45)))
blot = "M108 34 C120 8 146 16 142 46 C168 24 194 42 174 70 C208 68 214 98 182 108 C212 126 196 154 168 144 C176 176 146 190 130 164 C124 204 92 204 92 166 C70 190 42 172 58 146 C24 156 10 126 42 112 C10 96 24 62 56 74 C40 42 74 24 94 50 Z"
drops = lambda c: "".join(shape(f"M{x} {y-r} A{r} {r} 0 1 1 {x-.1} {y-r} Z", c, w=7) for x, y, r in ((198, 40, 10), (22, 186, 11), (200, 190, 8)))
save("tache_tomate", 220, 220, shape(blot, "#ea3323", "#a81613", "M20 130 C80 160 160 150 200 100 V210 H20 Z", 9) + drops("#ea3323") + "".join(f'<ellipse cx="{x}" cy="{y}" rx="6" ry="9" fill="#ffd21f"/>' for x, y in ((88, 92), (128, 82), (112, 126), (148, 114))))
save("tache_farine", 220, 220, shape(blot, "#fffdf6", "#d8cdb4", "M20 130 C80 160 160 150 200 100 V210 H20 Z", 9) + drops("#fffdf6"))
save("tache_assiette", 220, 220, "".join(shape(d, WHITE, WHITE_S, s, 8) for d, s in (("M104 98 L52 70 L74 32 L108 26 Z", "M92 20 H112 V104 Z"), ("M120 96 L126 24 L172 48 L184 78 Z", "M160 40 L190 80 L120 100 Z"), ("M128 114 L196 104 L190 146 L160 168 Z", "M196 130 L160 172 L140 130 Z"),
     ("M108 122 L126 192 L84 194 L58 168 Z", "M126 196 L108 122 L112 200 Z"), ("M94 110 L36 152 L22 118 L36 88 Z", "M20 128 L94 112 L36 156 Z"))) )
save("nuage", 260, 260, shape("M62 96 C54 44 110 24 136 54 C170 22 224 48 210 94 C250 106 250 164 208 170 C208 220 146 236 124 204 C88 238 36 212 48 168 C8 154 18 100 62 96 Z", "#fffdf6", "#d8cdb4", "M10 160 C90 190 180 180 250 110 V250 H10 Z", 10))
save("bombe_farine", 260, 300, shape("M54 100 C30 150 22 220 40 262 C60 296 200 296 220 262 C238 220 230 150 206 100 Z", CREAM, CREAM_S, "M176 90 C190 160 196 220 170 300 H250 V90 Z M20 254 H240 V304 H20 Z")
     + shape("M50 96 C30 60 56 34 84 48 C94 16 140 14 152 40 C176 20 214 36 206 66 C220 76 216 92 208 98 C160 114 100 114 50 96 Z", WHITE, WHITE_S, "M40 76 C100 96 170 94 222 70 V120 H40 Z") + shape("M52 92 C100 110 160 110 208 92 L206 118 C160 134 100 134 54 118 Z", "#e0251f", "#a01217", "M160 90 H214 V130 H150 Z", 9) + wheat(126, 204, 1.0))
save("tarte", 160, 160, shape("M18 92 L34 134 C60 146 100 146 126 134 L142 92 Z", "#d9943c", "#9c5f1c", "M100 90 L92 146 H150 V90 Z M20 122 C60 136 100 136 140 120 V150 H20 Z", 9)
     + "".join(line(f"M{x} 104 L{x + (80 - x) * 0.12:.0f} 132", 6) for x in (44, 68, 92, 116))
     + shape("M12 88 C6 70 22 58 36 62 C36 40 58 32 72 40 C80 24 104 28 108 42 C126 38 140 50 136 64 C152 66 154 84 146 92 C140 102 128 100 122 94 C114 104 100 104 94 96 C86 106 70 106 64 96 C56 104 42 104 36 94 C28 102 16 98 12 88 Z", WHITE, WHITE_S, "M10 84 C50 100 110 100 152 78 V110 H10 Z", 9)
     + shape("M80 10 A15 15 0 1 1 79.9 10 Z", "#e0251f", "#a01217", "M66 28 H96 V42 H66 Z", 7) + line("M80 12 C82 4 90 0 98 2", 6))
save("poisson", 200, 180, shape("M146 62 L190 24 C184 48 184 78 190 106 Z", "#4f86b8", "#2f5a86", "M150 66 L190 84 V110 Z", 9)
     + shape("M10 68 C26 30 70 14 104 26 C130 34 146 50 156 64 C146 84 124 100 98 106 C62 112 26 100 10 68 Z", "#7fb3dc", "#4a7faf", "M10 74 C50 92 110 88 156 60 V116 H10 Z", 10)
     + shape("M74 24 C82 6 106 4 122 12 L116 32 Z", "#4f86b8", w=8) + line("M62 34 C74 54 74 80 60 98", 7) + line("M88 48 C94 54 94 62 88 68 M108 52 C114 58 114 66 108 72 M90 78 C96 82 96 88 92 92", 6)
     + dot(38, 56, 13) + dot(38, 56, 9, "#fff") + dot(40, 58, 5) + line("M12 74 C22 76 30 82 34 88", 7), "0 -25 200 180")
save("eponge", 160, 160, shape("M18 60 C24 50 40 48 50 50 C74 42 104 42 122 48 C140 46 150 58 146 74 C150 92 150 108 144 122 C132 134 112 130 96 134 C72 138 48 136 30 132 C14 126 12 112 16 98 C12 84 12 72 18 60 Z", "#ffd84a", "#d99a16", "M10 104 C60 120 110 118 152 96 V140 H10 Z M130 40 C126 70 130 110 124 140 H156 V40 Z")
     + "".join(f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r * .75}" fill="#b87a0c"/>' for x, y, r in ((44, 74, 9), (76, 66, 6), (104, 78, 10), (58, 102, 7), (88, 106, 9), (120, 104, 6), (32, 96, 5)))
     + "".join(shape(f"M{x} {y - r} A{r} {r} 0 1 1 {x - .1} {y - r} Z", "#eaf7ff", "#a9d3ee", f"M{x - r} {y + r * .3} H{x + r} V{y + r} H{x - r} Z", 7) for x, y, r in ((40, 40, 18), (68, 26, 14), (112, 34, 17), (138, 46, 11))))
save("tache_tarte", 220, 220, shape(blot, WHITE, WHITE_S, "M20 130 C80 160 160 150 200 100 V210 H20 Z", 9) + drops(WHITE) + shape("M112 70 A17 17 0 1 1 111.9 70 Z", "#e0251f", "#a01217", "M94 92 H130 V106 H94 Z", 7)
     + shape("M60 112 L86 104 L90 128 L70 134 Z", "#d9943c", w=7) + shape("M134 122 L158 116 L160 138 L142 142 Z", "#d9943c", w=7))
save("tache_poisson", 220, 220, shape(blot, "#8fd0f2", "#4a9bcb", "M20 130 C80 160 160 150 200 100 V210 H20 Z", 9) + drops("#8fd0f2") + line("M92 84 C104 94 104 108 92 118 M126 92 C138 102 138 116 126 126", 7))
save("tache_eponge", 220, 220, "".join(shape(f"M{x} {y - r} A{r} {r} 0 1 1 {x - .1} {y - r} Z", "#eaf7ff", "#a9d3ee", f"M{x - r} {y + r * .35} H{x + r} V{y + r} H{x - r} Z", 8) for x, y, r in ((70, 90, 40), (140, 76, 46), (100, 140, 50), (168, 136, 30), (46, 146, 24), (110, 40, 20))))
# Pigeon tourné vers la droite, un réveil au bout des pattes. L'aile est à part pour battre.
clock = (shape("M94 178 A15 15 0 1 1 93.9 178 Z", "#ffd21f", w=8) + shape("M146 178 A15 15 0 1 1 145.9 178 Z", "#ffd21f", w=8)
         + shape("M120 176 A42 42 0 1 1 119.9 176 Z", "#e0251f", "#a01217", "M76 230 H164 V262 H76 Z", 9) + shape("M120 190 A28 28 0 1 1 119.9 190 Z", "#fff", w=6) + line("M120 218 V200 M120 218 L132 224", 6))
save("pigeon", 300, 270, line("M112 150 L108 182 M136 150 L134 182", 9, "#e8743b") + clock
     + shape("M58 104 L10 84 L18 108 L4 122 L52 134 Z", "#6d7890", "#4a536a", "M4 116 L56 122 V140 H4 Z", 9)
     + shape("M48 116 C58 84 100 74 140 80 C168 84 176 70 180 54 C186 24 232 18 246 46 C254 66 244 80 232 94 C222 136 190 164 140 164 C96 164 60 150 48 116 Z", "#93a0ba", "#667290", "M44 126 C100 156 180 150 236 86 V170 H44 Z", 10)
     + shape("M182 74 C200 88 222 90 240 80 L234 96 C214 104 194 100 178 88 Z", "#4fb58c", "#2d8a66", "M178 90 H240 V104 H178 Z", 7)
     + shape("M246 46 L286 58 L248 70 Z", "#f5b32e", "#c98d10", "M248 60 L286 58 L248 72 Z", 8) + dot(222, 48, 15) + dot(222, 48, 11, "#fff") + dot(227, 50, 5))
save("pigeon_aile", 160, 150, shape("M16 128 C10 70 40 18 96 10 C92 24 100 30 116 28 C108 44 118 50 132 52 C120 66 126 76 140 80 C118 118 66 140 16 128 Z", "#7a87a4", "#525d78", "M10 124 C60 118 110 96 130 60 L150 140 H10 Z", 10) + line("M54 104 C74 96 90 84 100 68", 6))

# Public vu de dos, au bord de la scène : de simples silhouettes, chacune avec son accessoire.
rng = random.Random(11)
crowd = ["", ""]
for i, x in enumerate(range(20, 2000, 118)):
    y, c, d = rng.randint(58, 92), *(("#46314f", "#2e1f36"), ("#3c3a5c", "#27263f"), ("#54313f", "#38202a"))[i % 3]
    who = shape(f"M{x - 78} 240 C{x - 76} {y + 84} {x - 50} {y + 58} {x - 20} {y + 48} H{x + 20} C{x + 50} {y + 58} {x + 76} {y + 84} {x + 78} 240 Z", c, d, f"M{x + 26} {y + 40} H{x + 90} V250 H{x + 34} Z", 9)
    if i % 6 == 5:
        who += shape(f"M{x - 42} {y} L{x - 58} {y - 44} L{x - 28} {y - 32} L{x - 18} {y - 62} L{x} {y - 38} L{x + 18} {y - 62} L{x + 28} {y - 32} L{x + 58} {y - 44} L{x + 42} {y} Z", c, w=8)
    who += shape(f"M{x} {y - 44} C{x + 40} {y - 44} {x + 46} {y - 8} {x + 40} {y + 24} C{x + 34} {y + 66} {x - 34} {y + 66} {x - 40} {y + 24} C{x - 46} {y - 8} {x - 40} {y - 44} {x} {y - 44} Z", c, d, f"M{x + 14} {y - 50} H{x + 60} V{y + 70} H{x + 8} Z", 9)
    match i % 6:
        case 1: who += shape(f"M{x - 52} {y - 22} C{x - 50} {y - 58} {x + 40} {y - 64} {x + 54} {y - 24} C{x + 30} {y - 12} {x - 30} {y - 12} {x - 52} {y - 22} Z", "#a3202c", "#6d0f1b", f"M{x + 10} {y - 70} H{x + 60} V{y} H{x + 20} Z", 8)
        case 2: who += shape(f"M{x} {y - 52} A20 20 0 1 1 {x - .1} {y - 52} Z", c, d, f"M{x + 4} {y - 60} H{x + 30} V{y - 10} H{x + 4} Z", 8)
        case 4: who += line(f"M{x + 62} {y + 110} L{x + 58} {y + 20}", 34) + line(f"M{x + 62} {y + 110} L{x + 58} {y + 20}", 18, c) + shape(f"M{x + 26} {y - 34} H{x + 94} V{y + 12} H{x + 26} Z", "#20242e", w=8) + flat(f"M{x + 34} {y - 26} H{x + 86} V{y + 4} H{x + 34} Z", "#8fd0f2")
    crowd[i % 2] += who
save("foule_1", 2000, 240, crowd[0])
save("foule_2", 2000, 240, crowd[1])

CROSS = "M20 20 L60 60 M140 20 L100 60 M20 140 L60 100 M140 140 L100 100"
save("hitmarker", 160, 160, line(CROSS, 28) + line(CROSS, 13, "#ffd21f"))

# ---------------------------------------------------------------- Roue de fête foraine et décor
rng = random.Random(3)
wood, wood_s, grain = "#b57f27", "#8a5b12", "#704809"
planks = f'<rect width="1000" height="1000" fill="{wood}"/>'
for i in range(7):
    x = 10 + i * 142
    planks += f'<rect x="{x + 104}" width="38" height="1000" fill="{wood_s}"/>'
    for _ in range(5):
        a, y, h = x + rng.randint(18, 90), rng.randint(20, 800), rng.randint(90, 230)
        planks += line(f"M{a} {y} C{a+14} {y+h/3:.0f} {a-12} {y+2*h/3:.0f} {a+4} {y+h}", 6, grain)
    planks += line(f"M{x} -10 C{x+9} 350 {x-9} 650 {x+4} 1010", 12)
nails = "".join(f'<circle cx="{x}" cy="{y}" r="15" fill="#aab3c6" stroke="{K}" stroke-width="8"/>' for x, y in ((190, 260), (810, 260), (190, 740), (810, 740), (500, 70), (500, 930)))
save("roue", 1000, 1000, f'<clipPath id="roue"><circle cx="500" cy="500" r="484"/></clipPath><g clip-path="url(#roue)">{planks}</g><circle cx="500" cy="500" r="470" fill="none" stroke="{wood_s}" stroke-width="22"/><circle cx="500" cy="500" r="484" fill="none" stroke="{K}" stroke-width="20"/><circle cx="500" cy="500" r="456" fill="none" stroke="{K}" stroke-width="8"/>{nails}')

curtain = ""
for i, x in enumerate((0, 130, 260, 390)):  # rideau gauche, qui dépasse de peu sur l'écran
    curtain += shape(f"M{x} -20 H{x+170} C{x+150} 600 {x+190 - i*6} 1100 {x+150 - i*4} 1560 C{x+110} 1590 {x+40} 1590 {x} 1560 Z", "#a3202c", "#6d0f1b", f"M{x+100} -20 H{x+200} V1600 H{x+90} C{x+130} 1000 {x+80} 500 {x+100} -20 Z", 12)
floor = "".join(line(f"M{1000 + (x - 1000) * 0.6:.0f} 1540 L{1000 + (x - 1000) * 1.7:.0f} 2800", 8, "#3a1721") for x in range(-300, 2400, 180))
save("decor", 2000, 2800, '<rect width="2000" height="2800" fill="#1c1826"/>' + flat("M820 0 H1180 L1560 1540 H440 Z", "#2a2438") + flat("M900 0 H1100 L1370 1540 H630 Z", "#39314a")
     + f'<rect y="1540" width="2000" height="1260" fill="#5c2634"/>' + floor + flat("M0 1540 H2000 V1580 H0 Z", "#3f1823") + line("M0 1540 H2000", 14)
     + curtain + group("translate(2000 0) scale(-1 1)", curtain)
     + '<ellipse cx="1000" cy="1640" rx="430" ry="46" fill="#34121c"/>' + shape("M-20 1800 H2020 V1852 H-20 Z", "#e0251f", "#a01217", "M-20 1830 H2020 V1860 H-20 Z", 12))
print("Images écrites dans", OUT)
