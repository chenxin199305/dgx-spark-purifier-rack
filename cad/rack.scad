// ============================================================================
//  DGX Spark x6 single-row rack -- OpenSCAD 2025.12
//  Print parts: base_quad_print(k), module, duct, duct_cap, cap, caddy_l/r,
//  corner_cap_print, base_foot, splice_key, post, beam_l/r, platform_l/r,
//  platform_splice, clip, thumb_nut, check.
// ============================================================================
include <params.scad>

part   = "assembly";
detail = "none";
kpart  = 0;

$fa = 5;
$fs = 0.6;

c_body  = [0.20, 0.30, 0.38];
c_steel = [0.58, 0.60, 0.63];
c_dark  = [0.33, 0.34, 0.36];
c_pad   = [0.74, 0.62, 0.46];
c_ref   = [0.78, 0.78, 0.76, 0.35];
c_spark = [0.05, 0.62, 0.72, 0.50];
c_psu   = [0.95, 0.72, 0.10, 0.55];
c_stage = [0.93, 0.93, 0.91];
c_purifier = [0.88, 0.88, 0.86];
c_purifier_dark = [0.10, 0.10, 0.10];
c_screen = [0.10, 0.85, 0.45];
c_grille = [0.18, 0.18, 0.18];
c_air_in = [0.10, 0.42, 0.95, 0.72];
c_air_out = [0.92, 0.14, 0.08, 0.72];
c_key   = [0.78, 0.62, 0.35];
c_caddy_top = [1.00, 0.66, 0.10];
c_cap_top   = [1.00, 0.38, 0.16];
c_cable = [0.10, 0.40, 1.00, 0.92];
c_tie   = [0.10, 0.65, 0.25, 0.95];
c_cross = [1.00, 0.10, 0.10, 0.98];
c_wire_dc  = [0.20, 0.20, 0.20];
c_wire_net = [0.169, 0.435, 0.702];
c_wire_ac  = [0.067, 0.067, 0.067];

eps = 0.02;

module rrect_2d(w, d, r) {
    offset(r = r) square([w - 2*r, d - 2*r], center = true);
}

module vent_x(y, x0, x1, z0, z1, d) {
    hull() {
        translate([x0, y, z0 + d/2]) rotate([0, 90, 0])
            cylinder(d = d, h = x1 - x0, $fn = 20);
        translate([x0, y, z1 - d/2]) rotate([0, 90, 0])
            cylinder(d = d, h = x1 - x0, $fn = 20);
    }
}

module vent_y(x, y0, y1, z0, z1, d) {
    hull() {
        translate([x, y0, z0 + d/2]) rotate([-90, 0, 0])
            cylinder(d = d, h = y1 - y0, $fn = 20);
        translate([x, y0, z1 - d/2]) rotate([-90, 0, 0])
            cylinder(d = d, h = y1 - y0, $fn = 20);
    }
}

// ==================================================================== BASE ==
module base_foot() {
    cylinder(d1 = base_foot_d - 4, d2 = base_foot_d, h = 1.5, $fn = 48);
    translate([0, 0, 1.5]) cylinder(d = base_foot_d, h = base_foot_h - 1.5 + 0.1, $fn = 48);
}

module base_2d() {
    rrect_2d(base_w, base_d, base_outer_r);
}

module seal_lap_zone_2d() {
    // full-width 20 mm zone over each of the four print seams (x0 / y0)
    for (k = [0:3]) rotate([0, 0, 90*k])
        translate([-seal_lap, -seal_wall_out - 1])
            square([2*seal_lap, seal_wall_w + 2]);
}

module seal_lap_step_2d() {
    // 10 mm half-width lap step at each seam: the +length half of the seam
    // keeps the inner half of the wall, the -length half keeps the outer half,
    // so the mating quadrant's step closes the seam.
    for (k = [0:3]) rotate([0, 0, 90*k]) {
        translate([0, -seal_wall_out - 1])
            square([seal_lap, seal_wall_w/2 + 1]);
        translate([-seal_lap, -seal_wall_in])
            square([seal_lap, seal_wall_w/2]);
    }
}

module seal_cable_clear_2d() {
    // the wall breaks at the 12 edge passes: 16 around each DC lane at both
    // edges, 10 more where the AC leaves at the front
    for (x = seal_lane_x)
        translate([x - seal_gap_dc_w/2, seal_wall_in - 1])
            square([seal_gap_dc_w, seal_wall_w + 2]);
    for (x = cable_notch_x)
        translate([x - (seal_gap_dc_w + seal_gap_ac_w)/2, -seal_wall_out - 1])
            square([seal_gap_dc_w + seal_gap_ac_w, seal_wall_w + 2]);
}

module seal_wall_2d() {
    difference() {
        square([2*seal_wall_out, 2*seal_wall_out], center = true);
        square([2*seal_wall_in, 2*seal_wall_in], center = true);
        seal_lap_step_2d();
    }
}

module seal_groove_2d() {
    difference() {
        difference() {
            square([2*seal_groove_out, 2*seal_groove_out], center = true);
            square([2*seal_groove_in, 2*seal_groove_in], center = true);
        }
        seal_lap_zone_2d();
        seal_cable_clear_2d();
    }
}

// Continuous perimeter seal wall under the plate rim, foam groove at the bottom.
module seal_wall() {
    difference() {
        linear_extrude(seal_wall_h) seal_wall_2d();
        translate([0, 0, -0.01]) linear_extrude(seal_depth + 0.01) seal_groove_2d();
        translate([0, 0, -0.5]) linear_extrude(seal_wall_h + 1) seal_cable_clear_2d();
    }
}

// 5 x 5 foam in 16 pieces: joints at the seam laps, gaps at the cable passes.
module seal_foam_2d() {
    difference() {
        difference() {
            difference() {
                square([2*(seal_groove_out - 0.2), 2*(seal_groove_out - 0.2)], center = true);
                square([2*(seal_groove_in + 0.2), 2*(seal_groove_in + 0.2)], center = true);
            }
            seal_lap_zone_2d();
            // 0.4 joint gap at every seam instead of the full lap clear
            for (k = [0:3]) rotate([0, 0, 90*k])
                translate([-0.2, -seal_wall_out - 1])
                    square([0.4, seal_wall_w + 2]);
        }
        seal_cable_clear_2d();
    }
}

// Edge cable pass-through: 16 x 12 through the plate, open at y = +/-175,
// with a 3 x 45 entry flare on the top rim.
module cable_notch_cut(x, sy) {
    translate([x, sy*cable_notch_y, 0]) {
        let(w = sy > 0 ? cable_notch_w : cable_notch_front_w) {
            translate([-w/2, sy > 0 ? -cable_notch_d : 0, base_plate_z0])
                cube([w, cable_notch_d, base_plate_t + 2]);
            hull() {
                translate([-w/2, sy > 0 ? -cable_notch_d : 0,
                           base_plate_z0 + base_plate_t - cable_notch_chamfer])
                    cube([w, cable_notch_d, 0.02]);
                translate([-w/2 - cable_notch_chamfer,
                           sy > 0 ? -(cable_notch_d + cable_notch_chamfer)
                                  : -cable_notch_chamfer,
                           base_plate_z0 + base_plate_t + 0.01])
                    cube([w + 2*cable_notch_chamfer,
                          cable_notch_d + 2*cable_notch_chamfer, 0.02]);
            }
        }
    }
}

module base_part() {
    difference() {
        union() {
            translate([0, 0, base_plate_z0]) linear_extrude(base_plate_t) base_2d();
            // continuous seal wall under the plate rim, foam groove underneath
            seal_wall();
            for (p = feet_xy) translate([p[0], p[1], 0]) base_foot();
        }
        // duct feed slot under the whole duct band
        translate([-duct_slot_w/2, duct_slot_y - duct_slot_d/2, base_plate_z0 - 1])
            cube([duct_slot_w, duct_slot_d, base_plate_t + 2]);
        // cable edge pass-throughs (6 rear, 6 front) + tie slots beside each lane
        for (x = cable_notch_x, sy = [-1, 1]) cable_notch_cut(x, sy);
        for (p = cable_tie_xy)
            translate([p[0] - cable_tie_w/2, p[1] - cable_tie_d/2, base_plate_z0 - 1])
                cube([cable_tie_w, cable_tie_d, base_plate_t + 2]);
        // AC pass through the plate, reaching past the caddy floor cut to the
        // P-clamp pass under the lane
        for (x = caddy_x)
            translate([x - caddy_floor_cut_w/2, caddy_y0, base_plate_z0 - 0.1])
                cube([caddy_floor_cut_w, base_ac_cut_d, base_plate_t + 0.2]);
        // rods + nut counterbores
        for (p = rod_xy_all) {
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = rod_hole_d, h = base_plate_t + 2, $fn = 24);
            translate([p[0], p[1], base_plate_z0 - 0.01])
                cylinder(d = base_nut_cb_d, h = base_nut_cb_depth + 0.01, $fn = 24);
        }
        // platform post screws: M4 x 20 from below, counterbored flush
        for (p = post_xy) {
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = post_screw_d, h = base_plate_t + 2, $fn = 16);
            translate([p[0], p[1], base_plate_z0 - 0.01])
                cylinder(d = post_screw_cb_d, h = post_screw_cb_h + 0.01, $fn = 20);
        }
        // caddy pilots (inner wall only) and outer-wall down-hook slots
        for (p = caddy_pilot_all)
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = caddy_pilot_d, h = caddy_pilot_depth + 0.01, $fn = 16);
        for (p = base_tab_slot_xy)
            translate([p[0], p[1] - base_tab_slot_w/2, base_plate_z0 - 1])
                cube([base_tab_slot_d, base_tab_slot_w, base_plate_t + 2]);
        // splice-key rebates + pilots
        for (k = [0:3]) rotate([0, 0, 90*k])
            for (c = [85, 145]) {
                translate([-20, 50, base_plate_z0 + base_plate_t - 4.2])
                    cube([40, 125, 4.3]);
                translate([50, -20, base_plate_z0 + base_plate_t - 4.2])
                    cube([125, 40, 4.3]);
                for (yy = [-18, 18], sx = [-1, 1]) {
                    translate([8*sx, c + yy, base_plate_z0 + base_plate_t - 4.2 - 4.6])
                        cylinder(d = 3.2, h = 4.7, $fn = 12);
                    translate([c + yy, 8*sx, base_plate_z0 + base_plate_t - 4.2 - 4.6])
                        cylinder(d = 3.2, h = 4.7, $fn = 12);
                }
            }
    }
}

module base_quad_print(k = 0) {
    intersection() {
        rotate([0, 0, -90*k])
            translate([0, 0, base_top_z]) rotate([180, 0, 0]) base_part();
        translate([0, 0, -1]) linear_extrude(base_top_z + 2)
            square([base_q + 2, base_q + 2]);
    }
}

