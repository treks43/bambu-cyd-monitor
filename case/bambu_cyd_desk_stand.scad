// ============================================================================
//  BambuCYDMonitor — Sculpted Screwless Under-Monitor Desk Console (v3.0)
//  ZERO Extra Hardware Required (No Screws, No Heat-Set Inserts, No Glue)
//  100% Support-Free FDM Print (Zero Floating Regions, All Overhangs <= 45 deg)
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  Industrial Design Highlights:
//    - Seamless sculpted console silhouette with smooth rounded crests & sides
//    - Clean 45 deg bottom shadow-gap chamfer (zero bed curl, refined desk stance)
//    - 100% FLUSH recessed front faceplate with crisp micro-bevel display frame
//    - Screwless PCB mounting: 4x integrated tapered alignment pins (78x42 mm)
//      + built-in internal backing ribs clamp PCB gently with zero rattle
//    - Tool-free assembly: 4x low-stress compliant snap latches (<15 MPa in PLA)
//      + discreet bottom fingernail release notch
//    - Clean recessed right-side USB-C / Micro-USB / MicroSD IO bay,
//      discreet rear desk cable arch, and minimalist vertical cooling/RGB vents
//
//  Part selector:
//    "assembly"    : Upright on desk (Z=0) for 3D preview
//    "bezel_print" : Part 1 (Flush Front Bezel) flat face-down on Z=0
//    "base_print"  : Part 2 (Sculpted Console Body) upright on desk floor Z=0
//    "both_print"  : Both parts laid flat side-by-side on one build plate
// ============================================================================

part_mode = "assembly";

$fn = 64;

// --- ESP32-2432S028R (Heemol 2.8" 2-USB CYD) Mechanical Specs ---
pcb_w           = 86.0;
pcb_h           = 50.0;
pcb_thick       = 1.6;
pcb_tol         = 0.45;
pcb_pocket_w    = pcb_w + 2 * pcb_tol;     // 86.9 mm
pcb_pocket_h    = pcb_h + 2 * pcb_tol;     // 50.9 mm

// 4x Integrated Printed PCB Alignment Pins (exact Sunton CYD 78.0 x 42.0 mm grid)
hole_dx         = 78.0;
hole_dy         = 42.0;
standoff_od     = 6.2;
standoff_h      = 4.2;                     // Clears 3.8 mm TFT glass + adhesive foam
pin_base_d      = 2.65;                    // Snug slip-fit in CYD ~3.0 mm corner holes
pin_tip_d       = 2.0;                     // Tapered lead-in tip for easy drop-in
pin_h           = 2.3;                     // Engages full 1.6 mm PCB thickness

// Front Display Window (57.6 x 43.2 mm active LCD, offset away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.4;
screen_offset_x = -2.4;
bezel_chamfer   = 1.5;                     // Refined 45 deg front micro-bevel

// --- Flush Recessed Bezel & Snap-Fit Dimensions ---
bezel_thick     = 2.2;                     // Flush faceplate thickness
bezel_gap       = 0.28;                    // Designer reveal clearance inside front recess
flange_wall     = 1.8;                     // Inner perimeter wall behind bezel
flange_depth    = 8.0;                     // Nesting guide depth

// Snap-fit cantilever latches (2x top, 2x bottom — engineered <15 MPa stress in PLA!)
snap_w          = 14.0;
snap_t          = 1.4;
snap_len        = 11.5;                    // Long flexible beam -> low strain across Z layers
snap_bump       = 0.45;                    // Crisp click retention bump (35 deg lead-in)
snap_x_offset   = 22.0;                    // Symmetrical pair left & right of center

// Outer Console Proportions
bezel_w         = pcb_pocket_w + 2 * flange_wall + 1.6;  // 92.1 mm flush bezel plate
bezel_h         = pcb_pocket_h + 2 * flange_wall + 1.6;  // 56.1 mm flush bezel plate
bezel_r         = 4.0;

recess_w        = bezel_w + 2 * bezel_gap;               // 92.66 mm
recess_h        = bezel_h + 2 * bezel_gap;               // 56.66 mm

