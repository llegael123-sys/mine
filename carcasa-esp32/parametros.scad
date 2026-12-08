// =====================================================================
//  PARÁMETROS — Carcasa gadget ESP32 (estilo "multiherramienta de bolsillo")
//  Todas las medidas en milímetros.
//
//  SISTEMA DE COORDENADAS (mirando el aparato desde arriba):
//    X = largo  (0 = pared IZQUIERDA, lado pantalla; 138 = pared DERECHA, lado cruceta)
//    Y = ancho  (0 = pared TRASERA, la que queda hacia vos;
//                60 = pared FRONTAL, la que apunta lejos, donde va el infrarrojo)
//    Z = alto   (0 = cara de abajo de la base; 33,5 = cara de arriba de la tapa)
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
                       // "1.3"  -> OLED 1,3" (módulo ~35x33), en el mismo lugar

// Medidas exteriores
largo        = 138;    // X
ancho        = 60;     // Y
alto         = 33.5;   // Z (base + tapa cerradas)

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
// 2) CIERRE: separadores M3 de nylon macho-hembra apilados + tornillo M3 x 6
//    En cada esquina: tuerca M3 en un alojamiento hexagonal de la base (se mete
//    desde abajo) -> el macho del primer separador se enrosca en ella -> se apilan
//    los demás -> el tornillo M3 x 6 entra desde arriba por la tapa en el último.
// ---------------------------------------------------------------------
col_dx      = 8.0;    // centro de cada pila a las paredes izquierda/derecha (exterior)
col_dy      = 5.3;    // centro de cada pila a las paredes trasera/frontal (exterior)
sep_hex     = 5.0;    // [MEDIR] separador: medida entre caras del hexágono (5,0 o 5,5)
sep_macho   = 6.0;    // [MEDIR] largo de la rosca macho del separador
sep_disponibles = [6, 8, 10, 12, 15, 20];  // largos de cuerpo que tenés
pila        = [12, 10];  // separadores apilados en CADA esquina, de abajo hacia arriba.
                         // La suma fija la altura del pie de la base (ver informe del ensamble).
tuerca_hex  = 5.5;    // [MEDIR] tuerca M3: medida entre caras
tuerca_alto = 2.4;    // [MEDIR] tuerca M3: espesor
tuerca_juego= 0.15;   // juego por lado del alojamiento hexagonal
tuerca_techo= 1.6;    // plástico entre la tuerca y el separador
pie_d       = 8.4;    // diámetro del pie que aloja la tuerca
col_d       = 7.0;    // diámetro del refuerzo de la tapa alrededor de cada tornillo
paso_d      = 3.4;    // agujero pasante del tornillo en la tapa
cabeza_d    = 6.0;    // [MEDIR] alojamiento de la cabeza (Allen M3 = 5,5)
cabeza_alto = 3.0;    // [MEDIR] profundidad del alojamiento (alto de la cabeza)
tornillo_largo = 6;   // M3 x 6

// ---------------------------------------------------------------------
// 3) CAPA DE ABAJO (contra el piso)
// ---------------------------------------------------------------------
// Lector RFID RC522 (antena hacia abajo, a la izquierda)
rc_x   = 60;    // [MEDIR] largo de la placa
rc_y   = 40;    // [MEDIR] ancho de la placa
rc_z   = 3.5;   // [MEDIR] alto con componentes (SIN pines: soldá cables directo)
rc_x0  = 4.5;   // borde izquierdo

// Batería LiPo 102050, con doble faz, al lado del RC522 y contra la pared frontal
bat_x  = 50;    // [MEDIR] largo
bat_y  = 20;    // [MEDIR] ancho
bat_z  = 10.0;  // [MEDIR] espesor (con la cinta doble faz)
bat_holgura = 1.0;      // aire alrededor de la batería
bat_corral_alto = 2.5;  // paredecitas que la ubican (atrás y a la derecha)
bat_corral_esp  = 1.2;

