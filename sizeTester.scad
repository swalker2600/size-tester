// Hole size test coupon
// Prints a row of holes whose diameters snap to your printer's XY microstep
// size, each with a raised label, so you can find the hole size that fits.

/* [Hole sizes] */
// Nominal bore diameter to test (mm)
bore = 8;
// Number of undersized holes
under = 0; // [0:1:20]
// Number of oversized holes
over = 7; // [0:1:20]

/* [Printer] */
// Full steps per motor revolution (200 for 1.8 deg steppers, 400 for 0.9 deg)
stepsPerRev = 200; // [200:1.8 deg (200 steps), 400:0.9 deg (400 steps)]
// Microsteps (from printer.cfg)
microSteps = 16; // [1,2,4,8,16,32,64,128,256]
// Rotation distance in mm (from printer.cfg)
rotDist = 39.73;

/* [Block] */
// Material between holes (mm)
wall = 2;
// Spacing around the text (mm)
gap = 1.5;
// Block height (mm)
height = 10;
// Raised label height (mm)
depth = 1;
// Circle resolution (facets per hole)
resolution = 96; // [24:8:256]

/* [Hidden] */
$fn    = resolution;
xyStep = rotDist / (microSteps*stepsPerRev);
dStep  = 2 * xyStep;
charW  = 0.75;       // approx glyph width / size (Liberation Sans digits)

function snap(d) = round(d / dStep) * dStep;
function r3(x)   = round(x * 1000) / 1000;

boreTest(bore, dStep, under, over, wall, gap, height, depth);

/*
 baseDia  = nominal hole size     inc  = increment per hole (min 1 step)
 low/high = holes below/above     wall = material between holes
 gap = spacing around text        h = block height, depth = text height
*/
module boreTest(baseDia, inc, low=0, high=0,
                wall=2, gap=1.5, h=10, depth=1) {
    d0    = snap(baseDia);
    di    = max(dStep, snap(inc));
    dMax  = d0 + high*di;
    span  = dMax + wall;                 // hole pitch
    count = low + high + 1;
    rows  = count > 1 ? 2 : 1;
    x0    = -low * span;

    labels   = [for (i=[-low:high]) str(r3(d0 + i*di))];
    maxChars = max([for (s=labels) len(s)]);

    labelW = rows*span - gap;            // room for one label
    ts     = labelW / (maxChars*charW);  // label text size
    padX   = max(0, (labelW - span)/2) + gap;   // end labels overhang
    blockL = count*span + 2*padX;

    footer = str("$fn=", $fn, "  step=", r3(dStep));
    fs     = min(ts, (blockL - 2*gap) / (len(footer)*charW));

    row1  = dMax/2 + gap + ts/2;         // even holes
    row2  = row1 + ts + gap;             // odd holes
    yTop  = (rows==2 ? row2 : row1) + ts/2 + gap;
    yFoot = -dMax/2 - gap - fs/2;
    yBot  = yFoot - fs/2 - gap;

    echo(baseDia=d0, inc=di, stepsPerInc=di/dStep, textSize=ts,
         block=[blockL, yTop-yBot]);

    difference() {
        translate([x0 - span/2 - padX, yBot, -h/2])
            cube([blockL, yTop - yBot, h]);

        for (i = [-low:high]) {
            echo(str("hole ", i, " is size ", d0 + i*di));
            translate([i*span, 0, 0])
                cylinder(h=h+1, d=d0 + i*di, center=true);
        }
    }

    // raised labels
    for (i = [-low:high])
        translate([i*span, (abs(i)%2==0) ? row1 : row2, h/2])
            emboss(labels[i+low], ts, depth);

    translate([x0 - span/2 + count*span/2, yFoot, h/2])
        emboss(footer, fs, depth);
}

module emboss(s, size, height)
    translate([0, 0, -0.01])          // tiny overlap so it fuses to the top
        linear_extrude(height + 0.01)
            text(s, size=size, font="Liberation Sans", halign="center", valign="center");
