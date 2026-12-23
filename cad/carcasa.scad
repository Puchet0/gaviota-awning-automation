// =====================================================================
//  Base para automatizar mando GAVIOTA ELITE con MG90S + NodeMCU V3
//  v2.0  --  servo atornillado por las orejas sobre la BASE (postura de la foto)
//
//  Postura del servo (igual que en la foto):
//    - el servo va DE COSTADO sobre la base, a la derecha del mando
//    - el eje (spline) apunta hacia la IZQUIERDA (-X), sobre la columna de botones
//    - el cuerpo se extiende hacia +X, apoyado sobre el bloque de la derecha
//    - el aspa doble original (32 mm) gira en un plano vertical, por encima de la pausa:
//        reposo 90 deg -> horizontal, ~7.8 mm sobre la cara
//        cerrar -> gira +28 deg (pulsa ▲)   abrir -> gira -28 deg (pulsa ▼)
//    - las OREJAS del servo quedan metidas entre el cuerpo y dos postes/nervios
//      impresos que salen del bloque derecho; 2 tornillos M2 autoperforantes
//      (desde la izquierda, a traves de la oreja) lo dejan firme, sin cinta.
//
//  El mando entra por el extremo +Y (los nervios vuelan 1.5 mm sobre su cara,
//  los botones pasan por debajo).  El ESP va acostado en el hueco del anexo.
//
//  v2.1: el mando entra por la cara -Y (la misma del USB-C del ESP), con labios
//  de retencion arriba; tapa fina (2,5 mm) con ventana para el servo.
//
//  Piezas (parametro part):  "base"  -> bandeja + hueco ESP + postes del servo + labios
//                            "lid"   -> tapa fina (placa 2,5 mm + faldon 5 mm + ventana)
//                            "demo"  -> vista montada (previsualizacion)
//
//  Ejes: X = ancho (0 = borde izq. del mando), Y = largo (0 = borde pantalla),
//        Z = alto  (0 = dorso del mando, RT = cara de botones)
// =====================================================================
$fn = 48;

part = "base";           // "base" | "lid" | "demo"

/* ---------- 1. MANDO (medido con regla) ---------- */
RL = 125;               // largo
RW = 45;                // ancho
RT = 15;                // grosor
// Centros de botones desde el borde SUPERIOR (pantalla), en mm.
BTN_UP    = 48.5;       // ▲
BTN_PAUSE = 63.0;       // □ (eje del servo encima de este; bajado 6 mm al centro del mando)
BTN_DN    = 77.0;       // ▼
BTN_PROTRUDE = 0.8;     // cuanto sobresalen los botones
X_COL = 26;             // centro X de la columna de botones (corregido +5 mm)

/* ---------- 2. IMPRESION ---------- */
clear   = 0.5;          // holgura del mando
wall    = 2.4;          // pared
floor_t = 3;            // suelo

/* ---------- 3. SERVO MG90S (datasheet TowerPro) ---------- */
SG_LEN   = 22.8;        // cuerpo: largo (eje Z en esta postura)
SG_WID   = 12.4;        // cuerpo: ancho (eje Y; con orejas 32.1)
SG_HGT   = 28.4;        // cuerpo: fondo -> tapa del eje (eje X)
SG_SHAFT = 32.5;        // fondo -> punta del eje
SG_EAR_BOT = 18.5;      // fondo -> cara de la oreja mas cercana al eje (eje X)
SG_EAR_T   = 2.5;       // espesor de las orejas (eje X)
SG_EAR_SEP = 27.5;      // separacion entre los taladros de las orejas (eje Y)