// ================================================================ CORNER CAP =
// Press-on cap for one purifier corner.  The L body hangs 2 mm off the
// purifier side; each wall carries one 2.2 x 10 x 20 tongue in that gap and its
// 3 high x 66.6 deg barb (1.3 deep) snaps under the top plate lower skin (-18).
// wing on the outside pulls the tongue out for release.
// Local origin = body inner face, corner at (0, 0).
module cap_tongue(y0) {
    translate([-cap_finger_t, y0, cap_barb_z1])
        cube([cap_finger_t, cap_finger_w, cap_finger_z1 - cap_barb_z1]);
    // barb: 1.3 shelf at the top, 3 high x 66.6 deg lead-in on the underside
    // (the 2.2 tongue face at 174.8 leaves 1.5 mm of bite on a 350 plate, 1.0 on 349)
    hull() {
        translate([-cap_finger_t - cap_barb_d, y0, cap_barb_z1])
            cube([cap_barb_d, cap_finger_w, 0.02]);
        translate([-cap_finger_t, y0, cap_barb_z0])
            cube([0.02, cap_finger_w, 0.02]);
    }
    // bridge through the wall window to the outside wing
    translate([-cap_finger_t, y0, cap_finger_z1])
        cube([cap_finger_t + cap_wall_t + cap_wing_gap, cap_finger_w, 2.8]);
    // 1.5 R root fillet on the window side
    difference() {
        translate([0, y0, cap_finger_z1 - 1.5])
            cube([cap_finger_r, cap_finger_w, 1.5]);
        translate([cap_finger_r, y0 - 0.1, cap_finger_z1 - 1.5])
            rotate([-90, 0, 0]) cylinder(r = cap_finger_r, h = cap_finger_w + 0.2, $fn = 24);
    }
    // 14 x 8 release wing, free of the wall so it acts as a lever
    hull() {
        translate([cap_wall_t + cap_wing_gap + cap_wing_t/2, y0 - 3,
                   cap_finger_z1 + cap_wing_t/2])
            rotate([-90, 0, 0]) cylinder(r = cap_wing_t/2, h = cap_wing_w, $fn = 24);
        translate([cap_wall_t + cap_wing_gap + cap_wing_t/2, y0 - 3,
                   cap_finger_z1 + cap_wing_h - cap_wing_t/2])
            rotate([-90, 0, 0]) cylinder(r = cap_wing_t/2, h = cap_wing_w, $fn = 24);
    }
}

module cap_wall_cuts() {
    // flex window behind the tongue: 0.5 side play, 2.5 deep so a 0.5 wall
    // skin stays and the bridge welds to connected wall.  Kept 0.5 clear of
    // the cable cut at the body end, which would otherwise split the tongue
    // off the body.
    translate([-0.1, cap_finger_y0 - 0.5, cap_barb_z0 - 0.3])
        cube([2.6, cap_finger_w + 1,
              cap_finger_z1 + 2 - (cap_barb_z0 - 0.3)]);
    // 5 x 45 lead-in funnel over the web and wall top, opening to 180
    translate([0, cap_wall_t, 0]) rotate([90, 0, 0])
        linear_extrude(cap_w + cap_wall_t)
            polygon([[-cap_flange_t, cap_flange_z1 - cap_lead],
                     [-cap_flange_t, cap_flange_z1],
                     [cap_wall_t, cap_flange_z1]]);
}

module cap_web() {
    translate([-cap_flange_t, -cap_flange_w, cap_flange_z0])
        cube([cap_flange_t, cap_flange_w, cap_flange_z1 - cap_flange_z0]);
}

module cap_wall_add() {
    cap_tongue(cap_finger_y0);
}

module cap_clamp_add(y = cap_clamp_y) {
    // riser fused into the wall inner face (added after the wall lead-in cut)
    translate([0, y - cap_clamp_w/2, cap_clamp_riser_z0])
        cube([cap_wall_t, cap_clamp_w, cap_clamp_z1 - cap_clamp_riser_z0]);
    // lip riding the plate top with 0.3 preload, 2 x 45 lead-in underneath
    difference() {
        translate([-cap_clamp_d, y - cap_clamp_w/2, cap_clamp_z0])
            cube([cap_clamp_d, cap_clamp_w, cap_clamp_z1 - cap_clamp_z0]);
        translate([0, y + cap_clamp_w/2 + 0.1, 0])
            rotate([90, 0, 0]) linear_extrude(cap_clamp_w + 0.2)
                polygon([[cap_clamp_edge, cap_clamp_z0 - 0.1],
                         [cap_clamp_edge - cap_clamp_lead, cap_clamp_z0 - 0.1],
                         [cap_clamp_edge, cap_clamp_z0 + cap_clamp_lead]]);
    }
}

module cap_lip_pair() {
    cap_clamp_add();
    rotate([0, 0, 90]) mirror([0, 1, 0]) cap_clamp_add();
}

module corner_cap() {
    difference() {
        union() {
            difference() {
                union() {
                    translate([0, -cap_w, cap_bottom_z])
                        cube([cap_wall_t, cap_w, cap_top_z - cap_bottom_z]);
                    translate([-cap_w, 0, cap_bottom_z])
                        cube([cap_w, cap_wall_t, cap_top_z - cap_bottom_z]);
                    translate([0, 0, cap_bottom_z])
                        cube([cap_wall_t, cap_wall_t, cap_top_z - cap_bottom_z]);
                    cap_web();
                    rotate([0, 0, 90]) mirror([0, 1, 0]) cap_web();
                }
                cap_wall_cuts();
                rotate([0, 0, 90]) mirror([0, 1, 0]) cap_wall_cuts();
                translate([-cap_flange_w - 1, -cap_flange_w - 1, cap_flange_z1 - 1.5])
                    cube([cap_flange_w + 2, cap_flange_w + 2, 2]);
                translate([-cap_flange_w - 1, -cap_flange_w - 1, cap_flange_z0 - 0.5])
                    cube([cap_flange_w + 2, cap_flange_w + 2, 1.5]);
            }
            cap_wall_add();
            rotate([0, 0, 90]) mirror([0, 1, 0]) cap_wall_add();
        }
        // cable clearance under the base edge ports, aligned with the 16 x 12
        // ports.  Cut after the tongues so the bridge and upper finger are
        // trimmed; the barb (below z -3) stays full width.  The cut spans
        // 34...50 from the corner and the tongue 51...61, so 1 mm of wall
        // bridge stays at the top (cut stops at z 11).  Both edges are cut so
        // the caps stay interchangeable when turned 180 deg.
        translate([-cap_cable_cut_x0 - cap_cable_cut_w, -9, -3])
            cube([cap_cable_cut_w, 12, cap_flange_z1 - 1 + 3]);
        translate([-9, -cap_cable_cut_x0 - cap_cable_cut_w, -3])
            cube([12, cap_cable_cut_w, cap_flange_z1 - 1 + 3]);
    }
    // clamp lips after the cuts: the riser bridges the wall lead-in locally
    cap_clamp_add();
    rotate([0, 0, 90]) mirror([0, 1, 0]) cap_clamp_add();
}

module corner_cap_print_part() {
    translate([0, 0, cap_clamp_z1]) rotate([180, 0, 0]) corner_cap();
    // 13.5 mm pedestals under both release wings, print pose only (the wings
    // start 13.5 mm above the bed in this pose)
    translate([cap_wall_t + cap_wing_gap, 54, 0])
        cube([cap_wing_t, 6, 13.8]);
    translate([-61, -cap_wall_t - cap_wing_gap - cap_wing_t, 0])
        cube([6, cap_wing_t, 13.8]);
    // corner-block pedestal: the corner web is 11.5 above the bed in this pose
    translate([0, -3, 0]) cube([3, 3, 11.6]);
}

module place_cap(corner) {
    if (corner == 0) translate([ cap_origin,  cap_origin, 0]) corner_cap();
    else if (corner == 1) translate([ cap_origin, -cap_origin, 0]) rotate([0,0,-90]) corner_cap();
    else if (corner == 2) translate([-cap_origin, -cap_origin, 0]) rotate([0,0,180]) corner_cap();
    else                   translate([-cap_origin,  cap_origin, 0]) rotate([0,0,90]) corner_cap();
}

module place_cap_lip(corner) {
    if (corner == 0) translate([ cap_origin,  cap_origin, 0]) cap_lip_pair();
    else if (corner == 1) translate([ cap_origin, -cap_origin, 0]) rotate([0,0,-90]) cap_lip_pair();
    else if (corner == 2) translate([-cap_origin, -cap_origin, 0]) rotate([0,0,180]) cap_lip_pair();
    else                   translate([-cap_origin,  cap_origin, 0]) rotate([0,0,90]) cap_lip_pair();
}

module cap_lips() {
    for (corner = [0:3]) place_cap_lip(corner);
}

// Printed knurled thumb nut, Ø18 x 8, M4 self-taps into the pilot.
module thumb_nut() {
    color(c_cap_top) difference() {
        union() {
            cylinder(d = thumb_nut_d, h = thumb_nut_h, $fn = 48);
            for (a = [0 : thumb_nut_flute_n - 1])
                rotate([0, 0, 360*a/thumb_nut_flute_n])
                    translate([thumb_nut_d/2 - 0.1, 0, 0])
                        cylinder(d = 1.2, h = thumb_nut_h, $fn = 12);
        }
        translate([0, 0, -1]) cylinder(d = thumb_nut_pilot_d, h = thumb_nut_h + 2, $fn = 16);
        translate([0, 0, thumb_nut_h - 0.8])
            cylinder(d1 = thumb_nut_d - 3, d2 = thumb_nut_d + 1, h = 1.0, $fn = 48);
        translate([0, 0, -0.01])
            cylinder(d1 = thumb_nut_d + 1, d2 = thumb_nut_d - 3, h = 0.8, $fn = 48);
    }
}

// Platform hardware: post screws from below, splice screws from above, clip
// screws from behind, cleat screws from below.
module platform_screws() {
    color(c_steel) {
        for (p = post_xy)
            translate([p[0], p[1], base_plate_z0]) cylinder(d = 4, h = 20, $fn = 12);
        for (sx = [-1, 1])
            translate([sx*platform_screw_x, platform_screw_y, platform_z1 - 2])
                cylinder(d = 4, h = platform_t + platform_splice_t + 2, $fn = 12);
        for (sx = [-1, 1])
            translate([sx*post_x, clip_y0 + clip_t, clip_screw_z])
                rotate([90, 0, 0]) cylinder(d = 4, h = 3 + 8, $fn = 12);
        for (y = beam_y, sy = [-1, 1])
            translate([0, y + sy*beam_cleat_screw_dy, beam_z0 - beam_cleat_t - 2])
                cylinder(d = 3, h = beam_cleat_t + 2, $fn = 12);
    }
}

