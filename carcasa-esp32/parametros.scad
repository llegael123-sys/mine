// =====================================================================
//  PARÁMETROS — Carcasa gadget ESP32 (estilo "multiherramienta de bolsillo")
//  Todas las medidas en milímetros.
//
//  SISTEMA DE COORDENADAS (mirando el aparato desde arriba):
//    X = largo  (0 = pared IZQUIERDA, lado pantalla; 120 = pared DERECHA, lado cruceta)
//    Y = ancho  (0 = pared TRASERA, la que queda hacia vos;
//                50 = pared FRONTAL, la que apunta lejos, donde va el infrarrojo)
//    Z = alto   (0 = cara de abajo de la base; 28 = cara de arriba de la tapa)
//  El origen [0,0,0] es la esquina exterior trasera-izquierda-inferior.
//
//  Las líneas marcadas con  [MEDIR]  son las que conviene tomar con calibre.
//  La sección "DERIVADOS" del final se calcula sola: no hace falta tocarla.
// =====================================================================

// ---------------------------------------------------------------------
// 0) CALIDAD DE RENDER
// ---------------------------------------------------------------------
$fn = 48;              // resolución de círculos (subila a 96 para el STL final si querés)
capa = 0.2;            // altura de capa de impresión (para los "puentes" de los avellanados)

// ---------------------------------------------------------------------
// 1) GENERALES
// ---------------------------------------------------------------------
holgura      = 0.3;    // juego POR LADO en encastres, ventanas y capuchones.
                       // Si los capuchones bailan, bajala a 0.2; si traban, subila a 0.4.
pantalla     = "2.42"; // "2.42" -> OLED 2,42" SSD1309 (módulo 61,5 x 39,5)  <- por defecto
                       // "1.3"  -> OLED 1,3" (módulo ~35x33); la tapa se reacomoda sola

// Medidas exteriores
largo        = 120;    // X
ancho        = 50;     // Y
alto         = 28;     // Z (base + tapa cerradas)

pared        = 2.0;    // espesor de paredes laterales
piso         = 1.6;    // espesor del piso (fino a propósito: el RC522 lee a través)
tapa_esp     = 2.4;    // espesor de la placa superior de la tapa
tapa_alto    = 5.0;    // alto total de la tapa (placa + faldón). La unión queda en Z = alto - tapa_alto

radio_esq    = 8;      // radio de las esquinas verticales (vista desde arriba)
chaflan_inf  = 1.2;    // chaflán del borde inferior de la base (imprime sin soportes)
chaflan_sup  = 1.2;    // chaflán del borde superior de la tapa (queda contra la cama)
chaflan_union= 0.6;    // chaflanes chicos en la línea de unión (forman una "V" decorativa)

// Reborde de encastre (lo lleva la tapa y entra dentro de la base)
reborde_esp  = 1.2;    // espesor del reborde
reborde_alto = 2.5;    // cuánto baja el reborde dentro de la base

// ---------------------------------------------------------------------
// 2) TORNILLOS M3 (4 unidades, en las esquinas)
// ---------------------------------------------------------------------
tornillo_tipo   = "inserto";   // "inserto"       -> inserto térmico M3 en la columna
                               // "autorroscante" -> el tornillo rosca directo en el plástico
col_d           = 7.0;   // diámetro de las columnas de la base
col_pos         = 5.0;   // distancia del centro de la columna a los bordes exteriores
paso_d          = 3.4;   // agujero pasante del tornillo en la tapa
cabeza_d        = 6.0;   // [MEDIR] diámetro de la cabeza (Allen DIN 912 M3 = 5.5)  -> alojamiento
cabeza_alto     = 3.0;   // [MEDIR] alto de la cabeza (DIN 912 M3 = 3.0)            -> profundidad del alojamiento
inserto_d       = 4.0;   // [MEDIR] agujero para el inserto (ver hoja del inserto; típico 4.0-4.2)
inserto_prof    = 6.0;   // [MEDIR] profundidad del agujero del inserto (largo inserto + 0.5)
autorrosca_d    = 2.5;   // agujero piloto para tornillo M3 autorroscante en PLA/PETG
autorrosca_prof = 9.0;
tornillo_largo  = 8;     // largo recomendado (se informa en el ensamble)

