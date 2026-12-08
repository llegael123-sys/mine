// =====================================================================
//  BASE — pieza inferior (piso fino para RFID, paredes, columnas, soportes)
//  Imprimir APOYADA SOBRE EL PISO (tal cual sale), sin soportes.
// =====================================================================
include <comun.scad>

module base() {
    h = holgura;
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
                    columnas();
                    pestanas_placa();
                    separadores();
                    corral_bateria();
                    topes_rc522();
                    cuna_interruptor();
                    if (lanyard_on) bloque_lanyard();
                }
            }
        }
        // Agujeros de las columnas (inserto térmico o autorroscante)
        for (p = col_xy) translate([p[0], p[1], 0]) {
            if (tornillo_tipo == "inserto") {
                translate([0, 0, z_union - inserto_prof]) cylinder(d = inserto_d, h = inserto_prof + 1);
                // pequeño chaflán de entrada para centrar el inserto
                translate([0, 0, z_union - 0.6]) cylinder(d1 = inserto_d, d2 = inserto_d + 1.2, h = 0.61);
                // continuación más fina para la punta del tornillo
                translate([0, 0, z_union - inserto_prof - 3]) cylinder(d = autorrosca_d, h = 3.1);
            } else {
                translate([0, 0, z_union - autorrosca_prof]) cylinder(d = autorrosca_d, h = autorrosca_prof + 1);
                translate([0, 0, z_union - 0.6]) cylinder(d1 = autorrosca_d, d2 = autorrosca_d + 1.2, h = 0.61);
            }
        }
        // Recortes de las paredes (USB-C, micro-USB, GPIO, interruptor, IR)
        recortes_paredes(0);
        // Túnel del lanyard
        if (lanyard_on) tunel_lanyard();
        // Grabado de la zona RFID en la cara inferior
        if (grabados_on) grabado_rfid();
    }
}

// ---------- Columnas para los tornillos ----------
module columnas() {
    for (p = col_xy) translate([p[0], p[1], z_piso - ep]) cylinder(d = col_d, h = z_union - z_piso + ep);
}

// ---------- Pestañas con chaflán 45° que sostienen la placa perforada ----------
module pestana_perfil() {
    // perfil en el plano (Y desde la pared, Z desde la cara inferior de la placa)
    polygon([[-ep, -pestana_prof - 0.5], [pestana_prof, -0.5], [pestana_prof, 0], [-ep, 0]]);
}
module pestanas_placa() {
    for (x = pestana_x) {
        // pared trasera (Y = pared)
        translate([x - pestana_ancho/2, int_y0, z_pp_inf]) rotate([90, 0, 90])
            linear_extrude(pestana_ancho) pestana_perfil();
        // pared frontal (Y = ancho - pared)
        translate([x + pestana_ancho/2, int_y1, z_pp_inf]) rotate([90, 0, -90])
            linear_extrude(pestana_ancho) pestana_perfil();
        // nervios guía que centran la placa en Y (más bajos que la placa)
        translate([x - pestana_ancho/2, int_y0 - ep, z_pp_inf - ep])
            cube([pestana_ancho, pp_y0 - h_guia() - int_y0 + ep, guia_alto + ep]);
        translate([x - pestana_ancho/2, pp_y0 + pp_y + h_guia(), z_pp_inf - ep])
            cube([pestana_ancho, int_y1 - (pp_y0 + pp_y + h_guia()) + ep, guia_alto + ep]);
    }
}
function h_guia() = holgura;

// ---------- Separadores desde el piso ----------
module separadores() {
    for (p = sep_pos) translate([p[0], p[1], z_piso - ep]) cylinder(d = sep_d, h = pp_alto + ep);
}

// ---------- Corral de la batería (abierto del lado izquierdo; los separadores hacen de tope) ----------
module corral_bateria() {
    h = holgura; t = bat_corral_esp; a = bat_corral_alto;
    y0 = (ancho - bat_y) / 2;
    x1 = bat_x0 + bat_x;
    translate([0, 0, z_piso - ep]) {
        translate([bat_x0 + 3, y0 - h - t, 0]) cube([bat_x - 3 + h + t, t, a]);          // trasera
        translate([bat_x0 + 3, y0 + bat_y + h, 0]) cube([bat_x - 3 + h + t, t, a]);      // frontal
        translate([x1 + h, y0 - h - t, 0]) cube([t, bat_y + 2*h + 2*t, a]);              // derecha
    }
}