// Módulo powerbank 5V 1A (carga la LiPo y entrega 5 V), sobre un pedestal, conector hacia la pared TRASERA
pb_x      = 20;    // [MEDIR] ancho (el lado corto, donde está el conector de carga)
pb_y      = 30;    // [MEDIR] largo
pb_z      = 8;     // [MEDIR] alto total
pb_pcb    = 1.2;   // [MEDIR] espesor del PCB
pb_cx     = 76;    // centro en X
pb_pedestal = 1.5; // escalón para que la funda del cable no pegue en el piso
pb_gap    = 0.5;   // aire entre el conector y la pared interior
pb_con_ancho = 7.6;   // [MEDIR] conector de carga (micro-USB 7,6 x 2,8; USB-C 9 x 3,3)
pb_con_alto  = 2.8;   // [MEDIR]
pb_con_vuela = 0.6;   // [MEDIR] cuánto sobresale el conector del borde del PCB
pb_con_z     = 2.6;   // [MEDIR] altura del centro del conector sobre la cara de abajo del PCB
pb_ficha_ancho = 11.0; // [MEDIR] funda plástica de TU cable de carga
pb_ficha_alto  = 7.0;
pb_led_dx = 9.0;   // [MEDIR] LED: distancia en X desde el centro del conector
pb_led_dz = 2.0;   // [MEDIR] LED: altura sobre la cara de abajo del PCB
pb_led_d  = 2.0;   // agujerito para ver el LED

// Lector microSD tipo Catalex (5 V), sobre 4 postes, ranura hacia la pared DERECHA
sd_x      = 42;    // [MEDIR] largo (la ranura de la tarjeta está en un lado corto)
sd_y      = 24;    // [MEDIR] ancho
sd_pcb    = 1.6;   // [MEDIR] espesor del PCB
sd_comp   = 2.5;   // [MEDIR] alto de lo más alto sobre el PCB (zócalo, regulador)
sd_poste  = 2.5;   // alto de los postes (deja lugar a las soldaduras de abajo)
sd_cy     = 22;    // centro en Y
sd_gap    = 0.5;   // aire entre el borde de la ranura y la pared interior
sd_agujeros = [37, 19];  // [MEDIR] separación entre centros de los agujeros de montaje
sd_agujero_d = 2.2;      // [MEDIR] diámetro de esos agujeros (postes con piloto para M2)
sd_ranura = [13, 3.0];   // hueco en la pared (ancho Y x alto Z) para sacar la tarjeta
sd_ranura_z = 1.0;       // [MEDIR] altura de la tarjeta sobre la cara de arriba del PCB
sd_rebaje = [18, 8, 0.8];// rebaje exterior para la uña (Y, Z, profundidad)

// Interruptor deslizante (de una mini consola), en la pared DERECHA, abajo
sw_x   = 3.5;   // [MEDIR] profundidad del cuerpo (eje X, hacia adentro)
sw_y   = 8.6;   // [MEDIR] largo del cuerpo (eje Y, a lo largo de la pared)
sw_z   = 4.0;   // [MEDIR] alto del cuerpo
sw_cy  = 42.3;  // centro del interruptor en Y
sw_pedestal = 1.5;  // escalón sobre el piso
sw_palanca_y = 1.5; // [MEDIR] ancho de la palanquita (en Y)
sw_palanca_z = 1.5; // [MEDIR] alto de la palanquita (en Z)
sw_palanca_largo = 4.0; // [MEDIR] cuánto sale la palanca del cuerpo
sw_carrera   = 2.0; // [MEDIR] recorrido de la palanquita de punta a punta

// Motor vibrador tipo moneda (opcional), pegado contra el piso
vibrador  = true;   // false = sin motor (desaparece el aro que lo ubica)
vib_d     = 10;     // [MEDIR]
vib_h     = 3;      // [MEDIR]
vib_pos   = [124.3, 42];
vib_aro   = [1.0, 1.2];   // espesor y alto del aro que lo ubica

// ---------------------------------------------------------------------
// 4) CAPA DEL MEDIO
// ---------------------------------------------------------------------
// Placa perforada principal
pp_x    = 100;  // [MEDIR] largo
pp_y    = 42;   // [MEDIR] ancho
pp_esp  = 1.6;  // [MEDIR] espesor
pp_alto = 12.5; // altura de la cara INFERIOR de la placa sobre el piso interior (pasa sobre la batería)
pp_soldaduras = 2.0; // lo que sobresalen soldaduras y patas por debajo (cortalas a ras)

// Pestañas de apoyo en las paredes largas (con chaflán a 45°, sin soportes)
pestana_solape = 3.0;  // cuánto se mete cada pestaña DEBAJO de la placa perforada
pestana_ancho = 6.0;
pestana_x_tras   = [18, 46, 90];  // centros en X, pared trasera
pestana_x_frente = [18, 46];      // centros en X, pared frontal (a la derecha está la batería)
guia_alto     = 1.4;              // nervio guía que centra la placa en Y

