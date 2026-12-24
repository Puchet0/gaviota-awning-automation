# Gaviota Awning Automation — ESP8266 + MG90S servo pressing a Gaviota Elite remote

Make a **Gaviota Elite RF awning remote** work with **Home Assistant**, without modifying
the remote: a **micro servo (MG90S)** physically presses its ▲ / ▼ buttons with the
servo's own **double horn**, driven by a **NodeMCU V3 (ESP8266)** running **ESPHome**.
A 3D-printed **base** holds the remote and the ESP; the servo lies on its side on the base and is screwed by its mounting ears into two printed posts. A **thin lid** (2.5 mm plate + 8 mm skirt + a raised canopy over the servo) covers everything; the remote slides in from the **USB-C face (-Y)** and is kept down by two **retention lips** over its edges.

No RF sniffing, no protocol decoding, no soldering to the remote: the remote stays
intact inside the tray and keeps its own radio link to the awning motor. Pressing the
physical buttons means it works on **whatever channel/frequency the remote is set to**
(the long ◁ ▷ channel button is left untouched).

## Features

- Two actions in Home Assistant and in the node's own web page: **Close awning (▲)**
  and **Open awning (▼)**, plus an optional `cover` entity (`ha/cover_toldo.yaml`).
- **Live tuning from the web UI / HA**: servo angle for each button, rest angle and
  hold time are `number` entities stored in flash (no recompile to calibrate).
- **Parametric OpenSCAD enclosure** (`cad/carcasa.scad`): remote tray, ESP bay, servo
  cradle sized from the MG90S datasheet, swept-horn clearance, printable without supports.
- No credentials in this repo: WiFi/OTA secrets go in `firmware/secrets.yaml`
  (git-ignored); see `firmware/secrets.yaml.example`.

## Bill of materials

| Qty | Part |
|---|---|
| 1 | NodeMCU V3 ESP8266 (CH340) + 5 V ≥ 1 A USB charger + micro-USB cable |
| 1 | MG90S micro servo (metal gear) with its stock **double horn** and screw |
| 1 | Gaviota Elite awning remote (125 × 45 × 15 mm in this build; 15/16 channels) |
| 2 | M2×8 screws for the servo ears |
| 1 | 470–1000 µF electrolytic capacitor across 5 V / GND next to the servo |
| 3 | female-to-male dupont wires (servo connector → board pins) |
| — | ~105 g PLA/PETG (base 53 g + lid 52 g), 0.2 mm layers |

## What to print (2 parts)

| Part | File | Qty | Print orientation | Ender-3 0.4/0.2 mm |
|---|---|---|---|---|
| **Base** | `cad/stl/base.stl` | 1 | **as modelled** — flat bottom on the bed | 4 h 57 min · 53 g |
| **Lid** (with servo canopy) | `cad/stl/lid.stl` | 1 | **upside down**: rotate 180° around X so the 2.5 mm plate lies on the bed (skirt + canopy rise from it) | 4 h 24 min · 52 g |

- PLA or PETG, **0.2 mm** layers, **3 perimeters**, **20 % infill**, **no supports**. The only bridge is the canopy roof (~32 × 36 mm) on the last layers; if your printer sags there, add "support from build plate" limited to the canopy interior.
- Total ≈ **9 h 20 min**, ~**105 g** of filament.
- STLs and the pre-sliced G-code are in `cad/stl/` and `cad/gcode/` (G-code already rotated: `lid.gcode` is sliced upside down).
- After printing, remove any strings; check that the two M2 posts' holes are open (run a 1.8 mm drill bit by hand if not).


## How it works (in 30 seconds)

```
Home Assistant button / node web page
        │  button.toldo_gaviota_cerrar_toldo  (▲)   or   ..._abrir_toldo  (▼)
        ▼
ESPHome script:  servo.write( angle )   →   wait `mantener pulsado` (500 ms)   →   servo.write( reposo 80° )
        ▼
MG90S horn rotates ±~28°: one arm pushes the ▲ or ▼ button, the other arm rises
        ▼
Gaviota Elite remote sends its own RF code to the awning motor   →   motor runs
        ▼
horn returns to rest and releases the button   →   motor stops
```

The remote is never opened, sniffed or modified: whatever channel/frequency it is set to keeps working.

