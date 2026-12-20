// ============================================================================
//  BambuCYDMonitor — Under-Monitor Angled Desk Stand & Enclosure (v1.1)
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  Coordinate System (Upright Desk Frame):
//    X : Left (-X) to Right (+X, USB/SD side in landscape rotation=1)
//    Y : Front (Y=0) to Back (+Y = base_depth)
//    Z : Desk surface (Z=0) Upward (+Z)
//
//  Key Dimensions & Ergonomics:
//    - Overall size : 94.0 mm (W) x 68.0 mm (D) x 52.2 mm (H)
//    - Viewing pitch: 58 deg from desk (32 deg reclined) — ideal under a monitor
//    - PCB cavity   : 86.9 x 50.9 mm with 4x M3 standoffs on exact 78x42 mm grid
//    - 2-piece print: 100% SUPPORT-FREE (all print overhangs <= 34 deg)
//
//  Part selector (override via -D part_mode="..." on CLI):
//    "assembly"        : Upright on desk (for 3D preview & inspection)
//    "shell_print"     : Main body laid flat on front bezel (Z=0, zero supports)
//    "backplate_print" : Vented rear cover laid flat on build plate (Z=0)
//    "both_print"      : Both parts laid flat side-by-side for single-plate print
// ============================================================================

part_mode = "assembly";

$fn = 64;

// --- Ergonomics & Overall Geometry ---
tilt_angle      = 58.0;   // Screen pitch above desk (deg). 55-60 deg ideal under monitor
base_depth      = 68.0;   // Deep footprint prevents tipping when tapping resistive screen
front_chin_h    = 3.0;    // Small vertical front nose so bottom edge isn't knife-sharp
wall            = 3.5;    // Outer side/top wall thickness
floor_thick     = 4.0;    // Solid desk base thickness (houses 1mm rubber-foot recesses)
front_wall      = 2.4;    // Front bezel thickness
outer_radius    = 3.5;    // Rounded front bezel corners
top_depth       = 22.0;   // Depth of top roof perpendicular to screen

// --- ESP32-2432S028R (Heemol 2.8" 2-USB CYD) PCB Dimensions ---
pcb_w           = 86.0;
pcb_h           = 50.0;
pcb_tol         = 0.45;   // FDM clearance per side
cav_w           = pcb_w + 2 * pcb_tol;   // 86.9 mm
cav_h           = pcb_h + 2 * pcb_tol;   // 50.9 mm

outer_w         = cav_w + 2 * wall;      // 93.9 mm
outer_h         = cav_h + 2 * wall;      // 57.9 mm (along tilted screen face)

// 4x M3 Mounting Bosses (exact Sunton CYD 78.0 x 42.0 mm hole pattern)
hole_dx         = 78.0;
hole_dy         = 42.0;
boss_od         = 6.6;
boss_id         = 2.75;   // Self-tapping M3x6 / M3x8 (use 4.0 for M3 heat-set inserts)
boss_h          = 4.2;    // Clears 3.8 mm TFT glass + adhesive tape stack

// Front Screen Cutout (active LCD 57.6 x 43.2 mm, offset away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.4;
screen_offset_x = -2.4;   // Shifted slightly left (away from USB/SD edge)
bezel_chamfer   = 1.6;    // 45 deg bevel for easy corner/edge touches

// Backplate parameters
bp_thick        = 2.4;
bp_tol          = 0.25;   // Fit clearance in rabbet

// --- Derived Unit Vectors & Key Points in Upright (Y, Z) Side Plane ---
// u_up : along front screen face from bottom to top
// u_in : perpendicular into enclosure behind the screen
uy_up = cos(tilt_angle);
uz_up = sin(tilt_angle);
uy_in = sin(tilt_angle);
uz_in = -cos(tilt_angle);

// Outer side-profile vertices in (Y, Z)
p_f0_y = 0;                                   p_f0_z = 0;
p_fb_y = 0;                                   p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;            p_tf_z = p_fb_z + outer_h * uz_up;
p_tb_y = p_tf_y + top_depth * uy_in;          p_tb_z = p_tf_z + top_depth * uz_in;
p_bb_y = base_depth;                          p_bb_z = 0;

