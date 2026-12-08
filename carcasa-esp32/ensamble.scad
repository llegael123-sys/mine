// =====================================================================
//  ENSAMBLE — carcasa + piezas internas como bloques de colores
//
//  VISTA:  "transparente" (por defecto), "cerrado", "explotado", "corte_x", "corte_y",
//          "internos", "base", "tapa"
//  CHEQUEO (verificación geométrica real, se usa desde verificar.sh):
//          "base_internos", "tapa_internos", "base_tapa", "tapa_capuchones", "base_capuchones"
//          -> si la intersección da vacía, NO hay choque.
//
//  Además, al abrir este archivo la consola muestra el informe de choques entre
//  piezas internas ("CHOQUE" / "AJUSTADO" / "OK").
// =====================================================================
EN_ENSAMBLE = true;
include <base.scad>
include <tapa.scad>
include <capuchones.scad>

VISTA   = "transparente";
CHEQUEO = "";
usar_stl = false;         // true = dibuja base y tapa desde los STL exportados (imágenes más limpias)
dir_stl  = "stl/";
col_base = "#3c4250";     // colores sólo para las imágenes
col_tapa = "#ece8df";
module g_base() { if (usar_stl) import(str(dir_stl, "base.stl")); else base(); }
module g_tapa() { if (usar_stl) import(str(dir_stl, "tapa.stl")); else tapa(); }
corte_pos = 25;           // posición del plano de corte (Y para "corte_y", X para "corte_x")

