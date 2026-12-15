"""Midnight Mall shops and CRT cabinets. Run in factory-default Blender."""
from pathlib import Path
from runpy import run_path
import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, mesh, material, spindle, wheel = (
    kit[k] for k in ("box", "mesh", "material", "spindle", "wheel")
)
ink, plum, steel, ivory = "16142f", "453463", "756c92", "fff0cf"
candy = ("f15581", "21cdbc", "ffbc40", "925ee8", "ede6c6")


def record(x, y, z, k, color):
    wheel(x, y, z, .45*k, .07, ink)
    wheel(x, y, z+.04, .18*k, .05, color)
    wheel(x, y, z+.07, .047*k, .04, ivory)
    for i in (-1, 1):
        for j in (0, 1):
            box(x+i*(.26+j*.06)*k, y, z+.05, .02*k, .20*k, .02, steel, roll=-.28)


def camera(x, y, z, k, color):
    box(x, y, z, .87*k, .58*k, .22*k, color, .035)
    box(x-.17*k, y+.32*k, z, .31*k, .12*k, .18*k, ivory)
    box(x+.26*k, y+.19*k, z+.12*k, .18*k, .09*k, .06, ivory)
    for i, tint in enumerate((ink, steel, ink)):
        wheel(x-.064*k, y, z+(.13+i*.04)*k, (.24-i*.052)*k, .07*k, tint)
    wheel(x-.11*k, y+.05*k, z+.27*k, .034*k, .03, ivory)


def skate(x, y, z, k, color):
    box(x-.12*k, y+.11*k, z, .49*k, .49*k, .28*k, color, .055)
    box(x, y-.05*k, z, .83*k, .26*k, .29*k, color, .085)
    box(x, y-.20*k, z, .83*k, .09*k, .30*k, ivory)
    box(x-.12*k, y+.325*k, z, .50*k, .095*k, .30*k, ivory)
    for i in (-1, 1):
        wheel(x+i*.26*k, y-.31*k, z+.09*k, .116*k, .14*k, ink)
        wheel(x+i*.26*k, y-.31*k, z+.18*k, .056*k, .05*k, "Gold")
        box(x+i*.055*k, y+.08*k, z+.15*k, .05*k, .24*k, .022, ivory, roll=.41)


def cactus(x, y, z, k, color):
    spindle(x, y, z, [(-.41*k, .19*k), (-.13*k, .26*k), (-.09*k, .26*k)], color, 8)
    box(x, y+.11*k, z, .19*k, .53*k, .19*k, "4cbb72", .06)
    for side in (-1, 1):
        h = y+side*.07*k
        box(x+side*.17*k, h, z, .30*k, .13*k, .14*k, "4cbb72", .04)
        box(x+side*.25*k, h+.085*k, z, .14*k, .26*k, .14*k, "4cbb72", .04)
    box(x, y+.38*k, z, .14*k, .14*k, .14*k, "ff5694", roll=.78)


def watch(x, y, z, k, color):
    box(x, y, z, .32*k, .87*k, .12*k, color, .034)
    wheel(x, y, z+.07*k, .31*k, .12*k, steel)
    wheel(x, y, z+.13*k, .26*k, .06*k, ivory)
    box(x, y+.098*k, z+.17*k, .04*k, .22*k, .03*k, ink)
    box(x+.065*k, y-.032*k, z+.17*k, .16*k, .04*k, .03*k, ink, roll=-.46)


def lipstick(x, y, z, k, color):
    spindle(x, y, z, [(-.42*k, .21*k), (-.08*k, .21*k), (-.08*k, .16*k),
                     (.10*k, .16*k)], ink, 8)
    spindle(x, y, z, [(-.08*k, .22*k), (.01*k, .22*k)], "Gold", 8)
    box(x, y+.21*k, z, .28*k, .26*k, .28*k, color, .045)
    box(x, y+.32*k, z, .29*k, .13*k, .28*k, color, .04, roll=.42)
    box(x, y-.26*k, z+.21*k, .24*k, .065*k, .025*k, color)


def shades(x, y, z, k, color):
    box(x, y+.14*k, z, .96*k, .09*k, .14*k, color)
    for side in (-1, 1):
        px = x+side*.235*k
        wheel(px, y, z, .224*k, .09*k, color)
        wheel(px, y, z+.045*k, .17*k, .04*k, ink)
        box(px, y+.04*k, z+.08*k, .044*k, .20*k, .018*k, ivory, roll=-.55)


def handbag(x, y, z, k, color):
    box(x, y+.32*k, z, .36*k, .074*k, .09*k, ivory)
    for side in (-1, 1):
        box(x+side*.16*k, y+.20*k, z, .074*k, .28*k, .09*k, ivory)
    box(x, y-.12*k, z, .76*k, .50*k, .31*k, color, .068)
    box(x, y+.02*k, z+.15*k, .77*k, .23*k, .08*k, plum, .028)
    box(x, y-.07*k, z+.20*k, .13*k, .12*k, .065*k, "Gold", .024)


def dumbbell(x, y, z, k, color):
    box(x, y, z, .94*k, .098*k, .105*k, ivory)
    for side in (-1, 1):
        box(x+side*.26*k, y, z, .14*k, .63*k, .37*k, color, .03)
        box(x+side*.39*k, y, z, .11*k, .44*k, .32*k, steel, .022)


