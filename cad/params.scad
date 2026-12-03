// ============================================================================
//  DGX Spark x4 rack for the Mi Whole-Effect Air Purifier
//  All dimensions in millimetres.  Z is up.
//  Purifier top surface = z0.  Base is centred on (0,0).
//  Tower centre = (0,-55).  PSU caddy centre = (0,+100).
//  Target printer: Bambu Lab H2C, 330 x 320 x 320 mm, 0.4 mm nozzle, PETG.
// ============================================================================

// ---------------------------------------------------------------- printer ---
h2c_bed_x        = 330;
h2c_bed_y        = 320;
h2c_bed_z        = 320;
print_margin     = 5;                 // required free margin on every side

// --------------------------------------------------------------- purifier ---
purifier_w          = 350;            // Mi Whole-Effect top plate
purifier_d          = 350;
purifier_h          = 736;
purifier_ref_h      = 20;             // reference slice drawn under z0
base_purifier_gap   = (purifier_w - 300) / 2;  // 25 mm margin, both sides

// ------------------------------------------------------------------- base ---
base_w           = 300;
base_d           = 300;
base_plate_t     = 8;
base_top_z       = 28;
base_plate_z0    = base_top_z - base_plate_t;   // 20
base_foot_h      = 20;
base_foot_d      = 36;
base_foot_xy     = 125;               // foot centres at (+/-125, +/-125), inside the R12 corner
base_corner_r    = 12;
base_feet        = [[-base_foot_xy,-base_foot_xy],
                    [ base_foot_xy,-base_foot_xy],
                    [-base_foot_xy, base_foot_xy],
                    [ base_foot_xy, base_foot_xy]];
base_hole_d      = 32;
base_grid_i      = [-2.5,-1.5,-0.5,0.5,1.5,2.5];  // 6 x 6 grid
base_grid_pitch  = 44;                // centres -110 .. +110
base_skip_clear  = 2;                 // extra clearance when skipping holes
base_rod_boss_d  = 18;                // keep-out diameter around each rod
base_text_size   = 5;
base_text_depth  = 0.7;
base_arrow_w     = 9;
base_arrow_h     = 6;

// ------------------------------------------------------------ M4 hardware ---
rod_d            = 4;
rod_hole_d       = 4.5;
rod_len          = 300;
rod_offset       = 88;                // +/-88 about the tower centre
rod_xy_local     = [[-rod_offset,-rod_offset],
                    [ rod_offset,-rod_offset],
                    [-rod_offset, rod_offset],
                    [ rod_offset, rod_offset]];
rod_z_bottom     = 18;                // 2 mm below the base underside
rod_z_top        = rod_z_bottom + rod_len;   // 318
nut_af           = 7.0;
nut_h            = 3.2;
washer_od        = 9.0;
washer_t         = 1.0;
acorn_d          = 9.5;
acorn_h          = 8.0;
base_nut_cb_d    = 9.5;               // counterbore in base underside
base_nut_cb_depth= 4.5;
base_nut_cb_z1   = base_plate_z0 + base_nut_cb_depth;  // 24.5

// ------------------------------------------------------------------ tower ---
tower_cx         = 0;
tower_cy         = -55;
tower_w          = 190;
tower_d          = 190;
module_count     = 4;
module_pitch     = 70;
tray_t           = 6;
tray0_z          = base_top_z;        // 28
post_w           = 14;
post_h           = 64;
module_h         = tray_t + post_h;   // 70
cap_z0           = tray0_z + module_count * module_pitch;  // 308
cap_h            = 8;
stack_top        = cap_z0 + cap_h;    // 316
recess_w         = 153;
recess_d         = 153;
recess_depth     = 3;
recess_floor_z   = tray_t - recess_depth;      // 3 (local)
lip_w            = (tower_w - recess_w) / 2;   // 18.5
front_notch_w    = 40;
rear_notch_w     = 50;
pad_w            = 20;
tray_vent_d      = 6;
tray_vent_n      = 7;
tray_vent_pitch  = 16;                // 7 x 7, centres +/-48
tray_vent_span   = 48;
tray_nut_cb_d    = 9.5;               // nut pockets in tray underside
tray_nut_cb_depth= 4.5;
cap_chamfer      = 1.0;
acorn_recess_d   = 10;
acorn_recess_depth = 3;
cap_label        = "DGX SPARK x4";

// ------------------------------------------------------------------ spark ---
spark_w          = 150;
spark_d          = 150;
spark_h          = 50.5;
spark_mass       = 1.2;               // kg
spark_clearance  = (recess_w - spark_w) / 2;   // 1.5 mm per side
spark_z0         = tray0_z + recess_floor_z;   // 31
spark_pitch      = module_pitch;

