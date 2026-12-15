"""Rebuild the Ravenwood burial ground: blender -b --factory-startup --python art/block/ravenwood_cemetery.py"""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft, lantern = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft", "lantern")
)
iron, bronze, gold = "242138", "986538", "f9c477"
slate, ash, pearl, marble = "50506e", "9694ad", "ded6c9", "b6c8cf"
moss, fern = "41765e", "86a855"
sides = (-1, 1)


def arch(x, y, z, width, height, depth, paint):
    # A pointed lancet, extruded along the viewing axis.
    profile = [(-.5, 0), (.5, 0), (.5, .61), (.39, .79), (0, 1), (-.39, .79), (-.5, .61)]
    loft([[(x+i*width, t, y+j*height) for i,j in profile]
          for t in (z-depth/2, z+depth/2)], paint, "z")


def candle(x, y, z, h):
    spindle(x,y,z,[(0,.08),(.03,.095),(.055,.075)],bronze,8)
    spindle(x,y,z,[(.05,.062),(h,.061)],"fff0c7",8)
    spindle(x,y+h,z,[(0,.021),(.063,.056),(.19,.004)],"Lantern",7)


def bouquet(x, y, z, color):
    spindle(x,y,z,[(0,.085),(.1,.119),(.225,.06),(.26,.088)],gold,8)
    for i in range(-1,2):
        top = y+.55-.13*abs(i)
        loft([rounded(x,y+.21,z,.034,.034,0),rounded(x+i*.13,top,z,.028,.028,0)],moss)
        spindle(x+i*.13,top,z,[(-.07,.04),(.01,.105),(.07,.08)],color,6)
        spindle(x+i*.13,top,z,[(.068,.058),(.11,.022)],gold,6)


def cross(x, y, z, scale, paint):
    for w,h in ((.19,1),(.72,.18)):
        offset = 0 if h == 1 else .15*scale
        box(x,y+offset,z,w*scale,h*scale,.19*scale,paint,.022)


def monuments():
    for i,stone in enumerate((pearl,marble,ash)):
        box(0,.08,0,1.1,.16,.7,slate,.042)
        box(0,.193,0,1.02,.09,.63,stone,.022)
        box(0,.312,-.085,.84,.16,.39,slate,.022)
        box(0,.409,-.085,.92,.06,.42,stone,.014)
        # Inlaid epitaph and a small cluster of votive offerings.
        for j in range(2):
            box(0,.29+j*.055,.114,.28+j*.15,.022,.015,gold)
        candle(-.33,.238,.222,.28)
        candle(-.15,.238,.234,.18)
        bouquet(.338,.238,.22,("ed395d","bb71e1","ff803e")[i])
        if i == 0:
            # Raised stone ring behind the Celtic cross.
            for j in range(12):
                a = tau*j/12
                box(.302*cos(a),1.37+.302*sin(a),-.13,.089,.175,.109,ash,roll=a)
            cross(0,1.14,-.066,1.43,stone)
            cross(0,1.185,.071,1.05,slate)
            wheel(0,1.36,.18,.132,.066,bronze)
            box(0,1.36,.219,.115,.115,.033,"Moon",roll=tau/8)
            mesh("SaintsCross")
        elif i == 1:
            arch(0,.41,-.093,.91,1.23,.331,stone)
            arch(0,.45,.078,.739,1.05,.04,slate)
            arch(0,.48,.105,.596,.92,.025,iron)
            for j in range(8):
                a = tau*j/8
                wheel(.136*cos(a),1.033+.136*sin(a),.128,.074,.042,"d54364")
            wheel(0,1.033,.161,.094,.035,gold)
            for j in range(3):
                box(0,.592+j*.068,.135,.316+.091*(j%2),.027,.023,pearl)
            mesh("RoseHeadstone")
        else:
            spindle(0,.434,-.064,[(0,.239),(.21,.17),(.69,.094),(.749,.192)],pearl,8)
            for side in sides:
                for j in range(4):
                    box(side*(.15+j*.089),1.114+j*.071,-.116,.132,.569,.167,
                        marble if j%2 else stone,.056,-side*.41)
                box(side*.106,1.011,.052,.122,.32,.115,pearl,.041,side*.42)
            spindle(0,1.307,-.057,[(-.164,.075),(-.036,.176),(.091,.157),(.157,.059)],pearl,10)
            spindle(0,1.544,-.057,[(0,.21),(.046,.21)],gold,12)
            box(0,1.043,.152,.135,.135,.084,"Moon",roll=tau/8)
            mesh("WatchfulAngel")


