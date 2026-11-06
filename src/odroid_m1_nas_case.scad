// ODROID-M1 NAS case
// Holds: ODROID-M1 (with its stock heatsink) + one 2.5" SATA drive (7 / 9.5 / 12.5 / 15 mm)
//        + one 60 x 60 x 10 mm 5 V fan (exhaust, in the lid).
// Printer target: Ender 3 V3 SE (220 x 220 bed), PETG, 0.2 mm layers, no supports.
//
// Layout (bottom to top):
//   floor -> 2.5" drive bay (drive screwed from below or from the sides)
//         -> ODROID-M1 resting on four posts under its heatsink skirts (fins face down)
//         -> lid with 60 mm exhaust fan; four lid ribs press the heatsink down.
//
// Coordinates: X/Y are the ODROID-M1 PCB coordinates (PCB is 90 x 122 mm,
// origin = front corner next to the DC jack; front edge (y = 0) carries DC, USB, HDMI, LAN).
// Z = 0 is the top surface of the case floor.
//
// Parts to print:  part = "base"  -> the box (print as is, floor on the bed)
//                  part = "lid"   -> the lid (already flipped: top face on the bed)
// Other views:     "assembly", "open", "exploded", "section" (dummy board, drive and fan)
//
// Hardware:
//   drive, side mount  : 4x M3 x 4 pan head (through the rails; reach them through the wall slots)
//   drive, bottom mount: 4x M3 x 5 countersunk (from under the case)   -> use either set
//   fan                : 4x M3 x 16 + nuts (or the fan's own screws), sticker side up (blows out)
//   lid                : 4x M3 x 10 countersunk into the corner pillars
//   feet               : 4x 10 mm stick-on rubber feet
//   fan power          : red wire -> GPIO pin 4 (5 V), black wire -> GPIO pin 6 (GND)

part = "assembly"; // [base, lid, fit_front, assembly, open, exploded, section]

/* ---------------- main dimensions ---------------- */
floor_t   = 2.0;     // floor thickness
side_t    = 2.4;     // left / right walls
end_t     = 1.6;     // front / back walls (thin so plugs seat fully)
lid_t     = 2.2;     // lid plate
corner_r  = 3;       // outer corner radius

// inner cavity
ix0 = -13;    // left inner face (8 mm cable channel beside the heatsink)
ix1 = 102;    // right inner face
iy0 = -1.3;   // front inner face (DC / HDMI faces sit at y = -1)
iy1 = 123.8;  // back inner face (audio jack barrel ends at y = 123.5)

// outer box
ox0 = ix0 - side_t;  ox1 = ix1 + side_t;
oy0 = iy0 - end_t;   oy1 = iy1 + end_t;

// heights
hdd_rib_h  = 1.5;                 // drive rests on two ribs (air under the drive)
hdd_z0     = hdd_rib_h;           // drive bottom
hdd_hole_z = hdd_z0 + 3.0;        // SFF-8201 side holes: 3.0 mm above drive bottom
skirt_z    = 21.5;                // heatsink skirts rest here (5.5 mm above a 15 mm drive)
hz         = skirt_z + 12;        // heatsink model offset (its skirts are at -12)
pcb_bot    = hz;                  // 33.5
pcb_top    = pcb_bot + 1.7;       // 35.2
hs_wall_top= hz + 7;              // 40.5 top of the heatsink side walls
ceil_z     = pcb_top + 23;        // 58.2 inside height (room for SATA plugs and fan wires)

/* ---------------- 2.5" drive bay ---------------- */
hdd_w   = 69.85;  hdd_l = 100.45;
hdd_cx  = 45;                     // drive centred under the board
hdd_y0  = 1.5;                    // drive front end (connector end points to the back, 21.9 mm plug room)
hdd_gap = 0.4;                    // per side (drive max width 70.10)
rail_t  = 2.4;   rail_h = 10;
rail_in0 = hdd_cx - hdd_w/2 - hdd_gap;   // inner faces of the rails
rail_in1 = hdd_cx + hdd_w/2 + hdd_gap;
hole_dx  = 61.72/2;               // SFF-8201 bottom holes, 61.72 apart
// SFF-8201 holes sit 14.0 and 90.6 mm from one end. Slots cover both possibilities
// (measured from the front end or from the connector end), so any drive fits.
slot_a = [hdd_y0 + (hdd_l - 90.6), hdd_y0 + 14.0];   // [13.85, 18.0]
slot_b = [hdd_y0 + (hdd_l - 14.0), hdd_y0 + 90.6];   // [90.45, 94.6]

