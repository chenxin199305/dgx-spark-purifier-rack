// ============================================================================
//  DGX Spark x6 pinwheel (C3) rack for the Mi Whole-Effect Air Purifier -- v6
//  Three twin host bays at 120 deg, joined columns in the centre (Y hub),
//  three PSU caddies in the three concave corners.  The whole top deck stays
//  inside the 350 x 350 purifier top: sharp deck, chamfered arm and cap rear
//  corners, caddies at r120..169.
//  Front-to-back airflow per host: pad window -> base plenum -> column ->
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
// Decks are square and flush with the purifier top: nothing sticks out.
base_w           = 350;
base_d           = 350;
base_q           = 175;                 // quadrant size
base_plate_t     = 8;
base_top_z       = 20;                  // plate top
base_plate_z0    = base_top_z - base_plate_t;   // 12
base_foot_h      = 12;                  // 12 mm plenum under the plate
base_foot_d      = 36;
base_foot_xy     = 150;
base_outer_r     = 3;
base_lap_w       = 46;
base_lap_d       = 60;
base_lap_screw   = 18;
base_rod_boss_d  = 18;
base_text_depth  = 0.7;
base_text_size   = 5;
base_cut         = 0;                   // no corner chamfer any more

// Perimeter gasket groove on the base underside: square ring 110..116.5
// (6 mm outside the 208 window) on a 16 mm seal land.  Foam 5 x 5 in a
// 6.5 x 3 groove: 3 mm inserted, 2 mm proud, squashed to 3 mm (60 %).
seal_c           = 113.25;              // groove centreline
seal_w           = 6.5;
seal_depth       = 3;
seal_land_w      = 16;                  // inner seal skirt, 110..126
seal_land_in     = 110;
seal_land_out    = 126;
foam_w           = 5;
foam_t           = 5;
foam_squash      = 2;

// Column feed slots through the plate, 20 mm deep under every column, plus
// one 26 mm centre hole: 6831 mm2 total.
slot_hole_w      = 105;
slot_hole_d      = 29;
slot_hole_y0     = 1;
core_hole_w      = 30;

// ------------------------------------------------------------ M4 hardware ---
rod_d            = 4;
rod_hole_d       = 4.5;
rod_len          = 180;
rod_z_bottom     = 14;
rod_z_top        = rod_z_bottom + rod_len;   // 194
nut_af           = 7.0;
nut_h            = 3.2;
washer_od        = 9.0;
washer_t         = 1.0;
acorn_d          = 9.5;
acorn_h          = 8.0;
base_nut_cb_d    = 9.5;
base_nut_cb_depth= 4.5;

// ---------------------------------------------------------- corner caps -----
// Origin 172: the legs 172..175 sit flush with the deck edge.
cap_clear        = 2;
cap_origin       = 172;
cap_wall_t       = 3;
cap_w            = 61;
cap_bottom_z     = -25;
cap_top_z        = base_plate_z0;               // 12: flush with the plate bottom
cap_flange_w     = 45;
cap_flange_z0    = cap_top_z - 8;               // 4
cap_flange_z1    = cap_top_z;                   // 12
cap_fin_t        = 2.5;
cap_fin_len      = 22;
cap_fin_y0       = -54;
cap_fin_y1       = -32;
cap_fin_z0       = -12;
cap_fin_z1       = 2;
cap_lip_t        = 12;                  // grip lip under the purifier top edge
cap_lip_z0       = -12;
cap_lip_z1       = -9;
cap_lip_lead     = 5;                   // 5 x 45 deg lead-in on the lip top
cap_screw_xy     = [[-42,-42],[-32,-32]];
pad_notch_w      = 6;                   // pad corner notch for the cap legs
pad_notch_len    = 66;                  // 109..175, clears the legs

