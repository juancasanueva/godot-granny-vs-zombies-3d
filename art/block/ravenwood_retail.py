"""Rebuild with blender -b --factory-startup --python art/block/ravenwood_retail.py"""
from math import atan2, cos, hypot, pi, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, loft, rounded = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "loft", "rounded")
)
sides = (-1, 1)
ink, glass, reflection = "211e39", "284161", "48959d"
oak, bark, ivory, honey = "c47843", "6e3c36", "fff0c1", "f9b843"
fir, jade, lime, poppy, berry = "125054", "299582", "9ecd44", "ef4641", "a12742"
aubergine, violet, orchid, rose = "45295f", "704886", "cb84e5", "f25393"
mint, silver = "79e5e3", "bcc4d3"


def plaque(outline, z, depth, color):
    loft([[(x,t,y) for x,y in outline] for t in (z,z+depth)],color,"z")


def fascia(shop):
    # All skins sit outside the shared 10 x 8 m walls. Keep both doors and
    # the full two-metre window opening (x = -4 to -2) clear below the header.
    trim, dark, lamp = (ivory,fir,"MarketLight") if shop else (silver,aubergine,"ArcadeIce")
    box(0,2.88,0,10.55,.24,8.52,ink,.07)
    for s in sides:
        for t in sides:
            box(5*s,1.42,4*t,.35,2.84,.39,dark)
            box(5*s,.29,4*t,.43,.58,.47,trim)
            box(5.18*s,1.63,4*t,.05,1.91,.083,lamp)
        box(s*5.16,1.48,0,.082,2.08,7.27,dark)
        for i in range(-3,4):
            z = i*1.01
            box(s*5.21,1.47,z,.05,1.79,.925,glass if i%2 else "365578")
            box(s*5.24,2.12,z,.035,.28,.91,reflection if shop else violet)
            box(s*5.26,1.94,z,.05,.058,.97,trim)
        for y in (.49,2.46):
            box(s*5.21,y,0,.26,.14,7.32,trim)
        box(s*5.27,2.62,0,.14,.085,7.66,lamp)
        box(3*s,1.42,-4.16,3.54,2.24,.084,dark)
        for i in (-1,0,1):
            box(3*s+i*1.09,1.52,-4.22,1,1.67,.05,glass)
            box(3*s+i*1.09,2.17,-4.26,1,.25,.04,reflection)
        box(3*s,.64,-4.24,3.5,.11,.14,trim)
        box(0,2.63,4.14*s,9.78,.27,.25,dark)
        box(0,2.63,4.28*s,2.23,.079,.05,lamp)
        for x in (-4.49,-1.5,1.38,4.65):
            box(x,1.35,4.17*s,.34,2.7,.1,dark)
            box(x,1.54,4.24*s,.1,1.73,.048,trim)
    box(3,1.42,4.18,2.97,2.15,.095,ink)
    for i in (-1,0,1):
        box(3+i*.93,1.43,4.24,.89,1.94,.04,glass)
        box(3+i*.93,2.19,4.28,.78,.053,.08,lamp)
    box(3,.51,4.29,3.06,.21,.33,trim,.04)


def fruit(x,y,z,r,color):
    spindle(x,y,z,[(-r,.43*r),(-.28*r,r),(.51*r,.93*r),(.91*r,.55*r)],color,7)