// ================================================================== MODULE ==
// local x 0..167 (outer end at 167), y 0..150, open front and rear.  The y
// params (boss, rod) are world; module_at adds mod_y0 22, so subtract it here.
module module_cell() {
    difference() {
        union() {
            translate([0, 0, 0]) cube([mod_wall, mod_d, mod_h]);
            translate([mod_w - mod_wall, 0, 0]) cube([mod_wall, mod_d, mod_h]);
            // 2 mm dividers between the three host slots
            for (x = [55, 110]) translate([x, 0, 0]) cube([mod_divider, mod_d, mod_h]);
            translate([0, 0, 0]) cube([mod_w, mod_d, tray_t]);
            // outer rod boss, 8 wide outside the module
            translate([mod_w, boss_y0 - mod_y0, 0])
                cube([boss_w, boss_y1 - boss_y0, mod_h]);
            // LAN tie ears are added after the slot cut (see below)
        }
        for (x = slot_x)
            translate([x, 0, tray_t - 0.1])
                cube([slot_w, mod_d, mod_h - tray_t + 0.1]);
        // clamp lip relief at the rear outer corner, under the host rear edge
        translate([cap_origin + cap_clamp_y - cap_clamp_w/2,
                   mod_d - cap_clamp_notch_d, -0.1])
            cube([cap_clamp_w, cap_clamp_notch_d + 0.1, 3.9]);
        // clamp-lip relief in the boss underside; it is already under the rod
        // (both wall roles)
        translate([mod_w - 1, boss_y0 - mod_y0, -0.1])
            cube([boss_w + 2, cap_clamp_w + 0.4, 3.8]);
        // rod holes: outer boss and the shared centre rod
        translate([mod_w + boss_w/2, rod_y - mod_y0, -0.1])
            cylinder(d = rod_hole_d, h = mod_h + 0.2, $fn = 16);
        translate([0, rod_y - mod_y0, -0.1])
            cylinder(d = rod_hole_d, h = mod_h + 0.2, $fn = 16);
        for (x = cable_notch_x) if (x > 0) translate([x + 5 - 2.5, mod_d - 0.2, 72]) cube([5, 3.3, 8]);
        translate([mod_w/2, mod_d + 0.6, 100]) rotate([90, 0, 0])
            linear_extrude(0.6)
                text("DGX x3", size = 5, halign = "center", valign = "center");
    }
    // LAN tie ears, 8 wide, added after the slot cut: the front face sits 0.04
    // into the host rear (measured grip; 0.04 replaces the old 0.14 claim), 3.1
    // deep to y 175, tie hole at z 92...100
    difference() {
        for (x = cable_notch_x) if (x > 0)
            translate([x + 5 - 4, mod_d - 0.04, 0]) cube([8, 3.1, 130]);
        // 5 x 8 tie hole at z 92...100 (the LAN cable passes through it)
        for (x = cable_notch_x) if (x > 0)
            translate([x + 5 - 2.5, mod_d - 0.2, 72]) cube([5, 3.3, 8]);
    }
}

module module_at(side = 1) {
    if (side > 0) translate([0, mod_y0, base_top_z]) module_cell();
    else translate([0, mod_y0, base_top_z]) scale([-1, 1, 1]) module_cell();
}

// ==================================================================== DUCT ==
// local x 0..167, y -18..22; front and rear walls, open bottom and top.
module duct() {
    difference() {
        union() {
            difference() {
                translate([0, duct_y0, base_top_z]) cube([mod_w, duct_d, duct_h]);
                translate([duct_side_t, duct_y0 + duct_wall_t, base_top_z - 1])
                    cube([mod_w - 2*duct_side_t, duct_d - 2*duct_wall_t, duct_h + 2]);
            }
            // stiffening rib on the joint end
            translate([0, duct_y0, base_top_z]) cube([3, duct_d, duct_h]);
            // distribution plate, 0.5 into the side walls
            for (x = win_x)
                translate([x - win_w/2, duct_y1 - plate_in - plate_t, base_top_z])
                    cube([win_w, plate_t, duct_h]);
            for (x = win_x)
                translate([x - win_w/2 - 3, duct_y1 - plate_in - plate_t, base_top_z])
                    cube([win_w + 6, plate_t, duct_h]);
        }
        // windows through the rear wall
        for (x = win_x)
            translate([x - win_w/2, duct_y1 - duct_wall_t - 1, duct_win_z0])
                cube([win_w, duct_wall_t + 2, duct_win_z1 - duct_win_z0]);
        // perforations through the plate
        for (xc = win_x, ix = [0 : plate_hole_nx-1], iz = [0 : plate_hole_nz-1])
            translate([xc + 0.3 + (ix - (plate_hole_nx-1)/2)*plate_hole_pitch,
                       duct_y1 - plate_in - plate_t - 1,
                       duct_win_z0 + plate_hole_z0 + iz*plate_hole_zpitch])
                rotate([-90, 0, 0]) cylinder(d = plate_hole_d,
                                            h = plate_in + plate_t + 2, $fn = 16);
    }
}

module duct_at(side = 1) {
    if (side > 0) duct();
    else translate([0, 0, 0]) scale([-1, 1, 1]) duct();
}

// cap plate + 2 underside webs in the duct cavity + 2 vertical gussets per end
module duct_cap() {
    difference() {
        union() {
            translate([0, duct_cap_y0, cap_z0]) cube([duct_cap_w, duct_cap_d, duct_cap_t]);
            // underside webs, clear of the joint rib and the distribution plate
            for (y = [duct_y0 + duct_wall_t + 2, 8])
                translate([3, y, cap_z0 - rib_z])
                    cube([duct_cap_w - duct_side_t - 3, 3, rib_z]);
            // vertical gussets: on the front wall and in the 3 mm rear gap
            for (x = [3, duct_cap_w - duct_side_t - 6]) {
                hull() {
                    translate([x, duct_y0 + duct_wall_t, cap_z0 - 30]) cube([6, 0.8, 30]);
                    translate([x, duct_y0 + duct_wall_t, cap_z0 - 0.8]) cube([6, 15, 0.8]);
                }
                hull() {
                    translate([x, duct_y1 - duct_wall_t - 0.8, cap_z0 - 30]) cube([6, 0.8, 30]);
                    translate([x, duct_y1 - duct_wall_t - 3, cap_z0 - 0.8]) cube([6, 3, 0.8]);
                }
            }
            // tray ledges on top
            // (the ballast tray is gone; the cap top stays flat)
        }
        translate([0, duct_cap_y0 + 8, cap_z0 + duct_cap_t - 1.2])
            cube([duct_cap_w, duct_cap_d - 16, 2.2]);
    }
}

module duct_cap_at(side = 1) {
    if (side > 0) duct_cap();
    else scale([-1, 1, 1]) duct_cap();
}

// ===================================================================== CAP ==
// Two 175 wide strips meet at x=0: the centre rod and its thumb nut sit half
// in each strip (half holes at the seam edge), no extra seam screws needed.
module watch_cap() {
    difference() {
        hull() {
            translate([0, watch_cap_y0, 0])
                linear_extrude(0.01) square([watch_cap_w, watch_cap_d]);
            translate([watch_cap_chamfer, watch_cap_y0 + watch_cap_chamfer, cap_h - 0.01])
                linear_extrude(0.01)
                    square([watch_cap_w - 2*watch_cap_chamfer,
                            watch_cap_d - 2*watch_cap_chamfer]);
        }
        for (x = [0, 171]) {
            translate([x, rod_y, -1]) cylinder(d = rod_hole_d, h = cap_h + 2, $fn = 16);
            translate([x, rod_y, cap_h - cap_nut_recess_depth])
                cylinder(d = cap_nut_recess_d, h = cap_nut_recess_depth + 1, $fn = 24);
        }
        // 12 x 8 finger notch on the rear edge to lift the cover off
        translate([watch_cap_w/2 - cap_lift_w/2, watch_cap_y1 - cap_lift_d, -1])
            cube([cap_lift_w, cap_lift_d + 1, cap_h + 2]);
        translate([watch_cap_w/2, (watch_cap_y0 + watch_cap_y1)/2, cap_h - 0.55])
            linear_extrude(0.65)
                text(watch_cap_label, size = 5, halign = "center", valign = "center");
    }
}

module watch_cap_at(side = 1) {
    if (side > 0) translate([0, 0, cap_z0]) watch_cap();
    else translate([0, 0, cap_z0]) scale([-1, 1, 1]) watch_cap();
}

// =================================================================== CADDY ==
// 45 wide (X) x 113 deep (Y) x 110 high, cable hook on the -Y face.  side = +1
// puts the outer wall (+X) with its two down-insert hooks; side = -1 mirrors.
module caddy_part(side = 1) {
    color(c_body) difference() {
        union() {
            translate([0, 0, 0]) cube([caddy_w, caddy_d, caddy_h]);
            for (z = caddy_hook_z) {
                translate([caddy_w/2 - caddy_hook_w/2, -caddy_wall, caddy_h - caddy_floor_t])
                    cube([caddy_hook_w, caddy_wall, z - caddy_h + caddy_hook_t/2 + caddy_floor_t]);
                translate([caddy_w/2 - caddy_hook_w/2, -caddy_hook_len + 0.1,
                           z - caddy_hook_t/2])
                    cube([caddy_hook_w, caddy_hook_len + 0.1, caddy_hook_t]);
            }
            // two down-insert hooks on the outer wall, chamfered lead-in
            for (y = caddy_tab_y)
                translate([side > 0 ? caddy_w - 0.5 : 0.5 - caddy_tab_t,
                           y - caddy_tab_w/2, -caddy_tab_l])
                    hull() {
                        translate([0, 0, caddy_tab_l - 0.02])
                            cube([caddy_tab_t, caddy_tab_w, 0.02]);
                        translate([1, caddy_tab_chamfer, 0])
                            cube([caddy_tab_t - 2, caddy_tab_w - 2*caddy_tab_chamfer, 0.02]);
                    }
        }
        // slot through the top, stopping under the 4 mm shelf so the PSU drops
        // onto the floor; 1 x 45 lead-in on the shelf opening
        for (z = caddy_slot_z)
            translate([caddy_wall, caddy_end_wall, z])
                cube([caddy_slot_w, caddy_slot_d, caddy_slot_cut_h]);
        hull() {
            translate([caddy_wall, caddy_end_wall, caddy_h - caddy_lead])
                cube([caddy_slot_w, caddy_slot_d, 0.02]);
            translate([caddy_wall - caddy_lead, caddy_end_wall - caddy_lead, caddy_h - 0.01])
                cube([caddy_slot_w + 2*caddy_lead, caddy_slot_d + 2*caddy_lead, 0.02]);
        }
        // the shelf is a 4 mm frame around the same opening: cut it through
        translate([caddy_wall, caddy_end_wall, caddy_h - caddy_shelf_t - 0.1])
            cube([caddy_slot_w, caddy_slot_d, caddy_shelf_t + 0.2]);
        // AC floor pass at the front-middle
        for (y = [-0.1, caddy_d - caddy_end_wall - 0.05], x = [caddy_w/2 - 8])
            for (z = [[-0.1, caddy_floor_t + 0.2],
                      [caddy_slot_z[0] + caddy_slot_h - 0.1, caddy_shelf_t + 0.3],
                      [caddy_h - caddy_notch_h, caddy_notch_h + 0.2]])
                translate([x, y, z[0]])
                    cube([caddy_notch_w, caddy_end_wall + 0.15, z[1]]);
        // vents: long walls
        for (z = caddy_vent_z, y = [24, 56, 88]) {
            vent_x(y, -0.2, caddy_wall + 0.2, z, z + caddy_vent_h, caddy_vent_w);
            vent_x(y, caddy_w - caddy_wall - 0.2, caddy_w + 0.2,
                   z, z + caddy_vent_h, caddy_vent_w);
        }
        // vents: end walls
        for (z = caddy_vent_z, x = [12, 33]) {
            vent_y(x, -0.2, caddy_end_wall + 0.2, z, z + caddy_vent_h, caddy_vent_w);
            vent_y(x, caddy_d - caddy_end_wall - 0.2, caddy_d + 0.2,
                   z, z + caddy_vent_h, caddy_vent_w);
        }
        // open U slot through each hook: both cables press in from above, the
        // slot is open at the tip and leaves 3 mm of arm at the wall.  The slot
        // is centred on the hook and wide enough for both lanes (LAN sits
        // either side of the caddy centre depending on the side).
        for (z = caddy_hook_z)
            translate([caddy_w/2 - caddy_hook_hole/2, -caddy_hook_len - 0.4,
                       z - caddy_hook_t/2 - 0.4])
                cube([caddy_hook_hole, caddy_hook_len - 2.5, caddy_hook_t + 0.8]);
        // AC floor pass at the front-middle
        translate([caddy_w/2 - caddy_floor_cut_w/2, -0.1, -0.1])
            cube([caddy_floor_cut_w, caddy_floor_cut_d + 0.1, caddy_floor_t + 0.2]);
        // AC P-clamp pass directly above the lane, just past the floor cut
        translate([caddy_w/2 + (side > 0 ? 3 : -3) - caddy_pclamp_w/2,
                   caddy_pclamp_y - caddy_pclamp_d/2, -0.1])
            cube([caddy_pclamp_w, caddy_pclamp_d, caddy_floor_t + 0.2]);
        // inner-wall floor screws only (outer wall is hooked)
        for (y = caddy_screw_y, x = [side > 0 ? caddy_screw_x[0] : caddy_screw_x[1]]) {
            translate([x, y, -1]) cylinder(d = 4.4, h = caddy_floor_t + 2, $fn = 12);
            translate([x, y, caddy_floor_t - 2.2])
                cylinder(d1 = 4.4, d2 = 8, h = 2.2, $fn = 16);
        }
    }
}

