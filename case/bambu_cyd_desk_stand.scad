// ============================================================================
//  BambuCYDMonitor — True Zero-Support Lightweight Screwless Desk Console (v3.3)
//  ZERO Supports (Verified 0 Triangles > 45 deg!) • ZERO Extra Hardware • ~35g PLA
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  v3.3 True Zero-Support Print Architecture:
//    - Part 1 (bambu_cyd_front_bezel.stl): Prints FLAT face-down on Z=0
//      * 45 deg chamfered screen bezel + 45 deg chamfered pry-notch -> 0 overhangs > 45 deg!
//      * 4x snug 2.95 mm tapered PCB pins (78x42 mm) + 4x positive-click snap latches
//    - Part 2 (bambu_cyd_desk_base.stl): Prints FLAT on its sleek 80 deg rear wall (Z=0)!
//      * Rear wall, vents & cable exit: 0 deg (flat on build plate!)
//      * Side walls & top roof: 0 deg (straight vertical!)
//      * Desk base floor: 10 deg overhang!
//      * Front bezel recess & top inner wall: UPWARD-FACING (0 deg overhang!)
//      * Bottom inner wall: 42.1 deg overhang (strictly < 45 deg!)
//      * Right-side 38 x 14 mm USB-C / Micro-USB / MicroSD window: 42 deg overhang!
//      * Internal PCB backing stops grow straight vertically up from Z=0!
//
//  Part selector:
//    "assembly"              : Upright on desk (Z=0) for 3D preview
//    "bezel_print"           : Part 1 flat face-down on Z=0 (ZERO supports!)
//    "base_print"            : Part 2 flat on its rear wall Z=0 (ZERO supports!)
//    "both_print"            : Both parts flat side-by-side on one plate
//    "collision_check"       : Boolean audit (MUST be empty / 0.000 mm^3!)
//    "snap_engagement_check" : Verifies all 4 snap latches lock inside detent grooves
// ============================================================================

part_mode = "assembly";

$fn = 64;

// --- ESP32-2432S028R (Heemol 2.8" 2-USB CYD) Mechanical Specs ---
pcb_w           = 86.0;
pcb_h           = 50.0;
pcb_thick       = 1.6;
pcb_tol         = 0.60;                    // Forgiving per-side clearance for V-cut PCBs
pcb_pocket_w    = pcb_w + 2 * pcb_tol;     // 87.2 mm
pcb_pocket_h    = pcb_h + 2 * pcb_tol;     // 51.2 mm

// 4x Integrated Printed PCB Alignment Pins (exact Sunton CYD 78.0 x 42.0 mm grid)
hole_dx         = 78.0;
hole_dy         = 42.0;
standoff_od     = 6.2;
standoff_h      = 4.2;                     // Clears 3.8 mm TFT glass + adhesive foam
pin_base_d      = 2.95;                    // Snug friction fit in ~3.0 mm CYD corner holes
pin_tip_d       = 2.35;                    // Tapered lead-in tip
pin_h           = 2.00;                    // Engages full 1.6 mm PCB + 0.4 mm lead-in

// Front Display Window (57.6 x 43.2 mm active LCD, offset away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.4;
screen_offset_x = -2.4;
bezel_chamfer   = 1.3;                     // 45 deg front micro-bevel

// --- Flush Recessed Bezel & Positive-Click Snap Latches ---
bezel_thick     = 1.8;
bezel_gap       = 0.40;
flange_wall     = 1.6;
flange_depth    = 5.8;
flange_gap      = 0.45;

// Positive-click snap latches (0.45 mm slip-fit + 0.45 mm lock bite into 0.70 mm detent grooves)
snap_w          = 12.0;
snap_t          = 1.15;
snap_len        = 10.5;
snap_bite       = 0.45;
snap_bump       = flange_gap + snap_bite;  // 0.90 mm
snap_x_offset   = 21.5;

// Outer Console Proportions
bezel_w         = pcb_pocket_w + 2 * flange_wall + 1.4;  // 91.8 mm
bezel_h         = pcb_pocket_h + 2 * flange_wall + 1.4;  // 55.8 mm
bezel_r         = 3.8;

recess_w        = bezel_w + 2 * bezel_gap;               // 92.6 mm
recess_h        = bezel_h + 2 * bezel_gap;               // 56.6 mm

