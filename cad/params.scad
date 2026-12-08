// ============================================================================
//  DGX Spark x8 rack for the Mi Whole-Effect Air Purifier -- v3
//  Front-to-back airflow: purifier plenum -> front duct -> perforated plate ->
//  each Spark front -> open rear exhaust.  Two 4-slot towers, eight hosts
//  vertical.  Eight PSUs stand upright in two outboard side caddies bolted to
//  the base; the two top bays are now cable storage plus ballast trays.
//  Four drop-on corner caps clip over the purifier corners.
//  All dimensions in millimetres.  Z is up.  Purifier top surface = z0.
//  A 6 mm 820 x 340 pad spreads the load over the purifier top.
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
base_grid_i      = [-2,-1,0,1,2];
base_grid_pitch  = 44;
base_skip_clear  = 2;
base_rod_boss_d  = 18;
base_text_depth  = 0.7;
base_text_size   = 5;

// Extra plenum feed holes under the tower front duct.
plenum_hole_y    = -88;
plenum_hole_x    = [-85, -45, -5];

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
cap_fin_t        = 2.5;
cap_fin_len      = 22;
cap_fin_y0       = -54;
cap_fin_y1       = -32;
cap_fin_z0       = -12;
cap_fin_z1       = 2;
cap_lip_t        = 4.0;
cap_lip_z0       = -12;
cap_lip_z1       = -9;
cap_screw_xy     = [[-42,-42],[-32,-32]];  // both under the base edge

// ------------------------------------------------------------------ tower ---
// Four vertical host slots, side by side.  Host front is vertical and faces
// the front plenum; rear ports face the open back; hosts drop in from the top.
tower_cx         = 0;
tower_count      = 2;
tower_spacing    = 230;
tower_offsets    = [-115, 115];
tower_cy         = 0;
tower_w          = 230;
tower_d          = 174;
module_count     = 8;
module_h         = 160;
host_slot_count  = 4;
host_slot_w      = 54.5;               // 50.5 host + 2 mm/side
host_slot_pitch  = 56.5;
host_slot_cx     = [-84.75, -28.25, 28.25, 84.75];
tray_t           = 5;                  // bottom shelf
tray0_z          = base_top_z;          // 28
side_wall_t      = 3;
front_wall_t     = 3;
plate_t          = 4;
front_plenum_d   = 18;
host_bay_d0      = -65;                 // host front (local)
host_bay_d1      = 85;                  // host rear (local)
plate_y0         = -68;
plate_y1         = -64;
rail_w           = 20;
rail_t           = 5;
front_stop_y     = [-65, -59];
cap_z0           = tray0_z + module_h;  // 188
cap_h            = 8;
stack_top        = cap_z0 + cap_h;      // 196
post_w           = 16;
post_h           = module_h;
rod_boss_local   = [[-112,-82],[112,-82],[-112,82],[112,82]];
plate_hole_d     = 5;
plate_hole_pitch = 8;
plate_hole_x0    = -84.75;              // slot centres; 7 x 4 grid, offset by slot
plate_hole_z0    = 6;
plate_hole_nx    = 7;
plate_hole_nz    = 4;
cable_slot_y0    = 60;
cable_slot_y1    = 85;
cable_slot_h     = 12;
cap_chamfer      = 1.0;
acorn_recess_d   = 10;
acorn_recess_depth = 3;
cap_label        = "DGX SPARK x4";

// vertical host: width 50.5, height 150, depth 150
spark_w          = 50.5;                // vertical width (X)
spark_h          = 150;                 // vertical height (Z)
spark_d          = 150;                 // depth (Y)
spark_mass       = 1.2;
spark_z0         = tray0_z + rail_t;    // 33
spark_clear_side = (host_slot_w - spark_w) / 2;  // 2 mm
recess_w         = host_slot_w;
host_centres     = [for (x = host_slot_cx) x];
host_cy          = 0;                 // host depth centre in the module

