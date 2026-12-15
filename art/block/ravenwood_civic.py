"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_civic.py"""
from math import atan2, cos, hypot, sin, tau
from pathlib import Path
from runpy import run_path
from random import Random

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, loft, rounded = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "loft", "rounded")
)
rng = Random(74)
sides = (-1, 1)
ink, iron, slate, zinc = "191c31", "383d52", "54617b", "b6c8cf"
ivory, sand, gold, orange = "fff0cf", "d0b998", "ffc44f", "ee7f32"
red, wine, brick, oak = "ef4539", "8e2638", "a84735", "8e5635"
navy, blue, glass, mint, teal = "22315a", "426aab", "294762", "7ce4c7", "157572"


def beam(a,b,z,w,d,c):
    x,y = a
    u,v = b
    box((x+u)/2,(y+v)/2,z,hypot(u-x,v-y),w,d,c,roll=atan2(v-y,u-x))


def prism(outline,z,depth,c):
    loft([[(x,t,y) for x,y in outline] for t in (z-depth/2,z+depth/2)],c,"z")


def window(x,y,z,w,h,trim,light=False,bars=False):
    box(x,y,z,w,h,.115,trim)
    box(x,y,z+.065,w-.142,h-.14,.065,"AmberGlass" if light else glass)
    if not light:
        box(x-.17*w,y,z+.104,.084,h*.75,.013,"648eac",roll=-.34)
    for i in ([-2,-1,0,1,2] if bars else [0]):
        box(x+i*w*.161,y,z+.118,.049,h,.063,iron if bars else trim)
    box(x,y+.166*h,z+.125,w,.066,.081,trim)
    box(x,y-h/2,z+.056,w+.16,.109,.276,trim)


def walls(color,trim,style):
    # Front wall gaps match the interactive window (-3) and entrance (0).
    for x,w in [(-4.5,1),(-1.5,1),(3,4)]:
        box(x,1.42,4.145,w,2.84,.076,color)
        box(x,.34,4.2,w,.68,.124,trim)
        box(x,.76,4.214,w,.086,.16,iron)
    for x in (2.16,3.825):
        window(x,1.702,4.231,1.42,1.56,trim,x<3,style=="police")
    for x in (-4.835,-1.24,1.24,4.835):
        box(x,1.424,4.221,.269,2.848,.302,trim)
        box(x,.27,4.261,.36,.54,.371,iron)
    for side in sides:
        # Rotate a window bay onto either flank in Blender space (X,-Z,Y).
        start = len(kit["vertices"])
        box(0,1.398,5.148,8.29,2.796,.073,color)
        box(0,.334,5.213,8.38,.668,.143,trim)
        box(0,.737,5.246,8.38,.067,.168,iron)
        for i in range(-2,3):
            window(i*1.521,1.689,5.229,1.211,1.452,trim,i in (-1,2),style=="police")
        for t in sides:
            box(3.964*t,1.42,5.221,.246,2.84,.274,trim)
            spindle(3.763*t,0,5.37,[(0,.073),(2.86,.073)],zinc,8)
        verts = kit["vertices"]
        verts[start:] = [(-side*y,side*x,z) for x,y,z in verts[start:]]
    box(0,2.847,0,10.765,.239,8.79,trim)
    for x in (-1.434,1.434):
        box(x,2.215,4.435,.302,.604,.19,iron)
        box(x,2.214,4.552,.217,.429,.173,"Lamp")


