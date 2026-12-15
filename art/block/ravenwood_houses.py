"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_houses.py"""
from math import atan2, cos, hypot, sin, tau
from pathlib import Path
from random import Random
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft, lantern = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft", "lantern")
)
rng = Random(612)
sides = (-1, 1)
cream, sand, gold = "ffe7bd", "ceae81", "e59c41"
ink, iron, zinc = "211e30", "39384a", "83869a"
wood, oak, pine = "583139", "a56037", "d59851"
teal, mint = "195553", "66d1a2"


def beam(a, b, z, width, depth, color):
    x, y = a
    dx, dy = b[0]-x, b[1]-y
    box(x+dx/2, y+dy/2, z, hypot(dx, dy), width, depth, color, roll=atan2(dy, dx))


def chimney(x, y, z, height):
    box(x,y,z,.81,.19,.82,iron)
    for i in range(height):
        for s in sides:
            dx = s*.163 if i%2 else 0
            dz = 0 if i%2 else s*.163
            box(x+dx,y+i*.177,z+dz,.312 if i%2 else .65,.169,.65 if i%2 else .312,
                rng.choice(["994935","b45339","8b4140","ad6252"]))
    y += height*.177
    box(x,y,z,.81,.18,.81,"b19882")
    box(x,y+.101,z,.49,.044,.49,ink)


def roundel(x,y,z,r,glass):
    for radius,depth,paint in ((r,.12,cream),(.8*r,.15,wood),(.69*r,.18,glass)):
        wheel(x,y,z,radius,depth,paint)
    for a in (0,tau/4):
        box(x,y,z,.052,1.44*r,.211,wood,roll=a)


def pitched(w,d,h,rise,paint,tiles,peak=0,metal=False):
    # Offset ridge for the saltbox; overlapping tiles on both roof planes.
    loft([[(-w/2,z,h),(w/2,z,h),(peak,z,h+rise)] for z in (-d/2,d/2)],paint,"z")
    for s in sides:
        x = s*(w/2+.18)
        slope = atan2(rise,abs(s*w/2-peak))
        run = hypot(s*w/2-peak,rise)+.18/cos(slope)
        angle = -s*slope
        y = h+rise-.5*run*sin(slope)
        box((x+peak)/2,y,0,run+.055,.134,d+.38,ink,roll=angle)
        if metal:
            box((x+peak)/2,y+.081,0,run+.04,.07,d+.39,tiles[0],roll=angle)
            for i in range(-4,5):
                box((x+peak)/2,y+.127,i*d/8,run+.05,.047,.046,tiles[1],roll=angle)
        else:
            rows,cols = round(run/.4),round((d+.38)/.69)
            for row in range(rows):
                t = (row+.5)/rows
                for col in range(cols):
                    z = ((col+.5)/cols-.5)*(d+.38)
                    box(peak+(x-peak)*t,h+rise+.12-t*run*sin(slope),z,
                        run/rows+.045,.076,(d+.38)/cols-.014,rng.choice(tiles),roll=angle+s*.11)
        for end in sides:
            box((x+peak)/2,y,end*(d/2+.211),run+.08,.19,.106,cream,roll=angle)
        box(x,h-.16,0,.123,.16,d+.48,iron)
    box(peak,h+rise+.14,0,.186,.139,d+.516,tiles[-1])


