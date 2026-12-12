"""Downtown retail shells and skyline. Run in factory-default Blender."""
from math import cos, sin, tau
from pathlib import Path
from random import Random
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, loft, mesh, material, spindle, rounded = (
    kit[k] for k in ("box", "loft", "mesh", "material", "spindle", "rounded")
)
rng = Random(606)
ink, steel, zinc, brass = "242032", "54546b", "a6b0b4", "e5a056"
red, cream, teal, petrol = "dd3642", "ffe5ac", "31b7aa", "184052"


def condenser(x, y, z):
    box(x,y+.28,z,1.58,.56,1.36,steel,.052)
    box(x,y+.32,z,1.62,.45,1.4,zinc,.06)
    box(x,y+.32,z+.705,1.32,.32,.034,ink)
    for j in range(4):
        box(x,y+.19+j*.08,z+.735,1.28,.031,.056,steel)
    spindle(x,y,z,[(.538,.65),(.61,.6)],steel,20)
    spindle(x,y,z,[(.604,.54),(.625,.54)],ink,20)
    for i in range(6):
        a = i*tau/6
        loft([[(x+r*cos(a+b),y+h,z+r*sin(a+b))
               for r,b in [(.09,0),(.49,.11),(.49,.64),(.18,.47)]]
              for h in (.624,.639)],"83839a")
    spindle(x,y,z,[(.61,.14),(.663,.13)],zinc)


def shell(w, closed):
    # Leave the full shopfront to the game, including the breakaway glazing.
    wall, trim = ("514561","484862") if closed else (cream,red)
    box(0,1.89,-4.65,w,3.78,4.7,wall)
    box(0,2.60,-1.16,w,.10,2.39,trim)
    box(0,.048,-1.13,w,.096,2.42,steel)
    box(0,3.21,-1.19,w,1.16,2.49,wall)
    for s in (-1,1):
        x = s*(w/2-.2)
        box(x,1.29,-1.11,.40,2.58,2.43,trim)
        box(x,1.35,.122,.31,2.52,.083,steel if closed else teal,.032)
        box(x,.26,.124,.39,.52,.109,ink if closed else red,.032)
        box(x,1.39,-4.65,.42,2.78,4.58,trim)
        for i in range(6):
            box(s*w/2,1.48,-.61-i*1.12,.07,2.08,1.07,wall)
    box(0,3.28,.067,w,1.18,.18,ink if closed else petrol,.072)
    for h in (2.73,3.83):
        box(0,h,.104,w,.078,.2,steel if closed else teal,.026)


def display(x, full):
    box(x,1.07,-2.23,1.38,1.94,.13,petrol if full else ink)
    for s in (-1,1):
        box(x+s*.677,1.08,-2.01,.055,1.96,.44,zinc if full else steel)
    for row in range(5):
        y = .31+.417*row
        sag = 0 if full or row in (0,4) else rng.uniform(-.24,.24)
        box(x,y,-1.989,1.36,.06,.478,cream if full else steel,roll=sag)
        if not full or row == 4:
            continue
        box(x,y,-1.74,1.33,.048,.025,red)
        for s in (-1,1):
            # Individual cereal boxes, preserves and two-tone milk cartons.
            hue = rng.choice(["e24c42","ffab29","a3cd4c","417adb","e45591",teal])
            h = rng.choice([.217,.294,.335])
            for col in range(3):
                u = x+s*(.122+.212*col)
                if h == .217:
                    spindle(u,y,-1.935,[(.03,.095),(.21,.095),(.24,.072)],hue,8)
                    spindle(u,y,-1.935,[(.239,.075),(.27,.075)],cream,8)
                else:
                    box(u,y+.03+h/2,-1.933,.188,h,.224,hue)
                    box(u,y+.12,-1.817,.154,.073,.02,cream)
            box(x+s*.32,y,-1.718,.137,.072,.02,"ffdb69")


def market():
    shell(10,False)
    for i in range(19):
        for j in range(5):
            if (i+j)%2 == 0:
                box((i-9)*.48,.096,-.228-j*.46,.479,.008,.459,"c4ddcb")
    for i in range(6):
        x = (i-2.5)*1.48
        display(x,True)
        box(x,2.49,-1.29,1.19,.124,.28,petrol,.027)
        box(x,2.42,-1.29,1.09,.078,.25,"Fluorescent")
    # Red register, customer display and a ribbed conveyor belt.
    box(2.54,.56,-.834,2.54,.92,.78,teal,.052)
    box(2.54,.987,-.834,2.61,.16,.84,cream,.048)
    box(2.98,1.07,-.834,1.51,.036,.69,ink)
    for j in range(8):
        box(2.33+j*.18,1.09,-.834,.045,.02,.67,steel)
    box(1.81,1.2,-.79,.66,.28,.59,red,.052)
    box(1.81,1.381,-.72,.56,.25,.23,petrol,.036)
    box(1.81,1.385,-.598,.43,.115,.036,"Mint")
    # Curved canopy stripes with a scalloped edge below the sign.
    for i in range(20):
        x, color = (i-9.5)*.49, cream if i%2 else red
        loft([[(x+dx,y,z) for dx,y in [(-.244,h),(.244,h),(.244,h+.06),(-.244,h+.06)]]
              for z,h in [(0,2.70),(.41,2.687),(.75,2.639),(.91,2.605)]],color)
        loft([[(x+dx,z,h) for dx,h in [(-.244,2.66),(.244,2.66),(.244,2.61),
               (.16,2.57),(0,2.55),(-.16,2.57),(-.244,2.61)]] for z in (.885,.927)],color,"z")
    for h,w,d,k,color in [(3.86,10,7,.17,teal),(3.988,10,7,.19,red),
                          (4.079,9.84,6.86,.046,cream),(4.084,9.35,6.42,.053,steel)]:
        box(0,h,-3.5,w,k,d,color,.14)
    for x in (-3.31,-1.42):
        condenser(x,4.11,-3.9)
        box(x,4.24,-4.86,.51,.28,1.08,zinc,.06)
    for x in (1.7,3.57):
        spindle(x,4.10,-4.71,[(0,.31),(.28,.29),(.34,.44),(.406,.44),(.48,.22)],zinc)
    box(-.23,4.24,-5.27,6.54,.3,.58,zinc,.068)
    for j in range(8):
        box(-3.27+j*.84,4.24,-5.27,.065,.33,.62,steel)
    mesh("Market")


