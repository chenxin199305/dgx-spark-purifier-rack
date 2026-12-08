// ============================================================================
//  DGX Spark x8 swastika (C4) rack for the Mi Whole-Effect Air Purifier -- v4
//  Four twin host bays in 90-deg pinwheel, one central plenum hub, eight PSUs
//  upright in four concave-corner caddies hugging the outline.
//  Front-to-back airflow per host: pad window -> base plenum -> hub ->
//  distribution plate -> host front -> open rear tips.
//  All dimensions in millimetres.  Z is up.  Purifier top surface = z0.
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
base_purifier_gap   = (purifier_w - 300) / 2;  // 25, kept for the ref floor

// ------------------------------------------------------------------- base ---
// Four printed quadrants, butt-joined under the hub and bolted with lap tabs.
base_w           = 440;
base_d           = 440;
base_q           = 220;                 // quadrant size
base_plate_t     = 8;
base_top_z       = 28;
base_plate_z0    = base_top_z - base_plate_t;   // 20
base_foot_h      = 20;
base_foot_d      = 36;
base_foot_xy     = 190;
base_outer_r     = 12;
base_lap_w       = 46;
base_lap_d       = 60;
base_lap_screw   = 18;
base_hole_d      = 30;
base_grid_i      = [-3,-2,-1,0,1,2,3];
base_grid_pitch  = 44;
base_skip_clear  = 2;
base_rod_boss_d  = 18;
base_text_depth  = 0.7;
base_text_size   = 5;

// ------------------------------------------------------------ M4 hardware ---
rod_d            = 4;
rod_hole_d       = 4.5;
rod_len          = 180;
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
cap_clear        = 2;
cap_origin       = purifier_w/2 + cap_clear;   // 177
cap_wall_t       = 3;
cap_w            = 61;
cap_bottom_z     = -25;
cap_top_z        = 20;
cap_flange_w     = 45;
cap_flange_z0    = 12;
cap_flange_z1    = 20;
cap_fin_t        = 2.5;
cap_fin_len      = 22;
cap_fin_y0       = -54;
cap_fin_y1       = -32;
cap_fin_z0       = -12;
cap_fin_z1       = 2;
cap_lip_t        = 4.0;
cap_lip_z0       = -12;
cap_lip_z1       = -9;
cap_screw_xy     = [[-42,-42],[-32,-32]];

// ------------------------------------------------------------- hub / arms ---
core_post_w      = 40;                  // solid centre post
plen_w           = 117;                 // supply column (one per pair)
plen_d           = 40;
plen_r0          = core_post_w/2;       // 20
plen_r1          = plen_r0 + plen_d;    // 60: bay face
hub_face         = plen_r1;             // 60
hub_h            = 160;
hub_wall_t       = 3;
plate_in         = 6;
arm_w            = 117;
arm_d            = 150;
arm_len          = 150;
outer_r          = hub_face + arm_len;  // 210
arm_h            = 160;
slot_w           = 54.5;                // 50.5 host + 2/side
slot0_x          = 3;
slot1_x          = 59.5;
divider_t        = 2;
tray_t           = 5;                   // arm bottom shelf
host_bay_y0      = 0;                   // local, front
host_bay_y1      = arm_d;
spark_w          = 50.5;
spark_h          = 150;
spark_d          = 150;
spark_mass       = 1.2;
spark_z0         = base_top_z + tray_t; // 33
host_clear_side  = (slot_w - spark_w) / 2;
rail_w           = 20;
rail_t           = 5;
front_stop_y     = [-0.0, 6];           // front rail at the hub face
cap_z0           = base_top_z + arm_h;  // 188
cap_h            = 8;
stack_top        = cap_z0 + cap_h;      // 196
post_w           = 16;
rod_boss_local   = [[-8, 133], [125, 133]];
pillar_x0        = 117;
pillar_x1        = 133;
pillar_y0        = 125;
pillar_y1        = 141;
pillar_in_x0     = -16;
pillar_in_x1     = 0;
plate_t          = 4;
plate_inset      = 8;
win_z0           = 33;
win_z1           = 183;
win_w            = spark_w;
plate_hole_d     = 5;
plate_hole_nx    = 7;
plate_hole_nz    = 10;
plate_hole_x0    = 8.5;
plate_hole_z0    = 6;
acorn_recess_d   = 10;
acorn_recess_depth = 3;
cap_chamfer      = 1.0;
cap_label        = "DGX SPARK x2";

