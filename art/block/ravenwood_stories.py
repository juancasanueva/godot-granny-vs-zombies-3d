"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_stories.py"""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, mesh, material, loft, vertices = (
    kit[k] for k in ("box", "spindle", "mesh", "material", "loft", "vertices")
)
sides = (-1, 1)
ink, navy, iron, silver = "171629", "273554", "475574", "c6d6df"
teal, mint, ivory, gold = "087b87", "43e0c3", "fff5da", "ffbc29"
red, wine, berry, pink = "ef3438", "882039", "cf2459", "ff8995"


def oval(x,y,z,w,h,d,color,n=10):
    loft([[(x+w*k*cos(tau*i/n),y+h*t,z+d*k*sin(tau*i/n)) for i in range(n)]
          for t,k in [(-.98,.2),(-.7,.74),(-.2,1),(.38,.95),(.8,.63),(.99,.16)]],color)


def stroke(a,b,r,color):
    axis = Vector(b)-Vector(a)
    u = axis.orthogonal().normalized()*r
    v = axis.normalized().cross(u)
    ring = [u*cos(tau*i/8)+v*sin(tau*i/8) for i in range(8)]
    loft([[Vector(p)+d for d in ring] for p in (a,b)],color)


def pose(start,height,pitch,yaw):
    # Tip faces and reading surfaces toward the elevated, southeast camera.
    for i in range(start,len(vertices)):
        x,depth,y = vertices[i]
        y,z = (y-height)*cos(pitch)-depth*sin(pitch), -depth*cos(pitch)-(y-height)*sin(pitch)
        vertices[i] = (x*cos(yaw)+z*sin(yaw),x*sin(yaw)-z*cos(yaw),height+y)


def survivor():
    box(0,.19,0,1.28,.37,.77,red,.08)
    box(0,.26,0,1.29,.047,.78,wine,.023)
    for s in sides:
        box(.45*s,.202,0,.103,.38,.79,navy,.032)
        box(.45*s,.257,.394,.12,.124,.012,silver)
        box(.45*s,.268,.407,.066,.048,.015,iron)
        box(.627*s,.19,0,.048,.075,.22,iron)
    for w,h in [(.219,.062),(.062,.214)]:
        box(0,.19,.395,w,h,.014,ivory)
    mesh("RescueCase")

    # Big boots, striped slicker, woolly hat and one mitten waving for help.
    start = len(vertices)
    for s in sides:
        box(.156*s,.483,.048,.236,.195,.356,ink,.071)
        box(.156*s,.429,.05,.242,.058,.363,teal,.021)
        stroke((.15*s,.53,0),(.125*s,.95,0),.109,navy)
    spindle(0,.825,0,[(0,.341),(.052,.37),(.527,.288),(.63,.205)],"ff8b0e")
    spindle(0,.936,0,[(0,.365),(.067,.353)],ivory)
    box(0,1.143,.337,.033,.512,.061,wine)
    for i in range(3):
        oval(.051,1.071+.085*i,.34,.026,.026,.02,gold,6)
    for s in sides:
        box(.195*s,1.073,.272,.144,.139,.058,gold,.021)
        elbow = (.42*s,1.41 if s<0 else 1.16,.004)
        wrist = (.51*s,1.67 if s<0 else 1.03,.115)
        stroke((s*.19,1.334,0),elbow,.126,gold)
        oval(*elbow,.126,.126,.126,gold)
        stroke(elbow,wrist,.106,"ff8812")
        stroke(Vector(wrist).lerp(Vector(elbow),.35),wrist,.112,teal)
        x,y,z = wrist
        oval(x,y-.07*s,z+.026,.104,.133,.107,mint)
        oval(x-.093*s,y-.048*s,z+.076,.066,.079,.049,teal)
    box(.149,1.267,.339,.146,.326,.065,teal,.032,roll=.31)
    spindle(0,1.33,0,[(0,.28),(.068,.355),(.156,.305)],teal)
    spindle(0,1.409,0,[(0,.356),(.046,.342)],mint)
    pose(start,0,0,.36)

    start = len(vertices)
    oval(0,1.712,-.045,.356,.336,.333,"512739",12)
    oval(0,1.69,.048,.315,.305,.3,"cc7851",12)
    for s in sides:
        oval(.285*s,1.65,.038,.071,.091,.073,"ef9764")
        oval(.126*s,1.709,.318,.041,.067,.027,ink)
        oval(.126*s+.011,1.739,.339,.015,.021,.013,ivory)
        oval(.19*s,1.626,.272,.054,.03,.021,"f76f61")
        box(s*.125,1.797,.305,.096,.028,.034,ink,roll=-s*.18)
    oval(0,1.61,.327,.045,.04,.027,wine)
    spindle(0,1.825,0,[(0,.35),(.091,.354),(.211,.283),(.29,.133)],red)
    spindle(0,1.806,0,[(0,.377),(.117,.375)],berry)
    for i in range(28):
        t = i*tau/28
        stroke((.37*cos(t),1.826,.37*sin(t)),(.37*cos(t),1.9,.37*sin(t)),.014,red)
    box(0,1.863,.377,.119,.078,.025,ivory,.012)
    oval(0,2.127,0,.122,.114,.122,ivory)
    pose(start,1.7,.34,.68)
    mesh("StrandedSurvivor")