// ---------- Lista de piezas internas ----------
// [nombre, [x0,y0,z0], [x1,y1,z1], color, capa, forma]
// capa: "abajo" | "medio" | "tapa" | "cable" ;  forma: "caja" | "cil_z" | "cil_y"
function piezas() = concat([
    ["RC522",            [rc_x0, (ancho - rc_y)/2, z_piso], [rc_x0 + rc_x, (ancho + rc_y)/2, z_piso + rc_z], "RoyalBlue", "abajo", "caja"],
    ["Bateria",          [bat_x0, bat_y0, z_piso], [bat_x0 + bat_x, bat_y0 + bat_y, z_piso + bat_z], "Silver", "abajo", "caja"],
    ["Powerbank",        [pb_x0, pb_y0 - pb_con_vuela, z_pb], [pb_x0 + pb_x, pb_y0 + pb_y, z_pb + pb_z], "MediumPurple", "abajo", "caja"],
    ["MicroSD",          [sd_x0, sd_y0, z_sd], [sd_x1, sd_y0 + sd_y, z_sd + sd_pcb + sd_comp], "Teal", "abajo", "caja"],
    ["Interruptor",      [sw_x0, sw_cy - sw_y/2, z_sw0], [int_x1, sw_cy + sw_y/2, z_sw0 + sw_z], "DimGray", "abajo", "caja"],
    ["Palanca interr.",  [int_x1, sw_cy - sw_carrera/2 - sw_palanca_y/2, z_sw - sw_palanca_z/2],
                         [sw_x0 + sw_palanca_largo + sw_x, sw_cy - sw_carrera/2 + sw_palanca_y/2, z_sw + sw_palanca_z/2], "Black", "abajo", "caja"],
    ["Placa perforada",  [pp_x0, pp_y0, z_pp_inf], [pp_x0 + pp_x, pp_y0 + pp_y, z_pp_sup], "Peru", "medio", "placa"],
    ["Soldaduras",       [pp_x0 + 1, pp_y0 + pestana_solape, z_pp_inf - pp_soldaduras],
                         [pp_x0 + pp_x - 1, pp_y0 + pp_y - pestana_solape, z_pp_inf], "Khaki", "medio", "soldaduras"],
    ["ESP32",            [esp_x0 - usbc_vuela, esp_y0, z_pp_sup], [esp_x0 + esp_x, esp_y0 + esp_y, z_pp_sup + esp_alto], "ForestGreen", "medio", "caja"],
    ["GPS",              [gps_x0, gps_y0, z_pp_sup], [gps_x0 + gps_x, gps_y0 + gps_y, z_pp_sup + gps_z], "OliveDrab", "medio", "caja"],
    ["Buzzer",           [buz_pos[0] - buz_d/2, buz_pos[1] - buz_d/2, z_pp_sup], [buz_pos[0] + buz_d/2, buz_pos[1] + buz_d/2, z_pp_sup + buz_h], "Black", "medio", "cil_z"],
    ["LED IR",           [irled_cx - irled_d/2, int_y1 - ir_gap - irled_largo, z_ir - irled_d/2],
                         [irled_cx + irled_d/2, int_y1 - ir_gap, z_ir + irled_d/2], "Plum", "medio", "cil_y"],
    ["Receptor IR",      [irrx_cx - irrx_ancho/2, int_y1 - ir_gap - irrx_prof, z_ir - irrx_alto/2],
                         [irrx_cx + irrx_ancho/2, int_y1 - ir_gap, z_ir + irrx_alto/2], "DarkSlateGray", "medio", "caja"],
    ["OLED",             [oled_centro[0] - oled_mod[0]/2, oled_centro[1] - oled_mod[1]/2, z_oled_inf],
                         [oled_centro[0] + oled_mod[0]/2, oled_centro[1] + oled_mod[1]/2, z_oled_sup - oled_vidrio_h], "SteelBlue", "tapa", "caja"],
    ["OLED vidrio",      [oled_centro[0] + oled_vidrio_d[0] - oled_vidrio[0]/2, oled_centro[1] + oled_vidrio_d[1] - oled_vidrio[1]/2, z_oled_sup - oled_vidrio_h],
                         [oled_centro[0] + oled_vidrio_d[0] + oled_vidrio[0]/2, oled_centro[1] + oled_vidrio_d[1] + oled_vidrio[1]/2, z_oled_sup], "Black", "tapa", "caja"],
    ["Antena GPS",       [ant_x0, ant_y0, z_ant_inf], [ant_x0 + ant_x, ant_y0 + ant_y, z_tapa_int], "Goldenrod", "tapa", "caja"],
    ["Cable antena",     [ant_centro[0] - 4, ant_centro[1] - 4, z_ant_inf - ant_cable_aire], [ant_centro[0] + 4, ant_centro[1] + 4, z_ant_inf], "Gold", "tapa", "caja"],
    ["Placa botones",    [pb_min[0], pb_min[1], z_pb_inf], [pb_max[0], pb_max[1], z_pb_sup], "Tan", "tapa", "placa_botones"],
    ["LED 3mm",          [led_pos[0] - led_ala_d/2, led_pos[1] - led_ala_d/2, z_led_inf], [led_pos[0] + led_ala_d/2, led_pos[1] + led_ala_d/2, alto + led_sobresale], "Red", "tapa", "led"],
    ["Ficha USB-C",      [-12, esp_cy - usbc_ficha_ancho/2, z_usbc - usbc_ficha_alto/2],
                         [int_x0 + esp_gap - 0.45, esp_cy + usbc_ficha_ancho/2, z_usbc + usbc_ficha_alto/2], "Gray", "cable", "ficha_x"],
    ["Ficha carga",      [pb_cx - pb_ficha_ancho/2, -12, z_pb_con - pb_ficha_alto/2],
                         [pb_cx + pb_ficha_ancho/2, int_y0 + pb_gap - 1.0, z_pb_con + pb_ficha_alto/2], "Gray", "cable", "ficha_y"],
    ["Tarjeta microSD",  [sd_x1 - 12, sd_cy - 5.5, z_sd_tarjeta - 0.4], [sd_x1 + 1.0, sd_cy + 5.5, z_sd_tarjeta + 0.4], "DarkSlateBlue", "abajo", "caja"]
  ],
  vibrador ? [["Vibrador", [vib_pos[0] - vib_d/2, vib_pos[1] - vib_d/2, z_piso], [vib_pos[0] + vib_d/2, vib_pos[1] + vib_d/2, z_piso + vib_h], "LightGray", "abajo", "cil_z"]] : [],
  gpio_on ? [["GPIO hembra", [gpio_cx - gpio_largo/2, int_y0 + gpio_gap, z_pp_sup],
                             [gpio_cx + gpio_largo/2, int_y0 + gpio_gap + gpio_prof, z_pp_sup + gpio_cuerpo], "Black", "medio", "caja"]] : [],
  [for (i = [0:5]) let(p = puls_xy[i])
      [str("Pulsador ", puls_nombres[i]), [p[0] - puls_lado/2, p[1] - puls_lado/2, z_pb_sup], [p[0] + puls_lado/2, p[1] + puls_lado/2, z_pb_sup + puls_alto], "DarkGray", "tapa", "caja"]],
  [for (i = [0:5]) let(p = puls_xy[i])
      [str("Patas ", puls_nombres[i]), [p[0] - puls_medio[i][0], p[1] - puls_medio[i][1], z_pb_inf - puls_patas], [p[0] + puls_medio[i][0], p[1] + puls_medio[i][1], z_pb_inf], "Gold", "tapa", "caja"]],
  // capuchones (cajas envolventes; la geometría real se verifica con CGAL)
  [for (i = [0:5]) let(p = puls_xy[i], r = cap_d/2)
      [str("Capuchon ", puls_nombres[i]), [p[0] - r, p[1] - r, z_tapa_int - cap_pestana_h], [p[0] + r, p[1] + r, alto + cap_sobresale], cap_colores[i], "cap", "ninguna"]],
  // pilas de separadores (cuerpo hexagonal como cilindro envolvente)
  [for (k = [0:3]) let(p = col_xy[k])
      [str("Separadores ", k + 1), [p[0] - sep_diag/2, p[1] - sep_diag/2, z_pie], [p[0] + sep_diag/2, p[1] + sep_diag/2, z_union], "WhiteSmoke", "pila", "ninguna"]]
);

