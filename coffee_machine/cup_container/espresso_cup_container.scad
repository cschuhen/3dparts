// =============================================================================
// OpenSCAD Parametric Container, Flush Threaded Lid & 2 Separator Sleeves
// For 2 Cafe-Style Glass Espresso Cups
// =============================================================================
// Features:
// - Lower section tapers to match the glass cup angle (42 mm bottom to 58 mm top).
// - Mating outer diameter is exactly 58 mm at 28 mm from the container base.
// - Upper cylinder matches the outer diameter (68.7 mm) with zero-thickness-safe revolve.
// - Flush-Fit Trapezoidal Coarse Thread via BOSL2 (2-start, 6mm pitch).
// - Matching recessed vertical grip flutes on BOTH the lid and the container cylinder.
// - Extra thick plastic above the thread (4.75 mm wall, 5.0 mm solid roof) for maximum strength.
// - Lid is oriented UPSIDE DOWN on the build plate for beautiful bed texture & support-free printing.
// - TWO thin-walled protective separator sleeves (40 mm tall) with large center holes
//   leaving small support rings for the cup rims (saves weight, zero vacuum lock).
// - 4 components arranged in a compact, balanced SQUARE layout on the build plate.
// =============================================================================

include <../../lib/BOSL2/std.scad>;
include <../../lib/BOSL2/threading.scad>;

/* [Part Selection] */
// What part to generate or inspect:
part = "all"; // [all: All 4 Components in Square Grid, container: Container Only, lid: Threaded Lid Only (upside down), sleeve: Single Sleeve Only, sleeves: Two Sleeves Side-by-Side, cutaway: Cutaway Cross-Section with Lid Closed]

// Show semi-transparent ghost preview of the 2 espresso glasses (F5 Preview only)
show_glasses = true;

/* [Glass Dimensions] */
glass_top_dia       = 59.0;  // Max outer diameter of the glass (mm, updated from 58.0 mm)
glass_bot_dia       = 42.0;  // Bottom outer diameter of the glass (mm)
glass_height        = 70.0;  // Total height of a single glass (mm)

/* [Mating Requirements] */
mating_z            = 28.0;  // Height from outer bottom to mating location (mm)
mating_od           = 58.0;  // Target container outer diameter at mating_z (mm)

/* [Cup Stacking & Heights] */
// Total measured height of the two glasses when stacked together with the separator sleeve:
total_glasses_stack_height = 120.0; // Total height of stacked cups with separator (mm)

/* [Container Wall Thickness & Tolerances] */
// Mathematical derivation of optimal wall thickness:
// Taper slope = (59 - 42) / 70 = 17 / 70 ≈ 0.24286 mm dia / mm height
// Glass diameter at z = 28 mm: 42 + 28 * (17/70) = 48.8 mm
// Optimal radial wall thickness = (OD_mating - Glass_dia_at_28) / 2
//                                = (58.0 - 48.8) / 2 = 4.6 mm
optimal_wall_thickness = (mating_od - (glass_bot_dia + mating_z * ((glass_top_dia - glass_bot_dia) / glass_height))) / 2;

use_computed_thickness = true; // Use exact calculated 4.6 mm wall thickness
custom_wall_thickness  = 4.6;  // Manual override if use_computed_thickness is false

wall_thickness = use_computed_thickness ? optimal_wall_thickness : custom_wall_thickness;
base_thickness = wall_thickness; // Base floor thickness equals wall thickness (4.6 mm)

// 3D printing fit clearance & shrinkage compensation
print_shrinkage_r  = 0.25;  // Radial allowance for FDM thermal shrinkage & hole undersizing (0.5 mm dia)
fit_clearance      = 0.75;  // Radial fit clearance beyond shrinkage around max cup diameter (mm)
vertical_clearance = 2.5;   // Extra axial headroom for Z-shrinkage & glass height variance (mm)
base_hole_dia      = 20.0;  // Center finger push-out hole diameter in container base (0 for solid)

