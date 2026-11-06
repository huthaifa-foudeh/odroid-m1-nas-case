# ODROID-M1 NAS Case (2.5" drive + 60 mm fan)

A 3D-printable enclosure for the **ODROID-M1** that also holds **one 2.5" SATA drive (7 / 9.5 / 12.5 / 15 mm)** and a **60 x 60 x 10 mm 5 V fan**.

![preview](images/preview.png)

> **Status: v1, not yet test-printed.** All fits were checked in CAD against the official board and heatsink dimensions, but nobody has printed and assembled it yet. Print `ODROID-M1_fit_test_front.stl` first. Feedback and makes are welcome.

## Features
- Board sits on four posts under the stock heatsink skirts (fins down); four ribs in the lid hold it down. No screws in the board.
- 2.5" drive bay under the board, any thickness up to 15 mm. Mount from the sides or from below; slotted holes fit every SFF-8201 drive.
- 60 mm exhaust fan in the lid, powered from GPIO pin 4 (5 V) and pin 6 (GND).
- All ports open: DC, 2x double USB, micro USB, HDMI, LAN (front); audio, micro SD, IR window (back); window for PWR / SYS LEDs.
- Side cable channel for the SATA data and power cables.
- Prints without supports on a 220 x 220 bed.

## Files
| File | Notes |
|---|---|
| `stl/ODROID-M1_case_base.stl` | Print as is, floor on the bed |
| `stl/ODROID-M1_case_lid.stl` | Already flipped, top face on the bed |
| `stl/ODROID-M1_fit_test_front.stl` | Front wall + front posts, to check port alignment (~26 g) |
| `src/odroid_m1_nas_case.scad` | Parametric OpenSCAD source (`part = "base" / "lid" / "fit_front" / "assembly" / "exploded" / "section"`) |

## Printing
PETG recommended (runs 24/7 next to a drive). 0.2 mm layers, 3 walls, 20% infill, no supports.
Estimate: base ~112 g / ~8 h, lid ~38 g / ~2.7 h.

## Hardware
- Drive: 4x M3x4 pan head (sides) **or** 4x M3x5 countersunk (bottom)
- Fan: 60x60x10 mm 5 V, 4x M3x16 + nuts (or the fan's own screws)
- Lid: 4x M3x10 countersunk (into 2.6 mm pilot holes)
- 4x 10 mm stick-on rubber feet
- ODROID-M1 SATA data + power cable (Hardkernel)

## Assembly
1. Screw the drive into the bay, connector to the back.
2. Plug the SATA cable into the drive and route it up the side channel (DC-jack side).
3. Lower the board straight down onto the four posts and plug in the SATA cables.
4. Mount the fan under the lid, sticker side up (blows out). Red -> GPIO pin 4, black -> GPIO pin 6.
5. Close the lid with four screws.

## Credits
Board and heatsink reference dimensions from [SBC Model Framework](https://github.com/hominoids/SBC_Model_Framework) by hominoids.

## License
[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) - free to share and remix with credit, no commercial use.
Designed by Huthaifa Foudeh.
