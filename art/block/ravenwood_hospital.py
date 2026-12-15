"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_hospital.py"""
from math import atan2, cos, hypot, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, loft = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "loft")
)
sides = (-1, 1)
ink, navy, steel, zinc = "1b243a", "264464", "596d82", "a6bcc3"
bone, white, glass = "e9e3ce", "fff6da", "366581"
petrol, teal, mint = "135567", "168d96", "78e0d1"
coral, ruby, gold = "f45845", "a33144", "ffb94b"


def pulse(x,y,z,k):
    points = [(-.69,0),(-.32,0),(-.2,.17),(-.07,-.29),(.09,.39),(.22,-.1),(.34,0),(.69,0)]
    for (a,b),(c,d) in zip(points,points[1:]):
        box(x+k*(a+c)/2,y+k*(b+d)/2,z,k*(hypot(c-a,d-b)+.036),k*.065,.028,
            "Vital",roll=atan2(d-b,c-a))


def entrance(emergency):
    # Floating porticoes. Nothing enters either operable doorway below the lintel.
    w, d = (3.3,1.05) if emergency else (4.38,1.45)
    face, trim = (ruby,coral) if emergency else (petrol,teal)
    box(0,2.77,.5*d,w,.28,d,ink,.12)
    box(0,2.83,.5*d,w+.04,.22,d+.05,trim,.093)
    box(0,2.96,.5*d,w+.08,.075,d+.08,bone,.074)
    box(0,2.62,.73*d,w-.5,.048,.12,"TriageLight")
    for i in range(-3,4):
        box(i*w*.122,3.012,d*.49,.042,.034,d*.82,zinc)
    box(0,3.16,d-.2,w-.22,.68,.38,face,.12)
    box(0,3.52,d-.2,w-.17,.078,.416,white,.035)
    for s in sides:
        box(s*(w/2-.28),3.16,d-.003,.054,.4,.04,"TriageLight")
        for i in range(3):
            box(s*1.168,2.51-i*.187,.245,.21,.115,.5-i*.1,trim if i==0 else bone,.033)
    if not emergency:
        # A stepped crown and a luminous pulse repeated on the medical equipment.
        box(0,3.69,d-.34,1.95,.36,.33,teal,.066)
        box(0,3.88,d-.32,1.56,.75,.32,petrol,.09)
        pulse(0,3.86,d-.14,.91)
    mesh("EmergencyEntrance" if emergency else "GeneralEntrance")


def windows(count):
    w = 2.12*count
    box(0,1.51,.133,w,2.11,.073,bone)
    box(0,1.12,-.128,w,1.28,.071,teal)
    for z in (-.175,.18):
        box(0,.61,z,w,.16,.053,petrol)
        box(0,.91,z,w,.08,.063,mint)
        box(0,2.68,z,w,.19,.084,teal)
        box(0,2.77,z,w,.042,.105,white)
    for i in range(count):
        x = (i-(count-1)/2)*2.12
        box(x,1.78,.175,1.84,1.32,.08,navy)
        box(x,1.78,.222,1.69,1.18,.025,"TriageLight" if i==1 else glass)
        for j in range(3):
            box(x,2.25-j*.105,.25,1.73,.049,.048,zinc)
        box(x,1.58,.26,.074,.85,.047,bone)
        box(x,1.11,.224,1.97,.1,.232,white)
        box(x,2.41,.2,1.93,.11,.17,petrol)
        box(x,1.7,-.196,1.86,1.03,.08,bone)
        box(x,1.7,-.244,1.71,.89,.036,glass)
        box(x,1.73,-.269,.058,.94,.057,zinc)
    mesh("WardWindows" if count==3 else "WardBay")


