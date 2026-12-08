// =====================================================================
//  PLANOS 2D acotados (se generan como PNG con generar.sh)
//  PLANO = "seccion_long"    corte longitudinal por la ranura de la microSD (visto desde atrás)
//          "seccion_pantalla" corte transversal por la pantalla (visto desde la derecha)
//          "seccion_cruceta"  corte transversal por la cruceta (visto desde la derecha)
//          "seccion_columnas" corte por las columnas de la derecha: tuerca, separadores y tornillo
//          "planta_tapa"      tapa vista desde arriba, con medidas
//          "pared_trasera" | "pared_frontal" | "pared_izquierda" | "pared_derecha"
//                             alzado de cada pared visto desde AFUERA, con los recortes
//  Todas las cotas en mm, medidas desde el origen (esquina trasera-izquierda-inferior).
// =====================================================================
EN_PLANOS = true;
include <ensamble.scad>

PLANO = "seccion_long";
fuente = "Liberation Sans:style=Bold";
tx = 2.4;               // tamaño de letra
c_txt = "#1d1d1d";
c_cota = "#b0301c";

// ---------- utilidades de dibujo ----------
function r1(v) = round(v * 10) / 10;            // redondeo a 0,1 mm
module linea(a, b, w = 0.25) { hull() { translate(a) circle(d = w, $fn = 8); translate(b) circle(d = w, $fn = 8); } }
module texto(p, t, s = tx, ha = "left", va = "center") {
    translate(p) text(t, size = s, font = fuente, halign = ha, valign = va);
}
module capa2d(z, c) { color(c) translate([0, 0, z]) linear_extrude(0.2) children(); }
module flecha(a, b) {  // línea de cota con puntas
    d = b - a; L = norm(d); u = d / L; n = [-u[1], u[0]];
    linea(a, b);
    for (e = [[a, u], [b, -u]]) polygon([e[0], e[0] + 1.6*e[1] + 0.6*n, e[0] + 1.6*e[1] - 0.6*n]);
}
module cota_h(x0, x1, y, t) { flecha([x0, y], [x1, y]); texto([(x0 + x1)/2, y + 1.2], t, tx, "center", "bottom"); }
module cota_v(y0, y1, x, t) { flecha([x, y0], [x, y1]); translate([x - 1.2, (y0 + y1)/2]) rotate(90) text(t, size = tx, font = fuente, halign = "center", valign = "bottom"); }

// Columna de rótulos de altura (Z) con líneas guía, evitando que se encimen
function escalonar(zs, i = 0, prev = -1e9) =
    i >= len(zs) ? [] : let(y = max(zs[i], prev + tx * 1.25)) concat([y], escalonar(zs, i + 1, y));
module rotulos_z(lista, x0, x1) {
    zs = [for (e = lista) e[0]];
    ys = escalonar(zs);
    for (i = [0:len(lista)-1]) {
        linea([x0, zs[i]], [x1, zs[i]], 0.15);
        linea([x1, zs[i]], [x1 + 3, ys[i]], 0.15);
        texto([x1 + 4, ys[i]], str("Z ", r1(lista[i][0]), "  ", lista[i][1]), tx * 0.9);
    }
}

// ---------- transformaciones: el plano de corte pasa a ser Z = 0 ----------
module T(eje, pos) {
    if (eje == "y") multmatrix([[1,0,0,0],[0,0,1,0],[0,-1,0,pos],[0,0,0,1]]) children();     // X->der, Z->arriba
    else           multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,-pos],[0,0,0,1]]) children();     // Y->der, Z->arriba
}
module seccion(eje, pos) {
    capa2d(0, col_base) projection(cut = true) T(eje, pos) g_base();
    capa2d(0, "#cfc8b8") projection(cut = true) T(eje, pos) g_tapa();
    k = eje == "y" ? 1 : 0;   // eje del modelo que corta el plano
    for (p = piezas()) if (p[4] != "cap" && p[1][k] < pos && p[2][k] > pos)
        capa2d(0.4, p[3]) projection(cut = true) T(eje, pos) dibujar(p);
    if (len([for (p = piezas()) if (p[4] == "cap" && p[1][k] < pos && p[2][k] > pos) 1]) > 0)
        capa2d(0.4, "orange") projection(cut = true) T(eje, pos) capuchones_en_posicion();
    if (len([for (c = col_xy) if (abs(c[k] - pos) < 3) 1]) > 0)
        capa2d(0.6, "LightSlateGray") projection(cut = true) T(eje, pos) cierre();
}