def boarded_window(x,y,z,side=False):
    def part(dx,dy,dz,w,h,d,paint):
        if side:
            box(x+dz,y+dy,z+dx,d,h,w,paint)
        else:
            box(x+dx,y+dy,z+dz,w,h,d,paint)
    part(0,0,0,.94,1.18,.088,sand)
    part(0,0,.056,.78,.997,.062,"263045")
    part(0,0,.109,.047,1,.047,wood)
    part(0,.081,.109,.81,.054,.047,wood)
    part(0,-.597,.062,1.075,.114,.21,cream)
    if side:
        for i in (-1,1):
            part(0,i*.22,.158,1.05,.159,.061,oak)
            for s in sides:
                part(s*.421,i*.22,.199,.051,.056,.019,iron)
    else:
        for s in sides:
            part(.58*s,0,0,.188,1.16,.088,wood)
            for i in range(5):
                part(.58*s,.2*i-.4,.063,.17,.123,.046,oak)
        box(x,y,z+.158,1.24,.185,.083,pine,roll=.41)
        for s in sides:
            box(x+s*.424,y+s*.184,z+.208,.05,.05,.021,iron)


def boarded(name,paint,accent,variant):
    box(0,.163,0,3.98,.326,3.3,iron)
    box(0,1.41,0,3.88,2.25,3.14,accent)
    for i in range(10):
        y = .4+i*.223
        for s in sides:
            box(0,y,s*1.584,3.9,.2,.073,paint)
            box(s*1.951,y,0,.062,.2,3.17,paint)
    for s in sides:
        for t in sides:
            box(s*1.928,1.42,t*1.579,.144,2.31,.148,sand)
        for x in (-1.167,1.167):
            if s>0:
                boarded_window(x,1.421,1.652)
            else:
                box(x,1.42,-1.638,.94,1.184,.083,ink)
                box(x,1.42,-1.705,1.27,.152,.076,pine,roll=x*.268)
        for z in (-.72,.72):
            if s==1:
                boarded_window(2,1.39,z,True)
            else:
                box(-1.986,1.38,z,.106,1.07,.84,ink)
                for i in sides:
                    box(-2.056,1.38+i*.22,z,.073,.154,1,[oak,wood,pine][variant])
    box(0,1.141,1.64,1.186,2.286,.106,sand)
    box(0,1.079,1.731,.99,2.158,.119,wood)
    for i in range(-2,3):
        box(.185*i,1.066,1.8,.167,2.106,.037,accent)
    box(0,1.69,1.838,.716,.53,.051,ink)
    for i in (-1,0,1):
        box(.185*i,1.69,1.89,.034,.539,.044,zinc)
    for s in sides:
        box(0,1.12,1.919+s*.038,1.84,.207,.078,oak if s<0 else pine,roll=s*.626)
        for t in sides:
            box(t*.591,1.12+s*t*.429,1.969+s*.038,.06,.06,.03,iron)
    box(0,.071,1.756,1.5,.143,.452,"83747b")
    box(0,2.366,1.699,1.56,.126,.52,iron)
    if variant==1:
        # A low hipped roof, brick stack and a crooked television aerial.
        for i in range(6):
            w,d = 4.38-.41*i,3.74-.536*i
            loft([rounded(0,2.54+i*.209,0,w,d,.065),
                  rounded(0,2.81+i*.209,0,w-.49,d-.64,.041)],
                 ["6d4543","924a3a","794137"][i%3])
        box(0,3.874,0,1.96,.14,.578,iron)
        chimney(-1.28,3.05,-.54,8)
        spindle(.71,3.7,0,[(0,.033),(1.344,.033)],iron,6)
        for i in range(3):
            box(.71,4.52+i*.221,0,.703+i*.21,.043,.048,zinc,roll=-.173)
    else:
        peak = -.693 if variant else 0
        tiles = ["3e4a60","4e5e75","576779"] if not variant else ["2b5457","396568","3e7373"]
        pitched(4,3.26,2.58,1.47,accent,tiles,peak)
        roundel(peak*.75,3.081,1.711,.372,ink)
        chimney(1.25 if variant else -1.32,3.018,-.68,8)
        for s in sides:
            box(0,2.57,s*1.669,4.03,.168,.135,sand)
            beam((s*1.36,2.63),(s*.837,2.96),1.68,.083,.086,sand)
    # Ivy hangs from the eaves; leave windows dark so these never read as refuges.
    for i in range(12):
        y = 2.45-i*.143
        x = (1 if variant else -1)*(1.855+.063*sin(i))
        spindle(x,y,1.739,[(-.126,.04),(0,.149),(.104,.062)],
                ["476540","6c893c","37604b"][i%3],5)
    mesh(name)