/* ---------------- board supports ---------------- */
post_l = [-4.4, -0.3];      // left posts (under the left heatsink skirt)
post_r = [90.3, ix1];       // right posts (under the right skirt, joined to the wall)
post_yf = [2, 7.5];        // short, so the side-screw screwdriver path stays clear
post_yr = [112, 121];

/* ---------------- lid screws ---------------- */
pillar_r = 3.3;
pillars  = [[-10.8, 1.2], [-10.8, 121.3], [99.8, 1.2], [99.8, 121.3]];
pilot_d  = 2.6;      // M3 self-tapping (or drill 4.0 for heat-set inserts)

/* ---------------- fan ---------------- */
fan_c    = [45, 75];  fan_s = 60; fan_t = 10; fan_hole = 50;

$fn = 48;
eps = 0.01;

/* ================= helpers ================= */
module rrect(x0, y0, x1, y1, r, h) {
    translate([0, 0, 0]) linear_extrude(h)
        hull() for (x = [x0 + r, x1 - r], y = [y0 + r, y1 - r]) translate([x, y]) circle(r);
}
module box(x0, y0, z0, x1, y1, z1) { translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]); }

// round hole through a front/back wall (axis along Y) with a 45 deg pointed top (prints without support)
module teardrop_y(x, z, d, y0, y1) {
    r = d / 2;
    translate([x, y1, z]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
        union() { circle(r); polygon([[-r * 0.7071, r * 0.7071], [r * 0.7071, r * 0.7071], [0, r * 1.4142]]); }
}
// slot along Y with round ends, axis along X (side screw slots)
module slot_x(y0, y1, z, d, x0, x1) {
    hull() for (y = [y0, y1]) translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0);
}
// slot along Y, vertical axis
module slot_z(x, y0, y1, d, z0, z1) {
    hull() for (y = [y0, y1]) translate([x, y, z0]) cylinder(d = d, h = z1 - z0);
}

/* ================= BASE ================= */
fw0 = oy0 - 1; fw1 = iy0 + 1;     // cutting range through the front wall
bw0 = iy1 - 1; bw1 = oy1 + 1;     // through the back wall