/* [Container Taper & Bore] */
// Height of the tapered section of the container inner wall (mm).
// Shortened from glass_height so the straight cylinder starts 15 mm earlier,
// giving extra room for slight cup taper bulges and separator sleeves.
taper_height        = glass_height - 15; // Tapered section height (55.0 mm)

/* [Flush Trapezoidal Thread Parameters] */
thread_pitch        = 6.0;   // Coarse pitch (mm per revolution)
thread_turns        = 2.5;   // Number of thread turns (engagement height = 15.0 mm)
thread_depth        = 1.2;   // Tooth depth (mm)
thread_angle        = 90;    // Included angle between thread flanks (degrees, BOSL2 trapezoidal)
thread_clearance    = 0.35;  // Radial clearance between male/female threads for smooth gliding
thread_starts       = 2;     // 2-start thread for balanced, instant engagement
neck_wall_min       = 1.35;  // Neck wall thickness at thread root (mm, ~4 solid perimeters)
lid_roof_thickness  = 5.0;   // Thick solid roof on the lid (sits on bed for plate texture) (mm)

lid_roof_rounding   = 0.8;   // Rounding radius on the roof edge of the lid (top when assembled) (mm)
container_bottom_rounding = 2.0; // Rounding radius on the bottom edge of the container (mm)

/* [Tactile Grip Flutes (Lid & Container)] */
num_grip_flutes     = 18;    // Number of recessed tactile grip flutes around perimeter
flute_radius        = 1.3;   // Radius of flute cutouts (mm)
lid_flute_h         = 8.0;   // Height of grip flutes on lid (mm)

/* [Separator Sleeve Parameters] */
sleeve_height         = 40.0;  // Height of separator sleeve (mm)
sleeve_wall_thickness = 1.2;   // Thin wall thickness (mm, ~3 perimeters)
sleeve_base_thickness = 1.2;   // Base shelf thickness (mm)
sleeve_hole_dia       = 35.0;  // Large hole in sleeve base (leaves a small support ring, 0 for solid)
sleeve_clearance      = 0.2;   // Fit clearance on glass cup (mm)
sleeve_rim_chamfer    = 0.5;   // Entry chamfer at top of sleeve (mm)
sleeve_slit_count     = 8;     // Number of flex slits around the sleeve
sleeve_slit_width     = 2;   // Width of each slit (mm, tangential)
sleeve_slit_corner_r  = 1.0;   // Corner radius at top/bottom of each slit (mm)
sleeve_slit_z_start   = 8.0;   // Distance from sleeve bottom to slit start (mm)

/* [Square Bed Layout Spacing] */
square_grid_spacing   = 16.0;  // Minimum spacing between adjacent components on the print bed (mm)

/* [Mesh Resolution] */
$fn = 120; // Clean facet resolution (optimal for fast rendering and smooth threads)

// =============================================================================
// DERIVED GEOMETRY CALCULATIONS
// =============================================================================
taper_slope = (glass_top_dia - glass_bot_dia) / glass_height; // 17/70 ≈ 0.24286

// Height where the inner tapered section ends vs. outer tapered section ends
z_transition       = base_thickness + taper_height;  // inner taper end (59.6 mm when taper_height = glass_height - 15)
z_outer_transition = base_thickness + glass_height;  // outer taper end (74.6 mm, matches glass & mating geometry)

// Separator sleeve derived dimensions (includes radial shrinkage allowance on inner bore)
sleeve_id_bot     = glass_bot_dia + 2 * (sleeve_clearance + print_shrinkage_r);
sleeve_id_top     = glass_bot_dia + (sleeve_height * taper_slope) + 2 * (sleeve_clearance + print_shrinkage_r);
sleeve_od_bot     = sleeve_id_bot + 2 * sleeve_wall_thickness;
sleeve_od_top     = sleeve_id_top + 2 * sleeve_wall_thickness;
sleeve_ring_width = (sleeve_id_bot - sleeve_hole_dia) / 2; // Width of annular base ring

