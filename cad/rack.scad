// ============================================================================
//  DGX Spark x4 rack — OpenSCAD 2025.12
//  Usage:
//    openscad -D part=\"base\" -o stl/base.stl cad/rack.scad
//    parts: base | module | cap | caddy | caddy_lid | clip | assembly | check
//    assembly may be combined with -D detail=\"base\"|\"module\"|\"caddy\"
//    -D stage=true adds a studio floor for PNG renders.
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
c_ref   = [0.78, 0.78, 0.76, 0.35];
c_spark = [0.05, 0.62, 0.72, 0.50];
c_psu   = [0.95, 0.72, 0.10, 0.55];
c_stage = [0.93, 0.93, 0.91];

eps = 0.02;   // separation used only by the render assembly

// ------------------------------------------------------------------ helpers -
module rrect_2d(w, d, r) {
    offset(r = r) square([w - 2*r, d - 2*r], center = true);
}

module vent_x(y, x0, x1, z0, z1, d) {   // capsule through an X-facing wall
    hull() {
        translate([x0, y, z0 + d/2]) rotate([0, 90, 0])
            cylinder(d = d, h = x1 - x0, $fn = 24);
        translate([x0, y, z1 - d/2]) rotate([0, 90, 0])
            cylinder(d = d, h = x1 - x0, $fn = 24);
    }
}

module vent_y(x, y0, y1, z0, z1, d) {   // capsule through a Y-facing wall
    hull() {
        translate([x, y0, z0 + d/2]) rotate([-90, 0, 0])
            cylinder(d = d, h = y1 - y0, $fn = 24);
        translate([x, y0, z1 - d/2]) rotate([-90, 0, 0])
            cylinder(d = d, h = y1 - y0, $fn = 24);
    }
}

// ==================================================================== BASE ==
module base_part(engrave = true) {
    difference() {
        union() {
            // plate, top at 28
            translate([0, 0, base_plate_z0])
                linear_extrude(base_plate_t)
                    rrect_2d(base_w, base_d, base_corner_r);
            // four integrated 20 mm feet, 2 mm chamfer at the bottom
            for (p = base_feet)
                translate([p[0], p[1], 0]) {
                    cylinder(d1 = base_foot_d - 4, d2 = base_foot_d,
                             h = 1.5, $fn = 64);
                    translate([0, 0, 1.5])
                        cylinder(d = base_foot_d,
                                 h = base_foot_h - 1.5 + 0.1, $fn = 64);
                }
        }

        // 6 x 6 airflow / lightening grid, skipping feet, rods and caddy
        for (p = base_hole_xy)
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = base_hole_d, h = base_plate_t + 2, $fn = 96);

        // M4 rod holes and underside nut counterbores
        for (p = rod_xy_global) {
            translate([p[0], p[1], base_plate_z0 - 1])
                cylinder(d = rod_hole_d, h = base_plate_t + 2, $fn = 32);
            translate([p[0], p[1], base_plate_z0 - 0.01])
                cylinder(d = base_nut_cb_d,
                         h = base_nut_cb_depth + 0.01, $fn = 48);
        }

        if (engrave) {
            // FRONT text on the front vertical face
            translate([0, -base_d/2 + base_text_depth, 24])
                rotate([90, 0, 0])
                    linear_extrude(base_text_depth + 0.05)
                        text("FRONT", size = base_text_size,
                             halign = "center", valign = "center");

            // large front arrow engraved in the left top strip
            translate([137, -100, base_top_z - base_text_depth])
                linear_extrude(base_text_depth + 0.05)
                    polygon(points = [[0, 10], [base_arrow_w/2, 2],
                                      [2, 2], [2, -8], [-2, -8],
                                      [-2, 2], [-base_arrow_w/2, 2]]);
        }
    }
}

// Print orientation: the smooth top face is on the bed, the feet point up.
// The FRONT/arrow engraving is omitted because it would end up on the
// underside; the assembly STL keeps it.
module base_print_part() {
    translate([0, 0, base_top_z])
        rotate([180, 0, 0])
            base_part(false);
}