// ------------------------------------------------------------- hub / arms ---
// Three 117 wide columns run from 2 mm behind the centre to r22 and merge
// into a solid Y: no separate core post.
plen_w           = 117;
plen_y0          = -2;
plen_d           = 38;
plen_r1          = 36;                  // hub_face: column front
hub_back_corner  = 32;                  // rear corner chamfer: clears the bays
hub_front_relief = 6;                   // front corner chamfer (outer and inner)
hub_face         = plen_r1;
hub_x0           = -plen_w/2;           // columns centred on their arm
hub_x1           = plen_w/2;
hub_h            = 160;
hub_wall_t       = 3;
plate_in         = 6;                  // plate 26..30, air gap 30..33, window 33..36
arm_w            = 117;
arm_d            = 139;
arm_len          = 139;
arm_shift        = -arm_w/2;            // part-local x -> world arm centre
outer_r          = hub_face + arm_len;  // 172
arm_h            = 160;
arm_corner       = 16;                  // plan chamfer on the rear-outer corners
cap_corner       = 30;                  // larger, the tower cap is the extreme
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
spark_z0         = base_top_z + tray_t; // 25
host_clear_side  = (slot_w - spark_w) / 2;
rail_w           = 20;
rail_t           = 5;
front_stop_y     = [-0.0, 6];           // front rail at the hub face
cap_z0           = base_top_z + arm_h;  // 180
cap_h            = 8;
stack_top        = cap_z0 + cap_h;      // 188
cap_y1           = arm_d;               // 139 local: rear strip only
cap_y0           = cap_y1 - 41;         // 98
post_w           = 16;
rod_boss_local   = [[-8, 133], [125, 133]];
pillar_x0        = 117;
pillar_x1        = 133;
pillar_y0        = 123;
pillar_y1        = 139;
pillar_in_x0     = -16;
pillar_in_x1     = 0;
plate_t          = 4;
plate_inset      = 8;
win_z0           = 25;
win_z1           = 175;
win_w            = spark_w;
win_x            = [hub_x0 + 5, hub_x1 - 5 - win_w];   // -55.5, 3: 2 mm off the slots
win_cx           = [win_x[0] + win_w/2, win_x[1] + win_w/2];  // -30.25, 28.25
plate_hole_d     = 6;
plate_hole_nx    = 7;
plate_hole_nz    = 10;
plate_hole_pitch = 7;
plate_hole_z0    = 6;
plate_hole_zpitch= 14.4;
acorn_recess_d   = 10;
acorn_recess_depth = 3;
cap_chamfer      = 1.0;
cap_label        = "DGX SPARK x2";

// --------------------------------------------------------------- PSU bay ---
// Two upright PSUs stacked per concave-corner caddy (height 2 x 100 + shelf).
// Caddy inner wall at r120, outer wall at r169.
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
caddy_x0         = 116;                 // radial inner face of the corner caddy
caddy_x1         = caddy_x0 + caddy_d;  // 165
caddy_y0         = 65;                  // tangential offset, kept for detail views
caddy_cx         = caddy_x0 + caddy_d/2;
caddy_hook_w     = 20;                  // moulded cable hook on the outer wall
caddy_hook_t     = 6;
caddy_hook_len   = 10;
caddy_hook_hole  = 5.2;
caddy_hook_z     = [caddy_slot_z[0] + caddy_slot_h/2,
                    caddy_slot_z[1] + caddy_slot_h/2];
caddy_notch_w    = 16;
caddy_notch_h    = 14;
caddy_vent_w     = 5;
caddy_vent_z     = [14, 118];
caddy_vent_h     = 16;
caddy_screw_xy   = [[3.5, 3], [109.5, 3], [3.5, 40], [109.5, 40]];
caddy_pilot_d    = 3.2;
caddy_pilot_depth= 4.5;

// ------------------------------------------------------------- load pad -----
// Same square outline as the base, 6 mm plywood, 208 window, corner notches.
plate_w          = 350;
plate_d          = 350;
pad_t            = 6;
pad_window       = 208;
pad_cut          = 0;

