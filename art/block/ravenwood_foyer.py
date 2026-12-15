"""Rebuild the Survival welcome room: blender -b --factory-startup --python art/block/ravenwood_foyer.py."""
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


def floor():
    box(0,-.31,0,17.3,.52,10.1,"291a30")
    boards = ("945240","aa6545","99583e","a95c43","b56b4a")
    for row in range(20):
        z = row*.5-4.75
        cuts = [-8.5]+[x-(row%3)*1.27 for x in (-5,-1,3,7)]+[8.5]
        for i,(a,b) in enumerate(zip(cuts,cuts[1:])):
            box((a+b)/2,-.05,z,b-a-.021,.1,.482,boards[(row*3+i*2)%5])
    mesh("FoyerFloor")


def wall(width, name):
    box(0,2.1,0,width,4.2,.23,"35777a")
    box(0,.64,.14,width,1.28,.13,wood)
    for i in range(-width,width):
        x = i*.5+.25
        box(x,.64,.22,.46,1.09,.092,"8d5841")
        box(x,.64,.27,.39,.961,.036,"7c483d")
        box(x,2.73,.118,.074,2.74,.01,"427f82")
        for j in range(5):
            box(x,1.67+j*.527,.126,.112,.112,.012,"62968a",roll=tau/8)
    for y in (.12,1.29,4.14):
        box(0,y,.19,width+.12,.14,.28,honey)
        box(0,y+.08,.28,width+.1,.036,.16,cream)
    mesh(name)


def drapes():
    spindle(0,1.19,.25,[(-1.54,.041),(1.54,.041)],wood,10,"x")
    for s in sides:
        wheel(s*1.553,1.19,.25,.102,.136,brass,"x")
        for i in range(5):
            # Pleats gather at the sash and fan back out below it.
            loft([rounded(s*(x+(i-2)*step),y,.264+(i%2)*.054,w,.167,.074)
                  for y,x,step,w in ((-1.11+.03*(i%2),1.2,.14,.197),
                                     (-.33,1.29,.078,.099),(.21,1.215,.13,.184),
                                     (1.19,1.15,.163,.208))],rose if i%2 else berry)
        box(1.29*s,-.33,.291,.485,.127,.322,honey,.045)
        spindle(1.18*s,-.652,.473,[(0,.079),(.197,.037),(.258,.062),(.343,.029)],brass,8)
    for i in range(9):
        wheel((i-4)*.287,1.097,.379,.163,.071,rose if i%2 else berry)
    box(0,1.21,.38,2.81,.094,.084,linen,.03)
    mesh("FoyerDrapes")


def journal():
    for side in sides:
        x = 1.07*side
        for z in sides:
            for dx in sides:
                spindle(x+.234*dx,0,z*.473,[(0,.061),(.107,.098),(.174,.073)],wood,8)
        box(x,.523,0,.689,.749,1.23,wood,.063)
        for y in (.347,.705):
            box(x,y,.613,.607,.296,.079,oak,.029)
            box(x,y,.653,.525,.219,.035,"b76842")
            wheel(x,y,.695,.064,.09,brass)
    box(0,.921,0,2.86,.139,1.35,wood,.052)
    box(0,1.018,0,2.95,.124,1.42,honey,.05)
    for i in range(7):
        x,h = -1.223+.233*i,.564+.114*(i%3)
        box(x,1.08+h/2,-.46,.219,h,.393,(berry,jade,oak,sea)[i%4],.02)
        for t in (.086,h-.098):
            box(x,1.08+t,-.257,.209,.039,.017,linen)
    # Book on a sloping rest: bowed signatures, gilt spine and ribbon marker.
    loft([[(y,x,z) for y,z in ((1.08,-.238),(1.513,-.238),(1.08,.697))]
          for x in (-.876,.516)],wood,"x")
    def leaf(u,v,h):
        return (-.18+u,v,1.34-.446*(v-.25)+h)

    for s in sides:
        loft([[leaf(s*u,v,h) for u,h in ((0,-.024),(.82,-.024),(.82,.029),(0,.029))]
              for v in (-.28,.804)],jade,"z")
        loft([[leaf(s*u,v,h) for u,h in ((.01,.028),(.77,.028),(.77,.096),(.414,.159),(.01,.097))]
              for v in (-.241,.759)],cream,"z")
        for i in range(5):
            v,w = -.12+i*.161,.63 if i!=4 else .463
            loft([[leaf(s*u,t,h) for u,h in ((.154,.121),(.414,.157),(w,.122),
                                           (w,.17-.166*(w-.414)),(.414,.17),(.154,.132))]
                  for t in (v,v+.035)],berry if i==0 else oak,"z")
    box(-.18,1.121,.787,.083,.05,.22,rose)
    # The animated OmniLight remains in the Godot scene.
    spindle(1.01,1.08,.02,[(0,.237),(.061,.244),(.12,.078),(.609,.046)],brass)
    for i in range(12):
        loft([[(1.01+r*cos(a*tau/12),y,.02+r*sin(a*tau/12))
               for a,r in ((i,w),(i+.5,w+.043),(i+1,w))]
              for w,y in ((.39,1.629),(.19,2.105))],"Lamplight" if i%2 else "Linen")
    for y,r in ((1.61,.426),(2.11,.235)):
        spindle(1.01,y,.02,[(0,r),(.048,r)],berry,16)
    mesh("FoyerJournal")


