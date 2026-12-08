"""Lista los componentes conexos de un STL ASCII con su caja envolvente y volumen.
Se usa para interpretar las intersecciones que genera verificar.sh."""
import sys
from collections import defaultdict

def leer(path):
    tris, cur = [], []
    with open(path) as f:
        for line in f:
            t = line.split()
            if t and t[0] == "vertex":
                cur.append(tuple(round(float(v), 4) for v in t[1:4]))
                if len(cur) == 3:
                    tris.append(tuple(cur)); cur = []
    return tris

def componentes(tris):
    padre = {}
    def raiz(a):
        while padre.setdefault(a, a) != a:
            padre[a] = padre[padre[a]]; a = padre[a]
        return a
    for t in tris:
        for v in t[1:]:
            ra, rb = raiz(t[0]), raiz(v)
            if ra != rb: padre[ra] = rb
    grupos = defaultdict(list)
    for t in tris: grupos[raiz(t[0])].append(t)
    return list(grupos.values())

def volumen(tris):
    s = 0.0
    for a, b, c in tris:
        s += (a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])) / 6
    return abs(s)

UMBRAL = 0.005   # mm3: por debajo es un contacto/apoyo, no un choque

if sys.argv[1] == "--resumen":
    # imprime cuántos componentes con volumen real hay
    print(sum(1 for g in componentes(leer(sys.argv[2])) if volumen(g) > UMBRAL))
    sys.exit(0)

for path in sys.argv[1:]:
    tris = leer(path)
    print(f"== {path}: {len(tris)} triángulos")
    for g in sorted(componentes(tris), key=lambda g: -volumen(g)):
        vs = [v for t in g for v in t]
        lo = [min(v[i] for v in vs) for i in range(3)]
        hi = [max(v[i] for v in vs) for i in range(3)]
        print("  vol %7.2f mm3  X %6.2f..%6.2f  Y %6.2f..%6.2f  Z %6.2f..%6.2f" %
              (volumen(g), lo[0], hi[0], lo[1], hi[1], lo[2], hi[2]))