def beacon(x,y,z,side=0):
    # A lit house glyph inside a dark, shield-shaped plaque.
    def face(dx,dy,dz,w,h,d,paint,tilt=0):
        if side:
            box(x+side*dz,y+dy,z+dx,d,h,w,paint)
        else:
            box(x+dx,y+dy,z+dz,w,h,d,paint,roll=tilt)
    face(0,0,0,.79,.69,.083,mint)
    face(0,0,.045,.71,.606,.047,ink)
    if side:
        for w,h in ((.481,.131),(.128,.476)):
            face(0,0,.083,w,h,.036,"Beacon")
    else:
        for s in sides:
            face(s*.132,.122,.079,.369,.086,.041,"Beacon",-s*.653)
            face(s*.145,-.079,.077,.101,.21,.043,"Beacon")
        face(0,.01,.077,.369,.09,.04,"Beacon")


def refuge():
    box(0,.149,0,2.994,.298,2.99,iron)
    box(0,1.437,0,2.89,2.293,2.82,"103536")
    for s in sides:
        for i in range(10):
            y = .397+i*.231
            box(0,y,s*1.427,2.897,.203,.07,teal)
            box(s*1.451,y,0,.071,.203,2.895,teal)
        for t in sides:
            box(s*1.408,1.416,t*1.392,.185,2.396,.192,mint)
            for y in (.39,2.41):
                box(s*1.408,y,t*1.392,.204,.186,.215,iron)
        # Barred amber sidelights on the entry and both side walls.
        x = s*1.014
        box(x,1.471,1.483,.57,1.03,.099,cream)
        box(x,1.471,1.553,.436,.877,.058,"Window")
        for i in (-1,0,1):
            box(x,1.471+i*.251,1.591,.523,.048,.05,iron)
        box(x,1.471,1.607,.052,.917,.051,iron)
        box(s*1.502,1.465,-.53,.08,.91,1.04,sand)
        box(s*1.551,1.465,-.53,.027,.79,.95,"Window")
        for i in (-1,0,1):
            box(s*1.588,1.465,-.53+i*.323,.052,.862,.055,iron)
        box(s*1.588,1.465,-.53,.049,.063,1.0,iron)
        beacon(s*1.52,1.597,.655,s)
        box(x,.668,1.482,.55,.31,.081,iron)
        for i in range(3):
            box(x,.561+i*.102,1.538,.453,.037,.052,zinc)
    box(0,1.123,1.489,1.301,2.207,.128,mint)
    box(0,1.112,1.57,1.115,2.151,.089,ink)
    box(0,1.111,1.636,.996,2.042,.09,"925035")
    for i in range(-2,3):
        box(i*.191,1.132,1.691,.173,1.944,.03,"ce8247")
    for y in (.31,1.1,1.93):
        box(0,y,1.734,1.024,.152,.073,iron)
        for s in sides:
            wheel(s*.415,y,1.783,.041,.039,sand)
    box(0,1.584,1.742,.546,.285,.089,ink)
    box(0,1.584,1.791,.431,.073,.022,"Beacon")
    wheel(.324,1.102,1.854,.089,.147,gold)
    box(0,.061,1.657,1.54,.126,.461,zinc)
    box(0,2.273,1.653,2.94,.127,.475,iron)
    box(0,2.274,1.897,2.86,.057,.032,"Beacon")
    pitched(2.98,2.98,2.594,.963,teal,["204653","578485"],metal=True)
    beacon(0,2.929,1.607)
    for s in sides:
        spindle(s*1.187,2.414,1.625,[(0,.089),(.203,.089)],"Beacon",8)
        spindle(s*1.187,2.605,1.625,[(0,.103),(.067,.093)],iron,8)
    # Off-grid power and short-wave aerial.
    for i in range(2):
        x = .5+i*.616
        y = 3.8-x*.646
        box(x,y,-.217,.724,.089,1.908,zinc,roll=-.574)
        for k in range(5):
            box(x+.037,y+.057,-.957+k*.37,.679,.033,.345,"253967",roll=-.574)
    spindle(-.925,2.877,-.994,[(0,.059),(1.49,.033)],iron,7)
    for i in range(3):
        box(-.925,3.8+i*.216,-.994,.832-i*.174,.041,.048,zinc)
    spindle(-.925,4.36,-.994,[(0,.064),(.109,.046)],"Beacon",7)
    # Rear marker is legible from the opposite street.
    box(0,1.623,-1.487,1.114,.95,.1,iron)
    for w,h in ((.694,.176),(.176,.697)):
        box(0,1.623,-1.559,w,h,.045,"Beacon")
    mesh("RefugeCabin")