// -------------------------------------------------------- PSU caddy body ---
caddy_w          = 220;
caddy_d          = 90;
caddy_cx         = 0;
caddy_cy         = 100;
caddy_x0         = caddy_cx - caddy_w/2;   // -110
caddy_x1         = caddy_cx + caddy_w/2;   // +110
caddy_y0         = caddy_cy - caddy_d/2;   //  55
caddy_y1         = caddy_cy + caddy_d/2;   // 145
caddy_body_h     = 115;
caddy_foot_h     = 10;
caddy_top_z      = base_top_z + caddy_foot_h + caddy_body_h;  // 153
caddy_corner_r   = 8;
caddy_floor_t    = 5;
caddy_foot_d     = 20;
caddy_feet_local = [[-95,-30],[95,-30],[-95,30],[95,30]];
caddy_floor_z0   = 0;                       // body-local floor bottom (print on bed)
caddy_floor_z1   = caddy_floor_z0 + caddy_floor_t;  // 5
caddy_local_top  = caddy_body_h;                    // 115
psu_bottom_z     = base_top_z + caddy_foot_h + caddy_floor_t;  // 43 (global)
slot_w           = 101;
slot_d           = 36;
slot_h           = 105;
slot_cx          = [-52, 52];
slot_cy_local    = [-19.5, 19.5];      // global 80.5 / 119.5
slot_front_local = [-37.5, 1.5];       // front edge of each row
slot_corner_r    = 2;
slot_wall_x      = (caddy_w - (2*slot_w + 3)) / 2;  // 7.5
slot_wall_y      = (caddy_d - (2*slot_d + 3)) / 2;  // 7.5
divider_t        = 3;
cable_notch_w    = 20;
cable_notch_d    = 12;
caddy_vent_w     = 6;
caddy_vent_h     = 70;
caddy_vent_z0    = 32;                 // local 32..102 = global 60..130
caddy_vent_z1    = 102;
caddy_vent_long_y= [-32,-20,20,32];
caddy_vent_end_x = [-70,-25,25,70];
caddy_screw_x    = [-90, 90];
caddy_screw_y    = -41;
caddy_pilot_d    = 2.5;
caddy_pilot_depth= 8;

// ----------------------------------------------------------- PSU adapter ---
psu_w            = 99;                 // Delta ADP-240LB B
psu_d            = 99;
psu_t            = 35.2;               // measured thickness
psu_h            = 99;                 // standing on a 99 x 35.2 face
psu_mass         = 0.542;              // kg
psu_clear_x      = (slot_w - psu_w) / 2;    // 1.0
psu_clear_y      = (slot_d - psu_t) / 2;    // 0.4
psu_clear_z      = slot_h - psu_h;          // 6.0 nominal

// ------------------------------------------------------------- caddy lid ---
lid_w            = 220;
lid_d            = 90;
lid_t            = 6;
lid_corner_r     = 8;
lid_lip_h        = 2;
lid_lip_w        = 204;
lid_lip_d        = 74;
lid_lip_wall     = 5;
lid_z0           = caddy_top_z;        // 153 global (plate bottom)
lid_z1           = lid_z0 + lid_t;     // 159
lid_label        = "PSU 4x 240W";
ac_slot_w        = 20;
ac_slot_d        = 12;
ac_slot_x        = [-75,-25,25,75];
ac_slot_y0       = 33;                 // local, open through rear edge (+45)
lid_screw_d      = 3.2;

// -------------------------------------------------------------- post clip ---
clip_w           = 30;
clip_d           = 34;
clip_h           = 12;
clip_bore        = 14.4;               // 14 x 14 post + 0.4 clearance
clip_mouth       = 12.8;               // snap opening
clip_cable_d     = 5.2;
clip_cable_y     = -11;                // towards the Spark rear
clip_cable_slot  = 3.2;
clip_count       = 4;
clip_z           = [84, 154];          // one per rear post at each level

// --------------------------------------------------------------- derived ---
rod_xy_global    = [for (p = rod_xy_local) [p[0], p[1] + tower_cy]];
tower_front_y    = tower_cy - tower_d/2;   // -150
tower_rear_y     = tower_cy + tower_d/2;   //   40
tower_caddy_gap  = caddy_y0 - tower_rear_y; // 15
tray_levels      = [for (i = [0:module_count-1]) tray0_z + i*module_pitch];
spark_levels     = [for (i = [0:module_count-1]) spark_z0 + i*spark_pitch];
psu_xy_global    = [for (x = slot_cx) for (y = slot_cy_local) [x, y + caddy_cy]];

// ----------------------------------------------------------------- utils ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function min_d(p, pts) = min([for (q = pts) d2(p,q)]);
function base_hole_ok(p) =
    !(abs(p[0]) <= caddy_w/2 + base_hole_d/2 + base_skip_clear &&
      p[1] >= caddy_y0 - base_hole_d/2 - base_skip_clear &&
      p[1] <= caddy_y1 + base_hole_d/2 + base_skip_clear)
    && min_d(p, base_feet) > base_hole_d/2 + base_foot_d/2 + base_skip_clear
    && min_d(p, rod_xy_global) > base_hole_d/2 + base_rod_boss_d/2 + base_skip_clear;