def diagnostics():
    # Three fluoroscopic plates in a single light box below the lobby lettering.
    box(0,1.228,.302,5.23,1.452,.123,steel,.047)
    box(0,1.228,.375,5.061,1.319,.046,"FilmLight")
    for i in range(-1,2):
        x = i*1.65
        box(x,1.228,.411,1.54,1.21,.032,navy)
        box(x,1.228,.431,1.44,1.11,.023,ink)
        box(x,1.844,.419,.44,.111,.112,zinc)
        for j in range(3):
            box(x-.609+j*.073,1.676,.453,.046,.039,.023,"FilmLight")
    wheel(-1.65,1.358,.462,.381,.052,"FilmLight")
    box(-1.65,1.013,.475,.41,.285,.044,"FilmLight")
    for s in sides:
        wheel(-1.65+s*.151,1.31,.502,.109,.033,navy)
        box(-1.65+s*.036,1.151,.507,.064,.123,.032,navy,roll=s*.28)
        for i in range(2):
            box(-1.65+s*(.039+i*.082),.92,.508,.024,.094,.03,navy)
    for i in range(7):
        y = 1.662-i*.132
        box(0,y,.461,.113,.101,.031,"FilmLight")
        for s in sides:
            w = .492-.022*(i-3)**2
            box(s*w*.53,y-.048,.456,w,.045,.023,"FilmLight",roll=-s*.195)
            box(s*w,y-.134,.458,.133,.045,.025,"FilmLight",roll=s*.804)
    for s in sides:
        box(1.65+s*.111,1.106,.461,.074,.656,.033,"FilmLight",roll=s*.058)
        wheel(1.65+s*.142,.827,.478,.071,.036,"FilmLight")
        wheel(1.65+s*.103,1.401,.478,.071,.036,"FilmLight")
    box(1.895,1.541,.461,.123,.616,.033,"FilmLight",roll=-1.108)
    wheel(2.139,1.67,.474,.086,.041,"FilmLight")
    mesh("RadiologyPanel")

    # Bedside monitor, warning stack and a pair of plumbed oxygen cylinders.
    box(-.968,1.215,.32,3.319,1.429,.178,white,.065)
    box(-1.197,1.215,.427,2.644,1.22,.058,ink,.028)
    for i in range(11):
        box(-2.39+i*.24,1.215,.463,.012,1.059,.013,navy)
    for i in range(5):
        box(-1.197,.744+i*.24,.461,2.438,.012,.013,navy)
    for i in range(2):
        pulse(-1.823+i*1.227,1.353,.494,.89)
    for i in range(14):
        h = .073+.143*(.5+.5*sin(i*1.079))
        box(-2.28+i*.164,.756+h/2,.488,.118,h,.021,coral if i>10 else gold)
    for i,tint in enumerate(("Vital",gold,coral)):
        wheel(.382,1.6-i*.379,.424,.129,.07,navy)
        wheel(.382,1.6-i*.379,.467,.094,.046,tint)
    box(1.731,1.226,.298,1.734,1.405,.093,petrol)
    for i,col in enumerate((teal,coral)):
        x = 1.358+i*.725
        spindle(x,.553,.442,[(0,.149),(.068,.176),(.753,.176),(.877,.075),(.937,.075)],col)
        spindle(x,1.455,.442,[(0,.052),(.229,.052)],gold)
        wheel(x,1.691,.478,.162,.083,steel)
        wheel(x,1.691,.531,.129,.041,white)
        box(x,1.692,.573,.035,.157,.028,ruby,roll=1-i*1.7)
        box(x,1.153,.609,.239,.237,.031,white)
        for w,h in ((.177,.054),(.054,.177)):
            box(x,1.153,.637,w,h,.029,ruby)
    box(1.731,.756,.593,1.516,.093,.092,zinc)
    mesh("VitalsPanel")