// Postes desde el piso (entre el powerbank y la microSD)
pp_postes  = [[89.75, 18], [89.75, 31]];
pp_poste_d = 4.0;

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

// Módulo GPS GY-NEO6MV2 (la placa), pegado con doble faz sobre la placa perforada
gps_x   = 25;    // [MEDIR]
gps_y   = 35;    // [MEDIR]
gps_z   = 5.0;   // [MEDIR] alto con componentes y la cinta (sin tira de pines: cables soldados)
gps_x0  = 59.0;  // esquina trasera-izquierda
gps_y0  = 11.5;

// Buzzer pasivo (sobre la placa perforada, bajo la pantalla; suena por la pared frontal)
buz_d  = 12;    // [MEDIR] diámetro
buz_h  = 9.5;   // [MEDIR] alto
buz_pos = [20, 44.5];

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
o13_agujeros = [30.4, 28.5];   // [MEDIR] separación entre agujeros de montaje (si tiene)
o13_agujero_d= 2.0;            // [MEDIR] diámetro de esos agujeros
o13_bolsillo_juego = [0, 0];

// --- Pantalla OLED 2,42" 128x64 SSD1309 (la de por defecto) ---
o24_mod      = [61.5, 39.5];   // [MEDIR] PCB del módulo (X,Y)
o24_alto     = 4.8;            // [MEDIR] alto total: vidrio + PCB + componentes de atrás
o24_vidrio   = [60.5, 37.0];   // [MEDIR] vidrio (el panel estándar de 2,42" mide 60,5 x 37,0)
o24_vidrio_h = 2.0;            // [MEDIR] espesor del vidrio (1,8 a 2,15 según el panel)
o24_vidrio_d = [0, 0];         // [MEDIR] desplazamiento del centro del vidrio respecto del centro del PCB
o24_bolsillo_juego = [0, 1.2]; // juego EXTRA por lado del bolsillo del vidrio: en Y cubre todo el PCB
o24_vis      = [56.0, 28.5];   // [MEDIR] ventana: área activa 55,0 x 27,5 + 0,5 por lado de margen
o24_vis_d    = [0, -1.0];      // [MEDIR] desplazamiento del centro visible respecto del centro del PCB
o24_agujeros = [56.0, 34.0];   // [MEDIR] sólo se usan con oled_pernos = true
o24_agujero_d= 2.5;            // [MEDIR]

oled_centro   = [34.55, 30];   // centro del PCB de la pantalla (las dos pantallas van en el mismo lugar)
o13_bolsillo  = 0.8;   // cuánto se mete el vidrio dentro del espesor de la tapa (1,3")
o24_bolsillo  = 1.2;   // ídem para 2,42"
ventana_chaflan = 1.0; // chaflán exterior de la ventana (mejora el ángulo de visión)
oled_guia_alto = 3.0;  // escuadras que ubican el módulo
oled_pernos    = false;// true = pernos que entran en los agujeros del módulo

// --- Antena cerámica del GPS: con doble faz contra la cara interior de la tapa, mirando hacia arriba.
//     Sin nada de metal encima (sólo el plástico de la tapa) y fuera de la pantalla.
ant_x   = 25;     // [MEDIR]
ant_y   = 25;     // [MEDIR]
ant_z   = 8;      // [MEDIR] alto total (cerámica + plaquita)
ant_x0  = 66.6;   // esquina trasera-izquierda
ant_y0  = 31.2;
ant_cable_aire = 2.0;  // lugar libre debajo de la antena para el cablecito (en el centro, 8 x 8)
ant_guia = [0.8, 1.5]; // escuadras que la ubican: espesor y alto

// --- Pulsadores táctiles 12 x 12 en la placa de botones ---
puls_lado   = 12.0;  // [MEDIR] lado del cuerpo
puls_alto   = 7.3;   // [MEDIR] alto TOTAL desde la placa hasta la punta del vástago (12x12x7,3)
puls_patas  = 2.0;   // lo que sobresalen las patas debajo de la placa (cortalas)
puls_huella = 13.5;  // [MEDIR] ancho con patas (las patas salen hacia los costados en X)
pb_esp      = 1.6;   // [MEDIR] espesor de la placa de botones (perforada)
pb_margen   = 1.0;   // margen de placa alrededor de los pulsadores