// ---------- Dibujo de una pieza ----------
module dibujar(p) {
    a = p[1]; b = p[2]; s = b - a;
    if (p[5] == "caja") translate(a) cube(s);
    else if (p[5] == "cil_z") translate([(a[0] + b[0])/2, (a[1] + b[1])/2, a[2]]) cylinder(d = min(s[0], s[1]), h = s[2]);
    else if (p[5] == "cil_y") translate([(a[0] + b[0])/2, a[1], (a[2] + b[2])/2]) rotate([-90, 0, 0]) cylinder(d = min(s[0], s[2]), h = s[1]);
    else if (p[5] == "led") translate([(a[0] + b[0])/2, (a[1] + b[1])/2, a[2]]) {
        cylinder(d = led_ala_d, h = led_ala_h);
        cylinder(d = led_d, h = s[2] - led_d/2);
        translate([0, 0, s[2] - led_d/2]) sphere(d = led_d);
    }
    else if (p[5] == "ficha_x") hueco_x((a[1] + b[1])/2, (a[2] + b[2])/2, [s[1], s[2]], radio_ficha, a[0], b[0]);
    else if (p[5] == "ficha_y") hueco_y((a[0] + b[0])/2, (a[2] + b[2])/2, [s[0], s[2]], radio_ficha, a[1], b[1]);
    else if (p[5] == "placa") translate(a) cube(s);   // apoya sobre los postes del piso (no tiene agujeros)
    else if (p[5] == "soldaduras") difference() {     // zona de soldaduras, con círculos libres donde apoyan los postes
        translate(a) cube(s);
        for (q = pp_postes) translate([q[0], q[1], a[2] - 1]) cylinder(d = pp_poste_d + 1, h = s[2] + 2);
    }
    else if (p[5] == "placa_botones") difference() {
        translate(a) cube(s);
        // muescas para las pilas de separadores
        for (c = col_xy) translate([c[0], c[1], a[2] - 1]) cylinder(d = sep_diag + 2*holgura + 1, h = s[2] + 2);
    }
}