def mittens():
    # Woven hamper with a folded picnic rug.
    for i in range(6):
        box(0,.057+.08*i,0,1.08+i*.035,.085,.621+i*.027,["bf662e","eb9852"][i%2],.039)
    for i in range(-4,5):
        for s in sides:
            stroke((i*.112,.026,s*.297),(i*.138,.483,s*.373),.029,"975131")
    box(0,.511,0,1.3,.092,.80,"ffbe63",.044)
    box(0,.596,0,1.19,.119,.726,teal,.055)
    box(.267,.456,.374,.41,.359,.067,teal,.028)
    for y in (.319,.371):
        box(.267,y,.411,.394,.027,.014,mint)
    mesh("TravelBasket")

    fur, stripe = "ff8225","a23b1e"
    oval(-.09,.935,-.07,.338,.317,.297,fur)
    oval(.055,.988,.109,.21,.286,.187,ivory)
    for s in sides:
        oval(.055+.153*s,.824,.174,.091,.168,.105,fur)
        oval(.055+.153*s,.717,.242,.108,.073,.118,ivory)
    curve = [(-.28,.764,-.1),(-.464,.82,-.15),(-.522,.971,-.164),(-.528,1.117,-.15),
             (-.556,1.237,-.124),(-.547,1.338,-.06),(-.479,1.38,.006)]
    for i,(a,b) in enumerate(zip(curve,curve[1:])):
        color = ivory if i>=4 else [fur,stripe][i%2]
        stroke(a,b,.082,color)
        oval(*b,.084,.085,.083,color,8)
    spindle(.025,1.054,.058,[(0,.246),(.095,.247)],red)
    oval(.158,1.059,.275,.058,.065,.037,gold)

    start = len(vertices)
    oval(0,1.335,0,.368,.311,.319,fur,12)
    for s in sides:
        for depth,w,bottom,top,color in [(0,.135,1.443,1.809,fur),(.107,.086,1.529,1.733,pink)]:
            loft([[(s*.235-w,t,bottom),(s*.235+w,t,bottom),(s*.328,t,top)]
                  for t in (depth-.104,depth+.106 if depth==0 else depth+.012)],color,"z")
        oval(.159*s,1.366,.275,.075,.095,.044,ink)
        oval(.159*s,1.361,.297,.06,.076,.035,"87f2c3")
        oval(.159*s,1.37,.319,.035,.065,.02,ink)
        oval(.159*s+.017,1.404,.338,.018,.022,.009,ivory)
        oval(.063*s,1.245,.294,.096,.077,.053,ivory)
        for k in sides:
            stroke((s*.124,1.25,.331),(s*.368,1.245+.048*k,.292),.009,ivory)
    oval(0,1.281,.35,.043,.028,.024,berry)
    for i in (-1,0,1):
        stroke((i*.077,1.6,.139),(i*.067,1.477+abs(i)*.047,.27-abs(i)*.033),.026,stripe)
    pose(start,1.326,.416,.589)
    mesh("Mittens")


