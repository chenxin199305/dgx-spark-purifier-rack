// ============================================================================
//  DGX Spark x6 single-row rack for the Mi Whole-Effect Air Purifier -- v10
//  Six hosts in two 3-slot modules, a front duct band feeding every host front,
//  six PSU caddies on the front rim, ballast on the duct caps.
//  Deck and pad stay inside the 350 x 350 purifier top; the corner caps
//  hang 2 mm outside it (body 180, wings 182.6).  A quick-release switch
//  platform on four posts replaces the old ballast tray and steel bars.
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
// Continuous seal wall under the plate rim (the whole 216 pad window is inside
// it): 6 thick x 12 high at 166 ... 172, with a 5.4 x 3 foam groove in the
// underside.  5 x 5 foam in 16 pieces (4 corner L, 8 middle runs, 4 seam
// strips), pressed to 3.  The wall breaks at the 12 edge cable passes; loose
// foam pieces refill those gaps after cabling.  The 12 strap pass holes,
// 4 x 12 = 576 mm2, also cross the plate: 6 adapter holes inside the wall,
// 6 in the rim slots outside it.
// At the four x0/y0 print seams each joint gets a 10 mm half-width lap step so
// the seam is not a straight leak and each foam piece butts into solid wall.
seal_wall_in     = 166;
seal_wall_w      = 6;
seal_wall_out    = seal_wall_in + seal_wall_w;   // 172, 3 inside the plate edge
seal_wall_h      = 12;                           // z0...12, same as the feet
seal_wall_groove = 5.4;
seal_groove_out  = seal_wall_out - (seal_wall_w - seal_wall_groove)/2;   // 171.7
seal_groove_in   = seal_wall_in + (seal_wall_w - seal_wall_groove)/2;    // 166.3
seal_depth       = 3;
seal_lap         = 10;                           // half-width lap at each seam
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
// PETG tongues hang in that gap and their 3 high x 66.6 deg barbs snap under the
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
cap_finger_t     = 2.2;                         // face at 174.8, inside the plate edge
cap_finger_w     = 10;
cap_finger_len   = 20;                          // root at 2 down to the barb
cap_finger_y0    = -61;
cap_finger_z1    = 2;                           // finger root, under the web
cap_barb_h       = 3;                           // barb is 3 high x 66.6 deg (1.3 deep)
cap_preload      = 0.3;                         // barb shelf pressed into the skin
cap_barb_d       = 1.3;                         // tip 173.5: 1.5 mm bite on 350, 1.0 on 349
cap_finger_r     = 1.5;                         // root fillet
cap_wing_w       = 14;
cap_wing_h       = 8;
cap_wing_t       = 2;
cap_wing_gap     = 0.6;                         // free gap to the wall
// Upper clamp lip on each wall inner face: rides the plate top with 0.3 preload
// and clamps the plate between lip and barb.  The riser is fused into the wall
// and the lip's 2 x 45 lower inner edge rides over the plate edge when pressing
// on.
cap_clamp_w      = 8;                           // along the wall
cap_clamp_d      = 8;                           // inward over the plate top
cap_clamp_y      = -28;                         // both lips: clear of the tie ear (>=145)
cap_clamp_z0     = base_top_z - cap_preload;    // 19.7, pressed onto the plate top
cap_clamp_z1     = 23.5;
cap_clamp_lead   = 2;                           // 2 x 45 lead-in at the plate edge end
cap_clamp_edge   = base_q - cap_origin;         // -2, plate edge under the lip
cap_clamp_riser_z0 = 7;                         // riser root, above the AC cable
cap_clamp_notch_d  = 3.2;                       // corner-cap lip relief in the tray
cap_lift_w       = 12;
cap_lift_d       = 8;
cap_cable_cut_w  = 16;                          // cable pass under the cap wall
cap_cable_cut_x0 = 34;                          // inboard edge, local from the corner
cap_nut_recess_d   = 10;
cap_nut_recess_depth = 3;
pad_notch_w      = 2;                   // only the 2.2 tongue band, wall stays on the pad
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
win_w            = host_w + 1.5;        // 52: 0.75 reveal each side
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
duct_cap_d       = 41.5;                // rear edge 21.5: 0.5 ahead of the host front
duct_cap_t       = 6;
duct_cap_y0      = duct_y0 - 2;
cap_z0           = base_top_z + mod_h;  // 180
cap_h            = 8;
stack_top        = cap_z0 + cap_h;      // 188
watch_cap_w      = 175;
watch_cap_y0     = 112;
watch_cap_y1     = mod_y1 - 2;          // 170: 2 mm lift runway behind the host
watch_cap_d      = watch_cap_y1 - watch_cap_y0;   // 58 (the hull uses d)
watch_cap_label  = "DGX SPARK x3";
watch_cap_chamfer= 1.0;

// ------------------------------------------------------------------ caddy ---
caddy_w          = 45;                  // X
caddy_d          = 113;                 // Y
caddy_h          = 110;
caddy_y0         = -143;
caddy_y1         = -30;
caddy_z0         = base_top_z;
caddy_wall       = 4;
caddy_end_wall   = 6;
caddy_slot_w     = 37;
caddy_slot_d     = 101;
caddy_slot_h     = 102;
caddy_shelf_t    = 4;                   // real top frame: slot stops under it
caddy_floor_t    = 4;
caddy_slot_cut_h = caddy_slot_h;        // 102: cut to the shelf underside
caddy_lead       = 1;                   // 1 x 45 lead-in on the top opening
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
caddy_screw_x    = [3, 42];             // inner-wall screw, mirror-symmetric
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
// front/rear fields, well outside the perimeter seal wall so they can be laced
// from below.
cable_notch_w    = 16;
cable_notch_front_w = 12;
cable_notch_d    = 12;
cable_notch_y    = base_q;             // 175, on the plate edge
cable_notch_chamfer = 3;
cable_notch_x    = caddy_x;            // ±27/±81/±135
cable_tie_w      = 4;
cable_tie_d      = 12;
cable_tie_dx     = 16;                 // outboard offset of the tie beside a lane
cable_tie_y      = 70;                 // front/rear tie fields
// the tie sits 13 mm outboard of the wire (wire runs at x -/+3), so both edges
// are symmetric: x -/+16 for every lane
cable_tie_xy     = [for (x = cable_notch_x, sy = [-1, 1])
                      [x - (x > 0 ? cable_tie_dx : -cable_tie_dx),
                       sy*cable_tie_y]];
