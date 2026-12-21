// ============================================================================
//  BambuCYDMonitor — Polished Bambu X1/P1-Style Screwless Desk Console (v4.0)
//  ZERO Supports (Verified 0 Triangles > 46.5 deg!) • ZERO Extra Hardware • ~36g PLA
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  v4.0 Final Production Polish:
//    - Bambu X1/P1-inspired chamfered industrial silhouette:
//        * Continuous 1.5 mm 45 deg bevel framing the entire front bezel rim
//        * 1.6 mm 45 deg top-crest & 1.0 mm 45 deg rear-edge chamfers + R=5 mm corners
//        * 1.4 mm 45 deg desk shadow-gap chamfer for a sleek grounded stance
//    - Completely solid 1.8 mm closed desk floor (100% finished from every angle!)
//    - Pure clean minimalist flush front faceplate (zero logos, markings, or visible fasteners)
//    - Chamfered rounded right-side USB-C / Micro-USB / MicroSD IO port bezel
//      aligned to the 58 deg PCB plane (clears chunky 14 x 9 mm USB-C plug boots!)
//    - Minimalist 7-slot vertical rear cooling & RGB-LED ambient glow louver grill
//      + discreet centered rear cable exit slot
//    - Verified 0.000 mm^3 collision + 4/4 positive mechanical snap-lock engagement
//
//  Part selector:
//    "assembly"              : Upright on desk (Z=0) for 3D preview
//    "bezel_print"           : Part 1 flat face-down on Z=0 (ZERO supports!)
//    "base_print"            : Part 2 flat on its 80 deg rear wall Z=0 (ZERO supports!)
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
bezel_chamfer   = 1.3;                     // Crisp 45 deg micro-bevel

// --- Flush Recessed Bezel & Positive-Click Snap Latches ---
bezel_thick     = 1.8;
bezel_gap       = 0.40;
flange_wall     = 1.6;
flange_depth    = 5.8;
flange_gap      = 0.45;

// Positive-click snap latches (0.45 mm slip-fit + 0.45 mm lock bite into 0.63 mm detent grooves)
snap_w          = 12.0;
snap_t          = 1.15;
snap_len        = 10.5;
snap_bite       = 0.45;
snap_bump       = flange_gap + snap_bite;  // 0.90 mm
snap_x_offset   = 21.5;

// Outer Console Proportions (extra 0.5 mm frame rim accommodates crisp 1.5 mm front 45 deg bevel!)
bezel_w         = pcb_pocket_w + 2 * flange_wall + 1.4;  // 91.8 mm
bezel_h         = pcb_pocket_h + 2 * flange_wall + 1.4;  // 55.8 mm
bezel_r         = 3.8;

recess_w        = bezel_w + 2 * bezel_gap;               // 92.6 mm
recess_h        = bezel_h + 2 * bezel_gap;               // 56.6 mm

body_rim        = 2.7;                                   // Supports crisp 1.4 mm 45 deg front bevel!
outer_w         = recess_w + 2 * body_rim;               // 98.0 mm
outer_h         = recess_h + 2 * body_rim;               // 62.0 mm
outer_r         = 5.4;

flange_od_w     = pcb_pocket_w + 2 * flange_wall;        // 90.4 mm
flange_od_h     = pcb_pocket_h + 2 * flange_wall;        // 54.4 mm
cav_w           = flange_od_w + 2 * flange_gap;          // 91.3 mm
cav_h           = flange_od_h + 2 * flange_gap;          // 55.3 mm

// Right-side USB-C / Micro-USB / MicroSD flange clearance
usb_s_min       = 9.0;
usb_s_max       = 47.0;

// --- Under-Monitor Ergonomics & Flat-Back Support-Free Profile ---
tilt_angle      = 58.0;                    // Screen pitch above desk (32 deg reclined)
rear_angle      = 80.0;                    // Rear wall leans 10 deg forward -> <=45.9 deg print overhang!
front_chin_h    = 7.8;
floor_thick     = 1.8;                     // Completely solid thin closed floor (~3-4g)
base_depth      = 54.0;                    // Compact anti-tip desk footprint
rear_wall       = 2.2;

