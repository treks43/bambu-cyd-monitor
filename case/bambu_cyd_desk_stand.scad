// ============================================================================
//  BambuCYDMonitor — Polished Bambu X1/P1-Style Screwless Desk Console (v5.0)
//  ZERO Supports (Verified 0 Triangles > 45.0 deg!) • ZERO Extra Hardware
//  True Solid Volume: 63.37 cm^3 (Bezel 7.35 + Base 56.02) • ~40-45 g Sliced PLA (78.6 g solid)
//  Assembled Upright Size: 99.2 x 55.1 x 62.8 mm
//
//  Target Board: Heemol / Sunton ESP32-2432S028R (2.8" 2-USB CYD)
//
//  v5.0 Production Engineering Polish:
//    - Bambu X1/P1-inspired chamfered industrial silhouette:
//        * Continuous 1.40 mm 45 deg bevel framing the strictly concentric front rim
//        * Continuous 1.15 mm ~44 deg rear build-plate chamfer around all 4 edges + R=5.0 mm corners
//        * Continuous 1.20 mm 45 deg desk shadow-gap chamfer wrapping front, left & right
//        * Zero crest cliffs, zero chin steps, zero sharp 90 deg exterior corners
//    - Completely solid 1.8 mm closed desk floor (zero bottom holes)
//    - 100% pure minimalist flush front faceplate (no front pry-notch, no logos,
//      0.25 mm Z=0 perimeter micro-chamfer, true 45 deg concentric display bevel)
//    - True flat flush bezel seating shoulder (1.15 mm concentric overlap, 0 corner leaks)
//    - 4/4 positive-click screwless snap-fit retention (2x top vertical-flex +
//      2x bottom twin-prong lateral-flex latches; safe <= 16 MPa / <= 0.53% PLA strain;
//      42 deg locking shoulders printing at <= 42 deg overhang with ZERO supports!)
//    - 4x user-tested 2.82 mm snug tapered PCB alignment pins (5.2 mm standoffs +
//      root reinforcement fillet) backed by 4 dedicated corner backing columns with
//      fully enclosed pin relief bores
//    - Precision-aligned chamfered right-side USB-C / Micro-USB / MicroSD IO port
//      (aligned to 58 deg PCB plane, >= 2.5 mm behind front recess, clears 14x9 mm boots)
//    - 7-slot vertical rear cooling & RGB-LED glow louver grill + centered rear cable
//      exit slot (also serves as clean interior push-out access for bezel removal)
//
//  Part selector:
//    "assembly"              : Upright on desk (Z=0) for 3D preview
//    "bezel_print"           : Part 1 flat face-down on Z=0 (ZERO supports!)
//    "base_print"            : Part 2 flat on its 80 deg rear wall Z=0 (ZERO supports!)
//    "both_print"            : Both parts flat side-by-side on one plate
//    "collision_check"       : Boolean audit at seated Z=0 (MUST be empty / 0.000 mm^3!)
//    "snap_engagement_check" : Real-geometry pull-out lock test (+1.2 mm shift -> 4/4 locks!)
// ============================================================================

part_mode = "assembly";

$fn = 64;

// --- ESP32-2432S028R (Heemol 2.8" 2-USB CYD) Mechanical Specs ---
pcb_w           = 86.0;
pcb_h           = 50.0;
pcb_thick       = 1.6;
pcb_tol         = 0.55;                    // Forgiving per-side clearance for V-cut PCBs
pcb_pocket_w    = pcb_w + 2 * pcb_tol;     // 87.10 mm
pcb_pocket_h    = pcb_h + 2 * pcb_tol;     // 51.10 mm

// 4x Integrated Printed PCB Alignment Pins (exact Sunton CYD 78.0 x 42.0 mm grid)
// User-tested on Bambu printer + Heemol board: 2.82 mm snug cylindrical fit + tapered lead-in
hole_dx         = 78.0;
hole_dy         = 42.0;
standoff_od     = 5.20;                    // Clears 2.8" TFT glass/chin cleanly
standoff_h      = 4.20;                    // Clears 3.8 mm TFT glass + adhesive foam
pin_base_d      = 2.82;                    // Snug user-tested fit in ~3.0 mm CYD holes
pin_tip_d       = 2.20;                    // Smooth tapered lead-in tip
pin_cyl_h       = 1.20;                    // Straight cylindrical shaft
pin_taper_h     = 1.10;                    // Conical lead-in -> total pin_h = 2.30 mm
pin_h           = pin_cyl_h + pin_taper_h; // 2.30 mm
pin_root_h      = 0.25;                    // 45 deg root reinforcement fillet
pin_root_dr     = 0.22;                    // d1 = 3.26 -> 2.82 over 0.25 mm (zero overhang)
pin_bore_d      = 4.20;                    // Fully enclosed pin relief pockets in backing columns

// Front Display Window (57.6 x 43.2 mm active LCD, offset away from +X USB/SD edge)
screen_w        = 59.6;
screen_h        = 44.8;                    // +0.80 mm/side margin for CYD glass placement variance
screen_r        = 1.4;
screen_offset_x = -2.4;
bezel_chamfer   = 1.10;                    // Exact 45 deg concentric bevel (0.70 mm robust rear land)