// -------------------------------------------------------- host bay holes ----
bay_hole_rows    = [20, 65, 110, 135];
bay_hole_x       = [28, 88];
bay_hole_d       = 26;

// ----------------------------------------------------------------- PSU bay --
// Two upright PSUs stacked per corner caddy (height 2 x 100 + shelf).
psu_w            = 99;                  // depth along X
psu_d            = 99;
psu_t            = 35.2;                // thickness along Y
psu_h            = 99;
psu_mass         = 0.542;
caddy_w          = 113;
caddy_d          = 49;
caddy_h          = 208;
caddy_z0         = base_top_z;
caddy_wall       = 6;
caddy_end_wall   = 6;
caddy_slot_w     = 37;
caddy_slot_d     = 101;
caddy_slot_h     = 100;
caddy_shelf_t    = 4;
caddy_floor_t    = 4;
caddy_slot_z     = [caddy_floor_t, caddy_floor_t + caddy_slot_h + caddy_shelf_t]; // 4, 108
caddy_x0         = arm_w + 20;          // 137: beside the bay, clear of the cap
caddy_y0         = 65;
caddy_cx         = caddy_x0 + caddy_w/2;
caddy_cy         = caddy_y0 + caddy_d/2;
caddy_notch_w    = 16;
caddy_notch_h    = 14;
caddy_vent_w     = 5;
caddy_vent_z     = [14, 118];
caddy_vent_h     = 16;
caddy_screw_xy   = [[3.5, 3], [109.5, 3], [3.5, 40], [109.5, 40]];
caddy_pilot_d    = 3.2;
caddy_pilot_depth= 4.5;

// ------------------------------------------------------------- load pad -----
plate_w          = 460;                 // carries feet under the arms
plate_d          = 460;
pad_t            = 6;
pad_window       = 208;
pad_slot_x0      = 172;
pad_slot_x1      = 186;
pad_slot_y1      = cap_origin + cap_wall_t + 1;   // 181
pad_slot_y0      = pad_slot_y1 - cap_w;

// ------------------------------------------------------------------ caps ----
module_reserve    = 0;
hub_cap_t        = 6;
hub_cap_label    = "DGX x8";
tray_w           = 140;
tray_d           = 140;
tray_h           = 25;
tray_wall        = 3;
tray_z0          = cap_z0 + hub_cap_t;
tray_label       = "BALLAST";

// ------------------------------------------------------------------ clips ---
clip_w           = 30;
clip_d           = 36;
clip_h           = 12;
clip_bore        = 16.4;
clip_mouth       = 14.8;
clip_cable_d     = 5.2;
clip_cable_y     = -12;
clip_cable_slot  = 3.2;
clip_count       = 8;
clip_z           = [84, 154];

// --------------------------------------------------------------- derived ---
rod_xy_all       = [for (k = [0:3], p = rod_boss_local)
                      [p[0]*cos(k*90) - p[1]*sin(k*90),
                       p[0]*sin(k*90) + p[1]*cos(k*90)]];
cap_xy_all       = [for (sx = [-1,1], sy = [-1,1], p = cap_screw_xy)
                      [sx*(cap_origin + p[0]), sy*(cap_origin + p[1])]];
rebate_c_all     = [for (k = [0:3], c = [80, 190], p = [[10, c], [c, 10]])
                      [p[0]*cos(k*90) - p[1]*sin(k*90),
                       p[0]*sin(k*90) + p[1]*cos(k*90)]];
caddy_screw_all  = [for (k = [0:3], p = caddy_screw_xy)
                      let (q = [caddy_x0 + caddy_d - p[1], caddy_y0 + p[0]])
                      rot2(k, q)];
feet_xy          = [for (k = [0:3]) [58*cos(k*90) - 192*sin(k*90),
                                      58*sin(k*90) + 192*cos(k*90)]];
base_cut         = 65;                  // corner chamfer leg
pad_cut          = 65;
tray_levels      = [base_top_z];
spark_levels     = [spark_z0];

// ----------------------------------------------------------------- utils ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function min_d(p, pts) = min([for (q = pts) d2(p,q)]);
function rot2(k, p) = [p[0]*cos(k*90) - p[1]*sin(k*90), p[0]*sin(k*90) + p[1]*cos(k*90)];

