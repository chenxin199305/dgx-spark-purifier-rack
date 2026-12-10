// ============================================================================
//  DGX Spark x6 pinwheel rack -- OpenSCAD 2025.12
//  Print parts: base_quad_print(k), module, hub, caddy, cap, hub_cap,
//  ballast_tray, corner_cap_print, base_foot, check_gauge.
//  Assembly: base, assembly, detail views.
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

module chamfer_2d(w, d, cut) {
    if (cut > 0)
        difference() {
            rrect_2d(w, d, base_outer_r);
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx*w/2, sy*d/2]) scale([sx, sy])
                    polygon([[0, -cut], [0, 0], [-cut, 0]]);
        }
    else
        rrect_2d(w, d, base_outer_r);
}

module base_2d() {
    chamfer_2d(base_w, base_d, base_cut);
}

module base_part() {
    difference() {
        union() {
            translate([0, 0, base_plate_z0]) linear_extrude(base_plate_t) base_2d();
            // raised seal land down to the pad, groove cut into its face
            linear_extrude(base_foot_h)
                difference() {
                    square([2*seal_land_out, 2*seal_land_out], center = true);
                    square([2*seal_land_in, 2*seal_land_in], center = true);
                }
            for (p = feet_xy) translate([p[0], p[1], 0]) base_foot();
        }
        // square gasket groove on the land underside
        translate([0, 0, -0.01]) linear_extrude(seal_depth + 0.01)
            difference() {
                square([2*(seal_c + seal_w/2), 2*(seal_c + seal_w/2)], center = true);
                square([2*(seal_c - seal_w/2), 2*(seal_c - seal_w/2)], center = true);
            }
        // one feed slot under every supply column + core hole
        for (k = [0:2]) rotate([0, 0, 120*k])
            translate([-slot_hole_w/2, slot_hole_y0, base_plate_z0 - 1])
                cube([slot_hole_w, slot_hole_d, base_plate_t + 2]);
        translate([-core_hole_w/2, -core_hole_w/2, base_plate_z0 - 1])
            cube([core_hole_w, core_hole_w, base_plate_t + 2]);
        // rods + underside nut counterbores
        for (p = rod_xy_all) {
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = rod_hole_d, h = base_plate_t + 2, $fn = 24);
            translate([p[0], p[1], base_plate_z0 - 0.01])
                cylinder(d = base_nut_cb_d, h = base_nut_cb_depth + 0.01, $fn = 24);
        }
        // cap pilots and caddy pilots
        for (p = cap_xy_all)
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = 3.2, h = 4.5, $fn = 16);
        for (p = caddy_screw_all)
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = caddy_pilot_d, h = caddy_pilot_depth + 0.01, $fn = 16);
        // splice-key rebates + pilots (two per inner edge)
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
module corner_cap() {
    difference() {
        union() {
            translate([-cap_flange_w, -cap_flange_w, cap_flange_z0])
                cube([cap_flange_w, cap_flange_w, cap_flange_z1 - cap_flange_z0]);
            translate([0, -cap_w, cap_bottom_z])
                cube([cap_wall_t, cap_w, cap_top_z - cap_bottom_z]);
            translate([-cap_w, 0, cap_bottom_z])
                cube([cap_w, cap_wall_t, cap_top_z - cap_bottom_z]);
            translate([0, 0, cap_bottom_z])
                cube([cap_wall_t, cap_wall_t, cap_top_z - cap_bottom_z]);
            translate([-cap_fin_t, cap_fin_y0, cap_fin_z0])
                cube([cap_fin_t, cap_fin_len, cap_fin_z1 - cap_fin_z0]);
            translate([-cap_lip_t, cap_fin_y0, cap_lip_z0])
                cube([cap_lip_t, cap_fin_len, cap_lip_z1 - cap_lip_z0]);
            translate([cap_fin_y0, -cap_fin_t, cap_fin_z0])
                cube([cap_fin_len, cap_fin_t, cap_fin_z1 - cap_fin_z0]);
            translate([cap_fin_y0, -cap_lip_t, cap_lip_z0])
                cube([cap_fin_len, cap_lip_t, cap_lip_z1 - cap_lip_z0]);
        }
        // 5 x 45 deg lead-in on the lip top, only over the free tip
        translate([-cap_lip_t + cap_lip_lead, cap_fin_y0 - 1, cap_lip_z1])
            rotate([0, -45, 0]) translate([-20, 0, 0])
                cube([20, cap_fin_len + 2, 20]);
        translate([cap_fin_y0 - 1, -cap_lip_t + cap_lip_lead, cap_lip_z1])
            rotate([45, 0, 0]) translate([0, -20, 0])
                cube([cap_fin_len + 2, 20, 20]);
        for (p = cap_screw_xy)
            translate([p[0], p[1], cap_flange_z0 - 1])
                cylinder(d = 4.4, h = cap_flange_z1 - cap_flange_z0 + 2, $fn = 16);
        translate([-cap_flange_w - 1, -cap_flange_w - 1, cap_flange_z1 - 1.5])
            cube([cap_flange_w + 2, cap_flange_w + 2, 2]);
        translate([-cap_flange_w - 1, -cap_flange_w - 1, cap_flange_z0 - 0.5])
            cube([cap_flange_w + 2, cap_flange_w + 2, 1.5]);
    }
}

