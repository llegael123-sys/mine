// =====================================================================
//  TAPA — pieza superior (pantalla, cruceta, Volver, LED, sonido, reborde)
//  Imprimir BOCA ABAJO (la cara exterior lisa contra la cama), sin soportes.
// =====================================================================
include <comun.scad>

module tapa() {
    h = holgura;
    difference() {
        union() {
            // Cáscara de la tapa: placa + faldón (más grueso por dentro, para unir el reborde)
            difference() {
                cuerpo(z_union, alto, chaflan_union, chaflan_sup);
                translate([0, 0, z_union - 1])
                    linear_extrude(z_tapa_int - z_union + 1) contorno(pared + h + reborde_esp);
            }
            reborde();
            intersection() {
                translate([0, 0, 0]) linear_extrude(alto) contorno(pared + h);
                union() {
                    // Bocas de las columnas (los tornillos atraviesan la tapa)
                    for (p = col_xy) translate([p[0], p[1], z_union]) cylinder(d = col_d, h = z_tapa_int - z_union + ep);
                    postes_placa_botones();
                    guias_oled();
                    guias_antena();
                    if (led_tubo) tubo_led();
                    if (pisadores_on) pisadores();
                    if (oled_pernos) pernos_oled();
                }
            }
        }
        // ---- Tornillos: paso + alojamiento de cabeza + 2 capas "puente" (imprime sin soportes)
        for (p = col_xy) translate([p[0], p[1], 0]) {
            translate([0, 0, z_union - 1]) cylinder(d = paso_d, h = alto);
            translate([0, 0, alto - cabeza_alto]) cylinder(d = cabeza_d, h = cabeza_alto + 1);
            translate([0, 0, alto - cabeza_alto - capa]) intersection() {
                cylinder(d = cabeza_d, h = capa + ep);
                translate([-paso_d/2, -cabeza_d/2, 0]) cube([paso_d, cabeza_d, capa + ep]);
            }
            translate([-paso_d/2, -paso_d/2, alto - cabeza_alto - 2*capa]) cube([paso_d, paso_d, capa + ep]);
        }
        // ---- Pantalla: ventana con chaflán + bolsillo para el vidrio
        ventana_oled();
        translate([oled_centro[0] + oled_vidrio_d[0], oled_centro[1] + oled_vidrio_d[1], z_tapa_int - ep])
            linear_extrude(oled_bolsillo + ep) rrect(oled_vidrio + 2*oled_bolsillo_juego + [2*h, 2*h], 0.6);
        // ---- Cruz y Volver: agujeros redondos + muesca del nervio anti-giro (no llega arriba)
        for (i = [0:5]) translate([puls_xy[i][0], puls_xy[i][1], 0]) {
            translate([0, 0, z_tapa_int - 1]) cylinder(d = cap_agujero, h = tapa_esp + 2, $fn = 96);
            if (cap_chaveta[0] > 0 && !is_undef(cap_chaveta_ang[i])) rotate(cap_chaveta_ang[i])
                translate([0, -(cap_chaveta[0] + 2*h)/2, z_tapa_int - 1])
                    cube([cap_d/2 + cap_chaveta[1] + h, cap_chaveta[0] + 2*h, 1 + cap_chav_h + h]);
        }
        // ---- LED de 3 mm
        translate([led_pos[0], led_pos[1], z_tapa_int - 1]) cylinder(d = led_agujero, h = alto);
        // ---- Grabados decorativos en la cara de arriba
        if (grabados_on) grabados_tapa();
        // ---- Pilotos de los postes de la placa de botones (M2)
        for (p = pb_postes) translate([dpad[0] + p[0], dpad[1] + p[1], z_pb_sup - 1])
            cylinder(d = pb_poste_agujero, h = 6);
    }
}

// ---------- Reborde que encastra dentro de la base ----------
module reborde() {
    h = holgura;
    difference() {
        translate([0, 0, z_union - reborde_alto]) linear_extrude(reborde_alto + ep)
            difference() { contorno(pared + h); contorno(pared + h + reborde_esp); }
        // muescas para las columnas y para los conectores
        for (p = col_xy) translate([p[0], p[1], 0]) cylinder(d = col_d + 2*h, h = alto);
        recortes_paredes(6);
        // muescas que dejan pasar los separadores/pisadores no hacen falta: quedan adentro
    }
}

// ---------- Postes de la placa de botones ----------
module postes_placa_botones() {
    for (p = pb_postes) translate([dpad[0] + p[0], dpad[1] + p[1], z_pb_sup])
        cylinder(d = pb_poste_d, h = z_tapa_int - z_pb_sup + ep);
}

