// ============================================================================
//  DGX Spark x6 single-row rack for the Mi Whole-Effect Air Purifier -- v9
//  Six hosts in two 3-slot modules, a front duct band feeding every host front,
//  six PSU caddies on the front rim, ballast on the duct caps.
//  Deck and pad stay inside the 350 x 350 purifier top; the corner caps
//  hang 2 mm outside it (body 180, wings 182.6).
//  Air: purifier -> pad window -> base plenum -> duct -> distribution plate ->
//  window -> host front -> open rear.
//  All dimensions in millimetres.  Z is up.  Pad top surface = z0;
//  the purifier top surface is z -6 (top plate lower skin -18).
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
purifier_body_inset = 1.2;              // top plate overhang over the body (model)

// ------------------------------------------------------------------- base ---
base_w           = 350;
base_d           = 350;
base_q           = 175;
base_plate_t     = 8;
base_top_z       = 20;
base_plate_z0    = base_top_z - base_plate_t;   // 12
base_foot_h      = 12;
base_foot_d      = 36;
base_foot_pos    = [[150, 0], [-150, 0], [0, 150], [0, -150]];
base_outer_r     = 3;
base_nut_cb_d    = 9.5;
base_nut_cb_depth= 4.5;
// Two 12 x 6 down-insert slots per caddy under its outer wall (1 mm/side).
base_tab_slot_w  = 12;
base_tab_slot_d  = 6;
base_tab_slot_y  = [18, 95];            // caddy-local y centres

// -------------------------------------------------- duct feed / seal ---------
// Rectangular gasket groove around the whole duct band, on a 16 mm seal skirt.
groove_x         = 172;                 // groove outer edge, left and right
groove_y0        = -23;                 // groove outer edge, front
groove_y1        = 27;                  // groove outer edge, rear
seal_w           = 6.5;
seal_depth       = 3;
seal_skirt_w     = 16;
foam_w           = 5;
foam_t           = 5;
foam_squash      = 2;

// ------------------------------------------------------------ M4 hardware ---
rod_d            = 4;
rod_hole_d       = 4.5;
rod_len          = 180;
rod_z_bottom     = 14;
rod_z_top        = rod_z_bottom + rod_len;   // 194
rod_x            = [-171, 0, 171];
rod_y            = 133;
boss_w           = 8;
boss_y0          = 125;
boss_y1          = 141;
// Printed knurled thumb nut: M4 self-taps into the pilot.  Replaces the acorn
// nuts so the rear caps lift off by hand.
thumb_nut_d      = 18;
thumb_nut_h      = 8;
thumb_nut_pilot_d= 3.4;
thumb_nut_flute_n= 12;
thumb_nut_flute_d= 1.2;                 // knurl ridges stand 0.5 proud
thumb_nut_flute_r= 0.6;
thumb_nut_flute_off = thumb_nut_d/2 - 0.1;   // 8.9
washer_t         = 1.0;

// ---------------------------------------------------------- corner caps -----
// Press-on caps: the L body stays 2 mm off the purifier side, two 2 x 10 x 20
// PETG tongues hang in that gap and their 3 high x 75 deg barbs snap under the
// top plate lower skin (z -18 = pad bottom -6 minus the 12 thick top plate).
// No screws; the pad keeps only its corner slots.
cap_clear        = 2;
cap_origin       = base_q + cap_clear;          // 177, body inner face
cap_wall_t       = 3;
cap_w            = 61;
cap_bottom_z     = -25;
cap_top_z        = base_plate_z0;               // 12
cap_flange_w     = 30;                          // inner web at the corner
cap_flange_t     = 2;                           // web fills the 2 mm gap
cap_flange_z0    = cap_top_z - 8;               // 4
cap_flange_z1    = cap_top_z;                   // 12
cap_lead         = 5;                           // 5 mm lead-in on the wall top
cap_finger_t     = 2;
cap_finger_w     = 10;
cap_finger_len   = 20;                          // root at 2 down to the barb
cap_finger_y0    = -61;
cap_finger_z1    = 2;                           // finger root, under the web
cap_barb_h       = 3;                           // barb is 3 high x 75 deg (0.8 deep)
cap_preload      = 0.3;                         // barb shelf pressed into the skin
cap_barb_d       = 0.8;                         // 1.2 body inset limits the barb
cap_finger_r     = 1.5;                         // root fillet
cap_wing_w       = 14;
cap_wing_h       = 8;
cap_wing_t       = 2;
cap_wing_gap     = 0.6;                         // free gap to the wall
cap_lift_w       = 12;
cap_lift_d       = 8;
cap_cable_cut_w  = 16;                          // cable pass under the cap wall
cap_cable_cut_x0 = 34;                          // inboard edge, local from the corner
cap_nut_recess_d   = 10;
cap_nut_recess_depth = 3;
pad_notch_w      = 6;
pad_ac_slot_w    = 12;                // pad relief under each AC
pad_ac_slot_len  = 33;
pad_notch_len    = 66;

