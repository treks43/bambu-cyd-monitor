// ============================================================================
//  BambuCYDMonitor — Under-Monitor Angled Desk Stand & Enclosure (v2.0)
//  100% SUPPORT-FREE FDM Architecture — Zero Floating Regions, All Overhangs <= 45 deg
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  Two Print-Ready Parts (NO SUPPORTS REQUIRED on either part!):
//    1. bambu_cyd_front_bezel.stl : Prints FLAT face-down on Z=0 (textured PEI face!)
//       - 45 deg chamfered screen window, 4x vertical 90 deg M3 PCB standoffs (78x42 mm),
//         vertical nesting flange with side M3 locking bosses & right USB/SD notch.
//    2. bambu_cyd_desk_base.stl   : Prints UPRIGHT flat on desk base Z=0!
//       - Solid 4 mm desk floor, 58 deg tilted open front bay (32 deg overhang),
//         74 deg lower back + 45 deg upper back roof (<= 45 deg everywhere!),
//         vertical cooling/RGB-LED vents (zero bridges), 45 deg peaked rear cable arch,
//         45 deg roofed right-side USB-C/Micro-USB/SD port slot, 2x side M3 locking holes.
//
//  Part selector (override via -D part_mode="..." or include):
//    "assembly"       : Assembled upright on desk (Z=0) for 3D preview
//    "bezel_print"    : Part 1 laid flat face-down on Z=0 (ready to slice)
//    "base_print"     : Part 2 standing upright on desk floor Z=0 (ready to slice)
//    "both_print"     : Both parts laid flat side-by-side on one build plate
// ============================================================================

part_mode = "assembly";

$fn = 64;

// --- ESP32-2432S028R (Heemol 2.8" 2-USB CYD) PCB Dimensions ---
pcb_w           = 86.0;
pcb_h           = 50.0;
pcb_tol         = 0.45;                    // Per-side FDM fit clearance
pcb_pocket_w    = pcb_w + 2 * pcb_tol;     // 86.9 mm
pcb_pocket_h    = pcb_h + 2 * pcb_tol;     // 50.9 mm

// 4x M3 PCB Mounting Bosses (exact Sunton CYD 78.0 x 42.0 mm spacing)
hole_dx         = 78.0;
hole_dy         = 42.0;
boss_od         = 6.4;
boss_id         = 2.75;                    // M3x6 self-tapping (use 4.0 for M3 heat-set)
boss_h          = 4.2;                     // Standoff clears ~3.8 mm TFT glass + tape

// Front Screen Cutout (active LCD 57.6 x 43.2 mm, shifted away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.4;
screen_offset_x = -2.4;
bezel_chamfer   = 1.6;                     // 45 deg front bevel for easy corner touches

// --- 2-Piece Nesting Geometry ---
front_thick     = 2.4;                     // Front bezel face thickness
lip_wall        = 2.2;                     // Bezel nesting flange wall thickness
lip_depth       = 7.0;                     // Depth flange plugs into Desk Base
fit_tol         = 0.25;                    // Per-side slip-fit clearance between bezel & base

lip_od_w        = pcb_pocket_w + 2 * lip_wall;       // 91.3 mm
lip_od_h        = pcb_pocket_h + 2 * lip_wall;       // 55.3 mm

base_cav_w      = lip_od_w + 2 * fit_tol;            // 91.8 mm
base_cav_h      = lip_od_h + 2 * fit_tol;            // 55.8 mm

base_wall       = 3.1;                               // Desk Base outer side/top/rear wall
outer_w         = base_cav_w + 2 * base_wall;        // 98.0 mm
outer_h         = base_cav_h + 2 * base_wall;        // 62.0 mm (along tilted screen face)
outer_radius    = 3.5;

// --- Ergonomics & Under-Monitor Desk Base Profile ---
tilt_angle      = 58.0;                    // Screen pitch above desk (32 deg reclined)
front_chin_h    = 7.5;                     // Front pedestal height (clears bottom PCB edge!)
floor_thick     = 4.0;                     // Solid desk floor thickness
base_depth      = 72.0;                    // Wide anti-tip footprint for resistive touch taps

// Side M3 locking screw position (along tilted face height, above USB cutout)
lock_s_up       = outer_h - 8.5;           // 53.5 mm along face (clear of PCB & USB slot)
lock_depth_in   = front_thick + 3.6;       // 6.0 mm behind outer bezel face (center of flange)