def school():
    walls(brick,sand,"school")
    for x in (-4.48,-1.61):
        for i in range(10):
            for j in range(2):
                box(x-.192+j*.349+.069*(i%2),.886+i*.187,4.206,.321,.156,.06,
                    rng.choice(["c46444","9a3e34","cf664b"]))
    # Hipped slate roof, shingle courses and a projecting clock gable.
    for i in range(10):
        y = 2.98+i*.157
        w,d = 10.96-i*.694,9.041-i*.792
        loft([rounded(0,y,0,w,d,0),rounded(0,y+.178,0,w-.796,d-.899,0)],
             ["35445e","475775"])
    box(0,4.568,0,4.215,.137,1.313,iron)
    for x in (-3.82,3.82):
        box(x,4.135,-1.43,.709,1.537,.786,brick)
        box(x,4.915,-1.43,.817,.179,.865,ivory)
        box(x,5.006,-1.43,.57,.047,.609,ink)
    box(0,3.769,3.15,3.491,1.962,2.473,brick)
    prism([(-1.84,4.667),(0,5.743),(1.84,4.667)],3.145,2.489,brick)
    for s in sides:
        beam((0,5.801),(s*2.08,4.552),3.111,.24,3.06,navy)
        beam((0,5.795),(s*2.08,4.552),4.664,.162,.09,ivory)
        box(1.634*s,3.688,4.389,.166,1.826,.173,sand)
        for i in range(3):
            box(s*1.132,3.937+i*.215,4.412,.324,.09,.116,sand)
    for r,z,c in [(.759,4.41,iron),(.683,4.49,gold),(.605,4.543,ivory)]:
        wheel(0,4.376,z,r,.115,c)
    for i in range(12):
        a = i*tau/12
        box(.51*cos(a),4.376+.51*sin(a),4.611,.106,.045,.045,ink,roll=a)
    beam((0,4.376),(.268,4.647),4.653,.061,.055,ink)
    beam((0,4.376),(-.273,4.509),4.66,.08,.066,ink)
    wheel(0,4.376,4.692,.071,.047,red)
    box(0,3.136,4.478,3.942,.917,.28,ivory,.041)
    box(0,3.136,4.63,3.701,.695,.058,"235253")
    # Open bell lantern with flared bronze bell and weatherproof cap.
    box(0,4.68,.04,1.659,.302,1.587,ivory)
    for x in sides:
        for z in sides:
            box(x*.618,5.335,z*.618,.148,1.36,.148,ivory)
    spindle(0,5.052,0,[(0,.473),(.103,.469),(.337,.305),(.637,.231),(.89,.076)],gold)
    wheel(0,5.023,0,.099,.163,iron)
    box(0,6.024,0,1.728,.18,1.727,ivory)
    loft([rounded(0,y,0,w,w,0) for y,w in [(6.109,1.949),(6.356,1.048),(7,.116)]],teal)
    spindle(0,6.964,0,[(0,.056),(.814,.044)],gold)
    prism([(0,7.752),(.956,7.493),(0,7.29)],0,.044,red)
    mesh("BellSchool")


def police():
    walls("3e5781","c1c5cb","police")
    # Stepped parapet, ribbed stone piers and a brass shield.
    for side in sides:
        box(0,3.265,side*4.097,10.686,.62,.44,navy)
        box(side*5.115,3.252,0,.417,.609,8.529,navy)
        box(side*5.115,3.583,0,.462,.124,8.727,zinc)
        box(0,3.583,side*4.097,10.76,.124,.481,zinc)
        box(0,3.146,side*4.356,10.536,.075,.079,"Blue")
        for j in range(3):
            box(side*(2.851+.199*j),3.871-j*.14,4.38,.174,1.579-j*.243,.543,zinc)
        for i in range(2):
            box(side*(1.175+i*.209),1.479,4.359,.164,2.824,.28,sand)
    box(0,3.714,4.273,5.57,1.975,.431,blue)
    box(0,4.743,4.284,5.617,.131,.478,ivory)
    box(0,3.218,4.553,5.48,.85,.207,navy)
    box(0,2.758,4.761,5.56,.158,1.035,zinc)
    box(0,2.665,5.205,5.362,.045,.053,"Blue")
    outline = [(-.71,.56),(0,.712),(.71,.56),(.574,-.303),(0,-.728),(-.574,-.303)]
    for k,z,col in [(1,4.577,gold),(.846,4.66,navy)]:
        prism([(x*k,4.302+y*k) for x,y in outline],z,.119,col)
    star = [(sin(i*tau/10)*r,4.303+cos(i*tau/10)*r) for i in range(10)
            for r in [.227 if i%2 else .501]]
    prism(star,4.772,.109,gold)
    for s in sides:
        for j in range(3):
            box(s*1.74,4.001+j*.213,4.541,1.776-j*.265,.076,.087,gold)
    # Radio repeater, aerial elements and rooftop ventilation plant.
    for x in (-3.51,2.547):
        box(x,3.49,-1.871,2.024,1.024,1.85,slate,.094)
        wheel(x,4.031,-1.871,.719,.072,ink,"y")
        for i in range(6):
            a = i*tau/6
            box(x+.34*cos(a),4.103,-1.871+.34*sin(a),.341,.058,.363,zinc)
            box(x,3.235+i*.113,-.931,1.669,.053,.08,iron)
        wheel(x,4.144,-1.871,.168,.073,iron,"y")
    spindle(-3.17,2.881,1.013,[(0,.147),(2.51,.075),(4.398,.024)],zinc)
    for i in range(5):
        box(-3.17,5.349+.378*i,1.012,1.9-i*.295,.059,.071,zinc)
    wheel(-3.17,7.312,1.013,.079,.126,"Red")
    mesh("Precinct")