// ---------------------------------------------------------------------
// 3) CAPA DE ABAJO
// ---------------------------------------------------------------------
// Lector RFID RC522 (contra el piso, antena hacia abajo, a la izquierda)
rc_x   = 60;    // [MEDIR] largo de la placa
rc_y   = 40;    // [MEDIR] ancho de la placa
rc_z   = 3.5;   // [MEDIR] alto con componentes (SIN pines: soldá cables directo)
rc_x0  = 9.5;   // posición del borde izquierdo (deja pasar las columnas)

// Batería LiPo 503035 (a la derecha, con doble faz, dentro de un corral)
bat_x  = 35;    // [MEDIR] largo
bat_y  = 30;    // [MEDIR] ancho
bat_z  = 5.0;   // [MEDIR] espesor (con la cinta doble faz)
bat_x0 = 75.0;  // borde izquierdo de la batería
bat_corral_alto = 2.5;  // alto de las paredecitas que la traban
bat_corral_esp  = 1.2;

// Interruptor deslizante (en la pared DERECHA, abajo)
sw_x   = 5;     // [MEDIR] profundidad del cuerpo (eje X, hacia adentro)
sw_y   = 10;    // [MEDIR] largo del cuerpo (eje Y, a lo largo de la pared)
sw_z   = 5;     // [MEDIR] alto del cuerpo
sw_cy  = 16.5;  // centro del interruptor en Y
sw_pedestal = 1.5;  // escalón sobre el piso para que la ranura no quede tan abajo
sw_palanca_y = 2.0; // [MEDIR] ancho de la palanquita (en Y)
sw_palanca_z = 2.0; // [MEDIR] alto de la palanquita (en Z)
sw_carrera   = 3.0; // [MEDIR] recorrido de la palanquita de punta a punta

// ---------------------------------------------------------------------
// 4) CAPA DEL MEDIO
// ---------------------------------------------------------------------
// Placa perforada principal
pp_x    = 100;  // [MEDIR] largo
pp_y    = 42;   // [MEDIR] ancho
pp_esp  = 1.6;  // [MEDIR] espesor
pp_alto = 9.0;  // altura de la cara INFERIOR de la placa sobre el piso interior
pp_soldaduras = 2.0; // lo que sobresalen soldaduras y patas por debajo (cortalas a ras)

// Pestañas de apoyo en las paredes largas (con chaflán a 45°, sin soportes)
pestana_prof  = 4.0;            // cuánto salen de la pared
pestana_ancho = 6.0;            // largo de cada pestaña (en X)
pestana_x     = [18, 46, 74, 96]; // centros en X (paredes trasera y frontal)
guia_alto     = 1.4;            // nervio guía que centra la placa en Y (más bajo que su espesor)

// Separadores desde el piso (entre el RC522 y la batería)
sep_d   = 4.0;
sep_pos = [[72.25, 16], [72.25, 34]];

// ESP32 DevKit 38 pines (soldado sobre la placa perforada, USB-C hacia la pared IZQUIERDA)
esp_x     = 55;    // [MEDIR] largo del PCB
esp_y     = 28;    // [MEDIR] ancho del PCB
esp_alto  = 8.0;   // [MEDIR] alto total desde la cara de arriba de la placa perforada
esp_pcb_z = 2.5;   // [MEDIR] altura de la cara de abajo del PCB del ESP32 sobre la placa perforada
esp_pcb_esp = 1.6;
esp_gap   = 0.5;   // aire entre el borde USB del ESP32 y la pared interior
esp_cy    = 24;    // centro del ESP32 en Y
usbc_ancho  = 9.0; // [MEDIR] ancho del conector USB-C de la placa
usbc_alto   = 3.3; // [MEDIR] alto del conector
usbc_vuela  = 0.5; // [MEDIR] cuánto sobresale el conector del borde del PCB
usbc_ficha_ancho = 12.5; // [MEDIR] ancho de la funda plástica de TU cable USB-C
usbc_ficha_alto  = 7.0;  // [MEDIR] alto de la funda plástica de TU cable USB-C
radio_ficha      = 1.5;  // radio de las esquinas de las fundas de los cables