## How the mechanism works (servo on its side)

The servo lies **sideways**: its output shaft is **horizontal, along the remote's width**,
above the pause (□) button; the double horn swings in the remote's length–height plane.

| Position | Servo angle | Result |
|---|---|---|
| Rest | 80° | horn horizontal, ~8 mm above the button face — touches nothing |
| **Close awning** | 33° | left arm (at ▲) goes down and presses **▲**; hold 500 ms; back to 80° |
| **Open awning** | 135° | right arm (at ▼) goes down and presses **▼**; hold 500 ms; back to 80° |

- The opposite arm of the double horn rises by the same amount (~8 mm): leave that space free above the horn.
- Servo body rests 2 mm above the remote face (`SG_BASE_Z = RT + 2`), as in the original build with tape; the two posts hold it at that height.
- Servo pivot sits at **X = 26 mm, Y = 63 mm** (centre of the button column / pause button), so the two ear posts are 10.2 mm long (15.2 mm before shifting the servo 5 mm toward the ESP).
- The pause button is never pressed: releasing the button is what stops the motor.
- **The angles are specific to my build.** Button centres were measured at 48.5 / 63 /
  77 mm from the top edge of the remote (button column X = 26 mm), horn radius R = 16 mm, pivot 8 mm above the
  button face; the 33° / 135° / 80° / 500 ms values were calibrated on the bench for my
  remote and servo. **Measure your remote and horn** and tune with the web numbers (below).

### PWM range trap (if the horn falls short)

`servo:` uses `min_level: 3%` / `idle_level: 7.5%` / `max_level: 12%` (600 / 1500 /
2400 µs). With the usual 5 %–10 % (1000–2000 µs) an MG90S (~500–2500 µs for 180°) only
turns about half the commanded angle — the horn touches the button without pressing it.
After widening, degrees map cleanly: `servo.write level = (deg − 90) / 90`.

## Wiring — MG90S to NodeMCU V3

| Servo wire | NodeMCU V3 pin | Note |
|---|---|---|
| brown / black | **GND** | common ground |
| red | **VU** or **VIN** | 5 V from USB — never 3V3 |
| orange / yellow | **D5** (GPIO14) | PWM signal |

Add the 470–1000 µF capacitor between 5 V and GND close to the servo. Power the board
from a 5 V ≥ 1 A USB charger. If the servo twitches or resets the board, power the
servo from a separate 5 V supply with a common ground. Wiring diagram:
`cad/conexion-servo.html`.

## Firmware (ESPHome)

1. Edit `firmware/secrets.yaml.example` → copy to `firmware/secrets.yaml` and fill your
   WiFi SSID/password and an OTA password (used for OTA uploads and the fallback AP).
2. Flash: `esphome run firmware/toldo-gaviota.yaml`.
3. Home Assistant discovers the node (ESPHome integration). Entities (rename the `name:`
   fields to English in your copy if you prefer other labels):

| Entity | Meaning |
|---|---|
| `button.toldo_gaviota_cerrar_toldo` | presses ▲ — closes/retracts the awning |
| `button.toldo_gaviota_abrir_toldo` | presses ▼ — opens/extends the awning |
| `number.toldo_gaviota_cerrar_angulo` | servo angle for ▲ (default 33°, range 0–180) |
| `number.toldo_gaviota_abrir_angulo` | servo angle for ▼ (default 135°, range 0–180) |
| `number.toldo_gaviota_reposo_angulo` | rest angle (default 80°) — moves the horn immediately when changed |
| `number.toldo_gaviota_mantener_pulsado` | hold time in ms (default 500) |

Calibration recipe: change a number, press the matching button, watch the horn. Values
are stored in flash and survive reboots/OTA. If an action does the opposite, invert the
corresponding angle around 90°. If even ±60° does not reach a button, the geometry
(button position / horn radius) needs fixing in the OpenSCAD model, not the numbers.

The node also serves a small web page at `http://<device-ip>/` with the buttons and the
four numbers (no password by default — add `web_server: auth:` if you expose it).

## Home Assistant `cover` (optional)

Paste `ha/cover_toldo.yaml` (or copy it into a package):

