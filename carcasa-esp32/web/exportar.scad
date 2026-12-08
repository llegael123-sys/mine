// Exporta piezas sueltas del ensamble para el visor web (web/construir.py).
//   MODO = "lista"  -> imprime la lista de piezas internas
//   MODO = "pieza"  -> dibuja piezas()[PIEZA]
//   MODO = "cap"    -> capuchón PIEZA (0 OK, 1 Arriba, 2 Abajo, 3 Izquierda, 4 Derecha, 5 Volver) en su lugar
//   MODO = "tornillos" | "separadores" | "tuercas"
EN_PLANOS = true;
include <../ensamble.scad>
MODO = "lista";
PIEZA = 0;
if (MODO == "lista")
    for (i = [0:len(piezas()) - 1]) echo(str("PIEZA|", i, "|", piezas()[i][0]));
else if (MODO == "pieza") dibujar(piezas()[PIEZA]);
else if (MODO == "cap") cap_n(PIEZA);
else if (MODO == "tornillos") tornillos();
else if (MODO == "separadores") separadores();
else if (MODO == "tuercas") tuercas();