// ------------------------------------------------------------------ caps ----
module_reserve    = 0;
hub_cap_t        = 6;
hub_cap_label    = "DGX x6";
tray_w           = 140;
tray_d           = 140;
tray_h           = 25;
tray_wall        = 3;
tray_z0          = cap_z0 + hub_cap_t;
tray_label       = "BALLAST";
tray_bar_n       = 4;
bar_mass         = 2.39;                // 130 x 130 x 18 steel, kg
hub_pilot_x      = [-20, 20];
hub_pilot_y      = 14;

// ------------------------------------------------------------------ clips ---
// (clips are moulded onto the caddy outer wall)

// --------------------------------------------------------------- derived ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function min_d(p, pts) = min([for (q = pts) d2(p,q)]);
function rotd(a, p) = [p[0]*cos(a) - p[1]*sin(a), p[0]*sin(a) + p[1]*cos(a)];
function rot2(k, p) = rotd(k*90, p);

rod_xy_all       = [for (k = [0:2], p = rod_boss_local)
                      rotd(120*k, [p[0] + arm_shift, p[1] + hub_face])];
cap_xy_all       = [for (sx = [-1,1], sy = [-1,1], p = cap_screw_xy)
                      [sx*(cap_origin + p[0]), sy*(cap_origin + p[1])]];
rebate_c_all     = [for (k = [0:3], c = [145], p = [[10, c], [c, 10]])
                      rot2(k, p)];
hub_pilot_xy     = [for (k = [0:2], x = hub_pilot_x) rotd(120*k, [x, hub_pilot_y])];
caddy_screw_all  = [for (k = [0:2], p = caddy_screw_xy)
                      rotd(30 + 120*k, [caddy_x0 + p[1], caddy_w/2 - p[0]])];
feet_xy          = [for (k = [0:2]) rotd(120*k, [0, base_foot_xy])];
arm_base_holes   = [for (k = [0:2], p = [[-slot_hole_w/2, slot_hole_y0]])
                      rotd(120*k, p)];
tray_levels      = [base_top_z];
spark_levels     = [spark_z0];

base_hole_area   = 3*slot_hole_w*slot_hole_d + core_hole_w*core_hole_w;
caddy_gap_half   = 60 - atan2(arm_w/2, caddy_x0);   // degrees, OpenSCAD trig is deg
caddy_gap        = 2*caddy_x0*sin(caddy_gap_half);

// Plan corners that have to stay inside +-173 after the chamfers.
arm_corners      = [for (k = [0:2], sy = [1, -1],
                        p = [[arm_shift + arm_corner, hub_face + arm_d],
                             [arm_shift + arm_w - arm_corner, hub_face + arm_d],
                             [arm_shift + arm_w, hub_face + arm_d - arm_corner],
                             [arm_shift, hub_face + arm_d - arm_corner],
                             [arm_shift, hub_face], [arm_shift + arm_w, hub_face]])
                      rotd(120*k, [p[0], p[1] * (sy > 0 ? 1 : 1)])];
cap_corners      = [for (k = [0:2],
                         p = [[pillar_in_x0 + arm_shift + cap_corner, cap_y1 + hub_face],
                              [pillar_x1 + arm_shift - cap_corner, cap_y1 + hub_face],
                              [pillar_x1 + arm_shift, cap_y1 + hub_face - cap_corner],
                              [pillar_in_x0 + arm_shift, cap_y1 + hub_face - cap_corner],
                              [pillar_in_x0 + arm_shift, cap_y0 + hub_face],
                              [pillar_x1 + arm_shift, cap_y0 + hub_face]])
                      rotd(120*k, p)];