base_hole_xy = [for (ix = base_grid_i) for (iy = base_grid_i)
                  let (p = [ix*base_grid_pitch, iy*base_grid_pitch])
                  if (base_hole_ok(p)) p];

// ------------------------------------------------------------- validation ---
module validate() {
    // Spark recess: 150 mm device in a 153 mm recess = 1.5 mm/side.
    assert(recess_w - spark_w == 3, "Spark recess is not 153x153");
    assert(recess_d - spark_d == 3, "Spark recess is not 153x153");

    // PSU adapter in its slot.
    assert(psu_w < slot_w, "PSU length does not fit slot");
    assert(psu_t < slot_d, "PSU thickness does not fit slot");
    assert(psu_h < slot_h, "PSU height does not fit slot");

    // Rod grid: 176 x 176 about the tower centre.
    assert(2*rod_offset == 176, "rod spacing must be 176 mm");
    assert(abs(tower_rear_y - tower_front_y) == 190, "tower depth");
    assert(tower_rear_y <= caddy_y0, "tower/caddy overlap");

    // Everything on the base.
    assert(tower_cx - tower_w/2 >= -base_w/2 && tower_cx + tower_w/2 <= base_w/2,
           "tower overhangs base in X");
    assert(tower_front_y >= -base_d/2 && tower_rear_y <= base_d/2,
           "tower overhangs base in Y");
    assert(caddy_x0 >= -base_w/2 && caddy_x1 <= base_w/2, "caddy overhangs base X");
    assert(caddy_y0 >= -base_d/2 && caddy_y1 <= base_d/2, "caddy overhangs base Y");

    // Stack heights.
    assert(tray_levels[0] == 28 && tray_levels[3] == 238, "tray levels");
    assert(cap_z0 == 308 && stack_top == 316, "cap height");
    assert(spark_levels[3] == 241, "spark levels");

    // Rod ends and acorn engagement.
    assert(rod_z_bottom < base_plate_z0, "rod must reach below base plate");
    assert(rod_z_top > stack_top, "rod must reach above cap");
    assert(rod_z_top - (stack_top - acorn_recess_depth) >= 4,
           "acorn engagement < 4 mm");

    // Print envelope (individual parts, 5 mm free margin).
    assert(base_w <= h2c_bed_x - 2*print_margin, "base X margin");
    assert(base_d <= h2c_bed_y - 2*print_margin, "base Y margin");
    assert(base_top_z <= h2c_bed_z - 2*print_margin, "base Z margin");
    assert(tower_w <= h2c_bed_x - 2*print_margin, "module X margin");
    assert(tower_d <= h2c_bed_y - 2*print_margin, "module Y margin");
    assert(module_h <= h2c_bed_z - 2*print_margin, "module Z margin");
    assert(caddy_w <= h2c_bed_x - 2*print_margin, "caddy X margin");
    assert(caddy_d <= h2c_bed_y - 2*print_margin, "caddy Y margin");
    assert(caddy_local_top <= h2c_bed_z - 2*print_margin, "caddy Z margin");
    assert(lid_w <= h2c_bed_x - 2*print_margin, "lid X margin");
    assert(lid_d <= h2c_bed_y - 2*print_margin, "lid Y margin");
    assert(lid_t + lid_lip_h <= h2c_bed_z - 2*print_margin, "lid Z margin");

    // Caddy internal clearances.
    assert(2*slot_w + 3 + 2*slot_wall_x == caddy_w, "caddy X layout");
    assert(2*slot_d + 3 + 2*slot_wall_y == caddy_d, "caddy Y layout");
}

module report() {
    echo(str("CHECK|rod_x_spacing|", 2*rod_offset));
    echo(str("CHECK|rod_y_spacing|", 2*rod_offset));
    echo(str("CHECK|rod_positions|", rod_xy_global));
    echo(str("CHECK|spark_clearance_side|", spark_clearance));
    echo(str("CHECK|psu_clearance_x|", psu_clear_x));
    echo(str("CHECK|psu_clearance_y|", psu_clear_y));
    echo(str("CHECK|psu_clearance_z|", psu_clear_z));
    echo(str("CHECK|tower_caddy_gap|", tower_caddy_gap));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|cap_z0|", cap_z0));
    echo(str("CHECK|tray_levels|", tray_levels));
    echo(str("CHECK|spark_levels|", spark_levels));
    echo(str("CHECK|base_purifier_margin|", base_purifier_gap));
    echo(str("CHECK|base_holes_count|", len(base_hole_xy)));
    echo(str("CHECK|base_hole_positions|", base_hole_xy));
    echo(str("CHECK|acorn_engagement|", rod_z_top - (stack_top - acorn_recess_depth)));
    echo(str("CHECK|envelope|", [h2c_bed_x - 2*print_margin,
                                 h2c_bed_y - 2*print_margin,
                                 h2c_bed_z - 2*print_margin]));
}
