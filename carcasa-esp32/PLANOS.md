# Carcasa para gadget ESP32 — planos y guía de armado

Carcasa imprimible en 3D, 100 % paramétrica (OpenSCAD), para un gadget de bolsillo con ESP32,
lector RFID RC522, GPS GY-NEO6MV2, lector microSD, pantalla OLED de 2,42" (o de 1,3"), cruz de 5 botones
de 12 mm + "Volver", infrarrojo, buzzer, LED, motor vibrador opcional y batería LiPo 102050 con módulo powerbank.
Diseño propio, sin logos ni marcas.

![Ensamble cerrado](png/05_ensamble_cerrado.png)

---

## 1. Archivos

| Archivo | Qué es |
|---|---|
| `parametros.scad` | **Todas** las medidas (mm), comentadas. Es el único archivo que tenés que tocar. Las líneas `[MEDIR]` son las que conviene tomar con calibre. |
| `comun.scad` | Formas compartidas (contorno redondeado, recortes de las paredes). |
| `base.scad` | Pieza inferior: piso, paredes, pies con tuerca, pestañas y postes de la placa perforada, corral de batería, pedestal del powerbank, postes de la microSD, cuna del interruptor, aro del vibrador, pasador de correa. |
| `tapa.scad` | Pieza superior: ventana de la pantalla, agujeros de los botones, LED, escuadras de la pantalla y de la antena GPS, reborde de encastre, postes de la placa de botones, pisadores. |
| `capuchones.scad` | Los 6 capuchones redondos de 12 mm (4 direcciones, OK, Volver) listos para imprimir. |
| `ensamble.scad` | Ensamble con las piezas internas como bloques de colores, vistas, informe de choques. |
| `planos.scad` | Planos 2D acotados (cortes, planta de la tapa, alzado de cada pared, cierre). |
| `generar.sh` | Exporta STL y PNG por línea de comandos. |
| `verificar.sh` | Informe de choques + 7 intersecciones geométricas reales (CGAL). |
| `herramientas/componentes_stl.py` | Analiza el resultado de las intersecciones (separa contactos de volumen 0 de choques reales). |
| `herramientas/recortar_png.py` | Recorta los planos al dibujo y avisa si algo quedó cortado por la cámara. |
| `web/` | Página para ver todo desde el celular (modelo 3D que se gira y se explota, vistas, planos y esta guía). `python3 web/construir.py` arma `web/sitio/` después de correr `generar.sh` para las dos pantallas. |
| `stl/` | `base.stl`, `tapa.stl`, `capuchones.stl` con la pantalla **2,42"** (la de por defecto). `stl/variante_13/`: los mismos para la 1,3". |
| `png/` | Vistas 3D y planos (`png/planos/`) con la 2,42". `png/variante_13/`: lo mismo para la 1,3". |

Regenerar todo:

```bash
./generar.sh                  # STL + PNG con la pantalla de parametros.scad (2,42" -> stl/ y png/)
PANTALLA=1.3 ./generar.sh     # variante 1,3" (en stl/variante_13 y png/variante_13)
./generar.sh planos           # sólo los planos 2D
./verificar.sh                # chequeo de choques  (PANTALLA=1.3 ./verificar.sh para la otra)
```

Para un solo STL desde OpenSCAD: abrí `base.scad`, `tapa.scad` o `capuchones.scad`, F6 y *Export STL*.
La pantalla se elige en `parametros.scad`: `pantalla = "2.42";` (por defecto) o `"1.3"`. La tapa se reacomoda sola.

---

## 2. Sistema de coordenadas

Mirando el aparato desde arriba, con la pantalla a la izquierda y la cruz a la derecha:

```
                      FRONTAL (Y = 60)  ← apunta lejos de vos: infrarrojo + sonido del buzzer
        ┌──────────────────────────────────────────────────────────────────┐
        │ ┌─────────────────┐ ┌─────────┐               ▲                  │
IZQUIER-│ │                 │ │ antena  │           ◄   ●   ►              │ DERECHA (X = 138)
DA      │ │   PANTALLA      │ │  GPS    │               ▼                  │ ranura microSD
(X = 0) │ │   OLED 2,42"    │ └─────────┘                      ↶ Volver    │ + interruptor
USB-C   │ └─────────────────┘   • LED                                      │
        └──────────────────────────────────────────────────────────────────┘
                      TRASERA (Y = 0)  ← queda hacia vos: carga + LED de carga + GPIO + correa
```

- Origen `[0,0,0]` = esquina **exterior** trasera-izquierda-inferior.
- Z = 0 es la cara de abajo de la base; Z = 33,5 la cara de arriba de la tapa.
- Todas las cotas de este documento están en ese sistema (salvo donde dice "relativo a…").

---

## 3. Medidas exteriores

| Medida | Valor | Variable |
|---|---|---|
| Largo (X) | **138 mm** (140 con la palanca del interruptor) | `largo` |
| Ancho (Y) | **60 mm** | `ancho` |
| Alto total cerrado (Z) | **33,5 mm** sin capuchones / **35 mm** con los capuchones (asoman 1,5) | `alto` |
| Alto de la base | 28,5 mm (la unión queda en Z = 28,5) | `alto - tapa_alto` |
| Alto de la tapa | 5 mm (placa de 2,4 + faldón) + reborde de 2,5 que entra en la base | `tapa_alto`, `reborde_alto` |
| Radio de esquinas (vista en planta) | 8 mm | `radio_esq` |
| Paredes laterales | 2,0 mm | `pared` |
| Piso (fino para que lea el RFID) | 1,6 mm | `piso` |
| Placa de la tapa | 2,4 mm | `tapa_esp` |
| Espacio interior útil | 134 × 56 mm, 29,5 mm de alto (piso a cara interior de la tapa) | — |
| Holgura general de encastres | 0,3 mm por lado | `holgura` |

