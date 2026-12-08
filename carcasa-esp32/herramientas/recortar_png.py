#!/usr/bin/env python3
"""Recorta un PNG al dibujo (todo lo que no es color de fondo) dejando un margen.
Avisa si el dibujo toca el borde (señal de que la cámara lo cortó).
Si no está Pillow instalado no hace nada: la imagen queda con más margen."""
import sys
try:
    from PIL import Image, ImageChops
except ImportError:
    sys.exit(0)
MARGEN = 40
for f in sys.argv[1:]:
    im = Image.open(f).convert("RGB")
    fondo = Image.new("RGB", im.size, im.getpixel((0, 0)))
    caja = ImageChops.difference(im, fondo).convert("L").point(lambda v: 255 if v > 24 else 0).getbbox()
    if not caja:
        continue
    if caja[0] == 0 or caja[1] == 0 or caja[2] == im.width or caja[3] == im.height:
        print(f"  *** aviso: {f} toca el borde de la imagen (agrandá la distancia de cámara)")
    x0, y0 = max(0, caja[0] - MARGEN), max(0, caja[1] - MARGEN)
    x1, y1 = min(im.width, caja[2] + MARGEN), min(im.height, caja[3] + MARGEN)
    im.crop((x0, y0, x1, y1)).save(f)