module caddy_at(x = 0) {
    translate([x - caddy_w/2, caddy_y0, caddy_z0]) {
        caddy_part(x > 0 ? 1 : -1);
        children();
    }
}

module caddy_psu_local(alpha = 0.9) {
    color([c_psu[0], c_psu[1], c_psu[2], alpha])
        for (z = caddy_slot_z)
            translate([caddy_wall + 1 + 2*eps, caddy_end_wall + 1 + 2*eps, z + 2*eps])
                cube([psu_t, psu_w, psu_h]);
}

// ============================================================= SPLICE KEY ==
module splice_key() {
    difference() {
        translate([-19.5, -29.5, 0]) cube([39, 59, 4]);
        for (x = [-8, 8], y = [-18, 18]) {
            translate([x, y, -1]) cylinder(d = 4.4, h = 6, $fn = 12);
            translate([x, y, 4 - 2.1]) cylinder(d = 8, h = 2.2, $fn = 16);
        }
        // centre rod pass-through + nut counterbore relief (both key orientations)
        for (yy = [-12, 12]) {
            translate([0, yy, -1]) cylinder(d = rod_hole_d, h = 6, $fn = 16);
            translate([0, yy, -0.1]) cylinder(d = 9.5, h = 0.8, $fn = 20);
        }
    }
}

module splice_keys() {
    color(c_key)
        for (k = [0:3], c = [85, 145])
            rotate([0, 0, 90*k]) translate([0, c, base_top_z - 4.02]) splice_key();
}

// ================================================================ PLATFORM ==
// Four posts on the deck carry two beams; the two platform halves screw
// together over a splice plate and drop onto the beams.  Push the platform
// 10 mm back and the two J tabs slide under the fixed post-top L clip noses;
// the front hang ears hook under the front beam.  Lift the whole platform
// (with both switches) after sliding it 10 mm forward.
module post(side = 1) {
    difference() {
        union() {
            hull() {
                translate([side*2 - post_foot_w/2, -post_foot_w/2, 0])
                    cube([post_foot_w, post_foot_w, 0.02]);
                translate([side*2 - post_foot_w/2 + 1, -post_foot_w/2 + 1, post_foot_h])
                    cube([post_foot_w - 2, post_foot_w - 2, 0.02]);
            }
            translate([-post_w/2, -post_w/2, post_foot_h])
                cube([post_w, post_w, post_h - post_foot_h - 1]);
            hull() {
                translate([-post_w/2, -post_w/2, post_h - 1])
                    cube([post_w, post_w, 0.02]);
                translate([-post_w/2 + post_chamfer, -post_w/2 + post_chamfer, post_h - 0.02])
                    cube([post_w - 2*post_chamfer, post_w - 2*post_chamfer, 0.02]);
            }
        }
        translate([0, 0, -1]) cylinder(d = post_pilot_d, h = post_foot_h + 11, $fn = 14);
        // toe relief through the top: local y -3.2...3.2 (6.4 wide), z 209...212
        // (world 229...232), symmetric so the left post works rotated 180 deg
        translate([-post_w/2 - 1, post_relief_y0, post_relief_z0])
            cube([post_w + 2, post_relief_y1 - post_relief_y0,
                  post_relief_z1 - post_relief_z0]);
    }
}

module posts() {
    color(c_body)
        for (p = post_xy) translate([p[0], p[1], post_z0]) post(p[0] > 0 ? 1 : -1);
}

module beam_half() {
    difference() {
        translate([0, 0, 0]) cube([beam_half_len, beam_w, beam_h]);
        // post pocket, blind: the 3 mm roof rests on the post and stops the
        // segment from dropping when the platform is lifted
        translate([beam_post_slot_x - beam_post_slot/2, (beam_w - beam_post_slot)/2, -1])
            cube([beam_post_slot, beam_post_slot, beam_h - 2]);
        // host pass-through slots, 52 wide and full height; the front beam
        // reuses the same half and its caddies (45 wide) sit inside them
        for (x = beam_host_slot_x) {
            translate([x - beam_host_slot_w/2, -1, -1])
                cube([beam_host_slot_w, beam_w + 2, beam_h + 2]);
            // 2 x 45 mouth lead-in on both slot edges
            hull() {
                translate([x - beam_host_slot_w/2 - 2, -1, -0.1])
                    cube([beam_host_slot_w + 4, beam_w + 2, 0.1]);
                translate([x - beam_host_slot_w/2, -1, 2])
                    cube([beam_host_slot_w, beam_w + 2, 0.1]);
            }
        }
        // rear toe pass notch, 7 high so 13 mm of beam stays
        translate([post_x - beam_slot_w/2, beam_w - beam_slot_d,
                   beam_slot_z0 - beam_z0])
            cube([beam_slot_w, beam_slot_d + 1, beam_z1 - beam_slot_z0 + 1]);
        // clip screw pilot into the beam rear face
        translate([post_x, beam_w + 1, clip_screw_z - beam_z0]) rotate([90, 0, 0])
            cylinder(d = clip_pilot_d, h = 12, $fn = 12);
        // front hang-ear notch
        translate([ear_x - beam_notch_w/2, -1, -1])
            cube([beam_notch_w, beam_notch_d + 1, beam_h + 2]);
        // cleat pilots, half-holes on the seam edge
        for (sy = [-beam_cleat_screw_dy, beam_cleat_screw_dy])
            translate([0, beam_w/2 + sy, -1])
                cylinder(d = beam_cleat_screw_d, h = beam_h + 2, $fn = 12);
    }
}

module beam_at(y) {
    color(c_body)
        for (sx = [-1, 1])
            scale([sx, 1, 1]) translate([0, y - beam_w/2, beam_z0]) beam_half();
}

module beam_cleat() {
    difference() {
        cube([beam_cleat_l, beam_cleat_w, beam_cleat_t]);
        // two M3, countersunk flush from below (heads stay clear of the hosts)
        for (sy = [-beam_cleat_screw_dy, beam_cleat_screw_dy])
            translate([beam_cleat_l/2, beam_cleat_w/2 + sy, -0.05]) {
                cylinder(d1 = 5.7, d2 = beam_cleat_screw_d, h = 2.05, $fn = 16);
                translate([0, 0, 2])
                    cylinder(d = beam_cleat_screw_d, h = beam_cleat_t, $fn = 12);
            }
    }
}

module beam_cleats() {
    color(c_key)
        for (y = beam_y)
            translate([-beam_cleat_l/2, y - beam_cleat_w/2, beam_z0 - beam_cleat_t])
                beam_cleat();
}

// Fixed T clip on the beam rear face: M4 x 14 from behind, 6 high web, 1.2
// wide rib and a 9.6 wide nose under the platform.  The platform toe has a
// 1.6 notch that straddles the rib; the two 4.7 toe prongs carry the lift on
// the nose.  The 8 wide legs stay outside the nose, so the whole 10 mm slide
// runs beside rib and nose.  The web is cut 8.5 wide on the host side
// (clip_host_relief) so the fixed clip clears the outer host's 155 mm lift
// path; the nose, rib and screw sit outside that relief.
module clip(side = 1) {
    color(c_cap_top) difference() {
        union() {
            translate([0, 0, clip_z0]) cube([clip_w, clip_t, clip_web_t]);
            translate([clip_w/2 - 0.6, 0, clip_z0 + clip_web_t])
                cube([1.2, clip_t, clip_z1 - clip_z0 - clip_web_t]);
            translate([(clip_w - clip_nose_w)/2, 2, clip_nose_z0])
                cube([clip_nose_w, clip_nose_l, 3]);
        }
        translate([clip_w/2, -1, clip_screw_z]) rotate([-90, 0, 0])
            cylinder(d = clip_screw_d, h = clip_t + 2, $fn = 12);
        translate([clip_w/2, clip_t, clip_screw_z]) rotate([90, 0, 0])
            cylinder(d1 = 8, d2 = clip_screw_d, h = 1.6, $fn = 16);
        // machine-side web relief: the outer host's lift path runs here
        if (side > 0)
            translate([-0.1, -0.1, clip_z0 - 0.1])
                cube([clip_host_relief + 0.2, clip_t + 0.2, clip_web_t + 0.2]);
        else
            translate([clip_w - clip_host_relief - 0.1, -0.1, clip_z0 - 0.1])
                cube([clip_host_relief + 0.2, clip_t + 0.2, clip_web_t + 0.2]);
    }
}

module clips() {
    for (sx = [-1, 1])
        translate([sx*post_x - clip_w/2, clip_y0, 0]) clip(sx);
}