// -------------------------------------------------------- PSU caddy --------
// The caddy now sits on top of the tower, overhanging the rear, with four
// underside arms screwed to the corner caps at the cap tops.
caddy_w          = 230;
caddy_d          = 210;
caddy_cx         = 0;
caddy_cy         = 50;
caddy_x0         = caddy_cx - caddy_w/2;   // -115
caddy_x1         = caddy_cx + caddy_w/2;   // 115
caddy_y0         = caddy_cy - caddy_d/2;   // -55
caddy_y1         = caddy_cy + caddy_d/2;   // 155
caddy_body_h     = 45;
caddy_foot_h     = 10;                      // feet on the caddy top, lid above
caddy_top_z      = cap_z0 + caddy_body_h;   // 233: caddy sits on the tower cap
caddy_corner_r   = 6;
caddy_floor_t    = 4;
caddy_foot_d     = 20;
caddy_feet_local = [[-100, -40],[100, -40],[-100, 130],[100, 130]];
caddy_floor_z0   = 0;
caddy_floor_z1   = cap_z0 + caddy_floor_t;  // 192
caddy_local_top  = caddy_body_h;            // 45
psu_bottom_z     = caddy_floor_z1;          // 192

slot_w           = 101;
slot_d           = 101;
slot_h           = 40;
slot_cx          = [-51.5, 51.5];
slot_cy_local    = [-51, 51];
slot_front_local = [-101.5, 0.5];
slot_corner_r    = 3;
slot_wall_x      = (caddy_w - (2*slot_w + 2)) / 2;  // 13
slot_wall_y      = (caddy_d - (2*slot_d + 2)) / 2;  // 3
divider_t        = 2;
cable_notch_w    = 20;
cable_notch_d    = 10;
caddy_vent_w     = 6;
caddy_vent_h     = 22;
caddy_vent_z0    = 12;
caddy_vent_z1    = 34;
caddy_screw_x    = [-108, 108];
caddy_screw_y    = 104;
caddy_pilot_d    = 3.2;
caddy_pilot_depth= 8;
caddy_arm_w      = 26;
caddy_arm_t      = 5;
caddy_arm_x      = 108;                    // front arm inner edge
caddy_arm_x1     = 134;                    // outer edge under the base
caddy_arm_front_y0 = -89;                  // reaches the base front edge
caddy_arm_front_y1 = -50;
caddy_arm_rear_y0  = 85;                   // reaches the cap rear
caddy_arm_rear_y1  = 152;
caddy_base_screw_x = [-120, 120];
caddy_base_screw_y = [-84, 145];
caddy_tab_screw_z= [7, 14];

// PSU adapter (99 x 99 x 35.2, 0.542 kg) standing upright: 35.2 wide (X),
// 99 deep (Y), 99 tall (Z).
psu_w            = 99;
psu_d            = 99;
psu_t            = 35.2;
psu_h            = 99;
psu_mass         = 0.542;

// --------------------------------------------------------- side PSU caddies -
// Two outboard caddies, four upright PSUs each.  One STL is printed twice; the
// left caddy is the same part rotated 180 deg.  Two inboard arms per caddy are
// screwed down into the base plate, so the 6 mm pad only carries dead weight.
side_caddy_cx    = 315;
side_caddy_w     = 160;
side_caddy_d     = 110;
side_caddy_h     = 105;
side_caddy_z0    = base_top_z;              // 28
side_caddy_x0    = side_caddy_cx - side_caddy_w/2;   // 235
side_caddy_x1    = side_caddy_cx + side_caddy_w/2;   // 395
side_caddy_y0    = -side_caddy_d/2;         // -55
side_caddy_y1    =  side_caddy_d/2;         //  55
side_slot_count  = 4;
side_slot_w      = psu_t + 1.8;             // 37
side_slot_d      = psu_d + 2;               // 101
side_slot_h      = 101;
side_end_wall_t  = (side_caddy_d - side_slot_d) / 2;  // 4.5
side_floor_t     = 4;
side_slot_cx     = [-58.5, -19.5, 19.5, 58.5];
side_notch_w     = 16;                      // cable pass over the PSU top
side_notch_h     = 17;
side_vent_w      = 6;
side_vent_z      = [12, 60];
side_vent_h      = 18;
side_arm_x0      = -197;                    // 118 mm global: 3 mm off the tower
side_arm_x1      = -80;
side_arm_w       = 26;
side_arm_t       = 5;
side_arm_y       = [-35, 35];
side_arm_screw_x = [-187, -175];            // 128 / 140 mm global
side_arm_screw_y = [-35, 35];
side_pilot_d     = 3.2;
side_pilot_depth = 4.5;
side_arm_screw_xy = [for (s = [-1, 1], x = side_arm_screw_x, y = side_arm_screw_y)
                        [s*(side_caddy_cx - x), s*y]];