// Cruz (4 direcciones + OK al centro) y "Volver"
dpad      = [113, 32]; // centro de la cruz (= OK)
dpad_paso = 14;        // centro de la cruz -> centro de cada dirección
volver_rel= [5.5, -6.5] * 2.54; // Volver respecto del OK: (13,97 ; -16,51), cae justo en la grilla de la perforada
// En perforada de 2,54 los 14 mm no son un número entero de agujeros. Truco: el OK va con las patas
// hacia los costados (giro 0) y las direcciones y Volver GIRADOS 90°. Así su centro queda a 5½ agujeros
// = 13,97 mm del OK (0,03 mm de diferencia con los 14 de la tapa).
puls_giro = [0, 90, 90, 90, 90, 90];  // OK, Arriba, Abajo, Izquierda, Derecha, Volver

cap_d         = 12.0;  // capuchón redondo
cap_agujero   = 12.6;  // agujero en la tapa
cap_sobresale = 1.5;   // cuánto asoma sobre la tapa
cap_pestana   = 1.2;   // cuánto sobresale la pestaña (anti-caída) bajo la tapa; se recorta
                       // sola donde hay un vecino, la pared o la antena
cap_pestana_h = 1.2;   // espesor de la pestaña
cap_luz       = 0.4;   // aire mínimo entre pestañas y obstáculos
cap_chaveta   = [1.6, 0.8]; // nervio que evita que gire (ancho, cuánto sobresale); [0,0] = sin nervio
tecla_juego   = 0.2;   // aire entre capuchón y vástago en reposo

// Postes que sostienen la placa de botones (relativos al centro de la cruz)
pb_postes   = [[-13, 13], [13, 13], [-13, -13]];
pb_poste_d  = 5.0;
pb_poste_agujero = 1.6; // piloto para tornillo M2 autorroscante

// --- LED común de 3 mm (cerca de la pantalla) ---
led_d      = 3.0;   // [MEDIR]
led_agujero= 3.2;
led_alto   = 5.3;   // [MEDIR] alto total con la pestañita (sin las patas)
led_ala_d  = 3.8;   // [MEDIR] diámetro de la pestañita de abajo
led_ala_h  = 1.0;
led_sobresale = 1.0;   // cuánto asoma la punta sobre la tapa (un tubito corto hace de tope)
led_pos    = [70, 20];

// --- Pisadores: dedos de la tapa que aprietan la placa perforada al cerrar ---
pisadores_on  = true;
pisadores     = [[88, 14.5], [88, 25]];  // tienen que caer SOBRE la placa perforada
pisador_d     = 3.5;

// --- Agujero para correa / lanyard (pared trasera, a la derecha) ---
lanyard_on   = true;
lanyard_x    = [113, 119];   // los dos agujeros (X)
lanyard_z    = 5.0;          // altura de los agujeros
lanyard_d    = 3.2;          // diámetro del túnel
lanyard_bloque = [13, 6.5];  // bloque macizo interior (X, Y)

// --- Grabados decorativos (bajorrelieve de 0,4 mm) ---
grabados_on  = true;
grabado_prof = 0.4;
grabado_ancho= 0.6;

// =====================================================================
//  DERIVADOS (no hace falta tocar)
// =====================================================================
es13 = (pantalla == "1.3");
function suma(v, i = 0) = i >= len(v) ? 0 : v[i] + suma(v, i + 1);

z_piso      = piso;                       // cara de arriba del piso
z_union     = alto - tapa_alto;           // línea de unión base/tapa
z_tapa_int  = alto - tapa_esp;            // cara de abajo de la placa de la tapa
z_pp_inf    = z_piso + pp_alto;           // cara de abajo de la placa perforada
z_pp_sup    = z_pp_inf + pp_esp;          // cara de arriba de la placa perforada

int_x0 = pared; int_x1 = largo - pared;   // interior en X
int_y0 = pared; int_y1 = ancho - pared;   // interior en Y

// Pilas de separadores (esquinas)
col_xy = [[col_dx, col_dy], [largo - col_dx, col_dy],
          [col_dx, ancho - col_dy], [largo - col_dx, ancho - col_dy]];
pila_alto = suma(pila);
z_pie     = z_union - pila_alto;          // cara de arriba del pie (ahí apoya el primer separador)
z_tuerca  = z_pie - tuerca_techo - tuerca_alto;  // cara de abajo de la tuerca
sep_diag  = sep_hex * 2 / sqrt(3);        // separador: medida entre vértices