def market():
    fascia(True)
    # Hipped copper roof with raised monitor, folded seams and transom glazing.
    def hip(w,d,y,h,color):
        for i in range(4):
            a,b = i/4,(i+1)/4
            loft([rounded(0,y+h*k,0,w-2.1*k+.13,d-2.1*k+.13,.04) for k in (a,b)],
                 color if i%2 else "297475")
            loft([rounded(0,y+h*k,0,w-2.1*k+.21,d-2.1*k+.21,.04) for k in (a,a+.066)],fir)
        for i in range(-int(w/2-1),int(w/2)):
            for s in sides:
                loft([rounded(i,y+h*k+.023,s*(d/2-1.05*k+.08),.067,.09,0)
                      for k in (0,1)],"6ab29b")
    hip(10.43,8.4,2.99,.74,"328489")
    box(0,4,0,6.42,.6,3.39,fir)
    for s in sides:
        for i in range(-4,5):
            box(.69*i,4,s*1.708,.59,.37,.036,"MarketLight" if i%3 else reflection)
        for i in range(-2,3):
            box(3.22*s,4,i*.62,.034,.38,.53,reflection)
    box(0,4.28,0,6.88,.124,3.73,ivory)
    hip(6.76,3.66,4.33,.46,"329182")

    # Curved canvas strips with individual scallops and a rolled hem.
    for i in range(17):
        x = (i-8)*.6
        color = poppy if i%2==0 else ivory
        profile = [(4.1,3.02),(4.59,2.964),(4.93,2.82),(5.16,2.62),
                   (5.16,2.54),(4.89,2.74),(4.56,2.88),(4.1,2.94)]
        loft([[(y,t,z) for z,y in profile] for t in (x-.3,x+.3)],color,"x")
        edge = [(x-.3,2.62),(x+.3,2.62)]+[
            (x+.3*cos(i*pi/8),2.532-.098*sin(i*pi/8)) for i in range(9)]
        plaque(edge,5.114,.062,color)
    box(0,3.53,4.16,9.59,1.32,.37,bark,.16)
    box(0,3.55,4.35,9.44,1.22,.13,honey,.11)
    box(0,3.55,4.44,9.25,1.07,.08,fir,.09)
    for x in (-4.32,3.71,4.02,4.33):
        wheel(x,3.55,4.495,.088,.05,"MarketLight")
    # Twin-lobed apple with a carved leaf and cream highlight.
    wheel(-3.31,3.72,4.51,.91,.15,ivory)
    wheel(-3.31,3.72,4.6,.81,.085,berry)
    for s in sides:
        spindle(-3.31+s*.195,3.6,4.7,[(-.54,.12),(-.25,.32),(.11,.395),(.35,.29),(.46,.13)],poppy)
    box(-3.32,4.09,4.72,.083,.46,.095,bark,roll=.28)
    plaque([(-3.32,4.09),(-3.14,4.38),(-2.78,4.42),(-2.94,4.16)],4.71,.095,lime)
    box(-3.66,3.8,5.03,.095,.2,.04,ivory,roll=-.34)
    for i,tint in enumerate((poppy,lime,honey)):
        x = 2.07+i*.93
        for j in range(4):
            fruit(x-.31+j*.206,.855,4.34,.113,tint)
        for k in range(2):
            box(x,.65+.12*k,4.452,.899,.1,.047,oak)
        box(x,1.63,4.31,.027,.93,.027,bark)
        spindle(x,1.19,4.31,[(0,.224),(.17,.072)],honey,8)
        wheel(x,1.17,4.33,.09,.13,"MarketLight")
    mesh("MarketHall")


