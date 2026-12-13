"""Generate the six loose Deadwater props in a fresh Blender MCP session."""
import sys
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, loft, rounded = (
    KIT[k] for k in ("box", "spindle", "wheel", "mesh", "loft", "rounded")
)
cream, aqua, navy, pink, gold, coral = "fff4da", "0bb7bf", "192944", "ff3e86", "ffc434", "ff5555"


def lounger():
    for s in (-1, 1):
        for z in (-.68, .68):
            box(s*.4,.18,z,.07,.36,.15,cream,.03)
        box(s*.4,.34,0,.074,.09,1.98,cream,.03)
        wheel(s*.445,.41,-.29,.085,.035,navy,"x")
    # Folded back with continuous peppermint stripes over the hinge.
    for i in range(-4, 5):
        loft([rounded(i*.088,z,y,.088,.09,.009) for z,y in
              [(-.94,.83),(-.28,.435),(.94,.435),(.97,.41)]],cream if i%2 else aqua,"z")
    box(0,.805,-.704,.64,.19,.28,gold,.08)
    mesh("Lounger")


def umbrella():
    spindle(0,0,0,[(0,.044),(2.23,.044),(2.27,.082),(2.35,.04)],cream)
    for i in range(12):
        rings = []
        for r,y in [(.028,2.24),(.64,2.14),(1.32,1.8),(1.34,1.64)]:
            rings.append([(r*cos(a),y+t,r*sin(a)) for a,t in
                          [(i*tau/12,0),((i+1)*tau/12,0),((i+1)*tau/12,-.036),(i*tau/12,-.036)]])
        loft(rings, cream if i%2 else coral)
        wheel(1.34*cos(i*tau/12),1.6,1.34*sin(i*tau/12),.048,.079,gold,"y")
    mesh("Umbrella")


def board():
    profile = [(-1.11,.03,.19),(-.84,.27,.11),(-.43,.36,.08),(.24,.38,.07),(.93,.29,.07),(1.05,.25,.07)]
    loft([rounded(0,z,y,w*2,.115,.06) for z,w,y in profile],aqua,"z")
    for x in (-.12,0,.12):
        loft([rounded(x,z,y+.056,.11,.016,.006) for z,w,y in profile[1:]],cream if x else gold,"z")
    for z in (.52,.69,.86):
        box(0,.14,z,.405,.018,.08,coral)
    mesh("Surfboard",enamel=True)


def flamingo():
    rings = []
    for i in range(33):
        a = i*tau/32
        rings.append([((.5+.195*cos(b))*cos(a),.19+.19*sin(b),(.5+.195*cos(b))*sin(a))
                      for b in (j*tau/12 for j in range(12))])
    loft(rings,pink)
    # S-curved neck and a hooked, black-tipped bill.
    loft([[(r*cos(a),y,z+r*sin(a)) for a in (i*tau/16 for i in range(16))]
          for y,z,r in [(.18,.48,.17),(.45,.56,.14),(.76,.44,.105),(.89,.5,.16),
                        (1.,.55,.208),(1.14,.55,.173),(1.2,.55,.06)]],pink)
    spindle(0,1.012,.68,[(0,.12),(.168,.093)],cream,12,"z")
    loft([rounded(0,z,y,w,w,.06) for z,y,w in [(.839,1.012,.18),(.92,.983,.16),(.979,.84,.026)]],navy,"z")
    for s in (-1,1):
        wheel(.19*s,1.058,.584,.068,.025,cream,"x")
        wheel(.212*s,1.06,.598,.039,.025,navy,"x")
        spindle(.557*s,.303,0,[(-.42,.022),(-.08,.111),(.17,.097),(.25,.03)],"ff9bb5",12,"z")
    mesh("Flamingo",enamel=True)


def cart():
    box(0,.697,0,1.1,.791,1.33,aqua,.13)
    for y,h in [(.4,.08),(.83,.17),(1.08,.135)]:
        box(0,y,0,1.13,h,1.37,cream,.09)
    for s in (-1,1):
        box(s*.25,1.162,0,.47,.06,1.12,navy,.03)
        spindle(s*.43,0,-.52,[(1.1,.03),(1.95,.03)],cream)
    # Scalloped awning and a three-scoop sign.
    for i in range(-3,4):
        col = pink if i%2 else cream
        box(i*.18,1.97,0,.18,.09,1.57,col,.03)
        for z in (-.75,.75):
            box(i*.18,1.88,z,.18,.19,.087,col,.04)
    spindle(0,0,.71,[(.445,.019),(.79,.145)],gold,10)
    for x,y,col in [(-.093,.846,pink),(.093,.846,"61edd2"),(0,.972,cream)]:
        wheel(x,y,.731,.125,.18,col)
    mesh("IceCart")
    wheel(0,0,0,.164,.127,navy,"x")
    wheel(0,0,0,.096,.137,cream,"x")
    wheel(0,0,0,.042,.148,pink,"x")
    mesh("ScoopWheel")


def suitcase():
    box(0,.44,0,.68,.78,.4,"bc4532",.095)
    for s in (-1,1):
        box(.21*s,.44,0,.079,.799,.426,gold,.033)
        wheel(.206*s,.075,0,.075,.096,navy,"x")
        box(s*.132,.906,0,.041,.19,.058,navy)
    box(0,.98,0,.316,.065,.09,navy,.025)
    box(-.04,.513,.208,.214,.153,.018,cream,roll=-.34)
    box(-.04,.513,.22,.187,.1,.015,aqua,roll=-.34)
    wheel(.117,.347,.216,.072,.022,pink)
    mesh("Suitcase")


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    KIT["material"]("Paint")
    KIT["material"]("Enamel")
    lounger()
    umbrella()
    board()
    flamingo()
    cart()
    suitcase()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/beach_movers.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