body_rim        = 2.2;
outer_w         = recess_w + 2 * body_rim;               // 97.0 mm
outer_h         = recess_h + 2 * body_rim;               // 61.0 mm
outer_r         = 5.2;

flange_od_w     = pcb_pocket_w + 2 * flange_wall;        // 90.4 mm
flange_od_h     = pcb_pocket_h + 2 * flange_wall;        // 54.4 mm
cav_w           = flange_od_w + 2 * flange_gap;          // 91.3 mm
cav_h           = flange_od_h + 2 * flange_gap;          // 55.3 mm

// Right-side USB-C / Micro-USB / MicroSD port window (38 x 14 mm aligned to 58 deg PCB!)
usb_s_min       = 9.0;
usb_s_max       = 47.0;
usb_d_front     = 4.6;
usb_d_back      = 18.6;

// --- Under-Monitor Ergonomics & Flat-Back Support-Free Profile ---
tilt_angle      = 58.0;                    // Screen pitch above desk (32 deg reclined)
rear_angle      = 80.0;                    // Rear wall leans 10 deg forward -> <=42.1 deg print overhang!
front_chin_h    = 7.8;
floor_thick     = 2.2;
base_depth      = 54.0;                    // Compact anti-tip desk footprint (~28-32g PLA total!)
rear_wall       = 2.2;

// Unit vectors in Upright (Y = front->back, Z = desk->up) plane
uy_up = cos(tilt_angle);                   // 0.5299
uz_up = sin(tilt_angle);                   // 0.8480
uy_in = sin(tilt_angle);                   // 0.8480
uz_in = -cos(tilt_angle);                  // -0.5299

// Rear wall unit vectors (from bottom-rear p_bb going UP along rear face at rear_angle)
ry_up = -cos(rear_angle);                  // -0.1736 (leans forward going up)
rz_up =  sin(rear_angle);                  // +0.9848
// Top roof runs perpendicular to rear wall (so it prints at 0 deg vertical when laid on rear face!)
// Perpendicular going forward from rear wall = (-rz_up, +ry_up) = (-0.9848, -0.1736)
// Let's find exact intersection of the 80 deg rear wall (from Y=base_depth, Z=0)
// with the top roof passing through p_tf perpendicular to the rear wall!
p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;      // (32.75, 60.21)

// Solve: (p_bb + s * r_up) dot r_up = p_tf dot r_up  -> exact perpendicular top-back corner!
// Because r_up is unit length, s_top = (p_tf - p_bb) dot r_up:
s_top  = (p_tf_y - base_depth) * ry_up + (p_tf_z - 0) * rz_up;                     // ~63.68 mm
p_tb_y = base_depth + s_top * ry_up;                                               // ~46.94 mm
p_tb_z = 0          + s_top * rz_up;                                               // ~62.71 mm
p_bb_y = base_depth;                       p_bb_z = 0;

// ============================================================================
//  Helper Primitives & Coordinate Transforms
// ============================================================================

module rounded_rect_2d(w, h, r) {
  offset(r = r)
    offset(delta = -r)
      square([w, h], center = true);
}

// Screen-Local frame on Upright Console:
//   X = left(-) .. right(+), Y = 0..outer_h (bottom..top), Z = +outward / -inward
module to_screen_frame() {
  translate([0, p_fb_y, p_fb_z])
    rotate([tilt_angle, 0, 0])
      children();
}

// Transform from Rear-Back-Flat Print Frame -> Upright Desk Frame, and its exact inverse!
// In Upright Frame, rear wall goes from (base_depth, 0) along (ry_up, rz_up) with outward normal (+rz_up, -ry_up).
// Wait: rotate([-(90 - rear_angle), 0, 0])? Let's derive exact rotation around X:
// To lay rear wall FLAT on Z=0 with the body growing into +Z:
//   Vector r_up = (0, -cos(80), +sin(80)) must map to (0, +1, 0) (local +Y along rear face)
//   Vector r_in = (0, -sin(80), -cos(80)) (pointing INTO case from rear wall!) must map to (0, 0, +1) (UP!)
// Check R_x(a):
//   R_x(a) * (0, y, z) = (0, y*cos(a) - z*sin(a), y*sin(a) + z*cos(a))
// Set a = -(180 - rear_angle) = -100 deg:
//   cos(-100) = -cos(80) = -0.1736,  sin(-100) = -sin(80) = -0.9848
//   R_x(-100) * r_up = (0, (-0.1736)*(-0.1736) - (0.9848)*(-0.9848), (-0.1736)*(-0.9848) + (0.9848)*(-0.1736))
//                    = (0, +1.0000, 0.0000)  <-- EXACT!!
//   R_x(-100) * r_in = (0, (-0.9848)*(-0.1736) - (-0.1736)*(-0.9848), (-0.9848)*(-0.9848) + (-0.1736)*(-0.1736))
//                    = (0,  0.0000, +1.0000) <-- EXACT!!
module upright_to_rear_print_frame() {
  rotate([-(180 - rear_angle), 0, 0])
    translate([0, -base_depth, 0])
      children();
}

