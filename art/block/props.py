"""Blender MCP builder for movable street props, signals and park equipment."""
from itertools import combinations
from math import atan2, cos, sin, sqrt, tau
from pathlib import Path
from runpy import run_path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
iron, trim, gold, red = "292a39", "a6abb0", "f7b330", "e54337"


def cone():
    box(0,.044,0,.69,.088,.69,"412831",.039)
    box(0,.104,0,.66,.066,.66,"ff5212",.038)
    spindle(0,0,0,[(.113,.292),(.153,.288),(.19,.254),(.387,.201)],"ff5011",24)
    spindle(0,0,0,[(.387,.201),(.575,.15)],"fff8df",24)
    spindle(0,0,0,[(.575,.15),(.847,.076),(.869,.07)],"ff5818",24)
    spindle(0,0,0,[(.867,.05),(.872,.05)],"53242a",16)
    mesh("Cone",True)


def football():
    # Truncate the icosahedron: a dark pentagon at each vertex and a cream
    # hexagon on each face. Slightly domed panels keep the seams in the mesh.
    phi = (1+sqrt(5))/2
    corners = [Vector(v) for i in (-1,1) for j in (-phi,phi)
               for v in [(0,i,j),(i,j,0),(j,0,i)]]
    edges = [(a,b) for a in range(12) for b in range(12)
             if abs((corners[a]-corners[b]).length-2)<.01]
    tips = {(a,b):(corners[a]*2+corners[b]).normalized() for a,b in edges}

    def panel(points, color):
        axis = sum(points,Vector((0,0,0))).normalized()
        u = axis.cross(Vector((.45,.71,.24))).normalized()
        v = axis.cross(u)
        points.sort(key=lambda p:atan2(p.dot(v),p.dot(u)))
        rings = []
        for radius, inset in [(.287,0),(.297,.055),(.319,.51),(.324,.83)]:
            rings.append([tuple(p.lerp(axis,inset).normalized()*radius) for p in points])
        loft(rings,["33313a",color,color,color])

    for i in range(12):
        panel([p for (a,b),p in tips.items() if a==i],"191829")
    for a,b,c in combinations(range(12),3):
        triangle = [(a,b),(b,c),(c,a)]
        if all(e in tips for e in triangle):
            panel([tips[j] for i in triangle for j in (i,i[::-1])],"fff9e8")
    mesh("Football")


def lights():
    spindle(0,0,0,[(0,.209),(.22,.172),(.28,.11),(3.36,.087)],iron)
    spindle(0,0,0,[(.19,.176),(.235,.176)],trim)
    spindle(0,0,0,[(2.82,.111),(2.93,.111)],gold)
    # The curved top reaches out from the sidewalk above one lane.
    points = [(0,3.32),(.03,3.55),(.12,3.71),(.28,3.83),(.49,3.88),(2.12,3.88)]
    rings = []
    for i,(x,y) in enumerate(points):
        dx = points[min(i+1,5)][0]-points[max(i-1,0)][0]
        dy = points[min(i+1,5)][1]-points[max(i-1,0)][1]
        a = atan2(dy,dx)
        rings.append([(x-.081*sin(a)*cos(j*tau/10),y+.081*cos(a)*cos(j*tau/10),
                       .081*sin(j*tau/10)) for j in range(10)])
    loft(rings,iron)
    box(2.04,3.78,0,.16,.29,.16,iron,.018)
    box(2.04,3.044,0,.664,1.489,.232,gold,.069)
    box(2.04,3.044,.049,.59,1.413,.268,iron,.052)
    for i,color in enumerate(["511c25","534122","143f37"]):
        y = 3.48-.43*i
        wheel(2.04,y,.189,.207,.106,"11111c")
        wheel(2.04,y,.246,.152,.04,color)
        box(2.04,y+.194,.24,.422,.052,.247,iron,.021)
    mesh("SignalPole")
    wheel(0,0,0,.149,.046,"ffffff")
    mesh("LitLens")