// --- Derived Unit Vectors & Upright Side Profile (Y = front->back, Z = desk->up) ---
uy_up = cos(tilt_angle);                   // 0.5299
uz_up = sin(tilt_angle);                   // 0.8480
uy_in = sin(tilt_angle);                   // 0.8480 (perpendicular INTO case)
uz_in = -cos(tilt_angle);                  // -0.5299

// Outer side-profile key points (all print slopes <= 45 deg overhang when printed on Z=0!)
p_f0_y = 0;                                p_f0_z = 0;
p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;      // (32.85, 60.08)

// Short top rim + 45 deg upper rear slope + steep lower rear wall -> ZERO supports!
p_tb_y = p_tf_y + 8.0;                     p_tb_z = p_tf_z;                        // (40.85, 60.08)
// 45 deg bevel down-and-back until Y = 64.0 (dY = +23.15, dZ = -23.15 -> exact 45 deg!)
p_bm_y = 64.0;                             p_bm_z = p_tb_z - (p_bm_y - p_tb_y);    // (64.0, 36.93)
p_bb_y = base_depth;                       p_bb_z = 0;                             // (72.0, 0) -> 78.8 deg!

// ============================================================================
//  Helper Primitives & Transforms
// ============================================================================

module rounded_rect_2d(w, h, r) {
  offset(r = r)
    offset(delta = -r)
      square([w, h], center = true);
}

// 45-degree peaked roof slot in 2D (centered horizontally at x=0, flat bottom at y=0, total height h)
// Prints 100% support-free in vertical walls (zero horizontal roof bridge!)
module peaked_arch_2d(w, h) {
  shoulder = max(1.0, h - w / 2);
  polygon(points = [
    [-w / 2, 0],
    [ w / 2, 0],
    [ w / 2, shoulder],
    [ 0,     shoulder + w / 2],
    [-w / 2, shoulder]
  ]);
}

// 45-degree teardrop horizontal screw hole (radius r) — prints cleanly without sagging!
module teardrop_hole_2d(r) {
  union() {
    circle(r = r);
    polygon(points = [
      [-r * 0.7071, r * 0.7071],
      [ r * 0.7071, r * 0.7071],
      [ 0,          r * 1.4142]
    ]);
  }
}

// Transform from Screen-Local frame to Upright Desk frame:
// Local X = left(-)/right(+), Local Y = 0..outer_h (bottom->top), Local Z = +outward / -inward
module to_screen_frame() {
  translate([0, p_fb_y, p_fb_z])
    rotate([tilt_angle, 0, 0])
      children();
}

// ============================================================================
//  PART 1: FRONT BEZEL (Defined FLAT face-down on Z=0 for zero-support printing!)
//  In this local print frame:
//    X = left..right (-outer_w/2 .. +outer_w/2)
//    Y = bottom..top (0 .. outer_h)
//    Z = 0 (outer textured front face) -> +Z (grows upward into case!)
// ============================================================================
module front_bezel_print() {
  difference() {
    union() {
      // 1. Flat Front Faceplate (Z = 0 .. front_thick)
      linear_extrude(height = front_thick)
        translate([0, outer_h / 2])
          rounded_rect_2d(outer_w, outer_h, outer_radius);

      // 2. Vertical Perimeter Nesting Flange (Z = front_thick .. front_thick + lip_depth)
      // Surrounds PCB pocket cleanly and slips snugly inside Desk Base front bay!
      translate([0, outer_h / 2, front_thick - 0.1])
        difference() {
          linear_extrude(height = lip_depth + 0.1)
            rounded_rect_2d(lip_od_w, lip_od_h, 2.2);
          translate([0, 0, -0.2])
            linear_extrude(height = lip_depth + 0.6)
              rounded_rect_2d(pcb_pocket_w, pcb_pocket_h, 1.2);
        }

      // 3. Four Vertical M3 PCB Mounting Bosses (exact 78 x 42 mm CYD spacing)
      // Grow straight UP vertically from Z = front_thick — 100% support-free!
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, front_thick - 0.2])
          cylinder(d = boss_od, h = boss_h + 0.2);
      }

      // 4. Two Reinforced Side Screw Pads (inside upper-left & upper-right flange walls)
      // Gives 4.6 mm of solid meat for side M3x6 locking screws!
      for (sx = [-1, 1]) {
        translate([sx * (lip_od_w / 2 - 2.3), lock_s_up, front_thick - 0.1])
          linear_extrude(height = lip_depth + 0.1)
            rounded_rect_2d(4.6, 8.5, 1.2);
      }
    }

    // --- CUTOUTS ---

    // A. Front TFT Screen Opening + 45 deg Chamfered Bezel (on Z=0 face)
    translate([screen_offset_x, outer_h / 2, -0.2]) {
      linear_extrude(height = front_thick + 0.6)
        rounded_rect_2d(screen_w, screen_h, 1.4);
      hull() {
        translate([0, 0, -0.05])
          linear_extrude(height = 0.05)
            rounded_rect_2d(screen_w + 2 * bezel_chamfer, screen_h + 2 * bezel_chamfer, 2.4);
        translate([0, 0, bezel_chamfer + 0.2])
          linear_extrude(height = 0.05)
            rounded_rect_2d(screen_w, screen_h, 1.4);
      }
    }

    // B. Four M3 Self-Tapping Pilot Holes in PCB Standoffs (stop 0.8 mm short of front face)
    for (sx = [-1, 1], sy = [-1, 1]) {
      translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, 0.9])
        cylinder(d = boss_id, h = front_thick + boss_h + 1.0);
    }

    // C. Right-Side (+X) Flange Notch for USB-C + Micro-USB + MicroSD Clearance
    // Open cleanly to the top of the flange so there is ZERO bridge on Part 1!
    translate([pcb_pocket_w / 2 - 1.0, outer_h / 2 - 18.0, front_thick + 0.8])
      cube([lip_wall + 3.0, 34.0, lip_depth + 2.0]);

    // D. Two Horizontal M3 Pilot Holes on Left & Right Flange Sides (for Desk Base locking screws)
    for (sx = [-1, 1]) {
      translate([sx * (lip_od_w / 2 + 0.5), lock_s_up, lock_depth_in])
        rotate([0, sx * (-90), 0])
          cylinder(d = 2.75, h = 6.5);
    }
  }
}

