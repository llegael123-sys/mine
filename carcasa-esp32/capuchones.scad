// =====================================================================
//  CAPUCHONES — 4 direcciones (arcos), OK y Volver
//  Imprimir con la PESTAÑA APOYADA EN LA CAMA (como salen en este archivo).
//  La pestaña queda debajo de la tapa y evita que se caigan.
// =====================================================================
include <comun.scad>

// Origen de cada capuchón: centro de la cruceta (direcciones) o centro del botón; z = 0 en la cara
// de abajo de la pestaña.

// ---------- Dirección (arco que apunta a +X) ----------
module cap_dir() {
    H1  = cap_pestana_h + tapa_esp + cap_sobresale_dir;      // altura en el borde exterior
    ang = atan(cap_hundido_dir / (dir_r_ext - dir_r_int));   // inclinación tipo "plato"
    rm  = (dir_r_int + dir_r_ext) / 2 + 0.4;
    zt  = H1 - cap_hundido_dir + (rm - dir_r_int) * tan(ang);
    difference() {
        union() {
            linear_extrude(cap_pestana_h) forma_dir(cap_pestana);
            intersection() {
                linear_extrude(H1 + 1) forma_dir(0);
                translate([dir_r_int, 0, H1 - cap_hundido_dir]) rotate([0, -ang, 0])
                    translate([-60, -60, -100]) cube([120, 120, 100]);
            }
        }
        // flecha grabada
        translate([rm, 0, zt - 0.5]) linear_extrude(5) polygon([[2.0, 0], [-1.5, 2.4], [-1.5, -2.4]]);
    }
}

// ---------- Botón redondo (OK o Volver) ----------
module cap_redondo(d, sobresale, plato = true) {
    H = cap_pestana_h + tapa_esp + sobresale;
    difference() {
        union() {
            cylinder(d = d + 2*cap_pestana, h = cap_pestana_h);
            cylinder(d = d, h = H - 0.5);
            translate([0, 0, H - 0.5 - ep]) cylinder(d1 = d, d2 = d - 1, h = 0.5 + ep);
        }
        if (plato) translate([0, 0, H + 20 - 0.4]) sphere(r = 20, $fn = 96);
    }
}
module cap_ok() { cap_redondo(ok_d, cap_sobresale_ok, true); }

module simbolo_volver() {
    // flecha de "volver" (U hacia la izquierda)
    translate([0.6, 0]) intersection() {
        difference() { circle(1.7); circle(1.0); }
        translate([0, -2]) square([2, 4]);
    }
    translate([-0.6, 1.0]) square([1.2 + ep, 0.7]);
    translate([-0.4, -1.7]) square([1.0 + ep, 0.7]);
    polygon([[-0.4, -0.5], [-0.4, -2.9], [-2.1, -1.7]]);
}
module cap_volver() {
    H = cap_pestana_h + tapa_esp + cap_sobresale_vol;
    difference() {
        cap_redondo(volver_d, cap_sobresale_vol, false);
        translate([0, 0, H - 0.5]) linear_extrude(1) simbolo_volver();
    }
}

// ---------- Capuchones en su lugar (para el ensamble) ----------
module capuchones_en_posicion(dz = 0) {
    z0 = z_tapa_int - cap_pestana_h + dz;
    color("orange") for (a = dir_angulos) translate([dpad[0], dpad[1], z0]) rotate(a) cap_dir();
    color("white") translate([dpad[0], dpad[1], z0]) cap_ok();
    color("gray") translate([volver[0], volver[1], z0]) cap_volver();
}

// ---------- Placa de impresión ----------
module capuchones_placa() {
    for (i = [0:3]) translate([i * 12, 0, 0]) translate([-(dir_r_int + dir_r_ext)/2, 0, 0]) cap_dir();
    translate([6, -15, 0]) cap_ok();
    translate([24, -15, 0]) cap_volver();
}

if (is_undef(EN_ENSAMBLE)) capuchones_placa();
