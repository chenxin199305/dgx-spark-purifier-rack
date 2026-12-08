// ============================================================================
//  DGX Spark x4 rack for the Mi Whole-Effect Air Purifier -- v2
//  Front-to-back airflow: purifier plenum -> front duct -> perforated plate ->
//  each Spark front -> open rear exhaust.  Four drop-on corner caps clip
//  over the purifier corners.  PSU caddy is on the right, screwed to the base.
//  All dimensions in millimetres.  Z is up.  Purifier top surface = z0.
//  Tower centre = (-50, 0).  Caddy centre = (105, 0).
//  Target printer: Bambu Lab H2C, 330 x 320 x 320, 0.4 mm, PETG.
// ============================================================================

// ---------------------------------------------------------------- printer ---
h2c_bed_x        = 330;
h2c_bed_y        = 320;
h2c_bed_z        = 320;
print_margin     = 5;

// --------------------------------------------------------------- purifier ---
purifier_w          = 350;
purifier_d          = 350;
purifier_h          = 736;
purifier_ref_h      = 20;
purifier_top_t      = 12;
purifier_plinth_h   = 30;
purifier_wheel_d    = 36;
purifier_wheel_h    = 24;
purifier_corner_r   = 22;
purifier_grille_d   = 7;
base_purifier_gap   = (purifier_w - 300) / 2;  // 25 mm

// ------------------------------------------------------------------- base ---
base_w           = 300;
base_d           = 300;
base_plate_t     = 8;
base_top_z       = 28;
base_plate_z0    = base_top_z - base_plate_t;   // 20
base_foot_h      = 20;
base_foot_d      = 36;
base_foot_xy     = 125;
base_corner_r    = 12;
base_feet        = [[-base_foot_xy,-base_foot_xy],
                    [ base_foot_xy,-base_foot_xy],
                    [-base_foot_xy, base_foot_xy],
                    [ base_foot_xy, base_foot_xy]];
base_hole_d      = 30;
base_grid_i      = [-2.5,-1.5,-0.5,0.5,1.5,2.5];
base_grid_pitch  = 44;
base_skip_clear  = 2;
base_rod_boss_d  = 18;
base_text_depth  = 0.7;
base_text_size   = 5;

// Extra plenum feed holes under the tower front duct.
plenum_hole_y    = -88;
plenum_hole_x    = [-110, -60, -10];

// ------------------------------------------------------------ M4 hardware ---
rod_d            = 4;
rod_hole_d       = 4.5;
rod_len          = 300;
rod_offset_x     = 88;                 // +/-88 about tower centre x=-50
rod_offset_y     = 92;                 // +/-92 about tower centre y=0
rod_xy_local     = [[-rod_offset_x,-rod_offset_y],
                    [ rod_offset_x,-rod_offset_y],
                    [-rod_offset_x, rod_offset_y],
                    [ rod_offset_x, rod_offset_y]];
rod_z_bottom     = 18;
rod_z_top        = rod_z_bottom + rod_len;   // 318
nut_af           = 7.0;
nut_h            = 3.2;
washer_od        = 9.0;
washer_t         = 1.0;
acorn_d          = 9.5;
acorn_h          = 8.0;
base_nut_cb_d    = 9.5;
base_nut_cb_depth= 4.5;

// ---------------------------------------------------------- corner caps -----
// Four drop-on corner caps.  Each cap is screwed under one base corner (2x M4)
// and clips over one purifier corner with two flexible fins and under-edge lips.
// The cap local origin is the cap wall inner face, 2 mm outside the purifier.
cap_clear        = 2;
cap_origin       = purifier_w/2 + cap_clear;   // 177
cap_wall_t       = 3;
cap_w            = 61;                 // wall span from the corner
cap_bottom_z     = -25;
cap_top_z        = 20;
cap_flange_w     = 45;
cap_flange_z0    = 12;
cap_flange_z1    = 20;
cap_fin_t        = 1.5;
cap_fin_len      = 22;
cap_fin_y0       = -54;
cap_fin_y1       = -32;
cap_fin_z0       = -12;
cap_fin_z1       = 2;
cap_lip_t        = 3.0;
cap_lip_z0       = -12;
cap_lip_z1       = -9;
cap_screw_xy     = [[-42,-42],[-32,-32]];  // both under the base edge
caddy_base_screw_y = 106;