module front_ports() {
    teardrop_y(6.15, pcb_top + 6.5, 11, fw0, fw1);                     // DC jack 5.5 mm
    box(15.75, fw0, pcb_top - 1.0, 31.5, fw1, pcb_top + 17);           // double USB (left)
    box(10.5, fw0, pcb_top - 1.0, 15.8, fw1, pcb_top + 1.2);           // window for the PWR / SYS LEDs
    box(33.75, fw0, pcb_top - 1.0, 49.5, fw1, pcb_top + 17);           // double USB (right)
    box(18.5, fw0, 28.35, 29.0, fw1, 34.85);                           // micro USB (under the PCB)
    box(53.0, fw0, pcb_top - 0.5, 70.5, fw1, pcb_top + 8.0);           // HDMI
    box(72.0, fw0, pcb_top + 0.5, 87.5, fw1, pcb_top + 13.0);          // RJ45
}
module back_ports() {
    teardrop_y(76.98, pcb_top + 2.0, 8.5, bw0, bw1);                   // 3.5 mm audio
    box(6.5, bw0, pcb_top + 0.7, 19.4, bw1, pcb_top + 4.4);            // micro SD card
    teardrop_y(25.9, pcb_top + 7.5, 5.5, bw0, bw1);                    // IR receiver window
}
module wall_vents() {
    // long walls: intake at drive / heatsink-fin height
    for (y = [24 : 4.5 : 84]) {
        box(ox0 - 1, y, 3, ix0 + 1, y + 2.2, 20);
        box(ix1 - 1, y, 3, ox1 + 1, y + 2.2, 20);
    }
    // screwdriver access to the drive side screws (also air intake)
    for (s = [slot_a, slot_b]) {
        box(ox0 - 1, s[0] - 3.3, 1.0, ix0 + 1, s[1] + 3.3, 8.5);
        box(ix1 - 1, s[0] - 3.3, 1.0, ox1 + 1, s[1] + 3.3, 8.5);
    }
    // front / back walls, below the ports
    for (x = [10 : 5 : 80]) {
        box(x, fw0, 4, x + 2.2, fw1, 20);
        box(x, bw0, 4, x + 2.2, bw1, 20);
    }
}
module floor_vents() {
    for (x = [20 : 5 : 67.5]) {                       // under the drive, between the ribs
        box(x, 18, -floor_t - 1, x + 2.5, 52, 1);
        box(x, 58, -floor_t - 1, x + 2.5, 92, 1);
    }
    for (y = [14 : 5 : 104]) box(-11.5, y, -floor_t - 1, -6.0, y + 2, 1);   // cable channel
    for (x = [12 : 5 : 85]) box(x, 108, -floor_t - 1, x + 2.2, 120, 1);     // behind the drive
}
module hdd_bay() {
    // two support ribs under the bottom-hole lines
    for (x = [hdd_cx - hole_dx, hdd_cx + hole_dx]) box(x - 3.5, hdd_y0, 0, x + 3.5, hdd_y0 + hdd_l - 0.5, hdd_rib_h);
    // side rails
    box(rail_in0 - rail_t, hdd_y0 - 1.5, 0, rail_in0, hdd_y0 + hdd_l - 0.5, rail_h);
    box(rail_in1, hdd_y0 - 1.5, 0, rail_in1 + rail_t, hdd_y0 + hdd_l - 0.5, rail_h);
    // front stop
    box(rail_in0, hdd_y0 - 1.5, 0, rail_in1, hdd_y0, 5.5);
}
module hdd_holes() {
    // air windows in the rails
    for (w = [[24, 42], [45, 63], [66, 84]]) {
        box(rail_in0 - rail_t - 1, w[0], 1.5, rail_in0 + 1, w[1], 8);
        box(rail_in1 - 1, w[0], 1.5, rail_in1 + rail_t + 1, w[1], 8);
    }
    for (s = [slot_a, slot_b]) {
        // side slots through both rails (M3 x 4 screws)
        slot_x(s[0], s[1], hdd_hole_z, 3.4, rail_in0 - rail_t - 1, rail_in0 + 1);
        slot_x(s[0], s[1], hdd_hole_z, 3.4, rail_in1 - 1, rail_in1 + rail_t + 1);
        // bottom slots, countersunk from below (M3 x 5 countersunk)
        for (x = [hdd_cx - hole_dx, hdd_cx + hole_dx]) {
            slot_z(x, s[0], s[1], 3.4, -floor_t - 1, hdd_rib_h + 1);
            hull() for (y = [s[0], s[1]]) translate([x, y, -floor_t - eps]) cylinder(d1 = 6.8, d2 = 3.4, h = 1.7);
        }
    }
}
module board_posts() {
    for (yy = [post_yf, post_yr]) {
        box(post_l[0], yy[0], 0, post_l[1], yy[1], skirt_z);
        box(post_l[0], yy[0], 0, post_l[0] + 1.0, yy[1], skirt_z + 2);     // locating lip
        box(post_r[0], yy[0], 0, post_r[1], yy[1], skirt_z);
        box(93.4, yy[0], 0, 94.4, yy[1], skirt_z + 2);                      // locating lip
    }
    // tie the free-standing left posts to the corner pillars
    box(-8, 2, 0, post_l[0] + eps, 4, skirt_z);
    box(-8, 119, 0, post_l[0] + eps, 121, skirt_z);
}
module base() {
    difference() {
        union() {
            difference() {
                translate([0, 0, -floor_t]) rrect(ox0, oy0, ox1, oy1, corner_r, floor_t + ceil_z);
                box(ix0, iy0, 0, ix1, iy1, ceil_z + 1);
            }
            for (p = pillars) translate([p[0], p[1], 0]) cylinder(r = pillar_r, h = ceil_z);
            board_posts();
            hdd_bay();
        }
        front_ports();
        back_ports();
        wall_vents();
        floor_vents();
        hdd_holes();
        for (p = pillars) translate([p[0], p[1], ceil_z - 15]) cylinder(d = pilot_d, h = 16);
        // shallow recesses for four stick-on rubber feet (10 mm)
        for (x = [ox0 + 9, ox1 - 9], y = [oy0 + 9, oy1 - 9]) translate([x, y, -floor_t - eps]) cylinder(d = 10.6, h = 0.6);
    }
}