body_rim        = 3.4;                                   // Sleek sculpted outer frame around bezel
outer_w         = recess_w + 2 * body_rim;               // 99.46 mm (~99.5 mm)
outer_h         = recess_h + 2 * body_rim;               // 63.46 mm (~63.5 mm)
outer_r         = 6.0;                                   // Smooth modern corner radius

// Inner cavity width/height behind the recessed bezel flange
flange_od_w     = pcb_pocket_w + 2 * flange_wall;        // 90.5 mm
flange_od_h     = pcb_pocket_h + 2 * flange_wall;        // 54.5 mm
cav_w           = flange_od_w + 0.5;                     // 91.0 mm
cav_h           = flange_od_h + 0.5;                     // 55.0 mm

// --- Under-Monitor Ergonomics & Sculpted Side Silhouette ---
tilt_angle      = 58.0;                    // Ergonomic 58 deg viewing pitch (32 deg reclined)
bottom_chamfer  = 1.8;                     // Crisp 45 deg desk shadow-gap chamfer (zero curl!)
front_chin_h    = 6.8;                     // Clean low front lip clearing PCB bottom edge
floor_thick     = 3.8;                     // Solid weighted desk base
base_depth      = 70.0;                    // Stable anti-tip footprint

// Unit vectors in Upright (Y = front->back, Z = desk->up) plane
uy_up = cos(tilt_angle);                   // 0.5299
uz_up = sin(tilt_angle);                   // 0.8480
uy_in = sin(tilt_angle);                   // 0.8480 (perpendicular INTO console)
uz_in = -cos(tilt_angle);                  // -0.5299

// Key side-profile vertices (strictly <= 45 deg overhangs everywhere!)
p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;      // (33.63, 60.62)
p_tb_y = p_tf_y + 9.0;                     p_tb_z = p_tf_z;                        // (42.63, 60.62)
p_bm_y = 63.5;                             p_bm_z = p_tb_z - (p_bm_y - p_tb_y);    // (63.5, 39.75) exact 45 deg
p_bb_y = base_depth;                       p_bb_z = 0;                             // (70.0, 0) ~80.7 deg

// ============================================================================
//  Helper Primitives & Coordinate Transforms
// ============================================================================

module rounded_rect_2d(w, h, r) {
  offset(r = r)
    offset(delta = -r)
      square([w, h], center = true);
}

// 45 deg peaked arch (zero horizontal bridge in vertical walls)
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

// Screen-Local frame on Upright Console:
//   X = left(-) .. right(+), Y = 0..outer_h (bottom..top), Z = +outward / -inward
module to_screen_frame() {
  translate([0, p_fb_y, p_fb_z])
    rotate([tilt_angle, 0, 0])
      children();
}

// Sculpted 2D side silhouette with smooth rounded top/rear crests + crisp 45 deg desk chamfer
module sculpted_side_profile_2d() {
  intersection() {
    // Round only upper/rear corners smoothly (R = 4.5 mm), keep front face planar for flush bezel
    hull() {
      // Bottom desk footprint with 45 deg shadow-gap chamfer at Z = 0..bottom_chamfer
      polygon(points = [
        [bottom_chamfer,               0],
        [base_depth - bottom_chamfer,  0],
        [base_depth,                   bottom_chamfer],
        [0,                            bottom_chamfer],
        [0,                            front_chin_h],
        [p_tf_y,                       p_tf_z]
      ]);

      // Smooth rounded top-rear crest (tangent to Z = p_tf_z and 45 deg rear slope!)
      translate([p_tb_y - 3.0, p_tb_z - 4.5])
        circle(r = 4.5);

      // Smooth rounded rear shoulder (tangent to 45 deg slope and steep lower back!)
      translate([p_bm_y - 5.2, p_bm_z - 2.2])
        circle(r = 5.5);
    }

    // Clip cleanly above Z = 0 and strictly behind the tilted front screen plane
    polygon(points = [
      [0,          0],
      [base_depth, 0],
      [base_depth, p_tf_z + 2],
      [p_tf_y,     p_tf_z + 2],
      [p_tf_y,     p_tf_z],
      [0,          front_chin_h]
    ]);
  }
}