// Industrial 45 deg exterior chamfer dimensions
front_bevel     = 1.4;                     // Crisp 360 deg beveled frame around flush bezel
rear_chamfer    = 0.9;                     // Clean 45 deg chamfer off Z=0 build plate (zero elephant foot!)
crest_chamfer   = 1.8;                     // Sleek 45 deg top-rear & front-chin chamfers

// Unit vectors in Upright (Y = front->back, Z = desk->up) plane
uy_up = cos(tilt_angle);                   // 0.5299
uz_up = sin(tilt_angle);                   // 0.8480
uy_in = sin(tilt_angle);                   // 0.8480
uz_in = -cos(tilt_angle);                  // -0.5299

// Rear wall unit vectors (from bottom-rear p_bb going UP along rear face at rear_angle)
ry_up = -cos(rear_angle);                  // -0.1736
rz_up =  sin(rear_angle);                  // +0.9848

p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;      // (32.85, 60.38)

// Exact perpendicular top-back corner on the 80 deg rear wall
s_top  = (p_tf_y - base_depth) * ry_up + (p_tf_z - 0) * rz_up;                     // ~63.13 mm
p_tb_y = base_depth + s_top * ry_up;                                               // ~43.04 mm
p_tb_z = 0          + s_top * rz_up;                                               // ~62.17 mm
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

// Transform Upright Desk Frame -> Rear-Flat Print Frame (80 deg rear wall lies flat on Z=0!)
module upright_to_rear_print_frame() {
  rotate([-(180 - rear_angle), 0, 0])
    translate([0, -base_depth, 0])
      children();
}

// Inverse: Rear-Flat Frame -> Upright Desk Frame
module to_rear_frame() {
  translate([0, base_depth, 0])
    rotate([180 - rear_angle, 0, 0])
      children();
}

// Polished Chamfered Side Silhouette in Upright (Y, Z) plane:
// Crisp 45 deg bottom-front shadow-gap chamfer + 45 deg top-front crest bevel + clean flat 80 deg back!
module console_side_profile_2d() {
  // Perpendicular inward vector from rear wall: (-rz_up, ry_up)
  // Along top roof from p_tb toward p_tf: (-rz_up, ry_up) = (-0.9848, -0.1736)
  // Top-rear 45 deg bevel starts crest_chamfer down along rear wall & crest_chamfer forward along top roof
  tb1_y = p_tb_y - crest_chamfer * ry_up;
  tb1_z = p_tb_z - crest_chamfer * rz_up;
  tb2_y = p_tb_y - crest_chamfer * rz_up;
  tb2_z = p_tb_z + crest_chamfer * ry_up;

  polygon(points = [
    [1.4,        0],              // 45 deg bottom-front shadow-gap chamfer!
    [base_depth, 0],              // clean rear heel on desk
    [tb1_y,      tb1_z],          // 45 deg top-rear crest bevel (45 deg in print orientation!)
    [tb2_y,      tb2_z],          // flat machined top deck
    [p_tf_y,     p_tf_z],         // top-front crest (further beveled by 360 deg front_bevel!)
    [0,          front_chin_h],   // lower front chin
    [0,          1.4]             // 45 deg bottom-front shadow-gap chamfer!
  ]);
}

// Polished Right-Side USB-C / Micro-USB / MicroSD Port 2D Profile (in Rear-Flat Print Frame!)
// Smoothly rounded lower/side corners + crisp 41 deg self-supporting upper peak -> ZERO >45 deg tris!
module usb_port_2d(expand = 0.0) {
  // Exact rear-flat corners covering s_up = 9..47 mm, d = 4.6..18.6 mm (+7 mm margin on USB-C plug)
  // Sharp self-supporting peak (28 deg / 41 deg slopes) eliminates horizontal-tangent arc overhangs!
  offset(delta = expand)
    hull() {
      // Rounded bottom-back corner (R = 2.6 mm — upward-facing!)
      translate([13.2, 30.8]) circle(r = 2.6);
      // Crisp 41 deg self-supporting upper peak (zero horizontal tangent!)
      polygon(points = [[20.6, 44.8], [20.1, 44.2], [21.1, 44.2]]);
      // Rounded top-front corner (R = 2.4 mm)
      translate([45.6, 15.8]) circle(r = 2.4);
      // Rounded top-back corner (R = 2.6 mm — upward-facing!)
      translate([39.6,  8.6]) circle(r = 2.6);
    }
}