// Módulo de carga (TP4056 o similar) sobre la placa perforada, micro-USB hacia la pared TRASERA
carga_x   = 17;    // [MEDIR] ancho (en X, el lado del conector)
carga_y   = 25;    // [MEDIR] largo (en Y)
carga_pcb = 1.2;   // [MEDIR] espesor del PCB
carga_alto= 5.0;   // [MEDIR] alto total (PCB + componente más alto)
carga_cx  = 67.5;  // centro en X
carga_gap = 0.5;   // aire entre el conector y la pared interior
musb_ancho  = 7.6; // [MEDIR] ancho del micro-USB
musb_alto   = 2.8; // [MEDIR] alto del micro-USB
musb_vuela  = 0.6; // [MEDIR] cuánto sobresale del borde del PCB
musb_ficha_ancho = 11.0; // [MEDIR] funda plástica de TU cable micro-USB
musb_ficha_alto  = 7.0;

// Buzzer pasivo (sobre la placa perforada)
buz_d  = 12;    // [MEDIR] diámetro
buz_h  = 9.5;   // [MEDIR] alto
buz_pos_13  = [67.5, 36];  // centro (X,Y) con pantalla 1,3"
buz_pos_242 = [65.0, 38];  // centro (X,Y) con pantalla 2,42" (queda bajo la pantalla)
buz_agujero_d = 1.5;       // agujeritos de sonido
buz_agujero_paso = 2.3;

// Infrarrojo (en la pared FRONTAL, acostados sobre la placa perforada, mirando hacia afuera)
irled_d     = 5.0;  // [MEDIR] diámetro del LED IR
irled_largo = 8.6;  // [MEDIR] largo del cuerpo del LED
irled_cx    = 50;   // centro en X
irrx_ancho  = 6.0;  // [MEDIR] ancho del receptor (en X)
irrx_alto   = 5.0;  // [MEDIR] alto del receptor (en Z) — cara que mira hacia afuera
irrx_prof   = 6.0;  // [MEDIR] profundidad del receptor (en Y)
irrx_cx     = 38;   // centro en X
ir_gap      = 0.3;  // aire entre la punta del IR y la pared interior

// Puerto de expansión (tira hembra acodada de 1 fila, en la pared TRASERA)
gpio_on     = true; // true = se hace la ranura;  false = pared cerrada
gpio_pines  = 8;    // de 6 a 8
gpio_paso   = 2.54;
gpio_prof   = 8.5;  // [MEDIR] largo del cuerpo acodado (hacia adentro)
gpio_cuerpo = 2.54; // [MEDIR] alto del cuerpo plástico
gpio_cx     = 90;   // centro en X
gpio_gap    = 0.5;  // aire entre la tira y la pared interior

// ---------------------------------------------------------------------
// 5) BAJO LA TAPA
// ---------------------------------------------------------------------
// --- Pantalla OLED 1,3" 128x64 ---
o13_mod      = [35.0, 33.0];   // [MEDIR] PCB del módulo (X,Y)
o13_alto     = 4.0;            // [MEDIR] alto total: vidrio + PCB + componentes de atrás
o13_vidrio   = [34.5, 23.0];   // [MEDIR] tamaño del vidrio
o13_vidrio_h = 1.6;            // [MEDIR] espesor del vidrio
o13_vidrio_d = [0, -2.5];      // [MEDIR] desplazamiento del centro del vidrio respecto del centro del PCB
o13_vis      = [29.5, 15.0];   // [MEDIR] zona visible (píxeles)
o13_vis_d    = [0, -1.0];      // [MEDIR] desplazamiento del centro visible respecto del centro del PCB
                               //         (+Y = hacia los pines/arriba de la imagen)