def armchair():
    for s in sides:
        for t in sides:
            spindle(s*.84,0,t*.811,[(0,.081),(.138,.121),(.283,.093)],wood,8)
        box(s*.995,.811,0,.379,.887,2.11,rose,.146)
        spindle(s*.995,1.196,-.98,[(0,.176),(1.935,.225),(2.054,.185)],"be4551",12,"z")
        wheel(s*.995,1.196,1.091,.134,.045,peach)
    box(0,.437,0,2.161,.466,2.089,berry,.148)
    box(0,.766,.118,1.769,.398,1.842,rose,.186)
    box(0,.786,1.037,1.632,.046,.039,peach,.018)
    loft([rounded(0,y,z,w,d,.235) for y,z,w,d in
          ((.539,-.729,1.879,.531),(1.767,-.906,2.281,.607),
           (2.062,-.957,2.144,.579),(2.18,-.969,1.779,.47))],"b73b50")
    for i in range(5):
        wheel((i-2)*.326,1.737,-.594,.062,.052,peach)
    box(-.282,1.299,-.399,.851,.839,.351,linen,.144,roll=.21)
    for r,z,col in ((.282,-.214,sea),(.171,-.193,cream),(.093,-.169,rose)):
        box(-.282,1.299,z,r*1.55,r*1.55,.032,col,roll=tau/8+.21)
    mesh("FoyerArmchair")


def rug():
    def stitch(x,z,r,col,y=.027):
        spindle(x,y-.004,z,[(0,r),(.008,r)],col,12)

    for i,col in enumerate((wood,linen,rose,berry,jade,linen,berry)):
        loft([rounded(0,y,0,9-i*.219,5.5-i*.219,.45) for y in (.002,.006+i*.003)],col)
    for s in sides:
        for i in range(-10,11):
            box(s*4.573,.009,i*.222,.238,.014,.087,linen)
        for i in range(-8,9):
            loft([[(i*.448+u,y,s*2.39+v) for u,v in
                   ((.125,0),(0,.094),(-.125,0),(0,-.094))] for y in (.015,.021)],linen)
        for i in range(2):
            x = s*(2.08+i*1.051)
            for t in sides:
                for j in range(3):
                    stitch(x+s*(j-1)*.233,t*(.956-.232*j),.137,mint)
            stitch(x,0,.257,rose)
            stitch(x,0,.132,brass,.032)
    for i in range(12):
        a = i*tau/12
        stitch(1.317*cos(a),1.317*sin(a),.147,peach)
        stitch(.819*cos(a),.819*sin(a),.209,linen if i%2 else rose)
    for i,(r,col) in enumerate(((.696,honey),(.576,jade),(.348,linen),(.194,rose))):
        stitch(0,0,r,col,.029+i*.003)
    mesh("FoyerRug")


def planter():
    spindle(0,0,0,[(0,.225),(.507,.329),(.539,.388),(.682,.386)],oak)
    spindle(0,.527,0,[(0,.395),(.099,.395)],honey)
    spindle(0,.659,0,[(0,.333),(.037,.342)],wood)
    for i in range(9):
        a = tau*i/9
        loft([rounded(r*cos(a),y,r*sin(a),w,w,.132) for r,y,w in
              ((.111,.67,.092),(.274,1.052,.239),(.411,1.19+.165*(i%2),.047))],
             ("378258","60a957",jade)[i%3])
        if i%2:
            x,z = .205*cos(a),.205*sin(a)
            spindle(x,.772,z,[(0,.034),(.618,.023)],sea,6)
            spindle(x,1.326,z,[(0,.046),(.124,.135),(.206,.117)],rose if i%3 else brass,8)
    mesh("FoyerPlanter")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Lamplight","ffd081",1.25)
    material("Linen","ffb555",.92)
    floor()
    wall(17,"FoyerBack")
    wall(10,"FoyerSide")
    drapes()
    journal()
    armchair()
    rug()
    planter()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_foyer.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