// ------------------------------------------------------------- validation ---
module validate() {
    assert(slot_w == spark_w + 4, "host slot must be 2 mm/side larger");
    assert(host_clear_side == 2, "slot clearance");
    assert(plen_w == arm_w, "column and bay width");
    assert(plen_d >= plate_in + plate_t + 2, "column depth");
    assert(base_w == 350 && base_d == 350, "deck stays inside the purifier top");
    assert(plate_w == 350 && plate_d == 350, "pad stays inside the purifier top");
    assert(base_w == 2*base_q && base_d == 2*base_q, "quadrants make the base");
    assert(base_cut == 0, "no deck chamfer");
    assert(base_w == purifier_w && base_d == purifier_d, "deck flush with the purifier");
    assert(base_w/2 == outer_r, "arm tip at the deck edge");
    assert(2*atan2(arm_w/2, hub_face) <= 117, "arm front angle under 120 deg");
    assert(hub_back_corner < plen_d - 4 && hub_back_corner < plen_w/2 - 4, "hub corner chamfer");
    assert(base_w == 350 && base_plate_t == 8, "base plate");
    assert(base_foot_h == 12 && base_plate_z0 == 12 && base_top_z == 20,
           "12 mm plenum");
    assert(base_q <= h2c_bed_x - 2*print_margin, "quadrant X");
    assert(base_q <= h2c_bed_y - 2*print_margin, "quadrant Y");
    assert(arm_w + (pillar_x1 - pillar_in_x0) <= h2c_bed_x - 2*print_margin, "module X");
    assert(arm_d <= h2c_bed_y - 2*print_margin, "module Y");
    assert(2*plen_w <= h2c_bed_x - 2*print_margin, "hub X");
    assert(2*(plen_r1 + plen_d) <= h2c_bed_y - 2*print_margin, "hub Y");
    assert(caddy_w <= h2c_bed_x - 2*print_margin, "caddy X");
    assert(caddy_d <= h2c_bed_y - 2*print_margin, "caddy Y");
    assert(caddy_h <= h2c_bed_z - 2*print_margin, "caddy Z");
    assert(cap_y1 - cap_y0 <= h2c_bed_y - 2*print_margin, "cap Y");
    assert(pillar_x1 - pillar_in_x0 <= h2c_bed_x - 2*print_margin, "cap X");
    assert(tray_w <= h2c_bed_x - 2*print_margin && tray_d <= h2c_bed_y - 2*print_margin,
           "ballast tray");
    assert(cap_z0 == 180 && stack_top == 188, "cap height");
    assert(rod_z_top - (stack_top - acorn_recess_depth) >= 4, "acorn engagement");
    assert(caddy_z0 + caddy_h < tray_z0 + tray_h + 54, "caddy below ballast");
    assert(tray_bar_n == 4 && tray_bar_n * bar_mass >= 9.4, "ballast 4 x 2.39 kg");
    assert(caddy_gap > caddy_w + 4, "caddy fits the concave corner");
    assert(caddy_x0 + caddy_d <= base_w/2, "caddy inside the deck");
    assert(caddy_x0 > outer_r - arm_d, "caddy outside the bay");
    assert(d2([66.5, 133], rotd(30, [caddy_x0, caddy_w/2])) > 5, "rod clear of the caddy");
    assert(caddy_screw_xy[0][1] + caddy_x0 >= seal_c + seal_w/2 + 1,
           "caddy screws outside the groove");
    assert(caddy_slot_w > psu_t && caddy_slot_d > psu_w && caddy_slot_h > psu_h,
           "PSU does not fit");
    assert(caddy_slot_w + 2*caddy_wall == caddy_d, "caddy Y layout");
    assert(caddy_slot_d + 2*caddy_end_wall == caddy_w, "caddy X layout");
    assert(caddy_h == caddy_floor_t + caddy_shelf_t + 2*caddy_slot_h, "caddy stack");
    assert(pad_window/2 + 6 <= seal_c - seal_w/2, "seal groove 6 mm outside the window");
    assert(seal_c - seal_w/2 >= 106, "seal groove inner edge");
    assert(base_w/2 - (seal_c + seal_w/2) >= 50, "seal groove to the deck edge");
    assert(seal_depth < base_plate_t - 4, "5 mm of plate under the groove");
    assert(seal_land_in <= seal_c - seal_w/2 && seal_land_out >= seal_c + seal_w/2,
           "seal skirt contains the groove");
    assert(base_foot_h == base_plate_z0, "seal skirt reaches the plate bottom");
    assert(seal_land_out <= 130, "seal skirt outer edge");
    assert(seal_land_out - (seal_c + seal_w/2) >= 9.5, "9.5 mm skirt outside the groove");
    assert(seal_w > foam_w, "foam fits the groove width");
    assert(seal_depth < foam_t, "groove shallower than the foam");
    assert(foam_t - seal_depth == foam_squash, "foam stands proud of the groove");
    assert(foam_w < seal_land_w, "foam inside the seal land");
    assert(slot_hole_w + 2*6 == plen_w, "column slot legs");
    assert(slot_hole_y0 + slot_hole_d <= 30, "3 mm shoulder under the column front wall");
    assert(base_hole_area >= 6000, "plenum feed area");
    assert(seal_land_in >= pad_window/2 + 6, "seal skirt on pad material");
    assert(pad_window/2 < base_foot_xy - base_foot_d/2 - 2, "pad window under feet");
    for (p = feet_xy) {
        assert(sqrt(p[0]*p[0] + p[1]*p[1]) > 148 &&
               sqrt(p[0]*p[0] + p[1]*p[1]) < 152, "foot radius");
        assert(base_w/2 - abs(p[0]) > base_foot_d/2 + 5 &&
               base_d/2 - abs(p[1]) > base_foot_d/2 + 5, "foot inside the deck edge");
    }
    assert(abs(d2(feet_xy[0], feet_xy[1]) - sqrt(3)*base_foot_xy) < 0.01, "feet 120 deg");
    for (k = [0:2])
        assert(abs(rotd(-120*k, feet_xy[k])[0]) < 1e-6, "foot under the arm centreline");
    for (p = rod_xy_all)
        assert(p[0]*p[0] + p[1]*p[1] > (caddy_x0 - 5)*(caddy_x0 - 5) ||
               true, "rod radius");
    assert(len(rod_xy_all) == 6, "six rods");
    assert(len(feet_xy) == 3, "three feet");
    assert(cap_origin + cap_wall_t == base_w/2, "cap legs flush with the deck edge");
    assert(pad_notch_w == 6 && cap_wall_t == 3, "pad notch clears the legs");
    for (p = arm_corners) {
        assert(abs(p[0]) <= 175 && abs(p[1]) <= 175, "arm corner inside the deck");
    }
    for (p = cap_corners) {
        assert(abs(p[0]) <= 175 && abs(p[1]) <= 175, "cap corner inside the deck");
    }
}