// Placa perforada
pp_x0 = int_x0 + holgura;
pp_y0 = (ancho - pp_y) / 2;
pestana_prof = pp_y0 - int_y0 + pestana_solape;   // de la pared hasta la punta de la pestaña

// ESP32
esp_x0 = int_x0 + esp_gap + usbc_vuela;   // borde del PCB del lado USB
esp_y0 = esp_cy - esp_y / 2;
z_esp_pcb_inf = z_pp_sup + esp_pcb_z;
z_esp_pcb_sup = z_esp_pcb_inf + esp_pcb_esp;
z_usbc = z_esp_pcb_sup + usbc_alto / 2;   // centro del USB-C

// Batería
bat_x0 = rc_x0 + rc_x + bat_holgura;
bat_y0 = int_y1 - bat_holgura - bat_y;

// Powerbank
pb_x0 = pb_cx - pb_x / 2;
pb_y0 = int_y0 + pb_gap + pb_con_vuela;
z_pb  = z_piso + pb_pedestal;             // cara de abajo del PCB
z_pb_con = z_pb + pb_con_z;               // centro del conector de carga

// microSD
sd_x1 = int_x1 - sd_gap;                  // borde de la ranura
sd_x0 = sd_x1 - sd_x;
sd_y0 = sd_cy - sd_y / 2;
z_sd  = z_piso + sd_poste;                // cara de abajo del PCB
z_sd_tarjeta = z_sd + sd_pcb + sd_ranura_z;
sd_agujeros_xy = [for (i = [-1, 1], j = [-1, 1])
    [sd_x0 + sd_x/2 + i * sd_agujeros[0]/2, sd_cy + j * sd_agujeros[1]/2]];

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
oled_agujeros = es13 ? o13_agujeros : o24_agujeros;
oled_agujero_d= es13 ? o13_agujero_d: o24_agujero_d;
oled_bolsillo = es13 ? o13_bolsillo : o24_bolsillo;
oled_bolsillo_juego = es13 ? o13_bolsillo_juego : o24_bolsillo_juego;
z_oled_sup = z_tapa_int + oled_bolsillo;     // cara de arriba del vidrio
z_oled_inf = z_oled_sup - oled_alto;         // lo más bajo del módulo

// Antena GPS
z_ant_inf = z_tapa_int - ant_z;
ant_centro = [ant_x0 + ant_x/2, ant_y0 + ant_y/2];

// Sonido del buzzer: siempre por la pared frontal (arriba del buzzer está la pantalla)
buz_en_tapa = false;

// LED
z_led_inf = alto + led_sobresale - led_alto;
led_tubo_alto = z_tapa_int - (z_led_inf + led_ala_h);  // tubito que hace tope a la pestañita
led_tubo = led_tubo_alto > 0.3;

// Cruz y Volver
volver = dpad + volver_rel;
puls_xy  = [dpad, dpad + [0, dpad_paso], dpad + [0, -dpad_paso],
            dpad + [-dpad_paso, 0], dpad + [dpad_paso, 0], volver];
puls_nombres = ["OK", "Arriba", "Abajo", "Izquierda", "Derecha", "Volver"];
cap_chaveta_ang = [undef, 90, 270, 180, 0, 0];   // hacia dónde mira el nervio (y la flecha)
cap_chav_h = tapa_esp - 0.8 - holgura;   // alto del nervio: la muesca deja 0,8 mm de tapa arriba (no se ve)
z_pb_sup = z_tapa_int - cap_pestana_h - tecla_juego - puls_alto;  // cara de arriba de la placa de botones
z_pb_inf = z_pb_sup - pb_esp;
// medio ancho de cada pulsador con sus patas (las patas salen hacia X con giro 0, hacia Y con giro 90)
puls_medio = [for (g = puls_giro) g == 0 ? [puls_huella/2, puls_lado/2] : [puls_lado/2, puls_huella/2]];
pb_min = [min([for (i = [0:5]) puls_xy[i][0] - puls_medio[i][0]]) - pb_margen,
          min([for (i = [0:5]) puls_xy[i][1] - puls_medio[i][1]]) - pb_margen];
pb_max = [max([for (i = [0:5]) puls_xy[i][0] + puls_medio[i][0]]) + pb_margen,
          max([for (i = [0:5]) puls_xy[i][1] + puls_medio[i][1]]) + pb_margen];
pb_tam = pb_max - pb_min;
