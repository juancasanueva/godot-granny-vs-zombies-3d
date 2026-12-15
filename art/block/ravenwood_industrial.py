"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_industrial.py"""
from math import atan2, cos, hypot, sin, tau
from pathlib import Path
from random import Random
from runpy import run_path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, loft = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "loft")
)
sides = (-1, 1)
rubber, iron, steel, zinc = "181b2a", "323548", "656d81", "b6c4cf"
ivory, red, wine = "fff0cf", "ed4837", "922c36"
gold, amber, copper = "ffc135", "ed8118", "c8693e"
teal, blue, glass = "2b9395", "22516b", "223651"


def rod(a, b, r, color, n=6):
    a, b = Vector(a), Vector(b)
    axis = (b-a).normalized()
    u = axis.orthogonal().normalized()*r
    v = axis.cross(u)
    ring = [u*cos(tau*i/n)+v*sin(tau*i/n) for i in range(n)]
    loft([[p+d for d in ring] for p in (a,b)],color)


def pipe(points, radius, color):
    for a,b in zip(points,points[1:]):
        rod(a,b,radius,color,8)


def panel(x,y,z,w,h,color):
    box(x,y,z,w,h,.064,iron,.025)
    box(x,y,z+.035,w-.075,h-.075,.028,color,.012)


def voltage(x,y,z,k):
    box(x,y,z,k,k,.035,rubber,roll=.7854)
    box(x,y,z+.022,k*.87,k*.87,.022,gold,roll=.7854)
    outline = [(-.03,.44),(-.26,-.04),(.003,-.04),(-.08,-.44),(.26,.09),(.03,.09),(.16,.44)]
    loft([[(x+i*k,t,y+j*k) for i,j in outline] for t in (z+.04,z+.06)],iron,"z")


def dish(x,y,z,r,heading):
    # A shallow concave reflector, rolled rim and three feed struts.
    center = Vector((x,y,z))
    normal = Vector((sin(heading),.49,cos(heading))).normalized()
    u = Vector((cos(heading),0,-sin(heading)))
    v = normal.cross(u)

    def at(t,radius=0,a=0):
        return center + (normal*t + (u*cos(a)+v*sin(a))*radius)*r

    for profile,color in [
        ([(-.23,.25),(-.09,.61),(.18,1),(.26,1),(.12,.58),(.04,.04)],"ccd6da"),
        ([(.17,.98),(.23,1.04),(.29,1.01),(.29,.93),(.18,.93)],blue)]:
        loft([[at(t,d,i*tau/20) for i in range(20)] for t,d in profile],color)
    for i in range(3):
        rod(at(.23,.91,i*tau/3),at(.91),r*.035,steel)
    rod(at(.76),at(1.03),r*.16,amber,10)
    rod(at(1.025),at(1.12),r*.125,rubber,10)


def relay():
    # The four feet sit just inside the original two-metre square foundation.
    box(0,.1,0,1.99,.2,1.99,steel,.045)
    for x in sides:
        for z in sides:
            box(x*.78,.26,z*.78,.43,.22,.43,zinc,.025)
            box(x*.78,.394,z*.78,.34,.06,.34,iron)
            for s in sides:
                spindle(x*.78+s*.12,.42,z*.9,[(0,.044),(.07,.044)],steel,6)
    for i in range(6):
        y = .4+i*1.35
        a, b = .78-i*.093, .78-(i+1)*.093
        color = red if i%2==0 else ivory
        brace = wine if i%2==0 else zinc
        for s in sides:
            for t in sides:
                rod((s*a,y,t*a),(s*b,y+1.35,t*b),.087,color,8)
                rod((s*a,y,t*a),(-s*b,y+1.35,t*b),.043,brace)
                rod((s*a,y,t*a),(s*b,y+1.35,-t*b),.043,brace)
            box(0,y+.045,s*a,2*a+.13,.116,.12,color)
            box(s*a,y+.045,0,.12,.116,2*a+.13,color)
    for side in sides:
        rod((side*.21,.19,-.11),(side*.21,8.52,-.11),.034,gold)
        rod((side*.135,.2,.11),(side*.135,8.55,.11),.054,iron)
    for i in range(25):
        box(0,.51+i*.32,-.11,.45,.046,.054,zinc)
    # Service deck, kick plates, handrail and suspended work lights.
    for y,k in [(3.12,.91),(7.2,.65)]:
        box(0,y,0,k*2,.14,k*2,iron,.041)
        for s in sides:
            for t in sides:
                box(s*k,y+.305,t*k,.053,.68,.053,gold)
            for h in (.33,.63):
                box(0,y+h,s*k,k*2,.05,.05,gold)
                box(s*k,y+h,0,.05,.05,k*2,gold)
            box(s*k,y-.04,k*.71,.17,.22,.37,steel)
            box(s*k,y-.125,k*.74,.19,.079,.26,"WorkLight")
    dish(.04,2.4,.74,.72,.44)
    dish(-.61,4.81,0,.87,-1.2)
    dish(.52,6.21,.1,.61,1.31)
    for side in sides:
        box(side*.48,8.12,0,.14,1.36,.29,ivory,.043)
        box(side*.29,8.11,0,.43,.12,.12,steel)
    spindle(0,8.47,0,[(0,.38),(.23,.38),(.27,.088),(1.2,.062)],red)
    spindle(0,9.58,0,[(0,.17),(.11,.17)],iron)
    spindle(0,9.69,0,[(0,.13),(.23,.13),(.3,.07)],"Beacon")
    panel(0,1.21,.751,.91,.7,ivory)
    voltage(0,1.21,.802,.48)
    mesh("RelayMast")