// Outer profile stays anchored to mating_od at mating_z and glass taper_slope
// so shortening the inner taper (taper_height) never drifts the external mating fit.
od_cylinder         = mating_od + (z_outer_transition - mating_z) * taper_slope; // 69.32 mm
od_bottom           = mating_od - mating_z * taper_slope;                        // 51.20 mm
id_cylinder         = glass_top_dia + 2 * (fit_clearance + print_shrinkage_r);   // 61.00 mm (+2.0 mm over 59 mm cup)
id_container_bottom = max(
    glass_bot_dia + 2 * (fit_clearance + print_shrinkage_r),
    sleeve_od_bot + 2 * (0.3 + print_shrinkage_r)
); // 46.40 mm (clears Sleeve 1 bottom OD 45.30 mm even after shrinkage)

outer_taper_slope = (od_cylinder - od_bottom) / z_outer_transition;      // outer dia slope (= taper_slope)
actual_mating_od  = od_bottom + mating_z * outer_taper_slope;            // exact 58.0 mm at z = 28 mm
min_taper_wall    = (od_bottom + z_transition * outer_taper_slope - id_cylinder) / 2;
base_taper_wall   = (od_bottom + base_thickness * outer_taper_slope - id_container_bottom) / 2;
assert(min_taper_wall >= 1.5, str("taper_height is too short: minimum wall at z_transition is ", min_taper_wall, " mm (< 1.5 mm)"));
assert(base_taper_wall >= 1.5, str("id_container_bottom is too wide: wall at base is ", base_taper_wall, " mm (< 1.5 mm)"));

// Radius shortcuts
r_out = od_cylinder / 2; // 34.659 mm
r_in  = id_cylinder / 2; // 30.500 mm

// Glass 2 rim elevation inside container (includes bottom Sleeve 1 base shelf)
cup2_top_z = base_thickness + sleeve_base_thickness + total_glasses_stack_height; // 4.6 + 1.2 + 120 = 125.8 mm

// Threaded Neck & Shoulder Geometry
h_thread = thread_pitch * thread_turns; // 15.0 mm thread length
z_shoulder = 105.0; // Height of container shoulder where lid seats flush
z_neck_top = z_shoulder + h_thread; // 120.0 mm

// Center elevation for container grip flutes (centered in the outer cylindrical span)
container_flute_z = (z_outer_transition + z_shoulder) / 2;
container_flute_h = z_shoulder - z_outer_transition - 8.2;

// Thread radial dimensions
r_neck_root  = r_in + neck_wall_min;                 // 30.50 + 1.35 = 31.85 mm
r_male_crest = r_neck_root + thread_depth;           // 31.85 + 1.20 = 33.05 mm
r_lid_major  = r_male_crest + thread_clearance;      // 33.05 + 0.35 = 33.40 mm
lid_wall_at_thread = r_out - r_lid_major;            // 34.66 - 33.40 = 1.26 mm solid wall

// Lid pocket matches container bore so the 59 mm top cup clears comfortably after shrinkage
r_pocket = r_in; // 30.50 mm (D = 61.00 mm)
lid_wall_above_thread = r_out - r_pocket;            // 34.66 - 30.50 = 4.16 mm solid wall

// Flush Lid Dimensions
cup_reveal_in_lid  = max(0, cup2_top_z - z_neck_top + vertical_clearance); // 8.3 mm pocket depth above threads
lid_total_height   = h_thread + cup_reveal_in_lid + lid_roof_thickness;    // 28.3 mm total lid height
lid_thread_start_z = lid_roof_thickness + cup_reveal_in_lid;               // 13.3 mm
interior_height    = (z_neck_top + cup_reveal_in_lid) - base_thickness;    // 123.7 mm total internal cavity height

// Lid grip flute vertical center (strictly inside unthreaded solid wall, clear of roof rounding and threads)
lid_flute_z = (lid_roof_rounding + 1.5 + lid_thread_start_z - 1.0) / 2;

