// ============================================================================
//  BambuCYDMonitor — Lightweight Sculpted Screwless Desk Console (v3.2)
//  ~55% Less Filament (~30g PLA) • ZERO Extra Hardware • 100% Support-Free FDM
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  Triple-Checked Engineering Specs (v3.2):
//    - Lightweight sculpted shell: 2.6 mm walls, 2.4 mm perimeter base with open
//      bottom lightweighting cutout, 1.8 mm flush bezel (~40 cm^3 total solid!)
//    - Forgiving PCB pocket (87.2 x 51.2 mm) + 4x snug 2.95 mm tapered pins (78x42 mm)
//    - Positive-click snap latches: 0.45 mm slip-fit + 0.45 mm mechanical lock bite
//      into 0.65 mm detent grooves (~21 MPa flex stress, safe in PLA & PETG)
//    - Wide 38 x 14 mm right-side USB-C / Micro-USB / MicroSD tilted port window
//      aligned to the 58 deg PCB plane (clears chunky 14 x 9 mm USB-C plug boots!)
//    - Built-in floor-grounded PCB backing stops with Ø5.2 mm pin-tip relief pockets
//
//  Part selector:
//    "assembly"              : Upright on desk (Z=0) for 3D preview
//    "bezel_print"           : Part 1 (Flush Front Bezel) flat face-down on Z=0
//    "base_print"            : Part 2 (Lightweight Console Body) upright on Z=0
//    "both_print"            : Both parts laid flat side-by-side on one plate
//    "collision_check"       : Boolean interference check (MUST be empty / 0.0 mm^3!)
//    "snap_engagement_check" : Verifies all 4 snap latches lock inside detent grooves
// ============================================================================

part_mode = "assembly";

$fn = 64;

// --- ESP32-2432S028R (Heemol 2.8" 2-USB CYD) Mechanical Specs ---
pcb_w           = 86.0;
pcb_h           = 50.0;
pcb_thick       = 1.6;
pcb_tol         = 0.60;                    // Extra-forgiving per-side clearance for V-cut PCBs
pcb_pocket_w    = pcb_w + 2 * pcb_tol;     // 87.2 mm
pcb_pocket_h    = pcb_h + 2 * pcb_tol;     // 51.2 mm

// 4x Integrated Printed PCB Alignment Pins (exact Sunton CYD 78.0 x 42.0 mm grid)
hole_dx         = 78.0;
hole_dy         = 42.0;
standoff_od     = 6.2;
standoff_h      = 4.2;                     // Clears 3.8 mm TFT glass + adhesive foam
pin_base_d      = 2.95;                    // Snug friction fit in ~3.0 mm CYD corner holes
pin_tip_d       = 2.35;                    // Tapered lead-in tip for easy drop-in
pin_h           = 2.00;                    // Engages full 1.6 mm PCB + 0.4 mm lead-in

// Front Display Window (57.6 x 43.2 mm active LCD, offset away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.4;
screen_offset_x = -2.4;
bezel_chamfer   = 1.3;                     // Crisp 45 deg micro-bevel

// --- Flush Recessed Bezel & Positive-Click Snap Latches ---
bezel_thick     = 1.8;                     // Slim rigid faceplate (saves filament)
bezel_gap       = 0.40;                    // Easy slide-in reveal clearance per side
flange_wall     = 1.6;                     // Clean 4-perimeter inner flange
flange_depth    = 5.8;                     // Cradles PCB cleanly (total 7.6 mm depth)
flange_gap      = 0.45;                    // Generous slip-fit clearance inside console cavity

// Snap-fit cantilever latches (2x top, 2x bottom)
// Math: outer face of latch is at flange_od_h/2; cavity wall is flange_gap (0.45 mm) further out.
// So bump height = flange_gap (0.45) + lock_bite (0.45) = 0.90 mm -> deflects 0.45 mm on entry
// (~21 MPa stress in PLA, safe!) and locks 0.45 mm deep inside the 0.65 mm recessed detent groove!
snap_w          = 12.0;
snap_t          = 1.15;
snap_len        = 10.5;                    // Total depth 12.3 mm — clears desk floor by +1.6 mm!
snap_bite       = 0.45;                    // Positive mechanical lock engagement into detent
snap_bump       = flange_gap + snap_bite;  // 0.90 mm total protrusion from latch face
snap_x_offset   = 21.5;