Pedido: máximo ~140 × 60 × 34. Entra.

---

## 4. Tabla de posiciones

![Distribución vista desde arriba](png/14_distribucion_arriba.png)

### Todas las piezas (X, Y, Z en mm)

| Pieza | X | Y | Z | Dónde y cómo |
|---|---|---|---|---|
| RC522 (60 × 40) | 4,5 – 64,5 | 10 – 50 | 1,6 – 5,1 | Piso, a la izquierda, antena hacia abajo. Topes impresos en 3 lados + doble faz. **Sin pines**: cables soldados. |
| LiPo 102050 (50 × 20 × 10) | 65,5 – 115,5 | 37 – 57 | 1,6 – 11,6 | Piso, al lado del RC522, contra la pared frontal, con **1 mm de aire alrededor**. Doble faz. Corral de 2,5 mm atrás y a la derecha; a la izquierda la ubica el RC522 y adelante la pared. |
| Powerbank 5 V 1 A (20 × 30 × 8) | 66 – 86 | 3,1 – 33,1 | 3,1 – 11,1 | Piso, sobre un pedestal de 1,5 mm, conector de carga contra la pared **trasera** (X 76). Doble faz. |
| Lector microSD Catalex (42 × 24) | 93,5 – 135,5 | 10 – 34 | 4,1 – 8,2 | Sobre 4 postes de 2,5 mm (agujeros en (96 ; 12,5) (96 ; 31,5) (133 ; 12,5) (133 ; 31,5)), con tornillos M2. Ranura de la tarjeta contra la pared **derecha**. |
| Tarjeta microSD | sale por X 138 | 16,5 – 27,5 | 6,7 | Se saca por la ranura de la pared derecha **sin abrir la carcasa**. |
| Interruptor (8,6 × 3,5 × 4 + palanca 4) | 132,5 – 136 | 38 – 46,6 | 3,1 – 7,1 | En una cuna contra la pared derecha; la palanca asoma 2 mm por la ranura. |
| Motor vibrador Ø10 × 3 (opcional) | centro 124,3 | centro 42 | 1,6 – 4,6 | Aro de 1,2 mm en el piso + doble faz. `vibrador = false` lo saca. |
| Pies de las columnas + tuercas M3 | (8 ; 5,3) (130 ; 5,3) (8 ; 54,7) (130 ; 54,7) | | tuerca 2,5 – 4,9, pie hasta 6,5 | Ver sección 6. |
| Placa perforada (100 × 42) | 2,3 – 102,3 | 9 – 51 | 14,1 – 15,7 | Apoya en 5 pestañas de las paredes y en 2 postes del piso. Arriba la aprietan 2 pisadores de la tapa. |
| ESP32 DevKit (55 × 28) | 2,5 – 58 | 10 – 38 | 15,7 – 23,7 | Sobre la placa perforada, USB-C hacia la pared **izquierda**. |
| GPS GY-NEO6MV2 (placa 25 × 35) | 59 – 84 | 11,5 – 46,5 | 15,7 – 20,7 | Sobre la placa perforada, al lado del ESP32. Doble faz. |
| Buzzer Ø12 | centro 20 | centro 44,5 | 15,7 – 25,2 | Sobre la placa perforada, debajo de la pantalla. Suena por la pared frontal. |
| LED IR Ø5 / receptor IR | centro 50 / 38 | punta en 57,7 | 16 – 21 | Acostados sobre la placa perforada, mirando a la pared frontal. |
| Tira hembra GPIO 1 × 8 acodada | 79,8 – 100,2 | 2,5 – 11 | 15,7 – 18,2 | Borde trasero de la placa perforada; la boca queda en la ranura de la pared trasera. |
| OLED 2,42" (61,5 × 39,5) | 3,8 – 65,3 | 10,25 – 49,75 | 27,5 – 32,3 | Contra la tapa, entre escuadras; el vidrio entra 1,2 mm en un bolsillo. |
| OLED 1,3" (35 × 33), si usás esa | 17,05 – 52,05 | 13,5 – 46,5 | 27,9 – 31,9 | En el mismo centro (34,55 ; 30); el vidrio entra 0,8 mm. |
| **Antena GPS (25 × 25 × 8)** | **66,6 – 91,6** | **31,2 – 56,2** | **23,1 – 31,1** | Pegada con doble faz contra la cara interior de la tapa, **mirando hacia arriba**. Arriba sólo tiene los 2,4 mm de plástico de la tapa. **No queda debajo de la pantalla** (que termina en X 65,3). Escuadras de 0,8 × 1,5 en las esquinas. Debajo queda un hueco de 8 × 8 × 2 para el cable. |
| LED 3 mm | centro 70 | centro 20 | 29,2 – 34,5 | Agujero de 3,2 mm en la tapa al lado de la pantalla; asoma 1 mm. Un tubito de 0,9 mm hace tope a su pestañita. |
| Placa de botones (42 × 46) | 92 – 134 | 7,74 – 53,75 | 20,8 – 22,4 | Atornillada a 3 postes de la tapa. |
| Pulsadores 12 × 12 × 7,3 | ver abajo | | 22,4 – 29,7 | Soldados en la placa de botones, mirando a la tapa. |
| Capuchones Ø12 | ver abajo | | pestaña 29,9 – 31,1, tope 35,0 | Asoman 1,5 mm de la tapa. |