def mall():
    fascia(False)
    # Ribbed barrel-vault atrium. Each glass lane has a different reflection.
    box(0,3.09,0,10.25,.21,8.32,aubergine)
    for s in sides:
        box(4.44*s,3.32,0,1.51,.28,8.26,violet,.11)
        for x in (4.01,4.86):
            box(x*s,3.471,0,.074,.047,8.13,"ArcadePink")
        for i in range(-3,4):
            box(s*4.44,3.48,i,.67,.06,.71,ink)
            for j in range(-1,2):
                box(s*4.44,3.52,i+.18*j,.52,.039,.084,silver)
        box(0,3.35,s*3.97,7.99,.44,.28,ink)
    for i in range(-5,5):
        a,b = i*pi/10,(i+1)*pi/10
        x,y = 3.74*(sin(a)+sin(b))/2,3.24+1.33*(cos(a)+cos(b))/2
        dx,dy = 3.74*(sin(b)-sin(a)),1.33*(cos(b)-cos(a))
        color = [glass,"355778","5189a3","74bbbe","487cac"][abs(i if i>=0 else -i-1)]
        box(x,y,0,hypot(dx,dy)+.01,.108,7.8,color,roll=atan2(dy,dx))
        box(3.74*sin(a),3.29+1.33*cos(a),0,.072,.094,7.88,ink)
        for z in (-3.82,-1.95,0,1.95,3.82):
            box(x,y+.045,z,hypot(dx,dy)+.034,.16,.124,"ArcadeIce" if not z else violet,
                roll=atan2(dy,dx))
    arch = [(3.74*sin(i*pi/10),3.24+1.33*cos(i*pi/10)) for i in range(-5,6)]
    for z in (-3.96,3.81):
        plaque(arch,z,.16,aubergine)
    # Stepped Deco shoulders, marquee bulbs, and a crescent cut from two arcs.
    for s in sides:
        for i in range(3):
            x = s*(4.88-.29*i)
            h = 3.89+i*.42
            box(x,h/2,4.22,.31,h,.42,violet if i==1 else aubergine)
            box(x,h/2+.24,4.45,.068,h-.69,.074,"ArcadePink" if i==1 else "ArcadeIce")
            box(x,h,4.22,.32,.115,.48,silver)
    for w,h in ((7.98,4.29),(6.13,4.58),(4.16,4.89),(2.81,5.17)):
        box(0,h-.71,4.1,w,1.42,.51,aubergine)
        box(0,h,4.19,w,.083,.54,"ArcadePink")
    box(0,3.64,4.46,8.14,1.39,.33,orchid,.13)
    box(0,3.64,4.63,7.94,1.24,.105,ink,.06)
    for w,y,d,col in [(8.1,2.87,1.55,ink),(7.81,2.764,1.51,"ArcadeIce"),(7.59,2.67,1.48,violet)]:
        box(0,y,4.5,w,.116,d,col,.285)
    for i in range(-13,14):
        wheel(i*.255,2.665,5.25,.046,.054,"ArcadePink")
    wheel(0,4.99,4.44,.925,.27,"ArcadeIce")
    wheel(0,4.99,4.61,.841,.14,ink)
    moon = [(.647*cos(a),4.99+.647*sin(a)) for a in (1.765+i*.2175 for i in range(19))]
    moon += [(.38+.632*cos(a),5.24+.632*sin(a)) for a in (4.8-i*.196 for i in range(12))]
    plaque(moon,4.69,.097,"ArcadePink")
    for x,y,k in ((.33,5.23,.24),(.64,4.93,.117),(-.07,5.39,.088)):
        plaque([(x+k*r*cos(a*pi/4),y+k*r*sin(a*pi/4)) for a,r in enumerate([.85,.3,1,.3]*2)],
               4.7,.09,"ArcadeIce")
    # Fashion display behind the east mullions.
    for i,color in enumerate((rose,mint,orchid)):
        x = 2.07+i*.93
        spindle(x,.62,4.343,[(0,.148),(.077,.148),(.094,.035),(.99,.035)],silver,8)
        spindle(x,.93,4.343,[(0,.293),(.37,.105),(.59,.19),(.667,.094)],color,7)
        spindle(x,1.59,4.343,[(0,.1),(.26,.1)],silver,8)
        wheel(x,1.82,4.35,.17,.22,ivory)
    mesh("MidnightArcade")


def star(x,y,z,r,color):
    plaque([(x+r*k*cos(i*pi/4),y+r*k*sin(i*pi/4)) for i,k in enumerate([.79,.31,1,.31]*2)],
           z,.031,color)


def citrus(x,y,z,r):
    wheel(x,y,z,r,.05,honey)
    wheel(x,y,z+.03,.87*r,.04,ivory)
    for i in range(8):
        a = i*pi/4
        plaque([(x+k*r*cos(a+b),y+k*r*sin(a+b)) for k,b in
                ((.13,0),(.72,-.32),(.78,0),(.72,.32))],z+.05,.022,"ff7a28")