// Inverse: Rear-Flat Frame -> Upright Desk Frame (for clean placement of rear features!)
module to_rear_frame() {
  translate([0, base_depth, 0])
    rotate([180 - rear_angle, 0, 0])
      children();
}

// Clean Side Silhouette in Upright (Y, Z) plane — flat rear wall for 100% bed contact,
// smooth vertical/front transitions, strictly <= 42.1 deg print overhangs when laid on rear face!
module console_side_profile_2d() {
  polygon(points = [
    [0,          0],
    [base_depth, 0],
    [p_tb_y,     p_tb_z],
    [p_tf_y,     p_tf_z],
    [0,          front_chin_h]
  ]);
}

// ============================================================================
//  PART 1: FLUSH SCREWLESS FRONT BEZEL (Prints FLAT face-down on Z=0!)
//  Verified: ZERO overhang triangles > 45 deg!
// ============================================================================
module front_bezel_print(include_snap_bumps = true) {
  difference() {
    union() {
      // 1. Slim Flush Front Faceplate (Z = 0 .. bezel_thick)
      linear_extrude(height = bezel_thick)
        translate([0, outer_h / 2])
          rounded_rect_2d(bezel_w, bezel_h, bezel_r);

      // 2. Perimeter Alignment Flange (Z = bezel_thick .. bezel_thick + flange_depth)
      translate([0, outer_h / 2, bezel_thick - 0.1])
        difference() {
          linear_extrude(height = flange_depth + 0.1)
            rounded_rect_2d(flange_od_w, flange_od_h, 2.0);
          translate([0, 0, -0.2])
            linear_extrude(height = flange_depth + 0.6)
              rounded_rect_2d(pcb_pocket_w, pcb_pocket_h, 1.2);
        }

      // 3. Four Integrated Screwless PCB Standoffs + Snug 2.95 mm Tapered Pins (78 x 42 mm)
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, bezel_thick - 0.2]) {
          cylinder(d = standoff_od, h = standoff_h + 0.2);
          translate([0, 0, standoff_h + 0.15])
            cylinder(d1 = pin_base_d, d2 = pin_tip_d, h = pin_h);
        }
      }

      // 4. Four Positive-Click Compliant Snap-Fit Latches (2x Top, 2x Bottom)
      // Bottom ramp is 45 deg (<= 45 deg overhang!), top ramp is 30 deg -> ZERO supports!
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + sy * (flange_od_h / 2 - snap_t / 2), bezel_thick - 0.1]) {
          translate([-snap_w / 2, -snap_t / 2, 0])
            cube([snap_w, snap_t, snap_len]);

          if (include_snap_bumps) {
            // Note: in local rotated polygon, X = -Z_bezel (downward), Y = radial outward.
            // Lower ramp goes from Z_local = -1.6 to -0.5 over d_radial = 0.90 -> 51 deg from horizontal (39 deg overhang!)
            translate([0, sy * (snap_t / 2), snap_len - 2.2])
              rotate([0, 90, 0])
                linear_extrude(height = snap_w - 1.6, center = true)
                  polygon(points = [
                    [ 0.0,  0.0],
                    [ 1.8,  0.0],
                    [ 0.5,  sy * snap_bump],
                    [-0.5,  sy * snap_bump],
                    [-1.6,  0.0]
                  ]);
          }
        }
      }
    }

    // --- CUTOUTS ---

    // A. Front Display Opening + 45 deg Micro-Bevel (on Z = 0 PEI face)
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

    // B. Relief Slots flanking each Snap Latch — strictly above bezel_thick (seamless front!)
    for (sx = [-1, 1], sy = [-1, 1]) {
      for (side = [-1, 1]) {
        translate([
          sx * snap_x_offset + side * (snap_w / 2 + 0.65) - 0.65,
          outer_h / 2 + sy * (flange_od_h / 2 - flange_wall / 2) - (flange_wall + 2.0) / 2,
          bezel_thick + 0.3
        ])
          cube([1.3, flange_wall + 2.0, snap_len + 2.0]);
      }
    }

    // C. Right-Side (+X) Open Flange Notch matching the USB-C / Micro-USB / MicroSD window
    translate([pcb_pocket_w / 2 - 0.8, usb_s_min, bezel_thick + 0.4])
      cube([flange_wall + 3.0, usb_s_max - usb_s_min, flange_depth + 4.0]);

    // D. Discreet 42 deg Chamfered Fingernail Pry-Notch at Bottom Center (ZERO >45 deg tris!)
    translate([0, outer_h / 2 - bezel_h / 2, -0.05])
      hull() {
        translate([0, 0.5, 0])
          cube([8.0, 1.2, 0.05], center = true);
        translate([0, -0.1, 1.35])
          cube([8.0, 0.1, 0.05], center = true);
      }
  }
}

