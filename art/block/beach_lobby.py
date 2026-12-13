"""Export the Deadwater Beach check-in lounge with Blender MCP."""
import sys
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, loft, rounded, spindle, wheel, mesh = (
    KIT[k] for k in ("box", "loft", "rounded", "spindle", "wheel", "mesh")
)
navy, teal, mint = "182d43", "117977", "66dcc4"
ivory, gold, coral = "fff0ca", "ffbc53", "ed4769"


def terrazzo():
    box(0,.045,.12,11,.05,4.96,"38606b")
    for x in range(-5,6):
        for z in range(-2,3):
            box(x,.07,z+.12,.98,.014,.98,"d5e5ce" if (x+z)%2 else "abd6c9")
    for s in (-1,1):
        # Waist-high cut edges trace the footprint without hiding the player.
        box(s*5.39,.33,.13,.24,.55,4.97,teal)
        box(s*5.39,.615,.13,.27,.055,4.97,ivory)
        box(s*5.17,.085,.12,.075,.015,4.93,coral)
        box(s*5.25,.32,2.53,.52,.52,.24,teal)
        box(s*5.25,.61,2.53,.56,.06,.28,ivory)
        box(s*3.1,.084,2.3,3.8,.01,.16,teal)
    box(0,.31,2.52,2.36,.53,.2,teal)
    box(0,.605,2.52,2.41,.06,.26,ivory)
    # A brass compass rose inset into a rounded runner.
    for i, color in enumerate((navy,gold,teal)):
        loft([rounded(0,h,.71,5.1-i*.22,2.72-i*.22,1.1) for h in (.08,.09+.006*i)],color)
    spindle(0,.103,.71,[(0,.98),(.009,.98)],navy,32)
    for i in range(8):
        a = i*tau/8
        tip = .92 if i%2==0 else .6
        for sign, color in ((1,coral),(-1,ivory)):
            dx, dz = cos(a), sin(a)
            points = [(0,0),(dx*tip,dz*tip),(.24*(dx-sign*dz),.24*(dz+sign*dx))]
            loft([[(x,y,z+.71) for x,z in points] for y in (.113,.119)],color)
    spindle(0,.119,.71,[(0,.12),(.01,.12)],gold)
    mesh("Terrazzo")


def lounge():
    box(0,1.63,-2.27,11.02,3.24,.19,teal)
    box(0,3.24,-2.27,11.04,.12,.31,ivory)
    for s in (-1,1):
        x = s*3.66
        # A scalloped clamshell banquette under a brass porthole.
        wheel(x,2.29,-2.13,.69,.15,navy)
        wheel(x,2.29,-2.06,.62,.14,gold)
        wheel(x,2.29,-2,.54,.12,"204567")
        wheel(x+.17,2.41,-1.92,.17,.04,ivory)
        for j in range(3):
            box(x,2.18-j*.112,-1.92,.92-j*.15,.052,.04,mint)
        box(x,.31,-1.65,2.84,.46,.91,navy,.13)
        for j in range(-3,4):
            box(x+j*.341,.82,-1.94,.37,1.07-.047*j*j,.33,coral,.14,roll=-j*.07)
        for side in (-1,1):
            box(x+side*.59,.54,-1.51,1.18,.23,.8,"ff987e",.11)
            box(x+side*1.29,.62,-1.56,.27,.54,.91,coral,.12)
        box(x+s*.73,.89,-1.64,.52,.49,.21,gold,.09,roll=.34*s)
    # Numbered room keys behind a fluted reception desk.
    box(0,1.91,-2.13,4.38,2.16,.19,navy,.1)
    for i in range(-4,5):
        for j in range(3):
            x, y = i*.43, 1.53+j*.32
            box(x,y,-2.01,.38,.28,.07,"825047")
            if (i-2*j)%5:
                wheel(x,y+.045,-1.96,.05,.06,gold)
                box(x,y-.04,-1.93,.041,.14,.025,ivory)
    for y in (2.43,2.88):
        box(0,y,-2,4.22,.034,.05,gold)
    box(0,.56,-1.55,4.03,1.02,.92,"974a3c",.13)
    for i in range(-9,10):
        box(i*.2,.57,-1.07,.116,.89,.075,"d9784e",.028)
    box(0,1.11,-1.55,4.18,.15,1.04,ivory,.072)
    box(0,.16,-1.55,4.07,.07,.98,gold,.023)
    spindle(1.47,1.19,-1.31,[(0,.21),(.063,.21)],navy)
    spindle(1.47,1.25,-1.31,[(0,.176),(.08,.15),(.135,.07),(.16,.035),(.2,.064)],gold)
    box(-1.28,1.23,-1.45,.84,.09,.51,navy)
    for s in (-1,1):
        box(-1.28+s*.19,1.29,-1.45,.36,.055,.46,ivory)
        for j in range(3):
            box(-1.28+s*.19,1.32,-1.56+j*.1,.28,.01,.019,"884142")
    mesh("Reception")


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    KIT["material"]("Paint")
    terrazzo()
    lounge()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/beach_lobby.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