assert(lid_wall_at_thread >= 1.1, str("Lid wall at thread root too thin: ", lid_wall_at_thread, " mm"));
assert(lid_wall_above_thread - flute_radius >= 1.5, str("Wall behind lid flutes too thin: ", lid_wall_above_thread - flute_radius, " mm"));
assert(lid_flute_z - lid_flute_h / 2 > lid_roof_rounding && lid_flute_z + lid_flute_h / 2 < lid_thread_start_z,
    "Lid grip flutes overlap roof rounding or thread cavity!");

// 2x2 Square Grid Center-to-Center Pitch:
grid_pitch = od_cylinder + square_grid_spacing; // ~ 85.3 mm
gx = grid_pitch / 2; // ± 42.66 mm from origin
gy = grid_pitch / 2; // ± 42.66 mm from origin

// Console diagnostics
echo("==================================================");
echo(str("Container Bottom OD:        ", od_bottom, " mm"));
echo(str("Container Bottom ID:        ", id_container_bottom, " mm (Sleeve 1 OD: ", sleeve_od_bot, " mm)"));
echo(str("Mating OD (at z = 28mm):    ", actual_mating_od, " mm"));
echo(str("Inner Taper Transition z:   ", z_transition, " mm"));
echo(str("Outer Taper Transition z:   ", z_outer_transition, " mm"));
echo(str("Container Bore ID:          ", id_cylinder, " mm (Shrinkage r: ", print_shrinkage_r, " mm)"));
echo(str("Lid Pocket ID:              ", r_pocket * 2, " mm"));
echo(str("Interior Height:            ", interior_height, " mm (Stack+Sleeve: ", total_glasses_stack_height + sleeve_base_thickness, " mm)"));
echo(str("Cylinder OD (Container&Lid):", od_cylinder, " mm"));
echo(str("Min Wall at Inner Taper:    ", min_taper_wall, " mm"));
echo(str("Container Shoulder z:       ", z_shoulder, " mm"));
echo(str("Thread Profile:             BOSL2 Trapezoidal (", thread_angle, "° flanks)"));
echo(str("Thread Depth:               ", thread_depth, " mm"));
echo(str("Neck Wall Thickness (root): ", neck_wall_min, " mm"));
echo(str("Lid Wall at Thread Root:    ", lid_wall_at_thread, " mm"));
echo(str("Lid Wall ABOVE Thread:      ", lid_wall_above_thread, " mm (Solid Heavy-Duty Plastic)"));
echo(str("Lid Roof Thickness:         ", lid_roof_thickness, " mm (Solid Plate Surface)"));
echo(str("Grip Flute Depth:           ", flute_radius, " mm"));
echo(str("Wall Behind Flute:          ", lid_wall_above_thread - flute_radius, " mm (Solid Plastic)"));
echo(str("Lid Flute z-span:           ", lid_flute_z - lid_flute_h / 2, " .. ", lid_flute_z + lid_flute_h / 2, " mm (Threads start: ", lid_thread_start_z, " mm)"));
echo(str("Total Lid Height:           ", lid_total_height, " mm"));
echo(str("Lid Roof Edge Rounding:     ", lid_roof_rounding, " mm (BOSL2 torus fillet)"));
echo(str("Container Bottom Rounding:  ", container_bottom_rounding, " mm (45° printable fillet)"));
echo(str("Lid Print Orientation:      UPSIDE DOWN (flat top roof on z=0 for bed texture)"));
echo(str("Square Grid Footprint:      ", grid_pitch + od_cylinder, " x ", grid_pitch + od_cylinder, " mm"));
echo(str("Container Flute Height:     ", container_flute_h, " mm"));
echo("==================================================");