def playground():
    for side in (-1,1):
        for s in (-1,1):
            x = side*1.83
            loft([rounded(x,y,s*z,.149,.149,.075) for y,z in
                  [(0,.968),(2.94,.014)]],gold)
            spindle(x,0,s*.947,[(0,.163),(.166,.128)],red)
        spindle(x,.956,0,[(-.649,.058),(.649,.058)],red,10,"z")
        wheel(x,2.95,0,.183,.254,red,"x")
        wheel(x+side*.126,2.95,0,.091,.042,trim,"x")
    spindle(0,2.95,0,[(-1.95,.104),(1.95,.104)],gold,16,"x")
    for x in [-1.25,-.449,.449,1.25]:
        wheel(x,2.95,0,.126,.133,iron,"x")
    mesh("SwingFrame",True)
    # Local origin on the top rail: both chains pivot with the seat.
    for s in (-1,1):
        x = .4*s
        spindle(x,0,0,[(-2.28,.024),(0,.024)],"555165",8)
        for j in range(16):
            spindle(x,-.1-.136*j,0,[(-.03,.034),(.03,.034)],trim,6)
        wheel(x,-2.27,0,.083,.061,iron,"x")
    box(0,-2.315,0,.972,.154,.501,red,.062)
    box(0,-2.244,0,.73,.027,.41,"ff8651",.013)
    mesh("SwingSeat",True)


def street_lamp():
    silver = "bdc6cc"
    spindle(0,0,0,[(0,.25),(.24,.25),(.32,.204),(.36,.138),(.49,.12),
                   (3.99,.084),(4.1,.084)],silver,12)
    for h,r in [(.09,.259),(.39,.154),(3.58,.099)]:
        spindle(0,h,0,[(0,r),(.055,r)],"656977")
    loft([rounded(0,h,z,.129,.15,.057) for h,z in
          [(3.67,0),(3.96,.21),(4.31,1.42),(4.32,1.83)]],silver)
    loft([rounded(0,h,z,w,d,.18) for h,z,w,d in
          [(4.28,1.86,.51,1.02),(4.38,1.86,.52,1.04),(4.48,1.89,.32,.76)]],silver)
    loft([rounded(0,h,1.89,w,d,.18) for h,w,d in
          [(4.158,.23,.57),(4.202,.38,.76),(4.284,.44,.87)]],"StreetGlow")
    mesh("StreetLamp")


def power_line():
    # Keep both cables in one mesh; scale a span along local X between poles.
    spindle(0,0,0,[(0,.173),(5.63,.151),(5.66,.139)],"684734",14)
    for j in range(7):
        a = tau*j/7
        box(.158*cos(a),2.44,.158*sin(a),.019,4.52,.019,"55382c")
    for h in [.26,1.04,4.72,5.25]:
        spindle(0,h,0,[(0,.176),(.056,.176)],"383139")
    spindle(0,5.661,0,[(0,.136),(.006,.136)],"ae8766",14)
    for i in range(4):
        spindle(0,5.67+i*.004,0,[(0,.116-i*.027),(.003,.116-i*.027)],
                "765140" if i%2==0 else "ae8766",14)
    steel = "415675"
    box(0,5.35,0,.24,.155,2.38,steel,.023)
    for s in [-1,1]:
        loft([rounded(.085,y,z*s,.07,.092,.008) for y,z in
              [(4.734,.11),(5.32,.81)]],steel)
        wheel(.122,4.823,.17*s,.048,.062,trim,"x")
        box(0,5.432,1.06*s,.106,.017,.127,iron,.008)
        spindle(0,5.425,.75*s,[(0,.092),(.06,.12),(.1,.088),(.14,.141),
                (.187,.141),(.211,.108)],"199c95",8)
    mesh("LinePole")
    for s in [-1,1]:
        rings = []
        for j in range(25):
            t = j/24
            y = 5.532 - (.59+s*.052)*4*t*(1-t)
            rings.append([(14*t,y+.022*cos(a*tau/6),s*.75+.022*sin(a*tau/6))
                          for a in range(6)])
        loft(rings,"171520")
    mesh("PowerSpan")