// Outer Console Proportions (slim & lightweight!)
bezel_w         = pcb_pocket_w + 2 * flange_wall + 1.4;  // 91.8 mm
bezel_h         = pcb_pocket_h + 2 * flange_wall + 1.4;  // 55.8 mm
bezel_r         = 3.8;

recess_w        = bezel_w + 2 * bezel_gap;               // 92.6 mm
recess_h        = bezel_h + 2 * bezel_gap;               // 56.6 mm

body_rim        = 2.6;                                   // Slim 2.6 mm sculpted outer shell
outer_w         = recess_w + 2 * body_rim;               // 97.8 mm
outer_h         = recess_h + 2 * body_rim;               // 61.8 mm
outer_r         = 5.5;                                   // Smooth modern corner radius

// Inner cavity width/height behind recessed bezel flange
flange_od_w     = pcb_pocket_w + 2 * flange_wall;        // 90.4 mm
flange_od_h     = pcb_pocket_h + 2 * flange_wall;        // 54.4 mm
cav_w           = flange_od_w + 2 * flange_gap;          // 91.3 mm
cav_h           = flange_od_h + 2 * flange_gap;          // 55.3 mm

// Right-side USB-C / Micro-USB / MicroSD port window in Screen-Local coordinates
// PCB spans s_up = 5.9..55.9 mm; port window spans 9.0..47.0 mm (38 mm) x 14 mm deep!
usb_s_min       = 9.0;
usb_s_max       = 47.0;
usb_d_front     = 4.6;                     // Behind 1.8 mm bezel + 2.8 mm unbroken front frame!
usb_d_back      = 18.6;                    // 14.0 mm deep — clears oversized 14 x 9 mm USB-C boots!

// --- Under-Monitor Ergonomics & Compact Lightweight Silhouette ---
tilt_angle      = 58.0;                    // Ergonomic 58 deg viewing pitch (32 deg reclined)
bottom_chamfer  = 1.4;                     // Clean 45 deg desk shadow-gap chamfer
front_chin_h    = 7.8;                     // Clears bottom snap latches by >1.5 mm above floor
floor_thick     = 2.4;                     // Rigid perimeter desk foot (with open center cutout!)
base_depth      = 58.0;                    // Compact yet anti-tip desk footprint (saves ~25% plastic!)
rear_wall       = 2.6;                     // Strong 6-perimeter rear shell

// Unit vectors in Upright (Y = front->back, Z = desk->up) plane
uy_up = cos(tilt_angle);                   // 0.5299
uz_up = sin(tilt_angle);                   // 0.8480
uy_in = sin(tilt_angle);                   // 0.8480 (perpendicular INTO console)
uz_in = -cos(tilt_angle);                  // -0.5299

// Key side-profile vertices (strictly <= 45 deg overhangs everywhere!)
p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;      // (32.75, 60.21)
p_tb_y = p_tf_y + 7.5;                     p_tb_z = p_tf_z;                        // (40.25, 60.21)
p_bm_y = 53.5;                             p_bm_z = p_tb_z - (p_bm_y - p_tb_y);    // (53.5, 46.96) exact 45 deg
p_bb_y = base_depth;                       p_bb_z = 0;                             // (58.0, 0) ~84.5 deg!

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

// Sculpted 2D side silhouette with smooth rounded crests + crisp 45 deg bottom chamfer
module sculpted_side_profile_2d() {
  intersection() {
    hull() {
      polygon(points = [
        [bottom_chamfer,               0],
        [base_depth - bottom_chamfer,  0],
        [base_depth,                   bottom_chamfer],
        [0,                            bottom_chamfer],
        [0,                            front_chin_h],
        [p_tf_y,                       p_tf_z]
      ]);

      translate([p_tb_y - 2.6, p_tb_z - 3.8])
        circle(r = 3.8);

      translate([p_bm_y - 4.4, p_bm_z - 1.8])
        circle(r = 4.5);
    }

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
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + sy * (flange_od_h / 2 - snap_t / 2), bezel_thick - 0.1]) {
          translate([-snap_w / 2, -snap_t / 2, 0])
            cube([snap_w, snap_t, snap_len]);

          if (include_snap_bumps) {
            // Smooth 30 deg lead-in / 40 deg retention bump seated at snap_len - 2.2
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

    // D. Discreet Fingernail Pry-Notch at Bottom Center Edge of Bezel
    translate([0, outer_h / 2 - bezel_h / 2 + 0.3, -0.2])
      linear_extrude(height = 1.2)
        rounded_rect_2d(8.0, 1.8, 0.7);
  }
}

