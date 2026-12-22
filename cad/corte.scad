use <carcasa.scad>
// corte de depuracion en X = corte_x (por defecto 35, dentro de los postes)
corte_x = 35;
intersection() { base(); translate([corte_x, -40, -20]) cube([0.6, 210, 120]); }