def shutter():
    shell(6,True)
    for x in (-1.89,-.46,1.36):
        display(x,False)
    for i in range(17):
        x, z = rng.uniform(-2.28,2.28), rng.uniform(-1.51,-.39)
        spindle(x,.101,z,[(0,.23),(.005,.219)],"383044",7)
        if i%2:
            a = rng.uniform(0,tau)
            loft([[(x+u*cos(a)-v*sin(a),h,z+u*sin(a)+v*cos(a))
                   for u,v in [(.14,.098),(-.14,.098),(-.14,-.098),(.14,-.098)]]
                  for h in (.106,.112+i*.0005)],"c8b296")
    box(0,4.686,-3.5,6,1.81,7,"624961")
    for j in range(8):
        for i in range(11):
            if rng.random()<.54:
                box((i-5)*.518+.2*(j%2),3.98+j*.198,.002,.49,.172,.028,
                    rng.choice(["754f61","785769","86606b","533b54"]))
    for x in (-1.83,0,1.83):
        box(x,4.68,.041,1.44,1.26,.092,steel)
        box(x,4.68,.09,1.28,1.12,.023,"19182c")
        for i in (-1,1):
            for j in (-1,1):
                u,h = x+i*.32,4.68+j*.28
                if rng.random()<.57:
                    box(u,h,.103,.621,.541,.021,"344763")
                else:
                    # Fragments left in the frame, with irregular sawtooth edges.
                    loft([[(u+dx,z,h+j*dy) for dx,dy in [(-.31,.27),(.31,.27),(.31,-.23),
                           (.17,.13),(.02,-.09),(-.05,.19),(-.31,.054)]]
                          for z in (.104,.123)],"5b6989","z")
        box(x,4.68,.123,.062,1.15,.064,steel)
        box(x,4.68,.124,1.35,.054,.064,steel)
        box(x,4.018,.076,1.61,.113,.29,"857787",.018)
    for s in (-1,1):
        spindle(s*2.813,0,.171,[(.28,.066),(5.59,.066)],"8a625f")
        for y in (.63,2.58,3.96,5.43):
            spindle(s*2.813,y,.171,[(-.07,.091),(.07,.091)],steel)
    box(0,5.574,-3.5,6,.24,7,ink,.074)
    box(0,5.67,-3.5,5.95,.072,6.958,steel)
    condenser(-1.58,5.7,-2.62)
    for i in range(3):
        spindle(.6+i*.53,5.7,-4.82,[(0,.151),(.46,.13),(.59,.22),(.64,.22)],"926962")
    mesh("Shutter")


def city_tower():
    # Receding masonry tiers, gold cornices and fluted window bays.
    for y,levels,bays,depth in [(0,4,6,7),(8,2,4,5)]:
        h,w = levels*2,bays*1.2+.8
        box(0,y+h/2,-3.5,w,h,depth,"734355",.105)
        for a,b in [(.04,ink),(.18,brass),(.39,"624251")]:
            box(0,y+h-a,-3.5,w+.08,.14,depth+.08,b,.08)
        for s in (-1,1):
            z = -3.5+s*depth/2
            for j in range(bays):
                x = (j-(bays-1)/2)*1.2
                box(x,y+h/2,z,.957,h-.6,.21,"413044")
                for i in range(levels):
                    k = y+i*2+.89
                    light = rng.choice([ink,ink,petrol,"Amber","Amber","Fluorescent"])
                    box(x,k,z+s*.108,.792,1.16,.045,light)
                    box(x,k+.246,z+s*.143,.81,.068,.04,"413044")
                    box(x,k-.61,z+s*.156,.976,.14,.164,"a67161")
            for i in range(bays-1):
                z = -3.5+(i-(bays-2)/2)*1.18
                box(s*w/2,y+h/2,z,.167,h-.6,.86,"4a3549")
                for j in range(levels):
                    box(s*(w/2+.088),y+2*j+.89,z,.04,1.08,.67,rng.choice([ink,ink,"Amber"]))
            for t in (-1,1):
                x, z = s*(w/2-.237), -3.5+t*depth/2
                box(x,y+h/2+.1,z,.39,h+.2,.36,"935869",.044)
                box(x,y+h-.23,z+t*.18,.13,1.02,.04,brass)
    # Banded rooftop water tank.
    x,y,z = .58,12,-3.5
    for i in (-1,1):
        for j in (-1,1):
            box(x+i*.58,y+.32,z+j*.58,.141,.87,.141,ink)
    spindle(x,y,z,[(.58,1.1),(.694,1.1),(.712,1),(2.12,1)],"ac6853",16)
    for h in (.72,1.12,1.77,2.09):
        spindle(x,y+h,z,[(-.051,1.03),(.051,1.03)],steel,16)
    spindle(x,y,z,[(2.13,1.19),(2.21,1.19),(2.76,.16)],petrol,16)
    mesh("CityTower")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Fluorescent","c2faff",1.24)
    material("Mint","83ffe0",1.6)
    material("Amber","ffbd73",.79)
    market()
    shutter()
    city_tower()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/retail.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