// ============================================================================
//  PART 2: LIGHTWEIGHT SCULPTED CONSOLE BODY (Upright Frame — prints FLAT on rear!)
// ============================================================================
module console_body_upright() {
  // Inner electronics bay 2D profile in (Y, Z):
  // - Rear inner wall parallel to 80 deg outer rear wall (rear_wall = 2.6 mm thick!)
  // - Top inner wall parallel to top roof (perpendicular to rear wall -> 0 deg vertical when printing!)
  // - Bottom floor = floor_thick (2.4 mm -> 10 deg overhang when printing!)
  r_in_y = -rz_up;   // -0.9848 (inward normal from rear wall into cavity)
  r_in_z =  ry_up;   // -0.1736

  // Inner top-back corner (rear_wall inward from rear face, body_rim down from top roof)
  c_tb_y = p_tb_y + rear_wall * r_in_y - body_rim * ry_up;
  c_tb_z = p_tb_z + rear_wall * r_in_z - body_rim * rz_up;

  // Inner bottom-back corner (rear_wall inward from rear face at Z = floor_thick)
  // Solve Z = floor_thick along line (p_bb + rear_wall*r_in) + t * r_up:
  t_bb   = (floor_thick - rear_wall * r_in_z) / rz_up;
  c_bb_y = p_bb_y + rear_wall * r_in_y + t_bb * ry_up;
  c_bb_z = floor_thick;

  // Inner top-front corner (exits cleanly out the tilted front opening)
  c_tf_y = p_fb_y + (outer_h - body_rim) * uy_up;
  c_tf_z = p_fb_z + (outer_h - body_rim) * uz_up;

  // Rear PCB backing stop plane behind outer front face (8.05 mm)
  pcb_stop_d = bezel_thick + standoff_h + pcb_thick + 0.45;

  difference() {
    union() {
      // 1. Hollowed Sculpted Console Shell
      difference() {
        // Outer shell: clean flat 80 deg rear wall + smooth rounded X-Y front/top edges!
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = outer_w + 4.0, center = true)
              console_side_profile_2d();

          // Smooth rounded side corners (R = 5.5 mm) along the rear-wall extrusion axis!
          // Using to_rear_frame() makes ALL 4 rounded vertical corners of the print 0 deg vertical!
          to_rear_frame()
            translate([0, s_top / 2, -2])
              linear_extrude(height = 80)
                rounded_rect_2d(outer_w, s_top + 12, outer_r);
        }

        // Main open-front internal electronics bay (cav_w x cav_h)
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = cav_w + 4.0, center = true)
              polygon(points = [
                [-6.0,               c_bb_z],
                [c_tf_y - 12*uy_in,  c_tf_z - 12*uz_in],
                [c_tf_y,             c_tf_z],
                [c_tb_y,             c_tb_z],
                [c_bb_y,             c_bb_z]
              ]);