module titulo(t, sub) {
    color(c_txt) translate([0, 0, 1]) linear_extrude(0.2) {
        texto([0, alto + 14], t, tx * 1.6, "left", "bottom");
        texto([0, alto + 9], sub, tx * 0.95, "left", "bottom");
    }
}

// ---------- SECCIONES ----------
if (PLANO == "seccion_long") {
    pos = sd_cy;
    seccion("y", pos);
    titulo(str("SECCION LONGITUDINAL  (plano Y = ", pos, ", visto desde atras)"),
           "izquierda = pared con USB-C del ESP32   |   derecha = ranura de la microSD");
    color(c_cota) translate([0, 0, 1]) linear_extrude(0.2) {
        rotulos_z([for (a = [[0, "base"], [z_piso, "piso"], [z_sd_tarjeta, "ranura microSD"], [z_pp_inf, "placa perf. abajo"], [z_pp_sup, "placa perf. arriba"],
                            [z_pb_inf, "placa botones abajo"], [z_pp_sup + esp_alto, "tope ESP32"], [z_oled_inf, "OLED abajo"], [z_union, "union base/tapa"],
                            [z_tapa_int, "tapa (cara interior)"], [alto, "tope"]]) a], largo + 1, largo + 4);
        cota_h(0, largo, -6, str(largo));
        // aire ESP32 -> OLED
        cota_v(z_pp_sup + esp_alto, z_oled_inf, oled_centro[0] + oled_mod[0]/2 - 3, str(r1(z_oled_inf - z_pp_sup - esp_alto)));
    }
    color(c_txt) translate([0, 0, 1]) linear_extrude(0.2) {
        texto([esp_x0 + 20, z_pp_sup + 4], "ESP32", tx, "center");
        texto([gps_x0 + gps_x/2, z_pp_sup + 2.5], "GPS", tx*0.9, "center");
        texto([rc_x0 + 30, z_piso + 1.7], "RC522", tx*0.9, "center");
        texto([pb_x0 + pb_x/2, z_pb + pb_z + 1.6], "powerbank", tx*0.8, "center");
        texto([sd_x0 + sd_x/2 - 6, z_sd + sd_pcb + sd_comp + 1.6], "microSD", tx*0.8, "center");
        texto([oled_centro[0] - 6, z_oled_sup - 2.8], "OLED", tx*0.8, "center");
        texto([dpad[0], z_pb_inf - 3.2], "placa de botones", tx*0.9, "center");
    }
}
if (PLANO == "seccion_pantalla" || PLANO == "seccion_cruceta") {
    pos = PLANO == "seccion_pantalla" ? oled_centro[0] : dpad[0];
    seccion("x", pos);
    titulo(str("SECCION TRANSVERSAL  (plano X = ", pos, ", visto desde la derecha)"),
           "izquierda = pared TRASERA (hacia vos)   |   derecha = pared FRONTAL (infrarrojo)");
    color(c_cota) translate([0, 0, 1]) linear_extrude(0.2) {
        rotulos_z(PLANO == "seccion_pantalla"
            ? [[0, "base"], [z_piso, "piso"], [z_piso + rc_z, "tope RC522"], [z_pp_inf, "placa perf. abajo"],
               [z_pp_sup, "placa perf. arriba"], [z_pp_sup + esp_alto, "tope ESP32"], [z_oled_inf, "OLED abajo"],
               [z_union, "union"], [z_tapa_int, "tapa interior"], [alto, "tope"]]
            : [[0, "base"], [z_piso, "piso"], [z_piso + bat_z, "tope bateria"], [z_pp_inf, "placa perf. abajo"],
               [z_pp_sup, "placa perf. arriba"], [z_pb_inf, "placa botones abajo"], [z_pb_sup, "placa botones arriba"],
               [z_union, "union"], [z_tapa_int - cap_pestana_h, "pestana capuchon"], [z_tapa_int, "tapa interior"],
               [alto, "tope"], [alto + cap_sobresale, "tope capuchones"]],
            ancho + 1, ancho + 4);
        cota_h(0, ancho, -6, str(ancho));
    }
}

