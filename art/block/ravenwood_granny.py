"""Rebuild Granny's cutaway cottage with blender -b --factory-startup --python art/block/ravenwood_granny.py."""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
sides = (-1, 1)
ink, wood, oak, honey = "252039", "542e37", "955037", "db8b4e"
cream, linen, brass = "ffe7bd", "f7c88c", "ffb639"
jade, sea, mint = "1b5559", "39827a", "97d4a9"
berry, rose, peach = "862d4c", "d15360", "ff9469"


def dormer():
    # The east roof plane descends from y=5.33 at the ridge to 3.62 at x=4.
    z = 1.48
    loft([[(3.5,x,z-1.22),(3.5,x,z+1.22),(4.48,x,z+1.22),
           (5.2,x,z),(4.48,x,z-1.22)] for x in (.46,4)],jade,"x")
    for s in sides:
        for i in range(4):
            t = (i+.5)/4
            # Shingles tucked under the main tiles at their uphill ends.
            for col in range(6):
                a = .42+col*.629
                loft([[(5.21-.72*u+h,x,z+s*1.36*u) for x,u in
                       ((a,t-.14),(a+.621,t-.14),(a+.621,t+.14),(a,t+.14))]
                      for h in (-.032,.073-i*.012)],("85353a","a04840","963838","b15542")[(i+3*col)%4],"x")
        loft([[(5.24,x,z),(4.48,x,z+1.39*s),(4.35,x,z+1.39*s),(5.11,x,z)]
              for x in (4.17,4.27)],cream,"x")
    box(2.27,5.3,z,3.98,.14,.15,wood)
    wheel(4.02,4.32,z,.535,.148,cream,"x")
    wheel(4.11,4.32,z,.439,.102,"Window","x")
    for w,h in ((.058,.93),(.93,.058)):
        box(4.18,4.32,z,.063,h,w,wood)


def siding():
    dormer()
    for s in sides:
        # Preserve the three working openings; the south window breaks away.
        spans = [(3,4),(-3,4)] if s<0 else [(3,4),(-4.5,1),(-1.5,1)]
        for x,w in spans:
            box(x,.214,s*4.156,w,.421,.064,wood)
            for i in range(10):
                box(x,.55+i*.23,s*4.15,w,.209,.061,sea if i%2 else "407d78")
        box(0,2.61,s*4.144,2,.337,.1,jade)
        box(s*5.15,.225,0,.082,.45,8.12,wood)
        for i in range(10):
            box(s*5.15,.55+i*.23,0,.063,.207,8.16,sea if i%2 else "407d78")
        for t in sides:
            box(s*5.112,1.4,t*4.077,.205,2.8,.26,cream)
            box(t*1.066,1.29,s*4.199,.135,2.58,.114,linen)
            # Paired shuttered garden windows, with turned flower pots.
            z = t*1.876
            box(s*5.197,1.535,z,.108,1.641,1.92,cream)
            box(s*5.259,1.535,z,.043,1.424,1.72,"314662")
            for u in sides:
                box(s*5.299,1.535,z+u*.285,.044,1.44,.071,cream)
                box(s*5.199,1.535,z+u*1.2,.11,1.64,.42,wood)
                for i in range(7):
                    box(s*5.268,.867+i*.217,z+u*1.2,.054,.143,.383,rose)
            box(s*5.299,1.54,z,.049,.067,1.73,cream)
            box(s*5.331,.717,z,.375,.138,2.119,linen)
            for i in range(3):
                x, p = s*5.407, z+.591*(i-1)
                spindle(x,.779,p,[(0,.124),(.221,.191),(.262,.214)],oak,8)
                spindle(x,1.03,p,[(0,.16),(.155,.239),(.24,.098)],"68a34e",8)
                spindle(x,1.227,p,[(0,.073),(.106,.151),(.166,.072)],rose if i else brass,7)
        box(0,2.532,s*4.202,2.325,.187,.17,cream)
        for i in range(7):
            wheel((i-3)*.286,2.462,s*4.199,.14,.129,linen)
    mesh("GrannySiding")


def doors():
    # Both sides of the leaf are visible in the cutaway.
    box(0,1.21,0,1.89,2.42,.155,wood)
    for s in sides:
        for t in sides:
            for y,h in ((.64,.925),(1.777,1)):
                x = t*.427
                box(x,y,s*.081,.764,h,.043,honey)
                box(x,y,s*.104,.655,h-.111,.039,"993c40" if y<1 else "385369")
                if y>1:
                    for w,a in ((.649,.055),(.048,.89)):
                        box(x,y,s*.128,w,a,.027,cream)
        box(0,.15,s*.107,1.744,.152,.04,brass)
        wheel(.696,1.149,s*.149,.112,.129,brass)
    mesh("GrannyDoor")
    box(0,1.21,0,1.884,2.42,.14,"3e6987")
    for i in range(4):
        box((i-1.5)*.597,1.21,0,.086,2.408,.205,cream)
        box(0,.061+i*.764,0,1.89,.108,.216,cream)
    for s in sides:
        for i in range(3):
            x = s*(.593+i*.124)
            loft([rounded(u,y,-.132,.17,.117,.044) for y,u in
                  ((.14,x),(.981,x*.63+s*.344),(2.383,x*.76+s*.071))],rose if i%2 else berry)
    mesh("GrannyWindow")