// Platform half: built at x 0..225, y world -110..190, then mirrored.
module platform_half(side = 1) {
    difference() {
        union() {
            translate([0, platform_y0, platform_z0])
                cube([platform_half_w, platform_d, platform_t]);
            // 30 mm front lip, from x 86 out
            translate([lip_x_in, platform_y0, platform_z1 - 1])
                cube([platform_half_w - lip_x_in, lip_t, lip_h + 1]);
            // hang ear: grab above, stem and toe below
            translate([ear_x - ear_w/2, ear_y0 - 5, platform_z1 - 1])
                cube([ear_w, ear_grab_d, ear_grab_h + 1]);
            translate([ear_x - ear_w/2, ear_y0, platform_z0 - ear_hook_drop + 3])
                cube([ear_w, ear_stem_t, ear_hook_drop - 3 + 1]);
            translate([ear_x - ear_w/2, ear_y0 + ear_stem_t, platform_z0 - ear_hook_drop])
                cube([ear_w, ear_hook_l, 3.5]);
            // J tab under the rear clip nose: two legs straddling the nose
            for (sx = [-1, 1])
                translate([post_x + sx*(tab_gap/2 + leg_w/2) - leg_w/2,
                           tab_y1, tab_z0 + tab_toe_t - 1])
                    cube([leg_w, tab_stem_t, tab_z1 - tab_z0 - tab_toe_t + 2]);
            for (sx = [-1, 1])
                translate([post_x + sx*(tab_notch/2 + tab_prong_w/2) - tab_prong_w/2,
                           tab_y0, tab_z0])
                    cube([tab_prong_w, tab_y1 - tab_y0, tab_toe_t]);
        }
        // rear finger notch in each hang-ear grab
        for (sx = [-1, 1])
            translate([sx*ear_x - ear_w/2 - 0.1, ear_y0, ear_notch_z0])
                cube([ear_w + 0.2, ear_notch_d + 0.1,
                      ear_notch_z1 - ear_notch_z0 + 0.1]);
        // host LAN slots, open to the rear edge
        for (x = host_slot_x)
            translate([x - host_slot_w/2, platform_y1 - host_slot_d, platform_z0 - 1])
                cube([host_slot_w, host_slot_d + 1, platform_t + 2]);
        // centre QSFP slot: each half cuts its 9 mm share at the seam
        translate([0, platform_y1 - qsfp_slot_d, platform_z0 - 1])
            cube([qsfp_slot_w/2, qsfp_slot_d + 1, platform_t + 2]);
        // uplink slot, right half only
        if (side > 0)
            translate([uplink_slot_x - uplink_slot_w/2, platform_y1 - uplink_slot_d,
                       platform_z0 - 1])
                cube([uplink_slot_w, uplink_slot_d + 1, platform_t + 2]);
        // other QSFP slots
        for (x = qsfp_slot_x) if (x != 0)
            translate([x - qsfp_slot_w/2, platform_y1 - qsfp_slot_d, platform_z0 - 1])
                cube([qsfp_slot_w, qsfp_slot_d + 1, platform_t + 2]);
        // adapter pockets and tie slots
        for (x = adapter_x) {
            translate([x - adapter_pocket_w/2, adapter_pocket_y0, platform_z1 - adapter_pocket_t])
                cube([adapter_pocket_w, adapter_pocket_d, adapter_pocket_t + 1]);
            translate([x - adapter_tie_w/2, adapter_strap_y - adapter_tie_d/2,
                       platform_z0 - 1])
                cube([adapter_tie_w, adapter_tie_d, platform_t + 2]);
            // 6 x 12 strap pass under each strap foot
            for (sx = [-1, 1])
                translate([x + sx*adapter_foot_x - adapter_foot_hole_w/2,
                           adapter_strap_y - adapter_foot_hole_d/2,
                           platform_z0 - 1])
                    cube([adapter_foot_hole_w, adapter_foot_hole_d, platform_t + 2]);
        }
        // perimeter strap slots, five per side
        for (y = tie_slot_y)
            translate([platform_half_w - tie_slot_d, y - tie_slot_w/2, platform_z0 - 1])
                cube([tie_slot_d + 1, tie_slot_w, platform_t + 2]);
        // splice screw: clearance + flush countersink
        translate([platform_screw_x, platform_screw_y, platform_z0 - 1])
            cylinder(d = platform_cb_d, h = platform_t + 2, $fn = 14);
        translate([platform_screw_x, platform_screw_y, platform_z1 - platform_cb_t])
            cylinder(d1 = 8, d2 = platform_cb_d, h = platform_cb_t + 0.01, $fn = 16);
    }
}

module platform_all() {
    for (side = [-1, 1]) scale([side, 1, 1]) platform_half(side);
}

module platform_splice() {
    color(c_key) difference() {
        translate([-platform_splice_l/2, platform_splice_y - platform_splice_w/2,
                   platform_z0 - platform_splice_t])
            cube([platform_splice_l, platform_splice_w, platform_splice_t]);
        for (x = [-platform_screw_x, platform_screw_x])
            translate([x, platform_splice_y, platform_z0 - platform_splice_t - 1])
                cylinder(d = clip_pilot_d, h = platform_splice_t + 2, $fn = 12);
    }
}

module platform_assembly() {
    color(c_body) platform_all();
    platform_splice();
    posts();
    beam_at(beam_y[0]);
    beam_at(beam_y[1]);
    beam_cleats();
    clips();
}

// ================================================================= SWITCHES ==
module switch_refs(alpha = 1) {
    color([0.72, 0.74, 0.77, alpha])
        translate([-crs_w/2, crs_y0, platform_z1]) cube([crs_w, crs_d, crs_h]);
    color([0.45, 0.48, 0.52, alpha])
        translate([-tp_w/2, tp_y0, platform_z1]) cube([tp_w, tp_d, tp_h]);
    color([0.20, 0.21, 0.23, alpha])
        translate([-crs_w/2 + 4, crs_y1 - 3, platform_z1 + 4])
            cube([crs_w - 8, 2.6, crs_h - 12]);
    color([0.20, 0.21, 0.23, alpha])
        translate([-tp_w/2 + 4, tp_y1 - 1.4, platform_z1 + 4])
            cube([tp_w - 8, 1.6, tp_h - 8]);
    for (x = adapter_x)
        color([0.95, 0.72, 0.10, alpha])
            translate([x - adapter_w/2, adapter_pocket_y0, platform_z1 - adapter_pocket_t])
                cube([adapter_w, adapter_d, adapter_h]);
}

module strap(x0, x1, y, top_z) {
    color([0.10, 0.65, 0.25, 0.95]) {
        translate([x0, y - 5, strap_leg_z0]) cube([1.6, 10, top_z - strap_leg_z0 - 1.6]);
        translate([x1 - 1.6, y - 5, strap_leg_z0]) cube([1.6, 10, top_z - strap_leg_z0 - 1.6]);
        translate([x0, y - 5, top_z - 1.6]) cube([x1 - x0, 10, 1.6]);
    }
}

module straps() {
    strap(-crs_w/2 - 2, crs_w/2 + 2, 30, platform_z1 + crs_h + 1);
    strap(-crs_w/2 - 2, crs_w/2 + 2, 140, platform_z1 + crs_h + 1);
    strap(-platform_half_w + 2.5, platform_half_w - 2.5, -100,
          platform_z1 - adapter_pocket_t + adapter_h + 2.6);   // 270.4, clears adapters
    for (x = adapter_x)
        strap(x - adapter_w/2 - 2, x + adapter_w/2 + 2, adapter_strap_y,
              platform_z1 + adapter_h + 2);   // 272, above the TP strap 270.4
}

// ================================================================== EXTRA ===
module rods(z0 = rod_z_bottom, z1 = rod_z_top) {
    color(c_steel)
        for (p = rod_xy_all)
            translate([p[0], p[1], z0]) cylinder(d = rod_d, h = z1 - z0, $fn = 16);
}

module purifier_ref() {
    color(c_ref)
        translate([-purifier_w/2, -purifier_d/2, -pad_t - purifier_ref_h])
            cube([purifier_w, purifier_d, purifier_ref_h]);
}

module purifier_model_up() {
    body_top = -purifier_top_t;
    body_bottom = -purifier_h;
    color(c_purifier) {
        translate([0, 0, body_bottom]) linear_extrude(body_top - body_bottom)
            rrect_2d(purifier_w - 2*purifier_body_inset,
                     purifier_d - 2*purifier_body_inset,
                     purifier_corner_r - purifier_body_inset);
        translate([0, 0, body_bottom - 2]) linear_extrude(purifier_plinth_h + 2)
            rrect_2d(purifier_w - 20, purifier_d - 20, 12);
    }
    color(c_purifier_dark)
        for (p = [[-120,-120],[120,-120],[-120,120],[120,120]])
            translate([p[0], p[1], -purifier_h - purifier_wheel_h/2])
                rotate([90, 0, 0]) cylinder(d = purifier_wheel_d, h = 18, center = true, $fn = 32);
    color(c_purifier_dark) {
        translate([0, 0, body_top]) linear_extrude(purifier_top_t)
            rrect_2d(purifier_w, purifier_d, purifier_corner_r);
        translate([0, 0, -0.4]) linear_extrude(0.5)
            union() {
                for (a = [0:90:270]) translate([55*cos(a), 55*sin(a), 0]) circle(d = 92, $fn = 48);
                circle(d = 70, $fn = 48);
            }
    }
    color(c_grille)
        translate([0, 0, -3.2]) linear_extrude(0.4)
            union() {
                for (a = [0:90:270]) translate([55*cos(a), 55*sin(a), 0]) circle(d = 86, $fn = 48);
                circle(d = 64, $fn = 48);
            }
    color(c_purifier_dark) {
        translate([25, -purifier_d/2 - 0.1, body_bottom + 30])
            cube([1.2, 0.4, body_top - body_bottom - 40]);
        translate([-105, -purifier_d/2 - 3, -70]) rotate([90, 0, 0])
            linear_extrude(0.5) text("mi", size = 14, halign = "center", valign = "center");
    }
    color(c_purifier_dark)
        translate([45, -purifier_d/2 - 1.2, -142]) linear_extrude(1.4) rrect_2d(58, 40, 6);
    color(c_screen)
        translate([49, -purifier_d/2 - 1.5, -138]) linear_extrude(0.6) rrect_2d(50, 30, 4);
    color([0.04,0.35,0.16])
        translate([55, -purifier_d/2 - 1.7, -132]) linear_extrude(0.4) rrect_2d(38, 3, 1);
    color(c_grille)
        for (sx = [-1, 1], iy = [-4 : 4], iz = [0 : 9])
            translate([sx*(purifier_w/2 + 0.1) - (sx>0?0:0.6), iy*24,
                       body_bottom + 70 + iz*58])
                rotate([0, sx*90, 0]) linear_extrude(0.7) rrect_2d(5, 34, 2);
    color(c_grille)
        translate([-70, purifier_d/2 + 0.1, body_bottom + 80]) rotate([90, 0, 0])
            linear_extrude(0.6)
                union() { for (ix = [0 : 6]) translate([ix*22, 0, 0]) square([8, 560]); }
}

module purifier_model() {
    translate([0, 0, -pad_t]) purifier_model_up();
}

module host_refs(alpha = c_spark[3]) {
    color([c_spark[0], c_spark[1], c_spark[2], alpha])
        for (sx = [-1, 1], x = host_x, z = [host_z0])
            translate([sx*x - host_w/2, mod_y0, z + 2*eps])
                cube([host_w, host_d, host_h]);
}

module psu_refs(alpha = 1.0) {
    for (x = caddy_x) translate([x - caddy_w/2, caddy_y0, caddy_z0])
        caddy_psu_local(alpha);
}

// ================================================================== CABLES ==
// DC (grey) leaves the caddy hook, drops outside the front edge, runs in the
// 12 mm plenum and rises behind the module into the host tail.  AC (near black)
// drops through the caddy floor and exits under the front edge.  LAN (blue)
// starts at the host tail and climbs the outside of the rear face to the
// switch platform.  Outer DC lanes shift inward to clear feet and cap screws.
function _ln(a, b, step = 8) =
    let(n = max(1, ceil(norm(b - a) / step)))
        [for (i = [0:n]) a + (b - a) * i / n];

function _arc_yz(x, cy, cz, r, a0, a1, step = 1.2) =
    let(n = max(2, ceil(abs(a1 - a0) * 3.14159 / 180 * r / step)))
        [for (i = [0:n]) let(a = a0 + (a1 - a0) * i / n)
            [x, cy + r*cos(a), cz + r*sin(a)]];