def home():
    # The origin sits on the existing roof pivot, 2.88 m above the room.
    pitched(10.27,8.205,.109,2.223,"337373",["823943","a74c42","b75c47","96403e"])
    chimney(3.21,.835,-2.015,10)
    for s in sides:
        z = s*4.186
        roundel(0,1.073,z,.567,"Window")
        box(0,.139,z,10.36,.181,.17,cream)
        for i in sides:
            beam((i*.76,1.09),(i*2.47,1.09),z,.094,.127,cream)
            beam((i*3.449,.15),(i*2.425,1.109),z,.107,.116,cream)
            box(i*4.91,-1.37,s*4.15,.18,2.824,.149,cream)
        # A shallow portico, clear of the working doors and breakable window.
        box(0,-.116,s*4.596,3.31,.167,1.051,iron)
        for i in range(11):
            box((i-5)*.291,.007,s*4.63,.285,.096,1.059,"ad503e" if i%2 else "c26a4d")
        for i in sides:
            x = i*1.293
            box(x,-1.42,s*4.843,.132,2.831,.128,cream)
            for y in (-2.621,-.317):
                box(x,y,s*4.843,.254,.414,.254,wood)
            beam((x,-.877),(i*.648,-.179),s*4.837,.103,.119,sand)
        lantern(-1.3,-.964,s*5.074,.777)
        # Fixed decorative windows only on solid sections of the facade.
        for x in ([3.092] if s==1 else [-3.092,3.092]):
            box(x,-1.323,z,1.84,1.59,.131,cream)
            box(x,-1.323,z+s*.082,1.651,1.401,.048,"304558")
            box(x,-1.323,z+s*.139,.083,1.434,.067,cream)
            box(x,-1.323,z+s*.139,1.66,.08,.067,cream)
            box(x,-2.139,z+s*.073,2.062,.129,.309,sand)
            for i in sides:
                box(x+i*1.149,-1.323,z,.382,1.58,.133,wood)
                for k in range(7):
                    box(x+i*1.149,-1.95+k*.211,z+s*.091,.326,.124,.058,"a64b46")
            box(x,-2.22,z+s*.263,1.688,.32,.386,oak)
            for i in range(7):
                px = x-.702+.236*i
                spindle(px,-2.08,z+s*.27,[(0,.149),(.178,.117)],"448247",7)
                spindle(px,-1.92,z+s*.27,[(0,.046),(.058,.136),(.167,.077)],
                        "ffbf49" if i%2 else "ee4560",7)
    mesh("GrannyRoof")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Window","ffb756",1.24)
    material("Lantern","ffb648",2.65)
    material("Beacon","44ffa2",3.9)
    refuge()
    boarded("BoardedAsh","74869a","495062",0)
    boarded("BoardedBrick","b26654","733f3a",1)
    boarded("BoardedWillow","72875f","3b5f51",2)
    home()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_houses.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
