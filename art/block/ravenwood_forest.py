"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_forest.py"""
from math import cos, sin, tau
from pathlib import Path
from random import Random
from runpy import run_path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, mesh, material, loft, lantern = (
    kit[k] for k in ("box", "spindle", "mesh", "material", "loft", "lantern")
)
rng = Random(134)
bark, wood, honey, cream = "503339", "8e5335", "f9be54", "ffe6b4"
night, shale, granite, moss = "292036", "56516a", "968589", "78943e"
sides = (-1, 1)


def rod(a, b, r, color, taper=1):
    a, b = Vector(a), Vector(b)
    axis = (b-a).normalized()
    u = axis.orthogonal().normalized()*r
    v = axis.cross(u)
    ring = [u*cos(tau*i/6)+v*sin(tau*i/6) for i in range(6)]
    loft([[a+d for d in ring],[b+d*taper for d in ring]],color)


def crown(x,y,z,w,h,d,palette):
    # Offset, uneven rings break up the facets of a clump of leaves or stone.
    angle = rng.random()*tau
    rings = []
    for dy,r,dx in [(-.82,.47,0),(-.22,1,-.04),(.49,.81,.07),(.93,.27,.12)]:
        ring = []
        for i in range(7):
            a = angle+tau*i/7
            k = r*rng.uniform(.82,1.16)
            ring.append((x+w*(dx+k*cos(a)),y+h*(dy+rng.uniform(-.11,.11)),z+d*k*sin(a)))
        rings.append(ring)
        angle += .17
    loft(rings,palette)


def conifer(name,levels,colors):
    spindle(0,0,0,[(0,.33),(.68,.227),(2.14,.161),(levels[-1][0]+.44,.05)],
            [bark,"ab6944",wood,bark],9)
    # Whorls of folded, pointed boughs, with exposed timber between tiers.
    for j,(y,w,h) in enumerate(levels):
        angle = j*2.4
        low,mid,tip = colors[j:j+3]
        spindle(0,y,0,[(-.12,w*.48),(.18,w*.69),(h,.026)],[low,mid,tip],8)
        for i in range(7):
            a = angle+i*tau/7
            u,v = cos(a),sin(a)
            reach = w*rng.uniform(.86,1.1)
            drop = rng.uniform(-.24,.04)
            if j==0:
                rod((0,y+.19,0),(.72*reach*u,y+drop,.72*reach*v),.072,wood,.21)
            rings = []
            for t,dy,r in [(.09,.65,.1),(.48,.27,.36),(.82,.09,.24),(1,.05,.024)]:
                rings.append([(u*t*reach-v*s*w*r,y+h*(dy+b*r)+drop*t,v*t*reach+u*s*w*r)
                              for s,b in [(0,-.55),(1,0),(.14,.89),(-1,0)]])
            loft(rings,[mid,low if i%3==0 else mid,mid,tip])
    mesh(name)


def aspen():
    # A forked birch-white trunk, dark scars, then individual copper leaf masses.
    spindle(0,0,0,[(0,.297),(.64,.218),(2.45,.156),(3.86,.078)],
            [wood,"ffdb9a","fff2c2","d38758"],8)
    for i in range(7):
        a = i*2.4
        x,z = cos(a),sin(a)
        y = 2.45+i*.213
        box(x*.177,.68+i*.234,z*.171,.133,.067,.137,bark,roll=.1*sin(a))
        rod((0,y-.98,0),(.68*x,y-.46,.68*z),.128,"f0bf8c",.62)
        rod((.68*x,y-.46,.68*z),(.93*x,y,.93*z),.084,wood,.58)
        crown(.89*x,y+.26,.89*z,.76,.81,.74,["8b3439","d54423","f98019","ffc434"])
        crown(1.23*x,y-.04,1.23*z,.45,.43,.44,["a43425","d65726","ff9822","ffce58"])
    crown(0,4.07,0,.98,1.05,.94,["992e22","e45321","ffa425","ffdd61"])
    mesh("ForestAspen")