def liner(shop):
    dark, accent, trim = (fir,jade,ivory) if shop else (ink,violet,"ArcadeIce")
    box(0,1.42,.145,3.98,2.52,.04,"efc882" if shop else aubergine)
    box(0,.52,.163,3.98,.97,.034,dark)
    for i in range(8):
        box((i-3.5)*.49,.574,.185,.446,.641,.019,accent)
    for y,h,color in ((.114,.137,dark),(.965,.046,trim),(1.044,.086,dark),(2.559,.046,trim),(2.67,.147,dark)):
        box(0,y,.176,3.98,h,.071,color)
    if shop:
        for i in range(16):
            x = (i-7.5)*.245
            plaque([(x-.121,2.56),(x+.121,2.56),(x+.121,2.39),(x,2.33),(x-.121,2.39)],
                   .177,.022,poppy if i%2 else ivory)
    else:
        for i in range(-3,4):
            box(i*.49,1.815,.171,.034,1.44,.029,violet)
            box(i*.49,1.795,.193,.15,.15,.027,orchid,roll=pi/4)
    mesh("MarketLiner" if shop else "MidnightLiner")

    wheel(0,1.799,.221,.651,.071,dark)
    wheel(0,1.799,.268,.587,.048,accent)
    if shop:
        citrus(0,1.79,.308,.461)
    else:
        star(0,1.799,.302,.487,"ArcadePink")
        for s in sides:
            star(s*.805,1.8,.213,.16,"ArcadeIce")
    mesh("MarketCitrus" if shop else "MidnightStar")