/* ---------- 4. MECANICA / COLOCACION ---------- */
PIVOT_X  = X_COL;              // eje del aspa sobre la columna de botones
SG_FACE_X = PIVOT_X + 1.3;     // cara del servo (tapa del eje): el cuerpo va hacia +X
SG_BASE_Z = RT + 2.0;          // fondo del cuerpo: 2 mm sobre la cara (como la cinta de la foto)
SHORT_END_DOWN = true;         // extremo corto del cuerpo (eje a 5.8 mm) hacia abajo
R_HORN   = 16;                 // mitad del largo del aspa doble original (MEDIR)
TRAVEL   = 0.6;                // cuanto se hunde el boton al pulsar
EAR_Z    = 0;                  // 0 = automatico (PIVOT_Z - 1); si no, fijar a mano
EAR_SLOT = 2.0;                // ranura vertical de los taladros +-2 mm
POST_T   = 4.0;                // espesor (X) del poste donde entra el tornillo
FIN_Y    = 4.5;                // ancho (Y) del nervio
FIN_Z0   = RT + 1.5;           // el nervio vuela 1.5 mm sobre la cara del mando
FIN_Z1   = 27;                 // techo del nervio/poste (por encima de la oreja)
HOLD_D   = 1.8;                // diametro del taladro (M2 autoperforante)
HOLD_DEPTH = 6.0;              // profundidad del taladro (ciego)

/* ---------- derivados ---------- */
PIVOT_Y = BTN_PAUSE;
PIVOT_Z = SG_BASE_Z + (SHORT_END_DOWN ? 5.8 : (SG_LEN - 5.8));   // 22.8
EAR_ZZ  = EAR_Z == 0 ? PIVOT_Z - 1 : EAR_Z;                      // centro de los taladros
Z_HIT   = RT + BTN_PROTRUDE - TRAVEL;
TH_SWEEP = asin((PIVOT_Z - Z_HIT) / R_HORN);
echo(str("PIVOT_Z=", PIVOT_Z, "  EAR_Z=", EAR_ZZ, "  R_HORN=", R_HORN));
echo(str("giro necesario=", TH_SWEEP, " deg  -> servo: 90 -> ", 90 - TH_SWEEP, " / ", 90 + TH_SWEEP));
echo(str("punta al pulsar: Y=", PIVOT_Y - R_HORN*cos(TH_SWEEP), " (▲ ", BTN_UP, ")  y  Y=", PIVOT_Y + R_HORN*cos(TH_SWEEP), " (▼ ", BTN_DN, ") ; |dif| debe ser < 4 mm"));

// cuerpo del servo
BODY_X0 = SG_FACE_X;           // cara del lado del eje
BODY_X1 = SG_FACE_X + SG_HGT;  // fondo del cuerpo
BODY_Y0 = PIVOT_Y - SG_WID/2;
BODY_Y1 = PIVOT_Y + SG_WID/2;
BODY_Z0 = SG_BASE_Z;
BODY_Z1 = SG_BASE_Z + SG_LEN;
// orejas: placas perpendiculares al eje, a 18.5..21 mm del fondo del cuerpo
EAR_X1 = BODY_X1 - SG_EAR_BOT;
EAR_X0 = EAR_X1 - SG_EAR_T;
// poste + nervio (uno por oreja, a PIVOT_Y +- 13.75)
POST_X0 = EAR_X1;
POST_X1 = POST_X0 + POST_T;
FIN_X1  = RW + wall;           // 47.4: termina en la pared del hueco ESP

// base
ANN_X0 = RW + wall;  ANN_X1 = ANN_X0 + 32.5;  ANN_Y0 = 0;  ANN_Y1 = 62;
BX0 = -wall;  BX1 = ANN_X1 + wall;
BY0 = -wall;  BY1 = RL + wall;
BZ0 = -floor_t;
ESP_PED = 2.0;                 // estante del ESP: lo levanta 2 mm (conector centrado en la ranura)
USB_X0 = 54;  USB_X1 = 73;     // hueco del cable USB: centrado en el conector
USB_Z0 = ESP_PED - 0.5;  USB_Z1 = ESP_PED + 8.5;   // 1.5..10.5 (conector a z 3.6..6.8)