// ------------------------------------------------------------------ tower ---
tower_cx         = -50;
tower_cy         = 0;
tower_w          = 200;
tower_d          = 200;
module_count     = 4;
module_pitch     = 70;
tray_t           = 6;
tray0_z          = base_top_z;          // 28
side_wall_t      = 3;
front_wall_t     = 3;
plate_t          = 3;
front_plenum_d   = 23;                  // y=-100..-76
host_bay_d0      = -70;                 // host front (local)
host_bay_d1      = 80;                  // host rear (local)
rear_gap         = 20;                  // y=80..100
plate_y0         = -74;
plate_y1         = -70;
rail_w           = 20;
rail_t           = 5;
front_stop_y     = [-70, -64];
module_h         = 70;
cap_z0           = tray0_z + module_count * module_pitch;  // 308
cap_h            = 8;
stack_top        = cap_z0 + cap_h;      // 316
post_w           = 16;                  // corner bosses
post_h           = 70;
rod_boss_local   = [[-88,-92],[88,-92],[-88,92],[88,92]];
plate_hole_d     = 6;
plate_hole_pitch = 10;                  // 15 x 5 grid, centres x=-125..25, z=5..55
plate_hole_x0    = -70;
plate_hole_z0    = 5;
plate_hole_nx    = 15;
plate_hole_nz    = 6;
cable_slot_y0    = 70;
cable_slot_y1    = 100;
cable_slot_h     = 12;
cap_chamfer      = 1.0;
acorn_recess_d   = 10;
acorn_recess_depth = 3;
cap_label        = "DGX SPARK x4";

// ------------------------------------------------------------------ spark ---
spark_w          = 150;
spark_d          = 150;
spark_h          = 50.5;
spark_mass       = 1.2;
recess_w         = spark_w + 3;
host_x0          = -75;                 // local to tower
host_x1          = 75;
spark_z0         = tray0_z + rail_t;    // 33
spark_clear_side = (tower_w - 2*side_wall_t - spark_w) / 2;  // 22

// -------------------------------------------------------- PSU caddy --------
caddy_w          = 90;
caddy_d          = 220;
caddy_cx         = 105;
caddy_cy         = 0;
caddy_x0         = caddy_cx - caddy_w/2;   // 60
caddy_x1         = caddy_cx + caddy_w/2;   // 150
caddy_y0         = caddy_cy - caddy_d/2;   // -110
caddy_y1         = caddy_cy + caddy_d/2;   // 110
caddy_body_h     = 115;
caddy_foot_h     = 10;
caddy_top_z      = base_top_z + caddy_foot_h + caddy_body_h;  // 153
caddy_corner_r   = 8;
caddy_floor_t    = 5;
caddy_foot_d     = 20;
caddy_feet_local = [[-30,-95],[30,-95],[-30,95],[30,95]];
caddy_floor_z0   = 0;
caddy_floor_z1   = caddy_floor_t;       // 5
caddy_local_top  = caddy_body_h;        // 115
psu_bottom_z     = base_top_z + caddy_foot_h + caddy_floor_t;  // 43

slot_w           = 36;
slot_d           = 101;
slot_h           = 105;
slot_cx          = [-19.5, 19.5];
slot_cy_local    = [-52, 52];
slot_front_local = [-102.5, 1.5];
slot_corner_r    = 2;
slot_wall_x      = (caddy_w - (2*slot_w + 3)) / 2;  // 6
slot_wall_y      = (caddy_d - (2*slot_d + 3)) / 2;  // 6
divider_t        = 3;
cable_notch_w    = 20;
cable_notch_d    = 10;
caddy_vent_w     = 6;
caddy_vent_h     = 60;
caddy_vent_z0    = 30;
caddy_vent_z1    = 90;
caddy_screw_x    = [-10, 10];
caddy_screw_y    = 104;                 // through the end walls / lid
caddy_pilot_d    = 2.5;
caddy_pilot_depth= 8;
caddy_tab_screw_z = [7, 14];   // local; global 45/52

// ----------------------------------------------------------- PSU adapter ---
psu_w            = 99;
psu_d            = 99;
psu_t            = 35.2;
psu_h            = 99;
psu_mass         = 0.542;
psu_clear_x      = (slot_w - psu_t) / 2;    // 0.4 mm/side (36 vs 35.2)
psu_clear_y      = (slot_d - psu_w) / 2;    // 1.0 mm/side (101 vs 99)
psu_clear_z      = slot_h - psu_h;          // 6

// ------------------------------------------------------------- caddy lid ---
lid_w            = 90;
lid_d            = 220;
lid_t            = 6;
lid_corner_r     = 8;
lid_lip_h        = 2;
lid_lip_w        = 78;
lid_lip_d        = 208;
lid_lip_wall     = 5;
lid_z0           = caddy_top_z;
lid_z1           = lid_z0 + lid_t;
lid_label        = "PSU 4x 240W";
ac_slot_w        = 20;
ac_slot_d        = 12;
ac_slot_x        = [-19.5, 19.5];
ac_slot_y        = [-52, 52];
lid_screw_d      = 3.2;

// -------------------------------------------------------------- post clip ---
clip_w           = 30;
clip_d           = 36;
clip_h           = 12;
clip_bore        = 16.4;                // 16 mm boss + 0.4
clip_mouth       = 14.8;
clip_cable_d     = 5.2;
clip_cable_y     = -12;
clip_cable_slot  = 3.2;
clip_count       = 4;
clip_z           = [84, 154];