// Rear slanted backplane geometry (from p_bb at bottom-rear up to p_tb at top-rear)
back_vy       = p_tb_y - p_bb_y;              // negative (leans forward going up)
back_vz       = p_tb_z - p_bb_z;              // positive
back_len      = sqrt(back_vy * back_vy + back_vz * back_vz);
// Unit vector along back plane going UP (from p_bb to p_tb)
by_up         = back_vy / back_len;
bz_up         = back_vz / back_len;
// Outward normal of back plane (pointing +Y/+Z out the back)
by_out        =  bz_up;
bz_out        = -by_up;
// Rotation around X so local +Y aligns with (by_up, bz_up) and local +Z aligns with (by_out, bz_out)
// Local +Y = (0, cos(a), sin(a)), Local +Z = (0, -sin(a), cos(a)) ->Wait:
// If a = atan2(bz_up, by_up) (around 115 deg):
//   cos(115) = -0.42 = by_up, sin(115) = +0.91 = bz_up -> Local +Y = UP along back!
//   -sin(115) = -0.91 = -by_out, cos(115) = -0.42 = -bz_out -> Local +Z = INWARD into case!
back_rot_x    = atan2(bz_up, by_up);

// Backplate outer dimensions (inset cleanly inside shell rim)
bp_rabbet_w   = outer_w - 2 * wall + 2.0;     // 88.9 mm
bp_rabbet_h   = back_len - 7.0;               // leaves sturdy top & bottom frame lips
bp_center_s   = back_len / 2 + 0.5;           // center along back plane from p_bb

// ============================================================================
//  Helper Transforms & Primitives
// ============================================================================

module rounded_rect_2d(w, h, r) {
  offset(r = r)
    offset(delta = -r)
      square([w, h], center = true);
}

// Transform from Screen-Local frame to Upright Desk frame:
// Screen-Local: X = width (-left/+right), Y = 0..outer_h (bottom..top), Z = 0..depth (front..into case)
module to_screen_frame() {
  // Rotate local +Y to (uy_up, uz_up) and local +Z to (uy_in, uz_in):
  // Ry-check: rotate([tilt_angle, 0, 0]) maps:
  //   (0,1,0) -> (0, cos(t), sin(t))  = u_up  (EXACT!)
  //   (0,0,1) -> (0, -sin(t), cos(t)) = -u_in
  // So mirror([0,0,1]) inside or rotate([tilt_angle,0,0]) with Z going NEGATIVE into case.
  // Even cleaner: use multmatrix directly so right-handed local +Z = u_in, +Y = u_up, +X = +X!
  // Wait: det([X, u_up, u_in]) = (uy_up*uz_in - uz_up*uy_in) = -cos^2 - sin^2 = -1 (left-handed).
  // Use right-handed Screen-Local where:
  //   local X = +X (right)
  //   local Y = u_up (bottom -> top along screen)
  //   local Z = -u_in (OUTWARD normal from screen!) -> then depth INSIDE case is -Z!
  translate([0, p_fb_y, p_fb_z])
    rotate([tilt_angle, 0, 0])
      children();
}

// Transform from Backplane-Local frame to Upright Desk frame:
// Backplane-Local (right-handed!):
//   local X = +X (left..right)
//   local Y = 0..back_len along back face (bottom p_bb -> top p_tb)
//   local Z = INWARD into enclosure (0 = flush outer back surface, +Z = inward)
module to_back_frame() {
  translate([0, p_bb_y, p_bb_z])
    rotate([back_rot_x, 0, 0])
      children();
}

// Outer solid wedge with sleek rounded front-face silhouette
module outer_body_solid() {
  intersection() {
    // Side profile (Y, Z) extruded cleanly across X
    rotate([90, 0, 90])
      linear_extrude(height = outer_w, center = true)
        polygon(points = [
          [p_f0_y, p_f0_z],
          [p_fb_y, p_fb_z],
          [p_tf_y, p_tf_z],
          [p_tb_y, p_tb_z],
          [p_bb_y, p_bb_z]
        ]);

    // Rounded X-Y front face silhouette extruded generously along screen depth (-Z in screen frame)
    to_screen_frame()
      translate([0, outer_h / 2, -90])
        linear_extrude(height = 100)
          rounded_rect_2d(outer_w, outer_h + 12, outer_radius);
  }
}

