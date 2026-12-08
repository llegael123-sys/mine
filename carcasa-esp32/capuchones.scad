// =====================================================================
//  CAPUCHONES — cruz (4 direcciones + OK) y Volver, redondos de 12 mm
//  Imprimir con la PESTAÑA APOYADA EN LA CAMA (como salen en este archivo).
//  La pestaña queda debajo de la tapa y evita que se caigan. Se recorta sola donde
//  tiene un vecino, la pared, la antena o un poste cerca. El nervio del costado entra
//  en una muesca de la tapa y no deja que el capuchón gire (la flecha queda derecha).
// =====================================================================
include <comun.scad>

// ---------- Pestaña recortada (2D, origen = centro del capuchón i) ----------
module semiplano(dir, d) {   // lado del origen del plano perpendicular a "dir" a distancia d
    rotate(atan2(dir[1], dir[0])) translate([-200, -200]) square([200 + d, 400]);
}
module brida_2d(i) {
    c = puls_xy[i]; r = cap_d/2 + cap_pestana; L = cap_luz;
    difference() {
        intersection() {
            circle(r = r, $fn = 96);
            translate(-c) contorno(pared + holgura + reborde_esp + L);
            // ojo: un "for" dentro de intersection() se une; para recortar con TODOS los vecinos va intersection_for
            intersection_for (j = [for (k = [0:5]) if (k != i) k])
                semiplano(puls_xy[j] - c, norm(puls_xy[j] - c)/2 - L/2);
        }
        translate([ant_x0 - holgura - L, ant_y0 - holgura - L] - c) square([ant_x + 2*holgura + 2*L, ant_y + 2*holgura + 2*L]);
        for (p = col_xy) translate(p - c) circle(d = col_d + 2*L);
        for (p = pb_postes) translate(dpad + p - c) circle(d = pb_poste_d + 2*L);
    }
}

// cuánto queda de pestaña por fuera del agujero, en el peor lado (para el informe)
function luz_brida(i) = let(c = puls_xy[i], L = cap_luz,
    vecinos = [for (j = [0:5]) if (j != i) norm(puls_xy[j] - c)/2 - L/2],
    ant = max(ant_x0 - holgura - L - c[0], c[0] - (ant_x0 + ant_x + holgura + L),
              ant_y0 - holgura - L - c[1], c[1] - (ant_y0 + ant_y + holgura + L)),
    pared_ = min(c[0], largo - c[0], c[1], ancho - c[1]) - (pared + holgura + reborde_esp + L),
    bocas = [for (p = col_xy) norm(p - c) - col_d/2 - L])
    min(concat(vecinos, [ant, pared_], bocas, [cap_d/2 + cap_pestana])) - cap_agujero/2;

// ---------- Un capuchón (z = 0 en la cara de abajo de la pestaña) ----------
module capuchon(i) {
    H = cap_pestana_h + tapa_esp + cap_sobresale;
    a = cap_chaveta_ang[i];
    difference() {
        union() {
            linear_extrude(cap_pestana_h) brida_2d(i);
            cylinder(d = cap_d, h = H - 0.6, $fn = 96);
            translate([0, 0, H - 0.6 - ep]) cylinder(d1 = cap_d, d2 = cap_d - 1.2, h = 0.6 + ep, $fn = 96);
            if (cap_chaveta[0] > 0 && !is_undef(a)) rotate(a)
                translate([cap_d/2 - 0.5, -cap_chaveta[0]/2, cap_pestana_h - ep])
                    cube([cap_chaveta[1] + 0.5, cap_chaveta[0], cap_chav_h + ep]);
        }
        if (i == 0) translate([0, 0, H + 20 - 0.4]) sphere(r = 20, $fn = 96);          // OK: plato
        else if (i == 5) translate([0, 0, H - 0.5]) linear_extrude(1) scale(1.5) simbolo_volver();
        else translate([0, 0, H - 0.5]) rotate(a) linear_extrude(1)
            polygon([[2.4, 0], [-1.8, 2.8], [-1.8, -2.8]]);                            // flecha
    }
}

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

// ---------- Capuchones en su lugar (para el ensamble) ----------
cap_colores = ["white", "orange", "orange", "orange", "orange", "gray"];
module capuchones_en_posicion(dz = 0) {
    z0 = z_tapa_int - cap_pestana_h + dz;
    for (i = [0:5]) color(cap_colores[i]) translate([puls_xy[i][0], puls_xy[i][1], z0]) capuchon(i);
}

// ---------- Placa de impresión ----------
module capuchones_placa() {
    for (i = [0:5]) translate([(i % 3) * 17, -floor(i / 3) * 17, 0]) capuchon(i);
}

if (is_undef(EN_ENSAMBLE)) capuchones_placa();