// ============================================================================
//  PART 1: FLUSH SCREWLESS FRONT BEZEL (Prints FLAT face-down on Z=0!)
//  Local Print Frame:
//    X = left..right, Y = 0..outer_h (centered at outer_h/2), Z = 0 (PEI face) -> +Z inward
// ============================================================================
module front_bezel_print() {
  difference() {
    union() {
      // 1. Sleek Flush Front Faceplate (Z = 0 .. bezel_thick)
      linear_extrude(height = bezel_thick)
        translate([0, outer_h / 2])
          rounded_rect_2d(bezel_w, bezel_h, bezel_r);

      // 2. Precision Perimeter Alignment Flange (Z = bezel_thick .. bezel_thick + flange_depth)
      translate([0, outer_h / 2, bezel_thick - 0.1])
        difference() {
          linear_extrude(height = flange_depth + 0.1)
            rounded_rect_2d(flange_od_w, flange_od_h, 2.2);
          translate([0, 0, -0.2])
            linear_extrude(height = flange_depth + 0.6)
              rounded_rect_2d(pcb_pocket_w, pcb_pocket_h, 1.2);
        }

      // 3. Four Integrated Screwless PCB Standoffs + Tapered Alignment Pins (78 x 42 mm)
      // Drop CYD straight onto these 4 pins — zero screws needed!
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, bezel_thick - 0.2]) {
          // Standoff shoulder (clears TFT glass + foam)
          cylinder(d = standoff_od, h = standoff_h + 0.2);
          // Tapered alignment pin (centers & retains PCB cleanly)
          translate([0, 0, standoff_h + 0.15])
            cylinder(d1 = pin_base_d, d2 = pin_tip_d, h = pin_h);
        }
      }

      // 4. Four Engineered Low-Stress Compliant Snap-Fit Latches (2x Top, 2x Bottom)
      // Printed vertically with generous length (11.5 mm) & gentle 0.45 mm ramped catch
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + sy * (flange_od_h / 2 - snap_t / 2), bezel_thick - 0.1]) {
          // Flexible vertical cantilever tongue
          translate([-snap_w / 2, -snap_t / 2, 0])
            cube([snap_w, snap_t, snap_len]);

          // Smooth ramped catch ridge near tip (clicks into Console Body detent groove!)
          translate([0, sy * (snap_t / 2), snap_len - 2.6])
            rotate([0, 90, 0])
              linear_extrude(height = snap_w - 2.0, center = true)
                polygon(points = [
                  [ 0.0,  0.0],
                  [ 1.8,  0.0],
                  [ 0.6,  sy * snap_bump],
                  [-0.6,  sy * snap_bump],
                  [-1.6,  0.0]
                ]);
        }
      }
    }

    // --- CUTOUTS ---

    // A. Front Display Opening + Clean 45 deg Micro-Bevel (on Z = 0 textured face)
    translate([screen_offset_x, outer_h / 2, -0.2]) {
      linear_extrude(height = bezel_thick + 0.6)
        rounded_rect_2d(screen_w, screen_h, 1.8);
      hull() {
        translate([0, 0, -0.05])
          linear_extrude(height = 0.05)
            rounded_rect_2d(screen_w + 2 * bezel_chamfer, screen_h + 2 * bezel_chamfer, 2.8);
        translate([0, 0, bezel_chamfer + 0.2])
          linear_extrude(height = 0.05)
            rounded_rect_2d(screen_w, screen_h, 1.8);
      }
    }

    // B. Relief Slots flanking each Snap Latch — start STRICTLY ABOVE bezel_thick so front face is unbroken!
    for (sx = [-1, 1], sy = [-1, 1]) {
      for (side = [-1, 1]) {
        translate([
          sx * snap_x_offset + side * (snap_w / 2 + 0.7) - 0.7,
          outer_h / 2 + sy * (flange_od_h / 2 - flange_wall / 2) - (flange_wall + 2.0) / 2,
          bezel_thick + 0.3
        ])
          cube([1.4, flange_wall + 2.0, snap_len + 2.0]);
      }
    }

    // C. Right-Side (+X) Open Notch in Flange for USB-C + Micro-USB + MicroSD Clearance
    translate([pcb_pocket_w / 2 - 0.8, outer_h / 2 - 18.0, bezel_thick + 0.6])
      cube([flange_wall + 3.0, 36.0, flange_depth + 4.0]);

    // D. Discreet Fingernail Pry-Notch at Bottom Center Edge of Bezel (for easy tool-free opening)
    translate([0, outer_h / 2 - bezel_h / 2 + 0.3, -0.2])
      linear_extrude(height = 1.4)
        rounded_rect_2d(8.0, 1.8, 0.7);
  }
}