// ============================================================================
//  Part 1: Main Angled Desk Stand Shell (defined in Upright Desk Frame)
// ============================================================================
module stand_shell_upright() {
  // Inner cavity polygon points in (Y, Z) plane — stays strictly above floor_thick (4 mm)
  // and strictly behind front_wall (2.4 mm) and below top roof (wall = 3.5 mm)
  c_bot_z = floor_thick;
  // Intersection of inner front plane (shifted by front_wall along u_in) with Z = floor_thick
  // Front inner line: (p_fb_y + front_wall*uy_in, p_fb_z + front_wall*uz_in) + t*(uy_up, uz_up)
  t_bot   = (c_bot_z - (p_fb_z + front_wall * uz_in)) / uz_up;
  c_fb_y  = p_fb_y + front_wall * uy_in + t_bot * uy_up;
  c_fb_z  = c_bot_z;

  // Inner top-front corner (wall inward from top edge, front_wall inward from front face)
  c_tf_y  = p_fb_y + (outer_h - wall) * uy_up + front_wall * uy_in;
  c_tf_z  = p_fb_z + (outer_h - wall) * uz_up + front_wall * uz_in;

  // Extend cavity straight out past the rear face so back opening is completely clean
  c_tb_y  = c_tf_y + (top_depth + 12.0) * uy_in;
  c_tb_z  = c_tf_z + (top_depth + 12.0) * uz_in;
  c_bb_y  = base_depth + 12.0;
  c_bb_z  = c_bot_z;

  difference() {
    union() {
      // 1. Hollowed Main Housing
      difference() {
        outer_body_solid();

        // Main internal PCB & electronics cavity
        intersection() {
          rotate([90, 0, 90])
            linear_extrude(height = cav_w, center = true)
              polygon(points = [
                [c_fb_y, c_fb_z],
                [c_tf_y, c_tf_z],
                [c_tb_y, c_tb_z],
                [c_bb_y, c_bb_z]
              ]);

          // Keep clean rounded inner top corners matching outer profile
          to_screen_frame()
            translate([0, outer_h / 2, -95])
              linear_extrude(height = 100)
                rounded_rect_2d(cav_w, cav_h, 1.8);
        }
      }

      // 2. Four M3 PCB Mounting Standoff Bosses (exact 78 x 42 mm CYD spacing)
      // Built in screen-local frame growing inward (-Z from -front_wall to -(front_wall + boss_h))
      to_screen_frame() {
        for (sx = [-1, 1], sy = [-1, 1]) {
          translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, -(front_wall + boss_h)])
            cylinder(d = boss_od, h = boss_h + 0.8);
        }
      }

      // 3. Two Rear Backplate Screw Bosses (inside top-left & top-right rear corners)
      // Grow perpendicular INWARD (+Z) from the recessed backplate rabbet!
      to_back_frame() {
        for (sx = [-1, 1]) {
          translate([sx * (bp_rabbet_w / 2 - 5.2), bp_center_s + bp_rabbet_h / 2 - 4.8, bp_thick - 0.1])
            cylinder(d = 7.6, h = 7.5);
        }
      }
    }

    // --- CLEAN NON-COPLANAR CUTOUTS ---

    // A. Front Display Cutout + 45 deg Chamfered Bezel (in Screen-Local frame)
    to_screen_frame() {
      translate([screen_offset_x, outer_h / 2, -(front_wall + 1.0)])
        linear_extrude(height = front_wall + 2.0)
          rounded_rect_2d(screen_w, screen_h, 1.4);

      // 45 deg outer chamfer on Z=0 outer front face
      translate([screen_offset_x, outer_h / 2, 0])
        hull() {
          translate([0, 0, 0.2])
            linear_extrude(height = 0.05)
              rounded_rect_2d(screen_w + 2 * bezel_chamfer, screen_h + 2 * bezel_chamfer, 2.4);
          translate([0, 0, -bezel_chamfer])
            linear_extrude(height = 0.05)
              rounded_rect_2d(screen_w, screen_h, 1.4);
        }
    }

    // B. Four M3 Screw Pilot Holes in PCB Standoffs (stop 0.8 mm short of front face!)
    to_screen_frame() {
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, -(front_wall + boss_h + 0.5)])
          cylinder(d = boss_id, h = boss_h + 0.2);
      }
    }

    // C. Right-Side Port Slot (+X edge: fits BOTH USB-C & Micro-USB plugs + MicroSD card)
    to_screen_frame() {
      translate([cav_w / 2 - 1.5, outer_h / 2 - 18.0, -(front_wall + boss_h + 13.5)])
        cube([wall + 4.0, 36.0, 12.5]);
    }

    // D. Recessed Rear Backplate Rabbet (seats backplate flush with angled back surface)
    to_back_frame() {
      translate([0, bp_center_s, -1.0])
        linear_extrude(height = bp_thick + 1.05)
          rounded_rect_2d(bp_rabbet_w, bp_rabbet_h, 2.2);

      // Two M3 pilot holes into the rear screw bosses
      for (sx = [-1, 1]) {
        translate([sx * (bp_rabbet_w / 2 - 5.2), bp_center_s + bp_rabbet_h / 2 - 4.8, bp_thick - 0.5])
          cylinder(d = 2.75, h = 7.2);
      }
    }

    // E. Rear Desk-Level Cable Routing Pass-Through Tunnel (center of back heel, Z = 0..8 mm)
    translate([0, base_depth - 6.0, 4.0])
      rotate([90, 0, 0])
        linear_extrude(height = 18.0, center = true)
          rounded_rect_2d(15.0, 8.0, 2.5);

    // F. Four Recessed Anti-Slip Rubber Foot Pockets on Desk Bottom (Ø10.2 x 1.0 mm deep)
    for (fx = [-34.0, 34.0], fy = [12.0, base_depth - 12.0]) {
      translate([fx, fy, -0.4])
        cylinder(d = 10.2, h = 1.4);
    }
  }
}