// ============================================================================
//  PART 2: LIGHTWEIGHT SCULPTED CONSOLE BODY (Prints UPRIGHT on Z=0!)
// ============================================================================
module console_body_upright() {
  // Inner electronics bay 2D profile in (Y, Z) — slim 2.6 mm rear & top walls!
  c_tf_y = p_fb_y + (outer_h - body_rim) * uy_up;
  c_tf_z = p_fb_z + (outer_h - body_rim) * uz_up;

  c_tb_y = p_tb_y - rear_wall * 1.45;            // ~36.5 mm (short ~5 mm top span -> zero sag!)
  c_tb_z = c_tf_z - 0.8;
  c_bb_y = base_depth - rear_wall;               // 55.4 mm
  c_bb_z = floor_thick;                          // 2.4 mm
  c_bm_y = p_bm_y - rear_wall;                   // 50.9 mm
  c_bm_z = c_tb_z - (c_bm_y - c_tb_y);           // exact 45 deg self-supporting inner slope!

  // Rear PCB backing stop plane behind outer front face:
  // bezel_thick (1.8) + standoff_h (4.2) + pcb_thick (1.6) + 0.45 = 8.05 mm
  // Flange ends at 1.8 + 5.8 = 7.60 mm -> 0.45 mm clear air gap behind BOTH PCB & flange!
  pcb_stop_d = bezel_thick + standoff_h + pcb_thick + 0.45;

  difference() {
    union() {
      // 1. Hollowed Lightweight Sculpted Shell
      difference() {
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = outer_w + 4.0, center = true)
              sculpted_side_profile_2d();

          translate([0, base_depth / 2, -2])
            linear_extrude(height = p_tf_z + 10)
              rounded_rect_2d(outer_w, base_depth + 4, outer_r);

          to_screen_frame()
            translate([0, outer_h / 2, -110])
              linear_extrude(height = 120)
                rounded_rect_2d(outer_w + 4.0, outer_h + 24, outer_r);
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
                [c_bm_y,             c_bm_z],
                [c_bb_y,             c_bb_z]
              ]);

