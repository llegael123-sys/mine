// =====================================================================
//  BASE — pieza inferior (piso fino para RFID, paredes, pies con tuerca, soportes)
//  Imprimir APOYADA SOBRE EL PISO (tal cual sale), sin soportes.
// =====================================================================
include <comun.scad>

module base() {
    difference() {
        union() {
            // Cáscara: cuerpo exterior menos el interior
            difference() {
                cuerpo(0, z_union, chaflan_inf, chaflan_union);
                translate([0, 0, z_piso]) linear_extrude(alto) contorno(pared);
            }
            intersection() {
                // todo lo interior se recorta con el contorno exterior para no sobresalir
                translate([0, 0, -1]) linear_extrude(alto) contorno(0.5);
                union() {
                    pies();
                    pestanas_placa();
                    postes_placa();
                    corral_bateria();
                    topes_rc522();
                    pedestal_powerbank();
                    postes_sd();
                    cuna_interruptor();
                    if (vibrador) aro_vibrador();
                    if (lanyard_on) bloque_lanyard();
                }
            }
        }
        // Pies: alojamiento hexagonal de la tuerca (desde abajo) + paso del macho del separador
        for (p = col_xy) translate([p[0], p[1], 0]) {
            translate([0, 0, -1]) cylinder(d = (tuerca_hex + 2*tuerca_juego) * 2/sqrt(3), h = z_pie - tuerca_techo + 1, $fn = 6);
            cylinder(d = paso_d, h = z_pie + 1);
        }
        // Pilotos de los postes de la microSD (tornillo M2 autorroscante)
        for (q = sd_agujeros_xy) translate([q[0], q[1], z_piso]) cylinder(d = 1.6, h = sd_poste + 1);
        // Recortes de las paredes (USB-C, carga, LED, GPIO, interruptor, microSD, IR, sonido)
        recortes_paredes(0);
        // Túnel del lanyard
        if (lanyard_on) tunel_lanyard();
        // Grabado de la zona RFID en la cara inferior
        if (grabados_on) grabado_rfid();
    }
}

// ---------- Pies de las pilas de separadores (alojan la tuerca M3) ----------
module pies() {
    for (p = col_xy) translate([p[0], p[1], z_piso - ep]) cylinder(d = pie_d, h = z_pie - z_piso + ep);
}

// ---------- Pestañas con chaflán 45° que sostienen la placa perforada ----------
module pestana_perfil() {
    // perfil en el plano (Y desde la pared, Z desde la cara inferior de la placa)
    polygon([[-ep, -pestana_prof - 0.5], [pestana_prof, -0.5], [pestana_prof, 0], [-ep, 0]]);
}
module pestanas_placa() {
    for (x = pestana_x_tras) {
        translate([x - pestana_ancho/2, int_y0, z_pp_inf]) rotate([90, 0, 90])
            linear_extrude(pestana_ancho) pestana_perfil();
        // nervio guía que centra la placa en Y (más bajo que la placa)
        translate([x - pestana_ancho/2, int_y0 - ep, z_pp_inf - ep])
            cube([pestana_ancho, pp_y0 - holgura - int_y0 + ep, guia_alto + ep]);
    }
    for (x = pestana_x_frente) {
        translate([x + pestana_ancho/2, int_y1, z_pp_inf]) rotate([90, 0, -90])
            linear_extrude(pestana_ancho) pestana_perfil();
        translate([x - pestana_ancho/2, pp_y0 + pp_y + holgura, z_pp_inf - ep])
            cube([pestana_ancho, int_y1 - (pp_y0 + pp_y + holgura) + ep, guia_alto + ep]);
    }
}

// ---------- Postes desde el piso para la placa perforada ----------
module postes_placa() {
    for (p = pp_postes) translate([p[0], p[1], z_piso - ep]) cylinder(d = pp_poste_d, h = pp_alto + ep);
}

// ---------- Corral de la batería (atrás y a la derecha; adelante está la pared, a la izquierda el RC522) ----------
module corral_bateria() {
    h = bat_holgura; t = bat_corral_esp; a = bat_corral_alto;
    x1 = bat_x0 + bat_x;
    translate([0, 0, z_piso - ep]) {
        translate([bat_x0 + 3, bat_y0 - h - t, 0]) cube([x1 - bat_x0 - 3 + h + t, t, a]);   // trasera
        translate([x1 + h, bat_y0 - h - t, 0]) cube([t, int_y1 - bat_y0 + h + t, a]);      // derecha
    }
}