def generator():
    # Diesel skid with external muffler, starter battery and louvred radiator.
    box(0,.15,0,1.29,.21,.78,iron,.05)
    box(0,.65,0,1.14,.79,.675,gold,.07)
    for s in sides:
        for t in sides:
            box(s*.53,.074,t*.29,.17,.14,.18,rubber)
        pipe([(s*.59,.18,-.34),(s*.59,1.12,-.34),(s*.59,1.21,-.23),
              (s*.59,1.21,.23),(s*.59,1.12,.34),(s*.59,.18,.34)],.054,iron)
        box(s*.569,.65,0,.031,.61,.52,amber)
        for j in range(5):
            box(s*.59,.48+j*.082,0,.037,.039,.41,rubber)
    panel(-.217,.659,.342,.62,.63,rubber)
    for i in range(5):
        box(-.217,.47+.091*i,.45,.51,.021,.024,iron)
    panel(.31,.75,.344,.39,.39,iron)
    wheel(.298,.785,.407,.124,.05,ivory)
    box(.31,.82,.442,.017,.127,.013,red,roll=-.41)
    voltage(.306,.413,.355,.228)
    spindle(-.26,1.036,.15,[(0,.143),(.083,.143)],red)
    spindle(.412,1.025,-.18,[(0,.064),(.15,.064),(.18,.114),(.57,.114),(.6,.063),(.79,.063)],iron)
    for h in (1.25,1.51):
        spindle(.412,h,-.18,[(0,.12),(.04,.12)],zinc)
    box(.412,1.816,-.18,.2,.04,.16,steel,roll=.28)
    pipe([(-.43,1.03,-.21),(-.43,1.32,-.21),(.13,1.32,-.21),(.13,1.03,-.21)],.044,copper)
    mesh("DieselGenerator")
    # Local spindle origin for the independently rotating fan behind the grille.
    for i in range(7):
        a = i*tau/7
        box(.145*cos(a),.145*sin(a),0,.193,.083,.026,zinc,roll=a+.31)
    wheel(0,0,0,.079,.047,amber)
    mesh("RadiatorFan")
    for x in (.235,.326,.417):
        box(x,.618,.416,.062,.047,.046,"On")
    mesh("Running")


