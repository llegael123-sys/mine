#!/usr/bin/env bash
# Genera los STL y las imágenes PNG con OpenSCAD por línea de comandos.
#   ./generar.sh                      -> STL + PNG (pantalla de parametros.scad: 2,42" por defecto)
#   ./generar.sh stl | png | planos   -> sólo una parte
#   PANTALLA=1.3 ./generar.sh         -> variante 1,3" en stl/variante_13 y png/variante_13
# La carpeta depende de la pantalla, no de lo que diga parametros.scad: 2,42" -> stl/ y png/
# Requiere OpenSCAD (2021.01 o más nuevo). En Linux sin pantalla usa xvfb-run.
set -e
cd "$(dirname "$0")"
QUE=${1:-todo}
OSC="openscad"
if [ -z "$DISPLAY" ] && command -v xvfb-run >/dev/null; then OSC="xvfb-run -a openscad"; fi

PANTALLA=${PANTALLA:-$(sed -n 's/^pantalla *= *"\([^"]*\)".*/\1/p' parametros.scad)}
DEF=(-D "pantalla=\"$PANTALLA\"")
case "$PANTALLA" in
  2.42) STL=stl;            PNG=png ;;
  1.3)  STL=stl/variante_13; PNG=png/variante_13 ;;
  *)    echo "PANTALLA desconocida: $PANTALLA (usá 2.42 o 1.3)"; exit 1 ;;
esac
echo "Pantalla $PANTALLA\""
mkdir -p "$STL" "$PNG"
TAM=1600,1000

if [ "$QUE" = "todo" ] || [ "$QUE" = "stl" ]; then
  echo "Exportando STL a $STL/ ..."
  for p in base tapa capuchones; do
    ( $OSC -o "$STL/$p.stl" "${DEF[@]}" $p.scad > "$STL/$p.log" 2>&1
      if grep -q "Simple:.*yes" "$STL/$p.log"; then echo "  $STL/$p.stl  (manifold OK)";
      else echo "  $STL/$p.stl  *** revisar: no es manifold ***"; fi ) &
  done
  wait
fi

# img <nombre> <vista> <rx,ry,rz> <proyeccion o|p> <cx,cy,cz> <distancia> [archivo]
img() {
  local out=$1 vista=$2 rot=$3 proy=$4 cen=$5 dist=$6 f=${7:-ensamble.scad}
  $OSC -o "$PNG/$out.png" --imgsize=$TAM --colorscheme=Tomorrow --projection=$proy \
       --camera=$cen,$rot,$dist "${DEF[@]}" -D "VISTA=\"$vista\"" -D usar_stl=true \
       -D "dir_stl=\"$STL/\"" "$f" > /dev/null 2>&1 && echo "  $PNG/$out.png" &
}

# plano <nombre> <PLANO> <cx,cy,cz> <distancia>
# Se renderiza con cuadro amplio y después se recorta al dibujo (herramientas/recortar_png.py).
plano() {
  ( $OSC -o "$PNG/planos/$1.png" --imgsize=2880,1600 --colorscheme=Tomorrow --projection=o \
       --camera=$3,0,0,0,$4 "${DEF[@]}" -D "PLANO=\"$2\"" \
       planos.scad > "$PNG/planos/$1.log" 2>&1 &&
    python3 herramientas/recortar_png.py "$PNG/planos/$1.png" && echo "  $PNG/planos/$1.png" ) &
}

if [ "$QUE" = "todo" ] || [ "$QUE" = "png" ]; then
  echo "Renderizando PNG en $PNG/ ..."
  C=69,30,16
  img 01_base_iso                base         55,0,25    p $C        300
  img 02_base_abajo              base         125,0,335  p $C        300
  img 03_tapa_iso                tapa         55,0,25    p 69,30,25  290
  img 04_tapa_abajo              tapa         125,0,335  p 69,30,25  290
  wait
  img 05_ensamble_cerrado        cerrado      60,0,30    p $C        310
  img 06_ensamble_explotado      explotado    72,0,32    p 69,30,55  480
  img 07_ensamble_transparente   transparente 55,0,25    p $C        295
  img 08_interior_sin_tapa       sin_tapa     45,0,20    p $C        285
  wait
  img 09_vista_arriba            cerrado      0,0,0      o $C        240
  img 10_vista_frente            cerrado      90,0,180   o $C        240
  img 11_vista_costado_derecho   cerrado      90,0,90    o $C        140
  img 12_vista_costado_izquierdo cerrado      90,0,270   o $C        140
  wait
  img 13_vista_trasera           cerrado      90,0,0     o $C        240
  img 14_distribucion_arriba     distribucion 0,0,0      o $C        240
  img 15_capuchones              -            50,0,25    p 17,-8,4   120  capuchones.scad
  wait
fi

if [ "$QUE" = "todo" ] || [ "$QUE" = "png" ] || [ "$QUE" = "planos" ]; then
  echo "Renderizando planos 2D en $PNG/planos/ ..."
  mkdir -p "$PNG/planos"
  plano P1_seccion_longitudinal  seccion_long      96,22,1   400
  plano P2_seccion_pantalla      seccion_pantalla  64,20,1   360
  plano P3_seccion_cruceta       seccion_cruceta   64,20,1   360
  wait
  plano P4_planta_tapa           planta_tapa       88,28,1   530
  plano P5_pared_trasera         pared_trasera     100,16,1  530
  plano P6_pared_frontal         pared_frontal     100,16,1  530
  wait
  plano P7_pared_izquierda       pared_izquierda   80,16,1   340
  plano P8_pared_derecha         pared_derecha     80,16,1   340
  plano P9_seccion_columnas      seccion_columnas  64,20,1   360
  wait
fi