o13_centro   = [30, 25];       // dónde va el centro del PCB en la tapa (X,Y)
o13_agujeros = [30.4, 28.5];   // [MEDIR] separación entre agujeros de montaje (si tiene)
o13_agujero_d= 2.0;            // [MEDIR] diámetro de esos agujeros

// --- Pantalla OLED 2,42" 128x64 SSD1309 (la de por defecto) ---
o24_mod      = [61.5, 39.5];   // [MEDIR] PCB del módulo (X,Y)
o24_alto     = 4.8;            // [MEDIR] alto total: vidrio + PCB + componentes de atrás
o24_vidrio   = [60.5, 37.0];   // [MEDIR] vidrio (el panel estándar de 2,42" mide 60,5 x 37,0)
o24_vidrio_h = 2.0;            // [MEDIR] espesor del vidrio (1,8 a 2,15 según el panel)
o24_vidrio_d = [0, 0];         // [MEDIR] desplazamiento del centro del vidrio respecto del centro del PCB
o24_bolsillo_juego = [0, 1.2]; // juego EXTRA por lado del bolsillo del vidrio: en Y cubre todo el PCB,
                               // así el vidrio asienta aunque no esté centrado en la placa
o24_vis      = [56.0, 28.5];   // [MEDIR] ventana: área activa 55,0 x 27,5 + 0,5 por lado de margen
                               //         (alrededor de los píxeles el panel es negro: 57 x 29,5)
o24_vis_d    = [0, -1.0];      // [MEDIR] desplazamiento del centro visible respecto del centro del PCB
o24_centro   = [40.5, 25];
o24_agujeros = [56.0, 34.0];   // [MEDIR] sólo se usan con oled_pernos = true
o24_agujero_d= 2.5;            // [MEDIR]

o13_bolsillo_juego = [0, 0];
o13_bolsillo  = 0.8;   // cuánto se mete el vidrio dentro del espesor de la tapa (1,3")
o24_bolsillo  = 1.2;   // ídem para 2,42" (módulo más grueso: gana lugar sobre el buzzer)
ventana_chaflan = 1.0; // chaflán exterior de la ventana (mejora el ángulo de visión)
oled_guia_alto = 3.0;  // escuadras que ubican el módulo
oled_pernos    = false;// true = pernos que entran en los agujeros del módulo
                       // (fijarlos con soldador = "remachado térmico"). Medí antes los agujeros.

// --- Pulsadores táctiles 6x6 en la placa de botones ---
puls_lado   = 6.0;   // [MEDIR] lado del cuerpo
puls_alto   = 5.0;   // [MEDIR] alto TOTAL desde la placa hasta la punta del botón (4.3 / 5 / 7 ...)
puls_patas  = 2.0;   // lo que sobresalen las patas debajo de la placa (cortalas)
puls_huella = 7.5;   // ancho con patas (para chequear choques)

pb_esp      = 1.6;   // [MEDIR] espesor de la placa de botones (perforada)
pb_margen   = 1.5;   // margen de placa alrededor de los pulsadores

// Cruceta (5 botones) y "Volver"
dpad_13   = [92, 25];  // centro de la cruceta con pantalla 1,3"
dpad_242  = [93, 25];  // centro de la cruceta con pantalla 2,42"
dpad_paso = 10.16;     // distancia centro-a-centro OK -> dirección (4 agujeros de perforada)
volver_rel= [14, -12]; // posición del botón Volver respecto del centro de la cruceta

