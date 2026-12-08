// ============================================================================
//  DGX Spark x4 front-to-back airflow rack -- OpenSCAD 2025.12
//  Print parts: base_print, module, cap, caddy, caddy_feet, caddy_lid_print,
//  clamp_print x3, clamp_caddy_print x1, clip x4.
//  Assembly parts: base, caddy_lid, clamp, clamp_caddy, assembly, check.
// ============================================================================
include <params.scad>

part   = "assembly";
detail = "none";
stage  = false;

$fa = 5;
$fs = 0.6;

// ------------------------------------------------------------------ colours -
c_body  = [0.20, 0.30, 0.38];
c_clip  = [0.90, 0.48, 0.12];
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

eps = 0.02;

// ------------------------------------------------------------------ helpers -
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
module base_part() {
    difference() {
        union() {
            translate([0, 0, base_plate_z0])
                linear_extrude(base_plate_t)
                    rrect_2d(base_w, base_d, base_corner_r);
            for (p = base_feet)
                translate([p[0], p[1], 0]) {
                    cylinder(d1 = base_foot_d - 4, d2 = base_foot_d,
                             h = 1.5, $fn = 48);
                    translate([0, 0, 1.5])
                        cylinder(d = base_foot_d,
                                 h = base_foot_h - 1.5 + 0.1, $fn = 48);
                }
        }

        // 6 x 6 airflow grid + three plenum feed holes
        for (p = base_all_holes)
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = base_hole_d, h = base_plate_t + 2, $fn = 64);

        // M4 rods and underside nut counterbores
        for (p = rod_xy_all) {
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = rod_hole_d, h = base_plate_t + 2, $fn = 24);
            translate([p[0], p[1], base_plate_z0 - 0.01])
                cylinder(d = base_nut_cb_d,
                         h = base_nut_cb_depth + 0.01, $fn = 32);
        }

        // M4 corner-cap pilots (2 per cap) and caddy pilots (2)
        for (sx = [-1, 1], sy = [-1, 1], p = cap_screw_xy)
            translate([sx*(cap_origin + p[0]), sy*(cap_origin + p[1]),
                       base_plate_z0 - 1])
                cylinder(d = 3.2, h = 4.5, $fn = 16);
        // side-caddy arm pilots (4 per side)
        for (p = side_arm_screw_xy)
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = side_pilot_d, h = side_pilot_depth + 0.01, $fn = 16);
        // caddy inner-arm M4 pilots (2 per caddy; outer arms cantilever)
        for (x = [-5, 5], y = caddy_base_screw_y)
            translate([x, y, base_plate_z0 - 1])
                cylinder(d = 3.2, h = 4.5, $fn = 16);
        for (x = caddy_base_screw_x, y = caddy_base_screw_y)
            translate([x, y, base_plate_z0 - 1])
                cylinder(d = 3.2, h = 4.5, $fn = 16);
    }
}

// Print orientation: smooth top face on the bed, feet up, side pilots horizontal.
module base_print_part() {
    translate([0, 0, base_top_z]) rotate([180, 0, 0]) base_part();
}

