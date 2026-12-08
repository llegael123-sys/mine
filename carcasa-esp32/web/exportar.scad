// Exporta piezas sueltas del ensamble para el visor web (web/construir.py).
//   MODO = "lista"  -> imprime la lista de piezas internas
//   MODO = "pieza"  -> dibuja piezas()[PIEZA]
//   MODO = "cap_dir" | "cap_ok" | "cap_vol" | "tornillos" | "insertos"
EN_PLANOS = true;
include <../ensamble.scad>
MODO = "lista";
PIEZA = 0;
z_cap = z_tapa_int - cap_pestana_h;
if (MODO == "lista")
    for (i = [0:len(piezas()) - 1]) echo(str("PIEZA|", i, "|", piezas()[i][0]));
else if (MODO == "pieza") dibujar(piezas()[PIEZA]);
else if (MODO == "cap_dir") for (a = dir_angulos) translate([dpad[0], dpad[1], z_cap]) rotate(a) cap_dir();
else if (MODO == "cap_ok") translate([dpad[0], dpad[1], z_cap]) cap_ok();
else if (MODO == "cap_vol") translate([volver[0], volver[1], z_cap]) cap_volver();
else if (MODO == "tornillos") tornillos();
else if (MODO == "insertos") insertos();