- `open_cover` → presses **Abrir toldo** (▼)
- `close_cover` → presses **Cerrar toldo** (▲)
- `optimistic: true` — no position feedback. A physical press of the remote desyncs
  the state; that is expected. No `stop_cover`: the horn releases after the hold time.

## 3D-printed enclosure

| File | Print orientation | Notes |
|---|---|---|
| `cad/stl/base.stl` | as modelled | remote tray (remote enters from the -Y face, the USB-C side), retention lips 1.5 mm over both remote edges (z 15.4–16.8), ESP 58×31 bay on a 2 mm shelf (`ESP_PED`) with the USB-C slot at z 1.5–10.5 (x 54–73), a 2.4 mm dividing wall at y = 62 (stop for the ESP) and a hollow bay behind it up to the end wall (saves filament), two cantilevered servo posts with slotted M2 pilot holes, 6 clip pockets (0.75 mm deep, z 9.9–13.1) on both long walls (y = 26, 104) and the +Y wall (x = 18, 58) |
| `cad/stl/lid.stl` | **upside down** (rotate 180° X; plate on the bed) | thin lid: 2.5 mm plate (z 17.5–20), 8 mm skirt around the base (0.4 mm clearance) with 6 snap clips (0.75 mm wedges, 8 mm long, z 10.3–12.7) that click into pockets in the base walls, arch over the remote entry at the -Y face, and a canopy (walls + roof, inner ceiling z 41.3, top z 43.8) that fully covers the servo and horn over x 21.1–58.9 / y 42.6–83.4 (window x 23.5–56.5 / y 45–81) |

PLA or PETG, 0.2 mm layers, 3 perimeters, 20 % infill. Re-export after changing parameters:

```
openscad -o cad/stl/base.stl -D 'part="base"' cad/carcasa.scad
openscad -o cad/stl/lid.stl  -D 'part="lid"'  cad/carcasa.scad
openscad -o demo.stl -D 'part="demo"' cad/carcasa.scad   # assembled preview (not for printing)
```

### Customising the CAD (`cad/carcasa.scad`)

| Group | Parameters (top of file) |
|---|---|
| Remote | `RL`, `RW`, `RT` (length, width, thickness), `BTN_UP`, `BTN_PAUSE`, `BTN_DN` (button centres from the top edge), `BTN_PROTRUDE`, `X_COL` (button column X) |
| Printing / ESP | `clear`, `wall`, `floor_t`, `ESP_PED` (ESP shelf height), `USB_X0/X1`, `USB_Z0/Z1` |
| MG90S datasheet | `SG_LEN`, `SG_WID`, `SG_HGT`, `SG_SHAFT`, `SG_EAR_BOT`, `SG_EAR_T`, `SG_EAR_SEP`, `SG_SHAFT_OFF`, `SG_BACK_GAP` |
| Servo placement | `PIVOT_X`, `SG_FACE_X`, `SG_BASE_Z` (body bottom = face + 2 mm), `SHORT_END_DOWN` (shaft 5.8 mm from the short end), `R_HORN`, `TRAVEL`, `EAR_Z` (ear hole height, 0 = auto), `EAR_SLOT` |
| Servo mount | `POST_T`, `FIN_Y`, `FIN_Z0`, `FIN_Z1`, `HOLD_D`, `HOLD_DEPTH` — two posts hanging from the right block over the remote (1.5 mm above its face) with M2 self-tapping pilot holes; the ear tabs sit between the servo body and the posts |
| Lid & lips | `LID_T`, `LID_Z0`, `LID_SK`, `LID_CL`, `WIN_X0/X1`, `WIN_Y0/Y1` (canopy opening), `LID_CEIL`, `LID_TOP` (canopy heights), `LIP_W`, `LIP_Z0`, `LIP_Z1` (remote retention lips) |
| Snap clips | `CLIP_D`, `CLIP_L`, `CLIP_Z0/Z1`, `CLIP_CH`, `POCK_D`, `POCK_Z0/Z1`, `CLIP_SIDE_Y`, `CLIP_END_X` |

The model `echo()`es the sweep angle, the servo angles and where each horn tip lands, so
you can check `|tip_Y − BTN_Y| < 4 mm` before printing. CAD comments are in Spanish.
`cad/corte.scad` is a debug cross-section helper (`-D 'corte_x=13.5'`); diagrams
(`cad/vista-mecanismo.html`) are labelled in Spanish too.