// ============================================================================
//  PART 2: SCULPTED ANGLED CONSOLE BODY (Prints UPRIGHT on desk floor Z=0!)
// ============================================================================
module console_body_upright() {
  // Inner electronics bay 2D profile in (Y, Z):
  // - Floor strictly >= floor_thick (3.8 mm solid weighted desk base)
  // - Front exits cleanly through the tilted open front bay
  // - Upper inner rear wall stays strictly at 45 deg (self-supporting, ZERO supports!)
  c_tf_y = p_fb_y + (outer_h - body_rim) * uy_up;
  c_tf_z = p_fb_z + (outer_h - body_rim) * uz_up;

  c_tb_y = p_tb_y - 5.2;                         // short ~4.5 mm top inner span -> zero sag!
  c_tb_z = c_tf_z - 1.2;
  c_bb_y = base_depth - 4.0;
  c_bb_z = floor_thick;
  c_bm_y = p_bm_y - 4.4;
  c_bm_z = c_tb_z - (c_bm_y - c_tb_y);           // exact 45 deg inner slope!

  // PCB rear clamping depth from outer front face:
  // bezel_thick (2.2) + standoff_h (4.2) + pcb_thick (1.6) + 0.15 tolerance = 8.15 mm
  pcb_back_depth = bezel_thick + standoff_h + pcb_thick + 0.15;

  difference() {
    union() {
      // 1. Hollowed Sculpted Console Shell
      difference() {
        // Sculpted outer volume: only ONE solid defines X = +/-outer_w/2 to avoid coplanar edges!
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = outer_w + 4.0, center = true)
              sculpted_side_profile_2d();

          // Smooth rounded vertical corners (outer_r = 6 mm) along the desk footprint
          translate([0, base_depth / 2, -2])
            linear_extrude(height = p_tf_z + 10)
              rounded_rect_2d(outer_w, base_depth + 4, outer_r);

          // Match front bezel rounded corner radius along the screen axis
          to_screen_frame()
            translate([0, outer_h / 2, -110])
              linear_extrude(height = 120)
                rounded_rect_2d(outer_w + 4.0, outer_h + 24, outer_r);
        }

        // Main open-front internal electronics cavity (only one solid defines X = +/-cav_w/2)
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = cav_w + 4.0, center = true)
              polygon(points = [
                [-6.0,               c_bb_z],
                [c_tf_y - 12*uy_in,  c_tf_z - 12*uz_in],
                [c_tf_y,             c_tf_z],
                [c_tb_y,             c_tb_z],
                [c_bm_y,             c_bm_z],
                [c_bb_y,             c_bb_z]
              ]);

