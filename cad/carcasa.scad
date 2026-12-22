// =====================================================================
//  Carcasa para automatizar mando GAVIOTA ELITE con MG90S + NodeMCU V3
//  v1.1  --  AJUSTAR PARAMETROS CON CALIBRE ANTES DE IMPRIMIR
//
//  El ASPA es el brazo doble original del MG90S (el largo, ~32 mm):
//  no hace falta imprimir aspa. El servo va con el eje HORIZONTAL
//  (paralelo al ancho del mando), encima del boton pausa (□):
//    reposo  -> aspa horizontal, 7 mm sobre la cara, no toca nada
//    subir   -> gira +29°   (extremo derecho sube, izquierdo pulsa ▲)
//    bajar   -> gira -29°   (extremo izquierdo sube, derecho pulsa ▼)
//
//  Piezas (parametro part):
//    "base"  -> bandeja del mando + hueco NodeMCU
//    "lid"   -> tapa con soporte de servo (imprimir BOCA ARRIBA)
//    "demo"  -> vista montada (solo previsualizacion)
//
//  Ejes: X = ancho del mando, Y = largo (0 = borde de la pantalla),
//        Z = alto (0 = dorso del mando, RT = cara de botones)
// =====================================================================
$fn = 48;

part = "lid";            // "base" | "lid" | "demo"

/* ---------- 1. MANDO (medido con regla) ---------- */
RL = 125;               // largo
RW = 45;                // ancho
RT = 15;                // grosor
// Centros de botones desde el borde SUPERIOR (pantalla), en mm.
// Estimados de la foto (34% / 45.5% / 57% del largo). VERIFICAR CON REGLA.
BTN_UP    = 42.5;       // ▲
BTN_PAUSE = 57.0;       // □ (el eje del servo va encima de este)
BTN_DN    = 71.0;       // ▼
BTN_PROTRUDE = 0.8;     // cuanto sobresalen los botones
X_COL = 21;             // centro X de la columna de botones (~20-22 mm)

/* ---------- 2. IMPRESION ---------- */
clear   = 0.5;          // holgura del mando
wall    = 2.4;          // pared
floor_t = 3;            // suelo
top_t   = 3;            // techo
collar  = 8;            // solape de la tapa sobre la base

/* ---------- 3. SERVO MG90S (datasheet TowerPro) ---------- */
SG_LEN   = 22.8;        // cuerpo, eje Z en esta orientacion (largo)
SG_WID   = 12.4;        // cuerpo, eje Y (ancho con orejas 32.1)
SG_HGT   = 28.4;        // cuerpo, eje X (fondo -> tapa del eje)
SG_SHAFT = 32.5;        // fondo -> punta del eje
SG_EAR_BOT = 18.5;      // fondo -> cara inferior de las orejas (eje X)
SG_EAR_T   = 2.5;       // espesor orejas
SG_EAR_SEP = 27.5;      // separacion entre taladros de orejas (eje Y)
SG_SHAFT_OFF = 5.8;     // eje a 5.8 mm del extremo corto del cuerpo
SG_BACK_GAP  = 2.0;     // hueco para el cable detras del servo

/* ---------- 4. MECANICA ---------- */
ZP      = 8;            // altura del eje del servo sobre la cara de botones
TRAVEL  = 0.6;          // cuanto se hunde el boton al pulsar
R_HORN  = 16;           // mitad del largo del aspa doble original (MEDIR)

/* ---------- derivados ---------- */
PIVOT_Y = BTN_PAUSE;
PIVOT_Z = RT + ZP;                                  // 23.0
Z_HIT   = RT + BTN_PROTRUDE - TRAVEL;               // z de la punta al pulsar
TH_SWEEP = asin((PIVOT_Z - Z_HIT) / R_HORN);        // giro desde reposo
UP_TIP_Y = PIVOT_Y - R_HORN * cos(TH_SWEEP);
DN_TIP_Y = PIVOT_Y + R_HORN * cos(TH_SWEEP);
echo(str("R_HORN=", R_HORN, "  giro=", TH_SWEEP, "°  servo: 90 -> ", 90 - TH_SWEEP, " / ", 90 + TH_SWEEP));
echo(str("punta al pulsar: Y=", UP_TIP_Y, " (▲ ", BTN_UP, ")  y  Y=", DN_TIP_Y, " (▼ ", BTN_DN, ")"));
echo(str("debe quedar dentro del boton: |dif| < 4 mm"));

X_FACE  = X_COL - 1.3;                  // cara del servo; el aspa queda centrada en X_COL
X_BODY0 = X_FACE - SG_HGT;              // fondo del servo
X_SHAFT = X_BODY0 + SG_SHAFT;           // punta del eje
EAR_X0  = X_BODY0 + SG_EAR_BOT;         // cara inferior de las orejas
PLATE_X0 = EAR_X0 + SG_EAR_T;           // placa soporte delante de las orejas
PLATE_X1 = PLATE_X0 + wall;
PLATE_Y0 = PIVOT_Y - 17;
PLATE_Y1 = PIVOT_Y + 17;
BODY_Y0 = PIVOT_Y - SG_WID / 2;
BODY_Y1 = PIVOT_Y + SG_WID / 2;
BODY_Z0 = PIVOT_Z - SG_SHAFT_OFF;       // lado corto del servo abajo (17.2)
BODY_Z1 = BODY_Z0 + SG_LEN;             // lado largo arriba (40.0)
LID_CEIL = max(BODY_Z1 + 1.5,
               PIVOT_Z + R_HORN*sin(TH_SWEEP) + 3 + 1.5);