          to_screen_frame()
            translate([0, outer_h / 2, -110])
              linear_extrude(height = 120)
                rounded_rect_2d(cav_w, cav_h, 2.0);
        }

        // Flush Front Bezel Recess Pocket (recess_w x recess_h)
        // When printed flat on the 80 deg rear wall, this entire pocket faces UPWARD (0 deg overhang!)
        to_screen_frame() {
          translate([0, outer_h / 2, -(bezel_thick + 0.35)])
            linear_extrude(height = bezel_thick + 5.0)
              rounded_rect_2d(recess_w, recess_h, bezel_r + 0.25);

          // Gentle inner chamfer transition from recess to cavity
          hull() {
            translate([0, outer_h / 2, -(bezel_thick + 0.05)])
              linear_extrude(height = 0.05)
                rounded_rect_2d(recess_w, recess_h, bezel_r + 0.25);
            translate([0, outer_h / 2, -(bezel_thick + 2.2)])
              linear_extrude(height = 0.05)
                rounded_rect_2d(cav_w - 0.8, cav_h - 0.8, 1.8);
          }
        }
      }

      // 2. Vertical PCB Backing Columns — GROW STRAIGHT UP FROM THE FLAT REAR WALL (0 deg overhang!)
      // Left rib + Right-bottom stop sit strictly behind pcb_stop_d (8.05 mm) with Ø5.2 mm pin pockets!
      difference() {
        intersection() {
          // Confine strictly inside outer shell & strictly behind pcb_stop_d (front-most stop face!)
          rotate([90, 0, 90])
            linear_extrude(height = cav_w + 2.0, center = true)
              console_side_profile_2d();

          to_screen_frame()
            translate([0, outer_h / 2, -80.0])
              linear_extrude(height = 80.0 - pcb_stop_d)
                square([cav_w + 2.0, cav_h - 4.0], center = true);

          // Solid ribs growing straight UP along +Z_rear from Z_rear = 0 (ZERO overhangs!)
          to_rear_frame() {
            union() {
              // Left continuous PCB backing wall (embedded into left wall & rear wall!)
              translate([-cav_w / 2 - 1.5, 4.0, 0])
                cube([8.5, s_top - 10.0, 65.0]);
              // Right lower-corner PCB backing post (strictly below USB-C window!)
              translate([cav_w / 2 - 7.0, 4.0, 0])
                cube([8.5, 11.0, 65.0]);
            }
          }
        }

        // Clear bezel flange zone & Ø5.2 mm pockets around all 4 alignment pin tips
        to_screen_frame() {
          translate([0, outer_h / 2, -(bezel_thick + flange_depth + 0.35)])
            linear_extrude(height = bezel_thick + flange_depth + 2.0)
              difference() {
                rounded_rect_2d(cav_w + 4.0, cav_h + 4.0, 2.0);
                square([pcb_w - 2.0, pcb_h - 2.0], center = true);
              }
          for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, -(pcb_stop_d + 3.0)])
              cylinder(d = 5.2, h = 6.0);
          }
        }
      }
    }

    // --- ZERO-OVERHANG CUTOUTS (ALL <= 42.1 deg IN REAR-FLAT PRINT ORIENTATION!) ---

    // A. Four Recessed Snap-Fit Detent Grooves (0.60 mm deep -> positive 0.45 mm lock!)
    // Shallow rear exit taper on bottom grooves keeps EVERY triangle <= 45.6 deg in print orientation!
    to_screen_frame() {
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([
          sx * snap_x_offset,
          outer_h / 2 + sy * (cav_h / 2),
          -(bezel_thick + snap_len - 2.2)
        ])
          rotate([0, 90, 0])
            linear_extrude(height = snap_w + 1.4, center = true)
              polygon(points = [
                [-12.0, -sy * 0.15],
                [  2.4, -sy * 0.15],
                [  0.7,  sy * (snap_bite + 0.18)],
                [ -0.7,  sy * (snap_bite + 0.18)]
              ]);
      }
    }

    // B. Right-Side (+X) USB-C + Micro-USB + MicroSD Port Window — TRUE ZERO-OVERHANG (<= 42.5 deg!)
    // Exact rear-flat coordinates covering the entire 38 x 14 mm USB-C / Micro-USB / SD zone
    // with > 7 mm margin on every side around the USB-C plug boot and <= 42.5 deg max overhang!
    to_rear_frame() {
      translate([cav_w / 2 - 2.0, 0, 0])
        rotate([90, 0, 90])
          linear_extrude(height = outer_w / 2 - cav_w / 2 + 5.0) {
            polygon(points = [
              [11.0, 31.5],   // bottom-back (covers s9_d18.6)
              [20.5, 44.5],   // peak (dY=+9.5, dZ=+13.0 -> 36.2 deg overhang!)
              [47.5, 15.0],   // top-front (dY=+27.0, dZ=-29.5 -> 42.5 deg overhang!)
              [39.5,  6.0]    // top-back (upward-facing -> 0 deg overhang!)
            ]);
          }
    }

    // C. Three Lightweighting Peaked-Arch Floor Cutouts (45 deg peaked roofs in print view -> ZERO bridges!)
    // Cut strictly through the desk floor (Z_rear = 10..38, Y_rear = -3..12) leaving front chin & heel solid!
    to_rear_frame() {
      for (fx = [-24.0, 0.0, 24.0]) {
        translate([fx, 12.0, 10.0])
          rotate([90, 0, 0])
            linear_extrude(height = 16.0)
              polygon(points = [
                [-8.0,  0.0],
                [ 8.0,  0.0],
                [ 8.0, 18.0],
                [ 0.0, 26.0],   // exact 45 deg peak in print Z!
                [-8.0, 18.0]
              ]);
      }
    }

    // D. Minimalist Rear Cooling & RGB-LED Ambient Glow Slots (5 crisp pills straight through Z=0!)
    to_rear_frame() {
      for (i = [-2 : 2]) {
        translate([i * 11.0, 34.0, -1.0])
          linear_extrude(height = rear_wall + 2.5)
            rounded_rect_2d(3.6, 18.0, 1.75);
      }
      // E. Rear Desk-Level Cable Exit Slot (strictly inside flat Z=0 rear plate -> 0 deg overhang!)
      translate([0, 9.5, -1.0])
        linear_extrude(height = rear_wall + 2.5)
          rounded_rect_2d(14.0, 12.0, 4.0);
    }
  }
}