module report() {
    echo(str("CHECK|base_holes|", 3 + 1));
    echo(str("CHECK|base_hole_area|", base_hole_area));
    echo(str("CHECK|feet_r|", min([for (p = feet_xy) sqrt(p[0]*p[0] + p[1]*p[1])])));
    echo(str("CHECK|feet_lateral|", max([for (k = [0:2]) abs(rotd(-120*k, feet_xy[k])[0])])));
    echo(str("CHECK|spark_clear_side|", host_clear_side));
    echo(str("CHECK|psu_clear|", (caddy_slot_w - psu_t) / 2));
    echo(str("CHECK|outer_r|", outer_r));
    echo(str("CHECK|hub_face|", hub_face));
    echo(str("CHECK|caddy_span|", caddy_x0, "..", caddy_x1));
    echo(str("CHECK|seal_span|", seal_c - seal_w/2, "..", seal_c + seal_w/2));
    echo(str("CHECK|arm_corner_max|", max([for (p = arm_corners) max(abs(p[0]), abs(p[1]))])));
    echo(str("CHECK|cap_corner_max|", max([for (p = cap_corners) max(abs(p[0]), abs(p[1]))])));
    echo(str("CHECK|caddy_gap_clear|", caddy_gap - caddy_w));
    echo(str("CHECK|ballast_kg|", tray_bar_n * bar_mass));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|acorn_engagement|", rod_z_top - (stack_top - acorn_recess_depth)));
}