def sidewalk():
    spindle(0,0,0,[(0,.122),(.17,.122),(.22,.067),(2.32,.062)],trim,8)
    for z,r,c in [(0,.628,"a12b26"),(.058,.609,"fff3cc"),(.071,.552,"e33026")]:
        loft([[(r*cos((j+.5)*tau/8),d,r*sin((j+.5)*tau/8)) for j in range(8)]
              for d in [z-.025,z+.025]],c,"z",center=(0,2.16,.093))
    mesh("StopSign")
    spindle(0,0,0,[(0,.124),(.17,.124),(.22,.063),(2.3,.063)],"414153",10)
    for z,size,color in [(.075,1.135,"f6b520"),(.111,1.05,"28202a"),(.143,.952,"f6b520")]:
        box(0,2.14,z,size,size,.049,color,.038,tau/8)
    arrow = [(-.21,-.37),(-.21,.12),(.068,.12),(.068,.286),(.429,.027),
             (.068,-.221),(.068,-.057),(-.036,-.057),(-.036,-.37)]
    loft([[(x,d,y) for x,y in arrow] for d in [.166,.19]],"211e29","z",center=(0,2.14,0))
    mesh("BendSign")
    spindle(0,0,0,[(0,.12),(.16,.12),(.23,.065),(2.25,.065)],trim,10)
    spindle(0,2.14,0,[(.063,.59),(.14,.59)],"db262b",32,"z")
    spindle(0,2.14,0,[(.14,.493),(.151,.493)],"fff5de",32,"z")
    box(-.147,2.14,.166,.119,.685,.039,iron)
    wheel(.038,2.267,.166,.22,.036,iron)
    wheel(.038,2.267,.188,.107,.026,"fff5de")
    box(0,2.14,.209,.118,1.071,.024,"db262b",.009,tau/8)
    mesh("NoParking")
    spindle(0,0,0,[(0,.201),(.047,.212),(.093,.152)],iron,12)
    spindle(0,.09,0,[(0,.111),(.062,.12),(.148,.08)],"HazardGlow",12)
    mesh("Flasher")


def shopping_cart():
    blue, rim, dark = "285bb3", "487fd2", "193773"
    steel, chrome = "69798f", "b3c2d1"
    # Open, tapered basket. The wires are actual geometry, not an alpha texture.
    for s in [-1,1]:
        for i in range(-5,6):
            loft([rounded(s*x,h,i*z,.036,.038,0) for x,h,z in
                  [(.416,.606,.112),(.496,1.30,.132)]],blue)
        for i in range(-3,4):
            loft([rounded(x*i,h,s*z,.038,.036,0) for x,h,z in
                  [(.105,.606,.565),(.124,1.30,.666)]],blue)
        for t in [-1,1]:
            loft([rounded(s*x,h,t*z,.072,.076,.02) for x,h,z in
                  [(.416,.59,.56),(.496,1.312,.666)]],dark)
        for i in range(6):
            u = i/5
            x, z, y = .416+.08*u, .56+.106*u, .61+.138*i
            thick = .077 if i in (0,5) else .032
            color = rim if i==5 else blue
            box(s*x,y,0,thick,thick,z*2+.047,color,.012)
            box(0,y,s*z,x*2+.045,thick,thick,color,.012)
        # Tubular base, connecting struts, raised handle and lower parcel rack.
        box(.37*s,.32,0,.076,.081,1.26,chrome,.03)
        box(0,.32,.54*s,.76,.072,.071,steel,.026)
        loft([rounded(s*x,h,z,.078,.073,.021) for x,h,z in
              [(.37,.32,-.53),(.455,1.30,-.69),(.46,1.405,-.839)]],chrome)
        loft([rounded(s*.37,h,z,.069,.069,.019) for h,z in
              [(.32,-.42),(.6,.483)]],steel)
        box(.46*s,1.386,-.826,.11,.103,.155,dark,.034)
        for t in [-1,1]:
            wheel(s*.37,.28,t*.54,.078,.075,steel,"y")
    for i in range(-3,4):
        box(.094*i,.332,0,.029,.029,1.08,steel)
    box(0,.602,0,.856,.055,1.16,dark,.02)
    for i in range(-4,5):
        box(0,.637,i*.119,.817,.018,.024,blue)
    box(0,1.035,-.503,.797,.047,.29,dark,.014)
    for i in range(-3,4):
        box(i*.106,1.141,-.35,.025,.243,.027,chrome)
    box(0,1.262,-.35,.806,.036,.037,chrome,.011)
    wheel(0,1.405,-.85,.061,.984,rim,"x")
    wheel(0,1.405,-.85,.066,.74,"e44832","x")
    mesh("ShoppingCart",True)

    # Fork pivot above the axle; the wheel spins independently of steering.
    for s in [-1,1]:
        box(.069*s,-.052,-.026,.028,.152,.073,chrome,.01)
    box(0,-.005,0,.16,.048,.118,steel,.013)
    mesh("CartFork")
    wheel(0,0,0,.126,.101,"232438","x")
    for s in [-1,1]:
        wheel(s*.051,0,0,.078,.016,steel,"x")
        wheel(s*.084,0,0,.036,.019,chrome,"x")
        wheel(s*.061,.046,0,.015,.008,chrome,"x")
    mesh("CartWheel")