def shop(name, emblem, glow, paint, compact=False):
    # Boutiques drop two whole 3.6 m bays, keeping the same doors and emblems.
    inset = 3.6 if compact else 0
    # Cut away the shell separately from the stocked rear displays.
    for side in (-1, 1):
        x = side*(7.27-inset)
        box(x, 2, -4.1, .40, 4, 8.52, plum)
        box(x, 1.53, .16, .60, 3.06, .46, paint, .05)
        for y in (.16, 2.73):
            box(x, y, .16, .65, .21, .53, steel)
            box(x, y+.12, .16, .66, .036, .54, glow)
        for i in range(7):
            box(side*(7.48-inset), 1.87, -i*1.1-.58, .08, 3.51, 1.01, steel)
    box(0, 3.95, -3.86, 15.18-2*inset, .22, 9.17, ink, .08)
    for i in range(5):
        box(0, 4.07, -1.32-i*1.52, 14.56-2*inset, .06, 1.44, plum)
    box(0, 3.36, .12, 15.12-2*inset, 1.34, .78, paint, .18)
    box(0, 3.36, .47, 14.92-2*inset, 1.16, .25, ink, .09)
    for side in (-1, 1):
        box(0, 3.36+side*.56, .61, 14.82-2*inset, .045, .052, glow)
        if not compact:
            for i in range(3):
                box(side*(4.32+i*.41), 3.36, .64, .22, .83, .06,
                    glow if i==1 else paint, roll=-.40)
        box(side*(6.37-inset), 3.36, .606, 1.24, 1, .05, steel, .08)
        emblem(side*(6.37-inset), 3.36, .72, 1.06, glow)
    # A bent, half-raised security shutter over the open end.
    for i in range(4):
        box(5.36-inset, 2.68-.094*i, .05, 3.21, .084, .15, steel, roll=-.019*i)
    mesh(name+"Front")

    # Repeat one stocked bay in the game rather than duplicating goods in the GLB.
    x = 0
    width = 3.45 if compact else 4.65
    count = 4 if compact else 5
    box(x, 1.91, -8.13, width, 3.82, .41, ink)
    box(x, 1.68, -7.91, width-.19, 3.17, .14, plum)
    for row in range(3):
        y = .4+row*.88
        box(x, y, -7.51, width-.27, .13, .86, steel)
        box(x, y, -7.065, width-.37, .056, .038, glow)
        for i in range(count):
            if (i+row)%6 == 0:
                continue
            tint = candy[(i+2*row)%5]
            px = x+(i-(count-1)*.5)*.846
            if emblem == record:
                box(px, y+.41, -7.48, .71, .71, .11, tint)
            emblem(px, y+.415, -7.35, .78, tint)
    box(x, 3.14, -7.68, width-.33, .20, .54, paint)
    mesh(name+"Stock")


def cabinet(name, glow, paint):
    box(0, .56, 0, 1.39, 1.12, 1.17, ink, .066)
    box(0, 1.72, -.17, 1.42, 1.37, .98, plum, .08)
    for side in (-1, 1):
        x = side*.71
        box(x, 1.24, -.09, .11, 2.48, 1.17, paint, .04)
        box(x, 1.58, .5, .07, 1.59, .05, glow)
        for i in range(4):
            box(x, .18+i*.122, .60, .12, .06, .09, glow)
    box(0, 1.76, .35, 1.28, .88, .18, ink, .09)
    box(0, 2.38, .18, 1.54, .32, .93, ink, .04)
    for i in range(5):
        box((i-2)*.24, 2.38, .66, .14, .21, .04, glow, roll=-.41)
    box(0, 1.13, .57, 1.52, .21, .51, paint, .04)
    box(0, 1.05, .84, 1.49, .043, .03, glow)
    spindle(-.37, 1.22, .62, [(0, .042), (.19, .042)], steel)
    wheel(-.37, 1.43, .62, .096, .17, "f52f49")
    for x, tint in zip((.1, .28, .46), ("Gold", glow, "f52f49")):
        spindle(x, 1.225, .62, [(0, .068), (.048, .068)], tint)
    box(0, .54, .59, .52, .49, .06, steel)
    for x in (-.11, .11):
        box(x, .6, .64, .12, .21, .05, ink)
        box(x, .62, .67, .04, .12, .02, "Gold")
    mesh(name)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Candy", "ff4182", 2.2)
    material("Ice", "23ffeb", 1.8)
    material("Gold", "ffbf42", 1.9)
    shop("Discs", record, "Candy", "b8326d")
    shop("Photo", camera, "Ice", "16879c")
    shop("Skates", skate, "Gold", "cb5f2e")
    material("Mint", "62ff95", 1.9)
    material("Violet", "bb81ff", 1.9)
    shop("Plants", cactus, "Mint", "26835a", compact=True)
    shop("Watches", watch, "Gold", "963941", compact=True)
    shop("Beauty", lipstick, "Candy", "ae3368", compact=True)
    shop("Shades", shades, "Ice", "2076c9", compact=True)
    shop("Bags", handbag, "Violet", "67449c", compact=True)
    shop("Fitness", dumbbell, "Mint", "4b668c", compact=True)
    cabinet("StarRush", "Candy", "bb348d")
    cabinet("ByteRace", "Ice", "247eb0")
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/mall_props.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