// ============================================================================
//  PART 2: ANGLED DESK BASE (Defined UPRIGHT on desk floor Z=0 — ZERO supports!)
// ============================================================================
module desk_base_upright() {
  // Inner cavity 2D side polygon in (Y, Z):
  // - Bottom stays strictly at Z = floor_thick (4.0 mm solid floor!)
  // - Front exits straight OUT through the tilted open front bay (no front wall!)
  // - Top stays strictly at 45 deg self-supporting slope with zero flat ceiling overhang!
  //   Inner front-top corner sits at base_wall below outer top edge along screen face
  c_tf_y = p_fb_y + (outer_h - base_wall) * uy_up;
  c_tf_z = p_fb_z + (outer_h - base_wall) * uz_up;

  // Inner back wall inset horizontally by ~base_wall / sin(angle)
  // Upper 45 deg inner slope runs from (c_tb_y, c_tf_z) down-and-back at 45 deg to inner mid corner
  c_tb_y = p_tb_y - base_wall * 1.42;            // ~39.95 mm (only ~6.5 mm short top span from c_tf_y!)
  c_tb_z = c_tf_z;                               // ~57.45 mm
  // Lower inner back wall runs from (base_depth - 3.6, floor_thick) up parallel to outer lower back
  c_bb_y = base_depth - 3.6;                     // 68.4 mm
  c_bb_z = floor_thick;                          // 4.0 mm
  c_bm_y = p_bm_y - 3.6;                         // 60.4 mm
  c_bm_z = c_tb_z - (c_bm_y - c_tb_y);           // exact 45 deg slope! (~37.0 mm)

  // Front opening extended outward by -10 mm along (-uy_in, -uz_in) so boolean cut is non-coplanar
  c_fb_y = -6.0;
  c_fb_z = floor_thick;
  c_fo_y = c_tf_y - 10.0 * uy_in;
  c_fo_z = c_tf_z - 10.0 * uz_in;

