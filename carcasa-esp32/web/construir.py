#!/usr/bin/env python3
"""Arma la carpeta web/sitio/ para ver el proyecto en el celular:
modelos 3D (un JSON por pantalla con cada pieza como malla cuantizada), imágenes y la página.
Requiere haber corrido antes ./generar.sh y PANTALLA=2.42 ./generar.sh."""
import base64, concurrent.futures as cf, json, os, re, shutil, struct, subprocess, tempfile

WEB = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(WEB)
SITIO = os.path.join(WEB, "sitio")
VARIANTES = {"13": ("1.3", "stl", "png"), "242": ("2.42", "stl/variante_242", "png/variante_242")}

# nombre en ensamble.scad -> (archivo, botón del visor, color, capa del explotado)
PIEZAS = {
    "RC522": ("rc522", "Lector RFID", "#3d63dd", "abajo"),
    "Bateria": ("bateria", "Batería", "#b9bec7", "abajo"),
    "Interruptor": ("interruptor", "Interruptor", "#5d6168", "abajo"),
    "Palanca interr.": ("palanca", "Interruptor", "#1d1f24", "abajo"),
    "Placa perforada": ("placa", "Placa perforada", "#c98a4b", "medio"),
    "ESP32": ("esp32", "ESP32", "#2e8b3e", "medio"),
    "Cargador": ("cargador", "Cargador", "#8f6fd8", "medio"),
    "Buzzer": ("buzzer", "Buzzer", "#2a2c31", "medio"),
    "LED IR": ("led_ir", "Infrarrojo", "#b8649e", "medio"),
    "Receptor IR": ("receptor_ir", "Infrarrojo", "#3b4a4f", "medio"),
    "GPIO hembra": ("gpio", "Puerto GPIO", "#1d1f24", "medio"),
    "OLED": ("oled", "Pantalla", "#4f82b8", "piezas_tapa"),
    "OLED vidrio": ("oled_vidrio", "Pantalla", "#0b0d12", "piezas_tapa"),
    "Placa botones": ("placa_botones", "Placa de botones", "#d7b98a", "piezas_tapa"),
    "LED RGB": ("led_rgb", "LED RGB", "#f4f1e6", "piezas_tapa"),
}
EXTRAS = [  # (MODO, archivo, botón, color, capa)
    ("cap_dir", "cap_dir", "Capuchones", "#ff7a1a", "cap"),
    ("cap_ok", "cap_ok", "Capuchones", "#f5f5f2", "cap"),
    ("cap_vol", "cap_vol", "Capuchones", "#6b6e75", "cap"),
    ("tornillos", "tornillos", "Tornillos", "#7d8894", "tornillos"),
    ("insertos", "insertos", "Tornillos", "#c9a227", "abajo"),
]
OPENSCAD = ["openscad"]


def leer_stl_ascii(ruta):
    v, tris = [], []
    with open(ruta) as f:
        for linea in f:
            p = linea.split()
            if p and p[0] == "vertex":
                v.append(tuple(map(float, p[1:4])))
                if len(v) == 3:
                    tris.append(v); v = []
    return tris


ESCALA = 50  # 1/50 mm = 0,02 mm de resolución


def malla(tris):
    """Vértices únicos cuantizados (int16) + índices, en base64 (el visor los lee con typed arrays)."""
    vert, idx, pos = {}, [], []
    for t in tris:
        for v in t:
            q = tuple(int(round(c * ESCALA)) for c in v)
            if q not in vert:
                vert[q] = len(vert); pos.extend(q)
            idx.append(vert[q])
    fmt = "H" if len(vert) < 65536 else "I"
    return {"n": len(vert), "ancho": 2 if fmt == "H" else 4,
            "pos": base64.b64encode(struct.pack(f"<{len(pos)}h", *pos)).decode(),
            "idx": base64.b64encode(struct.pack(f"<{len(idx)}{fmt}", *idx)).decode()}


def scad(defs, salida):
    args = OPENSCAD + ["-o", salida]
    for k, val in defs.items():
        args += ["-D", f"{k}={val}"]
    r = subprocess.run(args + [os.path.join(WEB, "exportar.scad")], capture_output=True, text=True)
    return r.stdout + r.stderr


def variante(clave):
    pantalla, dir_stl, dir_png = VARIANTES[clave]
    os.makedirs(os.path.join(SITIO, "modelos"), exist_ok=True)
    tmp = tempfile.mkdtemp()
    pd = f'"{pantalla}"'
    lista = scad({"pantalla": pd, "MODO": '"lista"'}, os.path.join(tmp, "l.csg"))
    indices = {m.group(2): int(m.group(1)) for m in re.finditer(r"PIEZA\|(\d+)\|([^\"]+)", lista)}
    trabajos = []
    for nombre, i in indices.items():
        if nombre in PIEZAS:
            archivo, boton, color, capa = PIEZAS[nombre]
        elif nombre.startswith("Pulsador "):
            archivo, boton, color, capa = ("pulsador_" + nombre.split()[1].lower(), "Pulsadores", "#8d9096", "piezas_tapa")
        else:
            continue  # soldaduras, patas, fichas de cable y cajas de capuchones no se muestran
        trabajos.append(({"pantalla": pd, "MODO": '"pieza"', "PIEZA": i}, archivo, boton, color, capa))
    for modo, archivo, boton, color, capa in EXTRAS:
        trabajos.append(({"pantalla": pd, "MODO": f'"{modo}"'}, archivo, boton, color, capa))

    def hacer(t):
        defs, archivo, boton, color, capa = t
        stl = os.path.join(tmp, archivo + ".stl")
        log = scad(defs, stl)
        if not os.path.exists(stl):
            raise SystemExit(f"falló {archivo}:\n{log}")
        return archivo, boton, color, capa, malla(leer_stl_ascii(stl))

    with cf.ThreadPoolExecutor(8) as ex:
        hechos = list(ex.map(hacer, trabajos))
    partes = []
    for pieza, color, capa in (("base", "#3c4250", "abajo"), ("tapa", "#ece8df", "tapa")):
        tris = leer_stl_ascii(os.path.join(RAIZ, dir_stl, pieza + ".stl"))
        partes.append({"id": pieza, "boton": pieza.capitalize(), "color": color, "capa": capa,
                       "carcasa": True, **malla(tris)})
    for archivo, boton, color, capa, m in hechos:
        partes.append({"id": archivo, "boton": boton, "color": color, "capa": capa, **m})
    ruta = os.path.join(SITIO, "modelos", clave + ".json")
    with open(ruta, "w") as f:
        json.dump({"escala": ESCALA, "pantalla": pantalla, "partes": partes}, f, ensure_ascii=False, separators=(",", ":"))
    # imágenes
    shutil.copytree(os.path.join(RAIZ, dir_png), os.path.join(SITIO, dir_png), dirs_exist_ok=True,
                    ignore=shutil.ignore_patterns("*.log", "variante_242"))
    shutil.rmtree(tmp)
    print(f"  variante {pantalla}: {len(partes)} piezas, {os.path.getsize(ruta)/1e6:.2f} MB")


if __name__ == "__main__":
    shutil.rmtree(SITIO, ignore_errors=True)
    os.makedirs(SITIO)
    for k in VARIANTES:
        variante(k)
    shutil.copy(os.path.join(WEB, "index.html"), SITIO)
    print("Listo:", SITIO)