LID_TOP  = LID_CEIL + top_t;
EAR_HOLE_Z = PIVOT_Z - 1;               // ESTIMADO -> ranura +/-1.5 en la placa
X_SERVO_IN0 = X_BODY0 - SG_BACK_GAP;    // pared izq. de la cavidad
LX0 = X_SERVO_IN0 - wall;               // borde izq. de la tapa (torre del servo)

ANN_X0 = RW + wall;  ANN_X1 = ANN_X0 + 32.5;  ANN_Y0 = 0;  ANN_Y1 = 62;
BX0 = -wall;  BX1 = ANN_X1 + wall;
BY0 = -wall;  BY1 = RL + wall;
BZ0 = -floor_t;
LID_CZ = RT - collar;
LX1 = BX1 + 0.4 + wall;
LY0 = BY0 - 0.4 - wall;
LY1 = BY1 + 0.4 + wall;

/* ---------- helpers ---------- */
module box(x0, x1, y0, y1, z0, z1) {
    translate([x0, y0, z0]) cube([x1-x0, y1-y0, z1-z0]);
}

/* ====================== BASE ====================== */
module base() {
    difference() {
        box(BX0, BX1, BY0, BY1, BZ0, RT);
        // hueco del mando
        box(-clear, RW+clear, -clear, RL+clear, 0, RT+2);
        // abertura de insercion del mando por el extremo +Y
        box(-clear, RW+clear, RL+clear-0.01, BY1+1, 0, RT+2);
        // hueco del NodeMCU (58 x 31)
        box(ANN_X0, ANN_X1, ANN_Y0, ANN_Y1, 0, RT+2);
        // ranura de cable USB (pared -Y del hueco ESP)
        box(57, 70, BY0-1, ANN_Y0+1, 4.5, 12.5);
    }
}

/* ====================== TAPA ====================== */
module lid() {
    union() {
        // 1) cascara: bloque exterior menos collar y cavidades
        difference() {
            box(LX0, LX1, LY0, LY1, LID_CZ, LID_TOP);
            // collar de encaje sobre la base
            box(BX0-0.4, BX1+0.4, BY0-0.4, BY1+0.4, LID_CZ-1, RT);
            // cavidad del mando + torre del servo (izquierda)
            box(X_SERVO_IN0, RW, 0, RL, RT, LID_CEIL);
            // cavidad del ESP (anexo derecho)
            box(ANN_X0, ANN_X1, ANN_Y0, ANN_Y1, RT, LID_CEIL);
            // paso de cables servo -> ESP (muesca en el techo sobre la pared)
            box(RW-2, ANN_X0+2, 20, 34, LID_CEIL-6, LID_CEIL+1);
            // ranura USB en el faldon de la tapa
            box(57, 70, LY0-1, ANN_Y0+1, 4.5, 12.5);
        }
        // 2) soporte del servo: placa + 2 nervios (se une al techo)
        difference() {
            union() {
                box(PLATE_X0, PLATE_X1, PLATE_Y0, PLATE_Y1, RT+1, LID_TOP);
                // 2 nervios placa -> pared izquierda
                box(X_SERVO_IN0-0.5, PLATE_X0+0.5, PIVOT_Y-11, PIVOT_Y-9, PIVOT_Z-1.5, PIVOT_Z+1.5);
                box(X_SERVO_IN0-0.5, PLATE_X0+0.5, PIVOT_Y+9, PIVOT_Y+11, PIVOT_Z-1.5, PIVOT_Z+1.5);
            }
            // hueco del cuerpo del servo en la placa
            box(PLATE_X0-1, PLATE_X1+1, BODY_Y0-0.25, BODY_Y1+0.25,
                BODY_Z0-0.25, BODY_Z1+0.25);
            // taladros M2 (ranura vertical +-1.5) para las orejas
            for (s = [-1, 1]) {
                hull() {
                    translate([PLATE_X0-1, PIVOT_Y + s*SG_EAR_SEP/2, EAR_HOLE_Z-1.5])
                        rotate([0,90,0]) cylinder(d=1.8, h=PLATE_X1-PLATE_X0+2);
                    translate([PLATE_X0-1, PIVOT_Y + s*SG_EAR_SEP/2, EAR_HOLE_Z+1.5])
                        rotate([0,90,0]) cylinder(d=1.8, h=PLATE_X1-PLATE_X0+2);
                }
            }
        }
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
    translate([0, PIVOT_Y, PIVOT_Z]) rotate([ang, 0, 0])
        color(col) box(X_FACE, X_FACE+2.5, -R_HORN, R_HORN, -2, 2);
}
module servo_ghost() {
    color([0.15, 0.15, 0.2, 0.5]) box(X_BODY0, X_FACE, BODY_Y0, BODY_Y1, BODY_Z0, BODY_Z1);
    color([0.15, 0.15, 0.2, 0.5]) box(X_FACE, X_SHAFT, PIVOT_Y-2, PIVOT_Y+2, PIVOT_Z-2, PIVOT_Z+2);
    // aspa doble original en 3 posiciones
    horn_ghost(0, [0.95, 0.45, 0.15]);
    horn_ghost(TH_SWEEP, [0.1, 0.55, 0.5, 0.55]);
    horn_ghost(-TH_SWEEP, [0.75, 0.1, 0.3, 0.55]);
}
module demo() {
    color([0.25, 0.55, 0.85]) base();
    color([0.55, 0.65, 0.75]) lid();
    remote_ghost();
    servo_ghost();
}

if (part == "base")      base();
else if (part == "lid")  lid();
else                     demo();