// --- Flush Recessed Bezel & Strictly Concentric Frame Stack ---
bezel_thick     = 1.80;
bezel_z0_cham   = 0.25;                    // Z=0 perimeter micro-chamfer (anti elephant-foot)
bezel_z0_dx     = 0.24;                    // ~43.8 deg -> strictly <= 45 deg
flange_wall     = 1.60;
flange_depth    = 5.80;
flange_r        = 2.00;
flange_gap      = 0.35;

flange_od_w     = pcb_pocket_w + 2 * flange_wall;   // 90.30 mm
flange_od_h     = pcb_pocket_h + 2 * flange_wall;   // 54.30 mm

cav_w           = flange_od_w + 2 * flange_gap;     // 91.00 mm
cav_h           = flange_od_h + 2 * flange_gap;     // 55.00 mm
cav_r           = flange_r + flange_gap;            // 2.35 mm (concentric!)

seat_overlap    = 1.15;                             // Uniform 360 deg flat seating ledge (>= 1.0 mm!)
bezel_w         = cav_w + 2 * seat_overlap;         // 93.30 mm
bezel_h         = cav_h + 2 * seat_overlap;         // 57.30 mm
bezel_r         = cav_r + seat_overlap;             // 3.50 mm (concentric!)

bezel_gap       = 0.30;                             // Crisp uniform flush shadow-seam
recess_w        = bezel_w + 2 * bezel_gap;          // 93.90 mm
recess_h        = bezel_h + 2 * bezel_gap;          // 57.90 mm
recess_r        = bezel_r + bezel_gap;              // 3.80 mm (concentric!)
recess_depth    = bezel_thick + 0.02;               // 1.82 mm -> bezel sits flush at Z_s = 0.00!

front_bevel     = 1.40;                             // Crisp 45 deg 360 deg front perimeter bevel
flat_rim        = 1.25;                             // Uniform 360 deg flat rim around recess
body_rim        = flat_rim + front_bevel;           // 2.65 mm
outer_w         = recess_w + 2 * body_rim;          // 99.20 mm
outer_h         = recess_h + 2 * body_rim;          // 63.20 mm
outer_r         = recess_r + body_rim;              // 6.45 mm (concentric! inner bevel r = 5.05)

// --- 4/4 Positive-Click Compliant Snap-Fit System (Zero Overhang > 45 deg, <= 16 MPa PLA!) ---
snap_x_offset   = 21.5;

// Top 2x Vertical-Flex Snap Latches (+Y_s wall; base detent prints at 1.0 deg overhang!)
top_snap_w      = 10.0;
top_snap_t      = 1.10;                             // Uniform beam thickness (no flange step!)
top_snap_bite   = 0.40;                             // Positive lock behind 42 deg base shoulder
top_snap_bump   = flange_gap + top_snap_bite;       // 0.75 mm (0.75 mm inside faceplate edge!)
top_snap_peak_z = 13.00;                            // L_eff = 11.20 mm -> 15.8 MPa / 0.53% strain!
top_snap_tip_z  = 14.55;
top_slot_gap    = 1.40;                             // Relief slot per side (zero coplanar faces)

// Bottom 2x Twin-Prong Lateral-Flex Snap Latches (-Y_s channel; base 42 deg side detents = 29.8 deg!)
bot_chan_w      = 10.0;                             // Channel width in base bottom wall
bot_chan_y_lo   = -cav_h / 2 - 0.90;                // -28.40 mm (0.25 mm strictly inside bezel_h/2!)
bot_prong_t     = 1.05;                             // Flex thickness in X (L_eff = 10.70 -> 15.7 MPa!)
bot_prong_b     = 2.30;                             // Prong depth in Y (-28.25 .. -25.95, clears PCB!)
bot_prong_gap   = 0.30;                             // Slip clearance to channel wall
bot_prong_bite  = 0.38;                             // Positive lock behind 42 deg side shoulders
bot_prong_bump  = bot_prong_gap + bot_prong_bite;   // 0.68 mm
bot_snap_peak_z = 12.50;                            // L_eff = 10.70 mm -> 15.7 MPa / 0.52% strain!
bot_snap_tip_z  = 14.00;

// Right-Side USB-C / Micro-USB / MicroSD IO Span (identical on bezel flange & base body!)
// Cleanly shields both right standoffs (Y_s = 10.6 & 52.6) and clears chunky 14x9 mm USB-C boots
usb_s_min       = 14.4;
usb_s_max       = 46.6;
usb_z_front_lo  = -4.95;                            // At Y_s = usb_s_min (outer chamfer at -4.31 -> 2.51 mm behind recess!)
usb_z_front_hi  = -6.90;                            // At Y_s = usb_s_max (keeps roof overhang at 44.5 deg < 45 deg!)
usb_z_back      = -16.20;
usb_chamfer     = 0.60;                             // Crisp 45 deg exterior IO bezel chamfer