module corner_cap_print_part() {
    translate([0, 0, cap_top_z]) rotate([180, 0, 0]) corner_cap();
}

module place_cap(corner) {
    if (corner == 0) translate([ cap_origin,  cap_origin, 0]) corner_cap();
    else if (corner == 1) translate([ cap_origin, -cap_origin, 0]) rotate([0,0,-90]) corner_cap();
    else if (corner == 2) translate([-cap_origin, -cap_origin, 0]) rotate([0,0,180]) corner_cap();
    else                   translate([-cap_origin,  cap_origin, 0]) rotate([0,0,90]) corner_cap();
}

module cap_screws() {
    color(c_steel)
        for (corner = [0:3], p = cap_screw_xy)
            translate([0, 0, 0]) {
                if (corner == 0)
                    translate([cap_origin, cap_origin, cap_flange_z0 - 8]) rotate([0,0,0])
                        translate([p[0], p[1], 0]) cylinder(d = 4, h = 8, $fn = 16);
                else if (corner == 1)
                    translate([cap_origin, -cap_origin, cap_flange_z0 - 8]) rotate([0,0,-90])
                        translate([p[0], p[1], 0]) cylinder(d = 4, h = 8, $fn = 16);
                else if (corner == 2)
                    translate([-cap_origin, -cap_origin, cap_flange_z0 - 8]) rotate([0,0,180])
                        translate([p[0], p[1], 0]) cylinder(d = 4, h = 8, $fn = 16);
                else
                    translate([-cap_origin, cap_origin, cap_flange_z0 - 8]) rotate([0,0,90])
                        translate([p[0], p[1], 0]) cylinder(d = 4, h = 8, $fn = 16);
            }
}

// ===================================================================== HUB ==
// Three supply columns merge into a solid Y: each runs 2 mm past the centre,
// so there is no point contact and no separate core post.
module column_2d(x0, y0, w, d, cb, cf = 0) {
    polygon([[x0, y0 + cb], [x0 + cb, y0], [x0 + w - cb, y0],
             [x0 + w, y0 + cb], [x0 + w, y0 + d - cf], [x0 + w - cf, y0 + d],
             [x0 + cf, y0 + d], [x0, y0 + d - cf]]);
}

module hub_outline_2d() {
    for (k = [0:2]) rotate([0, 0, 120*k])
        column_2d(hub_x0, plen_y0, plen_w, plen_d, hub_back_corner, hub_front_relief);
}

// Cavity stops 6 mm behind the front face: that web is the perforated plate.
module hub_inner_2d() {
    for (k = [0:2]) rotate([0, 0, 120*k])
        column_2d(hub_x0 + hub_wall_t, plen_y0 + hub_wall_t,
                  plen_w - 2*hub_wall_t, plen_d - hub_wall_t - plate_in - plate_t + 1,
                  hub_back_corner - 3, 20);
}