// ================================================================ CORNER CAP =
// Local origin = cap wall inner face (2 mm outside the purifier corner).
// The X/Y walls sit outside the corner; two fins + under-edge lips clip inside.
module corner_cap() {
    difference() {
        union() {
            // top flange screwed under the base corner
            translate([-cap_flange_w, -cap_flange_w, cap_flange_z0])
                cube([cap_flange_w, cap_flange_w,
                      cap_flange_z1 - cap_flange_z0]);
            // two outside corner walls
            translate([0, -cap_w, cap_bottom_z])
                cube([cap_wall_t, cap_w, cap_top_z - cap_bottom_z]);
            translate([-cap_w, 0, cap_bottom_z])
                cube([cap_w, cap_wall_t, cap_top_z - cap_bottom_z]);
            // solid corner post (the two walls only meet at a line)
            translate([0, 0, cap_bottom_z])
                cube([cap_wall_t, cap_wall_t, cap_top_z - cap_bottom_z]);
            // flexible fins + under-edge lips
            translate([-cap_fin_t, cap_fin_y0, cap_fin_z0])
                cube([cap_fin_t, cap_fin_len, cap_fin_z1 - cap_fin_z0]);
            translate([-cap_lip_t, cap_fin_y0, cap_lip_z0])
                cube([cap_lip_t, cap_fin_len, cap_lip_z1 - cap_lip_z0]);
            translate([cap_fin_y0, -cap_fin_t, cap_fin_z0])
                cube([cap_fin_len, cap_fin_t, cap_fin_z1 - cap_fin_z0]);
            translate([cap_fin_y0, -cap_lip_t, cap_lip_z0])
                cube([cap_fin_len, cap_lip_t, cap_lip_z1 - cap_lip_z0]);
        }
        // two M4 holes through the flange
        for (p = cap_screw_xy)
            translate([p[0], p[1], cap_flange_z0 - 1])
                cylinder(d = 4.4, h = cap_flange_z1 - cap_flange_z0 + 2, $fn = 16);
        // 1.5 mm chamfers on the flange outer edges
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
    // The cap is chiral; FR/BL need the opposite rotations, FL is 180.
    if (corner == 0) translate([ cap_origin,  cap_origin, 0]) corner_cap();
    else if (corner == 1) translate([ cap_origin, -cap_origin, 0]) rotate([0,0,-90]) corner_cap();
    else if (corner == 2) translate([-cap_origin, -cap_origin, 0]) rotate([0,0,180]) corner_cap();
    else                   translate([-cap_origin,  cap_origin, 0]) rotate([0,0,90]) corner_cap();
}

module cap_screws() {
    color(c_steel)
        for (corner = [0:3], p = cap_screw_xy) {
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

// ================================================================== MODULE ==
// One vertical 4-slot wind-tunnel module.  Hosts stand side by side, front
// faces the perforated plate, rear ports face the open back.
module module_cell() {
    difference() {
        union() {
            translate([-115, -89, 0]) cube([3, 174, module_h]);
            translate([112, -89, 0]) cube([3, 174, module_h]);
            translate([-115, -89, 0]) cube([230, 3, module_h]);
            // distribution plate with plenum behind
            translate([-112, -69, 0]) cube([224, 4, module_h]);
            // bottom shelf
            translate([-115, -65, 0]) cube([230, 150, 5]);
            // corner bosses for the rods
            for (p = rod_boss_local)
                translate([p[0] - 8, p[1] - 8, 0])
                    cube([16, 16, module_h]);
        }
        // four vertical host slots
        for (cx = host_slot_cx)
            translate([cx - host_slot_w/2, -65, 4.9])
                cube([host_slot_w, 150, module_h - 4.9]);
        // plate perforations, 7 x 10 per slot
        for (cx = host_slot_cx, ix = [0:6], iz = [0:9])
            translate([cx - 24 + ix*8, -70, 6 + iz*12])
                rotate([-90, 0, 0])
                    cylinder(d = 5, h = 6, $fn = 16);
        // four front windows so the host faces stay visible
        for (cx = host_slot_cx)
            translate([cx - 25.25, -89.1, 5])
                cube([50.5, 3.2, 150]);
        // front label on the distribution plate
        translate([0, -69.1, 80])
            rotate([-90, 0, 0])
                linear_extrude(0.7)
                    text("DGX SPARK x4", size = 6,
                         halign = "center", valign = "center");
        // rod holes
        for (p = rod_boss_local)
            translate([p[0], p[1], -0.1])
                cylinder(d = rod_hole_d, h = module_h + 0.2, $fn = 16);
    }
}

// ===================================================================== CAP ==
module cap_part() {
    difference() {
        hull() {
            linear_extrude(0.01) square([tower_w, tower_d], center = true);
            translate([0, 0, cap_h - 0.01])
                linear_extrude(0.01)
                    square([tower_w - 2*cap_chamfer, tower_d - 2*cap_chamfer],
                           center = true);
        }
        for (p = rod_xy_local) {
            translate([p[0], p[1], -1])
                cylinder(d = rod_hole_d, h = cap_h + 2, $fn = 16);
            translate([p[0], p[1], cap_h - acorn_recess_depth])
                cylinder(d = acorn_recess_d, h = acorn_recess_depth + 1, $fn = 24);
        }
        translate([0, 0, cap_h - 0.55])
            linear_extrude(0.65)
                text(cap_label, size = 6, halign = "center", valign = "center");
    }
}

// =================================================================== CADDY ==
// The caddy sits on the tower cap with four underside arms screwed down
// through the base at the four corners.
module caddy_part() {
    difference() {
        union() {
            // four mounting arms (front short, rear long)
            for (sx = [-1, 1]) {
                translate([sx > 0 ? 108 : -134, -139, -5])
                    cube([26, 39, 5]);
                translate([sx > 0 ? 108 : -134, 35, -5])
                    cube([26, 67, 5]);
            }
            // body
            translate([0, 0, 0])
                linear_extrude(caddy_body_h)
                    rrect_2d(caddy_w, caddy_d, caddy_corner_r);
        }
        // four flat PSU slots
        for (cx = slot_cx, cy = slot_cy_local)
            translate([cx, cy, caddy_floor_z1 - cap_z0 + 0.0])
                linear_extrude(caddy_body_h - caddy_floor_z1 + cap_z0 + 1)
                    rrect_2d(slot_w, slot_d, slot_corner_r);
        // left-wall cable notches
        for (y = slot_cy_local)
            translate([-caddy_w/2 - 0.1, y - cable_notch_w/2, -0.1])
                cube([10.2, cable_notch_w, cable_notch_d + 0.1]);
        // right/end vents
        for (y = [-80, 0, 80])
            vent_x(y, caddy_w/2 - 0.2, caddy_w/2 + 0.2,
                   caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
        for (x = [-30, 0, 30]) {
            vent_y(x, -caddy_d/2 - 0.2, -caddy_d/2 + 0.2,
                   caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
            vent_y(x, caddy_d/2 - 0.2, caddy_d/2 + 0.2,
                   caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
        }
        // lid pilots
        for (x = lid_screw_x, y = lid_screw_y)
            translate([x, y, caddy_body_h - caddy_pilot_depth])
                cylinder(d = caddy_pilot_d, h = caddy_pilot_depth + 1, $fn = 16);
        // foot marks on the top
        for (p = caddy_feet_local)
            translate([p[0], p[1], caddy_body_h - 0.7])
                cylinder(d = caddy_foot_d + 0.5, h = 0.7, $fn = 32);
        // M4 arm holes through the arms
        for (x = caddy_base_screw_x, y = caddy_base_screw_y)
            translate([x, y, -5.1])
                cylinder(d = 4.4, h = 5.2, $fn = 16);
        // rod pass-through holes (caddy sits on the cap, rods continue through)
        // also cut the front arms, which contain the front rods
        for (x = [-112, 112], y = [-82, 82])
            translate([x, y, -5.1])
                cylinder(d = rod_hole_d, h = caddy_body_h + 5.2 + 1, $fn = 16);
    }
}

module caddy_foot() {
    cylinder(d1 = caddy_foot_d - 2, d2 = caddy_foot_d, h = 1.5, $fn = 32);
    translate([0, 0, 1.5])
        cylinder(d = caddy_foot_d, h = caddy_foot_h - 1.5, $fn = 32);
}

// ============================================================= SIDE CADDY ==
// Local origin = bottom centre.  Four upright PSU slots, open top, cable
// notches over each PSU, vents in every wall and divider.  Two inboard arms
// are screwed down into the base; the left rack uses the same part rotated
// 180 deg about Z.
module side_caddy() {
    difference() {
        union() {
            linear_extrude(side_caddy_h)
                rrect_2d(side_caddy_w, side_caddy_d, 5);
            for (y = side_arm_y) {
                translate([side_arm_x0, y - side_arm_w/2, 0])
                    cube([side_arm_x1 - side_arm_x0, side_arm_w, side_arm_t]);
                // gusset under the arm root
                translate([side_arm_x1 - 18, y - 1.5, 0])
                    linear_extrude(side_arm_t)
                        polygon([[0,0],[18,0],[18,20]]);
            }
        }
        // upright PSU slots, open top
        for (cx = side_slot_cx)
            translate([cx - side_slot_w/2, -side_slot_d/2, side_floor_t])
                cube([side_slot_w, side_slot_d, side_slot_h + 1]);
        // cable notches over every PSU, both long walls
        for (cx = side_slot_cx, sy = [-1, 1])
            translate([cx - side_notch_w/2,
                       sy > 0 ? side_caddy_d/2 - side_end_wall_t - 0.1
                              : -side_caddy_d/2 - 0.2,
                       side_caddy_h - side_notch_h])
                cube([side_notch_w, side_end_wall_t + 0.3, side_notch_h + 1]);
        // cable exits in the floor at both ends of every slot
        for (cx = side_slot_cx, sx = [-1, 1])
            translate([cx - side_notch_w/2,
                       sx > 0 ? side_slot_d/2 - 8.1 : -side_slot_d/2 - 0.1,
                       -0.1])
                cube([side_notch_w, 8.2, side_floor_t + 0.1]);
        // vents: long walls
        for (cx = side_slot_cx, z = side_vent_z) {
            vent_y(cx, -side_caddy_d/2 - 0.2, -side_slot_d/2 + 0.1,
                   z, z + side_vent_h, side_vent_w);
            vent_y(cx, side_slot_d/2 - 0.1, side_caddy_d/2 + 0.2,
                   z, z + side_vent_h, side_vent_w);
        }
        // vents: end walls
        for (y = [-25, 0, 25], z = side_vent_z) {
            vent_x(y, -side_caddy_w/2 - 0.2, -side_caddy_w/2 + side_wall_t + 0.3,
                   z, z + side_vent_h, side_vent_w);
            vent_x(y, side_caddy_w/2 - side_wall_t - 0.3, side_caddy_w/2 + 0.2,
                   z, z + side_vent_h, side_vent_w);
        }
        // vents through the three dividers
        for (x = [-39, 0, 39], z = [24, 68])
            translate([x, 0, z]) rotate([0, 90, 0])
                cylinder(d = 6, h = divider_t + 2, $fn = 16, center = true);
        // arm screws + head counterbores
        for (x = side_arm_screw_x, y = side_arm_screw_y) {
            translate([x, y, -1])
                cylinder(d = 4.4, h = side_arm_t + 2, $fn = 16);
            translate([x, y, side_arm_t - 2.1])
                cylinder(d = 8, h = 2.2, $fn = 24);
        }
    }
}

module side_psus(s = 1, alpha = 0.9) {
    color([c_psu[0], c_psu[1], c_psu[2], alpha])
        for (x = side_slot_cx)
            translate([s*(side_caddy_cx + x) - psu_t/2, -psu_d/2, psu_z0 + 2*eps])
                cube([psu_t, psu_d, psu_h]);
}

module caddy_feet_print() {
    for (i = [0 : 3]) translate([-45 + 30*i, 0, 0]) caddy_foot();
}

// =============================================================== CADDY LID ==
module caddy_lid() {
    difference() {
        union() {
            translate([0, 0, lid_lip_h])
                linear_extrude(lid_t)
                    rrect_2d(lid_w, lid_d, lid_corner_r);
            difference() {
                linear_extrude(lid_lip_h + 0.02)
                    rrect_2d(lid_lip_w, lid_lip_d, 6);
                translate([0, 0, -0.1])
                    linear_extrude(lid_lip_h + 0.3)
                        rrect_2d(lid_lip_w - 2*lid_lip_wall,
                                 lid_lip_d - 2*lid_lip_wall, 4);
            }
        }
        for (x = ac_slot_x, y = ac_slot_y)
            translate([x - ac_slot_w/2, y - ac_slot_d/2, -1])
                cube([ac_slot_w, ac_slot_d, lid_t + lid_lip_h + 2]);
        for (x = lid_screw_x, y = lid_screw_y)
            translate([x, y, -1])
                cylinder(d = lid_screw_d, h = lid_t + lid_lip_h + 2, $fn = 16);
        for (x = [-112, 112], y = [-82, 82])
            translate([x, y, -1])
                cylinder(d = rod_hole_d, h = lid_t + lid_lip_h + 2, $fn = 16);
        translate([0, 0, lid_lip_h + lid_t - 0.5])
            linear_extrude(0.6)
                text(lid_label, size = 5, halign = "center", valign = "center");
    }
}

module caddy_lid_print_part() {
    translate([0, 0, lid_t + lid_lip_h]) rotate([180, 0, 0]) caddy_lid();
}

// =============================================================== BALLAST TRAY
module ballast_tray() {
    difference() {
        union() {
            translate([0, 0, tray_h - 5])
                linear_extrude(5)
                    rrect_2d(tray_w, tray_d, 5);
            difference() {
                linear_extrude(tray_h - 5) rrect_2d(tray_w, tray_d, 5);
                translate([0, 0, -0.1])
                    linear_extrude(tray_h - 5 + 0.2)
                        rrect_2d(tray_w - 2*tray_wall,
                                 tray_d - 2*tray_wall, 3);
            }
        }
        for (x = [-112, 112], y = [-82, 82])
            translate([x, y, -1])
                cylinder(d = rod_hole_d, h = tray_h + 2, $fn = 16);
        translate([0, 0, tray_h - 5.5])
            linear_extrude(0.6)
                text(tray_label, size = 6, halign = "center", valign = "center");
    }
}

// ==================================================================== CLIP ==
module clip_part() {
    difference() {
        linear_extrude(clip_h) rrect_2d(clip_w, clip_d, 3);
        translate([0, 0, -1])
            linear_extrude(clip_h + 2)
                square([clip_bore, clip_bore], center = true);
        translate([-clip_mouth/2, clip_bore/2 - 0.1, -1])
            cube([clip_mouth, clip_d/2 + 1, clip_h + 2]);
        translate([0, clip_cable_y, -1])
            cylinder(d = clip_cable_d, h = clip_h + 2, $fn = 20);
        translate([-clip_cable_slot/2, -clip_d/2 - 0.1, -1])
            cube([clip_cable_slot, clip_d/2 + clip_cable_y + 0.2, clip_h + 2]);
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

// Visual approximation of the Mi Whole-Effect Air Purifier (not a print part).
module purifier_model() {
    body_top = -purifier_top_t;
    body_bottom = -purifier_h;
    color(c_purifier) {
        translate([0, 0, body_bottom])
            linear_extrude(body_top - body_bottom)
                rrect_2d(purifier_w, purifier_d, purifier_corner_r);
        // plinth
        translate([0, 0, body_bottom - 2])
            linear_extrude(purifier_plinth_h + 2)
                rrect_2d(purifier_w - 20, purifier_d - 20, 12);
    }
    // casters
    color(c_purifier_dark)
        for (p = [[-120,-120],[120,-120],[-120,120],[120,120]])
            translate([p[0], p[1], -purifier_h - purifier_wheel_h/2])
                rotate([90, 0, 0])
                    cylinder(d = purifier_wheel_d, h = 18, center = true, $fn = 32);
    // black top panel + four-leaf outlet recess
    color(c_purifier_dark) {
        translate([0, 0, body_top])
            linear_extrude(purifier_top_t)
                rrect_2d(purifier_w, purifier_d, purifier_corner_r);
        translate([0, 0, -0.4])
            linear_extrude(0.5)
                union() {
                    for (a = [0:90:270])
                        translate([55*cos(a), 55*sin(a), 0]) circle(d = 92, $fn = 48);
                    circle(d = 70, $fn = 48);
                }
    }
    // outlet grille (dark green/grey)
    color(c_grille)
        translate([0, 0, -3.2])
            linear_extrude(0.4)
                union() {
                    for (a = [0:90:270])
                        translate([55*cos(a), 55*sin(a), 0]) circle(d = 86, $fn = 48);
                    circle(d = 64, $fn = 48);
                }
    // front seam + Mi mark
    color(c_purifier_dark) {
        translate([25, -purifier_d/2 - 0.1, body_bottom + 30])
            cube([1.2, 0.4, body_top - body_bottom - 40]);
        translate([-105, -purifier_d/2 - 3, -70])
            rotate([90, 0, 0])
                linear_extrude(0.5)
                    text("mi", size = 14, halign = "center", valign = "center");
    }
    // front display
    color(c_purifier_dark)
        translate([45, -purifier_d/2 - 1.2, -142])
            linear_extrude(1.4)
                rrect_2d(58, 40, 6);
    color(c_screen)
        translate([49, -purifier_d/2 - 1.5, -138])
            linear_extrude(0.6)
                rrect_2d(50, 30, 4);
    color([0.04,0.35,0.16])
        translate([55, -purifier_d/2 - 1.7, -132])
            linear_extrude(0.4)
                rrect_2d(38, 3, 1);
    // side intake grilles
    color(c_grille)
        for (sx = [-1, 1])
            for (iy = [-4 : 4])
                for (iz = [0 : 9])
                    translate([sx*(purifier_w/2 + 0.1) - (sx>0?0:0.6),
                               iy*24, body_bottom + 70 + iz*58])
                        rotate([0, sx*90, 0])
                            linear_extrude(0.7)
                                rrect_2d(5, 34, 2);
    // rear vent
    color(c_grille)
        translate([-70, purifier_d/2 + 0.1, body_bottom + 80])
            rotate([90, 0, 0])
                linear_extrude(0.6)
                    union() {
                        for (ix = [0 : 6])
                            translate([ix*22, 0, 0])
                                square([8, 560]);
                    }
}

module spark_refs() {
    color(c_spark)
        for (tx = tower_offsets, x = host_centres)
            translate([tx + x - spark_w/2, host_cy + host_bay_d0, spark_z0 + 2*eps])
                cube([spark_w, spark_d, spark_h]);
}

module psu_refs(alpha = 0.9) {
    side_psus(1, alpha);
    side_psus(-1, alpha);
}

module plate_2d() {
    difference() {
        union() {
            square([pad_centre_w, plate_d], center = true);
            for (sx = [-1, 1])
                translate([sx > 0 ? pad_wing_x0 : -plate_w/2, -pad_wing_d/2])
                    square([plate_w/2 - pad_wing_x0, pad_wing_d]);
        }
        square([pad_window, pad_window], center = true);
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx > 0 ? pad_slot_x0 : -pad_slot_x1,
                       sy > 0 ? pad_slot_y0 : -pad_slot_y1])
                square([pad_slot_x1 - pad_slot_x0, pad_slot_y1 - pad_slot_y0]);
    }
}

module plate_part() {
    color([c_pad[0], c_pad[1], c_pad[2], 0.85])
        translate([0, 0, -pad_t]) linear_extrude(pad_t) plate_2d();
}

module stage_floor() {
    if (stage)
        color(c_stage)
            translate([-430, -230, -purifier_h - 34]) cube([860, 460, 1]);
}

module clips() {
    for (tx = tower_offsets, x = [-rod_offset_x, rod_offset_x], z = clip_z)
        color(c_clip)
            translate([tx + x, rod_offset_y, z + eps])
                clip_part();
}

// ================================================================ ASSEMBLY ==
module rack_assembly(show_refs = true) {
    if (show_refs) plate_part();
    color(c_body) base_part();
    for (corner = [0:3]) color(c_body) place_cap(corner);
    cap_screws();

    for (tx = tower_offsets) {
        color(c_body)
            translate([tx, tower_cy, tray0_z + eps]) module_cell();
        color(c_body) translate([tx, tower_cy, cap_z0 + eps]) cap_part();

        color(c_body)
            translate([tx, caddy_cy, caddy_top_z + eps])
                for (p = caddy_feet_local) translate([p[0], p[1], 0]) caddy_foot();
        color([c_body[0], c_body[1], c_body[2], 0.55])
            translate([tx, caddy_cy, cap_z0 + eps]) caddy_part();
        color([c_body[0], c_body[1], c_body[2], 0.80])
            translate([tx, caddy_cy, lid_z0 - lid_lip_h + eps]) caddy_lid();
        color(c_body)
            translate([tx, caddy_cy, tray_z0 + eps]) ballast_tray();
    }

    for (s = [-1, 1])
        color(c_body)
            translate([s*side_caddy_cx, 0, side_caddy_z0 + eps])
                rotate([0, 0, s < 0 ? 180 : 0]) side_caddy();

    rods();
    for (p = rod_xy_all)
        translate([p[0], p[1], cap_z0 + cap_h - acorn_recess_depth + washer_t + eps])
            acorn_nut();
    clips();

    if (show_refs) {
        purifier_model();
        spark_refs();
        psu_refs();
        // 3 x 18 mm dummy steel ballast plates
        color([0.35,0.36,0.38])
            for (tx = tower_offsets, i = [0:2])
                translate([tx - 100, caddy_cy - 90, tray_z0 + 2 + i*18])
                    cube([200, 180, 18]);
    }
}

// ------------------------------------------------------------- detail views -
module base_detail() {
    plate_part();
    color(c_body) base_part();
    for (corner = [0:3]) color(c_body) place_cap(corner);
    cap_screws();
    purifier_ref();
    rods(16, 52);
    stage_floor();
}

module module_detail() {
    color(c_body) module_cell();
    color(c_spark)
        for (x = host_centres)
            translate([x - spark_w/2, host_cy + host_bay_d0, spark_z0 + 3*eps])
                cube([spark_w, spark_d, spark_h]);
    rods(rod_z_bottom, 132);
    clips();
}

module caddy_detail() {
    color(c_body) base_part();
    color(c_body) translate([0, caddy_cy, cap_z0 + eps]) cap_part();
    color(c_body) translate([0, caddy_cy, caddy_top_z + eps])
        for (p = caddy_feet_local) translate([p[0], p[1], 0]) caddy_foot();
    color([c_body[0], c_body[1], c_body[2], 0.45])
        translate([0, caddy_cy, cap_z0 + eps])
            caddy_part();
    color(c_body)
        translate([0, caddy_cy + 150, lid_z0 - lid_lip_h + 55])
            caddy_lid();
    color(c_body)
        translate([0, caddy_cy + 150, tray_z0 + 55])
            ballast_tray();
    color(c_body) base_part();
    purifier_ref();
    rods(16, 52);
    stage_floor();
}

module side_detail() {
    plate_part();
    color(c_body) base_part();
    for (corner = [0:3]) color(c_body) place_cap(corner);
    color(c_body) translate([side_caddy_cx, 0, side_caddy_z0 + eps]) side_caddy();
    side_psus(1, 1.0);
    purifier_ref();
    stage_floor();
}

module assembly_view() {
    if (detail == "base") base_detail();
    else if (detail == "module") module_detail();
    else if (detail == "caddy") caddy_detail();
    else if (detail == "side") side_detail();
    else {
        rack_assembly(true);
        stage_floor();
    }
}

// ============================================================ CHECK GAUGE ===
module check_gauge() {
    difference() {
        linear_extrude(8) rrect_2d(300, 200, 10);
        // Spark front 150 x 50.5 + 1.5 mm/side
        translate([-70, 0, -1]) linear_extrude(10)
            rrect_2d(153, 53.5, 3);
        // PSU slot 37 x 101 + clearances
        translate([78, 0, -1]) linear_extrude(10)
            rrect_2d(37.8, 101.4, 2);
        // boss 16.4
        translate([60, -68, -1]) linear_extrude(10)
            square([16.4, 16.4], center = true);
        // M4 + nut counterbore
        translate([105, -68, -1]) cylinder(d = 4.5, h = 10, $fn = 24);
        translate([105, -68, 3.5]) cylinder(d = 9.5, h = 5.6, $fn = 32);
        translate([-70, -88, 7.45]) linear_extrude(0.6)
            text("SPARK 153", size = 4, halign = "center", valign = "center");
        translate([78, -31, 7.45]) linear_extrude(0.6)
            text("PSU 37x101", size = 4, halign = "center", valign = "center");
        translate([60, -82, 7.45]) linear_extrude(0.6)
            text("BOSS 16.4", size = 4, halign = "center", valign = "center");
        translate([120, -82, 7.45]) linear_extrude(0.6)
            text("M4 + NUT", size = 4, halign = "center", valign = "center");
    }
}

// ================================================================== SELECT ==
validate();

if (part == "base") base_part();
else if (part == "base_print") base_print_part();
else if (part == "module") module_cell();
else if (part == "cap") cap_part();
else if (part == "caddy") caddy_part();
else if (part == "side_caddy") side_caddy();
else if (part == "caddy_feet") caddy_feet_print();
else if (part == "caddy_lid") caddy_lid();
else if (part == "caddy_lid_print") caddy_lid_print_part();
else if (part == "purifier") purifier_model();
else if (part == "corner_cap") corner_cap();
else if (part == "corner_cap_print") corner_cap_print_part();
else if (part == "ballast_tray") ballast_tray();
else if (part == "clip") clip_part();
else if (part == "assembly") assembly_view();
else if (part == "check") {
    report();
    check_gauge();
} else {
    assert(false, str("unknown part: ", part));
}