def console():
    box(0,.064,0,1.29,.13,.8,iron,.04)
    box(0,.58,-.03,1.12,1.01,.67,teal,.052)
    panel(0,.58,.319,.94,.71,blue)
    for i in range(5):
        box(-.15,.42+i*.087,.378,.42,.04,.029,rubber)
    for i in range(3):
        wheel(.292,.44+i*.143,.394,.055,.079,amber if i==0 else zinc)
    box(0,1.07,0,1.28,.129,.85,iron,.038)
    box(-.076,1.15,.229,.79,.056,.27,zinc)
    for i in range(9):
        for j in range(3):
            box(-.418+.086*i,1.19,.151+.081*j,.064,.04,.062,iron if i!=8 else red)
    box(0,1.55,-.132,1.245,.849,.565,ivory,.059)
    panel(-.163,1.562,.161,.84,.672,"Scope")
    for x in (-.442,-.162,.118):
        box(x,1.565,.219,.009,.544,.008,teal)
    for i,h in enumerate([1.37,1.61,1.82]):
        wheel(.423,h,.177,.1 if not i else .073,.083,iron)
        box(.423,h,.221,.028,.066,.015,gold,roll=i*.88)
    for i in range(4):
        box(.629,1.374+i*.119,-.135,.035,.046,.32,blue)
    for x,h in [(-.473,.83),(-.34,.49)]:
        spindle(x,1.948,-.23,[(0,.055),(.16,.055),(.17,.019),(h,.019)],steel,8)
    pipe([(.475,1.12,.28),(.475,1.26,.28),(.52,1.36,.346)],.024,rubber)
    wheel(.52,1.37,.37,.069,.113,steel)
    mesh("RadioDesk")
    peaks = [0,.02,0,.11,-.14,.204,-.079,0,.019,0]
    pipe([(-.511+i*.077,1.568+h,.234) for i,h in enumerate(peaks)],.017,"On")
    box(.426,1.235,.209,.192,.042,.024,"On")
    mesh("RadioSignal")


def toolbox():
    for s in sides:
        for t in sides:
            wheel(s*.47,.103,t*.261,.107,.116,rubber)
        box(s*.62,.65,0,.052,.11,.44,zinc)
    box(0,.558,0,1.19,.8,.733,red,.048)
    for i in range(4):
        box(0,.294+i*.165,.37,1.038,.14,.056,wine)
        box(0,.313+i*.165,.416,.756,.045,.045,zinc)
    box(0,.959,0,1.21,.06,.747,rubber)
    box(0,1.263,-.327,1.21,.629,.094,red,.03)
    panel(0,1.272,-.254,1.075,.489,wine)
    box(0,1.008,.353,1.2,.107,.051,red)
    mesh("ToolChest")
    for i in range(5):
        x = -.421+i*.159
        rod((x,1.112,-.17),(x,1.32,-.17),.033,zinc)
        wheel(x,1.376,-.172,.068,.053,zinc)
        wheel(x,1.376,-.172,.031,.064,wine)
        box(x,1.134,-.16,.082,.113,.09,teal)
    spindle(.297,.989,.085,[(0,.26),(.118,.25),(.21,.18),(.256,.071)],gold)
    wheel(.297,1.026,.117,.274,.04,amber,"y")
    wheel(-.244,1.07,.065,.173,.181,copper)
    wheel(-.244,1.07,.065,.069,.195,iron)
    mesh("ToolSet")


def transformer():
    box(0,.106,0,1.29,.21,.795,iron)
    box(0,.603,0,1.05,.899,.654,steel,.037)
    for i in range(11):
        box(-.46+i*.092,.628,.346,.044,.66,.095,zinc)
    for s in sides:
        for j in range(6):
            box(s*.558,.59,-.273+j*.11,.123,.619,.056,blue)
    box(0,1.054,0,1.24,.099,.754,zinc)
    for i in range(3):
        x = -.385+i*.385
        spindle(x,1.062,-.158,[(0,.083),(.534,.083)],copper)
        for j in range(4):
            spindle(x,1.147+j*.103,-.158,[(0,.137),(.054,.114)],ivory)
    for x in (-.385,.385):
        rod((x,1.56,-.158),(0,1.59,-.158),.025,rubber)
    mesh("Transformer")
    panel(0,.664,.412,.608,.596,gold)
    voltage(0,.664,.46,.39)
    box(0,1.205,.211,.719,.26,.23,iron,.04)
    for s in sides:
        box(s*.188,1.205,.36,.15,.105,.094,"Beacon")
    mesh("Switchgear")