module hub_part() {
    difference() {
        difference() {
            translate([0, 0, base_top_z]) linear_extrude(hub_h) hub_outline_2d();
            translate([0, 0, base_top_z - 1]) linear_extrude(hub_h + 2)
                offset(delta = 0) hub_inner_2d();
        }
        // plate bosses: ends buried in the walls, front face 0.5 into the wall
        for (k = [0:2]) rotate([0, 0, 120*k])
            translate([hub_x0 + 1.3, plen_r1 - plate_in - plate_t + 0.5,
                       base_top_z])
                cube([plen_w - 2.6, plate_t + 1.2, hub_h]);
        // two recessed front windows per column
        for (k = [0:2]) rotate([0, 0, 120*k])
            for (x = win_x)
                translate([x, plen_r1 - hub_wall_t, win_z0])
                    cube([win_w, hub_wall_t + 1, win_z1 - win_z0]);
        // perforations through the front web, 26 %
        for (k = [0:2]) rotate([0, 0, 120*k])
            for (xc = win_cx, ix = [0 : plate_hole_nx-1], iz = [0 : plate_hole_nz-1])
                translate([xc + 0.3 + (ix - (plate_hole_nx-1)/2)*plate_hole_pitch,
                           plen_r1 - plate_in - plate_t - 2.5,
                           win_z0 + plate_hole_z0 + iz*plate_hole_zpitch])
                    rotate([-90, 0, 0]) cylinder(d = plate_hole_d, h = plate_in + plate_t + 4, $fn = 16);
        // cap and tray pilots
        for (p = hub_pilot_xy)
            translate([p[0], p[1], cap_z0 - 4])
                cylinder(d = 3.2, h = 4.2, $fn = 12);
    }
}

// ================================================================== MODULE ==
module module_cell() {
    difference() {
        union() {
            translate([0, 0, 0]) cube([3, arm_d, arm_h]);
            translate([arm_w - 3, 0, 0]) cube([3, arm_d, arm_h]);
            translate([0, 0, 0]) cube([arm_w, arm_d, tray_t]);
            // rear rod pillars
            translate([pillar_in_x0, pillar_y0, 0])
                cube([pillar_in_x1 - pillar_in_x0, pillar_y1 - pillar_y0, arm_h]);
            translate([pillar_x0, pillar_y0, 0])
                cube([pillar_x1 - pillar_x0, pillar_y1 - pillar_y0, arm_h]);
        }
        for (x = [slot0_x, slot1_x])
            translate([x, 0, tray_t - 0.1])
                cube([slot_w, arm_d, arm_h - tray_t + 0.1]);
        // rear-outer plan chamfers, 0.1 proud of the side and tip faces
        translate([0, arm_d - arm_corner, -0.1])
            linear_extrude(arm_h + 0.2)
                polygon([[-0.1, -0.1], [arm_corner + 0.1, arm_corner + 0.1],
                         [-0.1, arm_corner + 0.1]]);
        translate([arm_w - arm_corner, arm_d - arm_corner, -0.1])
            linear_extrude(arm_h + 0.2)
                polygon([[arm_corner + 0.1, -0.1],
                         [arm_corner + 0.1, arm_corner + 0.1],
                         [-0.1, arm_corner + 0.1]]);
        // rod holes
        for (p = rod_boss_local)
            translate([p[0], p[1], -0.1])
                cylinder(d = rod_hole_d, h = arm_h + 0.2, $fn = 16);
        // rear label
        translate([arm_w/2, arm_d + 0.6, 100])
            rotate([90, 0, 0])
                linear_extrude(0.6)
                    text("DGX x2", size = 5, halign = "center", valign = "center");
    }
}

// ===================================================================== CAP ==
// Rear strip only: the front 90 mm stays open so hosts lift straight out.
module cap_2d() {
    polygon([[pillar_in_x0, cap_y0], [pillar_x1, cap_y0],
             [pillar_x1, cap_y1 - cap_corner], [pillar_x1 - cap_corner, cap_y1],
             [pillar_in_x0 + cap_corner, cap_y1], [pillar_in_x0, cap_y1 - cap_corner]]);
}

module cap_part() {
    difference() {
        hull() {
            linear_extrude(0.01) cap_2d();
            translate([0, 0, cap_h - 0.01]) linear_extrude(0.01)
                offset(-cap_chamfer) cap_2d();
        }
        for (p = rod_boss_local) {
            translate([p[0], p[1], -1]) cylinder(d = rod_hole_d, h = cap_h + 2, $fn = 16);
            translate([p[0], p[1], cap_h - acorn_recess_depth])
                cylinder(d = acorn_recess_d, h = acorn_recess_depth + 1, $fn = 24);
        }
        translate([arm_w/2, (cap_y0 + cap_y1)/2, cap_h - 0.55])
            linear_extrude(0.65)
                text(cap_label, size = 5, halign = "center", valign = "center");
    }
}

