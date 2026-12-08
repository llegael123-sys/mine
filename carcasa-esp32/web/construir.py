#!/usr/bin/env python3
"""Arma la carpeta web/sitio/ para ver el proyecto en el celular:
modelos 3D (un JSON por pantalla con cada pieza como malla cuantizada), imágenes y la página.
Requiere haber corrido antes ./generar.sh y PANTALLA=1.3 ./generar.sh.
La guía de la página sale de PLANOS.md (entre las marcas <!--NAV--> y <!--GUIA--> de index.html)."""
import base64, concurrent.futures as cf, html, json, os, re, shutil, struct, subprocess, tempfile, unicodedata

WEB = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(WEB)
SITIO = os.path.join(WEB, "sitio")
VARIANTES = {"242": ("2.42", "stl", "png"), "13": ("1.3", "stl/variante_13", "png/variante_13")}

# nombre en ensamble.scad -> (archivo, botón del visor, color, capa del explotado)
PIEZAS = {
    "RC522": ("rc522", "Lector RFID", "#3d63dd", "abajo"),
    "Bateria": ("bateria", "Batería", "#b9bec7", "abajo"),
    "Powerbank": ("powerbank", "Powerbank", "#8f6fd8", "abajo"),
    "MicroSD": ("microsd", "microSD", "#1f8a8a", "abajo"),
    "Tarjeta microSD": ("tarjeta_sd", "microSD", "#3b3f8f", "abajo"),
    "Interruptor": ("interruptor", "Interruptor", "#5d6168", "abajo"),
    "Palanca interr.": ("palanca", "Interruptor", "#1d1f24", "abajo"),
    "Vibrador": ("vibrador", "Vibrador", "#c8ccd2", "abajo"),
    "Placa perforada": ("placa", "Placa perforada", "#c98a4b", "medio"),
    "ESP32": ("esp32", "ESP32", "#2e8b3e", "medio"),
    "GPS": ("gps", "GPS", "#6b8e23", "medio"),
    "Buzzer": ("buzzer", "Buzzer", "#2a2c31", "medio"),
    "LED IR": ("led_ir", "Infrarrojo", "#b8649e", "medio"),
    "Receptor IR": ("receptor_ir", "Infrarrojo", "#3b4a4f", "medio"),
    "GPIO hembra": ("gpio", "Puerto GPIO", "#1d1f24", "medio"),
    "OLED": ("oled", "Pantalla", "#4f82b8", "piezas_tapa"),
    "OLED vidrio": ("oled_vidrio", "Pantalla", "#0b0d12", "piezas_tapa"),
    "Antena GPS": ("antena_gps", "GPS", "#d4a017", "piezas_tapa"),
    "Placa botones": ("placa_botones", "Placa de botones", "#d7b98a", "piezas_tapa"),
    "LED 3mm": ("led", "LED", "#e0302a", "piezas_tapa"),
}
CAP_COLORES = ["#f5f5f2", "#ff7a1a", "#ff7a1a", "#ff7a1a", "#ff7a1a", "#6b6e75"]
EXTRAS = [  # (definiciones extra, archivo, botón, color, capa)
    *[({"MODO": '"cap"', "PIEZA": i}, f"cap_{i}", "Capuchones", CAP_COLORES[i], "cap") for i in range(6)],
    ({"MODO": '"tornillos"'}, "tornillos", "Cierre M3", "#7d8894", "tornillos"),
    ({"MODO": '"separadores"'}, "separadores", "Cierre M3", "#f2f0ea", "pila"),
    ({"MODO": '"tuercas"'}, "tuercas", "Cierre M3", "#b8bcc2", "tuercas"),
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
    for defs, archivo, boton, color, capa in EXTRAS:
        trabajos.append(({"pantalla": pd, **defs}, archivo, boton, color, capa))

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
                    ignore=shutil.ignore_patterns("*.log", "variante_13"))
    shutil.rmtree(tmp)
    print(f"  variante {pantalla}: {len(partes)} piezas, {os.path.getsize(ruta)/1e6:.2f} MB")


# ---------- Guía: se arma desde PLANOS.md (así la página y el Markdown dicen siempre lo mismo) ----------
SALTEAR = ("Archivos", "Imágenes generadas")   # en la página ya están el pie y las galerías


def _inline(t):
    t = html.escape(t, quote=False)
    t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
    t = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", t)
    t = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2">\1</a>', t)
    return t


def _slug(t):
    t = unicodedata.normalize("NFKD", t).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", t).strip("-")