/* ---------- 6. TAPA FINA ---------- */
LID_T   = 2.5;                 // espesor de la placa
LID_Z0  = RT + 2.5;            // 17.5: cara inferior de la placa (0,5 sobre los labios)
LID_Z1  = LID_Z0 + LID_T;      // 20.0
LID_SK  = 8.0;                 // faldon: baja 8 mm por fuera de la base (aloja los clips)
LID_CL  = 0.4;                 // holgura del faldon sobre la pared de la base
WIN_X0  = X_COL - 2.5;         // hueco del servo/aspa en la placa (sigue al servo)
WIN_X1  = X_COL + 30.5;
WIN_Y0  = BTN_PAUSE - 18;
WIN_Y1  = BTN_PAUSE + 18;
// capota para cubrir el servo: paredes de wall alrededor del hueco + techo
LID_CEIL = SG_BASE_Z + SG_LEN + 1.5;   // 41.3: cara inferior del techo de la capota (servo 39.8 + 1.5)
LID_TOP  = LID_CEIL + LID_T;           // 43.8: altura total en la zona del servo
// --- clips de encaje tapa-base (6: 2 por lado largo + 2 en la pared +Y) ---
CLIP_D    = 0.75;              // cuanto sobresale el clip del faldon (= profundidad del alojamiento)
CLIP_L    = 8.0;               // largo del clip a lo largo de la pared
CLIP_Z0   = 10.3;              // clip: z 10.3..12.7
CLIP_Z1   = 12.7;
CLIP_CH   = 0.6;               // chaflan de entrada / salida (mm)
POCK_D    = 0.75;              // profundidad del alojamiento en la pared de la base
POCK_Z0   = 9.9;               // alojamiento: z 9.9..13.1 -> deja un puente de 1.9 mm hasta el borde (15)
POCK_Z1   = 13.1;
CLIP_SIDE_Y = [26, 104];       // clips en las paredes largas (izq. y der.)
CLIP_END_X  = [18, 58];        // clips en la pared +Y
LIP_W   = 1.5;                 // labios de retencion del mando (ancho sobre el mando)
LIP_Z0  = RT + 0.4;            // 15.4: 0,4 sobre la cara del mando
LIP_Z1  = RT + 1.8;            // 16.8: por debajo del cuerpo del servo (17)

/* ---------- helpers ---------- */
module box(x0, x1, y0, y1, z0, z1) {
    translate([x0, y0, z0]) cube([x1-x0, y1-y0, z1-z0]);
}

/* ====================== MONTAJE DEL SERVO ====================== */
module servo_mount() {
    for (s = [-1, 1])
        translate([0, PIVOT_Y + s*SG_EAR_SEP/2, 0])
        difference() {
            union() {
                // nervio volado desde el bloque hasta la oreja
                box(POST_X0, FIN_X1, -FIN_Y/2, FIN_Y/2, FIN_Z0, FIN_Z1);
                // pie: apoya sobre el borde del bloque (x 45.5..47.4) a la altura de la base
                box(RW+clear, FIN_X1, -FIN_Y/2, FIN_Y/2, RT-0.01, FIN_Z0+0.2);
            }
            // taladro M2 autoperforante (ranura vertical +-EAR_SLOT), ciego
            hull() {
                translate([POST_X0-0.5, 0, EAR_ZZ-EAR_SLOT]) rotate([0,90,0]) cylinder(d=HOLD_D, h=HOLD_DEPTH+0.5);
                translate([POST_X0-0.5, 0, EAR_ZZ+EAR_SLOT]) rotate([0,90,0]) cylinder(d=HOLD_D, h=HOLD_DEPTH+0.5);
            }
        }
}