def floor():
    box(0,-.037,0,10,.075,8,wood)
    for row in range(20):
        cuts = [-4.939]+[i*2.612+.61*(row%3-1) for i in (-1,0,1)]+[4.939]
        for i,(a,b) in enumerate(zip(cuts,cuts[1:])):
            box((a+b)/2,.006,(row-9.5)*.393,b-a-.018,.015,.382,
                ("b46845","a25539","be734b","a75f43","bb6846")[(row*3+i*2)%5])
    # Scalloped braided rug with a folk floral medallion and contrasting border.
    x,z = -1.04,1.35
    for i,col in enumerate((berry,linen,rose,berry,jade)):
        loft([rounded(x,y,z,4.66-.189*i,2.95-.189*i,.55)
              for y in (.014,.019+.003*i)],col)
    for i in range(8):
        angle = tau*i/8
        wheel(x+.536*sin(angle),.035,z+.535*cos(angle),.217,.007,peach if i%2 else cream,"y")
    wheel(x,.037,z,.331,.009,brass,"y")
    wheel(x,.044,z,.194,.009,berry,"y")
    for s in sides:
        for t in sides:
            for i in range(3):
                wheel(x+s*(1.189+.162*i),.037,z+t*(.582-i*.19),.124,.011,mint,"y")
        wheel(x+s*1.341,.039,z,.196,.012,rose,"y")
        box(0,.022,s*3.419,1.755,.015,.712,jade)
        for i in range(5):
            box(0,.032,s*3.419+.121*(i-2),1.518,.007,.046,linen)
    mesh("GrannyFloor")


def wall():
    # One four-metre wall panel, fitted on the room side of the solid wall.
    box(0,.549,.158,3.987,1.083,.062,wood)
    for i in range(8):
        box((i-3.5)*.496,.55,.198,.452,.917,.044,oak)
    for y in (.114,1.067):
        box(0,y,.19,4,.113,.103,honey)
    for i in range(15):
        for j in range(4):
            box((i-7)*.255,1.351+.371*j,.132,.076,.076,.024,mint,roll=tau/8)
    box(0,2.659,.148,3.991,.111,.114,cream)
    mesh("GrannyPanel")
    for w,h,z,col in ((1.85,1.167,.17,wood),(1.76,1.067,.207,brass),
                      (1.65,.966,.224,cream),(1.54,.871,.243,"539eb0")):
        box(0,1.89,z,w,h,.043,col)
    wheel(.411,2.059,.275,.154,.034,"ffe299")
    for i,col in enumerate((jade,sea,mint)):
        box(0,1.69-i*.088,.277+i*.013,1.526,.29-i*.08,.028,col)
    for x in (-.553,-.26,.545):
        loft([[(x-.194,z,1.667),(x+.194,z,1.667),(x,z,2.133-abs(x*.366))]
              for z in (.308,.338)],"16434c","z")
    mesh("GrannyLandscape")
    for radius,z,col in ((.576,.181,wood),(.496,.239,brass),(.432,.292,cream)):
        wheel(0,1.929,z,radius,.076,col)
    for i in range(12):
        wheel(.346*sin(i*tau/12),1.929+.346*cos(i*tau/12),.34,.029,.031,berry)
    box(-.112,2.031,.361,.336,.049,.023,wood,roll=-.74)
    box(.062,2.019,.36,.25,.045,.02,wood,roll=.99)
    wheel(0,1.929,.38,.059,.046,brass)
    mesh("GrannyClock")


def cabinet(w,h,d):
    for x in sides:
        for z in sides:
            spindle(x*(w/2-.138),.011,z*(d/2-.119),[(0,.058),(.114,.1),(.215,.082)],wood,8)
    box(0,.224,0,w-.06,.124,d-.03,wood,.03)
    box(0,h,0,w,.11,d,honey,.045)