def roots():
    spindle(0,0,0,[(0,.87),(.105,.69),(.2,.48)],["322f31","625036","79943d"],9)
    for i in range(6):
        a = tau*i/6
        u,v = cos(a),sin(a)
        rod((.16*u,.45,.16*v),(.73*u,.064,.73*v),.153,wood,.42)
        crown(.71*cos(a+.4),.087,.71*sin(a+.4),.21,.19,.23,[shale,shale,granite,"bcc079"])
    for x,z,r in [(-.36,.63,.162),(-.19,.76,.108),(.54,-.48,.134)]:
        spindle(x,.08,z,[(0,r*.44),(r*1.67,r*.24)],cream,6)
        spindle(x,.08,z,[(r*1.26,r*.75),(r*1.51,r),(r*2.21,r*.47)],
                ["ffce6b","da3327","ff5834"],8)
        for i in range(3):
            a = tau*i/3
            spindle(x+.64*r*cos(a),.08+r*1.95,z+.64*r*sin(a),[(0,r*.16),(.013,r*.11)],cream,5)
    mesh("ForestRoots")


def bracken():
    for i in range(9):
        a = i*2.4
        u,v = cos(a),sin(a)
        h = rng.uniform(.26,.64)
        w = .97-h*.82
        rings = []
        for t,y,b in [(0,0,.016),(.34,.75,.084),(.69,1,.145),(1,.74,.007)]:
            rings.append([(u*t*w-v*s*b,y*h+k*b,v*t*w+u*s*b)
                          for s,k in [(0,-.11),(1,.32),(0,.12),(-1,.32)]])
        loft(rings,["174636","3d8338","91c73d" if i%2 else "63b340","d3dc57"])
    for i in range(4):
        x,z = rng.uniform(-.25,.25),rng.uniform(-.21,.21)
        h = rng.uniform(.43,.64)
        rod((0,0,0),(x,h,z),.014,moss)
        spindle(x,h,z,[(-.08,.026),(0,.062),(.13,.009)],["863786","d365b7","ffc3e9"],6)
    mesh("ForestBracken")


def camp():
    # Open-fronted ridge tent with a sewn rain fly, crossed spars and roll-up door.
    box(0,.084,0,1.31,.127,.82,"273347",.042)
    loft([[(-.67,z,.12),(.67,z,.12),(0,z,1.54)] for z in (-.43,-.39)],"713641","z")
    for s in sides:
        for z in (-.424,.434):
            rod((.71*s,.05,z),(-.08*s,1.68,z),.037,honey)
        for z,d,col in [(0,.86,"df5323"),(-.32,.066,honey),(.35,.076,honey)]:
            loft([[(s*x,t,y) for x,y in [(0,1.575),(.3,.882),(.749,.078),(.689,.08),
                                           (.247,.861),(0,1.474)]]
                  for t in (z-d/2,z+d/2)],col,"z")
        rod((s*.024,1.52,.46),(s*.569,.379,.46),.062,"ff9636",1.3)
        rod((.485*s,.559,.46),(.52*s,.483,.46),.089,cream)
        box(s*.74,.08,0,.079,.114,.94,"843348")
    rod((0,1.564,-.51),(0,1.564,.54),.048,bark)
    rod((.6,0,.49),(.6,1,.49),.034,bark)
    lantern(.6,.69,.49,.5)
    mesh("CampShelter")

    # The complete field pack can disappear without taking its shelter with it.
    box(-.042,.413,.136,.584,.586,.464,"128984",.093)
    box(-.042,.594,.347,.573,.195,.112,"53c2a9",.041)
    box(-.042,.339,.379,.392,.218,.113,"244b58",.036)
    for s in sides:
        x = -.042+s*.158
        box(x,.502,.421,.058,.364,.038,bark)
        box(x,.515,.447,.084,.093,.027,honey)
        box(x,.518,.463,.046,.048,.013,night)
    spindle(-.042,.749,.198,[(-.329,.1),(-.31,.128),(.31,.128),(.329,.1)],honey,10,"x")
    for s in sides:
        spindle(-.042+s*.152,.749,.198,[(-.031,.134),(.031,.134)],bark,10,"x")
    spindle(.356,.138,.292,[(0,.096),(.246,.102),(.29,.048)],"9adad9",8)
    spindle(.356,.417,.292,[(0,.056),(.062,.056)],night,8)
    mesh("CampGear")