/* ====================== BASE ====================== */
module base() {
    union() {
        difference() {
            box(BX0, BX1, BY0, BY1, BZ0, RT);
            // hueco del mando
            box(-clear, RW+clear, -clear, RL+clear, 0, RT+2);
            // abertura de insercion del mando por el extremo -Y (cara del USB-C)
            box(-clear, RW+clear, BY0-1, -clear+0.01, 0, RT+1);
            // hueco del NodeMCU + camara vacia detras (x 47.4..79.9, y 0..125): caja hueca, ahorra material
            box(ANN_X0, ANN_X1, 0, RL, 0, RT+2);
            // ranura de cable USB (pared -Y): 19 mm de ancho, levanta con el estante
            box(USB_X0, USB_X1, BY0-1, ANN_Y0+1, USB_Z0, USB_Z1);
            // alojamientos de los clips (paredes largas izq./der.)
            for (y = CLIP_SIDE_Y) {
                box(BX0-0.1, BX0+POCK_D, y-CLIP_L/2-0.3, y+CLIP_L/2+0.3, POCK_Z0, POCK_Z1);
                box(BX1-POCK_D, BX1+0.1, y-CLIP_L/2-0.3, y+CLIP_L/2+0.3, POCK_Z0, POCK_Z1);
            }
            // alojamientos en la pared +Y
            for (x = CLIP_END_X)
                box(x-CLIP_L/2-0.3, x+CLIP_L/2+0.3, BY1-POCK_D, BY1+0.1, POCK_Z0, POCK_Z1);
        }
        // estante del ESP: lo levanta ESP_PED mm del piso (llega hasta la pared divisoria)
        box(ANN_X0-0.5, ANN_X1+0.5, -0.5, ANN_Y1+0.5, -0.5, ESP_PED);   // solapa piso y paredes para fusionar
        // pared divisoria: separa el hueco del ESP de la camara vacia de atras (tope para el ESP)
        box(ANN_X0-0.5, ANN_X1+0.5, ANN_Y1, ANN_Y1+wall, -0.5, RT);
        servo_mount();
        // labios de retencion: el mando no puede salir hacia arriba
        // (cada labio: apoyo sobre la pared hasta z=RT.. + voladizo 0,4 mm sobre la cara del mando)
        box(-clear-0.5, 0.5, 0, RL, RT-0.6, LIP_Z1);       // apoyo lado izquierdo
        box(0, LIP_W, 0, RL, LIP_Z0, LIP_Z1);              // voladizo izq. (x 0..1,5)
        box(RW-0.5, RW+clear+0.5, 0, RL, RT-0.6, LIP_Z1);  // apoyo lado derecho
        box(RW-LIP_W, RW, 0, RL, LIP_Z0, LIP_Z1);          // voladizo der. (x 43,5..45)
    }
}