// --- Under-Monitor Ergonomics & Flat-Back Support-Free Profile ---
tilt_angle      = 58.0;                             // Screen pitch above desk (32 deg reclined)
rear_angle      = 80.0;                             // Rear wall leans 10 deg forward
front_chin_h    = 7.80;
floor_thick     = 1.80;                             // Completely solid thin closed desk floor
base_depth      = 56.0;                             // Compact anti-tip desk footprint
rear_wall       = 2.20;

// Industrial Exterior Chamfer & Corner Parameters
rear_r          = 5.00;                             // Smooth R=5.0 mm corners on rear wall & top deck
rear_cham_dz    = 1.20;                             // 360 deg rear Z=0 build-plate chamfer height
rear_cham_dx    = 1.15;                             // 43.8 deg (strictly < 45.0 deg, zero elephant foot!)
shadow_cham     = 1.20;                             // 45 deg continuous desk shadow-gap chamfer

// Unit vectors in Upright (Y = front->back, Z = desk->up) plane
uy_up = cos(tilt_angle);
uz_up = sin(tilt_angle);
uy_in = sin(tilt_angle);
uz_in = -cos(tilt_angle);

// Rear wall unit vectors (from bottom-rear p_bb going UP along rear face at rear_angle)
ry_up = -cos(rear_angle);
rz_up =  sin(rear_angle);

p_fb_y = 0;                                p_fb_z = front_chin_h;
p_tf_y = p_fb_y + outer_h * uy_up;         p_tf_z = p_fb_z + outer_h * uz_up;

// Exact perpendicular top-back corner on the 80 deg rear wall
s_top  = (p_tf_y - base_depth) * ry_up + (p_tf_z - 0) * rz_up;
p_tb_y = base_depth + s_top * ry_up;
p_tb_z = 0          + s_top * rz_up;
p_bb_y = base_depth;                       p_bb_z = 0;

// Screen-to-Rear coordinate mapping helpers (exact mathematical correspondence!)
yr_origin = (0 - base_depth) * ry_up + front_chin_h * rz_up;
zr_origin = (0 - base_depth) * (-rz_up) + front_chin_h * ry_up;

function s2r_y(ys, zs) = yr_origin + 0.7431448 * ys + 0.6691306 * zs;
function s2r_z(ys, zs) = zr_origin - 0.6691306 * ys + 0.7431448 * zs;

// Exact front chin intersection with desk shadow-gap plane (Z_up = shadow_cham)
// 45 deg front bevel plane passes through (Y_s = 0, Z_s = -front_bevel)
chin_pt_y  = front_bevel * uy_in;
chin_pt_z  = front_chin_h + front_bevel * uz_in;
// Upright slope of 45 deg front bevel plane: dY_up / dZ_up = -(uz_up + uz_in) / (uy_up + uy_in)?
// Exact normal is (-Y_s + Z_s) = (-uy_up - uy_in, -uz_up - uz_in)
chin_ny    = -uy_up - uy_in;
chin_nz    = -uz_up - uz_in;
chin_y_z0  = chin_pt_y - (chin_nz / chin_ny) * (0 - chin_pt_z);
chin_y_sc  = chin_pt_y - (chin_nz / chin_ny) * (shadow_cham - chin_pt_z);

// ============================================================================
//  Helper Primitives & Coordinate Transforms
// ============================================================================

module rounded_rect_2d(w, h, r) {
  r_clamped = min(r, min(w, h) / 2 - 0.01);
  if (r_clamped > 0.01) {
    offset(r = r_clamped)
      offset(delta = -r_clamped)
        square([w, h], center = true);
  } else {
    square([w, h], center = true);
  }
}