def lobby():
    box(0,1.93,.128,5.97,2.91,.068,bone)
    box(0,1.04,.183,5.96,.96,.064,teal)
    for y in (.63,1.39):
        box(0,y,.225,5.94,.09,.08,petrol)
    box(0,2.47,.226,5.52,.88,.18,navy,.073)
    box(0,2.957,.22,5.61,.083,.22,"TriageLight")
    for s in sides:
        box(s*2.85,1.78,.208,.184,3.43,.166,white)
        box(s*2.85,1.4,.303,.12,.43,.042,"Vital")
    mesh("TriageWall")

    # Vinyl tiles with a wayfinding stripe from the main doors to the stair.
    box(0,-.013,0,15,.041,7,"5c7989")
    for i in range(-7,8):
        for j in range(-3,4):
            color = ("99bcbf","8ab3bb")[(i+j)%2]
            if abs(i)==7 or abs(j)==3:
                color = "447c8f"
            box(i,.006,j,.974,.02,.974,color)
    for s in sides:
        box(s*.81,.021,2.25,.126,.008,2.5,teal)
        box(s*1.14,.021,2.25,.054,.008,2.5,white)
    for i in range(3):
        for s in sides:
            a = .55*s
            loft([[(s*.223+u*cos(a)-v*sin(a),h,1.56+i*.54+u*sin(a)+v*cos(a))
                   for u,v in [(-.29,-.07),(.29,-.07),(.29,.07),(-.29,.07)]]
                  for h in (.019,.027)],white)
    # Emergency route and first-aid roundel, keeping the central stair lane clear.
    box(-4.5,.023,2.184,.148,.009,2.628,coral)
    for s in sides:
        box(s*3.023,.022,.78,3.113,.009,.193,coral)
        box(s*3.023,.022,.57,3.113,.009,.056,white)
    for r,y,col in ((.945,.029,white),(.848,.034,ruby),(.763,.039,coral)):
        spindle(4,y,.78,[(0,r),(.004,r)],col,32)
    box(4,.046,.78,1.086,.008,.328,white)
    box(4,.048,.78,.328,.008,1.086,white)
    mesh("TriageFloor")

    for i in range(18):
        y, z = (i+1)*.2, 2.125-i*.25
        box(0,y/2-.005,z-.007,2.94,y-.01,.236,steel)
        box(0,y-.028,z+.083,2.94,.056,.084,gold if i%3==0 else bone)
        for s in sides:
            box(s*1.26,y-.093,z+.114,.22,.059,.02,"Vital" if i%3==0 else navy)
    mesh("EvacStairs")
    for s in sides:
        box(.158*s,1.79,0,.065,3.38,4.48,petrol)
        box(.193*s,3.25,0,.059,.12,4.48,teal)
        box(.203*s,3.55,0,.072,.054,4.48,"Vital")
        for i in range(6):
            box(.195*s,1.78,i*.737-1.83,.052,3.35,.051,steel)
    mesh("StairLiner")


def rooftop():
    # The roof is also the playable floor; center the fascia under the existing parapets.
    box(0,-1.84,0,15,3.6,10,navy)
    for s in sides:
        box(7.5*s,-1.69,0,.14,3.26,9.99,bone)
        for i in range(6):
            z = -4.1+i*1.64
            box(7.57*s,-1.64,z,.14,1.57,1.53,petrol)
            for j in range(5):
                box(7.65*s,-1.14-j*.23,z,.09,.083,1.39,steel)
        box(7.55*s,-.41,0,.27,.39,10,teal)
    box(0,-.094,0,15,.17,10,ink)
    for i in range(-2,3):
        for j in range(4):
            box(3*i,-.023,j*2.5-3.75,2.972,.046,2.472,"4b627b" if (i+j)%2 else "495e77")
    for s in sides:
        box(6.91*s,.005,0,.063,.01,8.94,gold)
        box(0,.005,s*4.431,13.8,.01,.063,gold)
    mesh("RescueDeck")
    for s in sides:
        box(0,.66,.146*s,10,.37,.075,petrol)
        box(0,.77,.193*s,10,.061,.036,mint)
    for i in range(-4,5):
        box(i,.53,0,.113,.944,.41,zinc)
        if i%2==0:
            box(i,1.024,0,.166,.081,.224,"Vital")
    mesh("DeckGuard")

    spindle(0,0,0,[(.003,2.99),(.013,2.99)],"253f56",48)
    spindle(0,0,0,[(.014,2.91),(.018,2.91)],gold,48)
    spindle(0,0,0,[(.019,2.79),(.021,2.79)],"226175",48)
    for i in range(24):
        a = i*tau/24
        x, z = 3.12*cos(a),3.12*sin(a)
        if i%3==0:
            spindle(x,0,z,[(.004,.151),(.082,.127)],ink,8)
            spindle(x,.08,z,[(0,.092),(.084,.086),(.106,.06)],"Vital",8)
        else:
            spindle(x,.003,z,[(0,.047),(.012,.047)],bone,8)
    box(0,.026,0,1.84,.008,.52,white)
    for s in sides:
        box(s*1.12,.029,0,.54,.014,3.54,white)
    mesh("LandingCircle")