/* ====================== TAPA FINA ====================== */
module lid() {
    SX0 = BX0 - LID_CL - wall;  SX1 = BX1 + LID_CL + wall;
    SY0 = BY0 - LID_CL - wall;  SY1 = BY1 + LID_CL + wall;
    difference() {
        union() {
            // placa superior (cubre todo)
            box(SX0, SX1, SY0, SY1, LID_Z0, LID_Z1);
            // faldon: encaja por fuera de la base (5 mm de solape)
            difference() {
                box(SX0, SX1, SY0, SY1, LID_Z0-LID_SK, LID_Z0+0.01);
                box(BX0-LID_CL, BX1+LID_CL, BY0-LID_CL, BY1+LID_CL, LID_Z0-LID_SK-1, LID_Z0+1);
            }
            // capota: tapa el servo por arriba (paredes de wall alrededor del hueco + techo)
            box(WIN_X0-wall, WIN_X1+wall, WIN_Y0-wall, WIN_Y1+wall, LID_Z0, LID_TOP);
            // clips de encaje (cuñas con chaflan dentro del faldon)
            for (y = CLIP_SIDE_Y) {
                translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(height=CLIP_L, center=true)
                    polygon([[BX0-LID_CL-0.5, CLIP_Z0], [BX0-LID_CL-0.5, CLIP_Z1],
                             [BX0-LID_CL+CLIP_D, CLIP_Z1-CLIP_CH], [BX0-LID_CL+CLIP_D, CLIP_Z0+CLIP_CH]]);
                translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(height=CLIP_L, center=true)
                    polygon([[BX1+LID_CL+0.5, CLIP_Z0], [BX1+LID_CL+0.5, CLIP_Z1],
                             [BX1+LID_CL-CLIP_D, CLIP_Z1-CLIP_CH], [BX1+LID_CL-CLIP_D, CLIP_Z0+CLIP_CH]]);
            }
            for (x = CLIP_END_X)
                translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(height=CLIP_L, center=true)
                    polygon([[BY1+LID_CL+0.5, CLIP_Z0], [BY1+LID_CL+0.5, CLIP_Z1],
                             [BY1+LID_CL-CLIP_D, CLIP_Z1-CLIP_CH], [BY1+LID_CL-CLIP_D, CLIP_Z0+CLIP_CH]]);
        }
        // hueco del servo/aspa en la placa (lo tapa la capota)
        box(WIN_X0, WIN_X1, WIN_Y0, WIN_Y1, LID_Z0-1, LID_Z1+1);
        // cavidad interior de la capota (deja el servo y el aspa dentro)
        box(WIN_X0, WIN_X1, WIN_Y0, WIN_Y1, LID_Z0-1, LID_CEIL);
        // arco de entrada del mando en la cara -Y (el mando pasa por abajo)
        box(-clear-0.2, RW+clear+0.2, SY0-1, BY0-LID_CL+0.2, LID_Z0-LID_SK-1, LID_Z0);
        // muesca del enchufe USB-C en el faldon (-Y)
        box(USB_X0-1, USB_X1+1, SY0-1, BY0-LID_CL+0.2, LID_Z0-LID_SK-0.5, 11.5);
    }
}

/* ====================== DEMO ====================== */
module remote_ghost() {
    color([0.85, 0.85, 0.9, 0.45]) box(0, RW, 0, RL, 0, RT);
    for (y = [BTN_UP, BTN_PAUSE, BTN_DN])
        color([0.3, 0.3, 0.35, 0.6]) box(X_COL-5, X_COL+5, y-5, y+5, RT, RT+BTN_PROTRUDE);
    color([0.3, 0.3, 0.35, 0.6]) box(X_COL-15, X_COL+15, 70, 100, RT, RT+BTN_PROTRUDE);
}
module horn_ghost(ang, col) {
    translate([PIVOT_X, PIVOT_Y, PIVOT_Z]) rotate([ang, 0, 0])
        color(col) box(-1.25, 1.25, -R_HORN, R_HORN, -2, 2);
}
module servo_ghost() {
    color([0.15, 0.15, 0.2, 0.5])
        box(BODY_X0, BODY_X1, BODY_Y0, BODY_Y1, BODY_Z0, BODY_Z1);           // cuerpo
    color([0.15, 0.15, 0.2, 0.5])
        box(EAR_X0, EAR_X1, PIVOT_Y-SG_EAR_SEP/2-2.5, PIVOT_Y+SG_EAR_SEP/2+2.5, BODY_Z0, BODY_Z0+7);  // orejas
    color([0.15, 0.15, 0.2, 0.5])
        box(PIVOT_X-2, SG_FACE_X, PIVOT_Y-2, PIVOT_Y+2, PIVOT_Z-2, PIVOT_Z+2); // eje
    horn_ghost(0, [0.95, 0.45, 0.15]);
    horn_ghost(TH_SWEEP, [0.1, 0.55, 0.5, 0.55]);
    horn_ghost(-TH_SWEEP, [0.75, 0.1, 0.3, 0.55]);
}
module demo() {
    color([0.25, 0.55, 0.85]) base();
    remote_ghost();
    servo_ghost();
    color([0.75, 0.8, 0.9, 0.45]) lid();
}

if (part == "base")      base();
else if (part == "lid")  lid();
else                     demo();
