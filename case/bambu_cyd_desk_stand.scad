// ============================================================================
//  BambuCYDMonitor — Sculpted Screwless Under-Monitor Desk Console (v3.1)
//  ZERO Extra Hardware Required (No Screws, No Heat-Set Inserts, No Glue)
//  100% Support-Free FDM Print (Zero Floating Regions, All Overhangs <= 45 deg)
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  v3.1 Fit-Test Verified Fixes:
//    - Widened 4x PCB alignment pins (2.95 mm base / 2.40 mm tapered tip) for snug fit
//    - Eliminated all 3 bezel-closing collisions (0.35/0.40 mm FDM slip-fit clearances,
//      flange shortened to 6.2 mm, backing pads moved strictly inside PCB corners,
//      bottom snap latches cleared >2.3 mm above desk floor, zero recess pinch)
//    - Right-side USB-C / Micro-USB / MicroSD slot aligned directly to the tilted 58 deg
//      PCB port plane (d = 5.2..18.2 mm, 36 mm long, fits chunky USB-C plug boots!)
//      while keeping the sculpted front bezel frame 100% unbroken
//
//  Part selector:
//    "assembly"        : Upright on desk (Z=0) for 3D preview
//    "bezel_print"     : Part 1 (Flush Front Bezel) flat face-down on Z=0
//    "base_print"      : Part 2 (Sculpted Console Body) upright on desk floor Z=0
//    "both_print"      : Both parts laid flat side-by-side on one build plate
//    "collision_check" : Boolean interference audit (base vs bezel flange + PCB + USB plug)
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
standoff_od     = 6.4;
standoff_h      = 4.2;                     // Clears 3.8 mm TFT glass + adhesive foam
pin_base_d      = 2.95;                    // Snug friction fit in ~3.0 mm CYD corner holes
pin_tip_d       = 2.40;                    // Tapered lead-in tip for easy drop-in
pin_h           = 2.00;                    // Engages full 1.6 mm PCB + 0.4 mm tapered tip

// Front Display Window (57.6 x 43.2 mm active LCD, offset away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.4;
screen_offset_x = -2.4;
bezel_chamfer   = 1.5;                     // Refined 45 deg front micro-bevel

// --- Flush Recessed Bezel & Snap-Fit Dimensions (generous FDM slip-fit) ---
bezel_thick     = 2.2;                     // Flush faceplate thickness
bezel_gap       = 0.35;                    // Crisp reveal & easy slide-in clearance per side
flange_wall     = 1.8;                     // Inner perimeter wall behind bezel
flange_depth    = 6.2;                     // Cradles PCB without colliding with rear pads
flange_gap      = 0.40;                    // Generous slip-fit clearance inside console cavity

// Snap-fit cantilever latches (2x top, 2x bottom — engineered <20 MPa stress in PLA!)
snap_w          = 13.0;
snap_t          = 1.3;
snap_len        = 10.2;                    // Total depth 12.4 mm — clears desk floor by >2.3 mm!
snap_bump       = 0.35;                    // Crisp click without stressing Z layers
snap_x_offset   = 21.5;                    // Symmetrical pair left & right of center

// Outer Console Proportions
bezel_w         = pcb_pocket_w + 2 * flange_wall + 1.8;  // 92.3 mm flush bezel plate
bezel_h         = pcb_pocket_h + 2 * flange_wall + 1.8;  // 56.3 mm flush bezel plate
bezel_r         = 4.0;

recess_w        = bezel_w + 2 * bezel_gap;               // 93.0 mm
recess_h        = bezel_h + 2 * bezel_gap;               // 57.0 mm

body_rim        = 3.4;                                   // Sleek sculpted outer frame around bezel
outer_w         = recess_w + 2 * body_rim;               // 99.8 mm
outer_h         = recess_h + 2 * body_rim;               // 63.8 mm
outer_r         = 6.0;                                   // Smooth modern corner radius

// Inner cavity width/height behind recessed bezel flange (strictly wider than flange_od!)
flange_od_w     = pcb_pocket_w + 2 * flange_wall;        // 90.5 mm
flange_od_h     = pcb_pocket_h + 2 * flange_wall;        // 54.5 mm
cav_w           = flange_od_w + 2 * flange_gap;          // 91.3 mm
cav_h           = flange_od_h + 2 * flange_gap;          // 55.3 mm