def gas():
    walls(teal,ivory,"gas")
    box(0,3.08,0,10.974,.31,8.844,red,.119)
    box(0,3.294,0,10.82,.149,8.725,ivory,.063)
    for side in sides:
        for i in range(8):
            box(side*(.659+i*.563),3.371,0,.055,.116,8.472,zinc)
    for i,c in enumerate([wine,red,orange]):
        box(0,3.495+i*.123,4.102,8.678-i*.834,.112,.44,c)
    for r,c,z in [(1.135,ivory,4.15),(.986,teal,4.237),(.852,navy,4.311)]:
        wheel(0,3.875,z,r,.203,c)
    prism([(.018,4.637),(-.55,3.783),(-.165,3.783),(-.33,3.132),(.59,4.068),(.135,4.068),(.338,4.637)],
          4.477,.11,"Lamp")
    mesh("ServiceStation")
    # Cantilevered forecourt roof over the two pump islands.
    box(0,3.142,5.942,8.879,.466,3.613,ivory,.122)
    box(0,3.177,5.942,8.925,.253,3.682,red,.091)
    box(0,2.94,5.942,8.858,.064,3.628,"Lamp")
    for i in range(-6,7):
        box(i*.629,3.392,5.942,.047,.053,3.368,zinc)
    box(0,3.3,7.772,4.617,.94,.198,teal,.065)
    box(0,3.806,7.777,4.628,.102,.232,ivory)
    mesh("FuelCanopy")

    box(0,.099,0,.989,.193,.986,zinc,.085)
    box(0,1.367,-.321,.244,2.73,.227,teal)
    box(0,.401,0,.692,.516,.678,iron,.043)
    box(0,.914,0,.788,.819,.679,red,.095)
    box(0,1.622,0,.808,.804,.738,ivory,.116)
    box(0,1.994,0,.793,.186,.717,red,.075)
    box(0,1.659,.366,.632,.322,.059,ink)
    for i in range(4):
        for j in range(3):
            box(-.192+i*.128,1.579+j*.074,.407,.087,.021,.027,"LCD")
        box(-.155+i*.128,1.613,.407,.016,.077,.022,"LCD")
    wheel(0,.939,.349,.212,.059,ivory)
    wheel(0,.939,.384,.162,.027,teal)
    for y in (.616,1.237):
        box(0,y,.344,.669,.038,.03,zinc)
    hose = [(.351,1.741),(.541,1.586),(.572,.358),(.468,.263),(.244,.349),(.237,.595)]
    for a,b in zip(hose,hose[1:]):
        beam(a,b,.292,.061,.064,ink)
    beam((.236,.54),(.323,.821),.423,.099,.098,iron)
    box(0,2.347,-.263,.684,.423,.127,teal,.049)
    mesh("PetrolPump")

    box(0,.235,0,1.471,.465,.692,iron,.045)
    for x in (-.475,.475):
        box(x,1.631,0,.136,3.036,.163,teal)
    box(0,1.815,0,1.361,1.587,.229,ivory,.075)
    for i,c in enumerate([teal,red,navy]):
        box(0,1.36+.451*i,.135,1.197,.371,.097,c)
    wheel(0,3.303,0,.776,.265,red)
    wheel(0,3.303,.075,.651,.261,ivory)
    wheel(0,3.303,.174,.565,.165,teal)
    mesh("FuelPylon")