// ---------- Topes que ubican el RC522 (a la derecha lo frena la batería) ----------
module topes_rc522() {
    h = holgura; t = 1.2; a = 2.0; l = 6;
    y0 = (ancho - rc_y) / 2; cx = rc_x0 + rc_x/2; cy = ancho/2;
    translate([0, 0, z_piso - ep]) {
        translate([rc_x0 - h - t, cy - l/2, 0]) cube([t + ep, l, a]);
        translate([cx - l/2, y0 - h - t, 0]) cube([l, t, a]);
        translate([cx - l/2, y0 + rc_y + h, 0]) cube([l, t, a]);
    }
}

// ---------- Pedestal del powerbank ----------
module pedestal_powerbank() {
    translate([pb_x0, pb_y0, z_piso - ep]) cube([pb_x, pb_y, pb_pedestal + ep]);
}

// ---------- Postes de la microSD ----------
module postes_sd() {
    for (q = sd_agujeros_xy) translate([q[0], q[1], z_piso - ep]) cylinder(d = sd_agujero_d + 2.2, h = sd_poste + ep);
}

// ---------- Cuna del interruptor deslizante ----------
module cuna_interruptor() {
    h = holgura; t = 1.2;
    x0 = sw_x0 - h;                // cara interna de la cuna
    y0 = sw_cy - sw_y/2 - h;
    y1 = sw_cy + sw_y/2 + h;
    translate([0, 0, z_piso - ep]) {
        translate([x0, y0, 0]) cube([int_x1 - x0 + ep, y1 - y0, sw_pedestal + ep]);          // escalón
        translate([x0 - t, y0 - t, 0]) cube([int_x1 - x0 + t + ep, t, sw_pedestal + sw_z]);  // laterales
        translate([x0 - t, y1, 0]) cube([int_x1 - x0 + t + ep, t, sw_pedestal + sw_z]);
        translate([x0 - t, y0 - t, 0]) cube([t, y1 - y0 + 2*t, sw_pedestal + sw_z * 0.6]);   // respaldo
    }
}

// ---------- Aro que ubica el motor vibrador ----------
module aro_vibrador() {
    translate([vib_pos[0], vib_pos[1], z_piso - ep]) difference() {
        cylinder(d = vib_d + 2*holgura + 2*vib_aro[0], h = vib_aro[1] + ep);
        translate([0, 0, -1]) cylinder(d = vib_d + 2*holgura, h = vib_aro[1] + 2);
    }
}

// ---------- Lanyard en la pared trasera: bloque macizo + túnel en U ----------
lan_cx = (lanyard_x[0] + lanyard_x[1]) / 2;
module bloque_lanyard() {
    translate([lan_cx - lanyard_bloque[0]/2, int_y0 - ep, z_piso - ep])
        cube([lanyard_bloque[0], lanyard_bloque[1] + ep, lanyard_z + lanyard_d/2 + 2 - z_piso + ep]);
}
module tunel_lanyard() {
    yi = pared + lanyard_bloque[1] - 2.2;  // punto más adentro del túnel
    for (x = lanyard_x) {
        translate([x, -1, lanyard_z]) rotate([-90, 0, 0]) cylinder(d = lanyard_d, h = yi + 1);
        translate([x, yi, lanyard_z]) sphere(d = lanyard_d);
    }
    translate([lanyard_x[0], yi, lanyard_z]) rotate([0, 90, 0])
        cylinder(d = lanyard_d, h = lanyard_x[1] - lanyard_x[0]);
    // boca abocinada para que entre fácil el cordón
    for (x = lanyard_x) translate([x, 0.8, lanyard_z]) rotate([90, 0, 0])
        cylinder(d1 = lanyard_d, d2 = lanyard_d + 1.6, h = 0.81);
}

// ---------- Grabado RFID en la cara inferior (marca dónde apoyar las tarjetas) ----------
module grabado_rfid() {
    cx = rc_x0 + rc_x/2; cy = ancho/2;
    g = grabado_ancho;
    translate([0, 0, -ep]) linear_extrude(grabado_prof + ep) {
        translate([cx, cy]) difference() { rrect([rc_x - 8, rc_y - 8], 4); rrect([rc_x - 8 - 2*g, rc_y - 8 - 2*g], 4 - g); }
        translate([cx - 6, cy]) for (r = [4, 7.5, 11]) intersection() {
            difference() { circle(r + g/2); circle(r - g/2); }
            polygon([[0, 0], [20, -14], [20, 14]]);
        }
        translate([cx - 6, cy]) circle(1.2);
    }
}

if (is_undef(EN_ENSAMBLE)) base();