def produce():
    # Screen-printed fruit triptych over the till, offset away from the hide spot.
    for i,color in enumerate((jade,berry,fir)):
        x = -.19+i*.78
        box(x,1.77,.223,.741,1.126,.101,bark)
        box(x,1.77,.281,.667,1.054,.031,ivory)
        box(x,1.77,.304,.599,.975,.024,color)
        if i==0:
            for s in sides:
                wheel(x+s*.092,1.744,.344,.153,.049,poppy)
            box(x,1.929,.351,.037,.189,.04,bark,roll=-.29)
            plaque([(x,1.95),(x-.081,2.079),(x-.215,2.08),(x-.15,1.975)],.351,.026,lime)
        elif i==1:
            citrus(x,1.805,.33,.265)
        else:
            for r,tint,z in ((.275,lime,.321),(.235,ivory,.342),(.21,poppy,.363)):
                plaque([(x+r*cos(a),1.947-r*sin(a)) for a in (j*pi/12 for j in range(13))],z,.025,tint)
            for j in range(-1,2):
                box(x+j*.087,1.83+j*j*.047,.395,.026,.057,.024,ink,roll=j*.47)
        for y,w in ((1.433,.317),(1.359,.193)):
            box(x,y,.328,w,.027,.02,ivory)
    mesh("MarketProduce")

    # A shallow recessed dairy case: bottle shoulders, shelf lights and price tabs.
    box(.36,1.306,.228,2.65,2.371,.124,fir,.052)
    box(.36,1.196,.295,2.44,1.93,.041,glass)
    box(.36,2.31,.316,2.51,.19,.074,ivory)
    for i in range(-2,3):
        box(.36+i*.421,2.315,.361,.271,.067,.028,jade if i else poppy)
    for row in range(3):
        y = .312+row*.61
        box(.36,y,.356,2.47,.077,.212,silver)
        box(.36,y+.52,.35,2.39,.029,.056,"MarketLight")
        for i in range(9):
            x = .36+(i-4)*.254
            col = (ivory,mint,honey,poppy,lime)[(i//3+row)%5]
            spindle(x,y,.384,[(.039,.098),(.318,.098),(.386,.046),(.433,.046)],col,8)
            spindle(x,y,.384,[(.422,.057),(.477,.057)],jade if not row else berry,8)
            box(x,y+.213,.48,.121,.108,.023,fir if row==1 else ivory)
        for x in (-.4,.36,1.12):
            box(x,y,.469,.204,.082,.021,honey)
    mesh("MarketChiller")


def fashion():
    # Oversized high-top in profile, framed in electric piping.
    box(.59,1.779,.201,2.52,1.427,.057,ink)
    box(.59,1.779,.24,2.46,1.364,.086,"ArcadePink")
    box(.59,1.779,.292,2.36,1.269,.067,ink)
    plaque([(-.154,1.446),(-.116,2.099),(.407,2.153),(.598,1.899),
            (.979,1.725),(1.308,1.685),(1.432,1.494)],.331,.059,orchid)
    plaque([(-.197,1.514),(.622,1.461),(1.437,1.539),(1.387,1.382),
            (.616,1.303),(-.197,1.364)],.374,.046,"ArcadeIce")
    plaque([(-.109,1.524),(.13,1.736),(.642,1.571),(.956,1.694),(.627,1.475)],.395,.044,rose)
    wheel(.142,1.923,.414,.173,.051,aubergine)
    star(.142,1.923,.45,.133,"ArcadePink")
    for i in range(4):
        box(.396+i*.114,2.019-i*.075,.411,.052,.18,.043,ivory,roll=-.49)
    star(1.284,2.08,.334,.199,"ArcadeIce")
    star(1.561,1.901,.334,.102,"ArcadePink")
    mesh("MidnightSneaker")

    box(.34,1.395,.214,2.653,2.14,.093,ink)
    box(.34,2.368,.29,2.721,.093,.173,"ArcadeIce")
    box(.34,.38,.301,2.726,.119,.237,orchid)
    for i,color in enumerate((rose,mint,orchid)):
        x = -.51+i*.85
        box(x,1.381,.266,.783,1.768,.021,aubergine)
        box(x,2.143,.343,.035,.317,.046,honey)
        for s in sides:
            box(x+s*.127,1.999,.35,.307,.041,.046,honey,roll=-s*.443)
        plaque([(x+u,y) for u,y in [(-.274,1.939),(-.115,1.992),(0,1.871),(.115,1.992),
                (.274,1.939),(.157,1.44),(.35,.808),(-.35,.808),(-.157,1.44)]],.36,.1,color)
        box(x,1.439,.462,.357,.084,.025,ink)
        box(x,1.439,.481,.106,.106,.029,honey,roll=pi/4)
        box(x,.852,.466,.685,.037,.021,ivory)
    mesh("MidnightBoutique")


def fixtures(shop):
    dark, trim = (fir,ivory) if shop else (aubergine,mint)
    # Double-sided rack; authored at two metres, fitted to the actual propping.
    box(0,.82,0,1.97,1.61,.083,dark)
    for s in sides:
        box(s*.946,.83,0,.088,1.66,.97,dark)
    for row in range(3):
        y = .14+row*.53
        box(0,y,0,1.99,.105,.996,trim)
        for s in sides:
            for i in range(5):
                x = .35*(i-2)
                tint = [poppy,honey,jade,rose,mint][(row+i)%5]
                if shop and row%2:
                    box(x,y+.24,s*.27,.273,.364,.26,tint)
                    box(x,y+.246,s*.409,.181,.178,.025,ivory)
                elif shop:
                    spindle(x,y+.053,s*.26,[(0,.131),(.338,.131)],tint,8)
                    spindle(x,y+.176,s*.26,[(0,.135),(.096,.135)],ivory,8)
                    spindle(x,y+.384,s*.26,[(0,.136),(.042,.136)],silver,8)
                else:
                    # High-tops with contrast laces, toe and sole.
                    box(x,y+.112,s*.27,.22,.11,.41,ivory)
                    loft([rounded(x,y+h,s*z,.222,d,0) for h,z,d in ((.167,.26,.38),(.26,.235,.33))],tint)
                    box(x,y+.288,s*.166,.213,.228,.195,tint)
                    for k in range(2):
                        box(x,y+.268,s*(.291+.068*k),.13,.027,.039,ivory)
    box(0,1.655,0,2,.122,1,dark,.043)
    box(0,1.727,0,1.8,.031,.13,trim)
    mesh("MarketAisle" if shop else "MidnightAisle")

    box(0,.46,0,1.23,.87,.71,bark if shop else ink)
    for i in range(4):
        box(0,.168+i*.218,0,1.25,.148,.751,oak if shop else violet)
    for s in sides:
        box(.545*s,.505,0,.109,.966,.79,dark)
    box(0,.939,0,1.3,.114,.8,trim,.04)
    box(0,.999,0,1.19,.014,.7,dark)
    box(0,.82,.39,.39,.185,.02,honey)
    if shop:
        box(.377,1.076,0,.453,.14,.574,ink,.042)
        box(.377,1.156,0,.424,.064,.536,ivory)
        box(.377,1.28,-.163,.438,.261,.162,fir,.046)
        box(.377,1.3,-.08,.345,.118,.028,"MarketLight")
        for i in range(3):
            for j in range(3):
                box(.268+.108*i,1.196,.006+.087*j,.087,.033,.066,poppy if i==2 else jade)
    mesh("MarketBin" if shop else "MidnightCounter")
    if shop:
        for i,col in enumerate((poppy,lime,honey)):
            x = -.478+.229*i
            for j in range(-1,2):
                fruit(x,1.11,.211*j,.109,col)
            fruit(x,1.265,.05,.106,col)
        mesh("MarketHarvest")
    else:
        for x,z,h,color in ((-.341,-.066,.512,rose),(.306,-.108,.63,orchid),(.042,.195,.357,mint)):
            loft([rounded(x,y,z,w,.229,.023) for y,w in ((1.01,.36),(1+h,.426))],color)
            for s in sides:
                box(x+s*.092,h+1.062,z,.035,.15,.04,honey)
            box(x,h+1.139,z,.207,.04,.04,honey)
            box(x,1+h*.5,z+.12,.145,.145,.026,ivory,roll=pi/4)
        mesh("MidnightBags")

    # Mosaic floor and inset entrance mats remain when the roof cuts away.
    box(0,.015,0,9.76,.006,7.76,bark if shop else ink)
    for i in range(12):
        for j in range(10):
            colors = ("b98769","dda982") if shop else ("605075","665787")
            box((i-5.5)*.81,.02,(j-4.5)*.772,.795,.006,.757,colors[(i+j)%2])
    for s in sides:
        box(0,.026,3.38*s,1.97,.008,.91,dark)
        for i in (-1,0,1):
            box(0,.032,3.38*s+.175*i,1.64,.005,.056,trim)
        box(4.36*s,.027,0,.091,.005,6.27,trim if shop else orchid)
        for t in sides:
            box(2.94*s,.027,3.09*t,2.82,.005,.091,trim if shop else orchid)
    if not shop:
        for r,y,col in ((1.19,.025,orchid),(1.12,.03,ink),(.92,.035,violet),(.83,.04,aubergine)):
            spindle(1.7,y,1.83,[(0,r),(.004,r)],col,32)
        loft([[(1.7+k*cos(i*pi/8),y,1.83+k*sin(i*pi/8)) for i,k in enumerate([.97,.28,.59,.28]*4)]
              for y in (.043,.048)],mint)
    mesh("MarketTile" if shop else "MidnightTile")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("MarketLight","ffba50",2.3)
    material("ArcadeIce","6bfffa",2.2)
    material("ArcadePink","ff3895",2.5)
    market()
    mall()
    liner(True)
    liner(False)
    produce()
    fashion()
    fixtures(True)
    fixtures(False)
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/ravenwood_retail.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