// ------------------------------------------------------------- load pad -----
// External 6 mm plywood / acrylic sheet between purifier top and base feet.
plate_w          = 2*(side_caddy_x1 + 15);  // 820
plate_d          = 340;
pad_t            = 6;
pad_centre_w     = 364;                 // 1 mm lap into each wing
pad_wing_d       = 130;
pad_wing_x0      = purifier_w/2 + cap_wall_t + 1;   // 181
pad_window       = 208;                     // central outlet opening
pad_slot_x0      = 172;                     // corner slots for the cap fins
pad_slot_x1      = 186;
pad_slot_y1      = plate_d/2;               // open at the pad edge
pad_slot_y0      = pad_slot_y1 - cap_w;    // 109: clears the whole cap wall

// ------------------------------------------------------------- caddy lid ---
lid_w            = 230;
lid_d            = 210;
lid_t            = 6;
lid_corner_r     = 6;
lid_lip_h        = 2;
lid_lip_w        = 218;
lid_lip_d        = 198;
lid_lip_wall     = 5;
lid_z0           = caddy_top_z + caddy_foot_h + 10;  // 253, 10 mm cord gap
lid_z1           = lid_z0 + lid_t;
lid_label        = "CABLE BAY";
ac_slot_w        = 20;
ac_slot_d        = 12;
ac_slot_x        = [-51.5, 51.5];
ac_slot_y        = [-51, 51];
lid_screw_d      = 3.2;
lid_screw_x      = [-108, 108];
lid_screw_y      = 104;

// upper ballast tray (on the lid)
tray_w           = 220;
tray_d           = 200;
tray_h           = 25;
tray_wall        = 3;
tray_z0          = lid_z1;
tray_label       = "BALLAST";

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
rod_xy_all       = [for (tx = tower_offsets, p = rod_xy_local) [tx + p[0], p[1]]];
tower_x0         = tower_cx - tower_w/2;   // -115
tower_x1         = tower_cx + tower_w/2;   // 115
tower_y0         = tower_cy - tower_d/2;   // -89
tower_y1         = tower_cy + tower_d/2;   // 85
tray_levels      = [tray0_z];
spark_levels     = [spark_z0];
psu_x_global     = [for (s = [-1, 1], x = side_slot_cx) s*(side_caddy_cx + x)];
psu_xy_global    = [for (x = psu_x_global) [x, 0]];
psu_z0           = side_caddy_z0 + side_floor_t;   // 32
tower_caddy_gap  = caddy_y1 - tower_y1;            // 68 rear overhang

// ----------------------------------------------------------------- utils ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function min_d(p, pts) = min([for (q = pts) d2(p,q)]);
function base_hole_ok(p) =
    min_d(p, base_feet) > base_hole_d/2 + base_foot_d/2 + base_skip_clear
    && min_d(p, rod_xy_all) > base_hole_d/2 + base_rod_boss_d/2 + base_skip_clear
    && min_d(p, side_arm_screw_xy) > base_hole_d/2 + side_pilot_d/2 + 2;

base_hole_xy = [for (ix = base_grid_i) for (iy = base_grid_i)
                  let (p = [ix*base_grid_pitch, iy*base_grid_pitch])
                  if (base_hole_ok(p)) p];

base_all_holes = concat(base_hole_xy,
                        [for (x = plenum_hole_x) [x, plenum_hole_y]]);

