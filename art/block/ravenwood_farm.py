"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_farm.py"""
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
rng = Random(93)
sides = (-1, 1)
cream, steel, brass, night = "ffedbc", "596075", "f7af48", "292332"
board, timber, bark = "c57e43", "855037", "513036"
green, lime, leaf = "377045", "99cc46", "58a843"


def beam(a, b, z, width, depth, color):
    x, y = a
    dx, dy = b[0]-x, b[1]-y
    box(x+dx/2, y+dy/2, z, hypot(dx, dy), width, depth, color, roll=atan2(dy, dx))


def barn():
    # Gambrel silhouette with standing seams and painted end boards.
    profile = [(-2.05, 0), (2.05, 0), (2.05, 2.19), (1.39, 3.40),
               (0, 3.97), (-1.39, 3.40), (-2.05, 2.19)]
    loft([[(x,z,y) for x,y in profile] for z in (-1.4,1.4)], "a33335", "z")
    box(0,.15,0,4.14,.3,2.85,steel)
    for side in sides:
        for i in range(-5,6):
            box(side*2.045,1.23,i*.248,.055,1.94,.035,"d95137")
        for z in (-1.39,1.39):
            box(side*2.029,1.17,z,.152,2.34,.154,cream)
        for z in (-.68,.68):
            box(side*2.09,1.39,z,.076,.88,1.0,cream)
            box(side*2.14,1.39,z,.045,.73,.85,"Window")
            box(side*2.18,1.39,z,.05,.74,.07,bark)
            box(side*2.18,1.39,z,.05,.07,.87,bark)
        for a,b in [((0,4.03),(side*1.43,3.46)),((side*1.43,3.46),(side*2.25,2.02))]:
            beam(a,b,0,.136,3.24,"33374b")
            for i in range(-3,4):
                beam(a,b,i*.47,.185,.054,"505775")
            for end in sides:
                beam(a,b,end*1.63,.18,.1,cream)
    box(0,4.05,0,.21,.17,3.41,steel)
    for end in sides:
        z = end*1.43
        for i in range(-9,10):
            x = i*.208
            h = min(3.92-.41*abs(x),5.87-1.8*abs(x))
            box(x,h/2,z,.195,h,.058,"c64035" if i%2 else "b33536")
        box(0,2.25,z*1.038,4.01,.145,.12,cream)
        box(0,2.97,z*1.05,1.12,1.02,.08,cream)
        box(0,2.97,z*1.09,.94,.85,.063,"Window")
        for i in (-1,0,1):
            box(i*.241,2.97,z*1.12,.059,.88,.056,bark)
        box(0,2.97,z*1.12,.99,.064,.061,bark)
        for s in sides:
            beam((s*.62,2.33),(s*1.41,3.23),z*1.055,.091,.093,cream)
            x = s*.598
            box(x,1.05,z*1.06,1.17,2.09,.144,"742837")
            for i in range(-2,3):
                box(x+i*.214,1.06,z*1.12,.202,1.93,.031,"993038")
            for t in sides:
                box(x+t*.544,1.05,z*1.15,.095,2.07,.075,cream)
                box(x,1.06+t*.962,z*1.15,1.12,.104,.08,cream)
                beam((x-.5,1.06-.9*t),(x+.5,1.06+.9*t),z*1.146,.092,.06,cream)
            box(s*.151,1.04,z*1.19,.1,.326,.105,night)
            lantern(s*1.63,1.61,z*1.175,.63)
    # Cupola with louvres and a brass weather vane.
    box(0,4.25,0,.82,.77,.82,cream)
    for s in sides:
        for i in range(3):
            box(0,4.14+.15*i,s*.423,.63,.084,.041,night)
            box(s*.423,4.14+.15*i,0,.041,.084,.63,night)
    loft([rounded(0,4.62,0,1.17,1.17,0),rounded(0,5.08,0,.09,.09,0)],"32394f")
    spindle(0,5.02,0,[(0,.035),(.63,.035)],brass,6)
    box(0,5.39,0,1,.05,.055,brass)
    for s in sides:
        beam((.57,5.39),(.31,5.39+s*.14),0,.054,.067,brass)
        beam((-.29,5.39),(-.51,5.39+s*.16),0,.091,.055,brass)
    mesh("RedBarn")


