"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_pharmacy.py"""
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, loft, material, mesh, spindle, wheel = (
    kit[key] for key in ("box", "loft", "material", "mesh", "spindle", "wheel")
)

INK, PINE, JADE, MINT = "122c39", "125054", "299989", "9cdebb"
IVORY, BRASS, OAK, WALNUT = "fff0cb", "ecad55", "ad6040", "613636"
REMEDIES = ("ed913e", "45cec4", "e45b61", "96bd68", "77a8f3")


def vial(x, y, z, color, scale=1):
    r = .105 * scale
    spindle(x, y, z, [(0, r), (1.95*r, r), (2.3*r, .62*r), (2.65*r, .62*r)], color, 8)
    spindle(x, y, z, [(.42*r, r+.004), (1.55*r, r+.004)], IVORY, 8)
    spindle(x, y, z, [(2.55*r, .78*r), (3.15*r, .78*r)], BRASS, 8)


def stock(x, y, z, count, row):
    for i in range(count):
        cx = x + (i-(count-1)/2)*.27
        color = REMEDIES[(row+i//2) % len(REMEDIES)]
        if (row+i//2) % 3:
            vial(cx, y, z, color, 1 if i % 2 else .85)
        else:
            box(cx, y+.17, z, .225, .34, .18, IVORY)
            box(cx, y+.21, z, .228, .13, .184, color)


def shopfront():
    # Leave the playable window and both doors clear. The live panels stay in Godot.
    for x, w in [(-4.5, 1), (-1.5, 1), (3, 4)]:
        box(x, 1.42, 4.15, w, 2.84, .075, MINT)
        box(x, .32, 4.2, w, .64, .1, PINE)
        box(x, .63, 4.23, w, .075, .14, BRASS)
    for x in (-4.78, -1.5, 1.24, 4.78):
        box(x, 1.4, 4.25, .36, 2.8, .2, IVORY, .03)
        for dx in (-.08, .08):
            box(x+dx, 1.48, 4.36, .038, 1.95, .03, BRASS)
        for y in (.25, 2.58):
            box(x, y, 4.27, .48, .43, .32, JADE, .035)
            box(x, y, 4.27, .5, .08, .34, BRASS)
    for x in (-1.5, 1.24):
        box(x, 2, 4.4, .26, .53, .25, INK, .04)
        box(x, 2, 4.44, .23, .36, .24, "RxLamp", .03)

    box(3, 1.6, 4.24, 3.17, 1.98, .1, INK)
    for x in (2.26, 3.74):
        box(x, 1.6, 4.3, 1.4, 1.78, .04, "31667a")
        for dx in (-.24, .24):
            box(x+dx, 2.13, 4.33, .38, .32, .03, "70a9af" if dx > 0 else "508ca4")
    for row, y in enumerate((.76, 1.37)):
        box(3, y, 4.4, 3.19, .085, .33, IVORY)
        stock(3, y+.045, 4.445, 10, row)
    box(3, 1.92, 4.38, 3.11, .075, .16, PINE)
    box(3, 1.6, 4.54, .08, 1.95, .07, BRASS)
    for x, width in [(-3, 2.4), (3, 3.45)]:
        for i in range(9):
            cx = x + (i-4)*width/9
            color = IVORY if i % 2 else JADE
            loft([[(u, cx+t, v) for u, v in [(2.84, 4.16), (2.76, 4.16),
                   (2.47, 4.82), (2.55, 4.82)]] for t in (-width/18, width/18)], color, "x")
            box(cx, 2.43, 4.79, width/9, .21, .08, color, .035)


def marquee():
    box(0, 3.24, 4.26, 10.64, .74, .44, PINE)
    for y in (2.89, 3.62):
        box(0, y, 4.3, 10.72, .09, .53, BRASS)
    for side in (-1, 1):
        for i in range(3):
            box(side*4.12, 3.1+i*.15, 4.51, 1.88-i*.38, .056, .085, MINT)
    box(0, 3.41, 4.45, 6.34, 1.21, .3, BRASS, .11)
    box(0, 3.41, 4.59, 6.12, 1.035, .12, INK, .055)
    for side in (-1, 1):
        for y in (3.14, 3.68):
            wheel(side*2.85, y, 4.66, .05, .035, BRASS)
    for i in range(3):
        box(0, 3.84+i*.2, 4.02, 4.54-i*1.04, .44, .55, JADE if i == 1 else PINE)
    for z, r, color in [(4.25, 1.08, BRASS), (4.38, 1, INK)]:
        wheel(0, 4.88, z, r, .23, color)
    for z, size, color in [(4.51, 1.59, JADE), (4.6, 1.36, "RxNeon")]:
        box(0, 4.88, z, size, size*.36, .1, color, .045)
        box(0, 4.88, z, size*.36, size, .11, color, .045)


def roof():
    box(0, 2.92, 0, 10.56, .26, 8.53, INK)
    box(0, 3.05, 0, 10.3, .06, 8.23, "465467")
    for s in (-1, 1):
        box(s*5.15, 1.4, 0, .08, 2.8, 8.29, MINT)
        box(s*5.2, .3, 0, .13, .6, 8.3, PINE)
        box(s*5.16, 3.18, 0, .22, .43, 8.33, JADE)
        box(s*5.16, 3.41, 0, .32, .1, 8.36, IVORY)
        for z in (-2.67, 0, 2.67):
            box(s*5.22, 1.65, z, .11, 1.6, 2.07, PINE)
            for dx in (-.47, .47):
                box(s*5.29, 1.65, z+dx, .05, 1.4, .86, "517b90")
            box(s*5.3, .85, z, .31, .12, 2.23, IVORY)
            box(s*5.3, 2.05, z, .08, .07, 2, PINE)
        box(s*3, 1.4, -4.15, 4, 2.8, .08, JADE)
        spindle(s*4.97, 0, -4.29, [(0, .095), (3.26, .095)], BRASS, 8)
    box(0, 3.18, -4.1, 10.32, .43, .22, JADE)
    box(0, 3.41, -4.1, 10.32, .1, .32, IVORY)
    # Raised glass roof lantern.
    for y, w, d, color in [(3.17, 3.31, 2.55, INK), (3.32, 3.12, 2.39, "618d99")]:
        box(-2.31, y, -.85, w, .19, d, color)
    for i in range(5):
        box(-3.85+i*.77, 3.42, -.85, .075, .09, 2.47, PINE)
    for z in (-2.04, -.85, .34):
        box(-2.31, 3.42, z, 3.16, .08, .08, PINE)
    mesh("Apothecary")

    box(2.58, 3.18, -1.86, 2.85, .23, 1.78, INK)
    box(2.58, 3.63, -1.86, 2.66, .7, 1.6, "a4b7b3", .05)
    box(.5, 3.19, -1.86, 2, .19, .37, "84919a")
    for x in (1.96, 3.2):
        wheel(x, 3.99, -1.86, .54, .11, INK, "y")
        for i in range(-2, 3):
            box(x+i*.17, 4.05, -1.86, .045, .04, .92-i*i*.064, "96a6a6")
        wheel(x, 4.07, -1.86, .14, .06, JADE, "y")
        for i in range(3):
            box(x, 3.47+i*.14, -1.055, 1.07, .08, .025, INK)
    mesh("RoofUnit")


def interior():
    box(0, .013, 0, 9.72, .008, 7.8, PINE)
    for i in range(15):
        for j in range(12):
            color = MINT if (i+j) % 2 else IVORY
            if i in (0, 14) or j in (0, 11):
                color = JADE
            box((i-7)*.646, .018, (j-5.5)*.65, .633, .006, .637, color)
    mesh("PharmacyTile")

    box(0, .47, 0, 1.24, .9, .74, WALNUT)
    for x in (-.4, 0, .4):
        for y in (.24, .5, .76):
            box(x, y, .38, .37, .231, .07, OAK, .016)
            box(x, y, .427, .19, .084, .035, BRASS)
            wheel(x, y, .45, .043, .048, WALNUT)
    box(0, .94, 0, 1.31, .1, .81, IVORY, .03)
    box(0, 1.46, -.327, 1.24, .99, .09, PINE)
    for x in (-.58, .58):
        box(x, 1.47, -.065, .085, .96, .54, OAK)
    box(0, 1.47, -.065, 1.12, .06, .53, BRASS)
    box(0, 1.97, -.065, 1.29, .11, .63, WALNUT, .025)
    box(0, 1.94, -.075, 1.1, .07, .36, "RxLamp")
    mesh("MedicineCabinet")
    stock(0, .995, .01, 4, 1)
    stock(0, 1.51, .01, 4, 3)
    mesh("RemedyStock")

    box(0, 1.08, -.4, 1.78, 2.12, .13, PINE)
    for x in (-.84, .84):
        box(x, 1.08, 0, .09, 2.12, .88, JADE)
    for i in range(5):
        y = .2+i*.48
        box(0, y, 0, 1.8, .085, .96, IVORY)
        if i < 4:
            stock(0, y+.045, .26, 6, i)
    mesh("DispensaryShelf")


def apothecary_plaque():
    box(0, 0, 0, 2.45, 1.59, .08, WALNUT, .035)
    box(0, 0, .046, 2.36, 1.5, .04, BRASS)
    box(0, 0, .071, 2.25, 1.39, .03, PINE)
    # Mortar and pestle framed by two sprigs of mint.
    box(.22, .26, .103, .14, .81, .03, BRASS, .012, -.67)
    bowl = [(-.47, .12), (.47, .12), (.38, -.15), (.16, -.33),
            (.16, -.4), (.28, -.49), (-.28, -.49), (-.16, -.4),
            (-.16, -.33), (-.38, -.15)]
    loft([[(x, z, y) for x, y in bowl] for z in (.12, .14)], IVORY, "z")
    box(0, .12, .151, 1.01, .09, .025, BRASS, .01)
    for s in (-1, 1):
        box(s*.73, 0, .1, .035, .89, .02, JADE, 0, -s*.38)
        for i in range(5):
            leaf = [(0, 0), (.04, .13), (.19, .18), (.15, .035)]
            dx = .63+i*.05
            loft([[(s*(dx+u*(-1)**i), z, -.29+i*.15+v) for u, v in leaf]
                  for z in (.114, .128)], MINT if i % 2 else JADE, "z")
    mesh("ApothecaryPlaque")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("RxNeon", "33ff89", 2.6)
    material("RxLamp", "ffca69", 1.9)
    shopfront()
    marquee()
    roof()
    interior()
    apothecary_plaque()
    bpy.ops.export_scene.gltf(filepath=str(ROOT / "models/block/ravenwood_pharmacy.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
