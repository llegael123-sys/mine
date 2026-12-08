#!/usr/bin/env bash
# Verificación de choques:
#  1) informe rápido por cajas entre piezas internas (consola de ensamble.scad)
#  2) intersecciones geométricas reales (CGAL) entre carcasa, piezas internas,
#     capuchones y tornillos. Si la intersección es VACÍA -> no hay choque.
#  Uso: ./verificar.sh            (pantalla elegida en parametros.scad: 2,42" por defecto)
#       PANTALLA=1.3 ./verificar.sh
cd "$(dirname "$0")"
DEF=()
[ -n "$PANTALLA" ] && DEF=(-D "pantalla=\"$PANTALLA\"")
TMP=$(mktemp -d)
echo "=== 1) Informe por cajas ==="
openscad -o "$TMP/x.csg" "${DEF[@]}" ensamble.scad 2>&1 | grep '^ECHO' | sed 's/^ECHO: "//; s/"$//'
echo
echo "=== 2) Intersecciones geométricas (CGAL) ==="
for c in base_internos tapa_internos base_tapa tapa_capuchones base_capuchones capuchones tornillos; do
  ( openscad -o "$TMP/$c.stl" "${DEF[@]}" -D "CHEQUEO=\"$c\"" ensamble.scad > "$TMP/$c.log" 2>&1
    if grep -qi "top level object is empty\|No top level geometry" "$TMP/$c.log"; then
      printf "  %-18s OK (no se tocan)\n" "$c"
    else
      # Las caras que sólo se APOYAN (volumen 0) son normales: placa sobre pestañas, tapa sobre base...
      R=$(python3 herramientas/componentes_stl.py --resumen "$TMP/$c.stl")
      if [ "$R" = "0" ]; then
        printf "  %-18s OK (sólo apoyos, volumen 0)\n" "$c"
      else
        printf "  %-18s *** CHOQUE ***\n" "$c"
        python3 herramientas/componentes_stl.py "$TMP/$c.stl" | grep -v " 0.00 mm3" | sed 's/^/      /'
      fi
    fi ) &
done
wait