## Assembly (10 min)

1. **Print** `base.stl` and `lid.stl` (see *What to print* above).
2. **Remote**: slide it into the tray from the **-Y face** (the USB-C side): its lower end goes in first; the screen edge ends flush with the -Y face and both long edges slide under the two **retention lips** (the remote cannot lift out).
3. **ESP**: lay the NodeMCU V3 in its bay on the 2 mm shelf, USB-C connector facing the -Y slot; it is trapped between the -Y wall and the divider wall at y = 62 (it cannot slide back).
4. **Servo**: remove the horn. Slide the servo in from above, shaft pointing at the remote over the pause button, its two **ear tabs against the left face of the two posts**; drive **2 × M2×8 self-tapping screws** from the left through the ears into the posts. Push the double horn onto the spline pointing along the remote (at rest = `reposo` 80°) and fit its centre screw.
5. **Wires**: servo brown → GND, red → VU/VIN (5 V), orange → D5 (GPIO14); 470–1000 µF capacitor across 5 V/GND (see *Wiring*).
6. **Lid**: press it down so the 6 clips on the skirt click into the pockets of the base walls; the canopy covers the servo. To open, pry one corner up (the skirt flexes).
7. **Calibrate** from the node's web page (`http://<device-ip>/`) or HA: press *Cerrar toldo* → ▲ must be pressed; tweak `cerrar angulo` until the arm just presses the button; same for *Abrir toldo* / `abrir angulo`; adjust `reposo` so the horn touches nothing; set `mantener pulsado` (~500–800 ms).


## Repo layout

```
.
├── README.md
├── .gitignore
├── firmware/
│   ├── toldo-gaviota.yaml        ESPHome node (buttons + tuning numbers)
│   └── secrets.yaml.example      copy to secrets.yaml (git-ignored)
├── ha/
│   └── cover_toldo.yaml          optional template cover for Home Assistant
└── cad/
    ├── carcasa.scad              parametric OpenSCAD model (base + servo posts)
    ├── corte.scad                cross-section debug slice
    ├── vista-mecanismo.html      side section + top view diagram
    ├── visor-3d.html             interactive 3D viewer of base.stl (drag/zoom, fit ghosts)
    ├── conexion-servo.html       wiring diagram
    └── stl/
        ├── base.stl
        └── lid.stl
```


## Pre-sliced G-code (Creality Ender-3, 0.4 mm nozzle, PLA)

| File | Time | Filament |
|---|---|---|
| `cad/gcode/base.gcode` (as modelled) | 4 h 57 m | 53 g |
| `cad/gcode/lid.gcode` (pre-rotated upside down) | 4 h 24 m | 52 g |

Sliced with PrusaSlicer 2.9 using the bundled **Creality Ender-3 (0.4 mm nozzle)** printer profile, `0.20 mm NORMAL` print profile (3 perimeters, 20 % infill), `Generic PLA` filament (205 °C / 60 °C), Marlin G-code. Re-slice the STLs with your own printer profile if yours is not an Ender-3 / Marlin-compatible machine.


## Saving the numbers (ESP8266 gotcha)

The four `number` entities use `restore_value: true`. On ESP8266 ESPHome stores such preferences in **RTC memory by default**, which is lost on a power cycle (values come back as the `initial_value` defaults). The YAML therefore sets:

```yaml
esp8266:
  restore_from_flash: true        # store entity preferences in flash (survives power loss)
preferences:
  flash_write_interval: 1s        # flush a changed number to flash within ~1 s
```

After changing a number, wait ~2 s before cutting power. Values changed in Home Assistant are sent to the node and saved the same way.

## Limitations

- No position feedback: Home Assistant state is optimistic; the physical remote's own
  state is separate.
- The servo stalls while pressing; keep the hold at ~0.5 s (max 1–2 s) and give the
  servo its own 5 V supply if the board browns out.
- The 3D model's servo numbers come from the TowerPro MG90S datasheet; clones may vary
  slightly — the ear holes are ±2 mm slots on purpose.
- Servo mounting order: slide the servo in from above with the horn off, ears against
  the two posts, drive 2 × M2 self-tapping screws from the left through the ears, then
  fit the double horn with its centre screw.
