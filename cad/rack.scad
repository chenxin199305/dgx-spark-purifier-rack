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
c_pad   = [0.10, 0.10, 0.10];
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
        for (p = rod_xy_global) {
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
        for (y = [-caddy_base_screw_y, caddy_base_screw_y])
            translate([caddy_cx, y, base_plate_z0 - 1])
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
    if (corner == 0) translate([ cap_origin,  cap_origin, 0]) corner_cap();
    else if (corner == 1) translate([ cap_origin, -cap_origin, 0]) rotate([0,0,90]) corner_cap();
    else if (corner == 2) translate([-cap_origin, -cap_origin, 0]) rotate([0,0,180]) corner_cap();
    else                   translate([-cap_origin,  cap_origin, 0]) rotate([0,0,270]) corner_cap();
}

module cap_screws() {
    color(c_steel)
        for (corner = [0:3])
            for (p = cap_screw_xy) {
                if (corner == 0)
                    translate([cap_origin + p[0], cap_origin + p[1], cap_flange_z0 - 8])
                        cylinder(d = 4, h = 8, $fn = 16);
                else if (corner == 1)
                    translate([cap_origin + p[0], -cap_origin + p[1], cap_flange_z0 - 8])
                        cylinder(d = 4, h = 8, $fn = 16);
                else if (corner == 2)
                    translate([-cap_origin + p[0], -cap_origin + p[1], cap_flange_z0 - 8])
                        cylinder(d = 4, h = 8, $fn = 16);
                else
                    translate([-cap_origin + p[0], cap_origin + p[1], cap_flange_z0 - 8])
                        cylinder(d = 4, h = 8, $fn = 16);
            }
}