def paneling():
    # Room-side faces of the 26 cm walls. Keep all trim inside the jambs.
    for name,plaster,rail,panel,inlay in [
            ("SchoolPanel","e6bc87","60362c","a46741",gold),
            ("PrecinctPanel","9fb7cc",navy,"385882","e3bc72"),
            ("GaragePanel","dbd6bc","702832","af3c36",ivory),
            ("ApothecaryPanel","aed9bb","125054","268576","ecad55")]:
        box(0,1.76,.141,3.994,1.89,.034,plaster)
        box(0,.448,.157,3.994,.874,.058,rail)
        for i in range(5):
            x = (i-2)*.793
            box(x,.465,.186,.728,.623,.026,panel)
        for y in (.1,.86,2.658):
            box(0,y,.178,3.998,.115,.084,rail)
        box(0,.887,.219,3.991,.036,.023,inlay)
        mesh(name)


def classroom():
    # A chalk solar system beside the class rule. The eraser rests on the lip.
    box(0,0,0,3.46,1.517,.121,oak,.037)
    box(0,0,.052,3.282,1.362,.037,"1f4b46")
    box(0,-.741,.074,3.512,.081,.217,"bf804a")
    box(.99,-.64,.115,.364,.123,.123,iron,.021)
    box(.56,-.68,.125,.18,.039,.037,ivory)
    for r in (.64,.374):
        orbit = [(-.801+r*cos(i*tau/20),.77*r*sin(i*tau/20)) for i in range(21)]
        for a,b in zip(orbit,orbit[1:]):
            beam(a,b,.079,.023,.013,"acd6bd")
    for x,y,r,c in [(-.801,0,.18,gold),(-.193,.152,.108,mint),(-1.1,-.169,.078,orange),
                    (-1.249,.348,.084,ivory)]:
        wheel(x,y,.098,r,.029,c)
    beam((.16,-.101),(1.423,-.145),.079,.03,.013,gold)
    mesh("OrbitLesson")

    # Two pinned paintings, with the same peaked house in daylight and at dusk.
    for s,sky in [(-1,"77bccc"),(1,"605397")]:
        x = .421*s
        box(x,0,0,.799,1.132,.093,ivory,roll=-s*.037)
        box(x,.053,.05,.704,.883,.017,sky)
        wheel(x+.17,.307,.067,.117,.017,gold)
        box(x,-.291,.073,.705,.203,.016,teal)
        box(x,-.047,.092,.402,.33,.017,sand)
        prism([(x-.282,.109),(x,.351),(x+.282,.109)],.108,.016,red)
        box(x,-.099,.114,.117,.212,.021,wine)
        wheel(x,.521,.072,.054,.072,red)
    mesh("StudentArt")

    # Oak teaching desk with brass pulls, a globe, open book and pencil pot.
    for s in sides:
        box(s*.691,.436,0,.404,.848,.785,"633931")
        for i in range(3):
            y = .2+i*.253
            box(s*.691,y,.398,.358,.224,.042,oak)
            box(s*.691,y,.441,.156,.036,.066,gold)
    box(0,.623,-.308,1.32,.42,.093,oak)
    box(0,.888,0,1.953,.119,.957,"ba7540",.042)
    wheel(-.592,.99,-.068,.183,.091,navy,"y")
    spindle(-.592,1.026,-.068,[(0,.068),(.181,.032)],gold)
    spindle(-.592,1.354,-.068,[(.266*sin(i*tau/24),.266*cos(i*tau/24))
                              for i in range(-5,6)],blue,16)
    wheel(-.592,1.354,-.068,.28,.035,gold,"y")
    for dx,dy,r in [(-.067,.109,.098),(.051,-.084,.119)]:
        wheel(-.592+dx,1.354+dy,.155,r,.062,mint)
    box(.117,.966,.113,.694,.044,.465,wine)
    for s in sides:
        box(.117+s*.16,1.009,.113,.317,.057,.414,ivory,roll=s*.071)
        for i in range(4):
            box(.117+s*.16,1.042,.009+i*.069,.208,.009,.017,slate,roll=s*.071)
    spindle(.721,.95,-.133,[(0,.094),(.243,.113)],teal)
    for i,c in enumerate([red,gold,blue]):
        box(.721+.051*(i-1),1.217,-.133,.033,.269,.033,c,roll=(1-i)*.289)
    mesh("TeachersDesk")