function _arc_xy(z, cx, cy, r, a0, a1, step = 1.0) =
    let(n = max(2, ceil(abs(a1 - a0) * 3.14159 / 180 * r / step)))
        [for (i = [0:n]) let(a = a0 + (a1 - a0) * i / n)
            [cx + r*cos(a), cy + r*sin(a), z]];

// lateral S-bend in the plenum; forward is +y, s = +1 shifts toward +x
function _shift(x0, x1, y0, z, s) = concat(
    _arc_xy(z, x0 + s*3, y0, 3, s > 0 ? 180 : 0, 90),
    _ln([x0 + s*3, y0 + 3, z], [x1 - s*3, y0 + 3, z], 4),
    _arc_xy(z, x1 - s*3, y0 + 6, 3, 270, s > 0 ? 360 : 180)
);

function _cable_dc(x) =
    let(s = x > 0 ? 1 : -1, lx = x - s*3, cx = x - s*13, outer = abs(x) > 100)
    concat(
        _ln([lx, -150, 130], [lx, -150, 148]),
        _arc_yz(lx, -175, 148, 25, 0, 90),
        _ln([lx, -175, 173], [lx, -171, 173]),
        _arc_yz(lx, -171, 148, 25, 90, 180),
        _ln([lx, -196, 148], [lx, -196, 26.6]),
        _arc_yz(lx, -171, 26.6, 25, 180, 270),
        _ln([lx, -171, 1.6], [lx, outer ? -169 : -164, 1.6]),
        outer ? concat(
            _ln([lx, -169, 1.6], [lx, -169, 2.6]),
            _ln([lx, -169, 2.6], [lx, -166, 2.6]),
            _ln([lx, -166, 2.6], [lx, -163, 1.6])
        ) : [],
        outer ? _shift(lx, cx, -160, 1.6, -s) : [],
        outer ? concat(
            _ln([cx, -154, 1.6], [cx, -112, 1.6]),
            _ln([cx, -112, 1.6], [cx, -107, 2.6]),
            _ln([cx, -107, 2.6], [cx, -100, 2.6]),
            _ln([cx, -100, 2.6], [cx, -95, 1.6]),
            _ln([cx, -95, 1.6], [cx, 95, 1.6]),
            _ln([cx, 95, 1.6], [cx, 100, 2.6]),
            _ln([cx, 100, 2.6], [cx, 107, 2.6]),
            _ln([cx, 107, 2.6], [cx, 112, 1.6]),
            _ln([cx, 112, 1.6], [cx, 154, 1.6])
        ) : concat(
            _ln([lx, -171, 1.6], [lx, -112, 1.6]),
            _ln([lx, -112, 1.6], [lx, -107, 2.6]),
            _ln([lx, -107, 2.6], [lx, -100, 2.6]),
            _ln([lx, -100, 2.6], [lx, -95, 1.6]),
            _ln([lx, -95, 1.6], [lx, 95, 1.6]),
            _ln([lx, 95, 1.6], [lx, 100, 2.6]),
            _ln([lx, 100, 2.6], [lx, 107, 2.6]),
            _ln([lx, 107, 2.6], [lx, 112, 1.6]),
            _ln([lx, 112, 1.6], [lx, 164, 1.6])
        ),
        outer ? _shift(cx, lx, 154, 1.6, s) : [],
        outer ? concat(
            _ln([lx, 160, 1.6], [lx, 163, 1.6]),
            _ln([lx, 163, 1.6], [lx, 166, 2.6]),
            _ln([lx, 166, 2.6], [lx, 169, 2.6]),
            _ln([lx, 169, 2.6], [lx, 170, 1.6])
        ) : _ln([lx, 164, 1.6], [lx, 170, 1.6]),
        _arc_yz(lx, 170, 7.6, 6, 270, 360),
        _ln([lx, 176, 7.6], [lx, 176, 96]),
        _ln([lx, 176, 96], [lx, 169, 96])
    );

function _cable_net(x) =
    let(lx = x + (x > 0 ? 5 : -5))
    concat(
        _ln([lx, 171, 96], [lx, 171, 96], 4),
        _arc_yz(lx, 171, 121, 25, 270, 360),
        _ln([lx, 196, 121], [lx, 196, 210]),
        _arc_yz(lx, 171, 210, 25, 0, 45),
        _ln([lx, 188.68, 227.68], [lx, 190, 233]),
        _ln([lx, 190, 233], [lx, 190, 236])
    );

// short patch through the platform rear slot up to the CRS804 port face
function _cable_net_patch(x) =
    let(lx = x + (x > 0 ? 5 : -5))
    concat(
        _ln([lx, 190, 236], [lx, 190, 239.5]),
        _ln([lx, 190, 239.5], [lx, 196, 240]),
        _ln([lx, 196, 240], [lx, 196, 252]),
        _ln([lx, 196, 252], [lx, 195, 252])
    );

function _ac_top() = 3 + 6.2/2;   // AC cable top, z 6.1

function _cable_ac(x) =
    let(ax = x + (x > 0 ? 3 : -3), ay = -97.5)
    concat(
        _ln([ax, ay, 20.8], [ax, ay, 10]),
        _arc_yz(ax, ay - 7, 10, 7, 0, -90),
        _ln([ax, ay - 7, 3], [ax, -205, 3])
    );

function _in_box(p, mn, mx) =
    p[0] >= mn[0] && p[1] >= mn[1] && p[2] >= mn[2] &&
    p[0] <= mx[0] && p[1] <= mx[1] && p[2] <= mx[2];

for (x = cable_notch_x) {
    assert(norm(_cable_dc(x)[0] - _cable_net(x)[0]) >= 5, "DC/LAN starts separated");
    assert(_in_box(_cable_dc(x)[0], [x - 7, -153, 128], [x + 7, -143, 141]),
           "DC start in the hook U slot");
    assert(_in_box(_cable_net(x)[0], [x - 25, 169, 94], [x + 25, 173, 98]),
           "LAN start at the host tail");
    assert(_in_box(_cable_ac(x)[0], [x - 11, -103, 20], [x + 11, -93, 24]),
           "AC start in the P-clamp pass / plate pass");
    assert(max([for (p = _cable_ac(x)) p[2]]) <= 24, "AC never above the chamber floor");
    assert(_cable_ac(x)[0][2] + 3.1 <= 24, "AC top below the caddy floor (24)");
    assert(min([for (p = _cable_ac(x)) p[2]]) == 3, "AC runs under the plate at z3");
}

function _plen(pts, i = 0, acc = 0) =
    i >= len(pts) - 1 ? acc : _plen(pts, i + 1, acc + norm(pts[i + 1] - pts[i]));
function _sum(v, i = 0, acc = 0) = i >= len(v) ? acc : _sum(v, i + 1, acc + v[i]);

cable_dc_len  = _sum([for (x = cable_notch_x) _plen(_cable_dc(x))]);
cable_net_len = _sum([for (x = cable_notch_x) _plen(_cable_net(x)) +
                      _plen(_cable_net_patch(x))]);
cable_ac_len  = _sum([for (x = cable_notch_x) _plen(_cable_ac(x))]);

module cable_tube(pts, d, col, alpha = 1) {
    color([col[0], col[1], col[2], alpha])
        for (i = [0 : len(pts) - 2]) {
            hull() {
                translate(pts[i]) sphere(d = d, $fn = 10);
                translate(pts[i + 1]) sphere(d = d, $fn = 10);
            }
        }
}

function _resample(pts, step, i = 0, t = 0, out = []) =
    i >= len(pts) - 1 ? out :
    let(a = pts[i], b = pts[i + 1], L = norm(b - a), nt = t + step)
    L - t <= step ?
        _resample(pts, step, i + 1, 0, concat(out, [b])) :
        _resample(pts, step, i, nt, concat(out, [a + (b - a) * (nt / L)]));

module cable_dots(pts, z, d, col) {
    color(col)
        for (p = concat([pts[0]], _resample(pts, d*2.4)))
            translate([p[0], p[1], z]) sphere(d = d, $fn = 8);
}

module cables_dc(alpha = 1) {
    for (x = cable_notch_x) cable_tube(_cable_dc(x), 4.8, c_wire_dc, alpha);
}

module cables_net(alpha = 1) {
    for (x = cable_notch_x) {
        cable_tube(_cable_net(x), 3.2, c_wire_net, alpha);
        cable_tube(_cable_net_patch(x), 3.2, c_wire_net, alpha);
    }
}

module cables_ac(alpha = 1) {
    for (x = cable_notch_x) cable_tube(_cable_ac(x), 6.2, c_wire_ac, alpha);
}

module cables(d_scale = 1, alpha = 1) {
    for (x = cable_notch_x) {
        cable_tube(_cable_dc(x), 4.8*d_scale, c_wire_dc, alpha);
        cable_tube(_cable_net(x), 3.2*d_scale, c_wire_net, alpha);
        cable_tube(_cable_net_patch(x), 3.2*d_scale, c_wire_net, alpha);
        cable_tube(_cable_ac(x), 6.2*d_scale, c_wire_ac, alpha);
    }
}

module pad_2d() {
    difference() {
        rrect_2d(plate_w, plate_d, base_outer_r);
        square([pad_window, pad_window], center = true);
        // only the four corner slots for the cap tongues remain
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx > 0 ? base_w/2 - pad_notch_w : -base_w/2,
                       sy > 0 ? base_d/2 - pad_notch_len : -base_d/2])
                square([pad_notch_w, pad_notch_len]);
            translate([sx > 0 ? base_w/2 - pad_notch_len : -base_w/2,
                       sy > 0 ? base_d/2 - pad_notch_w : -base_d/2])
                square([pad_notch_len, pad_notch_w]);
        }
        // cable reliefs between the 216 window and the edge
        for (x = cable_notch_x) {
            sx = x > 0 ? 1 : -1;
            lx = x - sx*3;
            cx = x - sx*13;
            x0 = x + sx*3;
            for (sy = [-1, 1]) {
                if (abs(x) > 100) {
                    translate([lx - 3, sy > 0 ? 158 : -176])
                        square([6, 18]);
                    translate([sx > 0 ? cx - 3 : cx - 13,
                               sy > 0 ? 154 : -164])
                        square([16, 10]);
                } else {
                    translate([lx - 3, sy > 0 ? 108 : -173.5])
                        square([6, 65.5]);
                }
            }
            if (abs(x) > 100)
                translate([cx - 3, -155]) square([6, 310]);
            translate([x0 - pad_ac_slot_w/2, -base_d/2])
                square([pad_ac_slot_w, pad_ac_slot_len]);
        }
    }
}

module plate_part(alpha = 0.85) {
    color([c_pad[0], c_pad[1], c_pad[2], alpha])
        translate([0, 0, -pad_t]) linear_extrude(pad_t) pad_2d();
}

module arrow2d(len, hw = 4, hh = 11) {
    polygon([[0, -hw], [len - 18, -hw], [len - 18, -hh], [len, 0],
             [len - 18, hh], [len - 18, hw], [0, hw]]);
}