def skip():
    for s in sides:
        for t in sides:
            wheel(.743*s,.113,.42*t,.119,.13,rubber)
        box(s*.887,.678,0,.132,.87,.976,blue)
        box(s*.94,.8,0,.091,.314,.53,iron)
        box(s*.986,.8,0,.015,.19,.405,rubber)
    box(0,.679,0,1.791,.986,1.01,"247375",.084)
    for i in range(-4,5):
        box(.183*i,.657,.5,.067,.752,.086,teal)
    for h in (.245,1.158):
        box(0,h,0,1.886,.112,1.1,teal,.021)
    for s in sides:
        box(s*.457,1.265,0,.872,.133,1.095,iron,.031)
        for j in range(3):
            box(s*.457+.226*(j-1),1.344,.017,.089,.056,.839,steel,.019)
        box(s*.45,1.214,.563,.383,.044,.061,zinc)
        box(s*.752,1.154,.567,.264,.08,.037,gold)
    panel(0,.733,.558,.544,.327,ivory)
    for i in range(3):
        box(0,.665+i*.066,.615,.39 if i<2 else .241,.031,.02,blue)
    mesh("SteelSkip")


def excavator():
    # Separate track shoes, idlers, slew bearing, glazed cab and linkage.
    for s in sides:
        z = s*.764
        box(-.659,.401,z,2.426,.693,.467,rubber,.189)
        for x in (-1.805,.487):
            wheel(x,.4,z,.376,.461,rubber)
        for j in range(6):
            x = -1.801+.455*j
            r = .291 if j in (0,5) else .207
            wheel(x,.38,z+s*.224,r,.12,steel)
            wheel(x,.38,z+s*.298,r*.59,.033,gold if j in (0,5) else iron)
            wheel(x,.38,z+s*.322,.053,.04,zinc)
        for t in sides:
            for j in range(13):
                box(-1.78+j*.187,.397+t*.34,z,.154,.108,.532,iron)
            for j in range(6):
                a = (j-2.5)*tau/12
                box(-.659+t*(1.15+.354*cos(a)),.399+.354*sin(a),z,.105,.151,.535,iron,roll=t*a)
    wheel(-.66,.814,0,.763,.266,steel,"y")
    box(-.668,1.094,0,2.996,.421,1.883,gold,.115)
    box(-1.584,1.509,0,1.105,.671,1.756,amber,.137)
    for j in range(7):
        box(-1.92+j*.106,1.554,.889,.054,.349,.043,iron,roll=-.22)
    for j in range(5):
        box(-2.141,1.346+j*.103,0,.02,.046,1.318,rubber)
    spindle(-1.736,1.769,-.445,[(0,.132),(.54,.132),(.62,.061),(.8,.061)],iron)
    box(-.447,1.967,.383,1.271,1.432,.966,iron,.078)
    for i,x in enumerate((-.794,-.198)):
        panel(x,2.065,.872,.554 if i==0 else .646,1.039,glass)
        box(x,2.357,.923,.063,.361,.011,"6996b0",roll=-.455)
    box(.196,2.064,.383,.036,1.024,.795,"33506b")
    for y in (1.55,2.565):
        box(.214,y,.38,.068,.054,.887,steel)
    rod((.238,1.593,.455),(.238,2.358,.09),.021,rubber)
    pipe([(.111,1.329,.989),(.111,2.136,.989),(-.082,2.136,.989)],.028,gold)
    for h in (.905,1.162):
        box(-.391,h,.99,.69,.067,.154,steel)
        for i in range(6):
            box(-.669+i*.108,h+.039,1.015,.071,.016,.086,rubber)
    box(-.439,2.695,.373,1.469,.145,1.144,gold,.048)
    box(-.45,2.79,.348,.695,.063,.547,steel,.025)
    spindle(-.943,2.769,.664,[(0,.113),(.158,.085)],"WorkLight")
    for z in (.018,.73):
        box(.276,2.615,z,.16,.213,.252,iron)
        box(.369,2.62,z,.039,.127,.172,"WorkLight")
    pipe([(-2.003,1.826,.677),(-2.003,2.152,.677),(-1.231,2.152,.677),(-1.231,1.835,.677)],.035,gold)
    box(-.809,1.43,.929,.255,.054,.062,zinc)
    for i in range(3):
        box(-1.83+i*.197,1.1,.95,.094,.291,.028,rubber,roll=-.41)
    joints = [(.15,1.352),(.868,2.721),(1.89,2.684),(2.122,.527)]
    for i,((x,y),(u,v)) in enumerate(zip(joints,joints[1:])):
        box((x+u)/2,(y+v)/2,-.37,hypot(u-x,v-y)+.209,.333,.446,
            amber if i==2 else gold,.064,atan2(v-y,u-x))
    for x,y in joints:
        wheel(x,y,-.37,.146,.535,iron)
        wheel(x,y,-.37,.084,.557,zinc)
    for a,b in [((.54,1.254),(1.153,2.554)),((.823,2.974),(1.905,2.872)),
                ((1.674,2.582),(1.879,.603))]:
        m = ((a[0]+b[0])/2,(a[1]+b[1])/2)
        rod((*a,-.067),(*m,-.067),.084,rubber)
        rod((*m,-.067),(*b,-.067),.045,zinc)
    pipe([(.23,1.26,-.643),(.69,2.866,-.643),(1.02,2.976,-.643),
          (2.021,2.855,-.643),(2.245,1.791,-.643)],.041,iron)
    profile = [(1.423,.039),(1.932,.039),(2.239,.262),(2.293,.609),
               (2.087,.761),(1.942,.459),(1.769,.215)]
    loft([[(x,z,y) for x,y in profile] for z in (-.883,.143)],steel,"z")
    for j in range(5):
        box(1.412,.083,-.81+j*.218,.316,.106,.133,zinc,roll=.184)
    mesh("Crawler")