// ================================================================== MODULE ==
// One 70 mm wind-tunnel cell: front plenum, perforated plate, open host bay,
// open rear.  Local centre = tower centre.
module module_cell() {
    difference() {
        union() {
            // side walls
            translate([-tower_w/2, -tower_d/2, 0])
                cube([side_wall_t, tower_d, module_h]);
            translate([tower_w/2 - side_wall_t, -tower_d/2, 0])
                cube([side_wall_t, tower_d, module_h]);
            // front wall
            translate([-tower_w/2, -tower_d/2, 0])
                cube([tower_w, front_wall_t, module_h]);
            // perforated distribution plate + two plenum ribs
            translate([-tower_w/2 + side_wall_t, plate_y0, 0])
                cube([tower_w - 2*side_wall_t, plate_t, module_h]);
            for (x = [-50, 50])
                translate([x - 1.5, -tower_d/2 + front_wall_t, 0])
                    cube([3, front_plenum_d + 1, module_h]);
            // host rails
            for (sx = [-1, 1])
                translate([sx > 0 ? 56 : -78, host_bay_d0, 0])
                    cube([22, host_bay_d1 - host_bay_d0, rail_t]);
            // outer guide strips
            for (sx = [-1, 1])
                translate([sx > 0 ? 75 : -78, host_bay_d0, rail_t])
                    cube([3, host_bay_d1 - host_bay_d0, 6]);
            // front stop
            translate([-78, host_bay_d0, 0])
                cube([156, 6, rail_t]);
            // corner rod bosses
            for (p = rod_boss_local)
                translate([p[0] - post_w/2, p[1] - post_w/2, 0])
                    cube([post_w, post_w, module_h]);
        }

        // plate perforations
        for (ix = [0 : plate_hole_nx - 1], iz = [0 : plate_hole_nz - 1])
            translate([plate_hole_x0 + ix*plate_hole_pitch, plate_y0 - 1,
                       plate_hole_z0 + iz*plate_hole_pitch])
                rotate([-90, 0, 0])
                    cylinder(d = plate_hole_d, h = plate_t + 2, $fn = 20);

        // front-wall label recess (2 mm deep) and engraved label
        translate([-50, -tower_d/2 - 0.1, 28])
            cube([100, 2.1, 14]);
        translate([0, -97.3, 35])
            rotate([90, 0, 0])
                linear_extrude(0.7)
                    text("DGX SPARK x4", size = 6,
                         halign = "center", valign = "center");

        // right-wall cable slot near the rear
        translate([tower_w/2 - side_wall_t - 0.1, cable_slot_y0, -0.1])
            cube([side_wall_t + 0.2, cable_slot_y1 - cable_slot_y0, cable_slot_h + 0.1]);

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
        for (p = rod_boss_local) {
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
module caddy_part() {
    difference() {
        union() {
            linear_extrude(caddy_body_h)
                rrect_2d(caddy_w, caddy_d, caddy_corner_r);
        }

        // 2 x 2 adapter slots, open top
        for (cx = slot_cx, cy = slot_cy_local)
            translate([cx, cy, caddy_floor_z1])
                linear_extrude(caddy_local_top - caddy_floor_z1 + 1)
                    rrect_2d(slot_w, slot_d, slot_corner_r);

        // left-wall cable exit notches
        for (y = slot_cy_local)
            translate([-caddy_w/2 - 0.1, y - cable_notch_w/2, -0.1])
                cube([caddy_w/2 - slot_w/2 + 2, cable_notch_w,
                      cable_notch_d + 0.1]);

        // M4 holes through the floor into the base
        for (y = [-caddy_base_screw_y, caddy_base_screw_y])
            translate([0, y, -0.1])
                cylinder(d = 4.4, h = caddy_floor_t + 0.2, $fn = 16);

        // foot alignment marks
        for (p = caddy_feet_local)
            translate([p[0], p[1], -0.1])
                cylinder(d = caddy_foot_d + 0.5, h = 0.7, $fn = 32);

        // vents: right wall and end walls
        for (y = [-80, -40, 0, 40, 80])
            vent_x(y, caddy_w/2 - slot_wall_x - 0.2, caddy_w/2 + 0.2,
                   caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
        for (x = [-30, 0, 30]) {
            vent_y(x, -caddy_d/2 - 0.2, -caddy_d/2 + slot_wall_y + 0.2,
                   caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
            vent_y(x, caddy_d/2 - slot_wall_y - 0.2, caddy_d/2 + 0.2,
                   caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
        }

        // M3 lid pilots in the end walls
        for (y = [-caddy_d/2 + 8, caddy_d/2 - 8])
            translate([0, y, caddy_local_top - caddy_pilot_depth])
                cylinder(d = caddy_pilot_d, h = caddy_pilot_depth + 1, $fn = 16);
    }
}

module caddy_foot() {
    cylinder(d1 = caddy_foot_d - 2, d2 = caddy_foot_d, h = 1.5, $fn = 32);
    translate([0, 0, 1.5])
        cylinder(d = caddy_foot_d, h = caddy_foot_h - 1.5, $fn = 32);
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
        // AC cord slots above the adapters
        for (x = ac_slot_x, y = ac_slot_y)
            translate([x - ac_slot_w/2, y - ac_slot_d/2, -1])
                cube([ac_slot_w, ac_slot_d, lid_t + lid_lip_h + 2]);
        // M3 clearance
        for (y = [-caddy_d/2 + 8, caddy_d/2 - 8])
            translate([0, y, -1])
                cylinder(d = lid_screw_d, h = lid_t + lid_lip_h + 2, $fn = 16);
        translate([0, 0, lid_lip_h + lid_t - 0.5])
            linear_extrude(0.6)
                text(lid_label, size = 5, halign = "center", valign = "center");
    }
}

module caddy_lid_print_part() {
    translate([0, 0, lid_t + lid_lip_h]) rotate([180, 0, 0]) caddy_lid();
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
        for (p = rod_xy_global)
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
        for (z = spark_levels)
            translate([tower_cx + host_x0, tower_cy + host_bay_d0, z + 2*eps])
                cube([spark_w, spark_d, spark_h]);
}

module psu_refs(alpha = 0.9) {
    color([c_psu[0], c_psu[1], c_psu[2], alpha])
        for (p = psu_xy_global)
            translate([p[0] - psu_t/2, p[1] - psu_w/2, psu_bottom_z + 2*eps])
                cube([psu_t, psu_w, psu_h]);
}

module stage_floor() {
    if (stage)
        color(c_stage)
            translate([-220, -220, -purifier_h - 34]) cube([440, 440, 1]);
}

module clips() {
    for (x = [-rod_offset_x, rod_offset_x], z = clip_z)
        color(c_clip)
            translate([tower_cx + x, tower_cy + rod_offset_y, z + eps])
                clip_part();
}

// ================================================================ ASSEMBLY ==
module rack_assembly(show_refs = true) {
    color(c_body) base_part();
    for (corner = [0:3]) color(c_body) place_cap(corner);
    cap_screws();

    for (i = [0 : module_count - 1])
        color(c_body)
            translate([tower_cx, tower_cy, tray0_z + eps + i*module_pitch])
                module_cell();

    color(c_body) translate([tower_cx, tower_cy, cap_z0 + eps]) cap_part();

    // caddy: separate feet, body 10 mm up, lid
    for (p = caddy_feet_local)
        color(c_body) translate([caddy_cx + p[0], caddy_cy + p[1], base_top_z + eps])
            caddy_foot();
    color([c_body[0], c_body[1], c_body[2], 0.55])
        translate([caddy_cx, caddy_cy, base_top_z + caddy_foot_h + eps])
            caddy_part();
    color([c_body[0], c_body[1], c_body[2], 0.80])
        translate([caddy_cx, caddy_cy, lid_z0 - lid_lip_h + eps])
            caddy_lid();

    rods();
    for (p = rod_xy_global)
        translate([p[0], p[1], cap_z0 + cap_h - acorn_recess_depth + washer_t + eps])
            acorn_nut();
    clips();

    if (show_refs) {
        purifier_model();
        spark_refs();
        psu_refs();
    }
}

// ------------------------------------------------------------- detail views -
module base_detail() {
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
        translate([host_x0, host_bay_d0, spark_z0 + 3*eps])
            cube([spark_w, spark_d, spark_h]);
    rods(rod_z_bottom, 132);
    clips();
}

module caddy_detail() {
    for (corner = [0:3]) color(c_body) place_cap(corner);
    cap_screws();
    for (p = caddy_feet_local)
        color(c_body) translate([caddy_cx + p[0], caddy_cy + p[1], base_top_z + eps])
            caddy_foot();
    color([c_body[0], c_body[1], c_body[2], 0.45])
        translate([caddy_cx, caddy_cy, base_top_z + caddy_foot_h + eps])
            caddy_part();
    psu_refs(1.0);
    color(c_body)
        translate([caddy_cx, caddy_cy + 150, lid_z0 - lid_lip_h + 35])
            caddy_lid();
    color(c_body) base_part();
    purifier_ref();
    rods(16, 52);
    stage_floor();
}

module assembly_view() {
    if (detail == "base") base_detail();
    else if (detail == "module") module_detail();
    else if (detail == "caddy") caddy_detail();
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
        // PSU slot 36 x 101 + clearances
        translate([78, 0, -1]) linear_extrude(10)
            rrect_2d(36.8, 101.4, 2);
        // boss 16.4
        translate([60, -68, -1]) linear_extrude(10)
            square([16.4, 16.4], center = true);
        // M4 + nut counterbore
        translate([105, -68, -1]) cylinder(d = 4.5, h = 10, $fn = 24);
        translate([105, -68, 3.5]) cylinder(d = 9.5, h = 5.6, $fn = 32);
        translate([-70, -88, 7.45]) linear_extrude(0.6)
            text("SPARK 153", size = 4, halign = "center", valign = "center");
        translate([78, -31, 7.45]) linear_extrude(0.6)
            text("PSU 36x101", size = 4, halign = "center", valign = "center");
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
else if (part == "caddy_feet") caddy_feet_print();
else if (part == "caddy_lid") caddy_lid();
else if (part == "caddy_lid_print") caddy_lid_print_part();
else if (part == "purifier") purifier_model();
else if (part == "corner_cap") corner_cap();
else if (part == "corner_cap_print") corner_cap_print_part();
else if (part == "clip") clip_part();
else if (part == "assembly") assembly_view();
else if (part == "check") {
    report();
    check_gauge();
} else {
    assert(false, str("unknown part: ", part));
}