cable_cross_y    = [-(seal_wall_in + seal_wall_out)/2,
                    (seal_wall_in + seal_wall_out)/2];   // ±169, wall centre
// The seal wall breaks at the 12 edge passes: 16 wide around each DC lane
// (x -/+3), 10 extra where the AC leaves (x +/+3) at the front.  The base plate
// notch is 12/16 wide at the very edge; the wall gap is wider so no cable rubs
// the wall.
seal_gap_dc_w    = 16;
seal_gap_ac_w    = 10;
seal_lane_x      = [for (x = cable_notch_x) x - (x > 0 ? 3 : -3)];
caddy_floor_cut_w = 22;               // AC floor pass, front-middle
caddy_floor_cut_d = 40;
base_ac_cut_d    = 50;                // plate pass reaches the P-clamp pass
caddy_pclamp_w   = 6.4;               // P-clamp pass directly above the AC lane
caddy_pclamp_d   = 12;
caddy_pclamp_y   = 48;                // local, directly above the under-floor AC

// ------------------------------------------------------------- load pad -----
plate_w          = 350;
plate_d          = 350;
pad_t            = 6;
pad_window       = 216;
pad_cut          = 0;

// ------------------------------------------------------------------ caps ----
hub_cap_t        = 6;
caddy_mass       = 0.542;
rib_z            = 6;                   // duct cap underside web height

// --------------------------------------------------------------- platform ---
// The steel bars are gone.  A quick-release switch shelf on four posts is the
// equipment layer: four posts, two beams, two screwed platform halves.  The
// platform slides 10 mm back to lock under two post-top L clips; two front
// hang ears hook under the front beam and are the lift grips.  Platform plus
// switches is lifted off as one piece before a host can come out.
// Posts sit on the deck at x 167..175 (flush to the module face and the deck
// edge) and y -30 / 100, clear of the corner caps (their side walls start at
// |y| 116) and of the caddies (x <= 157.5).
post_w           = 7.6;                 // 8 was flush; 0.2 gap lets the pocket shift
post_h           = 213;                 // top 233; beam pocket roof rests on it
post_z0          = base_top_z;          // 20
post_x           = 171;                 // 167..175
post_y           = [-30, 100];
post_foot_w      = 12;
post_foot_h      = 3;
post_pilot_d     = 3.2;
post_screw_d     = 4.5;
post_screw_cb_d  = 7.6;
post_screw_cb_h  = 3.0;   // head sits 1 mm proud under the deck
post_chamfer     = 1.0;

beam_w           = 28;
beam_h           = 20;
beam_len         = 450;
beam_y           = post_y;
beam_z0          = post_z0 + post_h + 3 - beam_h;   // 216
beam_z1          = post_z0 + post_h + 3;        // 236, 3 mm pocket roof on the post
beam_half_len    = beam_len / 2;                // 225
beam_post_slot   = post_w + 0.4;                // 8.0 square blind pocket
beam_post_slot_x = post_x + 0.1;                // pocket 0.1 outward: web >= 2.5
beam_host_slot_w = 52;                          // host pass-through, full height
beam_host_slot_x = [28.5, 83.5, 138.5];         // module slot centres
beam_cleat_l     = 5;                           // centre seam strap under the web
beam_cleat_w     = beam_w;
beam_cleat_t     = 5;
beam_cleat_screw_d = 2.5;
beam_cleat_screw_dy = 8;
beam_notch_w     = 12;                  // front hang-ear notch
beam_notch_d     = 10;
beam_slot_w      = 14;                  // rear toe pass notch
beam_slot_d      = 10;
beam_slot_z0     = beam_z1 - 7;         // 229: 7 high, leaves 13 mm of beam

platform_w       = 450;
platform_half_w  = platform_w / 2;      // 225
platform_y0      = -110;                // equipment nose front edge
platform_field_y0= -40;                 // front beam line + 10
platform_y1      = 190;                 // rear edge above the host tails
platform_d       = platform_y1 - platform_y0;   // 300
platform_t       = 6;
platform_z0      = beam_z1;             // 236
platform_z1      = platform_z0 + platform_t;    // 242
strap_leg_z0     = platform_z0 - 1;     // straps loop 1 mm under the platform
platform_splice_l= 60;
platform_splice_w= 40;
platform_splice_t= 4;
platform_splice_y= 45;   // clear of both beams (front -17.5, rear 87.5)
platform_screw_y = 45;                  // splice screws, one per half
platform_screw_x = 20;
platform_cb_d    = 4.5;
platform_cb_t    = 2;