### Botones

| Botón | Centro (X ; Y) | Agujero en la tapa | Pulsador en la placa |
|---|---|---|---|
| OK (centro de la cruz) | 113 ; 32 | Ø12,6 | patas hacia los costados (giro 0°) |
| Arriba | 113 ; 46 | Ø12,6 | girado 90° |
| Abajo | 113 ; 18 | Ø12,6 | girado 90° |
| Izquierda | 99 ; 32 | Ø12,6 | girado 90° |
| Derecha | 127 ; 32 | Ø12,6 | girado 90° |
| Volver (aparte) | 126,97 ; 15,49 | Ø12,6 | girado 90° |

Las direcciones están a **14 mm** del centro de la cruz: entre capuchones quedan 2 mm, y entre Volver y Abajo 2,2 mm.

### Alturas (Z)

| Nivel | Z (mm) |
|---|---|
| Cara interior del piso | 1,6 |
| Tuerca M3 en su alojamiento | 2,5 – 4,9 |
| Tope de los pies (apoya el primer separador) | 6,5 |
| Ranura de la microSD (centro) | 6,7 |
| Tope de la batería / del powerbank | 11,6 / 11,1 |
| Soldaduras bajo la placa perforada (máx. 2 mm) | 12,1 – 14,1 |
| Placa perforada principal | 14,1 – 15,7 |
| Tope del GPS | 20,7 |
| Placa de botones (cuelga de la tapa) | 20,8 – 22,4 (patas hasta 18,8) |
| Antena GPS | 23,1 – 31,1 |
| Tope del ESP32 | 23,7 |
| Unión base/tapa | 28,5 |
| OLED 2,42" | 27,5 – 32,3 |
| Cara interior de la tapa | 31,1 |
| Cara exterior de la tapa | 33,5 |
| Tope de los capuchones | 35,0 |

---

## 5. Recortes y agujeros

### Paredes de la base (medidas del hueco, ya con holgura)

| Recorte | Pared | Centro | Tamaño | Notas |
|---|---|---|---|---|
| USB-C del ESP32 | **Izquierda** (X = 0) | Y 24 · Z 21,45 | 13,1 × 7,6 (radio 1,8) | Deja pasar la funda del cable, no sólo el conector. |
| **Entrada de carga del powerbank** | **Trasera** (Y = 0) | X 76 · Z 5,7 | 11,6 × 7,6 (radio 1,8) | Ídem. Si tu módulo tiene USB-C, cambiá `pb_con_*` y `pb_ficha_*`. |
| **Agujerito del LED de carga** | **Trasera** | X 85 · Z 5,1 | Ø2 | A 9 mm del conector: corregí `pb_led_dx` y `pb_led_dz` con tu módulo. |
| Expansión GPIO (8 pines) | **Trasera** | X 90 · Z 17 | 20,9 × 3,1 | `gpio_on = false` la cierra; `gpio_pines` = 6 a 8. |
| Correa (2 agujeros unidos por un túnel en U) | **Trasera** | X 113 y 119 · Z 5 | Ø3,2 | Dentro de un bloque macizo de 13 × 6,5. |
| **Ranura de la microSD** | **Derecha** (X = 138) | Y 22 · Z 6,7 | 13 × 3 | Con un rebaje exterior de 18 × 8 × 0,8 para la uña. |
| Ranura del interruptor | **Derecha** | Y 42,3 · Z 5,1 | 4,1 × 2,1 | Ancho = palanca 1,5 + carrera 2 + holgura. |
| LED infrarrojo | **Frontal** (Y = 60) | X 50 · Z 18,5 | Ø5,6 | |
| Receptor infrarrojo | **Frontal** | X 38 · Z 18,5 | 6,6 × 5,6 | |
| Sonido del buzzer | **Frontal** | X 14,8 – 25,2 (5 ranuras cada 2,6) · Z 20,9 | 1,2 × 6 c/u | |
| Alojamientos de tuerca M3 | Piso (se entra **desde abajo**) | las 4 esquinas | hexágono de 5,8 entre caras × 4,9 de alto + agujero Ø3,4 | Ver sección 6. |
| Grabado decorativo | Piso (cara de abajo) | zona del RC522 | 0,4 de profundidad | Marca dónde apoyar la tarjeta RFID. |

El **reborde** de la tapa tiene muescas en esos mismos lugares y en las 4 columnas.

### Tapa (pantalla 2,42", por defecto)