def precinct():
    # Corkboard with a folded street map, clipped portraits and red thread.
    box(0,0,0,3.373,1.59,.111,navy,.038)
    box(0,0,.057,3.221,1.431,.034,"b57949")
    box(0,0,.084,1.526,1.215,.018,"efe1bc",roll=.043)
    for i in range(3):
        box((i-1)*.433,0,.098,.064,1.1,.014,"a9a38b")
        box(0,(i-1)*.368,.107,1.439,.052,.014,"a9a38b")
    beam((-.632,.499),(.61,-.488),.115,.107,.016,"65aeb9")
    for s in sides:
        x = s*1.168
        box(x,.174,.095,.597,.801,.033,ivory,roll=s*.056)
        box(x,.221,.118,.487,.547,.022,glass)
        wheel(x,.282,.137,.134,.03,sand)
        box(x,.029,.149,.374,.174,.051,brick if s<0 else slate,.033)
        box(x,-.436,.102,.626,.241,.035,gold,roll=-s*.109)
        box(x,-.448,.121,.372,.042,.013,oak,roll=-s*.109)
    pins = [(-1.164,.506),(-.391,-.241),(.287,.38),(1.185,-.351),(-.391,-.241)]
    for a,b in zip(pins,pins[1:]):
        beam(a,b,.188,.031,.023,"c51a32")
        wheel(*a,.171,.061,.101,red)
    mesh("CaseBoard")

    for k,z,col in [(1,0,"e4a241"),(.848,.054,navy)]:
        prism([(x*k,y*k) for x,y in [(-.69,.526),(0,.728),(.69,.526),(.566,-.287),
                                     (0,-.756),(-.566,-.287)]],z,.085,col)
    prism([(r*sin(i*tau/10),.047+r*cos(i*tau/10)) for i in range(10)
           for r in [.206 if i%2 else .478]],.123,.067,gold)
    wheel(0,.047,.155,.118,.053,ivory)
    mesh("PrecinctShield")

    box(0,.026,2.26,3.19,.015,2.235,navy,.087)
    box(0,.038,2.26,3.003,.011,2.061,"e4ae53")
    box(0,.046,2.26,2.919,.009,1.958,"354c70")
    wheel(0,.055,2.26,.812,.011,navy,"y")
    star = [(r*sin(i*tau/10),2.26-r*cos(i*tau/10)) for i in range(10)
            for r in [.317 if i%2 else .704]]
    loft([[(x,y,z) for x,z in star] for y in (.061,.069)],gold)
    for s in sides:
        for i in range(3):
            box(s*1.079,.058,2.26+(i-1)*.166,.428-.073*i,.012,.077,gold)
    mesh("DispatchMat")


def garage():
    box(0,0,0,3.296,1.519,.113,red,.042)
    box(0,0,.057,3.129,1.344,.037,"273943")
    for i in range(5):
        x = -1.279+i*.325
        y = -.423+.083*i
        box(x,(y+.323)/2,.118,.085,.323-y,.073,zinc)
        for s in sides:
            beam((x,.307),(x+s*.092,.434),.119,.081,.082,zinc)
            box(x+s*.092,.478,.119,.083,.131,.083,zinc)
        wheel(x,y,.121,.121,.082,zinc)
        wheel(x,y,.168,.061,.019,iron)
    for i in range(3):
        x = .491+i*.388
        box(x,.071,.118,.061,.784,.061,zinc)
        box(x,-.26,.127,.158,.454,.141,[red,orange,mint][i],.037)
    box(.881,.14,.164,1.18,.081,.074,red)
    box(0,-.726,.079,3.332,.096,.209,iron)
    mesh("RepairRack")

    for r,z,c in [(.721,0,ink),(.598,.041,iron),(.452,.089,zinc),(.321,.123,slate)]:
        wheel(0,0,z,r,.129,c)
    for i in range(6):
        a = i*tau/6
        box(.228*cos(a),.228*sin(a),.196,.39,.083,.049,zinc,roll=a)
    wheel(0,0,.219,.137,.069,red)
    mesh("WheelDisplay")

    for row in range(8):
        for col in range(10):
            tint = ["dacba9","465261"][(row+col)%2]
            box(col-4.5,.013,row-3.5,.982,.009,.982,tint)
    for s in sides:
        box(1.411*s,.022,0,.114,.008,7.573,gold)
    for x,z,r in [(2.64,.225,.52),(3.073,.432,.342),(2.09,.492,.139)]:
        wheel(x,.026,z,r,.008,"373744","y")
    mesh("GarageTile")


