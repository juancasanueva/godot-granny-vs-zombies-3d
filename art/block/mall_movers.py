"""Loose toys, baggage and sale signs for the mall. Run in factory-default Blender."""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, mesh, material, spindle, wheel, loft, rounded = (
    kit[k] for k in ("box", "mesh", "material", "spindle", "wheel", "loft", "rounded")
)
ink, steel, milk = "201d3d", "acb8cd", "fff0ce"
red, orange, lemon, aqua = "ee3057", "fc7221", "ffca29", "28d3cf"


def ride_on():
    # The game attaches its steering forks to both trolley bodies at y=.244.
    box(0, .35, 0, 1.06, .20, 1.54, ink, .08)
    box(0, .52, 0, 1.03, .31, 1.48, red, .14)
    box(0, .68, .47, 1.01, .31, .56, lemon, .13)
    box(0, .71, -.59, 1.01, .41, .30, lemon, .12)
    box(0, .80, -.42, .69, .50, .14, ink, .06)
    box(0, .67, -.17, .68, .12, .47, ink, .05)
    box(0, .78, .23, .046, .31, .05, steel)
    wheel(0, .95, .22, .143, .051, ink)
    wheel(0, .95, .19, .053, .025, red)
    for side in (-1, 1):
        x = side*.425
        box(x, .68, -.09, .16, .29, .91, lemon, .077)
        box(x, 1.04, -.49, .086, .68, .115, red, .035)
        box(x, 1.09, .41, .079, .55, .096, red, .035)
        box(x, .84, -.08, .12, .055, .27, milk, .023)
        wheel(side*.295, .652, .74, .117, .064, milk)
        wheel(side*.295, .647, .771, .063, .04, ink)
        wheel(side*.269, .669, .795, .018, .013, milk)
        wheel(side*.32, .708, -.746, .067, .055, red)
        box(side*.189, .527, .738, .051, .114, .038, ink, roll=-side*.59)
    box(0, .489, .741, .35, .052, .044, ink)
    box(0, 1.375, -.05, 1.03, .17, 1.24, red, .081)
    for x in (-.127, .127):
        box(x, 1.463, -.05, .135, .015, 1.17, milk)
    mesh("RideOn", enamel=True)


def valet_cart():
    box(0, .32, 0, .99, .15, 1.48, ink, .063)
    box(0, .409, 0, .94, .08, 1.4, aqua, .037)
    for side in (-1, 1):
        x = side*.394
        loft([rounded(x, y, z, .068, .068, .03) for y, z in
              [(.36, -.55), (1.13, -.64), (1.26, -.8)]], steel)
        box(x, .64, .62, .062, .49, .07, steel)
        box(x, .57, .025, .049, .053, 1.25, steel)
    wheel(0, 1.26, -.80, .052, .90, aqua, "x")
    box(0, .88, .62, .86, .068, .075, aqua)
    # Mismatched ribbed cases with leather handles and paper bag tags.
    for z, h, color in ((-.26, .86, "8971df"), (.24, .62, "2184a4")):
        top = .45+h
        box(0, .45+h/2, z, .71, h, .433, color, .092)
        box(0, top+.083, z, .29, .052, .062, ink, .019)
        for side in (-1, 1):
            box(side*.121, top+.035, z, .044, .11, .047, ink)
            box(side*.248, .45+h/2, z, .059, h+.008, .444, lemon, .021)
            for i in (-1, 0, 1):
                box(i*.117, .45+h/2, z+side*.217, .045, h*.71, .022, color, .01)
        box(.218, top-.144, z+.234, .116, .195, .023, milk, roll=.23)
    mesh("ValetCart")


def basketball():
    profile = [(.32*sin(tau*i/32), .32*cos(tau*i/32)) for i in range(-8, 9)]
    spindle(0, 0, 0, profile, orange, 24)
    # Narrow black channels follow the curvature, including the two bowed seams.
    for seam in range(4):
        rings = []
        for i in range(33):
            t = tau*i/32
            bend = [0, tau/4, .58+.25*cos(2*t), -.58-.25*cos(2*t)][seam]
            rings.append([(r*cos(t)*cos(b), r*sin(t), r*cos(t)*sin(b))
                          for r, b in ((.312, bend-.04), (.324, bend-.04),
                                       (.324, bend+.04), (.312, bend+.04))])
        loft(rings, ink)
    spindle(0, 0, 0, [(-.013, .323), (.013, .323)], ink, 24)
    mesh("Basketball")


def sale_board():
    # The shared toppling pivot is .345 m from the outside edge of each foot.
    wheel(0, 1.26, 0, .059, .72, lemon, "x")
    for side in (-1, 1):
        for x in (-.31, .31):
            loft([rounded(x, y, side*z, .069, .071, .012)
                  for y, z in ((0, .31), (1.26, .041))], ink)
        loft([rounded(0, y, side*z, .648, .075, .016)
              for y, z in ((.22, .277), (1.22, .063))], red)
        # Percent symbol on each face.
        for sign in (-1, 1):
            y = .73+sign*.195
            z = side*(.376-y*.214)
            wheel(-sign*.125, y, z, .097, .071, milk)
            wheel(-sign*.125, y, z+side*.033, .042, .027, red)
        loft([rounded(x, y, side*z, .082, .05, 0)
              for x, y, z in ((-.185, .432, .274), (.185, 1.03, .146))], milk)
        box(0, .312, side*.313, .47, .049, .046, lemon)
    mesh("SaleBoard")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    ride_on()
    valet_cart()
    basketball()
    sale_board()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/mall_movers.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
