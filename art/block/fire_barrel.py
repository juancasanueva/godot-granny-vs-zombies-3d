"""Build the open steel drum in an isolated Blender MCP scene."""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
material, spindle, mesh, box = (kit[key] for key in ("material", "spindle", "mesh", "box"))

if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Coal", "ff5713", 3.8)
    material("Hot", "ffbb36", 5.2)
    # Fold the profile inward at the rolled lip so the coals sit below the rim.
    spindle(0,0,0,[(.02,.424),(.12,.446),(.39,.451),(.73,.451),(.99,.445),
                   (1.11,.446),(1.15,.473),(1.18,.452),(1.18,.409),(.94,.405)],
            ["211e29","463338","85493b","944531","5f3530",
             "322129","815248","ba7951","803a1b","391a1c"],24)
    for y in (.04,.37,.79,1.098):
        spindle(0,y,0,[(-.036,.442),(-.019,.474),(.017,.474),(.04,.442)],
                ["281f28","423039","86574a","5b3931"],24)
    for i in range(14):
        angle = tau*i/14
        for y in (.23,.942):
            x, z = cos(angle), sin(angle)
            spindle(.448*x,y,.448*z,[(-.049,.039),(.049,.039)],"271c26",8)
            spindle(.468*x,y,.468*z,[(-.032,.021),(.032,.021)],"Coal",8)
    spindle(0,0,0,[(1.013,.406),(1.087,.403)],"Coal",24)
    for i in range(13):
        a = i*2.4
        r = .09+.2*(i%4)/3
        box(cos(a)*r,1.105,sin(a)*r,.154,.101,.136,
            "Hot" if i%3==0 else "4e2118",.034,.32*sin(a))
    mesh("SteelDrum")
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/fire_barrel.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