// =================================================================== CADDY ==
module caddy_part() {
    difference() {
        union() {
            translate([0, 0, 0]) cube([caddy_w, caddy_d, caddy_h]);
            // moulded cable hook on the outer wall, one per level
            for (z = caddy_hook_z)
                translate([caddy_w/2 - caddy_hook_w/2, caddy_d - 0.1,
                           z - caddy_hook_t/2])
                    cube([caddy_hook_w, caddy_hook_len + 0.1, caddy_hook_t]);
        }
        // two stacked upright PSU slots, open top
        for (z = caddy_slot_z)
            translate([caddy_end_wall, caddy_wall, z])
                cube([caddy_slot_d, caddy_slot_w, caddy_slot_h + 1]);
        // cable pass at both ends of both levels: floor, shelf and rim
        for (x = [-0.1, caddy_w - caddy_end_wall - 0.05], y = [caddy_d/2 - 8])
            for (z = [[-0.1, caddy_floor_t + 0.2],
                      [caddy_slot_z[1] - 0.1, caddy_shelf_t + 0.3],
                      [caddy_h - caddy_notch_h, caddy_notch_h + 0.2]])
                translate([x, y, z[0]])
                    cube([caddy_end_wall + 0.15, caddy_notch_w, z[1]]);
        // vents: long walls, one band per level
        for (z = caddy_vent_z, x = [24, 56, 88]) {
            vent_y(x, -0.2, caddy_wall + 0.2, z, z + caddy_vent_h, caddy_vent_w);
            vent_y(x, caddy_d - caddy_wall - 0.2, caddy_d + 0.2,
                   z, z + caddy_vent_h, caddy_vent_w);
        }
        // vents: end walls
        for (z = caddy_vent_z, y = [16, 33]) {
            vent_x(y, -0.2, caddy_end_wall + 0.2, z, z + caddy_vent_h, caddy_vent_w);
            vent_x(y, caddy_w - caddy_end_wall - 0.2, caddy_w + 0.2,
                   z, z + caddy_vent_h, caddy_vent_w);
        }
        // cable bore through each hook
        for (z = caddy_hook_z)
            translate([caddy_w/2, caddy_d + caddy_hook_len - 5, z - 10])
                cylinder(d = caddy_hook_hole, h = 20, $fn = 20);
        // floor screws, countersunk
        for (p = caddy_screw_xy) {
            translate([p[0], p[1], -1]) cylinder(d = 4.4, h = caddy_floor_t + 2, $fn = 12);
            translate([p[0], p[1], caddy_floor_t - 2.2])
                cylinder(d1 = 4.4, d2 = 8, h = 2.2, $fn = 16);
        }
    }
}

// Caddy local x = tangential width, local y = radial depth.  Corner k sits in
// the concave corner 60 deg after arm k (bearings 60/180/300).
module caddy_at(k = 0) {
    rotate([0, 0, 30 + 120*k])
        translate([caddy_x0, caddy_w/2]) rotate([0, 0, -90]) children();
}

module caddy_psu_local(alpha = 0.9) {
    color([c_psu[0], c_psu[1], c_psu[2], alpha])
        for (z = caddy_slot_z, y = caddy_wall + 0.5)
            translate([caddy_end_wall + 1, y + 2*eps, caddy_z0 + z + 2*eps])
                cube([psu_w, psu_t, psu_h]);
}

module caddy_feet() {
    for (i = [0:3]) translate([-45 + 30*i, 0, 0]) {
        cylinder(d1 = 18, d2 = 20, h = 1.5, $fn = 32);
        translate([0, 0, 1.5]) cylinder(d = 20, h = 8.5, $fn = 32);
    }
}

// ============================================================= SPLICE KEY ==
module splice_key() {
    difference() {
        translate([-19.5, -29.5, 0]) cube([39, 59, 4]);
        for (x = [-8, 8], y = [-18, 18]) {
            translate([x, y, -1]) cylinder(d = 4.4, h = 6, $fn = 12);
            translate([x, y, 4 - 2.1]) cylinder(d = 8, h = 2.2, $fn = 16);
        }
    }
}

// =============================================================== HUB CAP ====
module hub_cap() {
    difference() {
        linear_extrude(hub_cap_t) hub_outline_2d();
        for (p = hub_pilot_xy)
            translate([p[0], p[1], -1]) cylinder(d = 4.4, h = hub_cap_t + 2, $fn = 12);
        translate([0, 0, hub_cap_t - 0.5])
            linear_extrude(0.6) text(hub_cap_label, size = 5, halign = "center", valign = "center");
    }
}