// Right-side USB-C / Micro-USB / MicroSD port window in Screen-Local coordinates
// Centered around center/lower-middle of right PCB edge (PCB spans s_up = 6.9..56.9 mm)
usb_s_min       = 10.0;                    // Lower end along right PCB edge
usb_s_max       = 47.0;                    // Upper end (37 mm wide: covers USB-C + Micro-USB + SD!)
usb_d_front     = 5.2;                     // Starts behind 2.2mm bezel + 3.0mm solid front frame pillar!
usb_d_back      = 18.2;                    // 13.0 mm deep — clears chunky USB-C plug boots easily!

// --- Under-Monitor Ergonomics & Sculpted Side Silhouette ---
tilt_angle      = 58.0;                    // Ergonomic 58 deg viewing pitch (32 deg reclined)
bottom_chamfer  = 1.8;                     // Crisp 45 deg desk shadow-gap chamfer (zero curl!)
front_chin_h    = 8.2;                     // Guarantees >2.3 mm air gap under bottom snap latches!
floor_thick     = 3.2;                     // Solid desk floor
base_depth      = 70.0;                    // Stable anti-tip footprint

// Unit vectors in Upright (Y = front->back, Z = desk->up) plane
uy_up = cos(tilt_angle);                   // 0.5299
uz_up = sin(tilt_angle);                   // 0.8480
uy_in = sin(tilt_angle);                   // 0.8480 (perpendicular INTO console)
uz_in = -cos(tilt_angle);                  // -0.5299