// desplazamientos del explotado (mm hacia arriba): abajo, medio, piezas de la tapa, tapa, capuchones, tornillos
expl = [0, 18, 40, 62, 82, 102];
function dz_capa(c, k) = k * (c == "abajo" ? expl[0] : c == "medio" ? expl[1] : c == "tapa" ? expl[2] : c == "cap" ? expl[4] : 0);

function contiene(lista, x) = len([for (e = lista) if (e == x) 1]) > 0;
module internos(k = 0, incluir_cables = true, alfa = 1, cortar = false, capas = ["abajo", "medio", "tapa", "cable"]) {
    for (p = piezas()) if (p[4] != "cap" && (incluir_cables || p[4] != "cable") && contiene(capas, p[4]))
        cortado(p[3], cortar) translate([0, 0, dz_capa(p[4], k)]) dibujar(p);
}
// pinta la pieza y, si "cortar", la corta con el plano y pinta la cara cortada del mismo color
module cortado(c, cortar = true) {
    if (cortar) color(c) difference() { children(); color(c) semiespacio(); }
    else color(c) children();
}

// ---------- Cierre: tuercas, pilas de separadores y tornillos M3 x 6 ----------
module separadores(dz = 0) {
    for (c = col_xy) translate([c[0], c[1], dz]) {
        z = [for (i = [0:len(pila)]) z_pie + suma([for (k = [0:1:i-1]) pila[k]])];
        for (i = [0:len(pila)-1]) color(i % 2 == 0 ? "WhiteSmoke" : "Gainsboro") {
            translate([0, 0, z[i]]) rotate(30) cylinder(d = sep_diag, h = pila[i], $fn = 6);
        }
        color("WhiteSmoke") translate([0, 0, z_pie - sep_macho]) cylinder(d = 3.0, h = sep_macho);   // macho del primero
    }
}
module tuercas(dz = 0) {
    for (c = col_xy) translate([c[0], c[1], z_tuerca + dz]) color("Silver") difference() {
        cylinder(d = tuerca_hex * 2/sqrt(3), h = tuerca_alto, $fn = 6);
        translate([0, 0, -1]) cylinder(d = 3.0, h = tuerca_alto + 2);
    }
}
module tornillos(dz = 0) {
    for (c = col_xy) translate([c[0], c[1], dz]) color("LightSlateGray") {
        translate([0, 0, alto - cabeza_alto]) difference() {
            cylinder(d = 5.5, h = cabeza_alto);
            translate([0, 0, cabeza_alto - 2]) cylinder(d = 2.5, h = 3, $fn = 6);
        }
        translate([0, 0, alto - cabeza_alto - tornillo_largo]) cylinder(d = 3, h = tornillo_largo);
    }
}
module cierre(dz_t = 0, dz_s = 0) { tuercas(); separadores(dz_s); tornillos(dz_t); }

// combinaciones de separadores (de 1 a 3) que suman lo mismo que la pila elegida
function combinaciones(v, total) = let(n = len(v)) concat(
    [for (a = [0:n-1]) if (v[a] == total) [v[a]]],
    [for (a = [0:n-1], b = [a:n-1]) if (v[a] + v[b] == total) [v[a], v[b]]],
    [for (a = [0:n-1], b = [a:n-1], c = [b:n-1]) if (v[a] + v[b] + v[c] == total) [v[a], v[b], v[c]]]);