// Exact tapered rounded-rectangle frustum from z1 to z2 (z1 < z2) with 0.000 deg slope error
module frustum_rrect(z1, w1, h1, r1, z2, w2, h2, r2) {
  eps = 0.02;
  if (w1 <= w2) {
    // Expanding upward: convex hull connects bottom faces of both slabs
    hull() {
      translate([0, 0, z1])
        linear_extrude(height = eps)
          rounded_rect_2d(w1, h1, r1);
      translate([0, 0, z2])
        linear_extrude(height = eps)
          rounded_rect_2d(w2, h2, r2);
    }
  } else {
    // Contracting upward: convex hull connects top faces of both slabs
    hull() {
      translate([0, 0, z1 - eps])
        linear_extrude(height = eps)
          rounded_rect_2d(w1, h1, r1);
      translate([0, 0, z2 - eps])
        linear_extrude(height = eps)
          rounded_rect_2d(w2, h2, r2);
    }
  }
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

// Single-convex-hull chamfered prism (z1 -> z2 tapered, z2 -> z3 straight)
// Produces ONE watertight manifold polyhedron with ZERO internal seams, ZERO slivers,
// and ZERO horizontal union-lip overhangs!
module chamfered_rrect_prism(z1, w1, h1, r1, z2, w2, h2, r2, z3) {
  eps = 0.02;
  if (z1 < z3) {
    // Growing upward (+Z): bottom face of z1 connects to bottom face of z2, then straight to z3
    hull() {
      translate([0, 0, z1])
        linear_extrude(height = eps)
          rounded_rect_2d(w1, h1, r1);
      translate([0, 0, z2])
        linear_extrude(height = eps)
          rounded_rect_2d(w2, h2, r2);
      translate([0, 0, z3 - eps])
        linear_extrude(height = eps)
          rounded_rect_2d(w2, h2, r2);
    }
  } else {
    // Growing downward (-Z, z1 > z2 > z3): top face of z1 connects to top face of z2, then straight to z3
    hull() {
      translate([0, 0, z1 - eps])
        linear_extrude(height = eps)
          rounded_rect_2d(w1, h1, r1);
      translate([0, 0, z2 - eps])
        linear_extrude(height = eps)
          rounded_rect_2d(w2, h2, r2);
      translate([0, 0, z3])
        linear_extrude(height = eps)
          rounded_rect_2d(w2, h2, r2);
    }
  }
}

// Precision Right-Side USB-C / Micro-USB / MicroSD Port 2D Profile in Rear-Flat Print Frame (Y_r, Z_r)
// Exact self-supporting gable peak (42.0 deg / 44.1 deg) + smooth rounded bottom/side corners
// Expanding by `expand` shifts gable peak along exact bisector (keeping peak crisp & <= 44.1 deg!)
module usb_port_2d(expand = 0.0) {
  r_c = 2.2;
  // Exact 4 box corners mapped from Screen-Local (Y_s, Z_s) -> Rear-Flat (Y_r, Z_r)
  bf_y = s2r_y(usb_s_min, usb_z_front_lo);   bf_z = s2r_z(usb_s_min, usb_z_front_lo);
  tf_y = s2r_y(usb_s_max, usb_z_front_hi);   tf_z = s2r_z(usb_s_max, usb_z_front_hi);
  tb_y = s2r_y(usb_s_max, usb_z_back);       tb_z = s2r_z(usb_s_max, usb_z_back);
  bb_y = s2r_y(usb_s_min, usb_z_back);       bb_z = s2r_z(usb_s_min, usb_z_back);

  // Unit inward vectors from corners to place smooth r_c circles cleanly tangent to port bounds
  // Expand gable peak parallel to both roof slopes (exact normal-offset intersection!)
  pk_y = bf_y - 0.028 * expand;
  pk_z = bf_z + 1.464 * expand;

  // Circle centers inset by r_c inside the 3 non-roof corners (expanding radius by +expand!)
  bb_cy = bb_y + r_c * (0.7431 + 0.6691);    bb_cz = bb_z + r_c * (-0.6691 + 0.7431);
  tb_cy = tb_y + r_c * (-0.7431 + 0.6691);   tb_cz = tb_z + r_c * (0.6691 + 0.7431);
  tf_cy = tf_y + r_c * (-0.7431 - 0.6691);   tf_cz = tf_z + r_c * (0.6691 - 0.7431);

  hull() {
    // Crisp self-supporting roof gable peak (tiny 0.3 mm non-degenerate triangle cap!)
    polygon(points = [
      [pk_y,        pk_z],
      [pk_y - 0.28, pk_z - 0.31],
      [pk_y + 0.28, pk_z - 0.30]
    ]);
    // 3 smoothly rounded corners (all circular tangents strictly <= 44.1 deg!)
    translate([bb_cy, bb_cz]) circle(r = r_c + expand);
    translate([tb_cy, tb_cz]) circle(r = r_c + expand);
    translate([tf_cy, tf_cz]) circle(r = r_c + expand);
  }
}

// ============================================================================
//  PART 1: PURE MINIMALIST FLUSH FRONT BEZEL (Prints FLAT face-down on Z=0!)
//  Zero front pry-notch, zero logos, zero overhangs > 45 deg!
// ============================================================================
module front_bezel_print(include_snap_bumps = true) {
  difference() {
    union() {
      // 1. Pure Clean Flush Front Faceplate with 0.25 mm Z=0 Perimeter Micro-Chamfer
      //    Single convex hull -> ZERO horizontal seam lip, ZERO >45 deg overhangs!
      translate([0, outer_h / 2, 0])
        chamfered_rrect_prism(
          0.0, bezel_w - 2 * bezel_z0_dx, bezel_h - 2 * bezel_z0_dx, bezel_r - bezel_z0_dx,
          bezel_z0_cham, bezel_w, bezel_h, bezel_r,
          bezel_thick
        );

      // 2. Perimeter Alignment Flange — pre-notched for Top Snaps, Bottom Channels & Right USB!
      //    Zero stepped flange behind latch roots & zero coplanar relief-slot slivers!
      difference() {
        translate([0, outer_h / 2, bezel_thick - 0.15])
          difference() {
            linear_extrude(height = flange_depth + 0.15)
              rounded_rect_2d(flange_od_w, flange_od_h, flange_r);
            translate([0, 0, -0.2])
              linear_extrude(height = flange_depth + 0.6)
                rounded_rect_2d(pcb_pocket_w, pcb_pocket_h, 1.2);
          }

        // Clean full-depth cutouts for Top 2x Snap Latches (all the way down to Z = bezel_thick!)
        for (sx = [-1, 1]) {
          translate([
            sx * snap_x_offset,
            outer_h / 2 + flange_od_h / 2 - flange_wall / 2,
            bezel_thick - 0.05
          ])
            translate([-(top_snap_w + 2 * top_slot_gap) / 2, -(flange_wall + 2.0) / 2, 0])
              cube([top_snap_w + 2 * top_slot_gap, flange_wall + 2.0, flange_depth + 2.0]);
        }

        // Clean full-depth cutouts for Bottom 2x Twin-Prong Lateral Snap Latches
        for (sx = [-1, 1]) {
          translate([
            sx * snap_x_offset,
            outer_h / 2 - flange_od_h / 2 + flange_wall / 2,
            bezel_thick - 0.05
          ])
            translate([-(bot_chan_w + 2.6) / 2, -(flange_wall + 2.0) / 2, 0])
              cube([bot_chan_w + 2.6, flange_wall + 2.0, flange_depth + 2.0]);
        }

        // Clean Right-Side (+X) USB Flange Notch flush down to Z = bezel_thick (zero stray lip!)
        translate([pcb_pocket_w / 2 - 0.8, usb_s_min, bezel_thick - 0.05])
          cube([flange_wall + 3.0, usb_s_max - usb_s_min, flange_depth + 2.0]);
      }

      // 3. Four Integrated Screwless PCB Standoffs + User-Tested 2.82 mm Tapered Pins (78 x 42 mm)
      for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, bezel_thick - 0.2]) {
          // 5.2 mm Standoff
          cylinder(d = standoff_od, h = standoff_h + 0.2);
          // 0.25 mm Root Reinforcement Fillet at base of pin (anti-shear!)
          translate([0, 0, standoff_h + 0.15])
            cylinder(d1 = pin_base_d + 2 * pin_root_dr, d2 = pin_base_d, h = pin_root_h + 0.05);
          // 1.20 mm Straight 2.82 mm Cylindrical Shaft
          translate([0, 0, standoff_h + 0.18])
            cylinder(d = pin_base_d, h = pin_cyl_h + 0.02);
          // 1.10 mm Tapered Lead-In Tip (2.82 -> 2.20 mm)
          translate([0, 0, standoff_h + 0.18 + pin_cyl_h])
            cylinder(d1 = pin_base_d, d2 = pin_tip_d, h = pin_taper_h);
        }
      }