def dispensary():
    # Tumbling E chart with a descending scale and a red/green acuity bar.
    box(0,0,0,1.19,1.561,.111,"613636",.034)
    box(0,0,.052,1.086,1.461,.032,ivory)
    for j,(y,k) in enumerate([(.411,.082),(-.051,.055),(-.377,.042)]):
        for i in range(j+1):
            x = (i-j/2)*.326
            a = (i+j)*tau/4
            box(x-k*1.5*cos(a),y-k*1.5*sin(a),.079,k,5*k,k*.4,ink,roll=a)
            for s in (-2,0,2):
                box(x-s*k*sin(a),y+s*k*cos(a),.089,4*k,k,k*.4,ink,roll=a)
    for s in sides:
        box(s*.233,-.598,.079,.459,.067,.032,red if s<0 else teal)
    mesh("EyeChart")

    box(0,.029,1.838,1.883,.016,3.524,"125054",.119)
    box(0,.041,1.838,1.674,.01,3.312,"ecad55")
    box(0,.051,1.838,1.59,.01,3.228,"238470")
    wheel(0,.061,1.838,.713,.01,"125054","y")
    box(0,.069,1.838,.326,.009,1.021,ivory)
    box(0,.071,1.838,1.021,.009,.326,ivory)
    for s in sides:
        for i in range(3):
            box(0,.061,1.838+s*(1.021+i*.139),.783+i*.184,.009,.043,"9cdebb")
    mesh("HerbalRunner")