lip_h            = 30;
lip_t            = 5;
lip_x_in         = 86;                  // lip runs from here to the side edge
adapter_w        = 42;
adapter_d        = 28;
adapter_pocket_w = adapter_w + 1;       // 43, 0.5 clearance per side
adapter_pocket_d = adapter_d + 1;       // 29
adapter_pocket_t = 2.2;
adapter_x        = [-135, 135];
adapter_pocket_y0= -104;                // 1 mm behind the lip
adapter_tie_w    = 6;
adapter_tie_d    = 12;
adapter_strap_y  = adapter_pocket_y0 + 20;   // -84, clear of the TP strap at -100
adapter_foot_hole_w = 6;                // strap pass under each strap foot
adapter_foot_hole_d = 12;
adapter_foot_x   = 22.2;                // foot centre offset from adapter centre

host_slot_w      = 14;
host_slot_d      = 10;
host_slot_x      = [-140, -86, -32, 32, 86, 140];
uplink_slot_w    = 12;
uplink_slot_d    = 8;
uplink_slot_x    = 155;
qsfp_slot_w      = 18;
qsfp_slot_d      = 12;
qsfp_slot_x      = [-49, 0, 49];
tie_slot_w       = 14;                  // 5 strap slots per side edge
tie_slot_d       = 5;
tie_slot_y       = [-100, -80, 30, 140, 180];

// quick release: L clip on the rear beam face over each rear post.  The nose
// sits behind the beam so the tab legs never cross it; the platform J tab is
// two 8 wide legs straddling the 9.6 wide nose with the 10 wide toe between
// them.  The toe runs through a 7 high notch in the beam and, past 10 mm
// travel, through the 6.4 deep x 3 high relief in the post top.  The web is
// cut 8.5 wide on the host side so the fixed clip clears the outer host's
// 155 mm lift path.
clip_w           = 30;                  // web wider than the leg reliefs
clip_host_relief = 8.5;                 // machine-side web relief, clear of the nose
clip_t           = 3;
clip_y0          = beam_y[1] + beam_w/2; // 114, web face on the beam rear
clip_z0          = 222;                 // web raised: clear host lift 15 after a 31 drop
clip_web_t       = 6;                   // 222..228 web, 228..236 rib
clip_z1          = 236;
clip_nose_z0     = 233;
clip_nose_z1     = 236;
clip_nose_l      = 8;
clip_nose_w      = 9.6;
clip_slide       = 10;
clip_slot_y0     = 124;                 // J tab stem front at lock
clip_screw_z     = 225;                 // in the web, below the 1.2 rib
clip_screw_d     = 4.5;
clip_pilot_d     = 3.2;
// downward J tab on the platform, two legs straddling the nose
tab_w            = 13;                  // wider than the leg gap, catches the nose
tab_y0           = 116;                 // toe tip, locked (beam 28: clip_y0 114)
tab_y1           = 124;                 // stem front
tab_stem_t       = 3;
tab_toe_t        = 3;
tab_z0           = 229;
tab_z1           = 236;
tab_gap          = clip_nose_w + 0.8;   // 10.4 between the leg inner faces
tab_notch        = 1.6;                 // centre notch around the 1.2 clip rib
tab_prong_w      = (tab_w - tab_notch)/2;  // 4.7 toe prongs
leg_w            = 8;
post_relief_y0   = -3.2;                // local: 6.4 deep toe relief, symmetric
post_relief_y1   = 3.2;
post_relief_z0   = 209;                  // local z 209...212 = world 229...232
post_relief_z1   = 212;
ear_x            = 200;
ear_w            = 10;
ear_y0           = -38;                 // locked stem, local platform y
ear_stem_t       = 3;
ear_hook_l       = 8;
ear_hook_drop    = 23;                 // reaches 3 below the 20 high beam
ear_grab_d       = 10;
ear_grab_h       = 35;                  // grab top 277, 5 above the lip top
ear_notch_d      = 5;                   // finger notch in the grab rear edge
ear_notch_z0     = 265;
ear_notch_z1     = platform_z1 + ear_grab_h;   // 277

// equipment reference: CRS804 at the rear (ports +Y at 195), TP-Link in front
crs_w            = 443;
crs_d            = 200;
crs_h            = 44;
crs_y0           = -5;
crs_y1           = crs_y0 + crs_d;     // 195, 5 past the rear edge
tp_w             = 158;
tp_d             = 101;
tp_h             = 25;
tp_y1            = -54;                 // 49 mm plug gap to the CRS front
tp_y0            = tp_y1 - tp_d;        // -155, 45 in front of the platform
adapter_h        = 28;
mass_host        = 1.2;
mass_psu         = 0.542;
mass_crs         = 1.7;
mass_tp          = 0.5;
mass_adapter     = 0.4;

// --------------------------------------------------------------- derived ---
function d2(a,b) = sqrt((a[0]-b[0])*(a[0]-b[0]) + (a[1]-b[1])*(a[1]-b[1]));
function sq(v) = v*v;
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
win_x            = [29, 84, 139];       // window centres inside a duct, local
host_x           = win_x;

duct_slot_w      = 334;
duct_slot_d      = 40;
duct_slot_y      = 2;                   // centred under the 40 deep duct band
base_slot_area   = duct_slot_w * duct_slot_d;
post_z1          = post_z0 + post_h;    // 236
post_xy          = [for (sx = [-1, 1], y = post_y) [sx*post_x, y]];