def tractor():
    teal, mint, tire = "14878a", "58d6c3", "28232c"
    box(0,.51,0,2.97,.31,.89,night,.069)
    box(.65,1,0,1.78,.96,1.02,teal,.14)
    box(.65,1.49,0,1.76,.12,1.03,mint,.052)
    box(1.55,1,0,.07,.75,.84,night)
    for i in range(-3,4):
        box(1.594,1,i*.109,.043,.66,.041,"bbb9ad")
    box(1.55,.47,0,.32,.16,1.28,steel,.045)
    for s in sides:
        box(.67,1.24,s*.516,1.59,.094,.035,cream)
        for i in range(6):
            box(.64+i*.12,.97,s*.521,.055,.34,.031,night,roll=-.23)
        spindle(1.51,1.32,s*.45,[(0,.138),(.109,.13)],brass,10,"x")
        spindle(1.62,1.32,s*.45,[(0,.105),(.025,.095)],"Lantern",10,"x")
        box(-.2,.39,s*.59,.48,.082,.37,steel)
        box(-.94,1.56,s*.586,1.36,.091,.47,teal,.04)
        for x,r in ((-.97,.717),(1.05,.46)):
            z = s*.615
            wheel(x,r,z,r,.354,tire)
            for i in range(16):
                a = tau*i/16
                box(x+r*.96*cos(a),r+r*.96*sin(a),z,.103,.293*r,.364,"393441",roll=a)
            wheel(x,r,z+s*.156,r*.63,.085,cream)
            wheel(x,r,z+s*.205,r*.48,.062,"d3472d")
            wheel(x,r,z+s*.239,r*.18,.049,night)
            for i in range(6):
                a = tau*i/6
                box(x+r*.332*cos(a),r+r*.332*sin(a),z+s*.244,.046,.046,.044,brass)
    box(-.93,1.03,0,.37,.87,.38,steel)
    box(-.93,1.39,0,.654,.19,.72,"69392b",.072)
    box(-1.22,1.67,0,.144,.62,.74,bark,.055,.16)
    beam((-.19,1.19),(-.53,1.68),0,.057,.061,steel)
    wheel(-.53,1.67,0,.254,.069,night,"x")
    spindle(.51,1.53,.29,[(0,.077),(.22,.077),(.25,.111),(.75,.11),(.79,.058),(1,.058)],night,8)
    box(.51,2.56,.29,.221,.044,.18,steel,roll=.28)
    mesh("OrchardTractor")


def bales():
    straw = ["df922e","ffd66a","f4af39","bf6f24"]
    for x,y in ((-1.18,.59),(0,.59),(1.18,.59),(-.59,1.58)):
        spindle(x,y,0,[(-.74,.51),(-.63,.59),(.63,.59),(.74,.51)],straw[0],14,"z")
        for s in sides:
            for i in range(4):
                r = .485-i*.118
                spindle(x,y,s*(.743+.009*i),[(-.009,r),(.009,r)],straw[i],14,"z")
            spindle(x,y,s*.41,[(-.044,.602),(.044,.602)],bark,14,"z")
        for i in range(14):
            a = tau*(i+.5)/14
            box(x+.576*cos(a),y+.576*sin(a),0,.019,.098,1.293,straw[i%3],roll=a)
    for i in range(48):
        box(rng.uniform(-1.79,1.79),.018,rng.uniform(.49,.93),.04,.031,.18,rng.choice(straw))
    # A patched scarecrow tucked behind the last roll.
    box(.85,1.32,-.34,.12,2.62,.12,board)
    box(.85,1.87,-.34,1.61,.086,.086,board,roll=-.14)
    spindle(.85,1.16,-.34,[(0,.392),(.49,.26),(.76,.352),(.89,.14)],"49748c",8)
    for s in sides:
        box(.85+s*.46,1.86-s*.064,-.34,.56,.27,.307,"49748c",roll=-.14)
        box(.85+s*.705,1.86-s*.098,-.34,.085,.29,.316,cream,roll=-.14)
    spindle(.85,1.99,-.34,[(0,.32),(.11,.349)],"e54d33",9)
    spindle(.85,2.36,-.34,[(-.29,.19),(-.12,.37),(.178,.33),(.28,.217)],"f1bb75",10)
    for s in sides:
        wheel(.85+s*.135,2.377,-.014,.055,.05,night)
    box(.85,2.235,.01,.183,.034,.05,bark,roll=.09)
    spindle(.85,2.58,-.34,[(0,.551),(.053,.533),(.09,.313),(.352,.221)],straw[2],11)
    spindle(.85,2.67,-.34,[(0,.321),(.083,.307)],bark,11)
    mesh("HayStack")