def diary():
    wood, oak = "834134","db7442"
    for s in sides:
        for k in sides:
            box(s*.535,.442,k*.293,.12,.865,.114,wood,.023)
            box(s*.535,.084,k*.293,.127,.144,.123,gold,.021)
        box(s*.535,.236,0,.087,.094,.595,oak)
    box(0,.736,0,1.219,.283,.706,wood,.031)
    box(0,.731,.351,.974,.202,.064,oak,.016)
    box(0,.732,.397,.213,.047,.041,gold,.014)
    box(0,.921,0,1.298,.122,.796,oak,.042)
    box(0,.987,0,1.168,.021,.735,teal,.01)
    mesh("WritersDesk")

    start = len(vertices)
    box(0,1.018,0,1.149,.072,.77,wine,.028)
    for s in sides:
        box(s*.282,1.061,0,.556,.064,.742,red,.024)
        for i in range(3):
            box(s*.265,1.117+i*.032,0,.516-i*.006,.035,.684,["efb156",ivory,ivory][i],.01,roll=s*.14)
        # Ink strokes follow the page slope; the shorter lines end paragraphs.
        for i in range(7):
            w = [.34,.394,.29,.389,.286,.364,.24][i]
            x = s*.263-.198+w*.5
            box(x,1.206+(s*x-.265)*.14,-.17+i*.068,w,.009,.019,navy,roll=s*.14)
        box(s*.265,1.208,-.259,.288,.012,.043,berry,roll=s*.14)
    box(.043,1.187,.158,.057,.024,.551,red)
    box(.043,1.112,.429,.057,.163,.024,red)
    pose(start,1.03,.265,.042)
    mesh("OpenDiary")


def files():
    box(0,.513,0,1.257,1.018,.769,navy,.053)
    for i in range(3):
        y = .2+i*.307
        box(0,y,.369,1.156,.28,.05,teal,.025)
        box(0,y,.401,.335,.106,.017,iron)
        box(0,y,.415,.289,.069,.015,ivory)
        box(.442,y,.402,.075,.187,.021,["39b3e8",gold,red][i])
    box(0,1.051,0,1.295,.088,.793,silver,.028)
    mesh("LabCabinet")

    # Oversize clipped folder: red warning placard, data strips and specimen rack.
    start = len(vertices)
    box(-.118,1.179,0,.907,.161,.616,"ed8127",.024)
    box(-.118,1.265,0,.904,.052,.636,gold,.016)
    box(-.341,1.264,-.344,.371,.041,.121,red,.013)
    box(-.119,1.301,0,.801,.032,.561,ivory)
    box(-.122,1.327,-.276,.276,.028,.087,iron,.012)
    for i in range(5):
        box(.115,1.327,-.13+i*.074,.172 if i==4 else .244,.013,.028,navy)
    for size,color,y in [(.22,red,1.331),(.154,gold,1.344)]:
        loft([[(-.28-size,t,.03+size*.8),(-.28+size,t,.03+size*.8),(-.28,t,.03-size)]
              for t in (y-.013,y)],color)
    box(-.28,1.354,.012,.038,.016,.119,ink)
    box(-.28,1.354,.109,.038,.016,.033,ink)
    pose(start,1.155,.287,-.061)
    box(.491,1.16,0,.245,.144,.657,iron,.021)
    for i,color in enumerate([red,gold,mint]):
        z = -.204+i*.204
        spindle(.49,1.222,z,[(0,.08),(.297,.08)],"c0eff9")
        spindle(.49,1.226,z,[(0,.082),(.161,.082)],color)
        spindle(.49,1.508,z,[(0,.091),(.092,.091)],red)
    mesh("OutbreakFiles")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    survivor()
    mittens()
    diary()
    files()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_stories.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