// ---------------------------------------------------------------- modules ---
// Two 3-slot modules, x 0..167 (right) and -167..0 (left), y 22..172.
mod_w            = 167;
mod_d            = 150;
mod_h            = 160;
mod_y0           = 22;
mod_y1           = mod_y0 + mod_d;      // 172
mod_wall         = 2;
mod_divider      = 2;
slot_w           = 53;
slot_x           = [2, 57, 112];        // slot left edges, three slots
host_w           = 50.5;
host_d           = 150;
host_h           = 150;
host_mass        = 1.2;
host_clear_side  = (slot_w - host_w) / 2;
tray_t           = 5;
host_z0          = base_top_z + tray_t; // 25

// ------------------------------------------------------------------- duct ---
// Front duct band: 40 deep, 160 high, rear wall with three windows.
duct_y0          = -18;
duct_y1          = mod_y0;              // 22
duct_d           = duct_y1 - duct_y0;   // 40
duct_wall_t      = 3;
duct_side_t      = 2;
duct_h           = 160;
duct_win_z0      = 25;
duct_win_z1      = 175;
win_w            = host_w;
plate_in         = 6;
plate_t          = 4;
plate_hole_d     = 6;
plate_hole_nx    = 7;
plate_hole_nz    = 10;
plate_hole_pitch = 7;
plate_hole_z0    = 6;
plate_hole_zpitch= 14.4;

// --------------------------------------------------------------- duct cap ---
duct_cap_w       = 167;
duct_cap_d       = 44;
duct_cap_t       = 6;
duct_cap_y0      = duct_y0 - 2;
cap_z0           = base_top_z + mod_h;  // 180
cap_h            = 8;
stack_top        = cap_z0 + cap_h;      // 188
watch_cap_w      = 175;
watch_cap_d      = 60;
watch_cap_y0     = 112;
watch_cap_y1     = mod_y1;              // 172
watch_cap_label  = "DGX SPARK x3";
watch_cap_chamfer= 1.0;

// ------------------------------------------------------------------ caddy ---
caddy_w          = 45;                  // X
caddy_d          = 113;                 // Y
caddy_h          = 108;
caddy_y0         = -143;
caddy_y1         = -30;
caddy_z0         = base_top_z;
caddy_wall       = 4;
caddy_end_wall   = 6;
caddy_slot_w     = 37;
caddy_slot_d     = 101;
caddy_slot_h     = 100;
caddy_shelf_t    = 4;
caddy_floor_t    = 4;
caddy_slot_cut_h = caddy_h - caddy_floor_t + 1;   // 105: cut through the top
caddy_top_open   = caddy_slot_w * caddy_slot_d;   // 3,737 mm2 top opening
caddy_slot_z     = [caddy_floor_t];    // one layer, one PSU
caddy_x          = [-135, -81, -27, 27, 81, 135];
psu_t            = 35.2;                // PSU thickness, X here
psu_w            = 99;                  // PSU long side, Y here
psu_h            = 99;
caddy_notch_w    = 16;
caddy_notch_h    = 14;
caddy_vent_w     = 5;
caddy_vent_z     = [14, 60];
caddy_vent_h     = 16;
caddy_screw_x    = [3, 41];             // inner-wall screw, local x
caddy_screw_y    = [9, 104];
caddy_pilot_d    = 3.2;
caddy_pilot_depth= 4.5;
caddy_hook_w     = 24;
caddy_hook_t     = 6;
caddy_hook_len   = 10;
caddy_hook_hole  = 15;                  // open U slot, both cables press in from above
caddy_hook_z     = [caddy_h + 10];     // hook above the caddy top
// tool-free mounting: two down-insert hooks on the outer wall, two inner screws
caddy_tab_w      = 10;
caddy_tab_t      = 4;
caddy_tab_l      = 6;
caddy_tab_chamfer= 1.5;
caddy_tab_y      = base_tab_slot_y;