// ---------- Topes que ubican el RC522 ----------
module topes_rc522() {
    h = holgura; t = 1.2; a = 2.0; l = 6;
    y0 = (ancho - rc_y) / 2; cx = rc_x0 + rc_x/2; cy = ancho/2;
    translate([0, 0, z_piso - ep]) {
        translate([rc_x0 - h - t, cy - l/2, 0]) cube([t, l, a]);
        translate([rc_x0 + rc_x + h, cy - l/2, 0]) cube([t, l, a]);
        translate([cx - l/2, y0 - h - t, 0]) cube([l, t, a]);
        translate([cx - l/2, y0 + rc_y + h, 0]) cube([l, t, a]);
    }
}

// ---------- Cuna del interruptor deslizante ----------
module cuna_interruptor() {
    h = holgura; t = 1.2;
    x0 = sw_x0 - h;                // cara interna de la cuna
    y0 = sw_cy - sw_y/2 - h;
    y1 = sw_cy + sw_y/2 + h;
    translate([0, 0, z_piso - ep]) {
        // escalón donde apoya
        translate([x0, y0, 0]) cube([int_x1 - x0 + ep, y1 - y0, sw_pedestal + ep]);
        // paredes laterales
        translate([x0 - t, y0 - t, 0]) cube([int_x1 - x0 + t + ep, t, sw_pedestal + sw_z]);
        translate([x0 - t, y1, 0]) cube([int_x1 - x0 + t + ep, t, sw_pedestal + sw_z]);
        // respaldo (más bajo, para poder sacar el interruptor)
        translate([x0 - t, y0 - t, 0]) cube([t, y1 - y0 + 2*t, sw_pedestal + sw_z * 0.6]);
    }
}

// ---------- Lanyard: bloque macizo + túnel en U ----------
lan_cy = (lanyard_y[0] + lanyard_y[1]) / 2;
module bloque_lanyard() {
    translate([int_x1 - lanyard_bloque[0], lan_cy - lanyard_bloque[1]/2, z_piso - ep])
        cube([lanyard_bloque[0] + ep, lanyard_bloque[1], lanyard_z + lanyard_d/2 + 2 - z_piso + ep]);
}
module tunel_lanyard() {
    xi = largo - pared - lanyard_bloque[0] + 2.2;  // punto más adentro del túnel
    for (y = lanyard_y) {
        translate([xi, y, lanyard_z]) rotate([0, 90, 0]) cylinder(d = lanyard_d, h = largo - xi + 1);
        translate([xi, y, lanyard_z]) sphere(d = lanyard_d);
    }
    translate([xi, lanyard_y[0], lanyard_z]) rotate([-90, 0, 0])
        cylinder(d = lanyard_d, h = lanyard_y[1] - lanyard_y[0]);
    // boca abocinada para que entre fácil el cordón
    for (y = lanyard_y) translate([largo - 0.8, y, lanyard_z]) rotate([0, 90, 0])
        cylinder(d1 = lanyard_d, d2 = lanyard_d + 1.6, h = 0.81);
}

// ---------- Grabado RFID en la cara inferior (marca dónde apoyar las tarjetas) ----------
module grabado_rfid() {
    cx = rc_x0 + rc_x/2; cy = ancho/2;
    g = grabado_ancho;
    translate([0, 0, -ep]) linear_extrude(grabado_prof + ep) {
        // marco de la antena
        translate([cx, cy]) difference() { rrect([rc_x - 8, rc_y - 8], 4); rrect([rc_x - 8 - 2*g, rc_y - 8 - 2*g], 4 - g); }
        // ondas
        translate([cx - 6, cy]) for (r = [4, 7.5, 11]) intersection() {
            difference() { circle(r + g/2); circle(r - g/2); }
            polygon([[0, 0], [20, -14], [20, 14]]);
        }
        translate([cx - 6, cy]) circle(1.2);
    }
}

if (is_undef(EN_ENSAMBLE)) base();
