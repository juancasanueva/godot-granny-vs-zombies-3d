"""Blender MCP scene builder for the street vehicles and breakaway A-frames."""
from math import cos, sin, tau, pi
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    KIT[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
iron, chrome, rubber, cream = "24212d", "beb9af", "181821", "fff4db"


def car(name, paint, pickup):
    # A tall two-seat farm truck and a low, broad-shouldered town sedan.
    length = 4.46 if pickup else 4.24
    end = length / 2
    box(0,.43,0,length-.15,.37,1.77,iron,.12)
    loft([rounded(0,h,0,w,d,.27) for h,w,d in [
        (.42,length-.23,1.82),(.54,length,1.95),(.89,length,1.99),
        (1.04,length-.09,1.91),(1.115,length-.29,1.76)]],paint)
    x, w, top = (.39,1.74,2.01) if pickup else (-.23,2.88,1.74)
    roof = w-.42 if pickup else w-.95
    loft([rounded(x,y,0,width,d,.132) for y,width,d in [
        (1.07,w,1.77),(1.19,w-.085,1.76),(top-.08,roof,1.48)]],
        ["14151f","192334","3b4965"])
    box(x,top-.045,0,roof+.13,.167,1.59,paint,.105)
    if pickup:
        box(-1.105,1.09,0,1.83,.21,1.76,paint,.045)
        box(-1.15,1.205,0,1.68,.04,1.59,iron,.016)
        for i in range(-3,4):
            box(-1.16,1.24,i*.19,1.51,.05,.062,"484552",.014)
        for s in (-1,1):
            box(-1.21,1.203,s*.884,1.96,.27,.15,paint,.042)
            box(-1.21,1.35,s*.884,1.96,.044,.155,chrome,.014)
        box(-2.127,1.177,0,.137,.318,1.77,paint,.035)
        box(-2.205,1.24,0,.051,.103,.38,iron,.012)
    else:
        for i in [-1,1]:
            box(x,top+.042,i*.16,roof-.114,.022,.21,cream,.014)
            box(1.47,1.119,i*.16,.867,.023,.21,cream,.01)
    for s in (-1,1):
        for t in (-1,1):
            loft([rounded(x+t*width/2,y,s*z,.119,.105,.025)
                  for width,y,z in [(w-.18,1.098,.829),(roof-.115,top-.065,.714)]],paint)
            ax = 1.39*t
            r = .469 if pickup else .42
            wheel(ax,r,s*.928,r,.269,rubber)
            wheel(ax,r,s*1.064,.294,.055,chrome)
            wheel(ax,r,s*1.10,.241,.04,iron)
            wheel(ax,r,s*1.126,.115,.04,"918e8e")
            for j in range(6):
                a = j*tau/6
                wheel(ax+.181*cos(a),r+.181*sin(a),s*1.128,.042,.032,chrome)
            box(ax,.894,s*.955,1.14,.11,.144,paint,.045)
        if not pickup:
            loft([rounded(x,h,s*z,.11,.083,.01)
                  for h,z in [(1.116,.877),(top-.074,.731)]],iron)
            box(x-.689,1.035,s*.96,.217,.052,.045,chrome,.018)
        box(x+.201,1.035,s*.96,.217,.052,.045,chrome,.018)
        box(x+w/2-.312,1.212,s*1.017,.226,.159,.35,paint,.059)
        box(x+w/2-.423,1.212,s*1.047,.042,.123,.25,chrome,.016)
        box(0,.674,s*.996,1.647,.065,.044,chrome,.015)
        box(s*end,.516,0,.165,.196,1.905,chrome,.065)
        box(s*(end+.069),.51,0,.065,.104,1.72,iron,.032)
        box(s*(end+.116),.549,0,.042,.17,.442,"eab947",.017)
        for i in range(-2,3):
            box(s*(end+.143),.55,i*.073,.018,.092,.032,iron)
        box(-end,.838,s*.704,.106,.281,.344,"Tail",.05)
        wheel(end,.856,s*.677,.208,.114,iron,"x")
        wheel(end+.064,.856,s*.677,.159,.058,"Head", "x")
    box(end+.021,.86,0,.087,.33,.92,iron,.028)
    for k in [-1,0,1]:
        box(end+.081,.854+.085*k,0,.041,.028,.84,chrome)
    mesh(name,True)


def stripe_board():
    box(0,0,0,2.62,.36,.107,cream,.014)
    for side in (-1,1):
        for j in range(-2,3):
            box(j*.522,0,side*.056,.239,.348,.016,"ed471e",.004,-.51)
        for dx in [-1.22,1.22]:
            wheel(dx,0,side*.063,.044,.024,iron)
    mesh("Stripe")


def leg():
    for s in (-1,1):
        loft([rounded(0,y,s*z,.125,.119,.018)
              for y,z in [(.05,.423),(1.52,.034)]],cream)
        box(0,.064,s*.423,.19,.115,.206,iron,.02)
    box(0,.47,0,.075,.075,.681,chrome,.008)
    wheel(0,1.457,0,.124,.18,iron,"x")
    wheel(0,1.457,0,.066,.208,chrome,"x")
    mesh("Support")
    box(0,0,0,.192,.194,.154,iron,.031)
    wheel(0,.125,0,.161,.14,"c3610f")
    wheel(0,.125,0,.125,.158,"Warning")
    mesh("Beacon")


def placard():
    box(0,0,0,1.91,.934,.094,iron,.039)
    box(0,0,0,1.847,.879,.113,cream,.024)
    for side in (-1,1):
        for x in [-.849,.849]:
            wheel(x,0,side*.058,.033,.016,chrome)
    # Bake real lettering into the plate so the sign remains readable from
    # either direction and the text travels with the fragment when it breaks.
    font = bpy.data.curves.new("Detour","FONT")
    font.body = "ROAD\nCLOSED"
    font.align_x = "CENTER"
    font.align_y = "CENTER"
    font.space_line = .79
    font.offset = .019
    font.resolution_u = 4
    obj = bpy.data.objects.new("Letters",font)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.update()
    letters = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    letters.calc_loop_triangles()
    for side in (-1,1):
        start = len(KIT["vertices"])
        for vert in letters.vertices:
            x,y,_ = vert.co
            KIT["vertices"].append((side*x*.396,-side*.062,y*.457))
            KIT["colors"].extend((*KIT["rgb"]("171420"),1))
        for tri in letters.loop_triangles:
            KIT["faces"].append(tuple(start+i for i in tri.vertices))
            KIT["surfaces"].append("Paint")
    bpy.data.objects.remove(obj,do_unlink=True)
    mesh("Placard")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    material("Head","ffe3ae",1.3)
    material("Tail","ff3628",.86)
    material("Warning","ffab1b",2.5)
    car("Orchard","3e9954",False)
    car("Bluebell","3f72ab",False)
    car("Rusty","bd4929",True)
    car("Mulberry","8452ac",True)
    stripe_board()
    leg()
    placard()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/traffic.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