def yard():
    rng = Random(23)
    # Thin overlays on the existing concrete: pour joints, drains and worn paint.
    for i in range(-3,4):
        for j in range(-3,4):
            box(i*2.15,-.013,j*2.15,2.127,.027,2.127,rng.choice(["646875","696d78","70707b","676b77"]))
    for x,z,w,d in [(0,-2,2.84,2.84),(-4,3,2.01,1.51),(3,-1,2.01,1.51),
                    (4,-6,5.63,3.012),(6.85,-1,2.38,1.65)]:
        box(x,.004,z,w,.008,d,"454758")
        for s in sides:
            box(x,.012,z+s*d/2,w,.01,.067,gold)
            box(x+s*w/2,.012,z,.066,.01,d,gold)
            for t in sides:
                box(x+s*(w/2-.078),.019,z+t*(d/2-.078),.124,.016,.136,zinc)
        # Diagonal chevrons set into the front edge of the pad.
        count = int((w-.27)/.26)
        for i in range(count):
            u,v = x+(i-(count-1)*.5)*.26,z+d/2-.176
            loft([[(u+a,h,v+b) for a,b in [(-.127,-.11),(.008,-.11),(.127,.11),(-.008,.11)]]
                  for h in (.009,.017)],gold)
    for x,z,n,along in [(-4,1.884,6,False),(-4,-.54,8,True),(.87,-1,3,True)]:
        for i in range(n):
            u,v = (x+i*.41,z) if along else (x,z-i*.41)
            box(u,.021,v,.398,.019,.34,"292838")
            for j in range(4):
                box(u+j*.094-.141,.039,v,.035,.02,.305,steel)
    for i in range(2):
        pipe([(-3.87+i*.09,.035,2.68),(-3.63+i*.1,.035,2.28),(-2.87,.035,1.99+i*.1),
              (-1.09,.035,1.99+i*.1),(-.34+i*.1,.035,1.18),(0+i*.11,.035,-1.23)],
             .034,rubber if not i else copper)
    for x,z in [(3.2,-4.04),(-5.09,2.24),(4.33,2.81),(-3.905,-3.07)]:
        for j in range(8):
            spindle(x+rng.uniform(-.6,.6),.001,z+rng.uniform(-.3,.3),
                    [(0,.02),(.003+j*.0006,rng.uniform(.04,.31))],"474656",8)
    for s in sides:
        for i in range(28):
            box(-2.356+i*.28,.018,-6+s*.769,.132,.007,.555,
                "29293b" if i>12 else rng.choice(["505064","555663","5e626e"]))
        for i in range(9):
            box(1.71*s,.011,3.01+.581*i,.092,.012,.369,rng.choice(["e5b34f","daa141","b89e75"]))
    for x,z in [(4.95,1.18),(-1.85,-4.63)]:
        wheel(x,.003,z,.538,.025,iron,"y")
        wheel(x,.012,z,.456,.027,steel,"y")
        for i in range(-2,3):
            box(x,.032,z+i*.141,.656-abs(i)*.089,.014,.078,rubber)
    mesh("ServiceYard")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Beacon","ff4224",3.9)
    material("WorkLight","ffc455",2.5)
    material("Scope","155960",.89)
    material("On","58ffba",3.8)
    relay()
    generator()
    console()
    toolbox()
    transformer()
    skip()
    excavator()
    yard()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_industrial.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