// ================================================================== MODULE ==
module spark_module() {
    difference() {
        union() {
            linear_extrude(tray_t)
                square([tower_w, tower_d], center = true);
            for (p = rod_xy_local)
                translate([p[0] - post_w/2, p[1] - post_w/2, tray_t - 0.1])
                    cube([post_w, post_w, post_h + 0.1]);
        }

        // 153 x 153 x 3 Spark recess
        translate([0, 0, recess_floor_z])
            linear_extrude(recess_depth + 0.1)
                rrect_2d(recess_w, recess_d, 3);

        // 40 mm front finger notch through the lip
        translate([-front_notch_w/2, -tower_d/2 - 0.1, recess_floor_z - 0.1])
            cube([front_notch_w, lip_w + 0.2, recess_depth + 0.3]);

        // 50 mm rear cable notch through the lip
        translate([-rear_notch_w/2, recess_d/2 - 0.1, recess_floor_z - 0.1])
            cube([rear_notch_w, lip_w + 0.2, recess_depth + 0.3]);

        // 7 x 7 ventilation holes in the recess floor
        for (ix = [-3 : 3], iy = [-3 : 3])
            translate([ix*tray_vent_pitch, iy*tray_vent_pitch, -0.1])
                cylinder(d = tray_vent_d, h = recess_floor_z + 0.2, $fn = 24);

        // rod through-holes; the rods are clamped only at the base and cap
        for (p = rod_xy_local)
            translate([p[0], p[1], -0.1])
                cylinder(d = rod_hole_d, h = module_h + 0.2, $fn = 32);
    }
}

// ===================================================================== CAP ==
module cap_part() {
    difference() {
        hull() {
            linear_extrude(0.01)
                square([tower_w, tower_d], center = true);
            translate([0, 0, cap_h - cap_chamfer - 0.01])
                linear_extrude(0.01)
                    square([tower_w, tower_d], center = true);
            translate([0, 0, cap_h - 0.01])
                linear_extrude(0.01)
                    square([tower_w - 2*cap_chamfer,
                            tower_d - 2*cap_chamfer], center = true);
        }
        for (p = rod_xy_local) {
            translate([p[0], p[1], -1])
                cylinder(d = rod_hole_d, h = cap_h + 2, $fn = 32);
            translate([p[0], p[1], cap_h - acorn_recess_depth])
                cylinder(d = acorn_recess_d,
                         h = acorn_recess_depth + 1, $fn = 48);
        }
        translate([0, 0, cap_h - 0.55])
            linear_extrude(0.65)
                text(cap_label, size = 6,
                     halign = "center", valign = "center");
    }
}