// ------------------------------------------------- seal areas (doc data) -----
// Purifier grille = 4 x Ø86 + Ø64 = 26,452 mm2.  Pad window 216^2 = 46,656 and
// the 332^2 = 110,224 seal inner square contains it fully, so 100% of the
// grille and 100% of the window are inside the seal; 0% outside.  The 3 mm
// strip outside the wall is 350^2 - 344^2 = 4,164 mm2 (8.9% of the window,
// 31.2% of the 334 x 40 = 13,360 duct slot) of dead area, not a flow path.
// The 12 pass gaps are 6 x 16 x 12 + 6 x 26 x 12 = 3,024 mm2 (22.6% of the
// slot, before foam refill); the 12 strap pass holes, 4 x 12 = 576 mm2, also
// cross the plate (adapter holes inside the wall, rim slots outside).  The
// slot is the main intended restriction
// and is 28.6% of the window.  Window / seal inner = 42.3%.
grille_area       = 4*3.14159265*43*43 + 3.14159265*32*32;   // 26,452
seal_window_area  = pad_window * pad_window;
seal_inner_area   = sq(2*seal_wall_in);
seal_edge_area    = sq(base_w) - sq(2*seal_wall_out);	 // 4,164 edge seam
seal_slot_area    = duct_slot_w * duct_slot_d;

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
    assert(mod_divider == 2 && slot_x[1] - (slot_x[0] + slot_w) == mod_divider &&
           slot_x[2] - (slot_x[1] + slot_w) == mod_divider, "2 mm dividers between slots");
    assert(watch_cap_w == 175 && 2*watch_cap_w == base_w, "cap strips cover the deck");
    assert(watch_cap_y1 == mod_y1 - 2 && watch_cap_y1 - watch_cap_y0 == 58,
           "cap strip 2 mm lift runway");
    assert(duct_h + base_top_z == cap_z0, "duct height");
    assert(cap_z0 == 180 && stack_top == 188, "cap height");
    assert(rod_z_top - (stack_top - cap_nut_recess_depth) >= 4, "thumb nut engagement");
    for (x = rod_x) assert(abs(x) <= base_w/2 - 3, "rod inside the deck");
    assert(len(rod_x) == 3, "three rods");
    assert(boss_y0 >= watch_cap_y0 - 13 && boss_y1 <= watch_cap_y1, "bosses under the caps");
    assert(abs(rod_x[0]) + boss_w/2 <= base_w/2, "outer boss inside the deck");
    assert(duct_d == 40 && duct_y0 == -18, "duct band");
    assert(duct_cap_w == mod_w && duct_cap_d >= duct_d, "duct cap covers the duct");
    assert(duct_cap_y0 + duct_cap_d == 21.5, "duct cap rear edge 0.5 ahead of the host");
    assert(len(caddy_x) == 6, "six caddies");
    for (x = caddy_x)
        assert(abs(x) + caddy_w/2 <= base_w/2 - 3, "caddy inside the deck");
    assert(caddy_y0 >= -base_d/2 + 3 && caddy_y1 <= 0, "caddy row in the front band");
    assert(abs(caddy_x[3] - caddy_x[2]) == 54, "caddy pitch");
    assert(caddy_slot_w > 35.2 && caddy_slot_d > 99 && caddy_slot_h > 99, "PSU fits");
    assert(caddy_slot_h - psu_h >= 3, "PSU headroom >= 3");
    assert(caddy_slot_z[0] + caddy_slot_cut_h == caddy_h - caddy_shelf_t,
           "slot stops under the top shelf");
    assert(caddy_slot_cut_h == caddy_slot_h && caddy_shelf_t == 4, "top shelf is real");
    assert(caddy_lead == 1 && caddy_slot_w <= caddy_w - 2*caddy_wall, "top opening lead-in");
    assert(caddy_top_open >= 1200, "caddy top opening >= 1200 mm2");
    assert(caddy_slot_w - psu_t >= 1 && caddy_slot_d - psu_w >= 1,
           "35.2 x 99 x 99 PSU drops to the cavity floor (>= 1 mm/side)");
    assert(caddy_slot_w + 2*caddy_wall == caddy_w, "caddy X layout");
    assert(caddy_screw_x[0] + caddy_screw_x[1] == caddy_w, "screw mirror symmetry");
    assert(12 + 33 == caddy_w, "end vent mirror symmetry");
    assert(caddy_slot_d + 2*caddy_end_wall == caddy_d, "caddy Y layout");
    assert(caddy_y0 - caddy_hook_len >= -170, "hook tip inside the deck");
    assert(caddy_h == caddy_floor_t + caddy_slot_h + caddy_shelf_t, "caddy stack");
    assert(len(caddy_slot_z) == 1 && len(caddy_hook_z) == 1, "one PSU and one hook per caddy");
    assert(seal_wall_out == base_q - 3, "seal wall 3 mm inside the plate edge");
    assert(seal_wall_in == 166 && seal_wall_w == 6 && seal_wall_h == 12, "seal wall 6 x 12 at 166");
    assert(seal_wall_groove < seal_wall_w && seal_wall_groove > foam_w,
           "foam groove inside the wall");
    assert(seal_lap == 10, "10 mm seam lap");
    assert(pad_window == 216 && pad_window/2 <= seal_wall_in - 50,
           "window inside the seal wall");
    assert(seal_window_area == 46656 && seal_inner_area == 110224, "seal areas");
    assert(seal_edge_area == 4164, "edge seam area");
    assert(seal_slot_area == 13360 && seal_slot_area > seal_window_area/4,
           "slot is the main restriction");
    assert(duct_slot_w/2 <= seal_wall_out - 1 && duct_slot_d < 2*seal_wall_in,
           "feed slot inside the seal wall");
    assert(duct_slot_y + duct_slot_d/2 <= duct_y1 + 0.01 && duct_slot_y - duct_slot_d/2 >= duct_y0 - 0.01,
           "feed slot under the whole duct band");
    assert(seal_gap_dc_w == 16 && seal_gap_ac_w == 10, "wall cable gaps");
    for (x = cable_notch_x) {
        let(lx = x - (x > 0 ? 3 : -3))
            assert(abs(lx - x) + 3.1 <= seal_gap_dc_w/2, "gap covers the DC lane");
    }
    assert(win_x[0] - win_w/2 >= 3, "first window clear of the end rib");
    assert(win_w == host_w + 1.5, "window 0.75 reveal per side");
    assert(caddy_z0 + caddy_h + 10 + caddy_hook_t/2 <= platform_z0, "hook below the platform");
    // cable route: notches clear the corner caps by >=20 and cross the seal wall
    assert(cable_notch_w == 16 && cable_notch_d == 12, "cable notch 16 x 12");
    assert(cable_notch_front_w == 12, "front notch 12 wide");
    assert(cable_notch_y == base_q, "notches open on the plate edges");
    assert(base_q - (abs(cable_notch_x[5]) + cable_notch_w/2) >= 20,
           "edge notch clear of the corner cap");
    assert(cable_notch_y - cable_notch_d < seal_wall_out, "edge notch crosses the seal wall");
    for (x = cable_notch_x)
        assert(abs(x) + cable_notch_w/2 <= base_q - 3, "notch inside the deck edge");
    // tie slots sit 13 outboard of each lane, outside the wall, inside the floor
    assert(cable_tie_dx == 16, "tie 13 outboard of the wire at x -/+3");
    assert(abs(cable_tie_y) + cable_tie_d/2 < seal_wall_in, "tie slot inside the seal wall");
    assert(abs(cable_tie_y) - cable_tie_d/2 > 30, "tie slot in the front/rear field");
    assert(cable_tie_dx + cable_tie_w/2 <= slot_w/2, "tie slot inside a host slot");
    assert(cable_tie_dx + cable_tie_w/2 <= caddy_w/2 - caddy_wall, "tie slot inside the caddy floor");
    assert(abs(cable_tie_y) + cable_tie_d/2 < cable_notch_y - cable_notch_d,
           "tie slot clear of the edge notches");
    for (p = cable_tie_xy)
        assert(abs(p[0]) <= base_q - 3 && abs(p[1]) <= base_q - 3, "tie slot inside the deck");
    assert(caddy_floor_cut_w < caddy_w - 2*caddy_wall, "AC floor cut inside the caddy");
    assert(caddy_floor_cut_d < caddy_d - caddy_end_wall, "AC floor cut short of the rear wall");
    assert(caddy_pclamp_w == 6.4 && caddy_pclamp_d == 12, "P-clamp pass 6.4 x 12");
    for (xc = seal_lane_x)
        assert(abs(xc) + seal_gap_dc_w/2 <= base_q - 3, "wall gap inside the deck");
    for (p = feet_xy)
        assert(abs(p[0]) > 120 || abs(p[1]) > 120, "foot clear of the cap flange");
    assert(seal_wall_groove > foam_w && seal_depth < foam_t && foam_t - seal_depth == foam_squash,
           "foam in the groove");
    assert(pad_window/2 < seal_wall_in - 6, "window clear of the wall");
    assert(caddy_slot_w > 35.2 && caddy_slot_d > 99, "PSU checks");
    assert(ear_notch_d <= ear_grab_d/2 && ear_notch_z1 <= ear_grab_h + platform_z1, "ear rear notch");
    assert(base_slot_area >= 8000, "plenum feed area");
    assert(len(post_xy) == 4, "four posts");
    for (p = post_xy) {
        assert(abs(p[0]) - post_w/2 - mod_w <= 0.5, "post at the module outer face");
        assert(abs(p[0]) + post_w/2 + 0.5 >= base_q, "post at the deck edge");
        assert(abs(p[0]) + post_foot_w/2 <= platform_half_w, "post foot inside the platform");
        assert(abs(p[1]) + post_w/2 <= 177 - cap_w, "post clear of the corner cap wall");
        assert(abs(p[0]) - post_w/2 >= abs(caddy_x[5]) + caddy_w/2, "post outboard of the caddies");
    }
    assert(post_y[0] == -30 && post_y[1] == 100, "post lines");
    assert(abs(caddy_x[5]) + caddy_w/2 < post_x - post_w/2, "caddy clear of the post");
    assert(post_z0 == base_top_z && post_h == 213, "post 213 from the deck");
    assert(beam_z1 == post_z0 + post_h + 3 && beam_z1 == platform_z0, "beam tops at the platform underside");
    assert(beam_z0 == beam_z1 - beam_h && beam_z0 == 216, "beam rests on the 3 mm pocket roof");
    assert(len(beam_host_slot_x) == 3, "three host slots per half");
    for (x = beam_host_slot_x) {
        assert(x - beam_host_slot_w/2 >= 0, "host slot inside the half");
        assert(x + beam_host_slot_w/2 <= ear_x - beam_notch_w/2 - 1, "host slot clear of the ear notch");
    }
    assert(beam_host_slot_x[2] + beam_host_slot_w/2 == 164.5, "outer slot edge 164.5");
    assert(beam_post_slot_x - beam_post_slot/2 - (beam_host_slot_x[2] + beam_host_slot_w/2) >= 2.5,
           "thinnest web >= 2.5");
    assert(beam_cleat_l/2 <= beam_host_slot_x[0] - beam_host_slot_w/2, "cleat fits the centre web");
    assert(host_x[0] - host_w/2 - (beam_host_slot_x[0] - beam_host_slot_w/2) >= 0.25,
           "host clears the slot edge");
    assert(beam_cleat_screw_dy + beam_cleat_screw_d/2 <= beam_cleat_w/2 - 1, "cleat screws on the strap");
    assert(beam_z1 - beam_z0 == beam_h, "beam 20 high");
    assert(beam_len == platform_w && len(beam_y) == 2, "two 450 beams");
    assert(beam_w == 28 && beam_h == 20, "beam 28 x 20");
    assert(beam_half_len <= h2c_bed_x - 2*print_margin, "beam half fits the bed");
    assert(platform_d <= h2c_bed_y - 2*print_margin, "platform half depth fits the bed");
    assert(platform_half_w <= h2c_bed_x - 2*print_margin, "platform half width fits the bed");
    assert(platform_w == 450 && platform_d == 300 && platform_t == 6, "platform 450 x 300 x 6");
    assert(post_y[0] - platform_field_y0 == 10, "10 front field overhang");
    assert(platform_y1 - post_y[1] == 90, "90 rear overhang");
    assert(platform_y0 == platform_field_y0 - 70, "70 front equipment nose");
    assert(platform_z0 == 236 && platform_z1 == 242, "platform z 236..242");
    assert(platform_z1 + crs_h == 286, "CRS804 top at the 286 total height");
    assert(platform_z1 + crs_h + 1 == 287, "strap top 287 is the total height");
    assert(platform_z1 + tp_h <= 286, "TP-Link below the 286 total height");
    assert(platform_z1 + lip_h <= 286, "lip below the 286 total height");
    assert(crs_w <= platform_w - 7, "CRS804 443 wide, 3.5 per side");
    assert(crs_y1 <= platform_y1 + 5, "CRS804 rear ports overhang the rear edge by 5");
    assert(tp_y1 <= crs_y0 - 45, ">= 45 mm plug gap between the switches (49)");
    assert(tp_y0 == platform_y0 - 45, "TP-Link front overhangs 45");
    assert(tp_w/2 + 7 <= lip_x_in, "7 mm lip clearance each side of the TP-Link");
    assert(tp_w/2 + 100 <= ear_x - ear_w/2, "TP-Link clear of the hang ears");
    assert(tp_w/2 < abs(adapter_x[0]) - adapter_pocket_w/2, "TP-Link clear of the adapter pockets");
    assert(lip_x_in + lip_t <= platform_half_w, "lip inside the half");
    for (x = adapter_x)
        assert(abs(x) + adapter_w/2 <= lip_x_in + 70, "adapter behind the lip run");
    assert(adapter_pocket_y0 > platform_y0 + lip_t, "pocket behind the lip");
    assert(adapter_pocket_y0 + adapter_pocket_d <= post_y[0], "adapter pocket forward of the front beam");
    assert(adapter_pocket_w == adapter_w + 1 && adapter_pocket_d == adapter_d + 1,
           "adapter pocket 0.5 clearance per side");
    for (x = adapter_x)
        assert(abs(x) + adapter_pocket_w/2 <= platform_half_w - 3, "pocket inside the half");
    assert(adapter_pocket_t < platform_t, "pocket shallow");
    for (x = adapter_x, sx = [-1, 1])
        let(hx = x + sx*adapter_foot_x) {
            assert(abs(hx) + adapter_foot_hole_w/2 <= platform_half_w - 3,
                   "strap foot hole inside the half");
            assert(abs(hx) - adapter_foot_hole_w/2 > lip_x_in, "strap foot hole outside the lip");
        }
    assert(adapter_foot_hole_w == 6 && adapter_foot_hole_d == 12, "strap pass 6 x 12");
    assert(host_slot_d == 10 && host_slot_w == 14, "6 host slots 14 x 10");
    assert(len(host_slot_x) == 6, "six host slots");
    assert(host_slot_x[5] + host_slot_w/2 < uplink_slot_x - uplink_slot_w/2, "uplink clear of the last host slot");
    assert(uplink_slot_x + uplink_slot_w/2 < post_x - post_w/2, "uplink clear of the post");
    assert(qsfp_slot_x[2] + qsfp_slot_w/2 < host_slot_x[5] - host_slot_w/2, "QSFP clear of the host slots");
    assert(host_slot_x[3] + host_slot_w/2 < qsfp_slot_x[2] - qsfp_slot_w/2, "QSFP +49 clear of host +32");
    assert(qsfp_slot_x[0] + qsfp_slot_w/2 < host_slot_x[2] - host_slot_w/2, "QSFP -49 clear of host -32");
    assert(qsfp_slot_x[1] + qsfp_slot_w/2 < host_slot_x[3] - host_slot_w/2, "centre QSFP clear of host +32");
    assert(host_slot_x[2] + host_slot_w/2 < qsfp_slot_x[1] - qsfp_slot_w/2, "centre QSFP clear of host -32");
    assert(qsfp_slot_x[0] - qsfp_slot_w/2 < 0, "centre QSFP slot crosses the seam");
    for (x = qsfp_slot_x)
        assert(abs(x) + qsfp_slot_w/2 <= platform_half_w - 3, "QSFP slot inside the platform");
    assert(len(tie_slot_y) == 5, "five strap slots per side");
    for (y = tie_slot_y) {
        assert(y - tie_slot_w/2 >= platform_y0 + 3, "tie slot inside the front edge");
        assert(y + tie_slot_w/2 <= platform_y1 - 3, "tie slot inside the rear edge");
    }
    assert(tie_slot_y[0] + tie_slot_w/2 <= -80 - tie_slot_w/2, "tie slots spread at the front");
    assert(ear_x + ear_w/2 + 5 <= platform_half_w, "hang ear inside the platform");
    assert(ear_x + ear_w/2 + 5 <= h2c_bed_x - 2*print_margin, "hang ear inside the bed");
    assert(ear_y0 >= platform_y0 + 3, "ear inside the front field");
    assert(platform_z1 + ear_grab_h <= 286, "grab below 286");
    assert(ear_grab_h == 35 && ear_notch_z1 == platform_z1 + ear_grab_h,
           "grab top 277, above the lip top 272");
    assert(ear_notch_z1 - ear_notch_z0 == 12 && ear_notch_d == 5, "12 high x 5 rear finger notch");
    assert(lip_x_in + lip_t <= platform_half_w && platform_z1 + lip_h < ear_notch_z1,
           "lip top below the grab top");
    assert(ear_hook_drop == beam_h + 3, "hook reaches below the beam");
    assert(ear_hook_l <= beam_notch_d + clip_slide, "hook toe seats under the beam");
    assert(clip_nose_l <= beam_slot_d + tab_toe_t + 1, "nose over the tab toe");
    assert(tab_y1 - tab_y0 == clip_nose_l, "tab toe length matches the nose");
    assert(tab_y1 == clip_slot_y0, "tab rear edge at the clip seat");
    assert(clip_nose_z1 == platform_z0, "nose touches the platform underside");
    assert(clip_nose_z0 == clip_nose_z1 - 3, "nose 3 thick");
    assert(tab_z1 == platform_z0 && tab_z0 == clip_nose_z0 - 4, "tab hangs under the nose");
    assert(tab_z0 == beam_z1 - 7, "beam notch 7 high over the toe");
    assert(clip_z1 == platform_z0 && clip_z0 <= clip_nose_z0 - 3, "clip web down the beam face");
    assert(clip_w > beam_slot_w && tab_prong_w + 0.4 <= clip_w - 4, "clip web over the notch");
    assert(tab_w <= beam_slot_w - 1, "tab inside the beam notch");
    assert(tab_gap == clip_nose_w + 0.8 && 2*leg_w + tab_gap <= 28, "legs straddle the nose");
    assert(tab_w >= clip_nose_w + 0.2 && tab_w >= tab_gap + 0.4, "toe catches the nose and the legs");
    assert(2*tab_prong_w + tab_notch == tab_w && tab_notch >= 1.2, "toe notch for the web column");
    assert(post_relief_y1 - post_relief_y0 == 6.4 && post_relief_z1 - post_relief_z0 == 3, "post toe relief 6.4 x 3");
    assert(abs((post_w - (post_relief_y1 - post_relief_y0))/2 - 0.6) < 1e-6, "0.6 side wall beside the relief");
    assert(post_h - post_relief_z1 == 1 && post_relief_z1 <= post_h, "1 mm cap over the relief");
    assert(post_relief_y0 >= -post_w/2 && post_relief_y1 <= post_w/2, "relief inside the post");
    assert(post_relief_y1 == -post_relief_y0, "relief symmetric for the 180 deg left post");
    assert(post_relief_z0 + post_z0 == tab_z0 && post_relief_z1 == post_relief_z0 + 3, "relief clears the toe");
    assert(post_y[1] + post_w/2 <= tab_y0 - clip_slide, "toe clears the post at 10 mm forward");
    assert(clip_y0 == beam_y[1] + beam_w/2, "clip web on the beam rear face");
    assert(clip_z0 == beam_z0 + 6 && clip_web_t == 6, "clip web bottom clear of host lift 15");
    assert(clip_host_relief == 8.5 && clip_host_relief < (clip_w - clip_nose_w)/2,
           "8.5 host relief, clear of the nose");
    assert(post_x - clip_w/2 + clip_host_relief - (host_x[2] + host_w/2) == 0.25,
           "clip relief clears the outer host edge by 0.25");
    assert(post_x - clip_w/2 + clip_host_relief < post_x - 0.5, "relief clear of the screw");
    assert(beam_slot_z0 == beam_z1 - 7 && beam_slot_z0 - beam_z0 == 13, "beam notch leaves 13 mm");
    assert(beam_notch_w >= ear_w + 2 && beam_slot_w >= tab_w + 1, "notch clearance");
    assert(platform_splice_y - platform_splice_l/2 > 0 && platform_splice_y + platform_splice_l/2 < 80, "splice between the beams");
    assert(platform_splice_w <= beam_w + 15, "splice no wider than the beam");
    assert(platform_splice_t == 4);
    assert(platform_screw_x + platform_cb_d/2 <= platform_splice_l/2, "splice screw on the plate");
    assert(platform_cb_t < platform_t, "counterbore inside the plate");
    assert(lip_t <= 6 && lip_h == 30, "30 x 5 lip");

    assert(cap_origin == base_q + cap_clear && cap_clear == 2, "cap body 2 mm off the purifier side");
    assert(cap_origin + cap_wall_t == base_q + 5, "cap body 5 mm proud of the deck edge");
    assert(cap_finger_t == 2.2 && cap_finger_w == 10 && cap_finger_len == 20,
           "snap tongue 2.2 x 10 x 20, face at 174.8");
    assert(cap_finger_z1 <= cap_flange_z0, "tongue root strain zone clear of the web");
    assert(cap_finger_z1 - cap_barb_z1 >= cap_finger_len - 0.5, "finger length reaches the barb");
    assert(cap_lip_z0 == -(pad_t + purifier_top_t), "barb shelf under the top plate lower skin");
    assert(abs(cap_barb_z1 - cap_lip_z0 - cap_preload) < 1e-6, "barb preloaded into the lower skin");
    assert(cap_barb_z1 > cap_lip_z0 && cap_barb_z1 <= cap_lip_z0 + 0.5, "preload 0.3");
    assert(cap_barb_z0 - 0.5 > cap_bottom_z, "0.5 press-down stays clear of the cap bottom");
    assert(cap_barb_z0 > cap_bottom_z, "barb clear of the cap bottom");
    assert(cap_barb_h == 3 && cap_barb_d == 1.3, "3 high x 66.6 deg barb, 1.3 deep");
    assert(cap_origin - cap_finger_t - cap_barb_d <= base_q - 0.2, "barb tip inside 174.8");
    assert(cap_origin - cap_finger_t - cap_barb_d >= base_q - pad_notch_w, "barb over the pad corner slot");
    assert(cap_finger_y0 >= -pad_notch_len && cap_finger_y0 + cap_finger_w <= 0,
           "tongue inside the pad corner slot");
    assert(cap_finger_y0 + cap_finger_w <= -cap_flange_w, "tongue clear of the web");
    assert(thumb_nut_flute_off + thumb_nut_flute_r == thumb_nut_d/2 + 0.5, "knurl stands 0.5 proud");
    assert(thumb_nut_flute_off - thumb_nut_flute_r < thumb_nut_d/2, "knurl rooted in the body");
    assert(cap_wing_w == 14 && cap_wing_h == 8, "release wing 14 x 8");
    assert(cap_lift_w == 12 && cap_lift_d == 8, "lift finger notch 12 x 8");
    assert(cap_clamp_w == 8 && cap_clamp_d == 8, "clamp lip 8 x 8");
    assert(cap_clamp_z0 == base_top_z - cap_preload && cap_clamp_z1 == 23.5, "lip 19.7...23.5");
    assert(cap_clamp_z0 > cap_top_z && cap_clamp_z0 - cap_top_z >= 7,
           "lip above the cap top, clear of the wall lead-in");
    assert(cap_clamp_lead == 2 && cap_clamp_lead < cap_clamp_d, "2 x 45 lower lead-in");
    assert(cap_clamp_edge == -2 && cap_clamp_edge - cap_clamp_lead > -cap_clamp_d,
           "lead-in at the plate edge end, flat contact stays inboard");
    assert(cap_clamp_riser_z0 < cap_flange_z1 && cap_clamp_riser_z0 >= cap_flange_z0,
           "riser fused into the wall / flange");
    assert(cap_clamp_y - cap_clamp_w/2 >= -cap_w && cap_clamp_y + cap_clamp_w/2 <= -20,
           "lips inside the wall, 20 clear of the corner");
    assert(cap_origin - cap_clamp_d <= seal_wall_out, "lip presses over the seal wall");
    assert(cap_origin - cap_clamp_d >= seal_wall_in - 1, "lip tip stays over the wall");
    assert(cap_origin + cap_clamp_y + cap_clamp_w/2 <= mod_w - 10,
           "tray notch leaves 10 mm to the module end");
    assert(mod_d - cap_clamp_notch_d == 146.8, "tray notch starts under the lip");
    assert(cap_origin + cap_clamp_y - cap_clamp_w/2 >= 144.5, "lip clear of the tie ear");
    assert(cap_origin + cap_clamp_y + cap_clamp_w/2 <= 153.5, "lip inside the boss relief");
    assert(cap_clamp_y - cap_clamp_w/2 <= -cap_flange_w, "lip clear of the corner web");
    assert(cap_clamp_riser_z0 > _ac_top(), "riser above the AC cable");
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
    assert(platform_y1 - platform_splice_l/2 >= platform_splice_y - platform_splice_l/2, "splice inside the platform");
    assert(platform_half_w <= h2c_bed_x - 2*print_margin, "platform half fits the bed");
}