/* ================= LID ================= */
module hex_grille(d, cell = 6.0, web = 1.4) {
    // hexagonal holes inside a circle of diameter d
    pitch_x = cell + web;
    pitch_y = (cell + web) * 0.866;
    intersection() {
        circle(d = d);
        for (j = [-8 : 8], i = [-8 : 8]) {
            translate([i * pitch_x + (abs(j) % 2) * pitch_x / 2, j * pitch_y])
                rotate(30) circle(d = cell / 0.866, $fn = 6);
        }
    }
}
module lid() {
    lip_t = 1.2; lip_gap = 0.3; lip_h = 3;
    difference() {
        union() {
            translate([0, 0, ceil_z]) rrect(ox0, oy0, ox1, oy1, corner_r, lid_t);
            // locating lip inside the walls
            difference() {
                box(ix0 + lip_gap, iy0 + lip_gap, ceil_z - lip_h, ix1 - lip_gap, iy1 - lip_gap, ceil_z + eps);
                box(ix0 + lip_gap + lip_t, iy0 + lip_gap + lip_t, ceil_z - lip_h - 1, ix1 - lip_gap - lip_t, iy1 - lip_gap - lip_t, ceil_z + 1);
                for (p = pillars) translate([p[0], p[1], ceil_z - lip_h - 1]) cylinder(r = pillar_r + 0.6, h = lip_h + 2);
            }
            // hold-down ribs: press on the heatsink side walls (0.3 mm gap)
            for (yy = [[4, 16], [110, 121]]) box(-2.5, yy[0], hs_wall_top + 0.3, -0.9, yy[1], ceil_z + eps);
            for (yy = [[4, 16], [115, 121]]) box(90.9, yy[0], hs_wall_top + 0.3, 92.5, yy[1], ceil_z + eps);
        }
        // fan grille and screws
        translate([fan_c[0], fan_c[1], ceil_z - 1]) linear_extrude(lid_t + 2) hex_grille(57);
        for (dx = [-1, 1], dy = [-1, 1])
            translate([fan_c[0] + dx * fan_hole / 2, fan_c[1] + dy * fan_hole / 2, ceil_z - 1]) cylinder(d = 3.4, h = lid_t + 2);
        // lid screws, countersunk M3
        for (p = pillars) {
            translate([p[0], p[1], ceil_z - 1]) cylinder(d = 3.4, h = lid_t + 2);
            translate([p[0], p[1], ceil_z + lid_t - 1.7 + eps]) cylinder(d1 = 3.4, d2 = 6.8, h = 1.7);
        }
    }
}