def handler():
    box(0,.142,0,2.45,.284,1.19,ink,.047)
    box(0,.695,0,2.42,.982,1.181,zinc,.06)
    box(0,1.14,0,2.49,.117,1.24,steel,.037)
    for s in sides:
        box(0,.673,s*.587,2.23,.708,.039,ink)
        for i in range(5):
            box(0,.422+i*.127,s*.608,2.2,.044,.012,steel)
        box(.74,.67,s*.604,.517,.681,.019,teal)
        box(.74,.736,s*.614,.33,.13,.01,gold)
        x = s*.598
        spindle(x,1.19,0,[(0,.545),(.036,.533)],navy,16)
        spindle(x,1.217,0,[(0,.461),(.013,.451)],ink,16)
        for j in range(7):
            a = j*tau/7
            loft([[(x+r*cos(a+t),y,r*sin(a+t)) for r,t in [(.09,0),(.414,.12),(.39,.57),(.14,.46)]]
                  for y in (1.232,1.248)],steel)
        for j in range(-2,3):
            box(x,1.264,j*.156,1-.063*j*j,.031,.024,zinc)
        spindle(x,1.224,0,[(0,.16),(.079,.111)],teal,8)
    mesh("AirHandler")


def equipment():
    for s in sides:
        for t in sides:
            wheel(s*.498,.102,t*.274,.1,.119,ink)
    box(0,.73,0,1.24,1.14,.722,bone,.081)
    box(0,1.27,0,1.299,.105,.797,teal,.052)
    for i in range(3):
        y = .37+.239*i
        box(0,y,.36,1.105,.206,.041,petrol if i==0 else teal)
        box(0,y,.386,.519,.041,.028,white)
    box(0,1.089,.36,1.09,.204,.043,navy)
    pulse(0,1.087,.386,.22)
    mesh("AidCabinet")
    box(-.229,1.56,.02,.745,.475,.583,coral,.101)
    box(-.229,1.819,.02,.41,.13,.118,navy,.044)
    pulse(-.229,1.534,.322,.443)
    for i in range(2):
        x, z = .392-i*.11, -.142+i*.338
        spindle(x,1.318,z,[(0,.126),(.279,.126),(.324,.087)],white)
        spindle(x,1.386,z,[(0,.133),(.101,.133)],teal)
        spindle(x,1.63,z,[(0,.113),(.086,.113)],"StockLight")
    mesh("AidStock")

    box(0,.1725,0,1.294,.345,.79,ink,.075)
    box(0,.763,0,1.19,.998,.706,ruby,.074)
    box(0,1.215,0,1.282,.14,.785,coral,.046)
    for s in sides:
        box(.52*s,.691,0,.079,.987,.732,gold)
        box(0,.796,.354*s,.879,.539,.054,navy)
        for i in range(5):
            box(-.29+i*.146,.776,.383*s,.059,.082*(i+1),.033,"Vital")
        spindle(s*.52,1.258,0,[(0,.045),(.91,.018)],ink,8)
        spindle(s*.52,2.139,0,[(0,.039),(.088,.031)],gold,8)
    spindle(0,1.264,0,[(0,.373),(.134,.34)],ink)
    spindle(0,1.393,0,[(0,.321),(.359,.303),(.466,.243)],"Distress")
    spindle(0,1.836,0,[(0,.264),(.071,.23)],navy)
    mesh("DistressBeacon")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Vital","62f9ee",1.94)
    material("Distress","ff373b",3.42)
    material("StockLight","ffaf43",2.63)
    material("TriageLight","fff1c8",.86)
    material("FilmLight","a2d9ff",1.14)
    entrance(False)
    entrance(True)
    windows(1)
    windows(3)
    lobby()
    diagnostics()
    rooftop()
    handler()
    equipment()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_hospital.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