if (PLANO == "seccion_columnas") {
    pos = col_xy[1][0];
    seccion("x", pos);
    titulo(str("CIERRE  (corte X = ", pos, ")"),
           str("tuerca M3 + separadores ", pila, " = ", pila_alto, " mm + tornillo M3 x ", tornillo_largo));
    color(c_cota) translate([0, 0, 1]) linear_extrude(0.2) {
        zs = [for (i = [0:len(pila)]) z_pie + suma([for (k = [0:1:i-1]) pila[k]])];
        rotulos_z(concat([[0, "base"], [z_tuerca, "tuerca (abajo)"], [z_tuerca + tuerca_alto, "tuerca (arriba)"], [z_pie, "tope del pie"]],
                         [for (i = [1:len(pila)]) [zs[i], str("fin separador ", pila[i-1], " mm")]],
                         [[alto - cabeza_alto, "apoyo cabeza tornillo"], [alto, "tope"]]), ancho + 1, ancho + 4);
        cota_h(0, ancho, -6, str(ancho));
        cota_v(z_pie, z_union, col_xy[1][1] + sep_diag/2 + 3, str("pila ", pila_alto));
    }
}

// ---------- PLANTA DE LA TAPA ----------
if (PLANO == "planta_tapa") {
    // corte justo por encima del bolsillo del OLED (muestra los agujeros con su medida nominal)
    capa2d(0, "#d9d2c3") projection(cut = true) translate([0, 0, -(z_tapa_int + oled_bolsillo + 0.3)]) g_tapa();
    color(c_txt) translate([0, 0, 1]) linear_extrude(0.2) {
        texto([0, ancho + 16], "TAPA - vista desde arriba (cotas en mm desde la esquina trasera-izquierda)", tx * 1.4, "left", "bottom");
        texto([0, ancho + 11], str("Pantalla ", pantalla, "\"  |  arriba de la imagen = pared FRONTAL (infrarrojo)"), tx, "left", "bottom");
    }
    color(c_cota) translate([0, 0, 1]) linear_extrude(0.2) {
        cota_h(0, largo, -7, str(largo));
        cota_v(0, ancho, -13, str(ancho));
        // ventana OLED
        vc = oled_centro + oled_vis_d; vs = oled_vis + [2*holgura, 2*holgura];
        cota_h(vc[0] - vs[0]/2, vc[0] + vs[0]/2, vc[1] + vs[1]/2 + 4, str("ventana ", r1(vs[0]), " x ", r1(vs[1])));
        linea([vc[0], vc[1]], [vc[0], -2], 0.15);
        texto([vc[0] + 1, -3], str("X ", r1(vc[0])), tx * 0.9, "left", "top");
        linea([vc[0] - vs[0]/2 - 1, vc[1]], [-2, vc[1]], 0.15);
        texto([-2.5, vc[1] + 1], str("Y ", r1(vc[1])), tx * 0.9, "right", "bottom");
        // cruceta
        linea(dpad, [dpad[0], -2], 0.15);
        texto([dpad[0] + 1, -3], str("cruceta: OK en X ", r1(dpad[0]), "  Y ", r1(dpad[1])), tx * 0.9, "left", "top");
        texto([largo + 3, 46], str("5 botones a ", dpad_paso, " mm del OK"), tx * 0.85, "left", "center");
        texto([largo + 3, 42.8], str("(arriba, abajo, izq., der.)"), tx * 0.85, "left", "center");
        texto([largo + 3, 38], str("agujeros Ø ", cap_agujero), tx * 0.85, "left", "center");
        texto([largo + 3, 34.8], str("capuchones Ø ", cap_d, ", asoman ", cap_sobresale), tx * 0.85, "left", "center");
        // volver
        linea(volver, [largo + 2, 14], 0.15);
        texto([largo + 3, 14], str("Volver X ", r1(volver[0]), " Y ", r1(volver[1])), tx * 0.85, "left", "center");
        texto([largo + 3, 10.8], str("agujero Ø ", cap_agujero), tx * 0.85, "left", "center");
        // LED
        linea(led_pos, [led_pos[0], ancho + 3], 0.15);
        texto([led_pos[0] - 1, ancho + 4], str("LED 3 mm  X ", r1(led_pos[0]), "  Y ", r1(led_pos[1]), "  agujero Ø ", led_agujero), tx * 0.9, "left", "bottom");
        // antena (por dentro, contorno punteado)
        for (i = [0:2:ant_x - 1]) {
            linea([ant_x0 + i, ant_y0], [ant_x0 + min(i + 1, ant_x), ant_y0], 0.2);
            linea([ant_x0 + i, ant_y0 + ant_y], [ant_x0 + min(i + 1, ant_x), ant_y0 + ant_y], 0.2);
        }
        for (i = [0:2:ant_y - 1]) {
            linea([ant_x0, ant_y0 + i], [ant_x0, ant_y0 + min(i + 1, ant_y)], 0.2);
            linea([ant_x0 + ant_x, ant_y0 + i], [ant_x0 + ant_x, ant_y0 + min(i + 1, ant_y)], 0.2);
        }
        texto([ant_x0 + ant_x/2, ant_y0 + ant_y/2 + 1.6], "antena GPS", tx * 0.85, "center");
        texto([ant_x0 + ant_x/2, ant_y0 + ant_y/2 - 1.6], "(por dentro)", tx * 0.75, "center");
        texto([ant_x0 + ant_x/2, ant_y0 - 2.5], str("X ", ant_x0, "-", ant_x0 + ant_x, "  Y ", ant_y0, "-", ant_y0 + ant_y), tx * 0.75, "center");
        // tornillos
        texto([largo + 3, ancho - col_dy], str("tornillos en X ", col_dx, " / ", largo - col_dx, ",  Y ", col_dy, " / ", ancho - col_dy), tx * 0.85, "left", "center");
        texto([largo + 3, ancho - col_dy - 3.2], str("paso Ø ", paso_d, "  rebaje cabeza Ø ", cabeza_d, " x ", cabeza_alto), tx * 0.85, "left", "center");
    }
}