ok_d      = 8.5;   // diámetro del capuchón OK
dir_r_int = 6.8;   // radio interior de los capuchones de dirección (arcos)
dir_r_ext = 14.5;  // radio exterior
dir_ang   = 56;    // ángulo que abarca cada arco (grados)
volver_d  = 7.0;   // diámetro del capuchón Volver
cap_redondeo  = 1.0;   // redondeo de las esquinas de los arcos
cap_pestana   = 1.0;   // cuánto sobresale la pestaña (anti-caída) bajo la tapa
cap_pestana_h = 1.2;   // espesor de la pestaña
cap_sobresale_dir = 2.0; // cuánto asoman sobre la tapa las direcciones (borde exterior)
cap_hundido_dir   = 0.6; // las direcciones bajan hacia el centro (efecto "plato")
cap_sobresale_ok  = 1.4;
cap_sobresale_vol = 1.4;
tecla_juego   = 0.2;   // aire entre pestaña y botón en reposo

// Postes que sostienen la placa de botones (relativos al centro de la cruceta)
pb_postes   = [[-10, 10], [10, 10], [-10, -10]];
pb_poste_d  = 5.0;
pb_poste_agujero = 1.6; // piloto para tornillo M2 autorroscante

// --- LED RGB 5 mm ---
led_d      = 5.0;   // [MEDIR]
led_alto   = 8.6;   // [MEDIR] alto total con la pestañita
led_ala_d  = 5.8;   // [MEDIR] diámetro de la pestañita de abajo
led_ala_h  = 1.0;
led_sobresale = 0.0;   // cuánto asoma la punta sobre la tapa
led_pos_13  = [54, 42];
led_pos_242 = [74.3, 42];

// --- Pisadores: dedos de la tapa que aprietan la placa perforada al cerrar ---
pisadores_on  = true;
// Tienen que caer SOBRE la placa perforada (X 2,3..102,3 / Y 4..46). La esquina trasera-derecha
// no lleva: ahí la traban la tira GPIO y el micro-USB dentro de sus ranuras de la pared trasera.
pisadores_13  = [[30, 6.0], [30, 44.0], [96, 44.0]];  // (X,Y) con pantalla 1,3" (el de X=96 cae sobre una pestaña)
pisadores_242 = [[80, 44.0], [96, 44.0]];             // con 2,42" (la pantalla tapa los de la izquierda)
pisador_d     = 3.5;

// --- Agujero para correa / lanyard (pared derecha) ---
lanyard_on   = true;
lanyard_y    = [30.5, 37.5]; // los dos agujeros (Y)
lanyard_z    = 5.0;          // altura de los agujeros
lanyard_d    = 3.2;          // diámetro del túnel
lanyard_bloque = [6.5, 13];  // bloque macizo interior (X, Y)

// --- Grabados decorativos (bajorrelieve de 0,4 mm) ---
grabados_on  = true;
grabado_prof = 0.4;
grabado_ancho= 0.6;

// =====================================================================
//  DERIVADOS (no hace falta tocar)
// =====================================================================
es13 = (pantalla == "1.3");

z_piso      = piso;                       // cara de arriba del piso
z_union     = alto - tapa_alto;           // línea de unión base/tapa
z_tapa_int  = alto - tapa_esp;            // cara de abajo de la placa de la tapa
z_pp_inf    = z_piso + pp_alto;           // cara de abajo de la placa perforada
z_pp_sup    = z_pp_inf + pp_esp;          // cara de arriba de la placa perforada

int_x0 = pared; int_x1 = largo - pared;   // interior en X
int_y0 = pared; int_y1 = ancho - pared;   // interior en Y

// Columnas
col_xy = [[col_pos, col_pos], [largo - col_pos, col_pos],
          [col_pos, ancho - col_pos], [largo - col_pos, ancho - col_pos]];

// Placa perforada
pp_x0 = int_x0 + holgura;
pp_y0 = (ancho - pp_y) / 2;