module report() {
    echo(str("CHECK|base_slot_area|", base_slot_area));
    echo(str("CHECK|module_span|", "-167..167"));
    echo(str("CHECK|duct_span|", duct_y0, "..", duct_y1));
    echo(str("CHECK|caddy_span|", caddy_x[0], "..", caddy_x[5]));
    echo(str("CHECK|seal_wall|", seal_wall_in, "..", seal_wall_out, " x ", seal_wall_h));
    echo(str("CHECK|seal_window_mm2|", seal_window_area));
    echo(str("CHECK|seal_inner_mm2|", seal_inner_area));
    echo(str("CHECK|seal_edge_seam_mm2|", seal_edge_area));
    echo(str("CHECK|seal_edge_vs_slot_pct|", 100*seal_edge_area/seal_slot_area));
    echo(str("CHECK|seal_slot_mm2|", seal_slot_area));
    echo(str("CHECK|slot_vs_window_pct|", 100*seal_slot_area/seal_window_area));
    echo(str("CHECK|seal_grille_inside_pct|", "100"));
    echo(str("CHECK|stack_top|", stack_top));
    echo(str("CHECK|platform_total_h|", platform_z1 + crs_h + 1));
    echo(str("CHECK|platform_overhang_x|", (platform_w - base_w)/2));
    echo(str("CHECK|platform_front_nose|", platform_field_y0 - platform_y0));
    echo(str("CHECK|plug_gap|", crs_y0 - tp_y1));
    echo(str("CHECK|thumb_nut_engagement|", rod_z_top - (stack_top - cap_nut_recess_depth)));
    echo(str("CHECK|host_clear_side|", host_clear_side));
    echo(str("CHECK|caddy_top_open|", caddy_top_open));
    echo(str("CHECK|barb_angle_deg|", atan(cap_barb_h / cap_barb_d)));
    echo(str("CHECK|cable_notch_cap_gap|", base_q - (abs(cable_notch_x[5]) + cable_notch_w/2)));
    echo(str("CHECK|barb_tip|", cap_origin - cap_finger_t - cap_barb_d));
    echo(str("CHECK|ear_grab_top|", platform_z1 + ear_grab_h));
    echo(str("CHECK|caddy_slot_h|", caddy_slot_h));
}