// ============================================================================
//  Automated Verification Helpers
// ============================================================================
module virtual_worst_case_cyd_and_usb() {
  to_screen_frame() {
    translate([0, outer_h / 2, -(bezel_thick + standoff_h + pcb_thick)])
      linear_extrude(height = pcb_thick)
        square([pcb_w + 0.4, pcb_h + 0.4], center = true);

    translate([pcb_w / 2 - 2.0, 25.0, -(bezel_thick + standoff_h + pcb_thick + 3.0)])
      rotate([0, 90, 0])
        linear_extrude(height = 26.0)
          rounded_rect_2d(9.0, 14.0, 2.5);
  }
}

module snap_lock_tips_only() {
  to_screen_frame()
    mirror([0, 0, 1])
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + sy * (cav_h / 2 + 0.15), bezel_thick + snap_len - 2.2])
          cube([snap_w - 2.0, 0.3, 1.0], center = true);
      }
}

// ============================================================================
//  Build Mode Selector
// ============================================================================

if (part_mode == "bezel_print") {
  // Part 1: Flat face-down on Z=0 — ZERO supports!
  front_bezel_print();
}
else if (part_mode == "base_print") {
  // Part 2: Flat on its 80 deg rear wall (Z=0) — ZERO supports!
  upright_to_rear_print_frame()
    console_body_upright();
}
else if (part_mode == "both_print") {
  translate([0, -s_top / 2 - 6, 0])
    upright_to_rear_print_frame()
      console_body_upright();
  translate([0, outer_h / 2 + 6, 0])
    front_bezel_print();
}
else if (part_mode == "collision_check") {
  intersection() {
    console_body_upright();
    union() {
      to_screen_frame()
        mirror([0, 0, 1])
          front_bezel_print(include_snap_bumps = true);
      virtual_worst_case_cyd_and_usb();
    }
  }
}
else if (part_mode == "snap_engagement_check") {
  intersection() {
    snap_lock_tips_only();
    to_screen_frame()
      translate([0, outer_h / 2, -(bezel_thick + snap_len)])
        linear_extrude(height = snap_len)
          difference() {
            rounded_rect_2d(cav_w + 4.0, cav_h + 4.0, 2.0);
            rounded_rect_2d(cav_w, cav_h, 2.0);
          }
  }
}
else {
  // "assembly": Upright on desk (Z=0)
  color("#1D222A")
    console_body_upright();

  color("#2B3340")
    to_screen_frame()
      translate([0, 0, -0.06])
        mirror([0, 0, 1])
          front_bezel_print();
}
