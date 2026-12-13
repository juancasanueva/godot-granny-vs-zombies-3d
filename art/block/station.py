"""Central Station kit. Run through Blender MCP in a fresh background scene."""
from math import cos, sin, tau, pi
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    KIT[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
iron, ink, brass, cream, steel = "373345", "18182b", "ed9d39", "f7e2bb", "928e9b"
brick, teal, pine, red, glass = "a95141", "15898b", "184050", "da3341", "273c58"


def train(engine):
    # A matched express set: rakish cab on the motor unit, rounded observation
    # roof on the coaches. The origin is at the rail head, facing +X.
    paint = red if engine else teal
    box(0,.71,0,7.63,.43,2.44,iron,.12)
    box(0,.48,0,2.35,.49,2.24,ink,.08)
    for s in (-1,1):
        for t in (-1,1):
            box(t*2.39,.53,s*1.03,2.02,.37,.31,ink,.08)
            for i in (-.58,.58):
                x = t*2.39+i
                wheel(x,.43,s*1.06,.43,.31,ink)
                wheel(x,.43,s*1.216,.36,.065,steel)
                wheel(x,.43,s*1.26,.265,.074,iron)
                wheel(x,.43,s*1.318,.107,.081,brass)
            box(t*2.39,.43,s*1.296,1.21,.097,.06,steel)
        box(s*3.79,.65,0,.42,.27,.54,ink,.05)
        for z in (-.84,.84):
            wheel(s*3.8,.72,z,.223,.23,iron,"x")
        box(0,.47,s*1.12,2.04,.27,.13,steel,.045)
        for j in range(-4,5):
            box(j*.205,.47,s*1.196,.08,.23,.04,iron)

    def shell(profile, color):
        loft([rounded((end-3.77)/2,y,0,end+3.77,w,r) for y,end,w,r in profile],color)
    shell([(.79,3.69,2.5,.24),(.97,3.87,2.76,.36),(1.85,3.87,2.77,.38)],paint)
    shell([(1.28,3.9,2.8,.38),(1.54,3.9,2.8,.38)],cream)
    shell([(1.16,3.9,2.8,.38),(1.22,3.9,2.8,.38)],brass)
    top = 3.26 if engine else 3.84
    shell([(1.83,3.87,2.76,.38),(2.04,3.76,2.72,.36),(3.02,top,2.62,.31)],cream)
    shell([(3.,top+.08,2.72,.34),(3.16,top+.11,2.73,.34),(3.37,top,2.28,.35),
           (3.45,top-.08,1.65,.24)],pine)
    for x in (-2.32,-.61,1.1):
        box(x,3.46,0,1.37,.19,1.32,iron,.095)
        for i in range(-3,4):
            box(x+i*.167,3.565,0,.094,.047,1.04,steel,.02)
    for s in (-1,1):
        for i in range(6):
            x = -2.215+i*.976
            box(x,2.49,s*1.319,.848,.911,.094,ink,.082)
            box(x,2.49,s*1.372,.741,.78,.062,"Warm" if (i+s)%3 else glass,.075)
            box(x,2.69,s*1.404,.756,.053,.036,iron)
        box(-3.151,1.96,s*1.363,.793,1.997,.088,pine,.065)
        box(-3.151,2.455,s*1.413,.519,.718,.044,glass,.055)
        box(-3.385,1.707,s*1.428,.04,.359,.04,brass)
        box(-3.15,.975,s*1.39,.86,.089,.133,steel,.03)
        wheel(-3.794,1.62,s*.91,.15,.111,"Tail","x")
    box(-3.77,2.26,0,.102,1.72,1.15,iron,.05)
    box(-3.83,2.47,0,.04,.687,.84,glass,.04)
    if engine:
        for s in (-1,1):
            box(3.564,2.526,s*.529,.135,.979,1.,ink,.08,.47)
            box(3.624,2.55,s*.529,.083,.792,.843,glass,.07,.47)
            box(3.628,2.575,s*.529,.09,.099,.81,"507490",.01,.47)
            wheel(3.87,1.63,s*.917,.26,.201,pine,"x")
            wheel(3.956,1.63,s*.917,.184,.078,"Head","x")
            wheel(3.37,3.23,s*.396,.134,.172,"Head","x")
            for i in range(3):
                box(3.88,1.79-i*.128,s*.34,.068,.075,.754,brass,.012)
        box(3.768,1.009,0,.353,.36,2.62,ink,.062)
        for i in range(-3,4):
            loft([[(y,x,t+i*.328) for t,y in ((-.168,.85),(.006,.85),(.168,1.165),(-.006,1.165))]
                  for x in (3.934,3.966)],brass,"x")
    mesh("Locomotive" if engine else "Coach",True)


def clock_hall():
    # Crumbling masonry with a riveted fanlight and a clock stopped at 11:53.
    box(0,2.34,0,9.82,4.68,3.52,brick,.118)
    box(0,.28,0,10.06,.56,3.66,iron,.075)
    box(0,4.61,0,10.54,.35,3.99,pine,.09)
    box(0,4.8,0,10.2,.095,3.9,brass)
    for s in (-1,1):
        for i in range(4):
            box(s*3.82,4.97+i*.38,0,2.12-i*.48,.402,3.48,brick)
            box(s*3.82,5.16+i*.38,0,2.25-i*.48,.12,3.63,cream)
        for x in (2.65,4.76):
            box(s*x,2.39,1.81,.386,4.59,.48,cream,.041)
            for j in range(3):
                box(s*x,.25+j*.38,1.81,.54,.35,.56,iron,.02)
            box(s*x,4.26,1.81,.64,.34,.57,brass,.035)
        box(s*3.72,2.43,1.795,1.32,2.23,.174,pine)
        for j in range(3):
            for k in range(2):
                box(s*(3.429+k*.581),1.78+j*.646,1.91,.488,.548,.086,
                    "Warm" if (j+k+s)%4 == 0 else glass)
        for j in (-1,1):
            box(s*3.72,2.13+j*.45,2,1.79,.2,.1,"926348",.02,j*.38)
        for j in range(3):
            box(s*3.64+j*.36,3.97-(j%2)*.229,1.774,.333,.19,.04,"d47755")
        box(s*1.16,1.58,1.79,2.25,3.18,.18,pine)
        for j in range(4):
            box(s*(.339+j*.549),1.78,1.902,.467,2.42,.074,glass)
            box(s*(.339+j*.549),1.129,1.956,.481,.088,.062,brass)
        box(s*1.16,1.85,2.,2.55,.29,.12,"c88952",.03,s*.37)
        box(s*1.16,1.61,2.01,2.55,.2,.122,"956245",.02,-s*.23)
    wheel(0,4.71,0,2.86,3.764,pine)
    wheel(0,4.71,1.81,2.67,.31,brass)
    wheel(0,4.71,1.97,2.49,.192,glass)
    for i in range(13):
        a = i*pi/12
        if i not in (2,9):
            box(1.81*cos(a),4.71+1.81*sin(a),2.09,1.258,.106,.12,teal,.021,a)
        box(2.58*cos(a),4.71+2.58*sin(a),2.011,.233,.24,.21,cream,.034,a)
    wheel(0,4.83,2.16,1.56,.39,iron)
    wheel(0,4.83,2.35,1.375,.15,brass)
    wheel(0,4.83,2.435,1.252,.125,"Warm")
    for j in range(12):
        a = j*pi/6
        box(1.065*cos(a),4.83+1.065*sin(a),2.512,.224,.089,.061,pine,.01,a)
    for a,r in [(1.638,.72),(2.304,.963)]:
        box(.5*r*cos(a),4.83+.5*r*sin(a),2.56,r,.113,.063,ink,.01,a)
    wheel(0,4.83,2.61,.14,.13,red)
    box(0,3.31,2.356,6.7,.823,.239,pine,.058)
    for s in (-1,1):
        box(0,3.31+s*.39,2.38,6.78,.057,.27,brass)
    mesh("ClockHall")


def arcade():
    # A rusting, three-bay waiting room with boarded-up platform windows.
    box(0,1.574,0,10.36,3.148,3.21,brick,.055)
    box(0,.41,0,10.52,.823,3.37,iron,.043)
    box(0,3.23,0,10.82,.193,3.7,brass,.017)
    loft([rounded(0,y,0,w,d,.076) for y,w,d in [(3.306,11.,4.221),(4.27,8.941,1.322)]],pine)
    for x in (-4.2,-2.1,0,2.1,4.2):
        box(x,4.405,0,1.173,.38,.733,teal,.042)
        box(x,4.643,0,1.339,.111,.861,iron,.017)
    for s in (-1,1):
        for x in (-4.95,-1.65,1.65,4.95):
            box(x,1.562,s*1.656,.336,3.121,.405,cream,.041)
            box(x,.386,s*1.656,.492,.772,.556,iron,.032)
        for x in (-3.3,0,3.3):
            box(x,1.934,s*1.662,2.37,1.815,.171,pine,.068)
            for i in range(-1,2):
                box(x+i*.738,1.93,s*1.757,.668,1.644,.068,
                    "Warm" if x*s>0 and i else glass)
            box(x,2.162,s*1.803,2.286,.081,.094,teal)
            box(x,1.114,s*1.852,2.63,.127,.164,cream,.024)
            for j in (-1,1):
                box(x,1.986+j*.223,s*1.907,2.764,.217,.105,
                    "b47551" if j>0 else "97543e",.015,.258*j*s)
    mesh("WaitingRoom")


def booth():
    box(0,.71,0,2.38,1.42,1.9,teal,.187)
    box(0,.139,0,2.465,.229,1.947,pine,.067)
    box(0,1.28,0,2.583,.156,2.14,brass,.045)
    box(0,1.936,0,2.126,1.235,1.67,glass,.11)
    for s in (-1,1):
        for t in (-1,1):
            box(s*1.065,1.973,t*.839,.117,1.358,.136,cream,.024)
        box(s*.487,1.935,.84,.056,1.196,.079,cream)
        box(s*1.087,1.935,0,.066,1.196,.079,cream)
        for j in range(3):
            box(s*(.29+j*.318),.711,.95,.048,.783,.08,pine)
        wheel(0,.731,s*.964,.334,.084,brass)
        wheel(0,.731,s*1.015,.266,.052,red)
        box(0,.731,s*1.058,.629,.131,.048,cream)
    box(0,1.341,1.099,1.879,.075,.342,cream,.025)
    box(0,1.951,.876,.287,.287,.056,iron,.112)
    for j in range(-2,3):
        box(.05*j,1.951,.915,.017,.152,.023,steel)
    box(0,2.581,0,2.614,.211,2.148,brass,.022)
    box(0,2.82,0,2.521,.506,2.078,red,.08)
    box(0,3.126,0,2.665,.122,2.196,pine,.034)
    for s in (-1,1):
        wheel(s*1.072,2.838,1.061,.088,.07,"Warm")
    loft([rounded(0,y,0,w,w-.416,.154) for y,w in [(3.179,2.58),(3.531,1.)]],teal)
    spindle(0,3.531,0,[(0,.263),(.165,.227),(.239,.127),(.421,.023)],brass)
    mesh("TicketBooth",True)


def luggage():
    for x,y,z,w,h,d,color in [(-.313,0,0,1.272,.509,.74,red),(-.49,.51,.01,.95,.401,.66,teal),
                              (.692,0,.021,.699,1.098,.593,"b87440"),(.189,0,.562,.747,.327,.296,brass)]:
        box(x,y+h/2,z,w,h,d,color,.087)
        for s in (-1,1):
            box(x+w*.313*s,y+h/2,z,.085,h+.013,d+.027,iron,.035)
            box(x+w*.313*s,y+h*.63,z+d*.52,.112,.104,.045,brass,.02)
            box(x+s*.128,y+h+.051,z,.044,.126,.064,iron)
        box(x,y+h+.116,z,.313,.05,.077,ink,.026)
        box(x,y+h*.53,z+d*.511,.178,.113,.034,cream,.014,.268)
    mesh("Luggage")


def vending_machine():
    box(0,1.209,0,1.442,2.418,.852,red,.136)
    box(0,.109,0,1.42,.211,.855,pine,.052)
    box(0,2.147,.418,1.166,.292,.065,"Warm",.042)
    box(-.164,1.35,.432,.901,1.144,.049,ink,.052)
    for row in range(3):
        for j in range(4):
            x = -.484+j*.211
            y = .974+row*.36
            if (row,j) not in [(0,2),(2,0),(2,1)]:
                spindle(x,y,.467,[(-.124,.069),(.024,.072),(.066,.04),(.114,.038)],
                        [teal,red,brass][(j+row)%3])
                wheel(x,y-.025,.467,.074,.071,cream,"y")
        box(-.165,.829+row*.36,.461,.891,.021,.09,"Warm")
    box(.487,1.351,.436,.244,.837,.077,pine,.031)
    box(.487,1.595,.482,.149,.143,.032,"Warm")
    for j in range(3):
        wheel(.487,1.057+j*.142,.491,.054,.04,cream)
    box(0,.474,.412,1.071,.346,.081,ink,.028)
    box(0,.564,.45,.955,.111,.063,steel)
    mesh("VendingMachine",True)


def board():
    for s in (-1,1):
        box(s*2.35,1.816,0,.148,3.629,.177,teal,.034)
        box(s*2.35,.229,0,.342,.458,.36,iron,.061)
    box(0,2.661,0,5.067,2.108,.332,brass,.075)
    box(0,2.661,0,4.946,1.992,.381,ink,.055)
    for j in range(4):
        box(0,1.966+j*.33,.186,4.806,.293,.038,iron)
    mesh("DepartureBoard")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    material("Warm","ffb455",1.58)
    material("Head","ffe3ae",3.3)
    material("Tail","ff3628",1.35)
    train(True)
    train(False)
    clock_hall()
    arcade()
    booth()
    luggage()
    vending_machine()
    board()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/station.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