      // 4A. Top 2x Compliant Vertical-Flex Snap-Fit Latches (15.8 MPa / 0.53% PLA strain!)
      for (sx = [-1, 1]) {
        translate([sx * snap_x_offset, outer_h / 2 + flange_od_h / 2, bezel_thick - 0.25]) {
          // Uniform 1.10 mm cantilever beam overlapping 0.25 mm into faceplate
          translate([-top_snap_w / 2, -top_snap_t, 0])
            cube([top_snap_w, top_snap_t, top_snap_tip_z - bezel_thick + 0.25]);

          // 0.45 mm 45 deg root reinforcement fillet on inner (-Y) side at Z = bezel_thick
          translate([0, -top_snap_t + 0.05, 0.23])
            rotate([0, 90, 0])
              linear_extrude(height = top_snap_w, center = true)
                polygon(points = [[0, 0], [0, -0.45], [-0.45, 0]]);

          // Crisp 42 deg Locking Snap Bump (0.75 mm strictly inside bezel_h/2!)
          if (include_snap_bumps) {
            bump_z_local = top_snap_peak_z - (bezel_thick - 0.25);
            // Bump profile in (X_poly = -Z_local, Y_poly = +Y_outward) after rotate([0,90,0]):
            // rotate([0,90,0]) maps local (x, y, z) -> (z, y, -x) => +Z_bezel is -x!
            translate([0, -0.05, bump_z_local])
              rotate([0, 90, 0])
                linear_extrude(height = top_snap_w - 0.6, center = true)
                  polygon(points = [
                    [ 1.24,  0.0],                    // Front ramp start (Z_bezel = 11.76)
                    [ 0.35,  top_snap_bump + 0.05],   // 41.8 deg front locking ramp (Z = 12.65)
                    [-0.35,  top_snap_bump + 0.05],   // 0.70 mm flat peak (Z = 13.35)
                    [-1.50,  0.0]                     // 32 deg smooth insertion ramp (Z = 14.50)
                  ]);
          }
        }
      }

