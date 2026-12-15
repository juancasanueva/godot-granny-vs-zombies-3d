"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_fittings.py."""
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material = (kit[k] for k in ("box", "spindle", "wheel", "mesh", "material"))

INK, IVORY, BRASS, STEEL = "182538", "fff0cf", "f5b651", "adc3ca"
PALETTES = {
    "Classroom": ("995333", BRASS),
    "Precinct": ("263e64", BRASS),
    "Garage": ("ac3035", STEEL),
    "Market": ("18665f", IVORY),
    "Midnight": ("41295c", "64d9eb"),
    "Apothecary": ("216457", BRASS),
    "Ward": ("35618b", IVORY),
}


def glass(x, y, w, h, trim):
    box(x, y, 0, w, h, .156, trim)
    box(x, y, 0, w-.075, h-.075, .164, INK)
    box(x, y, 0, w-.14, h-.14, .172, "416081")
    for side in (-1, 1):
        for i in range(2):
            box(x+w*.16+i*.095, y+h*.12, side*.089, .042, h*(.45-i*.17), .01, "83a5bc", 0, -.45)


def entrance(name, body, trim):
    # Both faces are visible. Leave the centre clear for Godot's lock and brace.
    box(0, 1.21, 0, 1.9, 2.42, .13, body)
    box(0, .185, 0, 1.78, .24, .148, STEEL)
    if name in ("Market", "Midnight", "Apothecary"):
        glass(0, 1.44, 1.62, 1.68, trim)
        box(0, 1.17, 0, 1.58, .12, .195, body)
        box(0, 1.2, 0, 1.56, .025, .202, trim)
        for side in (-1, 1):
            box(.66, 1.22, side*.14, .06, .62, .08, trim, .018)
    else:
        for x in (-.81, .81):
            box(x, 1.31, 0, .045, 1.96, .14, trim)
        glass(0, 1.87, 1.24, .72, trim)
        if name == "Precinct":
            for i in range(-2, 3):
                box(i*.21, 1.87, 0, .041, .68, .193, STEEL)
        if name == "Ward":
            box(0, .74, 0, .44, .14, .16, IVORY)
            box(0, .74, 0, .14, .44, .17, IVORY)
        else:
            for i in range(4):
                box(0, .48+i*.09, 0, .66, .05, .16, INK)
        for side in (-1, 1):
            wheel(.66, 1.11, side*.09, .105, .055, trim)
            box(.57, 1.11, side*.142, .26, .059, .062, trim, .02)
    mesh(name+"Door")


def window(name, body, trim):
    box(0, 1.21, 0, 1.9, 2.42, .12, body)
    for x in (-.438, .438):
        glass(x, 1.24, .85, 1.54, trim)
        glass(x, 2.185, .85, .32, trim)
    box(0, .41, 0, 1.86, .09, .205, trim)
    box(0, .21, 0, 1.67, .21, .134, INK)
    for i in range(-3, 4):
        box(i*.238, .21, 0, .19, .16, .14, body)
    mesh(name+"Window")


def lamp(name, body, trim):
    spindle(0, 0, 0, [(.018,.23),(.08,.23),(.13,.16),(.17,.09)], body)
    spindle(0, 0, 0, [(.17,.048),(1.61,.048)], STEEL)
    for y in (.16, 1.36, 1.57):
        spindle(0, y, 0, [(0,.072),(.086,.072)], trim)
    if name in ("Classroom", "Apothecary"):
        spindle(0, 0, 0, [(1.52,.24),(1.6,.33),(1.87,.33),(1.98,.2),(2,.07)], IVORY)
        spindle(0, 0, 0, [(1.68,.342),(1.86,.342),(1.99,.23),(2.02,.08)], body)
        spindle(0, 0, 0, [(1.67,.35),(1.715,.35)], trim)
        spindle(.2, 1.26, 0, [(0,.012),(.37,.012)], BRASS, 6)
        wheel(.2, 1.26, 0, .045, .055, BRASS)
    else:
        for y in (1.51, 2.15):
            spindle(0, y, 0, [(-.08,.16),(-.04,.218),(.04,.218),(.08,.16)], body, 8)
            spindle(0, y, 0, [(-.018,.225),(.018,.225)], trim, 8)
        spindle(0, 0, 0, [(1.55,.18),(2.11,.18)], "bbeef7" if name=="Midnight" else IVORY, 8)
        for x in (-.14, .14):
            for z in (-.14, .14):
                box(x, 1.83, z, .031, .58, .031, body)
    mesh(name+"Lamp")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    for name, (body, trim) in PALETTES.items():
        entrance(name, body, trim)
        if name != "Ward":
            window(name, body, trim)
            lamp(name, body, trim)
    bpy.ops.export_scene.gltf(filepath=str(ROOT / "models/block/ravenwood_fittings.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