| Recorte | Centro (X ; Y) | Tamaño |
|---|---|---|
| Ventana de la pantalla | 34,55 ; 29 | 56,6 × 29,1 por dentro, chaflán de 1 mm hacia afuera (área activa 55 × 27,5 + margen) |
| Bolsillo del vidrio (cara interior) | 34,55 ; 30 | 61,1 × 40,0 × 1,2 de profundidad (en Y cubre todo el PCB) |
| 5 botones de la cruz | ver tabla de botones | **Ø12,6** |
| Volver | 126,97 ; 15,49 | **Ø12,6** |
| Muesca antigiro de cada capuchón | en el borde del agujero, del lado de la flecha (Volver: a la derecha) | 2,2 de ancho, sólo por dentro (quedan 0,8 mm de tapa arriba: no se ve) |
| LED 3 mm | 70 ; 20 | **Ø3,2** + tubito de 0,9 mm por dentro |
| Tornillos (4) | 8 ; 5,3 · 130 ; 5,3 · 8 ; 54,7 · 130 ; 54,7 | **Pasante Ø3,4 + rebaje para la cabeza Ø6 × 3** (con 1 capa de puente: imprime sin soportes) |
| Postes de la placa de botones | 100 ; 45 · 126 ; 45 · 100 ; 19 | Ø5 con piloto Ø1,6 para M2 |
| Escuadras de la antena GPS | esquinas de X 66,6 – 91,6 · Y 31,2 – 56,2 | 0,8 de espesor × 1,5 de alto |
| Pisadores | 88 ; 14,5 · 88 ; 25 | Ø3,5, bajan hasta la placa perforada |
| Grabados | aro alrededor de la cruz + marco de pantalla | 0,6 de ancho × 0,4 de profundidad |

### Tapa (pantalla 1,3")

Igual que la 2,42", salvo la ventana (30,1 × 15,6 centrada en 34,55 ; 29), el bolsillo
(35,1 × 23,6 × 0,8 centrado en 34,55 ; 27,5) y las escuadras de la pantalla.

Planos acotados: `png/planos/P1…P9` (cortes longitudinal, por la pantalla y por la cruz; planta de la tapa;
alzado de cada pared; corte por las columnas del cierre).

![Planta de la tapa](png/planos/P4_planta_tapa.png)

---

## 6. Cierre: separadores M3 de nylon apilados

En cada esquina:

1. una **tuerca M3** en un alojamiento hexagonal del pie, metida **desde abajo**;
2. el **macho del primer separador** atraviesa el techo del alojamiento (1,6 mm) y se enrosca en la tuerca;
3. arriba se apilan los demás separadores (macho de uno en la hembra del otro) hasta la unión base/tapa (Z 28,5);
4. el **tornillo M3 × 6** entra desde arriba por el agujero de 3,4 de la tapa, con la cabeza en su rebaje, y rosca en la hembra del último separador.

### Qué apilar en cada columna

Las 4 columnas tienen la misma altura: del tope del pie (Z 6,5) a la unión (Z 28,5) hay **22 mm**.

| Columna | Posición (X ; Y) | Pila de abajo hacia arriba | Llega a |
|---|---|---|---|
| Trasera-izquierda | 8 ; 5,3 | tuerca → **12 mm** → **10 mm** → tornillo M3 × 6 | Z 6,5 → 18,5 → **28,5** |
| Trasera-derecha | 130 ; 5,3 | tuerca → **12 mm** → **10 mm** → tornillo M3 × 6 | ídem |
| Frontal-izquierda | 8 ; 54,7 | tuerca → **12 mm** → **10 mm** → tornillo M3 × 6 | ídem |
| Frontal-derecha | 130 ; 54,7 | tuerca → **12 mm** → **10 mm** → tornillo M3 × 6 | ídem |

Total: **4 de 12 mm + 4 de 10 mm**, 4 tuercas y 4 tornillos M3 × 6.

Si te faltan de 12 o de 10, estas pilas también suman 22 mm y **no hay que cambiar nada**:

| Pila | Suma |
|---|---|
| 12 + 10 (recomendada: menos uniones) | 22 |
| 6 + 6 + 10 | 22 |
| 6 + 8 + 8 | 22 |

Con otra suma (por ejemplo un solo separador de 20, o 12 + 8) poné la pila en `pila = [ ... ];` y regenerá:
el pie se alarga solo para llenar la diferencia. Sirve cualquier suma **de 15 a 22 mm**. Con más de 22 el macho
asoma por abajo de la base, y con menos de 15 el pie llega a la placa perforada. El informe de `./verificar.sh`
avisa en los dos casos y lista las otras combinaciones de tus largos (`sep_disponibles`) que suman lo mismo.

Medidas que cuentan:
- **Tornillo M3 × 6:** con la cabeza apoyada en el rebaje (Z 30,5) atraviesa 2 mm de tapa y **entra 4 mm** en el separador de arriba.
- **Macho del primer separador (6 mm):** atraviesa el techo y la tuerca y termina 0,5 mm antes del fondo, así que no asoma.
- **Separadores:** el informe asume hexágono de 5 mm entre caras (`sep_hex`). Si los tuyos son de 5,5, cambialo.
- **Tuerca:** el alojamiento es de 5,8 entre caras (tuerca de 5,5 + 0,15 de juego por lado).

![Corte por las columnas del cierre](png/planos/P9_seccion_columnas.png)

---

## 7. Piezas impresas

| Pieza | Cantidad | STL | Orientación en la cama |
|---|---|---|---|
| Base | 1 | `stl/base.stl` | **Piso contra la cama** (como sale). |
| Tapa | 1 | `stl/tapa.stl` | **Boca abajo**: la cara lisa de arriba contra la cama. El STL viene en posición de uso: dalo vuelta 180° en el laminador. |
| Capuchones de dirección | 4 | `stl/capuchones.stl` (los 6 juntos) | Pestaña contra la cama (como salen). |
| Capuchón OK | 1 | ídem | ídem |
| Capuchón Volver | 1 | ídem | ídem |

Los pies, pestañas, postes, pisadores, escuadras, corral, cuna y aro **vienen impresos** con la base o la tapa.
Con la pantalla de 1,3" usá los STL de `stl/variante_13/` (cambia sólo la tapa; la base y los capuchones son iguales).