/* ================= dummy parts (preview only) ================= */
module dummy_m1() {
    color("dimgray") difference() {          // simplified stock heatsink
        union() {
            box(-3, -0.5, hz - 6, 93, 122.5, hz - 3);             // base plate
            box(-2.8, -0.5, hz - 12, -0.9, 122.5, hz - 6);        // skirts
            box(90.9, -0.5, hz - 12, 92.8, 122.5, hz - 6);
            for (x = [12.12 : 4.55 : 78]) box(x, -0.5, hz - 11, x + 2.0, 122.5, hz - 6);   // fins
            box(-3, -0.5, hz - 3, -0.3, 122.5, hz + 7);           // side walls
            box(90.3, -0.5, hz - 3, 93, 122.5, hz + 7);
            box(-5, -0.5, hz - 1.45, -3, 122.5, hz);              // rails
            box(-5, -0.5, hz + 1.75, -3, 122.5, hz + 3.15);
            box(93, -0.5, hz - 1.45, 95, 122.5, hz);
            box(93, -0.5, hz + 1.75, 95, 122.5, hz + 3.15);
        }
    }
    color("seagreen") box(0, 0, pcb_bot, 90, 122, pcb_top);
    color("silver") {
        box(2.35, -1, pcb_top, 9.95, 10.5, pcb_top + 9.75);      // DC jack
        box(17, 0, pcb_top, 30.25, 17.5, pcb_top + 15.5);         // USB
        box(35, 0, pcb_top, 48.25, 17.5, pcb_top + 15.5);         // USB
        box(54.5, -1, pcb_top + 0.75, 69, 10.5, pcb_top + 6.25);  // HDMI
        box(71.75, 0, pcb_top, 87.65, 21.3, pcb_top + 13.5);      // RJ45
        box(20, 0, pcb_bot - 3, 27.5, 4.5, pcb_bot);              // micro USB (bottom side)
        box(73.73, 111.5, pcb_top, 80.23, 121.5, pcb_top + 4);    // audio jack
        translate([76.98, 121.4, pcb_top + 2]) rotate([-90, 0, 0]) cylinder(d = 5, h = 2.1);
        box(7.2, 108.82, pcb_top, 18.7, 114.32, pcb_top + 3.5);   // micro SD
    }
    color("black") {
        box(84.375, 62.25, pcb_top, 89.455, 113.05, pcb_top + 8.5);  // GPIO header
        box(0.25, 72, pcb_top, 4.25, 88, pcb_top + 8);               // SATA data
        box(0, 88.2, pcb_top, 6.6, 100.9, pcb_top + 8);              // SATA power
        box(22.4, 118.58, pcb_top + 4, 29.4, 121.58, pcb_top + 12);  // IR
    }
}
module dummy_hdd(h = 15) {
    color("lightsteelblue") box(hdd_cx - hdd_w/2, hdd_y0, hdd_z0, hdd_cx + hdd_w/2, hdd_y0 + hdd_l, hdd_z0 + h);
}
module dummy_fan() {
    color("#333") difference() {
        box(fan_c[0] - fan_s/2, fan_c[1] - fan_s/2, ceil_z - fan_t, fan_c[0] + fan_s/2, fan_c[1] + fan_s/2, ceil_z);
        translate([fan_c[0], fan_c[1], ceil_z - fan_t - 1]) cylinder(d = 57, h = fan_t + 2);
    }
}

/* ================= output ================= */
if (part == "base") base();
if (part == "lid") translate([0, 0, ceil_z + lid_t]) rotate([180, 0, 0]) lid();
if (part == "assembly") { color("whitesmoke") base(); color("whitesmoke", 0.35) lid(); dummy_m1(); dummy_hdd(); dummy_fan(); }
// quick fit test: front 15 mm of the base (front wall + front board posts).
// Rest the front of the heatsink on the two posts, hold the board level and check every port.
if (part == "fit_front") intersection() { base(); box(ox0 - 1, oy0 - 1, -floor_t - 1, ox1 + 1, 12, ceil_z + 1); }
if (part == "open") { color("whitesmoke") base(); dummy_m1(); dummy_hdd(); }
if (part == "section") intersection() {
    union() { color("whitesmoke") base(); color("gainsboro") lid(); dummy_m1(); dummy_hdd(); dummy_fan(); }
    box(ox0 - 5, 75, -10, ox1 + 5, oy1 + 5, 80);
}
if (part == "exploded") {
    color("whitesmoke") base();
    translate([0, 0, 45]) dummy_m1();
    translate([0, 0, 10]) dummy_hdd();
    translate([0, 0, 90]) { color("whitesmoke") lid(); dummy_fan(); }
}