def _tabla(filas):
    celdas = [[c.strip() for c in f.strip().strip("|").split("|")] for f in filas]
    cab, cuerpo = celdas[0], [c for c in celdas[2:]]
    h = '<div class="tabla"><table class="stack"><thead><tr>' + "".join(f"<th>{_inline(c)}</th>" for c in cab) + "</tr></thead><tbody>"
    for c in cuerpo:
        h += "<tr>" + "".join(f"<td>{_inline(x)}</td>" for x in c) + "</tr>"
    return h + "</tbody></table></div>"


def _lista(items):
    """items: [(sangría, ordenada, texto)] -> HTML con listas anidadas."""
    def bloque(i, nivel):
        ordenada = items[i][1]
        out = ['<ol class="pasos">' if ordenada else "<ul>"]
        while i < len(items) and items[i][0] >= nivel:
            if items[i][0] > nivel:
                sub, i = bloque(i, items[i][0])
                out[-1] = out[-1][: -len("</div></li>")] + sub + "</div></li>"
                continue
            out.append(f"<li><div>{_inline(items[i][2])}</div></li>")
            i += 1
        out.append("</ol>" if ordenada else "</ul>")
        return "".join(out), i
    return bloque(0, items[0][0])[0]


def _bloques(lineas):
    h, par, tabla, lista, i = [], [], [], [], 0
    def vaciar():
        nonlocal par, tabla, lista
        if par: h.append("<p>" + _inline(" ".join(par)) + "</p>"); par = []
        if tabla: h.append(_tabla(tabla)); tabla = []
        if lista: h.append(_lista(lista)); lista = []
    while i < len(lineas):
        l = lineas[i]; i += 1
        if l.startswith("```"):
            vaciar(); cod = []
            while i < len(lineas) and not lineas[i].startswith("```"):
                cod.append(lineas[i]); i += 1
            i += 1
            h.append("<pre><code>" + html.escape("\n".join(cod)) + "</code></pre>")
        elif not l.strip() or l.strip() == "---":
            vaciar()
        elif l.startswith("### "):
            vaciar(); h.append(f"<h3>{_inline(l[4:])}</h3>")
        elif l.lstrip().startswith("|"):
            if par or lista: vaciar()
            tabla.append(l)
        elif re.match(r"!\[([^\]]*)\]\(([^)]+)\)\s*$", l):
            vaciar(); m = re.match(r"!\[([^\]]*)\]\(([^)]+)\)", l)
            h.append(f'<p><img class="figura" loading="lazy" decoding="async" src="{m.group(2)}" alt="{html.escape(m.group(1))}"></p>')
        elif re.match(r"\s*(\d+\.|-)\s+", l):
            if par or tabla: vaciar()
            m = re.match(r"(\s*)(\d+\.|-)\s+(.*)", l)
            lista.append((len(m.group(1)), m.group(2) != "-", m.group(3)))
        elif lista and l.startswith("  "):
            sang, ordn, txt = lista[-1]; lista[-1] = (sang, ordn, txt + " " + l.strip())
        else:
            if tabla or lista: vaciar()
            par.append(l.strip())
    vaciar()
    return "\n".join(h)


def guia_html():
    texto = open(os.path.join(RAIZ, "PLANOS.md"), encoding="utf-8").read()
    secciones = re.split(r"^## ", texto, flags=re.M)[1:]
    nav, cuerpo = [], []
    for sec in secciones:
        titulo, _, resto = sec.partition("\n")
        titulo = re.sub(r"^\d+\.\s*", "", titulo.strip())
        if titulo.startswith(SALTEAR):
            continue
        sid = _slug(titulo)
        clase = "band primero" if titulo.startswith("Qué imprimir primero") else "band"
        nav.append(f'<a href="#{sid}">{_inline(titulo)}</a>')
        cuerpo.append(f'<section class="{clase}" id="{sid}"><div class="in">\n  <h2>{_inline(titulo)}</h2>\n{_bloques(resto.splitlines())}\n</div></section>')
    return "".join(nav), "\n\n".join(cuerpo)


if __name__ == "__main__":
    shutil.rmtree(SITIO, ignore_errors=True)
    os.makedirs(SITIO)
    for k in VARIANTES:
        variante(k)
    nav, cuerpo = guia_html()
    pagina = open(os.path.join(WEB, "index.html"), encoding="utf-8").read()
    pagina = pagina.replace("<!--NAV-->", nav).replace("<!--GUIA-->", cuerpo)
    with open(os.path.join(SITIO, "index.html"), "w", encoding="utf-8") as f:
        f.write(pagina)
    print("Listo:", SITIO)