// ---------- ALZADOS DE LAS PAREDES (vistos desde afuera) ----------
// Cada recorte: [pared, centro horizontal en coordenadas del modelo, centro Z, ancho, alto, nombre]
h2 = 2 * holgura;
recortes = concat(
    [["izquierda", esp_cy, z_usbc, usbc_ficha_ancho + h2, usbc_ficha_alto + h2, "USB-C (ESP32)"],
     ["trasera", pb_cx, z_pb_con, pb_ficha_ancho + h2, pb_ficha_alto + h2, "carga (powerbank)"],
     ["trasera", pb_cx + pb_led_dx, z_pb + pb_led_dz, pb_led_d, pb_led_d, "LED del powerbank"],
     ["derecha", sw_cy, z_sw, sw_palanca_y + sw_carrera + h2, sw_palanca_z + h2, "interruptor"],
     ["derecha", sd_cy, z_sd_tarjeta, sd_ranura[0], sd_ranura[1], "ranura microSD"],
     ["frontal", irled_cx, z_ir, irled_d + h2, irled_d + h2, "LED IR (redondo)"],
     ["frontal", irrx_cx, z_ir, irrx_ancho + h2, irrx_alto + h2, "receptor IR"],
     ["frontal", buz_pos[0], z_pp_sup + buz_h*0.55, 4*2.6 + 1.2, 6, "sonido buzzer (5 ranuras)"]],
    gpio_on ? [["trasera", gpio_cx, z_gpio, gpio_largo + h2, gpio_cuerpo + h2, str("GPIO ", gpio_pines, " pines")]] : [],
    lanyard_on ? [["trasera", lanyard_x[0], lanyard_z, lanyard_d, lanyard_d, "correa"],
                  ["trasera", lanyard_x[1], lanyard_z, lanyard_d, lanyard_d, "correa"]] : []);