def rubbish():
    green = "347654"
    # Fold the rim back down inside so the tipped bin has a dark hollow mouth.
    loft([rounded(0,h,0,w,d,.069) for h,w,d in
          [(.12,.76,.634),(1.12,.921,.829),(1.12,1.01,.909),(1.2,1.01,.909),
           (1.2,.854,.768),(.22,.685,.546)]],
         [green,green,"193d37","276648","194336","0c1e22"])
    for s in [-1,1]:
        wheel(.374*s,.144,-.253,.145,.12,iron,"x")
        wheel(.435*s,.144,-.253,.064,.03,trim,"x")
        box(s*.32,.692,.379,.042,.91,.068,"2d6549",.014)
    box(0,1.046,.428,.44,.077,.09,"162d2b",.025)
    box(0,.847,.401,.297,.148,.029,"eee4bd",.007)
    for i in [-1,0,1]:
        box(i*.07,.846,.421,.032,.066,.007,"47785e")
    mesh("WheelieBin")
    box(0,0,0,1.03,.099,.96,green,.041)
    for i in [-1,0,1]:
        box(.265*i,.048,0,.064,.047,.76,"438967",.021)
    box(0,.065,.331,.35,.08,.102,"193d37",.03)
    mesh("BinLid")
    spindle(0,0,0,[(0,.254),(.067,.37),(.29,.397),(.43,.335),(.574,.138),
                   (.656,.062),(.74,.138)],"353449",10)
    spindle(0,.61,0,[(0,.097),(.038,.088)],"cf9d48",8)
    mesh("BinBag")
    spindle(0,0,0,[(-.181,.097),(-.15,.117),(.15,.117),(.181,.097)],red)
    for s in [-1,1]:
        wheel(0,s*.175,0,.107,.026,"dedad6","y")
    spindle(0,0,0,[(-.044,.119),(.041,.119)],"fff5dc")
    mesh("SodaCan")
    spindle(0,0,0,[(-.255,.093),(-.23,.116),(.052,.116),(.135,.057),(.25,.054)],"27997a")
    spindle(0,0,0,[(-.177,.118),(-.005,.118)],"ffdb6b")
    spindle(0,0,0,[(.216,.066),(.27,.066)],red)
    mesh("Bottle")
    box(0,0,0,.39,.032,.301,"fff2d6",.014)
    box(-.09,.018,-.015,.145,.009,.184,"6b727b")
    for i in range(4):
        box(.094,.018,-.095+.05*i,.139,.009,.018,"99918a")
    mesh("Newsprint")


def blade(x,y,z,angle,length,height,width,tint):
    # A folded, tapered leaf with an arched spine.
    u,v = cos(angle),sin(angle)
    rings = []
    for t,b,h in [(0,.04,0),(.44,.8,.82),(.7,1.,1.),(1.,.026,.68)]:
        rings.append([(x+u*t*length-v*side*width*b,y+h*height+ridge*b*width,
                       z+v*t*length+u*side*width*b)
                      for side,ridge in [(-1,0),(0,.39),(1,0),(0,-.17)]])
    loft(rings,tint)


def plants():
    for j in range(18):
        blade(0,0,0,j*2.4,.74-.022*j,.31+.026*j,.135,
              ["347849","58a647","8dbe46","277345"][j%4])
    mesh("Fern")
    for name,palette in [("BloomSun",["ffac20","ff703f","ffea87"]),
                         ("BloomRose",["fc508e","ec91ff","fff5dd"])]:
        for i in range(9):
            x,z = ((i%3)-1)*.52+.078*sin(i*5),((i//3)-1)*.41+.042*cos(i*7)
            h = .32+.14*(1+sin(i*4))
            spindle(x,0,z,[(0,.024),(h,.019)],"508235",5)
            for k in range(4):
                blade(x,.02,z,k*tau/4+i,.29,.26,.082,"70ae43" if k%2 else "388240")
            for j in range(6):
                blade(x,h,z,j*tau/6+i,.187,.041,.086,palette[(i+i//3)%3])
            spindle(x,h+.025,z,[(0,.078),(.053,.06)],"ffd655" if i%2 else "ac5627",8)
        mesh(name)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    cone()
    football()
    lights()
    playground()
    material("StreetGlow","fff4d8",3.3)
    material("HazardGlow","ff341e",4.2)
    street_lamp()
    power_line()
    sidewalk()
    shopping_cart()
    rubbish()
    plants()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/props.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