module hub_cap_print_part() {
    translate([0, 0, hub_cap_t]) rotate([180, 0, 0]) hub_cap();
}

// ============================================================= BALLAST TRAY
module ballast_tray() {
    difference() {
        union() {
            translate([0, 0, tray_h - 5]) linear_extrude(5) rrect_2d(tray_w, tray_d, 5);
            difference() {
                linear_extrude(tray_h - 5) rrect_2d(tray_w, tray_d, 5);
                translate([0, 0, -0.1]) linear_extrude(tray_h - 5 + 0.2)
                    rrect_2d(tray_w - 2*tray_wall, tray_d - 2*tray_wall, 3);
            }
        }
        for (p = hub_pilot_xy) {
            translate([p[0], p[1], -1]) cylinder(d = 3.4, h = 6, $fn = 12);
            translate([p[0], p[1], 3.4]) cylinder(d = 7.5, h = 2.2, $fn = 16);
        }
        translate([0, 0, tray_h - 5.5])
            linear_extrude(0.6) text(tray_label, size = 6, halign = "center", valign = "center");
    }
}

// ================================================================== EXTRA ===
module acorn_nut() {
    color(c_dark) {
        cylinder(d = acorn_d, h = 4.5, $fn = 24);
        translate([0, 0, 4.5]) scale([1, 1, 0.7]) sphere(d = acorn_d, $fn = 24);
    }
}

module rods(z0 = rod_z_bottom, z1 = rod_z_top) {
    color(c_steel)
        for (p = rod_xy_all)
            translate([p[0], p[1], z0]) cylinder(d = rod_d, h = z1 - z0, $fn = 16);
}

module purifier_ref() {
    color(c_ref)
        translate([-purifier_w/2, -purifier_d/2, -purifier_ref_h])
            cube([purifier_w, purifier_d, purifier_ref_h]);
}