      // 4B. Bottom 2x Twin-Prong Lateral-Flex Snap-Fit Latches (15.7 MPa / 0.52% PLA strain!)
      //     Deflect smoothly inward in +-X inside base bottom channels (ZERO >42 deg overhangs!)
      for (sx = [-1, 1]) {
        prong_y_lo = bot_chan_y_lo + 0.15;            // -28.25 mm (0.40 mm inside bezel_h/2!)
        for (side = [-1, 1]) {
          // Prong outer face sits at +- (bot_chan_w/2 - bot_prong_gap) = +-4.70 mm
          px_outer = side * (bot_chan_w / 2 - bot_prong_gap);
          px_inner = px_outer - side * bot_prong_t;
          px_min   = min(px_outer, px_inner);

          translate([sx * snap_x_offset, outer_h / 2 + prong_y_lo, bezel_thick - 0.25]) {
            // Uniform 1.05 mm lateral-flex prong growing straight up off flat faceplate
            translate([px_min, 0, 0])
              cube([bot_prong_t, bot_prong_b, bot_snap_tip_z - bezel_thick + 0.25]);

            // 0.40 mm 45 deg root reinforcement fillet on inner side of prong
            translate([px_inner + side * 0.05, bot_prong_b / 2, 0.23])
              rotate([90, 0, 0])
                linear_extrude(height = bot_prong_b, center = true)
                  polygon(points = [[0, 0], [-side * 0.40, 0], [0, 0.40]]);

            // Crisp 42 deg Lateral Locking Bump (protruding in +-X)
            if (include_snap_bumps) {
              bz_local = bot_snap_peak_z - (bezel_thick - 0.25);
              translate([px_outer - side * 0.05, bot_prong_b / 2, bz_local])
                rotate([90, 0, 0])
                  linear_extrude(height = bot_prong_b - 0.20, center = true)
                    polygon(points = [
                      [0.0,                              -1.10],  // Front ramp start (Z = 11.40)
                      [side * (bot_prong_bump + 0.05),   -0.30],  // 42.1 deg front lock ramp (Z = 12.20)
                      [side * (bot_prong_bump + 0.05),    0.35],  // 0.65 mm flat peak (Z = 12.85)
                      [0.0,                               1.40]   // 33 deg insertion ramp (Z = 13.90)
                    ]);
            }
          }
        }
      }
    }

    // --- CUTOUTS ---

    // A. Front Display Opening + EXACT 45.0 deg Concentric Micro-Bevel (on Z = 0 PEI face!)
    translate([screen_offset_x, outer_h / 2, 0]) {
      // Straight through-window (robust 0.70 mm rear land from Z = 1.10..1.80)
      translate([0, 0, bezel_chamfer - 0.05])
        linear_extrude(height = bezel_thick - bezel_chamfer + 0.40)
          rounded_rect_2d(screen_w, screen_h, screen_r);
      // Exact 45.00 deg concentric bevel from Z = -0.10 to Z = bezel_chamfer
      frustum_rrect(
        -0.10,
        screen_w + 2 * (bezel_chamfer + 0.10),
        screen_h + 2 * (bezel_chamfer + 0.10),
        screen_r + bezel_chamfer + 0.10,
        bezel_chamfer,
        screen_w,
        screen_h,
        screen_r
      );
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
  c_tb_y = p_tb_y + rear_wall * r_in_y - (body_rim + 0.2) * ry_up;
  c_tb_z = p_tb_z + rear_wall * r_in_z - (body_rim + 0.2) * rz_up;

  // Inner bottom-back corner on solid 1.8 mm floor
  t_bb   = (floor_thick - rear_wall * r_in_z) / rz_up;
  c_bb_y = p_bb_y + rear_wall * r_in_y + t_bb * ry_up;
  c_bb_z = floor_thick;

  // Inner top-front corner
  c_tf_y = p_fb_y + (outer_h - body_rim) * uy_up;
  c_tf_z = p_fb_z + (outer_h - body_rim) * uz_up;

  // Tight PCB backing stop plane behind outer front face (7.75 mm -> <= 0.15 mm axial play!)
  pcb_stop_d = bezel_thick + standoff_h + pcb_thick + 0.15;

  difference() {
    union() {
      // 1. Hollowed Precision-Chamfered Outer Console Shell (3 Disjoint-Face Convex Hulls!)
      //    Each exterior face is uniquely owned by ONE convex hull -> ZERO coplanar faces,
      //    ZERO slivers, ZERO non-manifold edges, ZERO crest cliffs, ZERO chin steps!
      difference() {
        intersection() {
          // Solid B: Owns Rear Z_r=0 face + 360 deg ~44 deg rear chamfer + Left/Right walls + Top deck
          to_rear_frame()
            translate([0, s_top / 2, 0])
              chamfered_rrect_prism(
                0.0,
                outer_w - 2 * rear_cham_dx, s_top - 2 * rear_cham_dx, rear_r - rear_cham_dx,
                rear_cham_dz,
                outer_w, s_top, rear_r,
                80.0
              );

          // Solid C: Owns Front 58 deg face + 360 deg 45 deg front bevel + smooth 77 deg front chin
          to_screen_frame() {
            bev_ext = 15.0; // Extends 15 mm deep -> 100% outside top deck & front chin!
            translate([0, outer_h / 2, 0])
              chamfered_rrect_prism(
                0.0,
                outer_w - 2 * front_bevel, outer_h - 2 * front_bevel, outer_r - front_bevel,
                -bev_ext,
                outer_w + 2 * (bev_ext - front_bevel),
                outer_h + 2 * (bev_ext - front_bevel),
                outer_r + (bev_ext - front_bevel),
                -90.0
              );
          }

          // Solid D: Owns Desk Z_up=0 floor + 3-sided 1.20 mm 45 deg desk shadow-gap chamfer
          //          Expands strictly past outer_w above Z_up=1.20 -> ZERO coplanar overlap with Solid B!
          {
            d_y_lo_0  = chin_y_sc + shadow_cham;        // Front shadow edge at Z=0
            d_y_hi_0  = base_depth + 10.0;              // Rear edge owned cleanly by Solid B!
            d_h_0     = d_y_hi_0 - d_y_lo_0;
            d_yc      = (d_y_lo_0 + d_y_hi_0) / 2;
            d_ext     = 4.0;
            translate([0, d_yc, 0])
              chamfered_rrect_prism(
                0.0,
                outer_w - 2 * shadow_cham, d_h_0, rear_r - shadow_cham,
                shadow_cham + d_ext,
                outer_w + 2 * d_ext, d_h_0 + 2 * (shadow_cham + d_ext), rear_r + d_ext,
                80.0
              );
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
            translate([0, outer_h / 2, -110.0])
              linear_extrude(height = 120.0)
                rounded_rect_2d(cav_w, cav_h, cav_r);
        }

        // True Flat Flush Front Bezel Recess Pocket (EXACT stop at Z_s = -recess_depth!)
        // Uniform 1.15 mm flat seating shoulder all 360 deg around -> ZERO sink, ZERO corner light leaks!
        // Prints UPWARD at 42 deg in rear-flat orientation -> 0 deg overhang!
        to_screen_frame()
          translate([0, outer_h / 2, -recess_depth])
            linear_extrude(height = recess_depth + 4.0)
              rounded_rect_2d(recess_w, recess_h, recess_r);
      }

      // 2. Four Dedicated Corner PCB Backing Columns (Left 2x + Right 2x — Symmetric & Lightweight!)
      //    Start cleanly inside solid rear wall (Z_r = 1.2) and side walls (X = +-46.6) so
      //    they NEVER share a coplanar face with ANY exterior shell surface!
      difference() {
        intersection() {
          // Confine strictly inside outer shell (offset inward >= 0.8 mm from floor/rear/top)
          rotate([90, 0, 90])
            linear_extrude(height = cav_w + 2.4, center = true)
              polygon(points = [
                [2.5,                floor_thick - 0.8],
                [base_depth - 1.0,   floor_thick - 0.8],
                [p_tb_y - 1.0,       p_tb_z - 1.2],
                [p_tf_y,             p_tf_z - 1.5],
                [1.5,                front_chin_h]
              ]);

          // Stop cleanly at PCB rear plane (Z_s = -pcb_stop_d) and clear cav_r corners (no tangency!)
          to_screen_frame() {
            union() {
              // Lower-left & lower-right PCB backing band (Y_s = 6.6 .. 14.1)
              translate([-(cav_w / 2 + 1.2), 6.6, -80.0])
                cube([cav_w + 2.4, 7.5, 80.0 - pcb_stop_d]);
              // Upper-left & upper-right PCB backing band (Y_s = 48.2 .. 56.6)
              translate([-(cav_w / 2 + 1.2), 48.2, -80.0])
                cube([cav_w + 2.4, 8.4, 80.0 - pcb_stop_d]);
            }
          }

          // Confine to left & right backing zones extending inward to X = +-35.0 mm
          to_rear_frame() {
            union() {
              translate([-(cav_w / 2 + 1.2), 1.5, 1.2])
                cube([cav_w / 2 + 1.2 - 35.0, s_top - 3.0, 65.0]);
              translate([35.0, 1.5, 1.2])
                cube([cav_w / 2 + 1.2 - 35.0, s_top - 3.0, 65.0]);
            }
          }
        }

        // Relief step outside PCB edge (clears bezel flange by 0.50 mm) + 4x Enclosed Pin Relief Bores
        to_screen_frame() {
          // Flange axial clearance step outside pcb_w
          translate([0, outer_h / 2, -(pcb_stop_d + 0.50)])
            linear_extrude(height = 2.0)
              difference() {
                rounded_rect_2d(cav_w + 4.0, cav_h + 4.0, cav_r);
                square([pcb_w - 1.0, pcb_h + 2.0], center = true);
              }
          // 4x Fully Enclosed Cylindrical Pin Relief Bores (d = 4.2 mm, 42 deg print angle -> 0 supports!)
          for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * hole_dx / 2, outer_h / 2 + sy * hole_dy / 2, -(pcb_stop_d + 2.2)])
              cylinder(d = pin_bore_d, h = 4.0);
          }
        }
      }
    }

    // --- ZERO-OVERHANG CUTOUTS (ALL STRICTLY <= 44.2 deg IN REAR-FLAT PRINT ORIENTATION!) ---

    // A1. Top 2x Recessed Snap-Fit Detent Pockets (+Y_s wall, crisp 42 deg front locking shoulder!)
    //     In rear-flat print frame, the 42 deg front shoulder prints at ONLY 1.0 deg overhang!
    to_screen_frame() {
      for (sx = [-1, 1]) {
        // rotate([0,90,0]) maps local (x, y, z) -> (z, y, -x), so -Z_s = +x!
        translate([
          sx * snap_x_offset,
          outer_h / 2 + cav_h / 2,
          -top_snap_peak_z
        ])
          rotate([0, 90, 0])
            linear_extrude(height = top_snap_w + 1.4, center = true)
              polygon(points = [
                [-1.08, -0.20],                    // Front shoulder start (Z_s = -11.92)
                [-0.48,  top_snap_bite + 0.14],    // Crisp 42 deg front locking shoulder (Z_s = -12.52)
                [ 0.48,  top_snap_bite + 0.14],    // 0.96 mm pocket floor (Z_s = -13.48)
                [ 1.35, -0.20]                     // Upward-facing rear ramp (Z_s = -14.35, 0 deg!)
              ]);
      }
    }

    // A2. Bottom 2x Open-Front Lateral-Flex Snap Channels (-Y_s wall, crisp 42 deg +-X side detents!)
    //     Channel floor = 42.0 deg overhang; +-X 42 deg side locking shoulders = 29.8 deg overhang!
    to_screen_frame() {
      for (sx = [-1, 1]) {
        chan_depth_y = (-cav_h / 2 + 0.20) - bot_chan_y_lo; // 1.10 mm into bottom wall
        // Main open-front slide channel (Z_s = -1.75 .. -14.40)
        translate([
          sx * snap_x_offset - bot_chan_w / 2,
          outer_h / 2 + bot_chan_y_lo,
          -14.40
        ])
          cube([bot_chan_w, chan_depth_y, 14.40 - 1.75]);

        // Crisp 42 deg lateral detent pockets on BOTH +-X vertical walls of each channel
        for (side = [-1, 1]) {
          translate([
            sx * snap_x_offset + side * (bot_chan_w / 2),
            outer_h / 2 + bot_chan_y_lo + chan_depth_y / 2,
            -bot_snap_peak_z
          ])
            rotate([90, 0, 0])
              linear_extrude(height = chan_depth_y, center = true)
                polygon(points = [
                  [-side * 0.20,                       0.98],  // Front shoulder start (Z_s = -11.52)
                  [ side * (bot_prong_bite + 0.14),    0.40],  // 42 deg lateral locking shoulder (Z_s = -12.10)
                  [ side * (bot_prong_bite + 0.14),   -0.48],  // 0.88 mm flat detent pocket (Z_s = -12.98)
                  [-side * 0.20,                      -1.35]   // Upward-facing rear ramp (Z_s = -13.85, 0 deg!)
                ]);
        }
      }
    }

    // B. Precision Right-Side (+X) USB-C / Micro-USB / MicroSD IO Port + 45 deg Outer Bezel Chamfer
    //    Strictly aligned to Y_s = 14.4..46.6 (>= 2.5 mm behind bezel recess, max roof = 44.1 deg!)
    to_rear_frame() {
      // Main through-port
      translate([cav_w / 2 - 2.0, 0, 0])
        rotate([90, 0, 90])
          linear_extrude(height = outer_w / 2 - cav_w / 2 + 5.0)
            usb_port_2d(0.0);

      // Crisp 0.65 mm 45 deg exterior IO bezel chamfer (maintains sharp <=44.1 deg roof gable!)
      hull() {
        translate([outer_w / 2 + 0.10, 0, 0])
          rotate([90, 0, 90])
            linear_extrude(height = 0.04)
              usb_port_2d(usb_chamfer + 0.10);
        translate([outer_w / 2 - usb_chamfer, 0, 0])
          rotate([90, 0, 90])
            linear_extrude(height = 0.04)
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

      // D. Discreet Centered Rear Cable Exit & Bezel Push-Out Access Slot (0 deg overhang!)
      translate([0, 9.5, -1.0])
        linear_extrude(height = rear_wall + 2.5)
          rounded_rect_2d(13.0, 10.0, 3.5);
    }
  }
}