## 8. Ferretería y componentes

| Ítem | Cant. | Detalle |
|---|---|---|
| Separador M3 de nylon macho-hembra, **12 mm** | 4 | Hexágono de 5 mm. Ver sección 6 para otras combinaciones. |
| Separador M3 de nylon macho-hembra, **10 mm** | 4 | |
| Tuerca M3 | 4 | 5,5 entre caras × 2,4 de espesor. |
| Tornillo M3 × 6 | 4 | Cabeza de hasta Ø5,8 × 3 (Allen cilíndrica o Phillips). |
| Tornillo M2 autorroscante para plástico | 3 + 4 | 3 de **M2 × 6** para la placa de botones (piloto de 5 mm) y 4 de **M2 × 4** para la microSD (el poste tiene 2,5 mm). |
| Pulsador táctil 12 × 12 × 7,3 | 6 | El alto total (placa → punta del vástago) es `puls_alto`: si son de otro alto, cambialo y la placa de botones se reacomoda. |
| Placa perforada (paso 2,54) | 1 de 100 × 42 + 1 de 42 × 46 | La chica, para los botones. |
| LiPo 102050 (50 × 20 × 10) | 1 | Con protección. |
| Módulo powerbank 5 V 1 A | 1 | Carga la LiPo y entrega 5 V (por defecto 30 × 20 × 8: medilo). |
| GPS GY-NEO6MV2 + antena cerámica 25 × 25 | 1 | |
| Lector microSD tipo Catalex (5 V) | 1 | 42 × 24, 4 agujeros de montaje. |
| LED 3 mm + resistencia | 1 | |
| Motor vibrador tipo moneda Ø10 × 3 (opcional) | 1 | Manejalo con un transistor y un diodo, no directo desde un pin del ESP32. |
| Interruptor deslizante de mini consola | 1 | Por defecto 8,6 × 3,5 × 4 con palanca de 4: medilo. |
| Tira hembra acodada 1 × 8 | 1 | Puerto de expansión. |
| Cinta doble faz fina | — | RC522, batería, powerbank, GPS, antena, vibrador. |
| Pegamento termofusible o silicona neutra | — | OLED, LED, interruptor. |
| Pantalla OLED 2,42" SSD1309 128 × 64 | 1 | Módulo de **61,5 × 39,5 mm**, 7 pines SPI. Ver sección 14. |

---

## 9. Armado paso a paso

1. **Prueba de tapa** (ver sección 16): imprimí la tapa y los capuchones primero y probá la pantalla y los botones.
2. **Tuercas y separadores**: con la base boca abajo, meté una tuerca en cada hexágono de las esquinas (si se cae, una gotita
   de pegamento). Dala vuelta y enroscá en cada esquina el separador de **12 mm** desde adentro, a mano: es nylon, no lo pases de rosca.
   Arriba de cada uno enroscá el de **10 mm**.
3. **RC522**: soldá los cables directo a los pads (sin pines). Pegalo con doble faz contra el piso, a la izquierda, entre los topes, con la antena hacia abajo.
4. **Batería 102050**: doble faz, al lado del RC522 contra la pared frontal, dentro del corral; tiene 1 mm de aire alrededor.
5. **Powerbank**: doble faz sobre su pedestal, con la entrada de carga en el hueco de la pared trasera. Mirá que el LED de carga se vea por el agujerito.
6. **microSD**: atornillala a sus 4 postes (M2 × 4) con la ranura contra la pared derecha. Probá que la tarjeta entre y salga por la ranura con la uña.
7. **Interruptor** en su cuna de la pared derecha, con la palanca en la ranura, y una gota de pegamento. **Vibrador** (si lo usás) dentro de su aro, con doble faz.
8. **Placa perforada principal** (ya no lleva muescas: las columnas pasan por afuera):
   - ESP32 con el USB-C sobre el borde izquierdo de la placa. Relativo a la esquina trasera-izquierda de la placa, el PCB del ESP32 va en X 0,7 – 55,7 · Y 1 – 29.
   - GPS en X 56,7 – 81,7 · Y 2,5 – 37,5, con doble faz. Poné su conector de antena (u.FL) hacia el borde **trasero**: ahí arriba quedan unos 10 mm libres hasta la tapa.
   - Buzzer centrado en (17,7 ; 35,5).
   - LED IR y receptor acostados, mirando al borde frontal, centros en X 47,7 y 35,7. La punta queda 6,7 mm afuera del borde de la placa: dejales las patas largas.
   - Tira GPIO acodada en X 77,5 – 97,9, sobre el borde trasero; el cuerpo sobresale 6,5 mm hacia la pared.
   - Cortá todas las patas a ras por abajo (máx. 2 mm). Dejá **sin soldaduras** 3 mm en los bordes delantero y trasero (ahí apoyan las pestañas) y dos círculos de Ø5 centrados en (87,45 ; 9) y (87,45 ; 22): ahí apoyan los postes.