module purifier_model() {
    body_top = -purifier_top_t;
    body_bottom = -purifier_h;
    color(c_purifier) {
        translate([0, 0, body_bottom]) linear_extrude(body_top - body_bottom)
            rrect_2d(purifier_w, purifier_d, purifier_corner_r);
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

module spark_refs(alpha = c_spark[3]) {
    color([c_spark[0], c_spark[1], c_spark[2], alpha])
        for (k = [0:2]) rotate([0, 0, 120*k])
            for (x = [slot0_x + 2 + arm_shift, slot1_x + 2 + arm_shift])
                translate([x, hub_face + 2*eps, spark_z0 + 2*eps])
                    cube([spark_w, spark_d, spark_h]);
}

module psu_refs(alpha = 0.9) {
    for (k = [0:2]) caddy_at(k) caddy_psu_local(alpha);
}

module plate_part(alpha = 0.85) {
    color([c_pad[0], c_pad[1], c_pad[2], alpha])
        translate([0, 0, -pad_t]) linear_extrude(pad_t)
            difference() {
                chamfer_2d(plate_w, plate_d, pad_cut);
                square([pad_window, pad_window], center = true);
                for (sx = [-1, 1], sy = [-1, 1]) {
                    translate([sx > 0 ? base_w/2 - pad_notch_w : -base_w/2,
                               sy > 0 ? base_w/2 - pad_notch_len : -base_w/2])
                        square([pad_notch_w, pad_notch_len]);
                    translate([sx > 0 ? base_w/2 - pad_notch_len : -base_w/2,
                               sy > 0 ? base_w/2 - pad_notch_w : -base_w/2])
                        square([pad_notch_len, pad_notch_w]);
                }
            }
}

module arrow2d(len) {
    polygon([[0, -4], [len - 18, -4], [len - 18, -11], [len, 0],
             [len - 18, 11], [len - 18, 4], [0, 4]]);
}

module air_overlay(z = tray_z0 + tray_h + 4) {
    for (k = [0:2]) rotate([0, 0, 120*k])
        for (x = [slot0_x + 2 + spark_w/2 + arm_shift, slot1_x + 2 + spark_w/2 + arm_shift]) {
            // blue: column centre, through the front window, into the bay
            color(c_air_in)
                translate([x, plen_y0 + 14, z]) rotate([0, 0, 90])
                    linear_extrude(1.2) arrow2d(60);
            // red: bay middle to well past the open tip
            color(c_air_out)
                translate([x, 120, z]) rotate([0, 0, 90])
                    linear_extrude(1.2) arrow2d(110);
        }
    color(c_air_in) translate([-240, -252, z]) linear_extrude(1.0)
        text("IN  filtered air -> each host front", size = 11, halign = "left");
    color(c_air_out) translate([-240, -268, z]) linear_extrude(1.0)
        text("OUT  rear tip exhaust", size = 11, halign = "left");
    color(c_dark) translate([-240, -284, z]) linear_extrude(1.0)
        text("centre = 3 supply columns; ballast + hub cover omitted", size = 9, halign = "left");
}

module stage_floor(z = -purifier_h - 34) {
    color(c_stage)
        translate([-350, -350, z]) cube([700, 700, 1]);
}

// ================================================================ ASSEMBLY ==
module splice_keys() {
    color([0.78, 0.62, 0.35])
        for (k = [0:3], c = [85, 145]) {
            rotate([0, 0, 90*k]) translate([0, c, base_top_z - 4.02]) splice_key();
            rotate([0, 0, 90*k]) translate([c, 0, base_top_z - 4.02]) rotate([0, 0, 90]) splice_key();
        }
}

module rack_assembly(show_refs = true, ghost = false, ballast = true) {
    if (show_refs) plate_part();
    color(c_body) base_part();
    splice_keys();
    for (corner = [0:3]) color(c_body) place_cap(corner);
    cap_screws();

    color(c_body) hub_part();
    if (ballast)
        color([c_body[0], c_body[1], c_body[2], ghost ? 0.25 : 1])
            translate([0, 0, cap_z0 + eps]) hub_cap();

    for (k = [0:2]) rotate([0, 0, 120*k]) {
        color(c_body) translate([arm_shift, hub_face + eps, base_top_z + eps]) module_cell();
        color(c_body) translate([arm_shift, hub_face + eps, cap_z0 + eps]) cap_part();
    }
    for (k = [0:2])
        caddy_at(k) color(c_body) translate([0, 0, caddy_z0 + eps]) caddy_part();

    rods();
    for (p = rod_xy_all)
        translate([p[0], p[1], cap_z0 + cap_h - acorn_recess_depth + washer_t + eps])
            acorn_nut();

    if (show_refs) {
        purifier_model();
        spark_refs(ghost ? 0.2 : c_spark[3]);
        psu_refs();
        if (ballast) {
            color([c_body[0], c_body[1], c_body[2], ghost ? 0.25 : 1])
                translate([0, 0, tray_z0 + eps]) ballast_tray();
            color([0.35, 0.36, 0.38, ghost ? 0.25 : 1])
                for (i = [0:tray_bar_n-1])
                    translate([-65, -65, tray_z0 + tray_h + i*18]) cube([130, 130, 18]);
        }
    }
}

module module_detail() {
    color(c_body) module_cell();
    color(c_spark)
        for (x = [slot0_x + 2, slot1_x + 2])
            translate([x, 2*eps, spark_z0 + 3*eps]) cube([spark_w, spark_d, spark_h]);
    rods(rod_z_bottom, rod_z_top);
    stage_floor(-40);
}

module caddy_detail() {
    color(c_body) base_part();
    caddy_at(0) color(c_body) translate([0, 0, caddy_z0 + eps]) caddy_part();
    caddy_at(0) caddy_psu_local(1.0);
    color(c_body) translate([0, 0, cap_z0 + eps]) hub_part();
    color(c_body) translate([0, 0, cap_z0 + eps]) hub_cap();
    color(c_body) translate([0, 0, tray_z0 + eps]) ballast_tray();
    purifier_ref();
    stage_floor(-40);
}

module hub_detail() {
    color(c_body) hub_part();
    color([c_body[0], c_body[1], c_body[2], 0.3])
        translate([0, 0, cap_z0 + eps]) hub_cap();
    color([c_body[0], c_body[1], c_body[2], 0.3])
        translate([0, 0, tray_z0 + eps]) ballast_tray();
    rods(16, rod_z_top);
    stage_floor(-40);
}

// Corner 3/4 close-up: purifier corner, cap lips under the top edge, pad slot
// and the two M4 above.  One wall is sectioned at x = 176 so the lips show.
module corner_detail() {
    difference() {
        intersection() {
            union() {
                plate_part(0.55);
                color(c_body) base_part();
                color([0.90, 0.48, 0.12]) place_cap(0);
                cap_screws();
                intersection() {
                    purifier_model();
                    translate([85, 85, -40]) cube([90, 90, 80]);
                }
            }
            translate([100, 108, -32]) cube([90, 82, 57]);
        }
        color([0.96, 0.96, 0.94]) translate([170, 108, -32]) cube([90, 82, 57]);
    }
}

module base_under_detail() {
    // flipped underside: 208 ring groove, feed slots, core hole, rod holes.
    // The 5 x 5 foam sits 3 mm in the groove and stands 2 mm proud.
    color([0.55, 0.55, 0.55])
        translate([0, 0, 40 - seal_depth - eps]) linear_extrude(foam_t)
            difference() {
                square([2*(seal_c + foam_w/2), 2*(seal_c + foam_w/2)], center = true);
                square([2*(seal_c - foam_w/2), 2*(seal_c - foam_w/2)], center = true);
            }
    color(c_ref)
        translate([-purifier_w/2, -purifier_d/2, 52])
            cube([purifier_w, purifier_d, purifier_ref_h]);
    translate([0, 0, 40]) rotate([180, 0, 0]) color(c_body) base_part();
}

module purifier_outline() {
    color([1.0, 0.98, 0.55])
        translate([0, 0, base_top_z + 0.4]) linear_extrude(0.5)
            difference() {
                square([purifier_w + 6, purifier_d + 6], center = true);
                square([purifier_w, purifier_d], center = true);
            }
}

module top_view() {
    rack_assembly(true);
    purifier_outline();
    stage_floor();
}

module air_view(z = tray_z0 + tray_h + 4) {
    rack_assembly(true, true, false);
    air_overlay(z);
    stage_floor(-40);
}

module assembly_view() {
    if (detail == "base") base_under_detail();
    else if (detail == "module") module_detail();
    else if (detail == "caddy") caddy_detail();
    else if (detail == "hub") hub_detail();
    else if (detail == "air") air_view();
    else if (detail == "air_iso") air_view(win_z0 + 75);
    else if (detail == "corner") corner_detail();
    else if (detail == "top") top_view();
    else {
        rack_assembly(true);
        stage_floor();
    }
}

// ============================================================ CHECK GAUGE ==
module check_gauge() {
    difference() {
        linear_extrude(8) rrect_2d(300, 200, 10);
        translate([-70, 0, -1]) linear_extrude(10) rrect_2d(153, 53.5, 3);
        translate([78, 0, -1]) linear_extrude(10) rrect_2d(38, 101.4, 2);
        translate([60, -68, -1]) linear_extrude(10) square([16.4, 16.4], center = true);
        translate([105, -68, -1]) cylinder(d = 4.5, h = 10, $fn = 24);
        translate([105, -68, 3.5]) cylinder(d = 9.5, h = 5.6, $fn = 32);
        translate([-70, -88, 7.45]) linear_extrude(0.6)
            text("SPARK 153", size = 4, halign = "center", valign = "center");
        translate([78, -31, 7.45]) linear_extrude(0.6)
            text("PSU 38x101", size = 4, halign = "center", valign = "center");
        translate([60, -82, 7.45]) linear_extrude(0.6)
            text("BOSS 16.4", size = 4, halign = "center", valign = "center");
        translate([120, -82, 7.45]) linear_extrude(0.6)
            text("M4 + NUT", size = 4, halign = "center", valign = "center");
        translate([0, 88, 7.45]) linear_extrude(0.6)
            text("6X C3", size = 6, halign = "center", valign = "center");
    }
}

// ================================================================== SELECT ==
validate();

if (part == "base") base_part();
else if (part == "base_quad_print") base_quad_print(kpart);
else if (part == "module") module_cell();
else if (part == "hub") hub_part();
else if (part == "caddy") caddy_part();
else if (part == "splice_key") splice_key();
else if (part == "base_foot") base_foot();
else if (part == "cap") cap_part();
else if (part == "hub_cap") hub_cap();
else if (part == "hub_cap_print") hub_cap_print_part();
else if (part == "purifier") purifier_model();
else if (part == "corner_cap") corner_cap();
else if (part == "corner_cap_print") corner_cap_print_part();
else if (part == "ballast_tray") ballast_tray();
else if (part == "assembly") assembly_view();
else if (part == "check") { report(); check_gauge(); }
else assert(false, str("unknown part: ", part));