// ---------- Informe de choques entre piezas internas (cajas envolventes) ----------
function sep(a, b) = [for (i = [0:2]) max(a[1][i] - b[2][i], b[1][i] - a[2][i])];
umbral_ajustado = 0.8;
module informe() {
    P = piezas(); n = len(P);
    echo("================= INFORME DE CHOQUES (piezas internas) =================");
    for (i = [0:n-2]) for (j = [i+1:n-1]) {
        s = sep(P[i], P[j]);
        m = max(s);
        eje = s[0] == m ? "X" : s[1] == m ? "Y" : "Z";
        if (P[i][4] == "cap" && P[j][4] == "cap") {}   // se verifican con geometría real
        else if (P[i][0] == "MicroSD" && P[j][0] == "Tarjeta microSD") {}   // la tarjeta va metida en su zócalo
        else if ((P[i][5] == "placa_botones" && P[j][4] == "pila") || (P[j][5] == "placa_botones" && P[i][4] == "pila")) {}  // la placa tiene muescas (CGAL)
        else if (m < -0.01)
            echo(str("CHOQUE   : ", P[i][0], "  <->  ", P[j][0], "   (se pisan ", -m, " mm)"));
        else if (m >= 0.01 && m < umbral_ajustado)
            echo(str("AJUSTADO : ", P[i][0], "  <->  ", P[j][0], "   (", m, " mm en ", eje, ")"));
    }
    echo("------------------ Alturas clave (Z) ------------------");
    echo(str("Piso interior .................. ", z_piso));
    echo(str("Placa perforada (abajo/arriba) . ", z_pp_inf, " / ", z_pp_sup));
    echo(str("ESP32 tope ..................... ", z_pp_sup + esp_alto));
    echo(str("Union base/tapa ................ ", z_union));
    echo(str("Cara inferior de la tapa ....... ", z_tapa_int));
    echo(str("OLED (abajo/arriba) ............ ", z_oled_inf, " / ", z_oled_sup));
    echo(str("Placa de botones (abajo/arriba)  ", z_pb_inf, " / ", z_pb_sup));
    echo(str("Aire ESP32 -> OLED ............. ", z_oled_inf - (z_pp_sup + esp_alto)));
    echo(str("Aire RC522 -> soldaduras ....... ", z_pp_inf - pp_soldaduras - (z_piso + rc_z)));
    echo(str("Aire buzzer -> OLED ............ ", z_oled_inf - (z_pp_sup + buz_h)));
    echo(str("Aire GPS -> cable de la antena . ", z_ant_inf - ant_cable_aire - (z_pp_sup + gps_z)));
    echo(str("Aire bateria/powerbank -> placa  ", z_pp_inf - pp_soldaduras - (z_piso + bat_z), " / ", z_pp_inf - pp_soldaduras - (z_pb + pb_z)));
    echo(str("Aire patas botones -> perforada  ", z_pb_inf - puls_patas - z_pp_sup));
    echo("------------------ Cierre ------------------");
    echo(str("Pila en cada esquina ........... ", pila, " = ", pila_alto, " mm  (del pie en Z ", z_pie, " a la union en Z ", z_union, ")"));
    echo(str("Otras pilas que dan lo mismo ... ", combinaciones(sep_disponibles, pila_alto)));
    echo(str("Rosca macho en el pie .......... ", z_pie - sep_macho >= 0.3 ? "OK, no asoma por abajo" : "*** ASOMA por abajo: subí el pie (pila mas corta) ***",
             "  (punta en Z ", z_pie - sep_macho, ", tuerca de Z ", z_tuerca, " a ", z_tuerca + tuerca_alto, ")"));
    echo(str("Pie -> placa perforada ......... ", z_pie <= z_pp_inf - 0.5 ? "OK" : "*** el pie llega a la placa perforada: usá una pila más alta ***",
             "  (pie hasta Z ", z_pie, ", placa desde Z ", z_pp_inf, "; sirven pilas de ", z_union - (z_pp_inf - 0.5), " a ", z_union - sep_macho - 0.3, " mm)"));
    echo(str("Tornillo M3 x ", tornillo_largo, " ............... entra ", tornillo_largo - (alto - cabeza_alto - z_union), " mm en el separador de arriba"));
    echo(str("Placa de botones: ", pb_tam[0], " x ", pb_tam[1], " mm, esquina min ", pb_min));
    for (i = [0:5]) echo(str("Pestaña capuchon ", puls_nombres[i], " ... sobresale ", luz_brida(i), " mm del agujero en el peor lado"));
    echo(str("Pestañas bajo la placa ......... ", pestana_prof - (pp_y0 - int_y0), " mm de apoyo (de la pared a la placa hay ", pp_y0 - int_y0, " mm)",
             pestana_prof - (pp_y0 - int_y0) >= 2 ? "" : "  *** POCO APOYO ***"));
    // cada pisador tiene que caer entero sobre la placa perforada (si no, no aprieta nada)
    for (q = pisadores) {
        r = pisador_d/2;
        sobre = q[0] - r >= pp_x0 && q[0] + r <= pp_x0 + pp_x && q[1] - r >= pp_y0 && q[1] + r <= pp_y0 + pp_y;
        echo(str("Pisador ", q, " ............ ", sobre ? "OK, apoya sobre la placa" : "*** NO cae sobre la placa perforada ***"));
    }
    echo("========================================================================");
}