// ------------------------------------------------------------- validation ---
module validate() {
    assert(host_slot_w == spark_w + 4, "host slot must be 2 mm/side larger");
    assert(tower_x0 >= -base_w/2 && tower_x1 <= base_w/2, "tower overhangs base X");
    assert(tower_y0 >= -base_d/2 && tower_y1 <= base_d/2, "tower overhangs base Y");
    assert(caddy_y0 >= -base_d/2 && caddy_y1 <= base_d/2 + 5, "caddy overhangs base Y");
    assert(caddy_x1 <= base_w/2, "top caddy overhangs base X");
    assert(cap_z0 == 188 && stack_top == 196, "cap height");
    assert(tray_levels[0] == 28, "tray level");
    assert(caddy_top_z == 233 && lid_z0 == 253, "caddy height");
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
    assert(2*slot_w + 2 + 2*slot_wall_x == caddy_w, "caddy X layout");
    assert(2*slot_d + 2 + 2*slot_wall_y == caddy_d, "caddy Y layout");
    // side PSU caddies
    assert(2*side_wall_t + 4*side_slot_w + 3*divider_t == side_caddy_w,
           "side caddy X layout");
    assert(2*side_end_wall_t + side_slot_d == side_caddy_d, "side caddy Y layout");
    assert(psu_t < side_slot_w && psu_d < side_slot_d && psu_h < side_slot_h,
           "PSU does not fit upright");
    assert(side_caddy_z0 + side_caddy_h < cap_z0, "side caddy above tower cap");
    assert(side_caddy_x0 > base_w/2, "side caddy clear of base");
    assert(side_caddy_cx + side_arm_x0 < base_w/2, "side arm does not reach base");
    assert(2*side_caddy_x1 < plate_w, "side caddies outside pad");
    assert(plate_w/2 - side_caddy_x1 >= 10, "pad margin");
    assert((plate_w - purifier_w)/2 == 235, "pad overhang");
    assert(plate_d >= side_caddy_d + 2*15, "pad depth");
    assert(pad_t >= 6, "pad thickness");
    assert(pad_wing_x0 >= purifier_w/2 + cap_wall_t, "pad wing outside cap");
    assert(pad_centre_w/2 > pad_wing_x0, "pad wing laps centre");
    assert(pad_wing_d >= side_caddy_d + 20, "pad wing depth");
    assert(pad_window/2 < base_foot_xy - base_foot_d/2 - 2, "pad window under feet");
    assert(max([for (x = plenum_hole_x) abs(x)]) + base_hole_d/2 < pad_window/2,
           "pad window covers plenum holes");
    assert(max([for (i = base_grid_i) abs(i*base_grid_pitch)]) + base_hole_d/2
           < pad_window/2, "pad window covers grid");
    assert(pad_slot_x0 > base_foot_xy + base_foot_d/2 + 2, "pad slot clear of feet");
    assert(pad_slot_x0 < purifier_w/2 - cap_fin_t && pad_slot_x1 > purifier_w/2,
           "pad slot spans cap fin");
    assert(pad_slot_y1 - pad_slot_y0 >= cap_w, "pad slot length");
    assert(side_slot_h == side_caddy_h - side_floor_t, "side slot height");
}

module report() {
    echo(str("CHECK|base_holes|", len(base_all_holes)));
    echo(str("CHECK|spark_clear_side|", spark_clear_side));
    echo(str("CHECK|side_clear|", (side_slot_w - psu_t) / 2));
    echo(str("CHECK|side_depth_clear|", (side_slot_d - psu_d) / 2));
    echo(str("CHECK|side_top_gap|", side_slot_h - psu_h));
    echo(str("CHECK|tower_caddy_gap|", tower_caddy_gap));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|acorn_engagement|", rod_z_top - (stack_top - acorn_recess_depth)));
    echo(str("CHECK|cap_w|", cap_w));
    echo(str("CHECK|cap_clear|", cap_clear));
    echo(str("CHECK|base_to_top_edge|", base_purifier_gap + 0));
    echo(str("CHECK|overall_w|", 2*side_caddy_x1));
    echo(str("CHECK|pad_w|", plate_w));
}