// =================================================================== CADDY ==
module caddy_part() {
    difference() {
        // body only: the 10 mm feet are a separate print so the 220 x 90
        // floor can sit flat on the build plate (no 10 mm bridge).
        linear_extrude(caddy_body_h)
            rrect_2d(caddy_w, caddy_d, caddy_corner_r);

        // four 101 x 36 x 105 adapter slots, open at the top
        for (cx = slot_cx, cy = slot_cy_local)
            translate([cx, cy, caddy_floor_z1])
                linear_extrude(caddy_local_top - caddy_floor_z1 + 1)
                    rrect_2d(slot_w, slot_d, slot_corner_r);

        // 20 x 12 cable notches through the floor at each slot front
        for (i = [0 : 1], cx = slot_cx)
            translate([cx - cable_notch_w/2, slot_front_local[i],
                       caddy_floor_z0 - 0.1])
                cube([cable_notch_w, cable_notch_d, caddy_floor_t + 0.2]);

        // shallow alignment marks for the four separate feet
        for (p = caddy_feet_local)
            translate([p[0], p[1], -0.1])
                cylinder(d = caddy_foot_d + 0.5, h = 0.7, $fn = 48);

        // ventilation: long sides x = +/-110
        for (y = caddy_vent_long_y) {
            vent_x(y,  102.3, 110.2, caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
            vent_x(y, -110.2, -102.3, caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
        }
        // ventilation: front / rear walls y = +/-45
        for (x = caddy_vent_end_x) {
            vent_y(x, -45.2, -37.3, caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
            vent_y(x,  37.3,  45.2, caddy_vent_z0, caddy_vent_z1, caddy_vent_w);
        }

        // 2 x M3 pilot holes in the front rim (optional lid screws)
        for (x = caddy_screw_x)
            translate([x, caddy_screw_y, caddy_local_top - caddy_pilot_depth])
                cylinder(d = caddy_pilot_d,
                         h = caddy_pilot_depth + 1, $fn = 24);
    }
}

// One 10 mm caddy foot, printed separately and glued/screwed under the body.
module caddy_foot() {
    cylinder(d1 = caddy_foot_d - 2, d2 = caddy_foot_d, h = 1.5, $fn = 48);
    translate([0, 0, 1.5])
        cylinder(d = caddy_foot_d, h = caddy_foot_h - 1.5, $fn = 48);
}

// Four feet laid out in one compact row for printing.
module caddy_feet_print() {
    for (i = [0 : 3])
        translate([-45 + 30*i, 0, 0])
            caddy_foot();
}

// =============================================================== CADDY LID ==
module caddy_lid() {
    difference() {
        union() {
            // 6 mm top plate
            translate([0, 0, lid_lip_h])
                linear_extrude(lid_t)
                    rrect_2d(lid_w, lid_d, lid_corner_r);
            // 2 mm locating lip, 5 mm wall
            difference() {
                linear_extrude(lid_lip_h + 0.02)
                    rrect_2d(lid_lip_w, lid_lip_d, 6);
                translate([0, 0, -0.1])
                    linear_extrude(lid_lip_h + 0.3)
                        rrect_2d(lid_lip_w - 2*lid_lip_wall,
                                 lid_lip_d - 2*lid_lip_wall, 4);
            }
        }
        // four rear AC-cord slots, open through the rear edge
        for (x = ac_slot_x)
            translate([x - ac_slot_w/2, ac_slot_y0, -1])
                cube([ac_slot_w, lid_d/2 - ac_slot_y0 + 2,
                      lid_t + lid_lip_h + 2]);
        // M3 clearance holes
        for (x = caddy_screw_x)
            translate([x, caddy_screw_y, -1])
                cylinder(d = lid_screw_d, h = lid_t + lid_lip_h + 2, $fn = 24);
        // label
        translate([0, 0, lid_lip_h + lid_t - 0.5])
            linear_extrude(0.6)
                text(lid_label, size = 5,
                     halign = "center", valign = "center");
    }
}

// Print orientation: the flat top plate is on the bed, the locating lip and
// the (now hidden) label point up. This avoids a 204 x 74 bridge over the lip.
module caddy_lid_print() {
    translate([0, 0, lid_t + lid_lip_h])
        rotate([180, 0, 0])
            caddy_lid();
}

// ==================================================================== CLIP ==
// Cable clip for a 14 x 14 corner post: snaps on from the rear, holds one
// vertical USB-C cable on the inside (towards the Spark).
module clip_part() {
    difference() {
        linear_extrude(clip_h)
            rrect_2d(clip_w, clip_d, 3);

        // 14.4 mm square bore for the post
        translate([0, 0, -1])
            linear_extrude(clip_h + 2)
                square([clip_bore, clip_bore], center = true);

        // 12.8 mm snap mouth, open towards +Y
        translate([-clip_mouth/2, clip_bore/2 - 0.1, -1])
            cube([clip_mouth, clip_d/2 + 1, clip_h + 2]);

        // 5.2 mm cable channel + 3.2 mm entry slot, towards -Y
        translate([0, clip_cable_y, -1])
            cylinder(d = clip_cable_d, h = clip_h + 2, $fn = 32);
        translate([-clip_cable_slot/2, -clip_d/2 - 0.1, -1])
            cube([clip_cable_slot,
                  clip_d/2 + clip_cable_y + 0.2, clip_h + 2]);
    }
}

// ================================================================== EXTRA ===
module acorn_nut() {
    color(c_dark) {
        cylinder(d = acorn_d, h = 4.5, $fn = 32);
        translate([0, 0, 4.5])
            scale([1, 1, 0.7]) sphere(d = acorn_d, $fn = 32);
    }
}

module rods(z0 = rod_z_bottom, z1 = rod_z_top) {
    color(c_steel)
        for (p = rod_xy_global)
            translate([p[0], p[1], z0])
                cylinder(d = rod_d, h = z1 - z0, $fn = 24);
}

module purifier_ref() {
    color(c_ref)
        translate([-purifier_w/2, -purifier_d/2, -purifier_ref_h])
            cube([purifier_w, purifier_d, purifier_ref_h]);
}

module spark_refs() {
    color(c_spark)
        for (z = spark_levels)
            translate([-spark_w/2, tower_cy - spark_d/2, z + 2*eps])
                cube([spark_w, spark_d, spark_h]);
}

module psu_refs(alpha = 0.5) {
    color([c_psu[0], c_psu[1], c_psu[2], alpha])
        for (p = psu_xy_global)
            translate([p[0] - psu_w/2, p[1] - psu_t/2, psu_bottom_z + 2*eps])
                cube([psu_w, psu_t, psu_h]);
}

// Ghost of one tray rim (no floor/posts), used by the detail renders.
module tray_ghost() {
    color([c_body[0], c_body[1], c_body[2], 0.14])
        difference() {
            cube([tower_w, tower_d, tray_t], center = true);
            cube([recess_w + 0.2, recess_d + 0.2, tray_t + 2], center = true);
            for (p = rod_xy_local)
                translate([p[0], p[1], 0])
                    cylinder(d = rod_hole_d, h = tray_t + 2,
                             center = true, $fn = 32);
            translate([-front_notch_w/2, -tower_d/2 + lip_w/2, 0])
                cube([front_notch_w, lip_w + 0.2, tray_t + 2], center = true);
            translate([-rear_notch_w/2, tower_d/2 - lip_w/2, 0])
                cube([rear_notch_w, lip_w + 0.2, tray_t + 2], center = true);
        }
}

module stage_floor() {
    if (stage)
        color(c_stage)
            translate([-210, -210, -21])
                cube([420, 420, 1]);
}

// ================================================================ ASSEMBLY ==
module rack_assembly(show_refs = true) {
    color(c_body) base_part();

    for (i = [0 : module_count - 1])
        color(c_body)
            translate([0, tower_cy, tray0_z + eps + i*module_pitch])
                spark_module();

    color(c_body)
        translate([0, tower_cy, cap_z0 + eps])
            cap_part();

    // separate caddy feet, then the body 10 mm above the base
    for (p = caddy_feet_local)
        color(c_body)
            translate([p[0], p[1], base_top_z + eps])
                caddy_foot();

    color([c_body[0], c_body[1], c_body[2], show_refs ? 0.52 : 1])
        translate([0, caddy_cy, base_top_z + caddy_foot_h + eps])
            caddy_part();

    color([c_body[0], c_body[1], c_body[2], show_refs ? 0.78 : 1])
        translate([0, caddy_cy, lid_z0 - lid_lip_h + eps])
            caddy_lid();

    rods();
    for (p = rod_xy_global)
        translate([p[0], p[1],
                   cap_z0 + cap_h - acorn_recess_depth + washer_t + eps])
            acorn_nut();

    // 4 cable clips on the two rear posts, two heights
    for (x = [-rod_offset, rod_offset], z = clip_z)
        color(c_clip)
            translate([x, tower_cy + rod_offset, z + eps])
                clip_part();

    if (show_refs) {
        purifier_ref();
        spark_refs();
        psu_refs(0.9);
    }
}

// ------------------------------------------------------------- detail views -
module base_detail() {
    color(c_body) base_part();
    purifier_ref();
    rods(16, 52);
    stage_floor();
}

module module_detail() {
    color(c_body)
        translate([0, tower_cy, tray0_z + eps])
            spark_module();
    color(c_spark)
        translate([-spark_w/2, tower_cy - spark_d/2, spark_z0 + 3*eps])
            cube([spark_w, spark_d, spark_h]);
    rods(rod_z_bottom, 132);
    for (x = [-rod_offset, rod_offset])
        color(c_clip)
            translate([x, tower_cy + rod_offset, clip_z[0] + eps])
                clip_part();
}

module caddy_detail() {
    for (p = caddy_feet_local)
        color(c_body)
            translate([p[0], p[1], base_top_z + eps])
                caddy_foot();
    color([c_body[0], c_body[1], c_body[2], 0.45])
        translate([0, caddy_cy, base_top_z + caddy_foot_h + eps])
            caddy_part();
    psu_refs(1.0);
    // lid exploded up and back
    color(c_body)
        translate([0, caddy_cy + 130, lid_z0 - lid_lip_h + 35])
            caddy_lid();
    color(c_body) base_part();
    purifier_ref();
    rods(16, 52);
    stage_floor();
}

module assembly_view() {
    if (detail == "base")       base_detail();
    else if (detail == "module") module_detail();
    else if (detail == "caddy")  caddy_detail();
    else {
        rack_assembly(true);
        stage_floor();
    }
}

// ============================================================ CHECK GAUGE ===
// A small printable go/no-go gauge for the three critical fits.
// It is diagnostic only and is not part of the required STL set.
module check_gauge() {
    difference() {
        linear_extrude(8)
            rrect_2d(300, 200, 10);

        // Spark recess gauge: 153 x 153
        translate([-70, 0, -1])
            linear_extrude(10)
                rrect_2d(153, 153, 3);

        // PSU slot gauge: 101 x 36
        translate([78, 0, -1])
            linear_extrude(10)
                rrect_2d(101, 36, 2);

        // post gauge: 14.4 square
        translate([60, -60, -1])
            linear_extrude(10)
                square([14.4, 14.4], center = true);

        // M4 rod hole + 9.6 mm nut counterbore
        translate([105, -60, -1])
            cylinder(d = 4.6, h = 10, $fn = 32);
        translate([105, -60, 3.5])
            cylinder(d = 9.6, h = 5.6, $fn = 48);

        // labels
        translate([-70, -88, 7.45])
            linear_extrude(0.6)
                text("SPARK 153x153", size = 4,
                     halign = "center", valign = "center");
        translate([78, -31, 7.45])
            linear_extrude(0.6)
                text("PSU 101x36", size = 4,
                     halign = "center", valign = "center");
        translate([60, -82, 7.45])
            linear_extrude(0.6)
                text("POST 14.4", size = 4,
                     halign = "center", valign = "center");
        translate([120, -82, 7.45])
            linear_extrude(0.6)
                text("M4 + NUT", size = 4,
                     halign = "center", valign = "center");
    }
}

// ================================================================== SELECT ==
validate();

if (part == "base") {
    base_part();
} else if (part == "base_print") {
    base_print_part();
} else if (part == "module") {
    spark_module();
} else if (part == "cap") {
    cap_part();
} else if (part == "caddy") {
    caddy_part();
} else if (part == "caddy_feet") {
    caddy_feet_print();
} else if (part == "caddy_lid") {
    caddy_lid();
} else if (part == "caddy_lid_print") {
    caddy_lid_print();
} else if (part == "clip") {
    clip_part();
} else if (part == "assembly") {
    assembly_view();
} else if (part == "check") {
    report();
    check_gauge();
} else {
    assert(false, str("unknown part: ", part));
}