// Airflow overlay.  The IN arrows sit on the deck above the three duct feed
// windows per side: the purifier blows up through the 216 pad window into the
// plenum and the air leaves through the 334 x 40 duct slot.  The platform is
// drawn ghosted and the duct caps are omitted by air_view; the deck layer
// would otherwise bury under-deck arrows in the transparent sort.
//
// Seal areas for the docs (M9): purifier grille = 26,452 mm2; pad window 216^2
// = 46,656 (100% inside the seal, 0% outside); seal inner square 332^2 =
// 110,224; the 3 mm strip outside the wall is 350^2 - 344^2 = 4,164 (8.9% of
// the window, 31.2% of the 334 x 40 = 13,360 slot, dead area, not flow); the
// 12 pass gaps are 6 x 16 x 12 + 6 x 26 x 12 = 3,024 (22.6% of the slot,
// foam refill not modeled); the 12 strap holes, 4 x 12 = 576, also cross the
// plate (adapter holes inside the wall, rim slots outside).  Duct slot /
// window = 28.6%, the main restriction.
// Platform is 61 above the host tops and 18 behind them, so the top is not a
// straight vertical escape: 61 mm ring + 18 mm rear overhang.
module air_overlay(z = platform_z1 + 6, z_b = platform_z1 + 4, label_z = platform_z1 + 12,
                   label_rot = 0) {
    for (sx = [-1, 1], x = host_x) {
        color([c_air_in[0], c_air_in[1], c_air_in[2], 0.95])
            translate([sx*x, duct_y0 + 2, z_b]) rotate([0, 0, 90])
                linear_extrude(1.4) arrow2d(34, 7, 14);
        color(c_air_out)
            translate([sx*x, mod_y0 + 103, z]) rotate([0, 0, 90])
                linear_extrude(1.4) arrow2d(80, 7, 16);
    }
    translate([-235, 232, label_z]) rotate([0, 0, label_rot]) {
        color(c_air_in) linear_extrude(1.0)
            text("IN  filtered air -> each host front (arrows on deck at duct windows)", size = 11, halign = "left");
        color(c_air_out) translate([0, -16, 0]) linear_extrude(1.0)
            text("OUT  rear edge exhaust", size = 11, halign = "left");
        color(c_dark) translate([0, -32, 0]) linear_extrude(1.0)
            text("platform ghosted, caps/duct caps omitted; IN arrows at the duct windows", size = 9, halign = "left");
    }
}

module stage_floor(z = -purifier_h - 34) {
    color(c_stage)
        translate([-350, -350, z]) cube([700, 700, 1]);
}

// ================================================================ ASSEMBLY ==
module rack_assembly(show_refs = true, ghost = false, platform = true,
                     switches = true, hosts = true, show_cables = true,
                     base_ghost = false, caps = true, duct_caps = true,
                     platform_alpha = 0.88) {
    if (show_refs) plate_part();
    color([c_body[0], c_body[1], c_body[2], base_ghost ? 0.30 : 1]) base_part();
    splice_keys();
    if (caps) for (corner = [0:3]) color(c_body) place_cap(corner);

    for (sx = [-1, 1]) {
        color([c_body[0], c_body[1], c_body[2], ghost ? 0.30 : 1]) module_at(sx);
        color([c_body[0], c_body[1], c_body[2], ghost ? 0.30 : 1]) duct_at(sx);
        if (duct_caps)
            color([c_body[0], c_body[1], c_body[2], ghost ? 0.45 : 1]) duct_cap_at(sx);
    }
    for (x = caddy_x)
        color([c_body[0], c_body[1], c_body[2], ghost ? 0.55 : 1]) caddy_at(x);
    for (sx = [-1, 1])
        color([c_body[0], c_body[1], c_body[2], ghost ? 0.25 : 1]) watch_cap_at(sx);

    rods();
    for (p = rod_xy_all)
        translate([p[0], p[1], cap_z0 + cap_h + washer_t])
            thumb_nut();

    if (platform) {
        if (ghost) color([c_body[0], c_body[1], c_body[2], platform_alpha]) platform_all();
        else platform_assembly();
        if (switches) {
            switch_refs(ghost ? 0.3 : 1);
            straps();
        }
    }

    if (show_cables) cables();

    if (show_refs) {
        purifier_model();
        if (hosts) host_refs(ghost ? 0.35 : c_spark[3]);
        psu_refs();
        platform_screws();
    }
}

module base_under_detail() {
    color([0.55, 0.55, 0.55])
        translate([0, 0, 40 - seal_depth - eps]) linear_extrude(foam_t)
            seal_foam_2d();
    color(c_ref)
        translate([-purifier_w/2, -purifier_d/2, 52])
            cube([purifier_w, purifier_d, purifier_ref_h]);
    translate([0, 0, 40]) rotate([180, 0, 0]) color(c_body) base_part();
}

module corner_detail() {
    intersection() {
        union() {
            plate_part(0.55);
            color(c_body) base_part();
            color([0.90, 0.48, 0.12]) place_cap(0);
            intersection() {
                purifier_model();
                translate([112, 112, -40]) cube([74, 74, 80]);
            }
        }
        translate([112, 112, -32]) cube([74, 74, 57]);
    }
}

module module_detail() {
    color(c_body) module_at(1);
    host_refs(0.55);
    rods(rod_z_bottom, 132);
    stage_floor(-40);
}

module duct_detail() {
    color(c_body) duct();
    host_refs(0.5);
    stage_floor(-40);
}

module caddy_detail() {
    color(c_body) base_part();
    caddy_at(caddy_x[5]) caddy_part();
    caddy_psu_local(1.0);
    color(c_body) module_at(1);
    color(c_body) duct_at(1);
    purifier_ref();
    stage_floor(-40);
}

module foot_dashes() {
    for (k = [0:11]) rotate([0, 0, k*30]) translate([base_foot_d/2, 0, 0])
        cylinder(d = 2.6, h = 1, $fn = 8);
}

// thin plan overlay for the top view: the real tubes are hidden under the
// hosts, so the route is projected 2 mm above the stack in Ø2 lines.
module cables_top() {
    z = stack_top + 2;
    for (x = cable_notch_x) {
        cable_dots(_cable_dc(x), z, 2.2, c_wire_dc);
        cable_dots(_cable_net(x), z, 2.2, c_wire_net);
        cable_dots(_cable_ac(x), z, 2.2, c_wire_ac);
    }
}

module top_view() {
    stage_floor();
    color(c_body) base_part();
    host_refs(0.12);
    for (x = caddy_x)
        color([c_caddy_top[0], c_caddy_top[1], c_caddy_top[2], 0.22]) caddy_at(x);
    // platform layer: no tray any more
    color([c_body[0], c_body[1], c_body[2], 0.88]) platform_all();
    platform_splice();
    switch_refs(0.45);
    straps();
    // slot / pocket outlines
    z = platform_z1 + 0.35;
    for (x = host_slot_x)
        slot_outline(x, platform_y1 - host_slot_d/2, host_slot_w, host_slot_d, z, c_wire_net);
    for (x = qsfp_slot_x)
        slot_outline(x, platform_y1 - qsfp_slot_d/2, qsfp_slot_w, qsfp_slot_d, z, c_cross);
    slot_outline(uplink_slot_x, platform_y1 - uplink_slot_d/2, uplink_slot_w,
                 uplink_slot_d, z, [1.0, 0.55, 0.10]);
    for (y = tie_slot_y, sx = [-1, 1])
        slot_outline(sx*(platform_half_w - tie_slot_d/2), y, tie_slot_d, tie_slot_w, z, c_tie);
    for (x = adapter_x) {
        slot_outline(x, adapter_pocket_y0 + adapter_d/2, adapter_w, adapter_d, z, [1.0, 0.55, 0.10]);
        slot_outline(x, adapter_strap_y, adapter_tie_w, adapter_tie_d, z, c_tie);
    }
    for (sx = [-1, 1]) {
        slot_outline(sx*post_x, (tab_y0 + tab_y1 + tab_stem_t)/2, tab_w,
                     tab_stem_t + tab_y1 - tab_y0, 287, c_cap_top);
        slot_outline(sx*ear_x, ear_y0, ear_w, ear_grab_d, 287, c_cap_top);
    }
    // 350 deck outline (yellow) and the 450 platform edge (green)
    color([1.0, 0.98, 0.55, 0.95]) translate([0, 0, platform_z1 + 4]) linear_extrude(0.5)
        difference() {
            square([purifier_w, purifier_d], center = true);
            square([purifier_w - 4, purifier_d - 4], center = true);
        }
    color([0.05, 0.55, 0.25, 0.95]) translate([0, 40, platform_z1 + 4.2]) linear_extrude(0.4)
        difference() {
            square([platform_w, platform_d], center = true);
            square([platform_w - 4, platform_d - 4], center = true);
        }
    for (sx = [-1, 1])
        color([0.05, 0.55, 0.25]) translate([sx*200, 196, platform_z1 + 5]) linear_extrude(0.4)
            text("50", size = 6, halign = "center");
    cables_top();
    color(c_dark)
        for (p = feet_xy) translate([p[0], p[1], base_top_z + 0.5]) foot_dashes();
    color(c_dark) {
        translate([-220, 250, 288.5]) linear_extrude(0.8)
            text("platform 450 x 300, 50 overhang/side, equipment layer", size = 6);
        translate([-220, 240, 288.5]) linear_extrude(0.8)
            text("yellow = 350 deck; height 287; no tray", size = 6);
        translate([-220, 230, 288.5]) linear_extrude(0.8)
            text("blue host slots / red QSFP / orange uplink + pockets / green ties", size = 6);
    }
}

// ============================================================ CABLE ROUTE ==
// Top projection of the 6 cable lanes: host tail -> rear edge port -> under
// plate -> front edge port -> caddy top (DC / LAN); AC leaves the caddy top
// forward through the same front port.  Dashes are short cylinder rows.
module dash_y(x, y0, y1, z, c, d = 1.7, len = 4.5, gap = 4.5) {
    color(c)
        for (y = [min(y0, y1) : gap + len : max(y0, y1) - len])
            translate([x, y + len/2, z]) rotate([90, 0, 0])
                cylinder(d = d, h = len, center = true, $fn = 10);
}

module slot_outline(x, y, w, d, z, c) {
    color(c) translate([x - w/2, y - d/2, z]) linear_extrude(0.03)
        difference() {
            square([w, d]);
            translate([0.7, 0.7]) square([w - 1.4, d - 1.4]);
        }
}

module cable_notch_mark(x, sy) {
    y0 = sy > 0 ? cable_notch_y - cable_notch_d : -cable_notch_y;
    w = sy > 0 ? cable_notch_w : cable_notch_front_w;
    color([0.05, 0.55, 0.95, 0.22])
        translate([x - w/2, y0, base_top_z + 0.10])
            cube([w, cable_notch_d, 0.02]);
    slot_outline(x, y0 + cable_notch_d/2, w, cable_notch_d,
                 base_top_z + 0.15, [0.02, 0.42, 0.85]);
}

module flat_arrow(x, y, dir, c) {
    color(c) translate([x, y, base_top_z + 0.70]) rotate([0, 0, dir > 0 ? 0 : 180])
        linear_extrude(0.04) polygon([[-2, 0], [0, 6], [2, 0]]);
}