def trail():
    # A single winding strip leads north off the bridge and widens at the tent.
    strip = []
    for i in range(33):
        z = (i-16)*.486
        x = .46*sin(z*.94)-.18
        r = 1.03+.16*sin(i*1.83)+1.2*max(0,1-abs(z-.31)/2.7)
        strip.append([(x-r,-.019,z),(x+r,-.019,z),(x+r,.006,z),(x-r,.006,z)])
        for j in range(5):
            side = rng.choice(sides)
            t = x+side*r*rng.uniform(.42,1.08)
            spindle(t,.007,z+rng.uniform(-.12,.12),[(0,.09),(.027,rng.uniform(.039,.086))],
                    rng.choice(["c48954","8c593e","d69a58"]),5)
    loft(strip,["926343" if i%4 else "ac7346" for i in range(len(strip))])

    # The last embers of an old campfire and a woven ground mat.
    x,z = -1.43,1.36
    spindle(x,.015,z,[(0,.554),(.041,.496)],night,11)
    for i in range(10):
        a = tau*i/10
        crown(x+.529*cos(a),.109,z+.529*sin(a),.181,.147,.179,[night,shale,granite,"c1ada5"])
        spindle(x+.27*cos(a),.06,z+.265*sin(a),[(0,.043),(.03,.033)],"Ember",6)
    for s in sides:
        rod((x-.3,.115,z-.23*s),(x+.316,.153,z+.214*s),.079,bark)
        rod((x-.24,.209,z+.18*s),(x+.247,.193,z+.18*s),.071,"402933")
    box(1.34,.017,1.78,1.07,.024,1.78,"9b3341")
    for s in sides:
        for j,c in enumerate([cream,honey,"197378",cream]):
            box(1.34,.033,1.78+s*(.807-.084*j),1.061,.012,.066,c)
        for j in range(11):
            box(.888+j*.09,.018,1.78+s*.944,.053,.024,.122,cream)
    for i in range(138):
        x,z = rng.uniform(-6.34,6.34),rng.uniform(-7.6,7.6)
        a = rng.random()*tau
        u,v = cos(a),sin(a)
        loft([[(x+u*t-v*k,h,z+v*t+u*k) for t,k in [(-.12,0),(0,.067),(.16,0),(0,-.067)]]
              for h in (.009,.019)],rng.choice(["c86322","e19626","a03827",moss]))
    mesh("ForestTrail")


def cache():
    # Hinged trail chest. The straps stay behind when the pack is collected.
    box(0,.348,0,1.216,.651,.746,bark,.043)
    for j in range(3):
        box(0,.159+j*.212,.373,1.19,.175,.057,wood)
    for x in sides:
        box(.429*x,.354,0,.088,.717,.816,shale)
        for y in (.112,.593):
            box(.429*x,y,.423,.059,.059,.027,cream)
    box(0,.365,.429,.186,.235,.056,honey)
    mesh("TrailChest")
    box(0,.964,0,.849,.542,.589,"256d58",.076)
    box(0,.933,.319,.526,.353,.128,"3b9778",.048)
    spindle(0,1.306,-.031,[(-.529,.154),(.529,.154)],"ee7131",12,"x")
    for x in sides:
        box(x*.307,1.013,-.009,.079,.631,.644,night)
        spindle(x*.307,1.306,-.031,[(-.044,.167),(.044,.167)],night,12,"x")
        box(x*.307,.971,.329,.122,.127,.057,honey)
    lantern(.496,.953,.236,.53)
    mesh("TrailPack")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Lantern","ffb349",4.0)
    material("Ember","ff5d21",2.5)
    conifer("ForestSpruce",[(1.55,1.51,1.63),(2.44,1.31,1.59),(3.27,1.02,1.47),
                            (4.11,.78,1.2),(4.77,.53,1.14)],
            ["123642","135153","197062","2b8a6c","46a475","7dbf69","bbd975"])
    conifer("ForestCedar",[(1.36,1.37,1.55),(2.21,1.48,1.34),(2.97,1.14,1.41),(3.62,.73,1.38)],
            ["1c3845","21574b","357044","699941","97b943","d4df68"])
    aspen()
    roots()
    bracken()
    camp()
    trail()
    cache()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_forest.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