9. **Presentá la placa**: entrala inclinada, primero el lado izquierdo (USB-C en su hueco), y bajala hasta que apoye en las pestañas y los postes. La tira GPIO tiene que coincidir con su ranura. Hacé las conexiones a la batería, el powerbank, el interruptor, la microSD, el vibrador y el RC522.
10. **Tapa, OLED**: con la tapa boca abajo, meté el OLED entre las escuadras (vidrio dentro del bolsillo) y fijalo con 4 gotas. **Sin tira de pines**: quedan 3,8 mm hasta el ESP32, mejor cables soldados directo.
11. **Tapa, antena GPS**: pegala con doble faz contra la cara interior de la tapa, entre sus 4 escuadras, **con la cerámica mirando hacia la tapa** (hacia arriba cuando el aparato está cerrado). El cable sale por abajo, al centro.
12. **Tapa, LED 3 mm**: metelo desde adentro hasta que la pestañita haga tope en el tubito; la punta asoma 1 mm.
13. **Capuchones**: con la tapa boca abajo, poné los 6 capuchones en sus agujeros con el nervio del costado en su muesca (las flechas quedan derechas). La pestaña queda del lado de adentro y no deja que se caigan.
14. **Placa de botones** (42 × 46 mm, perforada). Relativo a su esquina trasera-izquierda:
    - OK en (21 ; 24,26), con las patas hacia los costados.
    - Arriba (21 ; 38,26), Abajo (21 ; 10,26), Izquierda (7 ; 24,26), Derecha (35 ; 24,26) y Volver (34,97 ; 7,75), todos **girados 90°** respecto del OK. Así quedan a **5½ agujeros** del OK (13,97 mm, prácticamente los 14 de la tapa) y Volver a 5½ agujeros a la derecha y 6½ hacia atrás.
    - Agujeros de Ø2,2 para los postes en (8 ; 37,26), (34 ; 37,26) y (8 ; 11,26).
    - Muescas de Ø7,4 centradas en (38 ; −2,44) y (38 ; 46,96), para que pasen las columnas.
    - La pata de Volver más cercana a la columna trasera-derecha cae justo en el borde de esa muesca: cortala. El pulsador funciona igual con las otras tres, porque las patas van unidas de a pares.
    - Usá la tapa con los capuchones puestos como plantilla para marcar los postes, y atornillala con 3 M2 sobre los capuchones.
15. **Cierre**: conectá los cables de la tapa (OLED, botones, LED, antena al GPS) al ESP32. Verificá que no quede ningún cable sobre el reborde ni sobre los separadores. Cerrá y poné los 4 M3 × 6 sin apretar de más.

---

## 10. Impresión

| Ajuste | Recomendado |
|---|---|
| Material | **PLA** para uso general. **PETG** si va a estar al sol o en el auto. **No uses** filamentos con metal o fibra de carbono: desafinan el RC522 y la antena GPS. |
| Boquilla | 0,4 mm |
| Altura de capa | **0,2 mm** (base y tapa). **0,12–0,16 mm** para los capuchones. Si cambiás la capa, poné el mismo valor en `capa`. |
| Perímetros | **3** |
| Capas superiores/inferiores | 5 / 5 (el piso de 1,6 queda macizo) |
| Relleno | **20–25 %** giroide o grilla |
| Soportes | **Ninguno.** Pestañas a 45°, rebajes de tornillo con capa "puente", alojamientos de tuerca abiertos hacia abajo, chaflanes en las caras que apoyan. |
| Adherencia | Sin brim (los chaflanes de 1,2 mm compensan la "pata de elefante"). |

Volumen macizo de cada pieza (sale de los STL) y peso aproximado en PLA (1,24 g/cm³; como las piezas son
de pared fina, con 3 perímetros y 20 % de relleno quedan cerca del valor macizo):

