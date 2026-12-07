# size-tester

A 3D-printable hole size test coupon in OpenSCAD. It prints a row of holes
around a nominal bore size, each with a raised label, so you can test which
hole fits a pin, shaft or bearing on your printer.

![Default test coupon: an 8 mm bore with seven oversized holes](images/render.png)

The hole diameters snap to whole multiples of your printer's XY microstep, so
every hole size is one the printer can actually make. Each hole is one step
(two microsteps across the diameter) bigger than the last.

## Files

| File | Description |
|---|---|
| `sizeTester.scad` | The test coupon. Self-contained, no libraries needed. |

## Requirements

- [OpenSCAD](https://openscad.org/), or the Thingiverse Customizer

## Usage

Open `sizeTester.scad`, set the parameters in the Customizer, render and
export. Settings are grouped into tabs:

| Tab | Settings |
|---|---|
| Hole sizes | `bore` (nominal diameter), `under` and `over` (number of smaller and larger holes) |
| Printer | `stepsPerRev`, `microSteps` and `rotDist`, to match your firmware (for Klipper, see `printer.cfg`) |
| Block | Wall between holes, text spacing, block height, label height, circle resolution |

The labels show each hole's snapped diameter, and a footer shows the circle
resolution and step size. The OpenSCAD console lists every hole size.

## License

[GNU General Public License v3.0](LICENSE)
