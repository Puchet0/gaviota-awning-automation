use <carcasa.scad>
// corte en X = corte_x (por defecto 13.5, la placa del servo)
corte_x = 13.5;
intersection() { lid(); translate([corte_x, -40, -20]) cube([0.6, 210, 120]); }