| Pieza | Volumen | PLA aprox. |
|---|---|---|
| Base | 36,7 cm³ | ~45 g |
| Tapa 2,42" | 17,6 cm³ | ~22 g |
| Tapa 1,3" | 21,3 cm³ | ~26 g |
| 6 capuchones | 3,7 cm³ | ~5 g |
| **Total (2,42")** | | **~72 g** |

---

## 11. Verificación de choques

`./verificar.sh` hace dos cosas, con las piezas internas modeladas como bloques con sus medidas reales:

1. **Informe por cajas** (consola): avisa de cada par de piezas que se tocan (`CHOQUE`) o que quedan a menos de 0,8 mm (`AJUSTADO`). También imprime las alturas y luces clave, la pila de separadores con sus alternativas, cuánto apoyan las pestañas bajo la placa, cuánta pestaña le queda a cada capuchón y si los pisadores caen sobre la placa.
2. **Intersecciones geométricas reales** (CGAL) entre: base ↔ internos, tapa ↔ internos, base ↔ tapa, tapa ↔ capuchones, base ↔ capuchones, capuchones entre sí, y tornillos/separadores/tuercas ↔ todo. Si la intersección tiene volumen 0 son sólo apoyos (por ejemplo, la placa sobre las pestañas).

**Resultado (las dos pantallas): 0 choques.** Los 7 cruces dan "OK".

Luces y ajustes a propósito:

| Par | Luz | Comentario |
|---|---|---|
| Pulsadores ↔ capuchones | 0,2 mm | Recorrido muerto mínimo; el capuchón no queda apretando el botón. |
| LED IR ↔ placa perforada | 0,3 mm | Va acostado apenas sobre la placa. |
| GPS ↔ hueco del cable de la antena | 0,4 mm | Del GPS a la antena hay 2,4 mm. |
| ESP32 ↔ funda del cable USB-C | 0,45 mm | La funda entra hasta el conector. |
| Batería ↔ soldaduras de la placa | 0,5 mm | Cortá las patas a ras sobre la batería. |
| GPS ↔ tira GPIO / ESP32 ↔ buzzer | 0,5 mm | |
| Antena GPS ↔ placa de botones | 0,4 mm en planta, 0,7 mm en Z | |
| Patas de Volver ↔ separador trasero-derecho | 0,55 mm | Por eso se corta la pata que cae en la muesca. |
| ESP32 ↔ OLED | 3,8 mm (2,42") | El OLED va sin tira de pines. |
| Buzzer ↔ OLED | 2,3 mm | |
| Pestaña de cada capuchón fuera del agujero | 0,4 – 0,5 mm en el peor lado | Las pestañas se recortan solas contra el vecino, la pared, la antena y los postes. |

![Corte longitudinal](png/planos/P1_seccion_longitudinal.png)

---

## 12. Qué medir con calibre

Medí tus piezas reales y corregí el valor en `parametros.scad` **antes** de imprimir lo definitivo.
Todo lo demás se recalcula solo. Después corré `./verificar.sh` para confirmar que no hay choques.

| Qué medir | Variable | Valor actual |
|---|---|---|
| **Holgura** (después de la prueba de tapa): si los capuchones bailan → bajar; si traban → subir | `holgura` | 0,3 |
| **Powerbank**: ancho (lado del conector) × largo × alto | `pb_x`, `pb_y`, `pb_z` | 20 × 30 × 8 |
| Powerbank: conector (ancho × alto, cuánto sobresale, altura del centro sobre la cara de abajo del PCB) | `pb_con_ancho`, `pb_con_alto`, `pb_con_vuela`, `pb_con_z` | 7,6 × 2,8; 0,6; 2,6 |
| Powerbank: funda de TU cable de carga | `pb_ficha_ancho`, `pb_ficha_alto` | 11 × 7 |
| **Powerbank: LED** (distancia en X desde el centro del conector y altura sobre la cara de abajo del PCB) | `pb_led_dx`, `pb_led_dz` | 9; 2 |
| **Interruptor**: cuerpo (profundidad × largo × alto) | `sw_x`, `sw_y`, `sw_z` | 3,5 × 8,6 × 4 |
| **Interruptor**: palanca (ancho, alto, largo y recorrido) | `sw_palanca_y`, `sw_palanca_z`, `sw_palanca_largo`, `sw_carrera` | 1,5 × 1,5, largo 4, carrera 2 |
| Batería: largo × ancho × espesor (con la doble faz) | `bat_x`, `bat_y`, `bat_z` | 50 × 20 × 10 |
| microSD: placa, alto de componentes, separación de agujeros, altura de la tarjeta sobre el PCB | `sd_x`, `sd_y`, `sd_comp`, `sd_agujeros`, `sd_ranura_z` | 42 × 24; 2,5; 37 × 19; 1 |
| GPS: placa y alto (con la cinta) | `gps_x`, `gps_y`, `gps_z` | 25 × 35 × 5 |
| Antena GPS | `ant_x`, `ant_y`, `ant_z` | 25 × 25 × 8 |
| Separadores: hexágono entre caras y largo del macho | `sep_hex`, `sep_macho` | 5; 6 |
| Tuerca M3: entre caras y espesor | `tuerca_hex`, `tuerca_alto` | 5,5; 2,4 |
| Tornillo M3: cabeza (alojamiento) | `cabeza_d`, `cabeza_alto` | 6; 3 |
| Pulsadores: lado, alto total y ancho con patas | `puls_lado`, `puls_alto`, `puls_huella` | 12; 7,3; 13,5 |
| LED 3 mm: alto total y pestañita | `led_alto`, `led_ala_d` | 5,3; 3,8 |
| Vibrador | `vib_d`, `vib_h` | 10 × 3 |
| RC522 | `rc_x`, `rc_y`, `rc_z` | 60 × 40 × 3,5 |
| Placa perforada | `pp_x`, `pp_y`, `pp_esp` | 100 × 42 × 1,6 |
| ESP32: PCB, alto total, altura del PCB sobre la perforada | `esp_x`, `esp_y`, `esp_alto`, `esp_pcb_z` | 55 × 28; 8; 2,5 |
| **Funda de TU cable USB-C** | `usbc_ficha_ancho`, `usbc_ficha_alto` | 12,5 × 7 |
| Buzzer | `buz_d`, `buz_h` | 12 × 9,5 |
| LED IR / receptor IR | `irled_d`, `irled_largo`, `irrx_*` | 5; 8,6 / 6 × 5 × 6 |
| Tira GPIO acodada | `gpio_prof`, `gpio_cuerpo` | 8,5; 2,54 |
| **OLED 2,42"**: PCB, alto total, vidrio, zona visible | `o24_mod`, `o24_alto`, `o24_vidrio`, `o24_vis`, `o24_vis_d` | 61,5 × 39,5; 4,8; 60,5 × 37; 56 × 28,5; (0 ; −1) |
| OLED 1,3" (si usás esa) | `o13_*` | 35 × 33; 4; vidrio 34,5 × 23 |

Consejo: la **zona visible** del OLED se mide mejor con la pantalla prendida mostrando un rectángulo
lleno. Lo que más importa para que la ventana coincida es `o24_vis_d`.

---

## 13. Decisiones de diseño (y por qué)

| Pedido | Cómo quedó | Motivo |
|---|---|---|
| Batería al lado del RFID con 1 mm de holgura | X 65,5 – 115,5, contra la pared frontal | La LiPo de 50 mm entra a lo largo; el RC522 hace de tope izquierdo y el corral de los otros dos. |
| Botones a 14 mm del centro | Tapa a 14 mm exactos; pulsadores de las direcciones girados 90° (13,97 mm) | En perforada de 2,54 los 14 mm no caen en la grilla; girándolos caen a 5½ agujeros. |
| Volver aparte | (126,97 ; 15,49), abajo a la derecha de la cruz | Cae justo en la grilla y deja 2,2 mm hasta Abajo. Más a la derecha no entra: el agujero se metería en el faldón de la tapa. |
| Antena GPS contra la tapa, sin metal encima y fuera de la pantalla | Entre la pantalla y la cruz, X 66,6 – 91,6 · Y 31,2 – 56,2 | Es el único lugar de 25 × 25 bajo la tapa que no está tapado por la pantalla ni por los botones. Se corrió 0,5 mm hacia la pantalla para que el capuchón de Izquierda tenga pestaña. |
| Placa GPS "donde mejor entre" | Sobre la placa perforada, al lado del ESP32 | Así queda debajo de la antena (cable corto) y no ocupa piso. |
| microSD accesible desde un lateral | Pared derecha, ranura a Z 6,7 | En el piso a la derecha hay lugar para los 42 mm del módulo. |
| Entrada de carga en un lateral | Pared trasera, X 76 | La derecha ya tiene la microSD y el interruptor. |
| Placa perforada 100 × 42 | Igual, **sin muescas** | Las columnas nuevas quedan por afuera de la placa. Con la caja más ancha las pestañas son más largas (se meten 3 mm bajo la placa). |
| Tamaño máximo ~140 × 60 × 34 | 138 × 60 × 33,5 | Entró sin agrandar más. |

---

## 14. Las dos pantallas

**Por defecto: OLED 2,42" SSD1309 128 × 64**, módulo de **61,5 × 39,5 mm**. Para la 1,3" poné `pantalla = "1.3"`
(o `PANTALLA=1.3 ./generar.sh`, que deja los STL en `stl/variante_13/`). Cambian la ventana, el bolsillo
del vidrio y las escuadras de la tapa; la base, los capuchones y todo lo demás quedan igual.

### Cómo comprar la 2,42"

- Buscá **"oled 2.42 ssd1309 128x64"** (o "oled 2.42 spi 7 pines"). Color de los píxeles a gusto: blanco, azul, amarillo o verde.
- Confirmá en la publicación o preguntale al vendedor: **módulo de 61,5 × 39,5 mm**, panel (vidrio) de 60,5 × 37,
  controlador **SSD1309**, 7 pines (GND, VCC, SCL, SDA, RES, DC, CS). Funciona con U8g2: `U8G2_SSD1309_128X64_NONAME2_F_4W_HW_SPI` (si la imagen sale corrida, probá `NONAME0`).
- **No sirve** un módulo de ~71 × 43 mm (es otra placa, más grande) ni una "pantalla 1.9 pulgadas 170 × 320 ST7789":
  esa es una TFT a color, de otro tamaño y con pin BLK de luz de fondo. Para esa haría falta otra tapa.
- Si te llega con otras medidas, cambiá `o24_mod` (y lo que midas de la sección 12) y corré `./verificar.sh`.

![Variante 1,3"](png/variante_13/09_vista_arriba.png)

---

## 15. Imágenes generadas

| Archivo | Vista |
|---|---|
| `png/01_base_iso.png` / `02_base_abajo.png` | Base desde arriba y desde abajo |
| `png/03_tapa_iso.png` / `04_tapa_abajo.png` | Tapa desde arriba y por dentro |
| `png/05_ensamble_cerrado.png` | Ensamble cerrado |
| `png/06_ensamble_explotado.png` | Ensamble explotado (tuercas, separadores, internos, placa de botones, tapa, capuchones, tornillos) |
| `png/07_ensamble_transparente.png` | Carcasa transparente con las piezas internas |
| `png/08_interior_sin_tapa.png` | Interior sin la tapa |
| `png/09…13_vista_*.png` | Vistas ortogonales: arriba, frente, costado derecho, costado izquierdo, trasera |
| `png/14_distribucion_arriba.png` | Distribución de las piezas vista desde arriba |
| `png/15_capuchones.png` | Placa de capuchones |
| `png/planos/P1…P3` | Cortes: longitudinal (por la ranura de la microSD), por la pantalla, por la cruz (con alturas) |
| `png/planos/P4_planta_tapa.png` | Planta de la tapa acotada (con la antena GPS marcada) |
| `png/planos/P5…P8` | Alzados de las paredes trasera, frontal, izquierda y derecha con cada recorte acotado |
| `png/planos/P9_seccion_columnas.png` | Corte por las columnas: tuerca, separadores y tornillo |
| `png/variante_13/…` | Las mismas imágenes y planos con la pantalla de 1,3" |

![Explotado](png/06_ensamble_explotado.png)

---

## 16. Qué imprimir primero

1. **Prueba de tapa** (`stl/tapa.stl` + `stl/capuchones.stl`). Revisá que:
   - la ventana coincida con la zona visible de **tu** OLED (prendela mostrando un rectángulo lleno),
   - el módulo entre justo entre las escuadras y el vidrio asiente en su bolsillo,
   - la antena GPS entre entre sus escuadras,
   - los capuchones bajen sin trabarse y no bailen (si no: ajustá `holgura`),
   - con la placa de botones atornillada, cada capuchón haga "clic" sin quedar apretado.
2. Medí el **powerbank** y el **interruptor**, corregí `parametros.scad` (sección 12), regenerá y corré `./verificar.sh`.
3. Recién ahí imprimí la **base** (la pieza más larga) y una tapa nueva si cambiaste algo.