def gate():
    # The lantern post stands on the aisle side. Rotate the opposite wing by 180°.
    for x,k in ((-1.32,1),(1.4,.74)):
        for y,w,h,paint in ((.11,.64,.22,slate),(.26,.59,.09,marble),(.98,.46,1.4,ash),
                            (1.69,.55,.09,iron),(1.8,.64,.139,marble),(1.928,.46,.13,slate)):
            box(x,y*k,0,w*k,h*k,w*k,paint,.016)
        for j in range(4):
            box(x,(.45+j*.31)*k,0,.473*k,.025,.473*k,slate)
        for side in sides:
            box(x,1.122*k,side*.248*k,.21*k,.21*k,.038,gold,roll=tau/8)
        lantern(x,2.38*k,0,k)
    box(0,.144,0,2.7,.288,.31,slate,.03)
    box(0,.305,0,2.73,.075,.36,ash)
    for y in (.49,1.02):
        box(0,y,0,2.67,.074,.094,iron)
    for i in range(-5,6):
        x = i*.208
        y = 1.24+.32*(i/5)**2
        spindle(x,0,0,[(.327,.03),(y,.03)],iron,6)
        spindle(x,y,0,[(-.041,.046),(.044,.075),(.207,.005)],gold,4)
        if i%2 == 0:
            box(x,.751,0,.201,.201,.07,iron,roll=tau/8)
            box(x,.751,0,.116,.116,.079,bronze,roll=tau/8)
    mesh("CemeteryGate")


def crypt():
    for y,w,h,d,color in ((.11,4.2,.22,2.7,slate),(.27,4,.1,2.58,marble),
                          (1.42,3.54,2.2,2.11,ash),(2.56,3.99,.18,2.55,pearl)):
        box(0,y,0,w,h,d,color,.04)
    for i in range(6):
        box(0,.55+i*.33,0,3.56,.026,2.133,slate)
    for side in sides:
        for end in sides:
            x,z = side*1.7,end*1.014
            spindle(x,.32,z,[(0,.301),(.17,.299),(.25,.232),(1.92,.201),
                              (2.03,.276),(2.17,.299)],marble,8)
            spindle(x,2.66,z,[(0,.213),(.28,.183),(.32,.213),(.821,.021)],slate,8)
            spindle(x,2.93,z,[(0,.194),(.062,.202)],gold,8)
        for z in (-.404,.404):
            box(side*1.788,1.534,z,.062,1.571,.568,iron,.029)
            box(side*1.831,1.534,z,.04,1.321,.409,"Moon")
            for y in (1.151,1.81):
                box(side*1.864,y,z,.04,.064,.441,iron)
            box(side*1.864,1.561,z,.057,1.388,.054,iron)
        box(side*1.153,1.55,1.14,.11,.43,.224,iron)
        lantern(side*1.153,1.64,1.41,.84)
        candle(side*.944,.321,1.207,.354)
    for w,h,d,z,paint in ((1.85,2.149,.136,1.106,slate),(1.674,2.017,.09,1.194,pearl),
                          (1.473,1.874,.08,1.275,iron),(1.296,1.735,.044,1.331,"Moon")):
        arch(0,.32,z,w,h,d,paint)
    for i in range(-3,4):
        h = 1.729-abs(i)*.143
        box(i*.183,.32+h*.5,1.366,.069,h,.064,iron)
    for y in (.45,1.34):
        box(0,y,1.386,1.39,.084,.085,bronze)
    wheel(0,1.29,1.48,.169,.069,gold)
    # Slate gable with overlapping courses and an illuminated rose window.
    kit["gable"](0,2.623,1.166,3.633,2.332,1.233,slate)
    for z in (-1.223,1.223):
        wheel(0,3.015,z,.377,.092,gold)
        wheel(0,3.015,z,.313,.107,"Moon")
        for j in range(4):
            box(0,3.015,z,.045,.63,.127,iron,roll=j*tau/8)
        wheel(0,3.015,z,.107,.166,gold)
    cross(0,4.197,0,.85,marble)
    mesh("CemeteryCrypt")


