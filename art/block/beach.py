"""Deadwater Beach kit. Run via Blender MCP execute_code in a fresh background scene."""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    KIT[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
navy, glass, foam, sea = "203046", "1a2437", "fff0c8", "159b9b"
pink, clay, gold, wood, rust = "ee5172", "d55837", "ffb141", "a46b43", "733e34"


def hotel():
    # Streamline Moderne: projecting ribbon balconies and a stepped neon crown.
    box(0,4.38,0,10.82,8.76,4.56,"ffc49f",.21)
    box(0,1.51,0,11.02,3.02,4.71,sea,.11)
    for i in range(3):
        y = 3.06 + i*2.85
        loft([rounded(0,h,.28,w,d,.91) for h,w,d in
              [(y-.28,11.51,5.63),(y,11.78,5.81),(y+.09,11.78,5.81)]],foam)
        loft([rounded(0,h,.28,11.82,5.86,.91) for h in (y-.12,y-.04)],"Aqua")
        if i < 2:
            box(0,y+.61,3.08,10.5,.11,.14,sea,.04)
            for x in range(-10,11):
                box(x*.51,y+.33,3.08,.044,.63,.048,navy)
        for s in (-1,1):
            for j in range(2):
                x = s*(2.15+j*1.94)
                box(x,y-1.6,2.32,1.75,1.92,.17,navy,.05)
                box(x,y-1.6,2.415,1.56,1.72,.05,"Warm" if (i+j+s)%3==1 else glass)
                box(x-.27,y-1.6,2.46,.06,1.77,.06,sea)
                box(x,y-1.11,2.46,1.59,.05,.06,sea)
                box(x,y-1.6,-2.36,1.54,1.72,.11,glass)
                box(s*5.45,y-1.57,(j-.5)*2.02,.16,1.42,1.17,navy)
                box(s*5.55,y-1.57,(j-.5)*2.02,.05,1.24,1.02,glass if j else "Warm")
    for j in range(3):
        box(0,8.96+j*.38,0,7.85-j*1.84,.44,3.91-j*.41,sea,.16)
        box(0,9.12+j*.38,0,7.89-j*1.84,.09,3.93-j*.41,foam)
    for s in (-1,1):
        box(s*1.27,5.99,2.79,.31,8.17,.92,foam,.11)
        box(s*.56,1.27,2.52,1.08,2.51,.19,navy)
        box(s*.56,1.39,2.63,.93,2.03,.04,"Warm")
        box(s*.17,1.11,2.69,.06,.56,.05,gold)
        box(s*3.43,1.33,3.18,.21,2.66,.25,foam,.05)
    box(0,6.53,3.14,1.71,7.98,.52,pink,.19)
    box(0,6.53,3.416,1.42,7.63,.13,navy,.095)
    box(0,2.68,3.18,7.38,.38,1.65,pink,.14)
    box(0,2.68,4.02,7.14,.12,.05,"Rose")
    for j in range(3):
        box(0,10.48+j*.22,3.14,1.45-j*.48,.18,.26,"Rose",.053)
    mesh("Hotel")


def restaurant():
    # A shuttered crab shack, weathered siding and mismatched nailed boards.
    box(0,1.7,0,8.94,3.4,4.18,wood,.06)
    for i in range(14):
        box(0,.14+i*.24,0,9.01,.22,4.24,("2a7577","2e8882","377977")[i%3])
    box(0,1.23,2.17,1.62,2.46,.18,navy)
    for s in (-1,1):
        box(s*2.55,1.59,2.17,2.68,1.87,.21,foam)
        box(s*2.55,1.59,2.29,2.46,1.66,.06,glass)
        box(s*4.48,1.62,0,.18,1.77,2.77,navy)
        for j in range(3):
            box(s*4.59,1.05+j*.58,0,.07,.29,2.94,wood)
        for j in range(2):
            angle = s*(.48-j*.94)
            box(s*2.55,1.55+j*.19,2.38+j*.09,3.24,.31,.095,wood if j else rust,0,angle)
            for t in (-1,1):
                wheel(s*2.55+t*1.35,1.55+j*.19+t*1.35*sin(angle),2.44+j*.09,.046,.023,navy)
        box(s*4.17,1.5,2.88,.17,3,.18,rust)
        box(0,1.37,2.32+(.05*s),2.34,.27,.09,wood,.01,s*.68)
    box(0,3.37,0,9.55,.18,4.86,navy)
    for i in range(21):
        x = (i-10)*.45
        box(x,3.02,2.61,.457,.175,1.53,foam if i%2 else clay)
        if i not in (2,3,14,18):
            box(x,2.81,3.33,.457,.39,.09,foam if i%2 else clay)
    box(0,3.94,1.99,7.28,1.27,.37,gold,.12)
    box(0,3.94,2.19,7.05,1.07,.15,navy,.08)
    # A giant crab sign with raised pincers.
    wheel(0,5.01,2.03,.69,.32,clay)
    for s in (-1,1):
        for j in range(3):
            box(s*.72,4.71+.19*j,1.99,.89,.12,.14,pink,.04,s*(-.45+j*.24))
        box(s*.86,5.32,2.12,1.02,.16,.19,clay,.05,s*.62)
        wheel(s*1.31,5.68,2.1,.39,.24,clay)
        box(s*1.32,5.94,2.13,.14,.42,.29,navy,.03,-.39*s)
        wheel(s*.265,5.21,2.22,.16,.11,foam)
        wheel(s*.235,5.2,2.29,.075,.05,glass)
    mesh("Seafood")


def palm():
    def lean(t):
        return .027*t*t
    for i in range(14):
        y = i*.33
        loft([rounded(lean(y+h),y+h,0,w,w,.17) for h,w in
              [(0,.46-i*.013),(.13,.5-i*.013),(.39,.39-i*.012)]],wood if i%3 else rust)
    for i in range(12):
        a = i*tau/12
        u,v = cos(a),sin(a)
        rings = []
        for r,w,h in [(.03,.04,4.62),(.72,.36,5.06),(1.54,.43,4.96),(2.21,.26,4.67),(2.65,.01,4.07)]:
            y = h+.4*(i%2)*r
            rings.append([(lean(4.6)+r*u-b*v,y+dy,r*v+b*u)
                          for b,dy in [(0,.16*w),(-w,-.32*w),(0,-.076),(w,-.32*w)]])
        loft(rings,("2ebd84","318959","65c358","1b8264")[i%4])
    for i in (-1,0,1):
        wheel(.59+i*.27,4.4+.12*i,.22,.21,.33,gold)
    mesh("Palm")


def parasol():
    spindle(0,0,0,[(0,.082),(2.75,.065)],foam)
    for i in range(12):
        rings = []
        for r,h in [(.04,2.72),(1.11,2.48),(1.91,2.02),(1.92,1.84)]:
            rings.append([(r*cos(a),h+t,r*sin(a)) for a,t in
                          [(i*tau/12,0),((i+1)*tau/12,0),((i+1)*tau/12,-.05),(i*tau/12,-.05)]])
        loft(rings,foam if i%2 else pink)
    for s in (-1,1):
        box(s*.65,.31,0,.85,.11,2.05,sea,.05)
        for z in (-.74,.74):
            box(s*.65,.15,z,.73,.31,.13,foam)
        for i in range(5):
            box(s*.65,.377,i*.39-.8,.84,.03,.19,foam)
    mesh("Parasol")


def tide_post():
    spindle(0,0,0,[(0,.21),(1.76,.18)],rust)
    for i in range(4):
        spindle(0,0,0,[(.52+i*.31,.22),(.68+i*.31,.22)],foam)
    spindle(0,0,0,[(1.78,.17),(2.05,.17),(2.11,.1)],"Warm")
    wheel(0,1.08,.21,.51,.17,clay)
    wheel(0,1.08,.302,.29,.02,navy)
    for i in (-1,1):
        box(.39*i,1.08,.31,.23,.17,.03,foam)
        box(0,1.08+.39*i,.31,.17,.23,.03,foam)
    mesh("TidePost")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Aqua","1ffff8",1.94)
    material("Rose","ff3864",2.4)
    material("Warm","ffa451",1.52)
    hotel()
    restaurant()
    palm()
    parasol()
    tide_post()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/beach.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
