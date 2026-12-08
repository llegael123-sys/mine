// =====================================================================
//  COMÚN — geometría compartida por base, tapa, capuchones y ensamble.
//  No hace falta editar este archivo: las medidas están en parametros.scad
// =====================================================================
include <parametros.scad>

ep = 0.01;   // épsilon para que las restas no dejen "pieles" de 0 mm

// ---------- Contornos ----------

// Contorno 2D del exterior, metido "d" mm hacia adentro (d negativo = hacia afuera)
module contorno(d = 0) {
    r = max(radio_esq - d, 0.01);
    translate([d + r, d + r])
        offset(r = r) square([largo - 2*d - 2*r, ancho - 2*d - 2*r]);
}

// Losa finita del contorno a la altura z
module losa(d, z) { translate([0, 0, z]) linear_extrude(ep) contorno(d); }

// Cuerpo macizo entre z0 y z1 con chaflanes abajo (c0) y arriba (c1)
module cuerpo(z0, z1, c0, c1) {
    hull() {
        losa(c0, z0);
        losa(0, z0 + c0);
        losa(0, z1 - c1 - ep);
        losa(c1, z1 - ep);
    }
}

// Rectángulo redondeado centrado
module rrect(s, r) {
    rr = min(r, s[0]/2 - ep, s[1]/2 - ep);
    offset(r = rr) square([max(s[0] - 2*rr, ep), max(s[1] - 2*rr, ep)], center = true);
}

// Hueco que atraviesa una pared perpendicular a X. s = [ancho en Y, alto en Z]
module hueco_x(y, z, s, r, x0, x1) {
    translate([x0, y, z]) rotate([0, 90, 0]) linear_extrude(x1 - x0) rrect([s[1], s[0]], r);
}
// Hueco que atraviesa una pared perpendicular a Y. s = [ancho en X, alto en Z]
module hueco_y(x, z, s, r, y0, y1) {
    translate([x, y0, z]) rotate([-90, 0, 0]) linear_extrude(y1 - y0) rrect(s, r);
}

// ---------- Recortes en las paredes ----------
// "adentro" = cuánto se extiende el recorte hacia el interior (para hacer muescas en el reborde)
module recortes_paredes(adentro = 0) {
    h = holgura;
    // USB-C del ESP32 — pared IZQUIERDA (deja pasar la funda del cable)
    hueco_x(esp_cy, z_usbc, [usbc_ficha_ancho + 2*h, usbc_ficha_alto + 2*h], radio_ficha + h,
            -1, pared + adentro);
    // Entrada de carga del powerbank — pared TRASERA
    hueco_y(pb_cx, z_pb_con, [pb_ficha_ancho + 2*h, pb_ficha_alto + 2*h], radio_ficha + h,
            -1, pared + adentro);
    // Agujerito para ver el LED del powerbank — pared TRASERA
    translate([pb_cx + pb_led_dx, -1, z_pb + pb_led_dz]) rotate([-90, 0, 0])
        cylinder(d = pb_led_d, h = pared + adentro + 1, $fn = 24);
    // Puerto de expansión GPIO — pared TRASERA
    if (gpio_on)
        hueco_y(gpio_cx, z_gpio, [gpio_largo + 2*h, gpio_cuerpo + 2*h], 0.5,
                -1, pared + adentro);
    // Ranura del interruptor — pared DERECHA
    hueco_x(sw_cy, z_sw, [sw_palanca_y + sw_carrera + 2*h, sw_palanca_z + 2*h], 0.6,
            largo - pared - adentro, largo + 1);
    // Ranura de la tarjeta microSD + rebaje para la uña — pared DERECHA
    hueco_x(sd_cy, z_sd_tarjeta, [sd_ranura[0], sd_ranura[1]], 1.0,
            largo - pared - adentro, largo + 1);
    hueco_x(sd_cy, z_sd_tarjeta, [sd_rebaje[0], sd_rebaje[1]], 3.0,
            largo - sd_rebaje[2], largo + 1);
    // LED infrarrojo — pared FRONTAL (agujero redondo)
    translate([irled_cx, ancho - pared - adentro, z_ir]) rotate([-90, 0, 0])
        cylinder(d = irled_d + 2*h, h = pared + adentro + 1);
    // Receptor infrarrojo — pared FRONTAL (ventana)
    hueco_y(irrx_cx, z_ir, [irrx_ancho + 2*h, irrx_alto + 2*h], 1,
            ancho - pared - adentro, ancho + 1);
    // Sonido del buzzer — pared FRONTAL (5 ranuras)
    for (i = [-2:2])
        hueco_y(buz_pos[0] + i*2.6, z_pp_sup + buz_h*0.55, [1.2, 6], 0.6,
                ancho - pared - adentro, ancho + 1);
}