// ESP32
esp_x0 = int_x0 + esp_gap + usbc_vuela;   // borde del PCB del lado USB
esp_y0 = esp_cy - esp_y / 2;
z_esp_pcb_inf = z_pp_sup + esp_pcb_z;
z_esp_pcb_sup = z_esp_pcb_inf + esp_pcb_esp;
z_usbc = z_esp_pcb_sup + usbc_alto / 2;   // centro del USB-C

// Cargador
carga_x0 = carga_cx - carga_x / 2;
carga_y0 = int_y0 + carga_gap + musb_vuela;
z_musb = z_pp_sup + carga_pcb + musb_alto / 2;

// Infrarrojo (acostados sobre la placa perforada)
z_ir = z_pp_sup + irled_d / 2 + 0.3;

// GPIO
gpio_largo = gpio_pines * gpio_paso;
z_gpio = z_pp_sup + gpio_cuerpo / 2;

// Interruptor
sw_x0 = int_x1 - sw_x;
z_sw0 = z_piso + sw_pedestal;
z_sw  = z_sw0 + sw_z / 2;

// Pantalla elegida
oled_mod      = es13 ? o13_mod      : o24_mod;
oled_alto     = es13 ? o13_alto     : o24_alto;
oled_vidrio   = es13 ? o13_vidrio   : o24_vidrio;
oled_vidrio_d = es13 ? o13_vidrio_d : o24_vidrio_d;
oled_vidrio_h = es13 ? o13_vidrio_h : o24_vidrio_h;
oled_vis      = es13 ? o13_vis      : o24_vis;
oled_vis_d    = es13 ? o13_vis_d    : o24_vis_d;
oled_centro   = es13 ? o13_centro   : o24_centro;
oled_agujeros = es13 ? o13_agujeros : o24_agujeros;
oled_agujero_d= es13 ? o13_agujero_d: o24_agujero_d;
oled_bolsillo = es13 ? o13_bolsillo : o24_bolsillo;
oled_bolsillo_juego = es13 ? o13_bolsillo_juego : o24_bolsillo_juego;
z_oled_sup = z_tapa_int + oled_bolsillo;     // cara de arriba del vidrio
z_oled_inf = z_oled_sup - oled_alto;         // lo más bajo del módulo

// Cruceta, buzzer y LED según la pantalla
dpad   = es13 ? dpad_13 : dpad_242;
volver = dpad + volver_rel;
buz_pos = es13 ? buz_pos_13 : buz_pos_242;
buz_en_tapa = es13;            // 1,3": agujeros en la tapa;  2,42": agujeros en la pared frontal
led_pos = es13 ? led_pos_13 : led_pos_242;
led_tubo = es13;               // con 2,42" no hay lugar para el tubo porta-LED
pisadores_pos = es13 ? pisadores_13 : pisadores_242;
z_led_inf = alto + led_sobresale - led_alto;

// Placa de botones (alturas)
z_pb_sup = z_tapa_int - cap_pestana_h - tecla_juego - puls_alto;  // cara de arriba
z_pb_inf = z_pb_sup - pb_esp;
puls_xy  = [dpad, dpad + [0, dpad_paso], dpad + [0, -dpad_paso],
            dpad + [-dpad_paso, 0], dpad + [dpad_paso, 0], volver];
puls_nombres = ["OK", "Arriba", "Abajo", "Izquierda", "Derecha", "Volver"];
pb_min = [min([for (p = puls_xy) p[0]]) - puls_huella/2 - pb_margen,
          min([for (p = puls_xy) p[1]]) - puls_huella/2 - pb_margen];
pb_max = [max([for (p = puls_xy) p[0]]) + puls_huella/2 + pb_margen,
          max([for (p = puls_xy) p[1]]) + puls_huella/2 + pb_margen];
pb_tam = pb_max - pb_min;