  // Offset the entire Desk Base backward along u_in by front_thick so the Front Bezel sits FLUSH!
  // Actually: we slice the front face of the Desk Base back by front_thick along u_in!
  difference() {
    // 1. Solid Swept Under-Monitor Desk Body (starts at Z=0, front face inset by front_thick)
    intersection() {
      // Side profile extruded across outer_w (X)
      rotate([90, 0, 90])
        linear_extrude(height = outer_w, center = true)
          polygon(points = [
            [p_f0_y, p_f0_z],
            [p_fb_y, p_fb_z],
            [p_tf_y, p_tf_z],
            [p_tb_y, p_tb_z],
            [p_bm_y, p_bm_z],
            [p_bb_y, p_bb_z]
          ]);

      // Trim front face cleanly back by front_thick so Part 1 (Front Bezel) seats flush!
      // Also rounds outer left/right corners along the tilted profile to match Part 1!
      to_screen_frame()
        translate([0, outer_h / 2, -100 - front_thick])
          linear_extrude(height = 100)
            rounded_rect_2d(outer_w, outer_h + 18, outer_radius);
    }

    // 2. Main Open-Front Electronics Bay (strictly >= floor_thick, 45 deg self-supporting roof!)
    intersection() {
      rotate([90, 0, 90])
        linear_extrude(height = base_cav_w, center = true)
          polygon(points = [
            [c_fb_y, c_fb_z],
            [c_fo_y, c_fo_z],
            [c_tf_y, c_tf_z],
            [c_tb_y, c_tb_z],
            [c_bm_y, c_bm_z],
            [c_bb_y, c_bb_z]
          ]);

      // Match rounded inner corners of Front Bezel nesting flange (base_cav_w x base_cav_h)
      to_screen_frame()
        translate([0, outer_h / 2, -110])
          linear_extrude(height = 120)
            rounded_rect_2d(base_cav_w, base_cav_h, 2.2);
    }

    // 3. Right-Side (+X) USB-C + Micro-USB + MicroSD Open-Front Port Cutout
    // Extends cleanly from front bezel seam backward 15 mm, with a 45 deg roof for ZERO overhang!
    translate([base_cav_w / 2 - 1.5, 0, 0]) {
      // Positioned in upright (Y, Z) so top roof is strictly 45 deg above horizontal!
      // Spans the right-side PCB port zone behind the bezel (Z = 14..42 mm, Y = 14..38 mm)
      rotate([90, 0, 90])
        linear_extrude(height = base_wall + 4.0)
          polygon(points = [
            [8.0,  16.0],   // front-bottom (exits open front edge)
            [29.0, 16.0],   // back-bottom
            [36.0, 23.0],   // 45 deg rear-bottom ramp
            [36.0, 34.0],   // back-top
            [24.0, 46.0],   // 45 deg self-supporting roof! (dZ=+12, dY=-12 -> exact 45 deg!)
            [18.0, 46.0]    // exits open front edge
          ]);
    }

    // 4. Vertical Rear Cooling & Onboard RGB-LED Ambient Glow Slots (7x)
    // Positioned cleanly above the rear cable arch peak with solid wall separation
    for (i = [-3 : 3]) {
      translate([i * 9.5, base_depth - 14.0, 25.0])
        rotate([90, 0, 0])
          linear_extrude(height = 24.0, center = true)
            rounded_rect_2d(4.0, 14.0, 1.9);
    }

    // 5. Rear Desk-Level Cable Routing Pass-Through (45 deg Peaked Arch — ZERO bridge!)
    translate([0, base_depth - 4.0, -0.5])
      rotate([90, 0, 0])
        linear_extrude(height = 20.0, center = true)
          peaked_arch_2d(16.0, 14.0);

    // 6. Two Side M3 Locking Screw Holes (Teardrop profile — zero sagging!)
    to_screen_frame() {
      for (sx = [-1, 1]) {
        translate([sx * (base_cav_w / 2 - 0.5), lock_s_up, -lock_depth_in])
          rotate([0, sx * 90, 0]) {
            // Clearance shaft
            linear_extrude(height = base_wall + 2.0)
              teardrop_hole_2d(1.7);
            // Countersink recess on outer wall
            translate([0, 0, base_wall - 1.2])
              cylinder(d1 = 3.4, d2 = 6.2, h = 2.0);
          }
      }
    }

    // 7. Four Shallow Anti-Slip Rubber-Foot Locating Pockets (Ø10.2 x 0.8 mm on Z=0)
    for (fx = [-35.0, 35.0], fy = [16.0, base_depth - 14.0]) {
      translate([fx, fy, -0.4])
        cylinder(d = 10.2, h = 1.2);
    }
  }
}

// ============================================================================
//  Build Selector
// ============================================================================

if (part_mode == "bezel_print") {
  // Part 1: Flat face-down on Z=0 — ZERO supports!
  front_bezel_print();
}
else if (part_mode == "base_print") {
  // Part 2: Upright flat on desk floor Z=0 — ZERO supports!
  desk_base_upright();
}
else if (part_mode == "both_print") {
  // Single build plate layout (both flat on Z=0, side by side)
  translate([0, -base_depth - 6, 0])
    desk_base_upright();
  translate([0, 6, 0])
    front_bezel_print();
}
else {
  // "assembly": Upright on desk (Z=0) showing how Part 1 plugs into Part 2
  color("#1E242C")
    desk_base_upright();

  // Mount Part 1 (Front Bezel) flush on the 58 deg front opening (0.05 mm anti-coplanar gap)
  color("#00AE42")
    to_screen_frame()
      translate([0, 0, 0.05])
        mirror([0, 0, 1])
          front_bezel_print();
}