def yew():
    # Angular, tapered boughs carry a single hanging lantern.
    bark,branch,twig = "493446","764b51","a46457"
    def limb(points,paint):
        loft([[(x+r*cos(a*tau/7),y,z+r*sin(a*tau/7)) for a in range(7)]
              for x,y,z,r in points],paint)
    limb([(0,0,0,.538),(-.121,.37,.036,.356),(.156,1.28,-.091,.241),
          (-.161,2.311,0,.189),(.191,3.237,.178,.124),(-.26,4.033,0,.052),
          (-.106,4.598,.269,.012)],[moss,bark,bark,branch,branch,twig,twig])
    for s in sides:
        limb([(0,1.442+s*.336,0,.162),(.97*s,2.309+s*.33,.131,.118),
              (1.392*s,2.391+s*.33,.087,.089),(1.689*s,3.109+s*.33,-.394,.014)],branch)
        limb([(.963*s,2.294+s*.33,.129,.089),(.919*s,2.88+s*.33,.33,.041),
              (.614*s,3.146+s*.33,.491,.013)],twig)
        limb([(.088,3.07,.146,.11),(.869*s,3.468,-.478*s,.065),
              (.951*s,3.991,-.87*s,.035),(1.274*s,4.21,-.83*s,.012)],branch)
        limb([(-.114,2.29,0,.153),(.021,2.572,.819*s,.083),
              (.418,3.064,1.402*s,.015)],branch)
    spindle(-1.196,0,.095,[(1.658,.018),(2.017,.018)],iron,6)
    lantern(-1.196,1.26,.095,.682)
    mesh("CemeteryYew")


def path():
    colors = ("7f8097","9390a0","6c7488","8589a2")
    for row in range(17):
        z = -4.648+row*.635
        for col in range(-1,2):
            x = col*.683+.045*sin(row)
            loft([rounded(x,h,z,w,d,.112) for h,w,d in ((-.01,.651,.608),(.02,.625,.573))],
                 colors[(row*7+col)%4])
        for s in sides:
            box(s*1.135,.015,z,.118,.053,.606,slate)
            if row%3 == 0:
                box(s*1.135,.044,z,.109,.019,.106,gold)
    for s in sides:
        for z in (-3,0,3):
            # Flush grave beds and grass tufts leave every aisle walkable.
            x = s*3
            loft([rounded(x,h,z+.39,w,d,.312) for h,w,d in ((-.01,1.85,2.37),(.013,1.7,2.26))],moss)
            box(x,.017,z+.897,.939,.054,1.167,slate,.024)
            box(x,.05,z+.901,.749,.018,.939,ash)
            for i in range(16):
                a = i*tau/16
                dx,dz = .831*cos(a),1.021*sin(a)
                for k in sides:
                    box(x+dx,.088,z+.39+dz,.052,.237+.091*sin(i),.053,
                        fern if i%2 else moss,roll=k*.331)
    mesh("ChurchyardPath")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Lantern","ffb648",4.6)
    material("Moon","56edff",2.3)
    monuments()
    crypt()
    gate()
    yew()
    path()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_cemetery.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