// --------------------------------------------------------------- derived ---
rod_xy_global    = [for (p = rod_xy_local) [p[0] + tower_cx, p[1] + tower_cy]];
tower_x0         = tower_cx - tower_w/2;   // -150
tower_x1         = tower_cx + tower_w/2;   // 50
tower_y0         = tower_cy - tower_d/2;   // -100
tower_y1         = tower_cy + tower_d/2;   // 100
tower_caddy_gap  = caddy_x0 - tower_x1;    // 10
tray_levels      = [for (i = [0:module_count-1]) tray0_z + i*module_pitch];
spark_levels     = [for (i = [0:module_count-1]) spark_z0 + i*module_pitch];
psu_xy_global    = [for (x = slot_cx) for (y = slot_cy_local) [x + caddy_cx, y + caddy_cy]];

// ----------------------------------------------------------------- utils ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function min_d(p, pts) = min([for (q = pts) d2(p,q)]);
function base_hole_ok(p) =
    !(abs(p[0] - (caddy_x0+caddy_x1)/2) <= caddy_w/2 + base_hole_d/2 + base_skip_clear &&
      p[1] >= caddy_y0 - base_hole_d/2 - base_skip_clear &&
      p[1] <= caddy_y1 + base_hole_d/2 + base_skip_clear)
    && min_d(p, base_feet) > base_hole_d/2 + base_foot_d/2 + base_skip_clear
    && min_d(p, rod_xy_global) > base_hole_d/2 + base_rod_boss_d/2 + base_skip_clear;

base_hole_xy = [for (ix = base_grid_i) for (iy = base_grid_i)
                  let (p = [ix*base_grid_pitch, iy*base_grid_pitch])
                  if (base_hole_ok(p)) p];

base_all_holes = concat(base_hole_xy,
                        [for (x = plenum_hole_x) [x, plenum_hole_y]]);

// ------------------------------------------------------------- validation ---
module validate() {
    assert(recess_w == spark_w + 3, "spark recess must be 3 mm larger");
    assert(psu_t < slot_w && psu_w < slot_d && psu_h < slot_h, "PSU does not fit");
    assert(tower_x0 >= -base_w/2 && tower_x1 <= base_w/2, "tower overhangs base X");
    assert(tower_y0 >= -base_d/2 && tower_y1 <= base_d/2, "tower overhangs base Y");
    assert(caddy_x1 <= base_w/2, "caddy overhangs base X");
    assert(caddy_y0 >= -base_d/2 && caddy_y1 <= base_d/2, "caddy overhangs base Y");
    assert(tower_caddy_gap >= 10, "tower/caddy gap");
    assert(tray_levels[0] == 28 && tray_levels[3] == 238, "tray levels");
    assert(cap_z0 == 308 && stack_top == 316, "cap height");
    assert(rod_z_top > stack_top, "rod above cap");
    assert(rod_z_top - (stack_top - acorn_recess_depth) >= 4, "acorn engagement");
    assert(base_w <= h2c_bed_x - 2*print_margin, "base X");
    assert(base_d <= h2c_bed_y - 2*print_margin, "base Y");
    assert(tower_w <= h2c_bed_x - 2*print_margin, "module X");
    assert(tower_d <= h2c_bed_y - 2*print_margin, "module Y");
    assert(caddy_d <= h2c_bed_y - 2*print_margin, "caddy Y");
    assert(caddy_w <= h2c_bed_x - 2*print_margin, "caddy X");
    assert(lid_w <= h2c_bed_x - 2*print_margin && lid_d <= h2c_bed_y - 2*print_margin, "lid");
    assert(cap_w <= h2c_bed_x - 2*print_margin, "cap X");
    assert(2*slot_w + 3 + 2*slot_wall_x == caddy_w, "caddy X layout");
    assert(2*slot_d + 3 + 2*slot_wall_y == caddy_d, "caddy Y layout");
}

module report() {
    echo(str("CHECK|base_holes|", len(base_all_holes)));
    echo(str("CHECK|spark_clear_side|", spark_clear_side));
    echo(str("CHECK|psu_clear_x|", psu_clear_x));
    echo(str("CHECK|psu_clear_y|", psu_clear_y));
    echo(str("CHECK|psu_clear_z|", psu_clear_z));
    echo(str("CHECK|tower_caddy_gap|", tower_caddy_gap));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|acorn_engagement|", rod_z_top - (stack_top - acorn_recess_depth)));
    echo(str("CHECK|cap_w|", cap_w));
echo(str("CHECK|cap_clear|", cap_clear));
    echo(str("CHECK|base_to_top_edge|", base_purifier_gap + 0));
}