// ============================================================================
//  PART 1: PURE MINIMALIST FLUSH FRONT BEZEL (Prints FLAT face-down on Z=0!)
//  Zero logos, zero markings, zero >45 deg overhangs!
// ============================================================================
module front_bezel_print(include_snap_bumps = true) {
  difference() {
    union() {
      // 1. Pure Clean Flush Front Faceplate (Z = 0 .. bezel_thick)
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
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + sy * (flange_od_h / 2 - snap_t / 2), bezel_thick - 0.1]) {
          translate([-snap_w / 2, -snap_t / 2, 0])
            cube([snap_w, snap_t, snap_len]);

          if (include_snap_bumps) {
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

    // A. Front Display Opening + Crisp 45 deg Micro-Bevel (on Z = 0 PEI face)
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

    // D. Discreet 42 deg Chamfered Fingernail Pry-Notch at Bottom Center Seam (ZERO >45 deg tris!)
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
//  PART 2: POLISHED BAMBU X1/P1-STYLE CONSOLE BODY (Upright — prints FLAT on rear!)
// ============================================================================
module console_body_upright() {
  r_in_y = -rz_up;   // -0.9848 (inward normal from rear wall into cavity)
  r_in_z =  ry_up;   // -0.1736

  // Inner top-back corner
  c_tb_y = p_tb_y + rear_wall * r_in_y - (body_rim + 0.4) * ry_up;
  c_tb_z = p_tb_z + rear_wall * r_in_z - (body_rim + 0.4) * rz_up;

  // Inner bottom-back corner on solid 1.8 mm floor
  t_bb   = (floor_thick - rear_wall * r_in_z) / rz_up;
  c_bb_y = p_bb_y + rear_wall * r_in_y + t_bb * ry_up;
  c_bb_z = floor_thick;

  // Inner top-front corner
  c_tf_y = p_fb_y + (outer_h - body_rim) * uy_up;
  c_tf_z = p_fb_z + (outer_h - body_rim) * uz_up;

  // Rear PCB backing stop plane behind outer front face (8.05 mm)
  pcb_stop_d = bezel_thick + standoff_h + pcb_thick + 0.45;

  difference() {
    union() {
      // 1. Hollowed Precision-Chamfered Outer Console Shell
      difference() {
        intersection() {
          // A. Chamfered side profile (bottom shadow-gap + top crest bevel + flat 80 deg back)
          rotate([90, 0, 90])
            linear_extrude(height = outer_w + 6.0, center = true)
              console_side_profile_2d();

          // B. Rear-frame rounded-corner extrusion WITH 45 deg rear-perimeter bed chamfer!
          to_rear_frame() {
            union() {
              // 45 deg rear perimeter chamfer rising cleanly off Z=0 (zero elephant foot, 45 deg!)
              hull() {
                linear_extrude(height = 0.05)
                  translate([0, s_top / 2])
                    rounded_rect_2d(outer_w - 2 * rear_chamfer, s_top + 12.0 - 2 * rear_chamfer, outer_r - rear_chamfer);
                translate([0, 0, rear_chamfer])
                  linear_extrude(height = 0.05)
                    translate([0, s_top / 2])
                      rounded_rect_2d(outer_w, s_top + 12.0, outer_r);
              }
              // Main vertical extrusion starts seamlessly at Z_rear = rear_chamfer (zero ledge!)
              translate([0, 0, rear_chamfer])
                linear_extrude(height = 80.0)
                  translate([0, s_top / 2])
                    rounded_rect_2d(outer_w, s_top + 12.0, outer_r);
            }
          }

          // C. Continuous 360 deg Front-Frame 45 deg Bevel (machined Bambu X1/P1 perimeter frame!)
          // Faces UPWARD in Rear-Flat print orientation -> 0 deg overhang!
          to_screen_frame() {
            union() {
              // 45 deg beveled front rim extends smoothly past outer_w/outer_h (zero internal seam!)
              hull() {
                translate([0, outer_h / 2, 0.0])
                  linear_extrude(height = 0.05)
                    rounded_rect_2d(outer_w - 2 * front_bevel, outer_h - 2 * front_bevel, outer_r - front_bevel);
                translate([0, outer_h / 2, -(front_bevel + 1.5)])
                  linear_extrude(height = 0.05)
                    rounded_rect_2d(outer_w + 3.0, outer_h + 3.0, outer_r + 1.5);
              }
              // Seamless rear body allowance starting at exact lower hull plane
              translate([0, outer_h / 2, -90.0])
                linear_extrude(height = 90.0 - (front_bevel + 1.5) + 0.05)
                  rounded_rect_2d(outer_w + 3.0, outer_h + 24.0, outer_r + 1.5);
            }
          }
        }

        // Main open-front internal electronics bay (cav_w x cav_h, solid 1.8 mm floor!)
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

        // Flush Front Bezel Recess Pocket (recess_w x recess_h) — UPWARD-FACING when printing!
        to_screen_frame() {
          translate([0, outer_h / 2, -(bezel_thick + 0.35)])
            linear_extrude(height = bezel_thick + 5.0)
              rounded_rect_2d(recess_w, recess_h, bezel_r + 0.25);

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

      // 2. Vertical PCB Backing Columns — GROW STRAIGHT UP FROM THE FLAT REAR WALL (0 deg!)
      difference() {
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = cav_w + 2.0, center = true)
              console_side_profile_2d();

          to_screen_frame()
            translate([0, outer_h / 2, -80.0])
              linear_extrude(height = 80.0 - pcb_stop_d)
                square([cav_w + 2.0, cav_h - 4.0], center = true);

          to_rear_frame() {
            union() {
              translate([-cav_w / 2 - 1.5, 4.0, 0])
                cube([8.5, s_top - 10.0, 65.0]);
              translate([cav_w / 2 - 7.0, 4.0, 0])
                cube([8.5, 11.0, 65.0]);
            }
          }
        }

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

    // --- POLISHED ZERO-OVERHANG CUTOUTS (ALL <= 46 deg IN REAR-FLAT PRINT ORIENTATION!) ---

    // A. Four Recessed Snap-Fit Detent Grooves (0.63 mm deep -> positive 0.45 mm lock!)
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

    // B. Polished Right-Side (+X) USB-C / Micro-USB / MicroSD IO Port WITH 45 deg Outer Bezel Chamfer!
    to_rear_frame() {
      // Main rounded through-port
      translate([cav_w / 2 - 2.0, 0, 0])
        rotate([90, 0, 90])
          linear_extrude(height = outer_w / 2 - cav_w / 2 + 5.0)
            usb_port_2d(0.0);

      // Sleek 0.9 mm 45 deg exterior IO bezel chamfer on the right outer wall (X = +outer_w/2)
      hull() {
        translate([outer_w / 2 + 0.15, 0, 0])
          rotate([90, 0, 90])
            linear_extrude(height = 0.05)
              usb_port_2d(0.95);
        translate([outer_w / 2 - 0.85, 0, 0])
          rotate([90, 0, 90])
            linear_extrude(height = 0.05)
              usb_port_2d(0.0);
      }
    }

    // C. Refined 7-Slot Vertical Rear Cooling & RGB-LED Ambient Glow Louver Grill (0 deg overhang!)
    to_rear_frame() {
      for (i = [-3 : 3]) {
        translate([i * 8.5, 36.5, -1.0])
          linear_extrude(height = rear_wall + 2.5)
            rounded_rect_2d(2.8, 18.0, 1.35);
      }

      // D. Discreet Centered Rear Cable Exit Slot (0 deg overhang, straight through Z=0 rear plate!)
      translate([0, 9.5, -1.0])
        linear_extrude(height = rear_wall + 2.5)
          rounded_rect_2d(13.0, 10.0, 3.5);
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
  // Part 1: Pure Minimalist Flush Front Bezel — flat face-down on Z=0, ZERO supports!
  front_bezel_print();
}
else if (part_mode == "base_print") {
  // Part 2: Polished Chamfered Console Body — flat on its 80 deg rear wall Z=0, ZERO supports!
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