module alzado(pared) {
    // matriz: el plano de la pared (a 1 mm de la cara exterior) pasa a Z = 0, visto desde afuera
    M = pared == "trasera"   ? [[1,0,0,0],[0,0,1,0],[0,-1,0,1],[0,0,0,1]] :
        pared == "frontal"   ? [[-1,0,0,largo],[0,0,1,0],[0,1,0,-(ancho-1)],[0,0,0,1]] :
        pared == "izquierda" ? [[0,-1,0,ancho],[0,0,1,0],[-1,0,0,1],[0,0,0,1]] :
                               [[0,1,0,0],[0,0,1,0],[1,0,0,-(largo-1)],[0,0,0,1]];
    L = (pared == "trasera" || pared == "frontal") ? largo : ancho;
    espejo = (pared == "frontal" || pared == "izquierda");
    capa2d(0, col_base) projection(cut = true) multmatrix(M) g_base();
    capa2d(0, "#cfc8b8") projection(cut = true) multmatrix(M) g_tapa();
    nombres = ["trasera", "TRASERA (Y = 0, hacia vos)", "frontal", str("FRONTAL (Y = ", ancho, ", infrarrojo)"),
               "izquierda", "IZQUIERDA (X = 0, lado pantalla)", "derecha", str("DERECHA (X = ", largo, ", lado cruceta)")];
    color(c_txt) translate([0, 0, 1]) linear_extrude(0.2) {
        texto([0, alto + 14], str("PARED ", nombres[search([pared], nombres)[0] + 1], " - vista desde afuera"), tx * 1.4, "left", "bottom");
        texto([0, alto + 9.5], str("medidas horizontales desde ", pared == "trasera" || pared == "frontal" ? "la pared IZQUIERDA (X)" : "la pared TRASERA (Y)",
                                   "; alturas desde la base (Z)"), tx * 0.9, "left", "bottom");
    }
    sel = [for (r = recortes) if (r[0] == pared) r];
    color(c_cota) translate([0, 0, 1]) linear_extrude(0.2) {
        cota_h(0, L, -6, str(L));
        // rótulos en columna a la derecha, con línea guía al centro de cada recorte
        if (len(sel) > 0) for (i = [0:len(sel)-1]) {
            r = sel[i]; x = espejo ? L - r[1] : r[1];   // coordenada del modelo -> del dibujo
            ty = alto - 1 - i * 6.0;
            translate([x, r[2]]) circle(d = 1.2, $fn = 12);
            linea([x, r[2]], [L + 4, ty], 0.15);
            texto([L + 5, ty + 1.2], r[5], tx * 0.85, "left", "center");
            texto([L + 5, ty - 1.6], str(r1(r[3]), " x ", r1(r[4]), "   centro ",
                  (pared == "trasera" || pared == "frontal") ? "X " : "Y ", r1(r[1]), "  Z ", r1(r[2])), tx * 0.75, "left", "center");
        }
    }
}
if (PLANO == "pared_trasera")   alzado("trasera");
if (PLANO == "pared_frontal")   alzado("frontal");
if (PLANO == "pared_izquierda") alzado("izquierda");
if (PLANO == "pared_derecha")   alzado("derecha");
