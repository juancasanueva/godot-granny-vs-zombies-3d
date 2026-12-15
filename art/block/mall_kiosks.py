"""Build the Midnight Mall concession stands and gift parcel in a fresh Blender scene."""
from pathlib import Path
from runpy import run_path
import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, mesh, material, spindle, wheel = (
    kit[k] for k in ("box", "mesh", "material", "spindle", "wheel")
)
ink, cream, plum = "201934", "fff0ce", "533568"


def carton(x, y, z, k):
    box(x, y+.32*k, z, .68*k, .64*k, .54*k, "e63c57", .05*k)
    for stripe in (-1, 0, 1):
        box(x+stripe*.21*k, y+.32*k, z+.27*k, .10*k, .64*k, .02*k, cream)
    for i, j in enumerate((0, 1, 2, 0, 1)):
        wheel(x+(.215*j-.21+.08*(i//3))*k, y+(.66+.14*(i//3))*k, z,
              .14*k, .46*k, "ffbd46" if i%2 else "ffe891")


def cup(x, y, z, k):
    spindle(x, y, z, [(0, .22*k), (.60*k, .31*k)], "2394b2")
    spindle(x, y, z, [(.59*k, .34*k), (.67*k, .34*k), (.72*k, .27*k)], cream)
    box(x+.06*k, y+.84*k, z, .07*k, .32*k, .07*k, "ff4373", roll=-.28)
    wheel(x, y+.34*k, z+.26*k, .14*k, .054*k, "Citrus")


def booth(name, product, paint, glow):
    box(0, .59, 0, 3.08, 1.18, 1.43, paint, .12)
    box(0, .17, 0, 3.14, .23, 1.48, ink, .08)
    box(0, 1.20, 0, 3.28, .16, 1.66, cream, .08)
    box(0, 1.09, 0, 3.14, .046, 1.46, glow)
    for side in (-1, 1):
        for i in range(3):
            box(side*(.62+i*.32), .69, .72, .12, .54, .03, cream, roll=-.32)
        box(side*1.41, 2.0, -.26, .12, 1.6, .14, ink)
        box(side*1.41, 2.0, -.18, .056, 1.50, .04, glow)
    box(0, 1.92, -.64, 2.88, 1.38, .11, plum)
    for i in range(5):
        product((i-2)*.52, 1.28, .19, .62)
    box(0, 2.61, 0, 3.50, .79, 1.73, ink, .12)
    for i in range(11):
        x = (i-5)*.32
        tint = cream if i%2 else paint
        box(x, 3.07, 0, .32, .15, 1.84, tint)
        wheel(x, 2.26, .89, .157, .08, tint)
    box(0, 2.92, .87, 3.42, .05, .07, glow)
    product(0, 3.14, 0, 1.38)
    mesh(name)


def gift():
    box(0, .36, 0, .94, .72, .9, "b52f65", .07)
    box(0, .75, 0, 1.02, .2, .99, "f75d82", .06)
    box(0, .44, 0, .17, .87, 1.0, "Citrus")
    box(0, .44, 0, 1.03, .87, .17, "Citrus")
    for side in (-1, 1):
        box(side*.19, 1., 0, .45, .16, .21, "Citrus", .05, roll=side*.51)
    wheel(0, .94, 0, .12, .28, "fc793e")
    mesh("MallGift")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Citrus", "ffd33e", 1.6)
    material("Fizz", "3dfbee", 1.8)
    booth("Popcorn", carton, "d2344e", "Citrus")
    booth("Soda", cup, "277db0", "Fizz")
    gift()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/mall_kiosks.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
