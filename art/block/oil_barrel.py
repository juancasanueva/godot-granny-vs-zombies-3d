"""Build the striped hazard drum in a factory-default Blender scene."""
from math import cos, sin, pi
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
material, spindle, mesh, loft = (kit[key] for key in ("material", "spindle", "mesh", "loft"))
dark = "221b29"


def shell(profile, colors):
    spindle(0, 0, 0, profile, colors, 32)


def decal(angle, radius, bottom, top, base, tip, color):
    # Subdivide across the arc so the label hugs the drum instead of floating.
    rows = 6 if base > .5 else 1
    for row in range(rows):
        for i in range(12):
            rings = []
            for r in (radius - .005, radius):
                ring = []
                for j, h in [(i,row), (i+1,row), (i+1,row+1), (i,row+1)]:
                    width = base + (tip-base)*h/rows
                    y = bottom + (top-bottom)*h/rows
                    a = angle + (j/6 - 1)*width
                    ring.append((r*sin(a), y, r*cos(a)))
                rings.append(ring)
            loft(rings, color)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Enamel")
    shell([(.02,.46),(.09,.49),(.4,.49),(.77,.49),(1.2,.49),(1.27,.46)],
          ["73152a","cd1827","fb2529","f5232a","fd3430","ab1224"])
    shell([(.364,.494),(.948,.494)], "fff9ec")
    for y in (.057,.285,1.08,1.255):
        shell([(y-.04,.488),(y-.019,.516),(y+.02,.516),(y+.04,.488)],
              ["77152a","b21925","fe3431","ff6251"])
    for a in (.65, .65+pi):
        decal(a,.505,.343,1.029,.967,.048,dark)
        decal(a,.513,.413,.934,.713,.015,"ffda16")
        decal(a,.52,.587,.789,.068,.103,dark)
        decal(a,.52,.457,.549,.088,.088,dark)
    mesh("RedDrum", enamel=True)

    shell([(1.245,.466),(1.276,.465)],"c82027")
    shell([(1.27,.442),(1.284,.441)],"ee3329")
    for x,z,r in [(-.235,.172,.095),(.233,-.176,.062)]:
        spindle(x,1.28,z,[(0,r*1.25),(.032,r)],dark,12)
        spindle(x,1.31,z,[(0,r*.88),(.022,r*.85)],"c3ac99",8)
        spindle(x,1.33,z,[(0,r*.49),(.009,r*.49)],"614442",6)
    # Center the lid pivot so the detached piece spins about its own axis.
    mesh("Lid", enamel=True)
    lid = bpy.data.objects["Lid"]
    for vertex in lid.data.vertices:
        vertex.co.z -= 1.27
    lid.location.z = 1.27
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/oil_barrel.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