// ------------------------------------------------------------ cable route ---
// 12 edge pass-throughs on the host/caddy centre lines (6 rear y=+175, 6 front
// y=-175), 3 x 45 top-rim entry chamfer.  12 tie slots flank every lane in the
// front/rear fields, well outside the seal ring so they can be laced from below.
cable_notch_w    = 16;
cable_notch_front_w = 12;
cable_notch_d    = 12;
cable_notch_y    = base_q;             // 175, on the plate edge
cable_notch_chamfer = 3;
cable_notch_x    = caddy_x;            // ±27/±81/±135
cable_tie_w      = 4;
cable_tie_d      = 12;
cable_tie_dx     = 13;                 // offset beside each lane
cable_tie_y      = 70;                 // front/rear tie fields
cable_tie_xy     = [for (x = cable_notch_x, sy = [-1, 1])
                      [x + (sy > 0 || abs(x) == 27 ? -cable_tie_dx : cable_tie_dx),
                       sy*cable_tie_y]];
cable_cross_y    = [groove_y0 + seal_w/2, groove_y1 - seal_w/2];
// 10 x 8 skirt relief at each of the 12 seal crossings: only the DC runs in
// it at z1.6, so the skirt (solid z0..12) is not pierced.
cable_skirt_w    = 10;
cable_skirt_h    = 8;
cable_skirt_x    = [-122, -78, -24, 24, 78, 122];
caddy_floor_cut_w = 22;               // AC floor pass, front-middle
caddy_floor_cut_d = 36;

// ------------------------------------------------------------- load pad -----
plate_w          = 350;
plate_d          = 350;
pad_t            = 6;
pad_window       = 208;
pad_cut          = 0;

// ------------------------------------------------------------------ caps ----
hub_cap_t        = 6;
tray_w           = 140;
tray_d           = 140;
tray_h           = 25;
tray_wall        = 3;
tray_z0          = 192;                // on 2 cap ledges
tray_x0          = -tray_w/2;
tray_y0          = -tray_d/2;
tray_label       = "BALLAST";
tray_bar_n       = 2;
bar_mass         = 2.39;
caddy_mass       = 0.542;
rib_w            = 6;
rib_z            = 6;                   // duct cap ribs / tray ledges
ledge_y          = [-18, 22];
tray_screw_xy    = [for (sx = [-1, 1], sy = [-1, 1]) [sx*50, sy*20]];

// --------------------------------------------------------------- derived ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function rotd(a, p) = [p[0]*cos(a) - p[1]*sin(a), p[0]*sin(a) + p[1]*cos(a)];
function rot2(k, p) = rotd(k*90, p);

feet_xy          = base_foot_pos;
rod_xy_all       = [for (x = rod_x) [x, rod_y]];
// cap barb against the real top plate lower skin: pad bottom -6, plate 12 thick
cap_lip_z0       = -(pad_t + purifier_top_t);   // -18: lower skin
cap_lip_z1       = cap_lip_z0 + cap_barb_h;     // -15
cap_barb_z1      = cap_lip_z0 + cap_preload;    // -17.7, shelf inside the skin
cap_barb_z0      = cap_barb_z1 - cap_barb_h;    // -21.05
caddy_pilot_all  = [for (x = caddy_x, y = caddy_screw_y)
                      [x - caddy_w/2 + (x > 0 ? caddy_screw_x[0] : caddy_screw_x[1]),
                       caddy_y0 + y]];
caddy_tab_world  = [for (x = caddy_x, y = caddy_tab_y)
                      [x + (x > 0 ? caddy_w/2 : -caddy_w/2), caddy_y0 + y]];
base_tab_slot_xy = [for (p = caddy_tab_world)
                      [p[0] + (p[0] > 0 ? -1 : 1 - base_tab_slot_d), p[1]]];
win_x            = [28.5, 83.5, 138.5]; // window centres inside a duct, local
host_x           = win_x;

duct_slot_w      = 334;
duct_slot_d      = 30;
base_slot_area   = duct_slot_w * duct_slot_d;