def pantry():
    cabinet(1.3,1.303,.8)
    box(0,.528,0,1.188,.568,.697,jade)
    box(0,.98,-.293,1.182,.638,.064,wood)
    for s in sides:
        box(s*.556,.985,0,.088,.606,.681,sea)
        box(s*.284,.517,.35,.517,.429,.04,sea)
        wheel(s*.105,.552,.398,.049,.072,brass)
    box(0,.779,0,1.177,.081,.715,honey)
    for i in range(7):
        wheel((i-3)*.17,1.232,.335,.09,.055,linen)
    mesh("GrannyPantry")
    for row in range(2):
        for i in range(3):
            x,y = (i-1)*.349,.818+row*.538
            col = (rose,"72ae51","d77b29")[(i+row)%3]
            spindle(x,y,.077,[(0,.129),(.033,.15),(.237,.15),(.296,.112)],col)
            spindle(x,y+.089,.077,[(0,.154),(.108,.154)],cream)
            wheel(x,y+.143,.236,.043,.018,col)
            spindle(x,y+.297,.077,[(0,.139),(.061,.139)],"Glint")
    mesh("GrannyPreserves")


def wardrobe():
    cabinet(1.55,2.218,1)
    box(0,1.213,-.04,1.43,1.93,.808,wood)
    for s in sides:
        x = .353*s
        box(x,1.198,.357,.679,1.804,.098,oak,.037)
        for y,h in ((.605,.406),(1.466,1.151)):
            box(x,y,.411,.566,h,.042,honey)
            box(x,y,.434,.49,h-.088,.021,wood if y>1 else oak)
        for i in range(10):
            box(x,1.021+.099*i,.462,.454,.068,.064,oak)
        wheel(s*.104,.861,.465,.067,.067,brass)
    box(0,2.121,0,1.458,.082,.935,oak)
    # A hat on top of the armoire.
    spindle(-.211,2.272,0,[(0,.404),(.065,.427),(.071,.244),(.276,.196)],linen,16)
    spindle(-.211,2.357,0,[(0,.252),(.083,.229)],berry,16)
    mesh("GrannyWardrobe")


def bedroom():
    for s in sides:
        z = s*1.155
        h = .95 if s>0 else 1.324
        for t in sides:
            spindle(t*.795,.01,z,[(0,.061),(.183,.082),(h,.069),(h+.089,.11),(h+.19,.038)],wood)
        box(0,h-.101,z,1.616,.163,.132,honey,.046)
        for i in range(9):
            box((i-4)*.167,h/2,z,.085,h-.207,.073,oak)
    box(0,.429,0,1.681,.179,2.281,wood,.063)
    box(0,.625,0,1.669,.264,2.158,cream,.128)
    box(0,.841,-.739,1.348,.28,.541,linen,.118)
    box(0,.774,.318,1.724,.144,1.523,berry,.062)
    for i in range(5):
        for j in range(4):
            x,z = (i-2)*.33,.364+(j-1.5)*.352
            box(x,.837,z,.325,.075,.345,(rose,cream,peach,sea)[(i+j)%4],.031)
            wheel(x,.878,z,.071,.016,berry if (i+j)%2 else brass,"y")
    box(0,.891,-.327,1.742,.142,.25,cream,.055)
    mesh("GrannyBed")

    cabinet(1.69,.706,.695)
    box(0,.456,0,1.548,.383,.63,wood)
    for i in range(9):
        box((i-4)*.161,.451,.236,.13,.259,.215,(berry,jade,honey)[i%3])
    box(0,1.249,0,1.584,.987,.644,oak,.126)
    box(0,1.251,.303,1.48,.858,.102,ink,.043)
    box(-.15,1.249,.351,1.097,.708,.07,"486481",.065)
    box(-.402,1.482,.392,.412,.048,.018,"9dd0d9")
    for s in sides:
        wheel(.554,1.459+s*.094,.386,.084,.085,linen)
        box(.25*s,1.943,0,.029,.768,.031,ink,roll=-s*.974)
    wheel(0,1.742,0,.117,.127,ink)
    for i in range(5):
        box(.557,.969+i*.055,.359,.23,.026,.023,honey)
    mesh("GrannyTelevision")

    spindle(0,.014,0,[(0,.189),(.1,.197),(.17,.067),(1.644,.034)],brass)
    spindle(0,1.547,0,[(0,.076),(.181,.157),(.32,.048)],jade)
    for i in range(16):
        loft([[(r*cos(a*tau/16),y,r*sin(a*tau/16)) for a,r in
               ((i,w),(i+.5,w+.046),(i+1,w))]
              for w,y in ((.375,1.673),(.184,2.201))],linen if i%2 else cream)
    for y,r in ((1.674,.415),(2.201,.227)):
        spindle(0,y,0,[(0,r),(.042,r)],berry,16)
    mesh("GrannyLamp")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Window","ffb756",1.24)
    material("Glint","ffb64d",1.9)
    siding()
    doors()
    floor()
    wall()
    pantry()
    wardrobe()
    bedroom()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_granny.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
