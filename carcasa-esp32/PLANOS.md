# Carcasa para gadget ESP32 — planos y guía de armado

Carcasa imprimible en 3D, 100 % paramétrica (OpenSCAD), para un gadget de bolsillo con ESP32,
lector RFID RC522, pantalla OLED, cruceta de 5 botones + "Volver", infrarrojo, buzzer, LED RGB
y batería LiPo. Diseño propio, sin logos ni marcas.

![Ensamble cerrado](png/05_ensamble_cerrado.png)

---

## 1. Archivos

| Archivo | Qué es |
|---|---|
| `parametros.scad` | **Todas** las medidas (mm), comentadas. Es el único archivo que tenés que tocar. Las líneas `[MEDIR]` son las que conviene tomar con calibre. |
| `comun.scad` | Formas compartidas (contorno redondeado, recortes de las paredes, forma de la cruceta). |
| `base.scad` | Pieza inferior: piso, paredes, columnas, pestañas de la placa, corral de batería, cuna del interruptor, lanyard. |
| `tapa.scad` | Pieza superior: ventana de la pantalla, cruceta, Volver, LED, sonido, reborde de encastre, postes de la placa de botones. |
| `capuchones.scad` | Los 6 capuchones (4 direcciones, OK, Volver) en una placa lista para imprimir. |
| `ensamble.scad` | Ensamble con las piezas internas como bloques de colores, vistas, chequeo de choques. |
| `planos.scad` | Planos 2D acotados (cortes y alzados de cada pared). |
| `generar.sh` | Exporta STL y PNG por línea de comandos. |
| `verificar.sh` | Informe de choques + 7 intersecciones geométricas reales (CGAL). |
| `herramientas/componentes_stl.py` | Analiza el resultado de las intersecciones (separa contactos de volumen 0 de choques reales). |
| `herramientas/recortar_png.py` | Recorta los planos al dibujo y avisa si algo quedó cortado por la cámara. |
| `web/` | Página para ver todo desde el celular (modelo 3D que se gira y se explota, vistas, planos y esta guía). `python3 web/construir.py` arma `web/sitio/` después de correr `generar.sh` para las dos pantallas. |
| `stl/` | `base.stl`, `tapa.stl`, `capuchones.stl` (pantalla 1,3"). `stl/variante_242/`: los mismos para la 2,42". |
| `png/` | Vistas 3D y planos (`png/planos/`). `png/variante_242/`: lo mismo para la 2,42". |

Regenerar todo:

```bash
./generar.sh                  # STL + PNG con la pantalla elegida en parametros.scad
PANTALLA=2.42 ./generar.sh    # variante 2,42" (en stl/variante_242 y png/variante_242)
./generar.sh planos           # sólo los planos 2D
./verificar.sh                # chequeo de choques  (PANTALLA=2.42 ./verificar.sh para la otra)
```

Para un solo STL desde OpenSCAD: abrí `base.scad`, `tapa.scad` o `capuchones.scad`, F6 y *Export STL*.
Para elegir la pantalla cambiá `pantalla = "1.3";` por `"2.42"` en `parametros.scad` (la tapa se reacomoda sola).

---

## 2. Sistema de coordenadas

Mirando el aparato desde arriba, con la pantalla a la izquierda y la cruceta a la derecha:

```
                          FRONTAL (Y = 50)  ← apunta lejos de vos: infrarrojo
        ┌──────────────────────────────────────────────────────────┐
        │  ┌───────────┐                                ╭─────╮    │
IZQUIER-│  │  PANTALLA │      LED  ::                   │ ◄ ● ►│   │ DERECHA (X = 120)
DA      │  │   OLED    │          sonido                ╰─────╯ ↶  │ interruptor + lanyard
(X = 0) │  └───────────┘                                           │
USB-C   └──────────────────────────────────────────────────────────┘
                          TRASERA (Y = 0)  ← queda hacia vos: micro-USB de carga + GPIO
```

- Origen `[0,0,0]` = esquina **exterior** trasera-izquierda-inferior.
- Z = 0 es la cara de abajo de la base; Z = 28 la cara de arriba de la tapa.
- Todas las cotas de este documento están en ese sistema (salvo donde dice "relativo a…").

---

## 3. Medidas exteriores

| Medida | Valor | Variable |
|---|---|---|
| Largo (X) | **120 mm** | `largo` |
| Ancho (Y) | **50 mm** | `ancho` |
| Alto total cerrado (Z) | **28 mm** (sin capuchones) / 30 mm con las direcciones | `alto` |
| Alto de la base | 23 mm (la unión queda en Z = 23) | `alto - tapa_alto` |
| Alto de la tapa | 5 mm (placa de 2,4 + faldón) + reborde de 2,5 que entra en la base | `tapa_alto`, `reborde_alto` |
| Radio de esquinas (vista en planta) | 8 mm | `radio_esq` |
| Paredes laterales | 2,0 mm | `pared` |
| Piso (fino para que lea el RFID) | 1,6 mm | `piso` |
| Placa de la tapa | 2,4 mm | `tapa_esp` |
| Chaflanes exteriores | 1,2 mm (abajo y arriba), 0,6 mm en la línea de unión | `chaflan_*` |
| Espacio interior útil | 116 × 46 mm, 24 mm de alto (piso a cara interior de la tapa) | — |
| Holgura general de encastres | 0,3 mm por lado | `holgura` |

---

## 4. Distribución interna

![Distribución vista desde arriba](png/14_distribucion_arriba.png)

### Alturas (Z)

| Nivel | Z (mm) |
|---|---|
| Cara interior del piso | 1,6 |
| RC522 (antena contra el piso) | 1,6 – 5,1 |
| Batería LiPo 503035 | 1,6 – 6,6 |
| Interruptor (sobre pedestal de 1,5) | 3,1 – 8,1 |
| Soldaduras/patas bajo la placa (máx. 2 mm) | 8,6 – 10,6 |
| Placa perforada principal | 10,6 – 12,2 |
| ESP32 (tope) | 20,2 |
| Placa de botones (cuelga de la tapa) | 17,6 – 19,2 |
| Unión base/tapa | 23,0 |
| OLED 1,3" (PCB a vidrio) | 22,4 – 26,4 (el vidrio entra 0,8 mm en la tapa) |
| OLED 2,42" | 22,0 – 26,8 (el vidrio entra 1,2 mm en la tapa) |
| Cara interior de la tapa | 25,6 |
| Cara exterior de la tapa | 28,0 |

### Capa de abajo (sobre el piso)

| Pieza | Ubicación X × Y (mm) | Sujeción |
|---|---|---|
| RC522 60 × 40 | X 9,5 – 69,5 · Y 5 – 45 (izquierda) | Topes impresos en los 4 lados + doble faz. Antena hacia abajo, **sin pines**: soldá cables directo. |
| LiPo 503035 (35 × 30 × 5) | X 75 – 110 · Y 10 – 40 (derecha) | Corral de 2,5 mm en 3 lados (abierto a la izquierda para el cable) + doble faz. Los separadores hacen de 4.º tope. |
| Interruptor deslizante 10 × 5 × 5 | X 113 – 118 · Y 11,5 – 21,5 (pared derecha) | Cuna impresa; la palanquita sale por la ranura. Una gota de pegamento termofusible. |

### Capa del medio (placa perforada 100 × 42 a 9 mm del piso)

La placa apoya en **8 pestañas** (4 en la pared trasera y 4 en la frontal, centros X = 18, 46, 74, 96) con
nervios guía que la centran en Y, y en **2 separadores** Ø4 que salen del piso (entre el RC522 y la batería).
Arriba la frenan los **pisadores** de la tapa, la tira GPIO y el micro-USB metidos en sus ranuras.

Posiciones **relativas a la esquina trasera-izquierda de la placa perforada** (la placa va en X 2,3 – 102,3 · Y 4 – 46),
mirando la placa desde el lado de los componentes:

| Pieza | X (mm) | Y (mm) | Notas |
|---|---|---|---|
| **Muescas** en las 2 esquinas izquierdas | 0 – 6,5 | 0 – 4,8 y 37,2 – 42 | Dejan pasar las columnas de los tornillos. Cortalas antes de soldar. |
| ESP32 DevKit 38 pines (PCB 55 × 28) | 0,7 – 55,7 | 6 – 34 | USB-C hacia el borde **izquierdo**: el conector queda 0,2 mm afuera del borde de la placa (0,5 mm de la pared). PCB del ESP32 a 2,5 mm sobre la perforada (el plástico de los pines macho). |
| Cargador (17 × 25) | 56,7 – 73,7 | −0,9 – 24,1 | Micro-USB hacia el borde **trasero**: el PCB sobresale 0,9 mm de la placa. |
| Buzzer Ø12 (1,3") | centro 65,2 | centro 32 | Con 2,42": centro (62,7 ; 34). |
| LED IR Ø5 (acostado) | centro 47,7 | punta en 43,7 | Doblá las patas a 90°: el cuerpo queda 0,3 mm sobre la placa y la punta 1,7 mm afuera del borde frontal. |
| Receptor IR | centro 35,7 | frente en 43,7 | Igual que el LED: acostado, mirando a la pared frontal. |
| Tira hembra acodada 8 pines (GPIO) | 77,5 – 97,9 | −1,5 – 7 | Cuerpo plástico hacia la pared trasera; la boca queda al ras de la ranura. |
| **Zona sin soldaduras** (cara de abajo) | — | 0 – 4 y 38 – 42 | Ahí apoyan las pestañas. Cortá las patas a ras (≤ 2 mm). |
| **Círculos libres** Ø5 (cara de abajo) | 69,95 | 12 y 30 | Ahí apoyan los 2 separadores. |

### Bajo la tapa

| Pieza | Ubicación | Sujeción |
|---|---|---|
| OLED 1,3" (35 × 33) | centro del PCB X 30 · Y 25 | Escuadras en las 4 esquinas + bolsillo de 0,8 mm para el vidrio. Gotas de silicona o termofusible en las esquinas. Opción `oled_pernos = true` para pernos que se "remachan" con el soldador. |
| Placa de botones (~34,7 × 32,7, perforada) | X 76,6 – 111,3 · Y 7,8 – 40,4 | 3 postes Ø5 con piloto para tornillo M2 autorroscante. |
| 6 pulsadores 6 × 6 (alto 5) | OK en X 92 · Y 25; direcciones a ±10,16 mm; Volver a (+14 ; −12) del OK | Soldados en la placa de botones, mirando a la tapa. |
| LED RGB 5 mm | X 54 · Y 42 | Tubo porta-LED en la tapa: la pestañita del LED hace tope abajo. Gota de pegamento. |

---

## 5. Recortes y agujeros

### Paredes de la base (medidas del hueco, ya con holgura)

| Recorte | Pared | Centro | Tamaño | Notas |
|---|---|---|---|---|
| USB-C del ESP32 | **Izquierda** (X = 0) | Y 24 · Z 17,95 | 13,1 × 7,6 (radio 1,8) | Deja pasar la funda del cable, no sólo el conector. |
| Micro-USB del cargador | **Trasera** (Y = 0) | X 67,5 · Z 14,8 | 11,6 × 7,6 (radio 1,8) | Ídem. |
| Expansión GPIO (8 pines) | **Trasera** (Y = 0) | X 90 · Z 13,47 | 20,9 × 3,1 | `gpio_on = false` la cierra; `gpio_pines` = 6 a 8. |
| Ranura del interruptor | **Derecha** (X = 120) | Y 16,5 · Z 5,6 | 5,6 × 2,6 | Ancho = palanca 2 + carrera 3 + holgura. |
| Lanyard (2 agujeros unidos por un túnel en U) | **Derecha** | Y 30,5 y 37,5 · Z 5 | Ø3,2 | Dentro de un bloque macizo de 6,5 × 13. |
| LED infrarrojo | **Frontal** (Y = 50) | X 50 · Z 15 | Ø5,6 | |
| Receptor infrarrojo | **Frontal** | X 38 · Z 15 | 6,6 × 5,6 | |
| Sonido del buzzer (sólo 2,42") | **Frontal** | X 59,8 – 70,2 (5 ranuras cada 2,6) · Z 17,4 | 1,2 × 6 c/u | Con la 2,42" el buzzer queda bajo la pantalla. |
| Grabado decorativo | Piso (cara de abajo) | zona del RC522 | 0,4 de profundidad | Marca dónde apoyar la tarjeta RFID. |

El **reborde** de la tapa tiene muescas en esos mismos lugares y en las 4 columnas.

### Tapa (pantalla 1,3")

| Recorte | Centro (X ; Y) | Tamaño |
|---|---|---|
| Ventana de la pantalla | 30 ; 24 | 30,1 × 15,6 por dentro, chaflán de 1 mm hacia afuera |
| Bolsillo del vidrio (cara interior) | 30 ; 22,5 | 35,1 × 23,6 × 0,8 de profundidad |
| Botón OK | 92 ; 25 | Ø9,1 |
| 4 direcciones (arcos) | alrededor del OK | radio 6,5 – 14,8, 56° cada uno (+ redondeo) |
| Volver | 106 ; 13 | Ø7,6 |
| LED RGB | 54 ; 42 | Ø5,3 (con tubo porta-LED abajo) |
| Sonido (grilla hexagonal) | 67,5 ; 36 | 13 agujeros Ø1,5, paso 2,3 |
| Tornillos (4) | 5 ; 5 · 115 ; 5 · 5 ; 45 · 115 ; 45 | Paso Ø3,4 + alojamiento de cabeza Ø6 × 3 |
| Pilotos M2 de la placa de botones | OK + (−10 ; +10), (+10 ; +10), (−10 ; −10) | Ø1,6 en postes Ø5 |
| Grabados | aro alrededor de la cruceta + marco de pantalla | 0,6 de ancho × 0,4 de profundidad |

### Tapa (pantalla 2,42")

| Recorte | Centro (X ; Y) | Tamaño |
|---|---|---|
| Ventana de la pantalla | 40,5 ; 24 | 55,6 × 28,1, chaflán de 1 mm |
| Bolsillo del vidrio | 40,5 ; 23,5 | 60,6 × 34,6 × 1,2 |
| OK / direcciones | 93 ; 25 | igual que la 1,3" |
| Volver | 107 ; 13 | Ø7,6 |
| LED RGB | 74,3 ; 42 | Ø5,3 (sin tubo: no hay lugar; pegalo) |
| Sonido | — | va por la pared frontal (ver tabla de paredes) |

Planos acotados: `png/planos/P1…P8` (cortes longitudinal, por la pantalla y por la cruceta; planta de la tapa; alzado de cada pared).

![Planta de la tapa](png/planos/P4_planta_tapa.png)

---

## 6. Piezas impresas

| Pieza | Cantidad | STL | Orientación en la cama |
|---|---|---|---|
| Base | 1 | `stl/base.stl` | **Piso contra la cama** (como sale). |
| Tapa | 1 | `stl/tapa.stl` | **Boca abajo**: la cara lisa de arriba contra la cama. El STL ya viene en posición de uso: dalo vuelta 180° en el laminador. |
| Capuchones de dirección | 4 | `stl/capuchones.stl` (los 6 juntos) | Pestaña contra la cama (como salen). |
| Capuchón OK | 1 | ídem | ídem |
| Capuchón Volver | 1 | ídem | ídem |

Los separadores, pestañas, pisadores, postes, escuadras y el corral **vienen impresos** con la base o la tapa.

## 7. Ferretería y materiales

| Ítem | Cant. | Detalle |
|---|---|---|
| Tornillo M3 × 8 Allen cabeza cilíndrica (DIN 912 / ISO 4762) | 4 | Cierran la tapa. Cabeza Ø5,5 × 3 en un alojamiento de Ø6 × 3. Entra 6 mm en la columna. |
| Inserto térmico M3 (largo ≤ 5,7, agujero Ø4,0) | 4 | Para `tornillo_tipo = "inserto"` (por defecto). Si no tenés: `tornillo_tipo = "autorroscante"` (piloto Ø2,5 × 9) y usá los mismos M3 × 8. |
| Tornillo M2 × 6 autorroscante (para plástico) | 3 | Sujetan la placa de botones a los postes de la tapa. |
| Pulsador táctil 6 × 6 mm, alto total 5 mm | 6 | Si usás de 4,3 o 7 mm, cambiá `puls_alto` y la placa de botones se reacomoda. |
| Placa perforada (paso 2,54) | 1 de 100 × 42 + 1 de ~35 × 33 | La grande con las 2 muescas; la chica con 3 agujeros Ø2,2 para los M2. |
| Tira hembra acodada 1 × 8 | 1 | Puerto de expansión. |
| Cinta doble faz fina | — | RC522 y batería. |
| Pegamento termofusible o silicona neutra | — | OLED, LED RGB, interruptor. |

---

## 8. Armado paso a paso

1. **Prueba de tapa** (ver sección 15): imprimí la tapa y los capuchones primero y probá la pantalla y los botones.
2. **Insertos**: con el soldador a ~200 °C (PLA) o ~230 °C (PETG) metelos derechos en las 4 columnas de la base, hasta que queden al ras.
3. **RC522**: soldá los cables directo a los pads (sin pines). Pegalo con doble faz contra el piso, a la izquierda, entre los topes, con la antena hacia abajo.
4. **Batería**: doble faz y adentro del corral de la derecha, con el cable saliendo hacia la izquierda.
5. **Interruptor**: en su cuna de la pared derecha, con la palanquita en la ranura. Verificá que corra los 3 mm y fijalo con una gota de pegamento.
6. **Placa perforada principal**: cortá las 2 muescas (6,5 × 4,8 mm) de las esquinas izquierdas. Soldá el ESP32 con el borde del USB-C sobre el borde izquierdo de la placa (ver tabla de la sección 4), el cargador con el micro-USB sobre el borde trasero, el buzzer, el LED IR y el receptor acostados mirando al borde frontal, y la tira GPIO acodada en el borde trasero. Cortá todas las patas a ras por abajo (máx. 2 mm) y respetá las zonas libres de soldaduras.
7. **Presentá la placa**: entrala inclinada, primero el lado izquierdo (USB-C en su hueco), y bajala hasta que apoye en las pestañas y los separadores. El micro-USB y la tira GPIO tienen que coincidir con sus ranuras. Hacé las conexiones a la batería, el interruptor y el RC522.
8. **Tapa, OLED**: apoyá la tapa boca abajo, meté el OLED entre las escuadras (vidrio dentro del bolsillo) y fijalo con 4 gotas en las esquinas. Si la pantalla trae pines, cortalos o soldá cables directamente.
9. **Tapa, LED RGB**: metelo en su tubo desde adentro hasta que la pestañita haga tope; una gota de pegamento.
10. **Capuchones**: con la tapa boca abajo, poné los 6 capuchones en sus agujeros (las flechas mirando hacia afuera de la cruceta). La pestaña queda del lado de adentro y no deja que se caigan.
11. **Placa de botones**: soldá los 6 pulsadores (OK en el centro, direcciones a 10,16 mm = 4 agujeros, Volver a 14 mm a la derecha y 12 mm hacia atrás del OK). Usá la tapa con los capuchones puestos como plantilla para marcar los 3 agujeros de los postes. Atornillala con los 3 M2 × 6 sobre los capuchones.
12. **Cierre**: conectá los cables de la tapa (OLED, botones, LED) al ESP32, verificá que no quede ningún cable sobre el reborde, cerrá y poné los 4 M3 × 8 sin apretar de más.

---

## 9. Impresión

| Ajuste | Recomendado |
|---|---|
| Material | **PLA** para uso general. **PETG** si va a estar al sol o en el auto. **No uses** filamentos con metal o fibra de carbono en la base: desafinan la antena del RC522. |
| Boquilla | 0,4 mm |
| Altura de capa | **0,2 mm** (base y tapa). **0,12–0,16 mm** para los capuchones (flechas más prolijas). Si cambiás la capa, poné el mismo valor en `capa`. |
| Perímetros | **3** (4 si usás autorroscantes, para que las columnas queden macizas) |
| Capas superiores/inferiores | 5 / 5 (el piso de 1,6 queda macizo) |
| Relleno | **20–25 %** giroide o grilla |
| Soportes | **Ninguno.** Todo está pensado para imprimir sin soportes: pestañas a 45°, alojamientos de tornillo con capas "puente", chaflanes en las caras que apoyan en la cama. |
| Adherencia | Sin brim (los chaflanes de 1,2 mm compensan la "pata de elefante"). |
| Velocidad | Normal. Primera capa lenta en la tapa: es la cara que se ve. |

Volumen macizo de cada pieza (sale de los STL) y peso aproximado en PLA (1,24 g/cm³; como las piezas son
de pared fina, con 3 perímetros y 20 % de relleno quedan cerca del valor macizo):

| Pieza | Volumen | PLA aprox. |
|---|---|---|
| Base | 26,2 cm³ | ~30 g |
| Tapa 1,3" | 15,6 cm³ | ~18 g |
| Tapa 2,42" | 12,4 cm³ | ~14 g |
| 6 capuchones | 2,4 cm³ | ~3 g |
| **Total (1,3")** | | **~50 g** |

---

## 10. Verificación de choques

`./verificar.sh` hace dos cosas, con las piezas internas modeladas como bloques con sus medidas reales:

1. **Informe por cajas** (consola): avisa de cada par de piezas que se tocan (`CHOQUE`) o que quedan a menos de 0,6 mm (`AJUSTADO`), e imprime las alturas y luces clave.
2. **Intersecciones geométricas reales** (CGAL) entre: base ↔ internos, tapa ↔ internos, base ↔ tapa, tapa ↔ capuchones, base ↔ capuchones, capuchones entre sí y tornillos ↔ todo. Si la intersección tiene volumen 0 son sólo apoyos (por ejemplo, la placa sobre las pestañas).

**Resultado (las dos pantallas): 0 choques.** Los 7 cruces dan "OK".

Luces y ajustes a propósito:

| Par | Luz | Comentario |
|---|---|---|
| Pulsadores ↔ capuchones | 0,2 mm | Recorrido muerto mínimo; el capuchón no queda apretando el botón. |
| LED IR / receptor ↔ placa perforada | 0,3 mm | Van acostados apenas sobre la placa. |
| ESP32 ↔ funda del cable USB-C | 0,45 mm | La funda entra hasta el conector. |
| Cargador ↔ placa de botones | 0,59 mm (en X) | |
| ESP32 ↔ OLED | 2,2 mm (1,3") / 1,8 mm (2,42") | |
| RC522 ↔ soldaduras de la placa | 3,5 mm | |
| Batería ↔ soldaduras | 2,0 mm | |
| Buzzer ↔ tapa | 3,9 mm (1,3") | |
| **Buzzer ↔ OLED 2,42"** | **0,3 mm** | Justo. Si conseguís un buzzer de 8,5 mm de alto, mejor. |
| LED RGB ↔ OLED/buzzer/placa de botones (2,42") | 0,4 mm | |

![Corte longitudinal](png/planos/P1_seccion_longitudinal.png)

---

## 11. Qué medir con calibre

Medí tus piezas reales y corregí el valor en `parametros.scad` **antes** de imprimir lo definitivo.
Todo lo demás se recalcula solo. Después corré `./verificar.sh` para confirmar que no hay choques.

| Qué medir | Cómo | Variable | Valor actual |
|---|---|---|---|
| **Holgura** (después de la prueba de tapa) | Si los capuchones bailan → bajar; si traban → subir | `holgura` | 0,3 |
| RC522: largo × ancho × alto | Alto con componentes, **sin** pines | `rc_x`, `rc_y`, `rc_z` | 60 × 40 × 3,5 |
| Batería: largo × ancho × espesor | Espesor con la doble faz puesta | `bat_x`, `bat_y`, `bat_z` | 35 × 30 × 5 |
| Interruptor: cuerpo | Profundidad (hacia adentro) × largo × alto | `sw_x`, `sw_y`, `sw_z` | 5 × 10 × 5 |
| Interruptor: palanca | Ancho, alto y recorrido de punta a punta | `sw_palanca_y`, `sw_palanca_z`, `sw_carrera` | 2 × 2, carrera 3 |
| Placa perforada | Largo × ancho × espesor | `pp_x`, `pp_y`, `pp_esp` | 100 × 42 × 1,6 |
| ESP32: PCB | Largo × ancho | `esp_x`, `esp_y` | 55 × 28 |
| ESP32: alturas | Altura total sobre la perforada; altura de la cara de abajo del PCB sobre la perforada | `esp_alto`, `esp_pcb_z` | 8; 2,5 |
| ESP32: USB-C | Ancho × alto del conector y cuánto sobresale del PCB | `usbc_ancho`, `usbc_alto`, `usbc_vuela` | 9 × 3,3; 0,5 |
| **Funda de TU cable USB-C** | Ancho × alto de la parte plástica | `usbc_ficha_ancho`, `usbc_ficha_alto` | 12,5 × 7 |
| Cargador | Ancho (lado del conector) × largo × espesor PCB × alto total | `carga_x`, `carga_y`, `carga_pcb`, `carga_alto` | 17 × 25 × 1,2 × 5 |
| Micro-USB del cargador | Ancho × alto y cuánto sobresale | `musb_ancho`, `musb_alto`, `musb_vuela` | 7,6 × 2,8; 0,6 |
| **Funda de TU cable micro-USB** | Ancho (y alto) | `musb_ficha_ancho`, `musb_ficha_alto` | 11 × 7 |
| Buzzer | Diámetro × alto | `buz_d`, `buz_h` | 12 × 9,5 |
| LED IR | Diámetro y largo del cuerpo | `irled_d`, `irled_largo` | 5; 8,6 |
| Receptor IR | Ancho × alto de la cara que mira afuera × profundidad | `irrx_ancho`, `irrx_alto`, `irrx_prof` | 6 × 5 × 6 |
| Tira GPIO acodada | Largo del cuerpo hacia adentro y alto del plástico | `gpio_prof`, `gpio_cuerpo` | 8,5; 2,54 |
| OLED 1,3": PCB | Ancho × alto del módulo | `o13_mod` | 35 × 33 |
| OLED 1,3": alto total | Vidrio + PCB + componentes de atrás | `o13_alto` | 4 |
| OLED 1,3": vidrio | Tamaño, espesor y desplazamiento de su centro respecto del centro del PCB | `o13_vidrio`, `o13_vidrio_h`, `o13_vidrio_d` | 34,5 × 23; 1,6; (0 ; −2,5) |
| **OLED 1,3": zona visible** | Rectángulo de píxeles encendidos y su desplazamiento | `o13_vis`, `o13_vis_d` | 29,5 × 15; (0 ; −1) |
| OLED 1,3": agujeros de montaje | Separación entre centros y diámetro (sólo si usás `oled_pernos`) | `o13_agujeros`, `o13_agujero_d` | 30,4 × 28,5; Ø2 |
| OLED 2,42" (si la usás) | Lo mismo que la 1,3" | `o24_*` | ver archivo |
| Pulsadores | Lado del cuerpo y **alto total** (placa → punta del botón) | `puls_lado`, `puls_alto` | 6; 5 |
| Placa de botones | Espesor | `pb_esp` | 1,6 |
| LED RGB | Diámetro, alto total y pestañita | `led_d`, `led_alto`, `led_ala_d` | 5; 8,6; 5,8 |
| Tornillos M3 | Diámetro y alto de la cabeza | `cabeza_d`, `cabeza_alto` | 6 (alojamiento); 3 |
| Insertos M3 | Agujero que pide el fabricante y largo del inserto + 0,5 | `inserto_d`, `inserto_prof` | 4,0; 6 |

Consejos: la **zona visible** del OLED se mide mejor con la pantalla prendida mostrando un rectángulo
lleno. Si el vidrio no está centrado en el PCB, el desplazamiento `_vidrio_d` es lo que más importa para que la
ventana coincida.

---

## 12. Cambios respecto del pedido original (y por qué)

| Pedido | Cómo quedó | Motivo |
|---|---|---|
| USB-C del ESP32 en la pared **trasera** | En la pared **izquierda** (lado pantalla) | El ESP32 mide 55 mm de largo y el interior tiene 46 mm de ancho: no entra atravesado. Acostado a lo largo, su USB-C apunta a la izquierda. |
| Micro-USB del cargador en "una pared lateral" | Pared **trasera** (X 67,5) | La pared derecha está ocupada abajo por el interruptor y el lanyard, y arriba por la placa de botones. |
| Placa perforada 100 × 42 | Igual, con **2 muescas** de 6,5 × 4,8 en las esquinas izquierdas | Va pegada a la pared izquierda para que el USB-C llegue; las columnas de los tornillos caen en esas esquinas. |
| Sonido del buzzer en tapa o pared | Tapa con la 1,3"; pared frontal con la 2,42" | Con la 2,42" el buzzer queda debajo de la pantalla. |
| Tubo del LED RGB | Sólo con la 1,3" | Con la 2,42" no hay lugar entre la pantalla y la placa de botones. |

---

## 13. Variante pantalla 2,42"

Poné `pantalla = "2.42"` (o `PANTALLA=2.42 ./generar.sh`). Cambia sólo la tapa: ventana 55,6 × 28,1, cruceta
1 mm más a la derecha, LED RGB en X 74,3, sin agujeros de sonido en la tapa (pasan a la pared frontal de la base)
y 2 pisadores en lugar de 3. Las piezas internas de abajo no se mueven. Medidas exteriores iguales.

![Variante 2,42"](png/variante_242/09_vista_arriba.png)

---

## 14. Imágenes generadas

| Archivo | Vista |
|---|---|
| `png/01_base_iso.png` / `02_base_abajo.png` | Base desde arriba y desde abajo |
| `png/03_tapa_iso.png` / `04_tapa_abajo.png` | Tapa desde arriba y por dentro |
| `png/05_ensamble_cerrado.png` | Ensamble cerrado |
| `png/06_ensamble_explotado.png` | Ensamble explotado (base, internos, placa de botones, tapa, capuchones, tornillos) |
| `png/07_ensamble_transparente.png` | Carcasa transparente con las piezas internas |
| `png/08_interior_sin_tapa.png` | Interior sin la tapa |
| `png/09…13_vista_*.png` | Vistas ortogonales: arriba, frente, costado derecho, costado izquierdo, trasera |
| `png/14_distribucion_arriba.png` | Distribución de las piezas vista desde arriba |
| `png/15_capuchones.png` | Placa de capuchones |
| `png/planos/P1…P3` | Cortes: longitudinal, por la pantalla, por la cruceta (con alturas) |
| `png/planos/P4_planta_tapa.png` | Planta de la tapa acotada |
| `png/planos/P5…P8` | Alzados de las paredes trasera, frontal, izquierda y derecha con cada recorte acotado |

![Explotado](png/06_ensamble_explotado.png)

---

## 15. Qué imprimir primero

1. **Prueba de tapa** (`stl/tapa.stl` + `stl/capuchones.stl`). Revisá que:
   - la ventana coincida con la zona visible de **tu** OLED (prendela mostrando un rectángulo lleno),
   - el módulo entre justo entre las escuadras y el vidrio en su bolsillo,
   - los capuchones bajen sin trabarse y no bailen (si no: ajustá `holgura`),
   - con la placa de botones atornillada, cada capuchón haga "clic" sin quedar apretado.
2. Corregí `parametros.scad` con lo que midas (sección 11), regenerá y corré `./verificar.sh`.
3. Recién ahí imprimí la **base** (la pieza más larga) y una tapa nueva si cambiaste algo.