def well():
    # Stagger the joints of the dry-stone rings, leaving the water visible.
    for row in range(4):
        for i in range(10):
            a = (i+row*.5)*tau/10
            r = .61 if row==3 else .555
            corners = [(radius*cos(a+t),radius*sin(a+t)*.764)
                       for radius,t in [(r,-.302),(r,.302),(.355,.302),(.355,-.302)]]
            loft([[(x,y,z) for x,z in corners] for y in (row*.195,row*.195+.183)],
                 rng.choice(["9795a0","b0a7a5","817d89","cbc1ae"]) if row<3 else "dbcead")
    loft([[(.362*cos(a*tau/14),y,.274*sin(a*tau/14)) for a in range(14)]
          for y in (.607,.655)],"Water")
    for s in sides:
        box(s*.496,1.25,0,.131,1.69,.13,timber)
        box(s*.496,.891,0,.144,.101,.144,night)
        beam((0,2.38),(s*.781,1.9),0,.124,1.05,"194854")
        for i in range(4):
            box(s*(.12+i*.194),2.394-i*.119,0,.245,.084,1.09,
                "35747a" if i%2 else "468789",roll=-s*.48)
        for t in sides:
            beam((0,2.4),(s*.78,1.918),t*.534,.116,.084,board)
    box(0,2.47,0,.128,.097,1.175,brass)
    spindle(0,1.627,0,[(-.66,.067),(.68,.067)],bark,9,"x")
    for i in range(-4,5):
        spindle(i*.053,1.627,0,[(-.024,.116),(.024,.116)],board if i%2 else brass,10,"x")
    box(.667,1.473,0,.069,.358,.054,steel)
    box(.747,1.294,0,.221,.073,.073,board)
    box(0,1.388,.083,.029,.49,.029,brass)
    spindle(0,.881,.085,[(0,.137),(.246,.184)],board,10)
    for y,r in ((.918,.153),(1.091,.191)):
        spindle(0,y,.085,[(0,r),(.031,r)],steel,10)
    for s in sides:
        beam((0,1.244),(s*.16,1.101),.085,.024,.021,night)
    mesh("StoneWell")


def apples():
    for s in sides:
        box(s*.521,.361,0,.163,.721,.641,timber)
        box(0,.338,s*.257,1.13,.124,.08,bark)
        for t in sides:
            box(s*.582,.937,t*.34,.122,.704,.117,board)
        for i in range(3):
            y = .719+i*.223
            box(0,y,s*.367,1.29,.19,.075,board if i%2 else "e3a258")
            box(s*.617,y,0,.074,.19,.697,timber)
            for t in sides:
                box(t*.554,y,s*.414,.055,.053,.022,night)
        box(0,.954,s*.417,.463,.338,.036,cream)
        wheel(0,.916,s*.452,.118,.049,"c33632")
        box(.066,1.053,s*.45,.156,.059,.048,green,roll=.41)
    box(0,.637,0,1.31,.102,.828,bark)
    mesh("AppleCrate")
    for i in range(11):
        x,z = ((i%4-1.5)*.274,(-.152 if i<4 else .152)) if i<8 else ((i-9)*.268,0)
        y = (1.187 if i<8 else 1.394)+rng.uniform(-.031,.031)
        spindle(x,y,z,[(-.147,.071),(-.051,.139),(.068,.149),(.14,.082)],
                ["e92d31","ff5230","acd73b"][i%3],8)
        box(x,y+.159,z,.027,.107,.028,bark,roll=.23)
        box(x+.065,y+.179,z,.12,.038,.081,leaf,roll=.45)
    mesh("Apples")


def sprout(x,y,z,r,h):
    for i in range(5):
        a = i*tau/5
        dx,dz = r*cos(a),r*sin(a)
        loft([rounded(x+dx*k,y+dy*h,z+dz*k,w,w,.01)
              for k,dy,w in ((0,0,.04),(.63,.86,r*.56),(1,1-.34*(i%2),.016))],
             [green,leaf,lime])