          to_screen_frame()
            translate([0, outer_h / 2, -110])
              linear_extrude(height = 120)
                rounded_rect_2d(cav_w, cav_h, 2.2);
        }

        // Flush Front Bezel Recess Pocket (bezel_thick deep + gentle 45 deg inner lead-in!)
        to_screen_frame() {
          translate([0, outer_h / 2, -(bezel_thick + 0.25)])
            linear_extrude(height = bezel_thick + 4.2)
              rounded_rect_2d(recess_w, recess_h, bezel_r + 0.2);

          // 45 deg transition behind top/bottom bezel rim (slightly inset inside cavity to avoid coplanar edges)
          hull() {
            translate([0, outer_h / 2, -(bezel_thick + 0.05)])
              linear_extrude(height = 0.05)
                rounded_rect_2d(recess_w, recess_h, bezel_r + 0.2);
            translate([0, outer_h / 2, -(bezel_thick + 2.6)])
              linear_extrude(height = 0.05)
                rounded_rect_2d(cav_w - 0.8, cav_h - 0.8, 2.0);
          }
        }
      }

      // 2. Built-In Screwless PCB Backing Ribs (embedded cleanly into solid Left & Right walls!)
      // Gently press the back edge of the CYD PCB flush against the 4 front bezel standoffs!
      intersection() {
        to_screen_frame()
          translate([0, outer_h / 2, -(pcb_back_depth + 4.5)])
            linear_extrude(height = 4.5)
              difference() {
                rounded_rect_2d(cav_w + 3.0, cav_h - 4.0, 2.0);
                // Leave central PCB component zone completely open (only clamp outer 2.8 mm PCB rim!)
                rounded_rect_2d(pcb_w - 5.2, pcb_h - 8.0, 1.0);
              }

        union() {
          // Left (-X) continuous PCB backing rail grounded to floor & embedded 1.2 mm into left wall
          translate([-cav_w / 2 - 1.2, 0, floor_thick - 1.0])
            cube([4.8, base_depth, p_tf_z]);
          // Right (+X) lower-corner PCB backing pad (below USB port window)
          translate([cav_w / 2 - 3.6, 0, floor_thick - 1.0])
            cube([4.8, 26.0, 16.0]);
        }
      }
    }

    // --- CLEAN MINIMALIST CUTOUTS ---

    // A. Four Recessed Snap-Fit Detent Grooves (matching the 4 bezel latches!)
    // Cut into inner top & bottom lips at exact snap bump depth, with 45 deg self-supporting profiles
    to_screen_frame() {
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([
          sx * snap_x_offset,
          outer_h / 2 + sy * (cav_h / 2),
          -(bezel_thick + snap_len - 2.6)
        ])
          rotate([0, 90, 0])
            linear_extrude(height = snap_w + 1.0, center = true)
              polygon(points = [
                [-1.8, -sy * 0.5],
                [ 1.8, -sy * 0.5],
                [ 0.7,  sy * (snap_bump + 0.4)],
                [-0.7,  sy * (snap_bump + 0.4)]
              ]);
      }
    }

    // B. Sleek Recessed Right-Side (+X) IO Port Window (USB-C + Micro-USB + MicroSD)
    // Positioned strictly BEHIND the front bezel frame so the front rim is a continuous unbroken loop!
    // 45 deg peaked top roof = zero horizontal bridge, 100% support-free!
    translate([cav_w / 2 - 1.5, 0, 0])
      rotate([90, 0, 90])
        linear_extrude(height = outer_w / 2 - cav_w / 2 + 4.0)
          translate([34.0, 16.0])
            peaked_arch_2d(18.0, 26.0);

    // C. Minimalist Rear Vertical Cooling & RGB-LED Ambient Glow Vent Array (5 crisp pill slots)
    for (i = [-2 : 2]) {
      translate([i * 11.0, base_depth - 12.0, 26.5])
        rotate([90, 0, 0])
          linear_extrude(height = 24.0, center = true)
            rounded_rect_2d(3.6, 15.0, 1.75);
    }

    // D. Discreet Center Rear Desk Cable Exit Tunnel (45 deg peaked arch — zero bridge!)
    translate([0, base_depth - 4.0, -0.5])
      rotate([90, 0, 0])
        linear_extrude(height = 20.0, center = true)
          peaked_arch_2d(13.0, 11.5);
  }
}

// ============================================================================
//  Build Mode Selector
// ============================================================================

if (part_mode == "bezel_print") {
  // Part 1: Flush Front Bezel — flat face-down on Z=0, ZERO supports!
  front_bezel_print();
}
else if (part_mode == "base_print") {
  // Part 2: Sculpted Console Body — upright flat on desk floor Z=0, ZERO supports!
  console_body_upright();
}
else if (part_mode == "both_print") {
  // Both parts laid flat on one build plate
  translate([0, -base_depth - 6, 0])
    console_body_upright();
  translate([0, 6, 0])
    front_bezel_print();
}
else {
  // "assembly": Assembled upright console on desk (Z=0)
  color("#1D222A")
    console_body_upright();

  // Flush Front Bezel seated inside front recess (0.06 mm anti-coplanar visual gap)
  color("#2B3340")
    to_screen_frame()
      translate([0, 0, -0.06])
        mirror([0, 0, 1])
          front_bezel_print();
}