// =============================================================================
// RECESSED GRIP FLUTE CUTTER
// =============================================================================
// Smooth rounded ends for comfortable tactile grip and beautiful print aesthetics
module flute_cutter(h, r) {
    hull() {
        translate([0, 0, h / 2 - r]) sphere(r = r, $fn = 16);
        translate([0, 0, -(h / 2 - r)]) sphere(r = r, $fn = 16);
    }
}

// =============================================================================
// TRAPEZOIDAL THREAD (BOSL2)
// =============================================================================
module male_thread() {
    trapezoidal_threaded_rod(
        d = r_male_crest * 2,
        l = h_thread,
        pitch = thread_pitch,
        thread_angle = thread_angle,
        thread_depth = thread_depth,
        starts = thread_starts,
        blunt_start = true,
        bevel = false,
        anchor = BOTTOM
    );
}

module female_thread_cavity() {
    trapezoidal_threaded_rod(
        d = (r_neck_root + thread_clearance) * 2,
        l = h_thread + 1.0,
        pitch = thread_pitch,
        thread_angle = thread_angle,
        thread_depth = thread_depth,
        starts = thread_starts,
        internal = true,
        blunt_start = true,
        bevel = false,
        anchor = BOTTOM
    );
}

// =============================================================================
// CONTAINER BODY MODULE (With Cylindrical Section Grip Flutes)
// =============================================================================
// Exact 2D 45°-limited printable bottom fillet tangent to z=0 (via 45° chamfer)
// and C1-tangent to an outer tapered wall starting at (r_bottom, 0) with radial slope slope_rad.
function printable_bottom_fillet(r_bottom, slope_rad, R, steps = 24) =
    R <= 0 ? [[r_bottom, 0]] :
    let(
        hyp       = sqrt(1 + slope_rad * slope_rad),
        r_c       = r_bottom - R * (hyp - slope_rad),
        z_c       = R,
        ang_start = -45,
        ang_end   = -atan(slope_rad),
        r_base    = r_c + R * (sqrt(2) - 1)
    )
    assert(r_base > base_hole_dia / 2, "container_bottom_rounding is too large for base_hole_dia")
    [
        [r_base, 0],
        for (i = [0 : steps])
            let(a = ang_start + (ang_end - ang_start) * i / steps)
            [r_c + R * cos(a), z_c + R * sin(a)]
    ];

module container_body() {
    difference() {
        union() {
            // 1. Revolved main body from base up to shoulder (zero-thickness-safe)
            profile_to_shoulder = [
                [base_hole_dia / 2, 0],
                each printable_bottom_fillet(od_bottom / 2, outer_taper_slope / 2, container_bottom_rounding),
                [r_out, z_outer_transition],
                [r_out, z_shoulder],
                [r_neck_root, z_shoulder],
                [r_in, z_shoulder],
                [r_in, z_transition],
                [id_container_bottom / 2, base_thickness],
                [base_hole_dia / 2, base_thickness]
            ];
            rotate_extrude() polygon(profile_to_shoulder);

            // 2. Threaded neck extending above shoulder
            translate([0, 0, z_shoulder]) {
                difference() {
                    male_thread();
                    // Internal through-bore
                    translate([0, 0, -1])
                        cylinder(h = h_thread + 2, d = id_cylinder);
                    // Entry chamfer on top inner rim (male_thread() uses blunt_start = true for thread lead-in)
                    translate([0, 0, h_thread - 1.0])
                        cylinder(h = 1.1, d1 = id_cylinder, d2 = id_cylinder + 2.0);
                }
            }
        }

        // 3. Recessed grip flutes placed strictly in the cylindrical section
        if (num_grip_flutes > 0) {
            for (i = [0 : num_grip_flutes - 1]) {
                rotate([0, 0, i * (360 / num_grip_flutes)])
                    translate([r_out, 0, container_flute_z])
                        flute_cutter(container_flute_h, flute_radius);
            }
        }
    }
}

