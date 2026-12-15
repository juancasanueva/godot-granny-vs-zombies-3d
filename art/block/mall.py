"""Midnight Mall modular kit. Run via Blender MCP in a fresh background scene."""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    KIT[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
ink, slate, steel, foam = "241d38", "484264", "a6abc4", "ffe5bb"
pink, sea, gold, clay = "f34177", "198f90", "ffbc53", "ad5536"


def gallery():
    # A shuttered bay with fluted piers, transom glass and ribbon cornice.
    box(0,3,-.48,8.05,6,.86,slate)
    for i in range(17):
        box(0,.1+i*.192,.01,7.36,.171,.12,"514d70" if i%2 else "635b7b")
    for x in (-3.82,3.82):
        box(x,2.77,.12,.43,5.54,.68,sea,.06)
        for k in (-1,0,1):
            box(x+k*.113,2.49,.47,.044,4.74,.06,steel)
        for y in (.22,4.87):
            box(x,y,.12,.68,.19,.88,gold,.04)
    for x in range(-3,4):
        box(x,3.83,.08,.91,1.02,.16,"191932")
    box(0,4.61,.38,7.77,.43,1.03,ink)
    box(0,4.58,.91,7.77,.07,.07,"Ribbon")
    box(0,5.46,.14,8.08,.87,.94,sea)
    for y in (5.18,5.37,5.56):
        box(0,y,.63,8.08,.076,.06,foam)
    # Fallen boards across the roll-up doors.
    for i in (-1,1):
        box(i*1.41,1.41,.2,3.73,.26,.095,"815546",roll=i*.36)
    mesh("ShutterBay")


def diner(color, name):
    box(0,1.68,-1.23,9.1,3.36,.51,color,.12)
    box(0,1.91,-.95,8.7,1.93,.16,ink)
    for x in (-4.2,4.2):
        box(x,1.59,0,.49,3.18,2.98,color,.11)
        box(x,1.61,1.5,.16,2.89,.054,foam)
    # Faded menu boards and metal warming trays.
    for x in (-2.84,-.96,.96,2.84):
        box(x,2.22,-.79,1.7,.98,.17,foam)
        wheel(x-.44,2.27,-.67,.253,.08,color)
        for k in range(3):
            box(x+.25,2.43-.18*k,-.684,.78-.09*k,.068,.04,ink)
        box(x,1.12,-.76,1.73,.4,.58,steel,.05)
    box(0,.58,1.08,8.48,1.16,.83,foam)
    for i in range(21):
        for j in range(2):
            box((i-10)*.39,.35+j*.39,1.5,.39,.39,.06,color if (i+j)%2 else ink)
    box(0,1.12,1.12,8.53,.14,1.08,steel,.06)
    box(2.98,1.38,1.14,.86,.46,.64,slate,.07)
    box(2.98,1.45,1.47,.65,.14,.02,"9db7a1")
    box(0,3.47,0,9.56,1.22,3.37,ink,.18)
    for y in (2.91,4.04):
        box(0,y,0,9.63,.148,3.47,color,.07)
        box(0,y,1.76,9.37,.045,.04,foam)
    if name == "Diner":
        # Oversized burger roof mascot: lettuce, cheese, patty and sesame bun.
        spindle(0,4.1,.1,[(0,.91),(.11,1.08),(.39,1.1)],gold,24)
        spindle(0,4.5,.1,[(0,1.17),(.21,1.11)],"6eac54",16)
        spindle(0,4.68,.1,[(0,1.09),(.32,1.07)],"803d39",24)
        box(0,5.04,.1,1.84,.12,1.84,"ffca36",.05)
        spindle(0,5.1,.1,[(0,1.08),(.22,1.03),(.44,.8),(.55,.41)],"ed923f",24)
        for i in range(10):
            wheel(.94*sin(i*tau/10),5.43,.1+.94*cos(i*tau/10),.063,.09,foam)
    else:
        for i in range(13):
            box((i-6)*.68,4.16,0,.67,.12,3.23,color if i%2 else foam)
    mesh(name)


def booth():
    spindle(0,0,0,[(0,.46),(.09,.46),(.15,.1),(.85,.1)],steel)
    box(0,.88,0,1.21,.13,1.68,foam,.055)
    for s in (-1,1):
        x = s*1.09
        box(x,.24,0,.65,.48,1.58,ink)
        box(x,.53,0,.72,.23,1.67,pink,.11)
        box(x+s*.29,.83,0,.21,.92,1.66,sea,.087)
        box(x+s*.29,1.13,0,.22,.07,1.67,foam)
    box(-.12,.96,.29,.88,.04,.57,clay,.02)
    spindle(.26,.95,-.29,[(0,.09),(.29,.12)],pink)
    spindle(.26,1.24,-.29,[(0,.14),(.04,.14)],foam)
    box(.26,1.35,-.29,.032,.24,.032,foam,roll=.15)
    mesh("Booth")


def planter():
    spindle(0,0,0,[(0,.58),(.71,.81),(.83,.82)],sea,8)
    spindle(0,0,0,[(.72,.84),(.79,.84)],gold,8)
    spindle(0,.83,0,[(0,.74),(.04,.74)],ink,8)
    for i in range(14):
        a = i*2.39
        k = 1 - i/23
        loft([rounded(sin(a)*r*k,.84+y*k,cos(a)*r*k,w,.109,0)
              for r,y,w in [(0,0,.12),(.3,1.46,.36),(.94,1.58,.33),(1.41,1.08,.03)]],
             ["329579","278a86","657640","a38a42"][i%4])
    mesh("MallFern")


def garage():
    box(0,0,0,.45,.21,2.88,ink)
    for i in range(26):
        box(0,.115,(i-12.5)*.11,.411,.026,.067,steel)
    box(-.196,.13,0,.055,.03,2.88,gold)
    mesh("Tread")
    box(0,1.85,0,1,3.7,.28,slate)
    box(0,1.51,0,1.001,.66,.29,sea)
    box(0,1.95,0,1.001,.12,.29,foam)
    box(0,3.73,0,1,.12,.34,gold)
    mesh("GarageWall")
    # Open concrete roof beams and sprinkler main.
    box(0,0,0,.74,.5,15,slate)
    for x in (-.48,.48):
        spindle(x,0,0,[(-7.49,.09),(7.49,.09)],clay,8,"z")
    for z in (-6.25,0,6.25):
        box(0,-.29,z,.4,.11,1.8,"Ribbon")
    mesh("Girder")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Ribbon","61eaea",1.3)
    gallery()
    diner(pink,"Diner")
    diner(sea,"Counter")
    booth()
    planter()
    garage()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/mall.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