def crops():
    box(0,.031,0,1.68,.083,3.54,"653c35",.04)
    for s in sides:
        box(s*.828,.076,0,.082,.153,3.58,timber)
        box(0,.076,s*1.769,1.73,.155,.087,board)
        loft([rounded(.364*s,y,0,w,d,.19) for y,w,d in ((.072,.74,3.448),(.177,.52,3.21))],
             "905236")
    for i in range(38):
        box(rng.uniform(-.72,.72),.16,rng.uniform(-1.59,1.59),.111,.079,.095,
            rng.choice(["60322a","ac7147","854031"]))
    mesh("CropBed")
    for name in ("Cabbages","Pumpkins","SweetCorn","Carrots"):
        for side in sides:
            for i in range(5):
                x = side*.37+rng.uniform(-.044,.044)
                z = (i-2)*.659+rng.uniform(-.049,.049)
                if name=="Pumpkins":
                    for j in range(7):
                        a = tau*j/7
                        spindle(x+.133*cos(a),.177,z+.133*sin(a),
                                [(-.03,.057),(.09,.168),(.288,.16),(.392,.072)],
                                "ff8424" if j%2 else "ee5c19",7)
                    box(x,.619,z,.092,.211,.086,green,roll=.26)
                    box(x-.09,.611,z,.219,.035,.15,lime,roll=.36)
                elif name=="Cabbages":
                    sprout(x,.177,z,.334,.287)
                    spindle(x,.368,z,[(-.17,.145),(.018,.233),(.148,.171),(.196,.078)],
                            ["357d49","67af54","aace5a","d6e47c"],9)
                elif name=="SweetCorn":
                    h = rng.uniform(.86,1.27)
                    spindle(x,.148,z,[(0,.05),(h,.026)],green,6)
                    sprout(x,.266,z,.315,h*.64)
                    sprout(x,h*.53,z,.241,h*.51)
                    spindle(x+.092,h*.77,z,[(0,.055),(.1,.085),(.315,.041)],"ffcb49",7)
                    spindle(x,h+.134,z,[(0,.05),(.159,.012)],"f8db82",5)
                else:
                    spindle(x,.121,z,[(0,.074),(.15,.128),(.225,.079)],"ff7021",8)
                    sprout(x,.33,z,.219,.337)
        mesh(name)


def yard():
    # Worn earth, embedded pavers and scattered straw. No raised obstacles.
    for i in range(16):
        z = -4.74+i*.455
        x = .22*sin(i*.53)
        width = (2.43+.4*cos(i)) * min(1,(17-i)*.32)
        loft([rounded(x,y,z,width,.99,.32) for y in (-.02,.007+.0004*i)],
             "946342" if i%3 else "885339")
        for j in range(5):
            px = x+rng.uniform(-.54,.54)*width
            box(px,.018,z+rng.uniform(-.19,.19),rng.uniform(.09,.27),.017,.084,"b77b49")
        for side in sides:
            px = x+side*(width*.5+.059)
            spindle(px,0,z,[(0,.13),(.044,.094),(.069,.048)],"997859",6)
            if i%2:
                for j in range(4):
                    box(px+.055*j,.087,z+.084,.038,rng.uniform(.17,.31),.041,
                        leaf if j%2 else green,roll=rng.uniform(-.68,.68))
    for side in sides:
        for i in range(7):
            x = 1.65+i*.63
            z = -3+side*.61
            loft([rounded(x,h,z,.93,.396,.172) for h in (-.02,.009+i*.0004)],"684535")
            for j in range(3):
                box(x-.21+j*.215,.018,z,.097,.012,.292,"50333a")
    for x,z in ((-4.9,-1.85),(-3.78,1.66),(1.88,3.33),(4.13,1.61),(-1.59,6.99)):
        for i in range(12):
            box(x+rng.uniform(-.43,.43),.103,z+rng.uniform(-.19,.19),.052,
                rng.uniform(.25,.414),.057,lime if i%3 else leaf,roll=rng.uniform(-.61,.61))
    for i in range(6):
        x,z = .74+i*.456,1+i*.188
        loft([rounded(x,h,z,w,d,.15) for h,w,d in ((0,.45,.69),(.062,.424,.64))],
             "ab927e" if i%2 else "877577")
    mesh("FarmTrack")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Lantern","ffb648",4.1)
    material("Window","ff9e38",1.82)
    material("Water","48cdda",1.21)
    barn()
    tractor()
    bales()
    well()
    apples()
    crops()
    yard()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_farm.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