// =============================================================================
// FLUSH THREADED LID MODULE (Print-Optimized: Flat Top Roof on Build Plate)
// =============================================================================
// Thick wall and 5.0 mm solid roof above the thread guarantee zero breakthrough.
module flush_lid() {
    lid_bevel_h = (r_neck_root + thread_clearance) - r_pocket;

    intersection() {
        difference() {
            // Outer cylinder (exact same outer diameter as container)
            cylinder(h = lid_total_height, d = od_cylinder);

            // Matching recessed vertical grip flutes with rounded ends
            if (num_grip_flutes > 0) {
                for (i = [0 : num_grip_flutes - 1]) {
                    rotate([0, 0, i * (360 / num_grip_flutes)])
                        translate([r_out, 0, lid_flute_z])
                            flute_cutter(lid_flute_h, flute_radius);
                }
            }

            // Cup pocket (matches container bore so 59 mm top cup clears cleanly)
            translate([0, 0, lid_roof_thickness - 0.1])
                cylinder(h = cup_reveal_in_lid + 0.2, r = r_pocket);

            // 45° internal transition bevel from pocket to thread cavity
            translate([0, 0, lid_thread_start_z - lid_bevel_h])
                cylinder(h = lid_bevel_h + 0.1, r1 = r_pocket, r2 = r_neck_root + thread_clearance);

            // Thread cavity (opens up to top of lid)
            translate([0, 0, lid_thread_start_z])
                female_thread_cavity();

            // Lead-in entry chamfer at open rim
            translate([0, 0, lid_total_height - 1.5])
                cylinder(h = 1.6, r1 = r_neck_root, r2 = r_lid_major + 0.5);
        }

        // Rounded roof-edge mask: flat disc + torus fillet + straight wall
        union() {
            translate([0, 0, -1])
                cylinder(h = lid_roof_rounding + 1, d = (r_out - lid_roof_rounding) * 2);
            translate([0, 0, lid_roof_rounding])
                torus(r_maj = r_out - lid_roof_rounding, r_min = lid_roof_rounding, center = true);
            translate([0, 0, lid_roof_rounding])
                cylinder(h = lid_total_height - lid_roof_rounding + 1, d = od_cylinder);
        }
    }
}

// =============================================================================
// PROTECTIVE SEPARATOR SLEEVE MODULE (With Large Base Hole & Support Ring)
// =============================================================================
module separator_sleeve() {
    r_sleeve_hole = sleeve_hole_dia / 2;

    sleeve_profile = [
        [r_sleeve_hole, 0],
        [sleeve_od_bot / 2, 0],
        [sleeve_od_top / 2, sleeve_height],
        [sleeve_id_top / 2 + sleeve_rim_chamfer, sleeve_height],
        [sleeve_id_top / 2, sleeve_height - sleeve_rim_chamfer],
        [sleeve_id_bot / 2, sleeve_base_thickness],
        [r_sleeve_hole, sleeve_base_thickness]
    ];

    difference() {
        rotate_extrude() polygon(sleeve_profile);

        for (i = [0 : sleeve_slit_count - 1]) {
            rotate([0, 0, i * (360 / sleeve_slit_count)])
                sleeve_slit_cutter();
        }
    }
}

module sleeve_slit_cutter() {
    z_start = sleeve_slit_z_start;
    z_end   = sleeve_height;
    r       = sleeve_slit_corner_r;
    radial  = sleeve_od_top / 2 + 5;

    union() {
        translate([radial/2, 0, z_start + (z_end - z_start)/2])
            cube([radial, sleeve_slit_width, (z_end - z_start) - r], center=[false, true, false]);
            //cube([radial, sleeve_slit_width, (z_end - z_start) - 2*r], center=[false, true, false]);
        translate([0, 0, z_start + r])
            rotate([0, 90, 0]) cylinder(r = r, h = radial, $fn = 32);
        // Top of slit rounding
        difference() {
            // Encompassing rectangle
            translate([radial/2, -sleeve_slit_width/2-r, z_end -r])
                cube([radial+1, r*2 + sleeve_slit_width, r+1]); // +1 prevents artifacts
            // Round right corner at top
            translate([0, sleeve_slit_width/2+r, z_end-r ])
                rotate([0, 90, 0]) cylinder(r = r, h = radial, $fn = 32);
            // Round left corner at top
            translate([0, -sleeve_slit_width/2-r, z_end-r])
                rotate([0, 90, 0]) cylinder(r = r, h = radial, $fn = 32);
        }
    }
}