// ---------- Escuadras que ubican la antena del GPS (se recortan alrededor de los capuchones) ----------
module guias_antena() {
    h = holgura; t = ant_guia[0]; l = 5;
    difference() {
        for (sx = [0, 1], sy = [0, 1]) {
            c = [ant_x0 - h + sx*(ant_x + 2*h), ant_y0 - h + sy*(ant_y + 2*h)];
            dx = sx == 0 ? -1 : 1; dy = sy == 0 ? -1 : 1;
            caja([c[0] - dx*l, c[1], z_tapa_int - ant_guia[1]], [c[0] + dx*t, c[1] + dy*t, z_tapa_int + ep]);
            caja([c[0], c[1] - dy*l, z_tapa_int - ant_guia[1]], [c[0] + dx*t, c[1] + dy*t, z_tapa_int + ep]);
        }
        for (p = puls_xy) translate([p[0], p[1], 0]) cylinder(d = cap_d + 2*cap_pestana + 2*cap_luz, h = alto);
        hueco_oled();   // donde se tocan con las escuadras del OLED queda una sola pared compartida
    }
}
// lugar del módulo OLED y de la antena (con juego): las escuadras de uno no se meten en el otro
module hueco_oled() {
    translate([oled_centro[0] - oled_mod[0]/2 - holgura, oled_centro[1] - oled_mod[1]/2 - holgura, 0])
        cube([oled_mod[0] + 2*holgura, oled_mod[1] + 2*holgura, alto]);
}
module hueco_antena() {
    translate([ant_x0 - holgura, ant_y0 - holgura, 0]) cube([ant_x + 2*holgura, ant_y + 2*holgura, alto]);
}

// ---------- Escuadras que ubican el módulo OLED ----------
module guias_oled() {
    h = holgura; t = 1.2; l = 5;
    m = oled_mod + [2*h, 2*h];
    // las escuadras dejan 0,5 mm de luz con las bocas de los tornillos y con el LED, y no se meten en la antena
    difference() {
        guias_oled_crudas(m, t, l);
        for (p = col_xy) translate([p[0], p[1], 0]) cylinder(d = col_d + 1, h = alto);
        translate([led_pos[0], led_pos[1], 0]) cylinder(d = led_ala_d + 1, h = alto);
        hueco_antena();
    }
}
module guias_oled_crudas(m, t, l) {
    for (sx = [-1, 1], sy = [-1, 1]) {
        c = [oled_centro[0] + sx*m[0]/2, oled_centro[1] + sy*m[1]/2];
        // tramo a lo largo de X (por fuera del borde) y tramo a lo largo de Y
        caja([c[0] - sx*l, c[1], z_tapa_int - oled_guia_alto], [c[0] + sx*t, c[1] + sy*t, z_tapa_int + ep]);
        caja([c[0], c[1] - sy*l, z_tapa_int - oled_guia_alto], [c[0] + sx*t, c[1] + sy*t, z_tapa_int + ep]);
    }
}
// cubo entre dos esquinas cualesquiera
module caja(a, b) {
    translate([min(a[0], b[0]), min(a[1], b[1]), min(a[2], b[2])])
        cube([abs(b[0] - a[0]), abs(b[1] - a[1]), abs(b[2] - a[2])]);
}

// ---------- Pernos opcionales para los agujeros del OLED ----------
module pernos_oled() {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([oled_centro[0] + sx*oled_agujeros[0]/2, oled_centro[1] + sy*oled_agujeros[1]/2, z_oled_inf - 1])
            cylinder(d = oled_agujero_d - 0.3, h = z_tapa_int - z_oled_inf + 1 + ep);
}

// ---------- Tubito porta-LED (la pestañita del LED hace tope abajo) ----------
module tubo_led() {
    translate([led_pos[0], led_pos[1], z_led_inf + led_ala_h]) difference() {
        cylinder(d = led_ala_d + 1.6, h = led_tubo_alto + ep);
        translate([0, 0, -1]) cylinder(d = led_agujero, h = led_tubo_alto + 2);
    }
}

// ---------- Pisadores que aprietan la placa perforada ----------
module pisadores() {
    for (p = pisadores) translate([p[0], p[1], z_pp_sup + 0.1]) {
        cylinder(d = pisador_d, h = z_tapa_int - z_pp_sup);
        translate([0, 0, z_tapa_int - z_pp_sup - 0.1 - 2]) cylinder(d1 = pisador_d, d2 = pisador_d + 2, h = 2 + ep);
    }
}

// ---------- Ventana de la pantalla ----------
module ventana_oled() {
    c = [oled_centro[0] + oled_vis_d[0], oled_centro[1] + oled_vis_d[1]];
    v = oled_vis + [2*holgura, 2*holgura];
    translate([c[0], c[1], 0]) hull() {
        translate([0, 0, z_tapa_int - 1]) linear_extrude(tapa_esp + 1 - ventana_chaflan) rrect(v, 0.5);
        translate([0, 0, alto - ep]) linear_extrude(1) rrect(v + [2*ventana_chaflan, 2*ventana_chaflan], 0.5 + ventana_chaflan);
    }
}

// ---------- Grabados: aro alrededor de la cruz y marco de pantalla ----------
module grabados_tapa() {
    g = grabado_ancho;
    translate([0, 0, alto - grabado_prof]) linear_extrude(grabado_prof + 1) {
        // aro de la cruceta, cortado donde está "Volver"
        rg = dpad_paso + cap_agujero/2 + 1.6;
        av = atan2(volver_rel[1], volver_rel[0]);
        translate(dpad) difference() {
            difference() { circle(rg + g/2, $fn = 96); circle(rg - g/2, $fn = 96); }
            rotate(av) polygon([[0, 0], [40, -14], [40, 14]]);
        }
        // marco de la pantalla
        c = [oled_centro[0] + oled_vis_d[0], oled_centro[1] + oled_vis_d[1]];
        v = oled_vis + [2*holgura + 2*ventana_chaflan + 4, 2*holgura + 2*ventana_chaflan + 4];
        translate(c) difference() { rrect(v + [g, g], 2.5); rrect(v - [g, g], 2.5 - g/2); }
    }
}

if (is_undef(EN_ENSAMBLE)) tapa();