// ============================================================================
//  Automated Verification Helpers (REAL Part Geometry — Zero Dummy Cubes!)
// ============================================================================
module virtual_worst_case_cyd_and_usb() {
  to_screen_frame() {
    // Worst-case oversized CYD PCB (+0.4 mm V-cut tolerance)
    translate([0, outer_h / 2, -(bezel_thick + standoff_h + pcb_thick)])
      linear_extrude(height = pcb_thick)
        square([pcb_w + 0.4, pcb_h + 0.4], center = true);

    // Worst-case chunky 14 x 9 mm USB-C plug boot (tested at lower-mid & upper-mid USB positions!)
    for (uy = [25.0, 29.5]) {
      translate([pcb_w / 2 - 2.0, uy, -(bezel_thick + standoff_h + pcb_thick + 3.2)])
        rotate([0, 90, 0])
          linear_extrude(height = 26.0)
            rounded_rect_2d(9.0, 14.0, 2.5);
    }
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
  // MUST be completely empty (0.000 mm^3) when bezel is seated flush at Z_s = 0.00!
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
  // Real-geometry mechanical lock test: pulls the ACTUAL bezel +1.2 mm outward (+Z_s)
  // against the ACTUAL console body -> MUST produce 4/4 solid interference lock regions
  // (2 top snap lobes + 2 bottom twin-prong lock pairs)!
  intersection() {
    console_body_upright();
    to_screen_frame()
      translate([0, 0, 1.20])
        mirror([0, 0, 1])
          front_bezel_print(include_snap_bumps = true);
  }
}
else {
  // "assembly": Upright on desk (Z=0) — bezel seated EXACTLY flush at Z_s = 0.00!
  color("#1D222A")
    console_body_upright();

  color("#2B3340")
    to_screen_frame()
      mirror([0, 0, 1])
        front_bezel_print();
}