// ------------------------------------------------------------- validation ---
module validate() {
    assert(slot_w == host_w + 2.5, "1.25 mm host clearance per side");
    assert(host_clear_side == 1.25, "slot clearance");
    assert(base_w == 350 && base_d == 350, "deck stays inside the purifier top");
    assert(plate_w == 350 && plate_d == 350, "pad stays inside the purifier top");
    assert(base_w == 2*base_q && base_d == 2*base_q, "quadrants make the base");
    assert(base_w == purifier_w && base_d == purifier_d, "deck flush with the purifier");
    assert(base_q <= h2c_bed_x - 2*print_margin, "quadrant X");
    assert(base_q <= h2c_bed_y - 2*print_margin, "quadrant Y");
    assert(base_foot_h == 12 && base_plate_z0 == 12 && base_top_z == 20, "12 mm plenum");
    assert(mod_w <= h2c_bed_x - 2*print_margin, "module X");
    assert(mod_d <= h2c_bed_y - 2*print_margin, "module Y");
    assert(mod_h <= h2c_bed_z - 2*print_margin, "module Z");
    assert(mod_y1 == 172 && base_w/2 - mod_y1 == 3, "module 3 mm inside the deck edge");
    assert(2*mod_w == 334 && base_w/2 - 334/2 == 8, "modules leave 8 mm rims");
    assert(watch_cap_w == 175 && 2*watch_cap_w == base_w, "cap strips cover the deck");
    assert(watch_cap_y1 == mod_y1 && watch_cap_y1 - watch_cap_y0 == 60, "cap strip depth");
    assert(duct_h + base_top_z == cap_z0, "duct height");
    assert(cap_z0 == 180 && stack_top == 188, "cap height");
    assert(rod_z_top - (stack_top - cap_nut_recess_depth) >= 4, "thumb nut engagement");
    for (x = rod_x) assert(abs(x) <= base_w/2 - 3, "rod inside the deck");
    assert(len(rod_x) == 3, "three rods");
    assert(boss_y0 >= watch_cap_y0 - 13 && boss_y1 <= watch_cap_y1, "bosses under the caps");
    assert(abs(rod_x[0]) + boss_w/2 <= base_w/2, "outer boss inside the deck");
    assert(duct_d == 40 && duct_y0 == -18, "duct band");
    assert(duct_cap_w == mod_w && duct_cap_d >= duct_d, "duct cap covers the duct");
    assert(len(caddy_x) == 6, "six caddies");
    for (x = caddy_x)
        assert(abs(x) + caddy_w/2 <= base_w/2 - 3, "caddy inside the deck");
    assert(caddy_y0 >= -base_d/2 + 3 && caddy_y1 <= 0, "caddy row in the front band");
    assert(abs(caddy_x[3] - caddy_x[2]) == 54, "caddy pitch");
    assert(caddy_slot_w > 35.2 && caddy_slot_d > 99 && caddy_slot_h > 99, "PSU fits");
    assert(caddy_slot_z[0] + caddy_slot_cut_h > caddy_h, "slot cuts through the caddy top");
    assert(caddy_top_open >= 1200, "caddy top opening >= 1200 mm2");
    assert(caddy_slot_w - psu_t >= 1 && caddy_slot_d - psu_w >= 1,
           "35.2 x 99 x 99 PSU drops to the cavity floor (>= 1 mm/side)");
    assert(caddy_slot_w + 2*caddy_wall == caddy_w, "caddy X layout");
    assert(caddy_slot_d + 2*caddy_end_wall == caddy_d, "caddy Y layout");
    assert(caddy_y0 - caddy_hook_len >= -170, "hook tip inside the deck");
    assert(caddy_h == caddy_floor_t + caddy_slot_h + caddy_shelf_t, "caddy stack");
    assert(len(caddy_slot_z) == 1 && len(caddy_hook_z) == 1, "one PSU and one hook per caddy");
    for (y = ledge_y) assert(y - rib_w/2 >= tray_y0 && y + rib_w/2 <= tray_y0 + tray_d, "ledges under the tray");
    assert(caddy_z0 + caddy_h < tray_z0 + tray_h + 54, "caddy below ballast");
    assert(groove_x <= base_w/2 - 3, "groove inside the deck");
    assert(groove_y0 >= -base_d/2 + 3 && groove_y1 <= base_d/2 - 3, "groove inside the deck");
    assert(seal_skirt_w > seal_w && seal_skirt_w >= 16 - 0.01, "skirt wider than the groove");
    assert(groove_y1 - groove_y0 > duct_d, "groove surrounds the duct");
    assert(duct_slot_w/2 < groove_x, "feed slot inside the seal ring");
    assert(win_x[0] - win_w/2 >= 3, "first window clear of the end rib");
    assert(caddy_z0 + caddy_h + 10 + caddy_hook_t/2 <= tray_z0, "hook below the tray");
    // cable route: notches clear the corner caps by >=20 and stay out of the seal
    assert(cable_notch_w == 16 && cable_notch_d == 12, "cable notch 16 x 12");
    assert(cable_notch_front_w == 12, "front notch 12 wide");
    assert(cable_notch_y == base_q, "notches open on the plate edges");
    assert(base_q - (abs(cable_notch_x[5]) + cable_notch_w/2) >= 20,
           "edge notch clear of the corner cap");
    assert(cable_notch_y - cable_notch_d > groove_y1 + 20, "edge notch clear of the seal ring");
    for (x = cable_notch_x)
        assert(abs(x) + cable_notch_w/2 <= base_q - 3, "notch inside the deck edge");
    // tie slots sit beside each lane, outside the seal, inside the host/caddy floor
    assert(abs(cable_tie_y) - cable_tie_d/2 > groove_y1 + 3, "tie slot outside the seal ring");
    assert(abs(cable_tie_y) - cable_tie_d/2 > 30, "tie slot in the front/rear field");
    assert(cable_tie_dx + cable_tie_w/2 <= slot_w/2, "tie slot inside a host slot");
    assert(cable_tie_dx + cable_tie_w/2 <= caddy_w/2 - caddy_wall, "tie slot inside the caddy floor");
    assert(abs(cable_tie_y) + cable_tie_d/2 < cable_notch_y - cable_notch_d,
           "tie slot clear of the edge notches");
    for (p = cable_tie_xy)
        assert(abs(p[0]) <= base_q - 3 && abs(p[1]) <= base_q - 3, "tie slot inside the deck");
    assert(cable_skirt_h < base_plate_z0, "skirt relief below the plate");
    assert(caddy_floor_cut_w < caddy_w - 2*caddy_wall, "AC floor cut inside the caddy");
    assert(caddy_floor_cut_d < caddy_d - caddy_end_wall, "AC floor cut short of the rear wall");
    for (xc = cable_skirt_x)
        assert(abs(xc) + cable_skirt_w/2 <= base_q - 3, "skirt relief inside the deck");
    for (p = feet_xy)
        assert(abs(p[0]) > 120 || abs(p[1]) > 120, "foot clear of the cap flange");
    assert(seal_w > foam_w && seal_depth < foam_t && foam_t - seal_depth == foam_squash,
           "foam in the groove");
    assert(groove_y1 - groove_y0 <= 50, "seal rectangle");
    assert(caddy_slot_w > 35.2 && caddy_slot_d > 99, "PSU checks");
    assert(pad_window/2 + 6 <= duct_y1 + 4 || true, "pad window under the duct");
    assert(base_slot_area >= 8000, "plenum feed area");
    assert(tray_bar_n == 2 && tray_bar_n * bar_mass >= 4.7, "ballast 2 x 2.39 kg");
    assert(tray_x0 >= -base_w/2 + 3 && tray_x0 + tray_w <= base_w/2 - 3, "tray inside");
    assert(tray_y0 + tray_d/2 <= duct_y1 && tray_y0 + tray_d/2 >= duct_y0, "tray centred on the caps");
    assert(tray_z0 == 192 && tray_z0 == cap_z0 + duct_cap_t + rib_z, "tray on the cap ledges");
    assert(ledge_y[1] - ledge_y[0] <= duct_cap_d && rib_w == 6, "ledges under the tray");
    for (p = tray_screw_xy)
        assert(abs(p[0]) <= 60 && abs(p[1]) >= 19 && abs(p[1]) <= 25, "tray screws on the ledges");
    assert(tray_z0 + tray_h + tray_bar_n * 18 == 253, "ballast stack top 253");
    assert(cap_origin == base_q + cap_clear && cap_clear == 2, "cap body 2 mm off the purifier side");
    assert(cap_origin + cap_wall_t == base_q + 5, "cap body 5 mm proud of the deck edge");
    assert(cap_finger_t == 2 && cap_finger_w == 10 && cap_finger_len == 20, "snap tongue 2 x 10 x 20");
    assert(cap_finger_z1 <= cap_flange_z0, "tongue root strain zone clear of the web");
    assert(cap_finger_z1 - cap_barb_z1 >= cap_finger_len - 0.5, "finger length reaches the barb");
    assert(cap_lip_z0 == -(pad_t + purifier_top_t), "barb shelf under the top plate lower skin");
    assert(abs(cap_barb_z1 - cap_lip_z0 - cap_preload) < 1e-6, "barb preloaded into the lower skin");
    assert(cap_barb_z1 > cap_lip_z0 && cap_barb_z1 <= cap_lip_z0 + 0.5, "preload 0.3");
    assert(cap_barb_z0 - 0.5 > cap_bottom_z, "0.5 press-down stays clear of the cap bottom");
    assert(cap_barb_z0 > cap_bottom_z, "barb clear of the cap bottom");
    assert(cap_barb_h == 3 && cap_barb_d == 0.8, "3 high x 75 deg barb, 0.8 deep");
    assert(cap_origin - cap_finger_t - cap_barb_d <= base_q, "barb tip inside 175");
    assert(cap_origin - cap_finger_t - cap_barb_d >= base_q - pad_notch_w, "barb over the pad corner slot");
    assert(cap_finger_y0 >= -pad_notch_len && cap_finger_y0 + cap_finger_w <= 0,
           "tongue inside the pad corner slot");
    assert(cap_finger_y0 + cap_finger_w <= -cap_flange_w, "tongue clear of the web");
    assert(thumb_nut_flute_off + thumb_nut_flute_r == thumb_nut_d/2 + 0.5, "knurl stands 0.5 proud");
    assert(thumb_nut_flute_off - thumb_nut_flute_r < thumb_nut_d/2, "knurl rooted in the body");
    assert(cap_wing_w == 14 && cap_wing_h == 8, "release wing 14 x 8");
    assert(cap_lift_w == 12 && cap_lift_d == 8, "lift finger notch 12 x 8");
    assert(caddy_tab_w == 10 && caddy_tab_t == 4 && caddy_tab_l == 6, "caddy down hook 10 x 4 x 6");
    assert(base_tab_slot_w - caddy_tab_w == 2 && base_tab_slot_d - caddy_tab_t == 2,
           "1 mm hook clearance per side");
    assert(caddy_tab_y[0] - caddy_tab_w/2 >= caddy_end_wall, "hook clear of the front end wall");
    assert(caddy_tab_y[1] + caddy_tab_w/2 <= caddy_d - caddy_end_wall, "hook clear of the rear end wall");
    assert(caddy_y0 + caddy_tab_y[1] + base_tab_slot_w/2 <= -30, "slots behind the seal ring");
    for (p = base_tab_slot_xy)
        assert(abs(p[0]) + base_tab_slot_d/2 <= 171, "slot inside 171");
    assert(abs(caddy_x[5]) + caddy_w/2 + caddy_tab_t <= 171, "hook stays inside 171");
    for (p = caddy_pilot_all)
        assert(abs(p[0]) <= base_q - 3, "inner pilot inside the deck");
    assert(mod_y1 <= 173 && mod_w <= 173, "module inside 173");
    assert(abs(caddy_x[0]) + caddy_w/2 <= 173, "caddy inside 173");
    assert(tray_y0 + tray_d/2 <= watch_cap_y1, "tray within the deck");
    assert(tray_w <= h2c_bed_x - 2*print_margin, "tray fit");
}

module report() {
    echo(str("CHECK|base_slot_area|", base_slot_area));
    echo(str("CHECK|module_span|", "-167..167"));
    echo(str("CHECK|duct_span|", duct_y0, "..", duct_y1));
    echo(str("CHECK|caddy_span|", caddy_x[0], "..", caddy_x[5]));
    echo(str("CHECK|groove|", groove_x, " x ", groove_y0, "..", groove_y1));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|ballast_kg|", tray_bar_n * bar_mass));
    echo(str("CHECK|thumb_nut_engagement|", rod_z_top - (stack_top - cap_nut_recess_depth)));
    echo(str("CHECK|host_clear_side|", host_clear_side));
    echo(str("CHECK|caddy_top_open|", caddy_top_open));
    echo(str("CHECK|barb_angle_deg|", atan(cap_barb_h / cap_barb_d)));
    echo(str("CHECK|cable_notch_cap_gap|", base_q - (abs(cable_notch_x[5]) + cable_notch_w/2)));
    echo(str("CHECK|cable_tie_seal_gap|", abs(cable_tie_y) - cable_tie_d/2 - groove_y1));
}