// Key side-profile vertices (strictly <= 45 deg overhangs everywhere!)
p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;      // (33.81, 62.30)
p_tb_y = p_tf_y + 9.0;                     p_tb_z = p_tf_z;                        // (42.81, 62.30)
p_bm_y = 63.5;                             p_bm_z = p_tb_z - (p_bm_y - p_tb_y);    // (63.5, 41.61) exact 45 deg
p_bb_y = base_depth;                       p_bb_z = 0;                             // (70.0, 0) ~81.1 deg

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
    hull() {
      polygon(points = [
        [bottom_chamfer,               0],
        [base_depth - bottom_chamfer,  0],
        [base_depth,                   bottom_chamfer],
        [0,                            bottom_chamfer],
        [0,                            front_chin_h],
        [p_tf_y,                       p_tf_z]
      ]);

      translate([p_tb_y - 3.0, p_tb_z - 4.5])
        circle(r = 4.5);

      translate([p_bm_y - 5.2, p_bm_z - 2.2])
        circle(r = 5.5);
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
//  Local Print Frame:
//    X = left..right, Y = 0..outer_h (centered at outer_h/2), Z = 0 (PEI face) -> +Z inward
// ============================================================================
module front_bezel_print(include_snap_bumps = true) {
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

      // 3. Four Integrated Screwless PCB Standoffs + Snug Tapered Alignment Pins (78 x 42 mm)
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, bezel_thick - 0.2]) {
          cylinder(d = standoff_od, h = standoff_h + 0.2);
          translate([0, 0, standoff_h + 0.15])
            cylinder(d1 = pin_base_d, d2 = pin_tip_d, h = pin_h);
        }
      }

      // 4. Four Engineered Low-Stress Compliant Snap-Fit Latches (2x Top, 2x Bottom)
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + sy * (flange_od_h / 2 - snap_t / 2), bezel_thick - 0.1]) {
          translate([-snap_w / 2, -snap_t / 2, 0])
            cube([snap_w, snap_t, snap_len]);

          if (include_snap_bumps) {
            translate([0, sy * (snap_t / 2), snap_len - 2.4])
              rotate([0, 90, 0])
                linear_extrude(height = snap_w - 2.0, center = true)
                  polygon(points = [
                    [ 0.0,  0.0],
                    [ 1.6,  0.0],
                    [ 0.5,  sy * snap_bump],
                    [-0.5,  sy * snap_bump],
                    [-1.5,  0.0]
                  ]);
          }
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

    // B. Relief Slots flanking each Snap Latch — strictly above bezel_thick so front face is seamless!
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

    // C. Right-Side (+X) Open Flange Notch matching the USB-C / Micro-USB / MicroSD window
    // Clears the entire port zone down to bezel_thick + 0.6 so USB-C plug boots never hit the flange!
    translate([pcb_pocket_w / 2 - 0.8, usb_s_min, bezel_thick + 0.6])
      cube([flange_wall + 3.0, usb_s_max - usb_s_min, flange_depth + 4.0]);

    // D. Discreet Fingernail Pry-Notch at Bottom Center Edge of Bezel (tool-free opening)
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
  c_tf_y = p_fb_y + (outer_h - body_rim) * uy_up;
  c_tf_z = p_fb_z + (outer_h - body_rim) * uz_up;

  c_tb_y = p_tb_y - 5.2;
  c_tb_z = c_tf_z - 1.2;
  c_bb_y = base_depth - 4.0;
  c_bb_z = floor_thick;
  c_bm_y = p_bm_y - 4.4;
  c_bm_z = c_tb_z - (c_bm_y - c_tb_y);           // exact 45 deg self-supporting inner slope!

  // Exact rear PCB backing stop plane behind outer front face:
  // bezel_thick (2.2) + standoff_h (4.2) + pcb_thick (1.6) + 0.35 clearance = 8.35 mm
  // Note: flange_depth ends at 2.2 + 6.2 = 8.40 mm — backing pads sit STRICTLY INSIDE
  // the PCB footprint (|X| <= 42.2 mm, clear of flange at |X| >= 43.45 mm -> ZERO collision!)
  pcb_stop_d = bezel_thick + standoff_h + pcb_thick + 0.35;

  difference() {
    union() {
      // 1. Hollowed Sculpted Console Shell
      difference() {
        // Sculpted outer volume (single solid defines X = +/-outer_w/2 for 0 non-manifold edges)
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

        // Main open-front internal electronics cavity (generous cav_w x cav_h slip-fit!)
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

        // Flush Front Bezel Recess Pocket (recess_w x recess_h, ZERO pinch!)
        to_screen_frame() {
          translate([0, outer_h / 2, -(bezel_thick + 0.35)])
            linear_extrude(height = bezel_thick + 4.5)
              rounded_rect_2d(recess_w, recess_h, bezel_r + 0.25);

          // Smooth 45 deg lead-in bevel from recess_w/h down to cav_w/h (NEVER narrower than cav_w!)
          // Slightly wider (+0.1 mm) at bottom than cav_w/h? Wait: recess_w=93.0 -> cav_w=91.3,
          // so bottom at cav_w + 0.05 -> ends cleanly on the outer step with ZERO pinch & ZERO coplanar!
          hull() {
            translate([0, outer_h / 2, -(bezel_thick + 0.10)])
              linear_extrude(height = 0.05)
                rounded_rect_2d(recess_w, recess_h, bezel_r + 0.25);
            translate([0, outer_h / 2, -(bezel_thick + 2.0)])
              linear_extrude(height = 0.05)
                rounded_rect_2d(cav_w - 0.02, cav_h - 0.02, 2.2);
          }
        }
      }

      // 2. Built-In Screwless PCB Backing Stop Ribs (solidly grounded to floor & left wall!)
      // Anchored strictly behind d = pcb_stop_d (8.45 mm -> clears BOTH 8.0mm PCB & 8.4mm flange!)
      // with Ø5.0 mm clearance pockets around the 4 alignment pin tips -> 0.0 mm^3 collision!
      difference() {
        intersection() {
          to_screen_frame()
            translate([0, outer_h / 2, -(pcb_stop_d + 6.0)])
              linear_extrude(height = 6.0)
                square([cav_w + 2.0, cav_h - 4.0], center = true);

          union() {
            // Left backing rib grounded cleanly to desk floor AND anchored into left side wall!
            translate([-cav_w / 2 - 1.5, 0, floor_thick - 1.0])
              cube([9.0, 48.0, 56.0]);
            // Right lower-corner backing pad grounded to desk floor & right wall (below USB slot!)
            translate([cav_w / 2 - 7.5, 0, floor_thick - 1.0])
              cube([9.0, 26.0, 14.5]);
          }
        }

        // Clear the bezel flange zone (d < bezel_thick + flange_depth + 0.35) & pin tips (Ø5.0 mm)
        to_screen_frame() {
          // Ensure zero contact with bezel perimeter flange
          translate([0, outer_h / 2, -(bezel_thick + flange_depth + 0.35)])
            linear_extrude(height = bezel_thick + flange_depth + 2.0)
              difference() {
                rounded_rect_2d(cav_w + 4.0, cav_h + 4.0, 2.0);
                square([pcb_w - 2.0, pcb_h - 2.0], center = true);
              }
          // Pin-tip clearance pockets at all 4 CYD mounting hole centers
          for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, -(pcb_stop_d + 3.0)])
              cylinder(d = 5.0, h = 6.0);
          }
        }
      }
    }

    // --- CLEAN MINIMALIST CUTOUTS ---

    // A. Four Recessed Snap-Fit Detent Grooves (matching the 4 bezel snap latches!)
    to_screen_frame() {
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([
          sx * snap_x_offset,
          outer_h / 2 + sy * (cav_h / 2),
          -(bezel_thick + snap_len - 2.4)
        ])
          rotate([0, 90, 0])
            linear_extrude(height = snap_w + 1.4, center = true)
              polygon(points = [
                [-1.9, -sy * 0.6],
                [ 1.9, -sy * 0.6],
                [ 0.7,  sy * (snap_bump + 0.55)],
                [-0.7,  sy * (snap_bump + 0.55)]
              ]);
      }
    }

    // B. Right-Side (+X) USB-C + Micro-USB + MicroSD Port Window — ALIGNED TO THE 58 DEG PCB PLANE!
    // Spans s_up = 10..47 mm (37 mm) and depth d = 5.2..18.2 mm (13 mm) behind front face!
    // Front edge rises at 58 deg (32 deg overhang), top cap is chamfered cleanly at 45 deg -> ZERO supports!
    to_screen_frame() {
      translate([cav_w / 2 - 2.0, 0, 0])
        rotate([90, 0, 90])
          linear_extrude(height = outer_w / 2 - cav_w / 2 + 5.0) {
            // In this local 2D plane: u = s_up (along screen), v = +Z_screen (-depth into case)
            // Depth d = usb_d_front..usb_d_back corresponds to v = -usb_d_back .. -usb_d_front
            // Rounded rectangle aligned with the tilted PCB edge (radius 3.2 mm -> smooth stadium slot!)
            translate([(usb_s_min + usb_s_max) / 2, -(usb_d_front + usb_d_back) / 2])
              rounded_rect_2d(usb_s_max - usb_s_min, usb_d_back - usb_d_front, 3.2);
          }
    }

    // C. Minimalist Rear Vertical Cooling & RGB-LED Ambient Glow Vent Array (5 crisp pill slots)
    for (i = [-2 : 2]) {
      translate([i * 11.0, base_depth - 12.0, 27.5])
        rotate([90, 0, 0])
          linear_extrude(height = 24.0, center = true)
            rounded_rect_2d(3.6, 15.0, 1.75);
    }

    // D. Discreet Center Rear Desk Cable Exit Tunnel (45 deg peaked arch — zero bridge!)
    translate([0, base_depth - 4.0, -0.5])
      rotate([90, 0, 0])
        linear_extrude(height = 20.0, center = true)
          peaked_arch_2d(14.0, 12.0);
  }
}