module cable_view() {
    z = base_top_z + 0.60;
    stage_floor();
    color([c_body[0], c_body[1], c_body[2], 0.42]) base_part();
    for (sx = [-1, 1])
        color([c_body[0], c_body[1], c_body[2], 0.10]) duct_at(sx);
    for (sx = [-1, 1])
        color([c_body[0], c_body[1], c_body[2], 0.12]) module_at(sx);
    for (x = caddy_x)
        color([c_body[0], c_body[1], c_body[2], 0.18]) caddy_at(x);
    host_refs(0.08);
    for (corner = [0:3])
        color([c_cap_top[0], c_cap_top[1], c_cap_top[2], 0.20]) place_cap(corner);
    color([c_body[0], c_body[1], c_body[2], 0.10]) platform_all();
    for (x = host_slot_x)
        slot_outline(x, platform_y1 - host_slot_d/2, host_slot_w, host_slot_d,
                     platform_z1 + 1, c_wire_net);
    cables(1, 1);

    // one projected route per lane: rear port -> front port -> caddy top, AC out
    for (x = cable_notch_x) {
        cable_dots(_cable_dc(x), stack_top + 2, 1.8, c_wire_dc);
        cable_dots(_cable_net(x), stack_top + 2, 1.8, c_wire_net);
        cable_dots(_cable_ac(x), stack_top + 2, 1.8, c_wire_ac);
        flat_arrow(x, cable_notch_y + 4, 1, c_wire_dc);
        flat_arrow(x - 5, -cable_notch_y - 17, -1, c_wire_ac);
        for (sy = [-1, 1]) cable_notch_mark(x, sy);
        for (sy = [-1, 1])
            slot_outline(x - (x > 0 ? cable_tie_dx : -cable_tie_dx), sy*cable_tie_y,
                         cable_tie_w, cable_tie_d,
                         base_top_z + 0.18, c_tie);
        // seal-wall break at each pass: rear DC only, front DC + AC
        color(c_cross)
            translate([x - (x > 0 ? 3 : -3) - seal_gap_dc_w/2,
                       cable_cross_y[1] - 1, base_top_z + 0.20])
                cube([seal_gap_dc_w, 2, 0.03]);
        color(c_cross)
            translate([x - (seal_gap_dc_w + seal_gap_ac_w)/2,
                       cable_cross_y[0] - 1, base_top_z + 0.20])
                cube([seal_gap_dc_w + seal_gap_ac_w, 2, 0.03]);
    }

    color(c_dark) {
        lz = platform_z1 + 20;
        translate([-340, 118, lz]) linear_extrude(0.8)
            text("板下走线投影", size = 10, font = "Heiti SC");
        color(c_cable) translate([-340, 104, lz]) linear_extrude(0.8)
            text("点线 = 实线投影", size = 8, font = "Heiti SC");
        color(c_wire_ac) translate([-340, 92, lz]) linear_extrude(0.8)
            text("黑 = AC（仓底低出）", size = 8, font = "Heiti SC");
        translate([-340, 68, lz]) linear_extrude(0.8)
            text("灰=DC 蓝=网线 黑=AC", size = 8, font = "Heiti SC");
        translate([180, 182, lz]) linear_extrude(0.8)
            text("后口 16 x 12 / 前口 12 x 12", size = 9, font = "Heiti SC");
        translate([180, 170, lz]) linear_extrude(0.8)
            text("红 = 密封墙断口（各 6 处）", size = 8, font = "Heiti SC");
        translate([180, -22, lz]) linear_extrude(0.8)
            text("绸带孔 4 x 12（12 处）", size = 9, font = "Heiti SC");
        color(c_tie) translate([180, -34, lz]) linear_extrude(0.8)
            text("每线外侧一孔，前后对称", size = 7, font = "Heiti SC");
        color(c_cross) translate([-340, 205, lz]) linear_extrude(0.8)
            text("红 = 密封墙断口：泡棉断开，过后补实", size = 7.5, font = "Heiti SC");
        translate([-340, 193, lz]) linear_extrude(0.8)
            text("线径 ≤5 走 5.4 x 3 槽；AC 全程在电源侧", size = 7.5, font = "Heiti SC");
    }
}

// folded flow arrow in the vertical plane x = const: duct -> up -> through window
module fold_arrow(x, y0 = 4, dz = 0) {
    color([0.0, 0.12, 1.0]) {
        translate([0, 0, dz]) {
        translate([x - 1.6, y0 - 4, 60]) cube([3.2, 8, 84]);
        translate([x + 0.1, y0, 140]) rotate([0, 0, 90]) linear_extrude(1.4)
            arrow2d(60, 9, 20);
        }
    }
}

module air_iso_view() {
    rack_assembly(true, true, true, false, false, false,
                  platform_alpha = 0.30);
    %host_refs(0.5);
    for (sx = [-1, 1], x = host_x) fold_arrow(sx*x, dz = 112);
    for (sx = [-1, 1], x = host_x)
        color(c_air_out) translate([sx*x, mod_y0 + 103, 200]) rotate([0, 0, 90])
            linear_extrude(1.4) arrow2d(80, 7, 16);
    stage_floor(-40);
}

// vertical / horizontal section arrows in the plane x = 27
module varrow(y, z0, z1) {
    translate([28.6, y, z0]) rotate([0, -90, 0]) linear_extrude(1.5)
        arrow2d(z1 - z0, 4, 11);
}

module harrow(y, z, len) {
    translate([27.4, y, z]) rotate([90, 0, 90]) linear_extrude(1.5)
        arrow2d(len, 4, 11);
}

module air_section_view() {
    difference() {
        intersection() {
            rack_assembly(true, false, true, false, true, false);
            translate([-400, -400, -10]) cube([800, 800, 250]);
        }
        color([0.92, 0.92, 0.90]) translate([27, -400, -800]) cube([400, 800, 1200]);
    }
    color([0.10, 0.40, 1.0]) {
        varrow(0, -55, -5);
        varrow(0, 0, 12);
        varrow(0, 12, 20);
        varrow(0, 20, 150);
        harrow(0, 150, 100);
    }
    color([0.95, 0.10, 0.05]) harrow(110, 100, 90);
    stage_floor();
}

module air_view(z = platform_z1 + 6, z_b = platform_z1 + 4, label_rot = 0) {
    rack_assembly(show_refs = true, ghost = true, platform = true,
                  switches = false, hosts = true, show_cables = false,
                  base_ghost = true, caps = false, duct_caps = false,
                  platform_alpha = 0.30);
    air_overlay(z, z_b, platform_z1 + 12, label_rot);
    stage_floor(-40);
}

module platform_detail() {
    // platform turned over: clips, J tabs, hang ears and lip on top
    translate([0, 0, 300]) rotate([180, 0, 0]) {
        color(c_body) platform_all();
        platform_splice();
        color([c_body[0], c_body[1], c_body[2], 0.25]) {
            for (y = beam_y) beam_at(y);
            beam_cleats();
            posts();
        }
        for (sx = [-1, 1])
            translate([sx*post_x - clip_w/2, post_y[1] + post_w/2, 0]) clip(sx);
        // ear highlight, 0.1 proud of the moulded ears
        color([0.95, 0.55, 0.10, 0.95])
            for (sx = [-1, 1])
                translate([sx*ear_x - ear_w/2, ear_y0 - 0.1, platform_z0 - ear_hook_drop - 0.1]) {
                    translate([0, 0, 3]) cube([ear_w, ear_stem_t + 0.2, ear_hook_drop - 3 + 0.1]);
                    cube([ear_w, ear_hook_l + 0.2, 3 + 0.1]);
                }
    }
    color([1.0, 0.95, 0.45]) {
        translate([-160, -140, 78]) linear_extrude(0.8)
            text("2 L clips (orange) on the rear beam: push back 10 mm to lock", size = 7.5);
        translate([-160, -152, 78]) linear_extrude(0.8)
            text("2 hang ears (orange) hook under the front beam; 277 high, 5 deep rear notch", size = 7.5);
        translate([-160, -164, 78]) linear_extrude(0.8)
            text("front lip 30 high; adapter pockets + tie slots at the far edge", size = 7.5);
    }
    stage_floor(40);
}

module assembly_view() {
    if (detail == "base") base_under_detail();
    else if (detail == "module") module_detail();
    else if (detail == "duct") duct_detail();
    else if (detail == "caddy") caddy_detail();
    else if (detail == "corner") corner_detail();
    else if (detail == "platform") platform_detail();
    else if (detail == "top") top_view();
    else if (detail == "cable") cable_view();
    else if (detail == "air") air_view();
    else if (detail == "air_iso") air_iso_view();
    else if (detail == "air_section") air_section_view();
    else {
        rack_assembly(true);
        stage_floor();
    }
}

// ============================================================ CHECK GAUGE ==
module check_gauge() {
    difference() {
        linear_extrude(8) rrect_2d(300, 200, 10);
        translate([-70, 0, -1]) linear_extrude(10) rrect_2d(150, 53, 3);
        translate([78, 0, -1]) linear_extrude(10) rrect_2d(37, 101.4, 2);
        translate([60, -68, -1]) linear_extrude(10) square([16.4, 16.4], center = true);
        translate([105, -68, -1]) cylinder(d = 4.5, h = 10, $fn = 24);
        translate([105, -68, 3.5]) cylinder(d = 9.5, h = 5.6, $fn = 32);
        translate([-70, -88, 7.45]) linear_extrude(0.6)
            text("SPARK 150", size = 4, halign = "center", valign = "center");
        translate([78, -31, 7.45]) linear_extrude(0.6)
            text("PSU 37x101", size = 4, halign = "center", valign = "center");
        translate([60, -82, 7.45]) linear_extrude(0.6)
            text("BOSS 16.4", size = 4, halign = "center", valign = "center");
        translate([120, -82, 7.45]) linear_extrude(0.6)
            text("M4 + NUT", size = 4, halign = "center", valign = "center");
        translate([0, 88, 7.45]) linear_extrude(0.6)
            text("6X ROW", size = 6, halign = "center", valign = "center");
    }
}

// ================================================================== SELECT ==
validate();

if (part == "base") base_part();
else if (part == "base_quad_print") base_quad_print(kpart);
else if (part == "module") module_cell();
else if (part == "duct") duct();
else if (part == "duct_cap") duct_cap();
else if (part == "cap") watch_cap();
else if (part == "caddy") caddy_part(1);
else if (part == "caddy_r") translate([0, 0, caddy_tab_l]) caddy_part(1);
else if (part == "caddy_l") translate([0, 0, caddy_tab_l]) caddy_part(-1);
else if (part == "thumb_nut") thumb_nut();
else if (part == "splice_key") splice_key();
else if (part == "base_foot") base_foot();
else if (part == "corner_cap") corner_cap();
else if (part == "corner_cap_print") corner_cap_print_part();
else if (part == "post") post();
else if (part == "beam_r") beam_half();
else if (part == "beam_l") scale([-1, 1, 1]) beam_half();
else if (part == "platform_r") platform_half(1);
else if (part == "platform_l") scale([-1, 1, 1]) platform_half(-1);
else if (part == "platform_splice") platform_splice();
else if (part == "clip") clip();
else if (part == "beam_cleat") beam_cleat();
else if (part == "pad_template") pad_2d();
else if (part == "purifier") purifier_model();
else if (part == "assembly") assembly_view();
else if (part == "check") {
    report();
    echo(str("CHECK|cable_dc_len_mm|", cable_dc_len));
    echo(str("CHECK|cable_net_len_mm|", cable_net_len));
    echo(str("CHECK|cable_ac_len_mm|", cable_ac_len));
    echo(str("CHECK|cable_total_mm|", cable_dc_len + cable_net_len + cable_ac_len));
    check_gauge();
}
else assert(false, str("unknown part: ", part));