module cap_n(i) { translate([puls_xy[i][0], puls_xy[i][1], z_tapa_int - cap_pestana_h]) capuchon(i); }

// ---------- Corte (para revisar por dentro) ----------
// Se quita la mitad del lado de la cámara: corte_y quita Y < corte_pos (se mira desde atrás),
// corte_x quita X > corte_pos (se mira desde la derecha).
module semiespacio() {
    if (VISTA == "corte_y") translate([-50, corte_pos - 200, -50]) cube([300, 200, 200]);
    else translate([corte_pos, -50, -50]) cube([200, 300, 200]);
}

// =====================================================================
if (is_undef(EN_PLANOS)) {
if (CHEQUEO == "base_internos")        intersection() { base(); internos(); }
else if (CHEQUEO == "tapa_internos")   intersection() { tapa(); internos(); }
else if (CHEQUEO == "base_tapa")       intersection() { base(); tapa(); }
else if (CHEQUEO == "tapa_capuchones") intersection() { tapa(); capuchones_en_posicion(); }
else if (CHEQUEO == "base_capuchones") intersection() { base(); capuchones_en_posicion(); }
else if (CHEQUEO == "capuchones") {    // capuchones entre sí
    for (i = [0:5], j = [0:5]) if (i < j) intersection() { cap_n(i); cap_n(j); }
}
else if (CHEQUEO == "tornillos")       intersection() { union() { base(); tapa(); internos(); } cierre(); }
else {
    informe();
    if (VISTA == "cerrado") {
        color(col_base) g_base();
        color(col_tapa) g_tapa();
        internos(0, false);
        capuchones_en_posicion();
        tornillos();
    } else if (VISTA == "transparente") {
        %g_base();
        %g_tapa();
        internos(0, false);
        capuchones_en_posicion();
        cierre();
    } else if (VISTA == "explotado") {
        color(col_base) g_base();
        tuercas(-8);
        separadores(expl[1] / 2);
        internos(1, false);
        translate([0, 0, expl[3]]) color(col_tapa) g_tapa();
        capuchones_en_posicion(expl[4]);
        tornillos(expl[5]);
    } else if (VISTA == "corte_y" || VISTA == "corte_x") {
        cortado(col_base) g_base();
        cortado(col_tapa) g_tapa();
        internos(0, true, 1, true);
        cortado("orange") capuchones_en_posicion();
        cortado("LightSlateGray") cierre();
    } else if (VISTA == "internos") {
        internos(0, true);
        capuchones_en_posicion();
    } else if (VISTA == "sin_tapa") {
        color(col_base) g_base();
        tuercas();
        separadores();
        internos(0, false, capas = ["abajo", "medio"]);
    } else if (VISTA == "distribucion") {
        color(col_base) g_base();
        internos(0, false);
    } else if (VISTA == "base") {
        color(col_base) g_base();
    } else if (VISTA == "tapa") {
        color(col_tapa) g_tapa();
    }
}
}