// Grid holes: keep them off feet, rods, cap screws and caddy screws.
function base_hole_ok(p) =
    min_d(p, feet_xy) > base_hole_d/2 + base_foot_d/2 + base_skip_clear
    && min_d(p, rod_xy_all) > base_hole_d/2 + base_rod_boss_d/2 + base_skip_clear
    && min_d(p, cap_xy_all) > base_hole_d/2 + 8
    && min_d(p, caddy_screw_all) > base_hole_d/2 + caddy_pilot_d/2 + 2
    && min_d(p, rebate_c_all) > 38;

grid_xy = [for (ix = base_grid_i) for (iy = base_grid_i)
             let (p = [ix*base_grid_pitch, iy*base_grid_pitch])
             if (base_hole_ok(p)) p];

function bay_xy_dummy() = 0;
bay_xy = [for (k = [0:3], x = bay_hole_x, y = bay_hole_rows)
            let (p = rot2(k, [x + 0, y + hub_face]))
            if (base_hole_ok(p)) p];

base_all_holes = concat(grid_xy, bay_xy);

// ------------------------------------------------------------- validation ---
module validate() {
    assert(slot_w == spark_w + 4, "host slot must be 2 mm/side larger");
    assert(plen_w == arm_w, "column and bay width");
    assert(plen_d >= plate_in + plate_t + 2, "column depth");
    assert(base_w == 2*base_q && base_d == 2*base_q, "quadrants make the base");
    assert(base_cut + base_foot_d/2 < base_q, "chamfer fits quadrant");
    assert(58 + 192 + base_foot_d/2 < base_w - base_cut - 5, "foot inside chamfer");
    assert(base_w - base_cut > 2*cap_origin + 8, "chamfer clears corner caps");
    assert(base_q <= h2c_bed_x - 2*print_margin, "quadrant X");
    assert(base_q <= h2c_bed_y - 2*print_margin, "quadrant Y");
    assert(arm_w + (pillar_x1 - pillar_x0) <= h2c_bed_x - 2*print_margin, "module X");
    assert(arm_d <= h2c_bed_y - 2*print_margin, "module Y");
    assert(core_post_w + 2*plen_r1 <= h2c_bed_x - 2*print_margin, "hub X");
    assert(caddy_w <= h2c_bed_x - 2*print_margin, "caddy X");
    assert(caddy_h <= h2c_bed_z - 2*print_margin, "caddy Z");
    assert(cap_z0 == 188 && stack_top == 196, "cap height");
    assert(rod_z_top - (stack_top - acorn_recess_depth) >= 4, "acorn engagement");
    assert(caddy_z0 + caddy_h < tray_z0 + tray_h + 54, "caddy below ballast");
    assert(caddy_x0 > pillar_x1 + 3, "caddy clears cap");
    assert(caddy_y0 + caddy_d < base_q - base_cut, "caddy inside pad");
    assert(caddy_slot_w > psu_t && caddy_slot_d > psu_w && caddy_slot_h > psu_h,
           "PSU does not fit");
    assert(caddy_slot_w + 2*caddy_wall == caddy_d, "caddy Y layout");
    assert(caddy_slot_d + 2*caddy_end_wall == caddy_w, "caddy X layout");
    assert(caddy_h == caddy_floor_t + caddy_shelf_t + 2*caddy_slot_h, "caddy stack");
        assert(pad_window/2 > plen_r1 + 20, "pad window feeds columns");
    assert(pad_window/2 < base_foot_xy - base_foot_d/2 - 2, "pad window under feet");
    assert(rod_xy_all[2][0] != 0, "rod transform");
}

module report() {
    echo(str("CHECK|base_holes|", len(base_all_holes)));
    echo(str("CHECK|spark_clear_side|", host_clear_side));
    echo(str("CHECK|psu_clear|", (caddy_slot_w - psu_t) / 2));
    echo(str("CHECK|overall_w|", 2*outer_r));
    echo(str("CHECK|overall_h|", tray_z0 + tray_h + 54));
    echo(str("CHECK|arm_d|", arm_d));
    echo(str("CHECK|caddy_h|", caddy_h));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|acorn_engagement|", rod_z_top - (stack_top - acorn_recess_depth)));
}