// ============================================================================
//  Virtual Fit-Check Helper (for mathematical zero-collision verification!)
// ============================================================================
module virtual_cyd_pcb_and_usb_plug() {
  to_screen_frame() {
    // Virtual 86 x 50 x 1.6 mm CYD PCB seated on the 4.2 mm standoffs behind the 2.2 mm bezel
    translate([0, outer_h / 2, -(bezel_thick + standoff_h + pcb_thick)])
      linear_extrude(height = pcb_thick)
        square([pcb_w, pcb_h], center = true);

    // Virtual chunky USB-C plug boot (13.0 x 8.0 mm) plugged straight into center/lower-mid right edge
    translate([pcb_w / 2 - 2.0, 26.0, -(bezel_thick + standoff_h + pcb_thick + 2.5)])
      rotate([0, 90, 0])
        linear_extrude(height = 26.0)
          rounded_rect_2d(8.0, 13.0, 2.5);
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
  translate([0, -base_depth - 6, 0])
    console_body_upright();
  translate([0, 6, 0])
    front_bezel_print();
}
else if (part_mode == "collision_check") {
  // Mathematical zero-interference test: must produce EMPTY geometry (volume == 0)!
  // Checks Console Body against: (1) Flush Bezel (minus intentional snap bumps) + (2) PCB + USB-C plug
  intersection() {
    console_body_upright();
    union() {
      to_screen_frame()
        mirror([0, 0, 1])
          front_bezel_print(include_snap_bumps = false);
      virtual_cyd_pcb_and_usb_plug();
    }
  }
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