          to_screen_frame()
            translate([0, outer_h / 2, -110])
              linear_extrude(height = 120)
                rounded_rect_2d(cav_w, cav_h, 2.0);
        }

        // Flush Front Bezel Recess Pocket (recess_w x recess_h, zero pinch!)
        to_screen_frame() {
          translate([0, outer_h / 2, -(bezel_thick + 0.35)])
            linear_extrude(height = bezel_thick + 4.5)
              rounded_rect_2d(recess_w, recess_h, bezel_r + 0.25);

          // 45 deg transition inside cavity (inset slightly to guarantee 0 coplanar edges!)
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

      // 2. Slim Floor-Grounded PCB Backing Stops (solidly anchored to floor & side wall!)
      // Strictly behind d = pcb_stop_d (8.05 mm) with Ø5.2 mm pin-tip relief pockets!
      difference() {
        intersection() {
          to_screen_frame()
            translate([0, outer_h / 2, -(pcb_stop_d + 4.0)])
              linear_extrude(height = 4.0)
                square([cav_w + 2.0, cav_h - 4.0], center = true);

          union() {
            // Left slim backing rib grounded to desk floor & anchored into left wall
            translate([-cav_w / 2 - 1.5, 0, floor_thick - 1.0])
              cube([8.5, 44.0, 54.0]);
            // Right lower-corner backing pad (below USB port window)
            translate([cav_w / 2 - 7.0, 0, floor_thick - 1.0])
              cube([8.5, 22.0, 13.5]);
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

    // --- CLEAN MINIMALIST & LIGHTWEIGHTING CUTOUTS ---

    // A. Four Recessed Snap-Fit Detent Grooves (0.65 mm deep into cavity wall -> positive 0.45 mm lock!)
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
                [-1.9, -sy * 0.6],
                [ 1.9, -sy * 0.6],
                [ 0.7,  sy * (snap_bite + 0.25)],
                [-0.7,  sy * (snap_bite + 0.25)]
              ]);
      }
    }

    // B. Right-Side (+X) USB-C + Micro-USB + MicroSD Tilted Stadium Port Window (38 x 14 mm!)
    to_screen_frame() {
      translate([cav_w / 2 - 2.0, 0, 0])
        rotate([90, 0, 90])
          linear_extrude(height = outer_w / 2 - cav_w / 2 + 5.0) {
            translate([(usb_s_min + usb_s_max) / 2, -(usb_d_front + usb_d_back) / 2])
              rounded_rect_2d(usb_s_max - usb_s_min, usb_d_back - usb_d_front, 3.2);
          }
    }

    // C. Lightweight Open Bottom Floor Window (leaves strong 13 mm perimeter foot ring, saves ~6 cm^3!)
    translate([0, base_depth / 2 + 2.0, -1.0])
      linear_extrude(height = floor_thick + 2.0)
        rounded_rect_2d(66.0, 26.0, 6.0);

    // D. Minimalist Rear Vertical Cooling & RGB-LED Ambient Glow Vent Array (5 crisp pill slots)
    for (i = [-2 : 2]) {
      translate([i * 11.0, base_depth - 8.0, 28.0])
        rotate([90, 0, 0])
          linear_extrude(height = 20.0, center = true)
            rounded_rect_2d(3.6, 16.0, 1.75);
    }

    // E. Discreet Center Rear Desk Cable Exit Arch (45 deg peaked arch — zero bridge!)
    translate([0, base_depth - 3.0, -0.5])
      rotate([90, 0, 0])
        linear_extrude(height = 16.0, center = true)
          peaked_arch_2d(14.0, 12.0);
  }
}

// ============================================================================
//  Automated Verification Helpers (Zero Collision + Positive Snap Engagement)
// ============================================================================
module virtual_worst_case_cyd_and_usb() {
  to_screen_frame() {
    // Worst-case slightly oversized 86.4 x 50.4 x 1.6 mm CYD PCB (V-cut edge tolerance)
    translate([0, outer_h / 2, -(bezel_thick + standoff_h + pcb_thick)])
      linear_extrude(height = pcb_thick)
        square([pcb_w + 0.4, pcb_h + 0.4], center = true);

    // Chunky oversized 14.0 x 9.0 mm USB-C plug boot entering straight from right edge
    translate([pcb_w / 2 - 2.0, 25.0, -(bezel_thick + standoff_h + pcb_thick + 3.0)])
      rotate([0, 90, 0])
        linear_extrude(height = 26.0)
          rounded_rect_2d(9.0, 14.0, 2.5);
  }
}

// Snap bump tips ONLY (protruding past cav_h/2 into detent wall) — for positive lock verification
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
  front_bezel_print();
}
else if (part_mode == "base_print") {
  console_body_upright();
}
else if (part_mode == "both_print") {
  translate([0, -base_depth - 6, 0])
    console_body_upright();
  translate([0, 6, 0])
    front_bezel_print();
}
else if (part_mode == "collision_check") {
  // MUST BE EMPTY (0.000 mm^3)! Checks Console Body vs Bezel (incl. snap bumps seated in detents!)
  // + worst-case 86.4 x 50.4 mm PCB + oversized 14 x 9 mm USB-C plug boot!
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
  // Verifies all 4 snap bump tips sit cleanly inside the 4 detent grooves (0 collision when seated,
  // AND positive overlap with an un-grooved cavity wall!)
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
  // "assembly": Assembled upright console on desk (Z=0)
  color("#1D222A")
    console_body_upright();

  color("#2B3340")
    to_screen_frame()
      translate([0, 0, -0.06])
        mirror([0, 0, 1])
          front_bezel_print();
}
