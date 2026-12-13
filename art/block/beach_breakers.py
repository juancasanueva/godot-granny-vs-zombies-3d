"""Small waterfront props in the neighborhood kit's Y-up coordinates."""
import sys
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, loft = (kit[key] for key in ("box", "spindle", "wheel", "mesh", "loft"))
cream, red, coral, gold = "fff4db", "ee3a46", "fc7152", "ffbc2c"
mint, lagoon, navy = "76eedf", "12a8af", "213455"
wood, cedar, honey = "804130", "bf6943", "edaa64"
berry, candy, ice = "ff5198", "ffb8d7", "98e7ff"


def scoop(x, y, z, radius, tint):
    spindle(x, y, z, [(radius*sin(i*.36), radius*cos(i*.36)) for i in range(-4, 5)], tint)


def castle():
    sand, sun, shadow = "edb563", "ffe293", "b47243"
    spindle(0, 0, 0, [(0, .89), (.16, .79), (.23, .62)], sand)
    for x, z, h, r in [(0, -.12, .98, .36), (-.46, .22, .61, .22), (.46, .22, .61, .22)]:
        spindle(x, 0, z, [(.12, r*1.16), (h-.13, r*.8), (h-.07, r), (h, r)], [shadow, sand, sun, sand])
        for i in range(6):
            a = tau*i/6
            box(x+r*.76*cos(a), h+.04, z+r*.76*sin(a), r*.43, .12, r*.43, sun, .014)
    box(0, .31, .226, .22, .29, .065, shadow, .026)
    wheel(0, .46, .224, .11, .073, shadow)
    box(0, 1.22, -.12, .036, .58, .036, cedar)
    loft([[(0, h, -.12), (.45, 1.37, -.12), (.21, h, -.08)] for h in (1.25, 1.49)], red)
    mesh("Sandcastle")


def beach_gear():
    box(0, .32, 0, 1.1, .61, .74, lagoon, .1)
    box(0, .64, 0, 1.16, .15, .81, cream, .063)
    box(0, .73, 0, .59, .08, .14, mint, .03)
    for side in (-1, 1):
        box(.57*side, .41, 0, .08, .16, .36, navy, .026)
    box(0, .36, .37, .36, .34, .05, cream, .035)
    for angle in (0, tau/4):
        box(0, .36, .41, .09, .27, .046, red, 0, angle)
    mesh("Cooler")

    for i, x in enumerate((-.31, 0, .31)):
        scoop(x, .12 if i == 1 else -.07, .19 if i == 1 else 0, .27, (cedar, honey, wood)[i])
        for j in range(3):
            a = j*tau/3
            wheel(x+.07*sin(a), (.12 if i == 1 else -.07)+.07*cos(a), .45 if i == 1 else .26, .028, .02, navy)
    mesh("Coconut")

    box(0, .28, 0, 1.23, .56, .8, wood, .04)
    spindle(0, .56, 0, [(-.62, .41), (.62, .41)], cedar, 16, "x")
    for x in (-.48, .48):
        spindle(x, .56, 0, [(-.065, .43), (.065, .43)], gold, 16, "x")
        box(x, .29, 0, .13, .57, .86, gold, .026)
    box(0, .57, 0, 1.32, .09, .92, honey, .025)
    box(0, .5, .47, .28, .29, .07, gold, .035)
    wheel(0, .51, .51, .055, .025, navy)
    mesh("Treasure")


def patio():
    for side in (-1, 1):
        for z in (-.32, .32):
            box(side*.41, .43, z, .1, .86, .1, wood)
    for i in range(-2, 3):
        box(0, .89, i*.22, 1.32, .11, .21, honey if i%2 else cedar, .015)
    spindle(.28, .94, .12, [(0, .085), (.26, .117)], red)
    box(.3, 1.23, .12, .023, .26, .023, cream, 0, -.18)
    wheel(-.23, .96, -.15, .235, .04, cream, "y")
    mesh("PatioTable")
    for x in (-.28, .28):
        box(x, .57, -.27, .074, 1.14, .074, wood)
        box(x, .24, .27, .074, .48, .074, wood)
    box(0, .51, 0, .69, .1, .69, honey, .025)
    for y in (.79, .95, 1.11):
        box(0, y, -.27, .68, .12, .073, cedar, .018)
    mesh("PatioChair")
    box(0, .065, 0, .98, .105, .21, cedar, .019)
    box(.1, .126, 0, .61, .029, .12, honey, .012)
    box(-.46, .07, .056, .38, .087, .09, wood)
    mesh("Driftwood")


def stand():
    box(0, .57, 0, 2.25, 1.11, 1.42, mint, .07)
    box(0, 1.13, 0, 2.51, .14, 1.57, cream, .044)
    for side in (-1, 1):
        box(side, 1.8, 0, .1, 1.53, .1, lagoon)
    for i in range(-4, 5):
        tint = berry if i%2 else cream
        box(i*.29, 2.47, 0, .29, .23, 1.87, tint, .04)
        wheel(i*.29, 2.35, .89, .146, .105, tint)
    for i, tint in enumerate((candy, ice, berry)):
        scoop((i-1)*.52, 1.26, .2, .26, tint)
    spindle(0, .09, .8, [(0, .016), (.55, .25)], honey)
    scoop(0, .73, .8, .29, berry)
    scoop(0, .96, .8, .19, cream)
    mesh("IceStand")
    for i, color in enumerate((ice, candy, berry, mint, ice, candy, mint)):
        a = i*tau/7
        spindle(cos(a)*1.03, i*.003, sin(a)*1.03, [(0, .99), (.025, .94)], color)
        for angle in (.45, -.65):
            box(cos(a)*1.32, .06, sin(a)*1.32, .25, .046, .069, cream, 0, angle)
    spindle(0, .046, 0, [(0, 1.4), (.018, 1.34)], ice)
    mesh("Sorbet")


def tower():
    for x in (-.97, .97):
        for z in (-.74, .74):
            box(x, 2.12, z, .16, 4.24, .16, cream, .015)
        box(0, .96, x*.73, 2.66, .16, .13, cedar, 0, x*.73)
    box(0, 1.91, 0, 2.69, .21, 2.16, red, .05)
    box(0, 2.46, -.05, 2.27, .93, 1.76, lagoon, .038)
    box(0, 2.98, 0, 2.53, .15, 2, cream, .044)
    box(0, 4.1, 0, 2.79, .2, 2.24, red, .056)
    for i in range(-3, 4):
        box(i*.37, 4.21, 0, .27, .062, 2.16, coral, .028)
    box(-.82, 4.66, 0, .056, 1.22, .056, navy)
    box(-.39, 5.01, 0, .87, .46, .049, gold)
    for i in range(8):
        a = i*tau/8
        box(.44+.37*cos(a), 2.48+.37*sin(a), .96, .19, .32, .21, cream if i%2 else red, .05, a)
    for x in (-1.09, -.49):
        box(x, 1.21, 1.13, .08, 2.42, .08, honey)
    for i in range(6):
        box(-.79, .25+i*.32, 1.13, .68, .093, .13, wood)
    mesh("Lifeguard")


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    kit["material"]("Paint")
    castle()
    beach_gear()
    patio()
    stand()
    tower()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/beach_breakers.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