// ============================================================================
//  Part 2: Vented Snap/Screw Rear Cover (defined flat on Z=0 for printing)
// ============================================================================
module backplate_flat() {
  bp_w = bp_rabbet_w - 2 * bp_tol;
  bp_h = bp_rabbet_h - 2 * bp_tol;

  difference() {
    union() {
      // Flush rear plate (Z = 0..bp_thick)
      linear_extrude(height = bp_thick)
        rounded_rect_2d(bp_w, bp_h, 2.0);

      // Inner perimeter stiffening & registration rim (Z = bp_thick..bp_thick+2.0)
      translate([0, 0, bp_thick - 0.1])
        difference() {
          linear_extrude(height = 2.1)
            rounded_rect_2d(bp_w - 3.6, bp_h - 3.6, 1.4);
          translate([0, 0, -0.2])
            linear_extrude(height = 2.6)
              rounded_rect_2d(bp_w - 7.6, bp_h - 7.6, 1.0);
        }
    }

    // 5x Horizontal Cooling / WiFi RF / RGB LED Ambient Glow Slots
    for (row = [-2 : 2]) {
      translate([0, row * 4.8 - 1.5, -0.5])
        linear_extrude(height = bp_thick + 3.5)
          rounded_rect_2d(bp_w - 24.0, 2.3, 1.0);
    }

    // Rear cable exit arch at bottom center of backplate
    translate([0, -bp_h / 2 + 2.0, -0.5])
      linear_extrude(height = bp_thick + 3.5)
        rounded_rect_2d(14.5, 9.0, 3.0);

    // 2x Countersunk M3 Mounting Holes near top corners
    for (sx = [-1, 1]) {
      translate([sx * (bp_rabbet_w / 2 - 5.2), bp_h / 2 - 4.8, -0.5]) {
        cylinder(d = 3.3, h = bp_thick + 4.0);
        // Countersink cone on outer face (Z=0)
        translate([0, 0, 0.4])
          cylinder(d1 = 6.2, d2 = 3.3, h = 1.6);
      }
    }
  }
}

// ============================================================================
//  Orientations & Assembly Selector
// ============================================================================

// Rotate upright shell so front screen face lies flat on Z=0 (build plate) for support-free printing
module stand_shell_flat_for_print() {
  // Inverse of to_screen_frame() followed by flip so screen face is Z=0 and case grows into +Z
  rotate([180, 0, 0])
    rotate([-tilt_angle, 0, 0])
      translate([0, -p_fb_y, -p_fb_z])
        stand_shell_upright();
}

if (part_mode == "shell_print") {
  stand_shell_flat_for_print();
}
else if (part_mode == "backplate_print") {
  backplate_flat();
}
else if (part_mode == "both_print") {
  translate([0, -outer_h / 2 - 8, 0])
    stand_shell_flat_for_print();
  translate([0, bp_rabbet_h / 2 + 8, 0])
    backplate_flat();
}
else {
  // "assembly": Standing upright on the desk (Z=0 = desk surface, screen facing -Y)
  color("#1E242C")
    stand_shell_upright();

  // Place vented backplate cleanly inside the rear rabbet (0.05 mm inset to prevent coplanar faces)
  color("#00AE42")
    to_back_frame()
      translate([0, bp_center_s, 0.05])
        backplate_flat();
}