def interiors():
    box(0,1.119,0,1.492,2.239,.876,iron,.052)
    for side in sides:
        x = side*.361
        box(x,1.123,.443,.694,2.106,.054,slate)
        box(x,1.155,.477,.591,1.88,.028,"41506a")
        for i in range(5):
            box(x,1.607+i*.082,.502,.359,.032,.037,ink)
        box(x,1.408,.499,.254,.107,.041,ivory)
        box(side*.122,.933,.53,.063,.287,.104,zinc,.019)
        for y in (.281,1.27,1.976):
            box(side*.704,y,.484,.063,.116,.052,zinc)
    box(0,2.239,0,1.537,.096,.952,zinc,.027)
    mesh("StaffWardrobe")

    for name,palette in [("SchoolFloor",["ae784b","b97c51","b6825c","af7154"]),
                         ("StationFloor",["c5c6c7","a3aabd"])]:
        planks = name=="SchoolFloor"
        for row in range(20 if planks else 8):
            z = -4+(.4 if planks else 1)*(row+.5)
            for col in range(5 if planks else 10):
                x = -5+(2 if planks else 1)*(col+.5)
                c = rng.choice(palette) if planks else palette[(row+col)%2]
                box(x,.013,z,1.98 if planks else .984,.009,.389 if planks else .984,c)
        if planks:
            # A woven mat under the teacher's desk and a dropped exercise sheet.
            box(-2,.024,1.38,3.148,.012,2.117,"913342",.076)
            for s in sides:
                box(-2+s*1.418,.034,1.38,.064,.008,1.901,"e9b569")
                box(-2,.035,1.38+s*.918,2.848,.009,.067,"e9b569")
                for i in range(-3,4):
                    box(-2+i*.411,.041,1.38+s*.764,.199,.009,.047,"e9b569")
            box(-.824,.052,1.907,.421,.009,.531,ivory)
            for i in range(4):
                box(-.824,.06,1.803+i*.067,.312,.006,.02,blue)
        mesh(name)

    # Keep stock on its own surface so empty containers remain solid.
    box(0,.957,0,1.235,1.915,.739,iron,.036)
    for i,c in enumerate([blue,teal,red]):
        x = (i-1)*.399
        box(x,.957,.374,.363,1.815,.053,c)
        for j in range(3):
            box(x,1.499+j*.087,.415,.213,.042,.041,ink)
        box(x+.099,.941,.432,.062,.243,.069,zinc)
        box(x,1.308,.415,.158,.083,.045,ivory)
    mesh("SchoolLockers")
    for i,c in enumerate([red,gold,teal]):
        box(-.166,1.945+i*.069,.077,.537,.068,.339,c)
    wheel(.337,2.035,.059,.15,.243,red)
    box(.337,2.212,.059,.042,.13,.048,oak,roll=-.34)
    mesh("LunchBooks")

    box(0,.775,0,1.243,1.55,.741,iron,.086)
    box(0,.801,.373,1.019,1.206,.094,slate,.041)
    for y in (.378,1.185):
        box(-.55,y,.436,.152,.236,.127,zinc,.042)
    wheel(.281,.791,.462,.137,.107,ink)
    wheel(.281,.791,.521,.092,.057,gold)
    for i in range(3):
        box(-.156,.79,.505,.523,.056,.06,zinc,roll=i*tau/6)
    wheel(-.156,.79,.531,.079,.102,navy)
    mesh("EvidenceSafe")
    for i in range(3):
        box(0,1.61+i*.078,.042,.897,.077,.502,ivory if i==1 else gold)
    box(.061,1.866,.137,.348,.09,.157,red,roll=.087)
    mesh("EvidenceFiles")

    box(0,.924,0,1.218,1.849,.736,red,.066)
    box(0,.914,.36,1.076,1.34,.067,glass)
    box(0,1.726,.385,1.066,.165,.047,"Lamp")
    for j in range(4):
        box(0,.289+j*.33,.415,1.069,.043,.115,zinc)
    mesh("DrinkCooler")
    for i in range(5):
        for j in range(4):
            spindle(-.386+i*.191,.322+j*.329,.419,[(0,.068),(.189,.068),(.222,.039),(.269,.04)],
                    [mint,red,orange,teal][j],8)
    mesh("ColdDrinks")

    box(0,.531,0,1.219,1.057,.742,navy,.053)
    box(0,1.068,0,1.321,.091,.811,oak)
    box(0,1.397,-.102,1.08,.531,.449,slate,.042)
    box(-.148,1.413,.134,.654,.278,.047,ink)
    for i in range(10):
        box(-.403+i*.054,1.366,.169,.028,.097+.105*sin(i*1.63)**2,.039,"LCD")
    for x in (.287,.444):
        wheel(x,1.393,.156,.073,.118,zinc)
    spindle(-.467,1.621,-.218,[(0,.062),(.132,.062),(.167,.024),(.961,.018)],ink,8)
    box(.02,1.157,.273,.857,.101,.212,iron)
    wheel(.422,1.714,-.082,.082,.135,"Blue","y")
    mesh("DispatchRadio")

    for name,color in [("LibraryBooks",oak),("Records",navy),("MotorOil",teal)]:
        for i in (-1,1):
            box(i*.822,.818,0,.108,1.645,.874,color)
        box(0,.834,-.364,1.671,1.631,.091,iron)
        for j in range(4):
            y = .112+j*.506
            box(0,y,0,1.714,.075,.832,color)
            if j==3:
                continue
            if name=="MotorOil" and j==0:
                for i in range(2):
                    box(0,.257+i*.208,.011,1.515,.198,.788,red)
                    box(0,.301+i*.208,.421,1.194,.047,.061,zinc)
                continue
            if name=="LibraryBooks":
                for i in range(11):
                    h = rng.uniform(.293,.42)
                    x = -.683+i*.136
                    box(x,y+.04+h/2,.117,.127,h,.377,rng.choice([gold,wine,ivory,teal,blue]))
                    box(x,y+.147,.31,.127,.024,.021,ivory)
            elif name=="Records":
                for i in range(3):
                    x = (i-1)*.499
                    box(x,y+.233,.049,.454,.378,.543,sand)
                    box(x,y+.392,.049,.48,.058,.57,ivory)
                    box(x,y+.237,.327,.198,.077,.024,ink)
            else:
                for i in range(5):
                    x = (i-2)*.305
                    box(x,y+.187,.103,.261,.306,.301,[blue,red,orange][j],.033)
                    box(x,y+.197,.253,.168,.132,.029,ivory)
                    box(x+.071,y+.377,.103,.087,.092,.1,iron)
        mesh(name)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Lamp","ffca69",2.3)
    material("AmberGlass","f9aa58",.73)
    material("Blue","318dff",3.1)
    material("Red","ff393a",2.7)
    material("LCD","4ff8e9",2.1)
    school()
    police()
    gas()
    interiors()
    paneling()
    classroom()
    precinct()
    garage()
    dispensary()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_civic.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