// =============================================================================
// GHOST VISUALIZER OF CUPS & SLEEVE (Preview Only)
// =============================================================================
module ghost_assembly() {
    // Separator sleeve 1 (resting on container floor, cushioning Cup 1)
    color([1.0, 0.5, 0.2, 0.7])
        translate([0, 0, base_thickness])
            separator_sleeve();

    // Cup 1 (resting inside Sleeve 1 shelf)
    color([0.2, 0.6, 1.0, 0.35])
        translate([0, 0, base_thickness + sleeve_base_thickness])
            cylinder(h = glass_height, d1 = glass_bot_dia, d2 = glass_top_dia);

    // Separator sleeve 2 sitting on Cup 2 bottom
    color([1.0, 0.5, 0.2, 0.7])
        translate([0, 0, base_thickness + sleeve_base_thickness + (total_glasses_stack_height - glass_height) - sleeve_base_thickness])
            separator_sleeve();

    // Cup 2 (nested inside Cup 1 and inside separator sleeve 2)
    color([0.2, 0.6, 1.0, 0.35])
        translate([0, 0, base_thickness + sleeve_base_thickness + (total_glasses_stack_height - glass_height)])
            cylinder(h = glass_height, d1 = glass_bot_dia, d2 = glass_top_dia);
}

// =============================================================================
// MAIN ASSEMBLY & VIEW SELECTION
// =============================================================================

if (part == "all") {
    // -------------------------------------------------------------------------
    // 2x2 SQUARE GRID LAYOUT (Print Bed Centered)
    // -------------------------------------------------------------------------
    // Top-Left: Container Body (with cylindrical grip flutes)
    translate([-gx, gy, 0]) {
        container_body();
        if ($preview && show_glasses) ghost_assembly();
    }

    // Top-Right: Flush Threaded Lid (upside down for plate texture)
    translate([gx, gy, 0])
        flush_lid();

    // Bottom-Left: Separator Sleeve 1
    translate([-gx, -gy, 0])
        separator_sleeve();

    // Bottom-Right: Separator Sleeve 2
    translate([gx, -gy, 0])
        separator_sleeve();

} else if (part == "container") {
    container_body();
    if ($preview && show_glasses) ghost_assembly();

} else if (part == "lid") {
    // Lid ready for slicing: flat top roof on z = 0 for build-plate texture
    flush_lid();

} else if (part == "sleeve") {
    // Single sleeve centered
    separator_sleeve();
    if ($preview && show_glasses) {
        color([0.2, 0.6, 1.0, 0.35])
            translate([0, 0, sleeve_base_thickness])
                cylinder(h = glass_height, d1 = glass_bot_dia, d2 = glass_top_dia);
    }

} else if (part == "sleeves") {
    // Two sleeves side-by-side
    translate([-(sleeve_od_top / 2 + 6), 0, 0])
        separator_sleeve();
    translate([(sleeve_od_top / 2 + 6), 0, 0])
        separator_sleeve();

} else if (part == "cutaway") {
    // 3/4 cutaway of the fully assembled container with flush lid screwed down on neck
    difference() {
        union() {
            container_body();
            // Invert lid onto container neck
            translate([0, 0, z_shoulder + lid_total_height])
                rotate([180, 0, 0])
                    flush_lid();
        }
        // 90° cutaway wedge
        translate([0, -150, -1])
            cube([150, 300, z_shoulder + lid_total_height + 5]);
    }
    if ($preview && show_glasses) ghost_assembly();
}
