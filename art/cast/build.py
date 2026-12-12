"""Rebuild the cast GLBs in a fresh Blender scene (factory startup only).

For just Clown through Mime: blender -b --factory-startup -P art/cast/build.py -- --specials-only
For just The Ringmaster: blender -b --factory-startup -P art/cast/build.py -- --ringmaster-only

Author in Godot axes: X across the face, Y up, Z forward. Each Part is a
single vertex-painted mesh with its own anatomical pivot. All coordinates
are absolute here; localize them only at the Blender boundary.
"""
import sys
from math import cos, sin, tau, copysign
from pathlib import Path

import bpy
from mathutils import Vector as V, Euler

OUTPUT = Path(__file__).resolve().parents[2] / "models" / "cast"
INK, CREAM, GOLD = "301927", "ffebc9", "ffb73c"
HAIR, SILVER, SKIN = "fff4f0", "b7afc6", "ffb673"
PLUM, PURPLE = "7e337a", "ad4b9d"


def rgb(hex_code):
    return tuple((int(hex_code[i:i+2], 16) / 255) ** 2.2 for i in [0, 2, 4])


def curve(x, exponent):
    return copysign(abs(x) ** exponent, x)


def xyz(v):
    return (v.x, -v.z, v.y)


class Part:
    def __init__(self, name, at, parent=None):
        self.name, self.at, self.parent = name, V(at), parent
        self.verts, self.faces, self.paint = [], [], []
        self.glow = set()
        parts.append(self)

    def loft(self, rings, color, glow=False, closed=True, caps=True):
        """Join successive contours; preserve separate silhouettes at seam lines."""
        first, n = len(self.verts), len(rings[0])
        base = rgb(color)
        for i, row in enumerate(rings):
            for point, value in row:
                self.verts.append(xyz(V(point) - self.at))
                self.paint.append([min(1.0, c * value) for c in base] + [1.0])
            if i:
                a = first + (i-1)*n
                for j in range(n if closed else n-1):
                    b, c = a+j, a+(j+1)%n
                    if glow:
                        self.glow.add(len(self.faces))
                    self.faces.append((b, c, c+n, b+n))
        if caps:
            self.faces.extend([tuple(reversed(range(first, first+n))), tuple(range(len(self.verts)-n, len(self.verts)))])

    def profile(self, color, rows, at=(0,0,0), rot=(0,0,0), power=1,
                n=16, cut=0, pleats=0, glow=False):
        # Rows: height, half-width, half-depth, forward offset, paint brightness.
        rings = []
        rotation = Euler(rot).to_matrix()
        for y, rx, rz, z, value in rows:
            ring = []
            for j in range(n):
                t = cut + (tau - 2*cut)*j/(n-1 if cut else n)
                wave = cos(t*10)
                r = 1 + pleats*wave
                point = V((rx*curve(sin(t), power)*r, y, z+rz*curve(cos(t), power)*r))
                ring.append((rotation @ point + V(at), value*(1+3*pleats*wave)))
            rings.append(ring)
        self.loft(rings, color, glow, not cut, not cut)

    def oval(self, color, at, size, rot=(0,0,0), power=1, n=14, glow=False):
        rx, ry, rz = size
        rows = []
        for i in range(9):
            a = (i-4)*0.373
            r = curve(cos(a), power)
            rows.append((ry*curve(sin(a), power), rx*r, rz*r, 0, 0.89+0.11*sin(a)))
        self.profile(color, rows, at, rot, power, n, glow=glow)

    def sweep(self, color, path, n=9):
        # Transport the section along the curve without twisting.
        points = [V(p[:3]) for p in path]
        guide = V((1,0,0))
        rings = []
        for i, center in enumerate(points):
            tangent = (points[min(i+1, len(points)-1)] - points[max(i-1, 0)]).normalized()
            if abs(guide.dot(tangent)) > 0.97:
                guide = V((0,0,1))
            side = guide.cross(tangent).normalized()
            guide = tangent.cross(side)
            radius = path[i][3]
            ring = []
            for j in range(n):
                a = j*tau/n
                v = guide*sin(a) + side*cos(a)
                ring.append((center + v*radius, 0.88+0.12*v.y))
            rings.append(ring)
        self.loft(rings, color)

    def bake(self):
        mesh = bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.verts, [], self.faces)
        mesh.update()
        mesh.materials.append(paint)
        if self.glow:
            mesh.materials.append(light)
        for poly in mesh.polygons:
            poly.use_smooth = len(poly.vertices) == 4
            if poly.index in self.glow:
                poly.material_index = 1
        attr = mesh.color_attributes.new(name="Dye", type="BYTE_COLOR", domain="POINT")
        for sample, color in zip(attr.data, self.paint):
            sample.color = color
        self.obj = bpy.data.objects.new(self.name, mesh)
        bpy.context.collection.objects.link(self.obj)
        if self.parent:
            self.obj.parent = self.parent.obj
        self.obj.location = xyz(self.at - self.parent.at if self.parent else self.at)


def legs(granny, denim, clown=False, striped=False):
    for s, suffix in [(-1, "L"), (1, "R")]:
        x = s*(0.229 if granny else 0.235)
        leg = Part("Left" if s < 0 else "Right", (x,.62,0))
        r = .105 if granny else .164
        leg.profile(SKIN if granny else denim, [
            (.26,r*.88,r,.01,.8),(.32,r,r,.025,1),(.48,r*.99,r,0,1),
            (.61,r*1.12,r*1.05,0,.68),(.73,r*.83,r,-.01,.5)], (x,0,0))
        if striped:
            for y in (.378,.495):
                leg.profile("f33259",[(y,.176,.177,.012,.82),(y+.055,.181,.178,.006,1)],(x,0,0))
        boot = Part("Boot"+suffix, (x,.31,.025), leg)
        boot.profile(CREAM if granny else denim, [
            (.15,r,r,0,.65),(.21,r*1.1,r*1.07,0,.85),(.225,r*1.1,r*1.07,0,1),
            (.24,r*1.01,r,0,.65),(.27,r*1.12,r*1.1,.01,1),(.32,r*1.08,r*1.07,.02,.94),
            (.36,r*.98,r*1.04,.02,.84)], (x,0,0))
        shoe = (x,0,.04)
        turn = (0,s*.14,0)
        boot.profile("321e25", [
            (.005,.16,.241,.023,.55),(.018,.18,.263,.023,.7),
            (.068,.182,.264,.023,1),(.08,.174,.259,.023,1)], shoe, turn, .68)
        boot.profile("86432a" if granny else "853c2a", [
            (.072,.168,.252,.023,.55),(.09,.177,.252,.023,.87),(.146,.168,.236,.014,1),
            (.188,.146,.208,.008,1),(.209,.136,.17,-.034,.92),(.225,.11,.11,-.055,.74)], shoe, turn, .78)
        boot.oval("a95834", (x+s*.018,.19,.139), (.14,.033,.065), (.38,s*.14,0), .54, 10)
        if clown:
            boot.oval("e62a45",(x+s*.06,.133,.252),(.203,.129,.251),turn,.77)
            boot.oval(GOLD,(x+s*.046,.253,.25),(.076,)*3,n=10)


def granny_head(chest):
    h = Part("Head", (0,1.71,.045), chest)
    h.profile(SKIN, [
        (1.545,.112,.187,.105,.62),(1.57,.246,.293,.074,.8),(1.63,.304,.35,.046,.99),
        (1.714,.34,.368,.04,1),(1.82,.347,.36,.038,1),(1.944,.344,.364,.02,.94),
        (2.116,.342,.342,.012,1),(2.245,.314,.295,.01,.89),(2.29,.21,.23,0,.74)], power=.83,n=28)
    h.oval(SILVER,(0,1.985,-.114),(.464,.48,.41),n=28)
    # Twisted chignon and silver swept waves.
    h.oval("e2dce5",(0,2.38,-.228),(.287,.195,.263),n=20)
    for i in range(7):
        a = i*tau/7
        h.oval(HAIR,(.131*sin(a),2.412,-.209+.132*cos(a)),(.157,.2,.17),(.26,a,.26))
    for s in (-1,1):
        h.oval("d9d4e0",(.343*s,2.063,-.045),(.163,.237,.35),(.22,.03*s,.38*s))
        h.oval("f1e7eb",(.257*s,2.237,.072),(.164,.244,.314),(-.176,.21*s,.85*s))
        h.oval(SKIN,(.352*s,1.791,.108),(.113,.119,.084))
        h.oval("e58a5d",(.38*s,1.791,.174),(.052,.073,.024),(0,s*.25,0))
        h.oval(GOLD,(.372*s,1.707,.173),(.039,.042,.034),n=10)
        h.oval("b47158",(.148*s,1.911,.354),(.114,.122,.057))
        h.oval("fff9e4",(.148*s,1.91,.37),(.111,.118,.074))
        h.oval("35202a",(.111*s,1.911,.435),(.049,.066,.027))
        h.oval("ffffff",(.111*s-.016,1.946,.457),(.013,.014,.008),n=8)
        h.sweep("8c7c88",[(s*x,y,z,r) for x,y,z,r in [
            (.05,2.025,.39,.01),(.091,2.047,.375,.026),(.16,2.088,.35,.028),
            (.192,2.103,.339,.024),(.232,2.09,.322,.004)]])
        h.sweep("512c20",[(s*.196+.155*cos(t*tau/32),1.914+.156*sin(t*tau/32),.449,.018) for t in range(33)])
        h.sweep("512c20",[(s*.347,1.931,.444,.022),(s*.38,1.931,.415,.022),
                          (s*.381,1.931,.125,.02),(s*.383,1.912,.035,.017)])
        h.oval("ef926d",(.239*s,1.741,.336),(.053,.023,.01),(0,.66*s,0),n=10)
    h.oval(HAIR,(0,2.333,.204),(.221,.163,.252),(-.2,0,0),n=20)
    h.sweep("512c20",[(-.053,1.911,.444,.019),(0,1.928,.449,.019),(.053,1.911,.444,.019)])
    h.oval("ff9c6a",(0,1.801,.43),(.076,.063,.078))
    h.sweep("713429",[(.024*i,1.673+.0015*i*i,.415-.00057*i*i,.005 if abs(i)==5 else .008) for i in range(-5,6)])


def granny():
    legs(True, "")
    chest = Part("Chest",(0,.69,0))
    chest.profile("5d3740", [
        (.45,.464,.351,0,.7),(.458,.486,.365,0,.87),(.496,.482,.364,0,1),
        (.663,.447,.331,0,.94),(.88,.365,.288,0,.82),(1.074,.304,.243,0,.6)], n=40, pleats=.015)
    chest.profile(CREAM, [
        (.95,.28,.266,.018,.8),(1.042,.305,.247,.025,.75),(1.23,.302,.255,.033,1),
        (1.356,.323,.234,.02,.94),(1.453,.254,.18,.011,.72),(1.5,.148,.154,0,.72)])
    chest.profile(PLUM, [
        (.77,.432,.346,0,.54),(.787,.43,.346,0,.9),(.829,.423,.338,0,.83),
        (.841,.417,.33,0,1),(1.071,.339,.28,0,.88),(1.25,.354,.287,.01,1),
        (1.397,.382,.26,0,1),(1.488,.303,.205,0,.9),(1.542,.137,.144,0,.65)],n=32,cut=.553)
    chest.profile("663537",[(1.026,.328,.275,.021,.7),(1.078,.328,.274,.021,1)])
    chest.oval(CREAM,(0,.884,.318),(.219,.185,.045),(-.195,0,0),.35)
    chest.oval(SKIN,(0,1.494,0),(.163,.138,.159))
    # Apron bow, visible even when the player aims away from the camera.
    for s in (-1,1):
        chest.oval(CREAM,(.096*s,1.066,-.298),(.092,.049,.041),(0,0,.27*s),.79)
        chest.oval("f1d8b7",(.06*s,.979,-.317),(.034,.12,.021),(.28,0,s*.394),.48)
    chest.oval(CREAM,(0,1.053,-.32),(.051,.05,.038))
    for s in (-1,1):
        chest.oval("fff4df",(.078*s,1.418,.212),(.085,.096,.033),(-.49,0,.55*s),.49)
        chest.oval("914183",(.323*s,.942,.184),(.076,.097,.022),(-.23,.95*s,.21*s),.44)
        chest.sweep(PURPLE,[(x*s,y,z,r) for x,y,z,r in [
            (.225,.79,.295,.018),(.175,1.07,.241,.021),(.19,1.26,.248,.021),(.186,1.41,.22,.022),
            (.124,1.474,.174,.017)]])
        for i in range(5):
            chest.oval("cb9871",(.186*s,.751+.057*i,.388-.011*i),(.005,.016,.005),n=6)
    for i in range(3):
        chest.oval("dda965",(0,1.136+.095*i,.29),(.026,.028,.021),n=10)
    granny_head(chest)
    grip = Part("Grip",(0,1.34,.026),chest)
    for s, elbow, wrist in [(-1,(-.464,1.04,.214),(-.32,1.037,.444)),
                             (1,(.47,1.037,.286),(.028,1.034,.747))]:
        grip.oval(PURPLE, (s*.332,1.306,.028),(.156,.151,.158))
        a, b = V(elbow), V(wrist)
        midpoint = a.lerp(b,.55)
        grip.sweep(PURPLE,[(s*.254,1.42,.006,.071),(s*.356,1.369,.038,.15),
                          (s*.411,1.261,.09,.157),(*a,.147),(*midpoint,.142),(*a.lerp(b,.84),.127)],14)
        grip.sweep(PLUM,[(*a.lerp(b,.74),.128),(*a.lerp(b,.81),.14),(*b,.119)],14)
        grip.oval(SKIN,(b.x-.027,1.053,b.z+.069),(.115,.118,.123))
        for i in range(3):
            grip.oval("ffb977",(b.x-.073,1.017+i*.049,b.z+.145),(.086,.033,.052),(0,-.34,0),.82,10)
        grip.oval("ffbd7d",(b.x-.064,1.139,b.z+.045),(.073,.055,.091),(0,.22,0))
    jam_caster(grip)
    confectionery(grip)
    blueberry(grip)
    pepper(grip)
    lime(grip)
    cherry(grip)
    melon(grip)
    fizz(grip)


def melon(grip):
    p = orchard_prop("Melon", grip, "096554")
    x, y = -.202, 1.18
    p.oval("17334b",(x,y,.61),(.246,.219,.31),power=.55)
    p.oval(GOLD,(x,y,.86),(.25,.23,.09),power=.68)
    p.oval("42cd5d",(x,y,.99),(.236,.224,.24))
    for i in range(8):
        a = i*tau/8
        p.oval("b3ed45",(x+.20*cos(a),y+.19*sin(a),.99),
               (.045,.038,.175),(0,0,a),n=10)
    p.oval("047c4d",(x,y+.208,.608),(.187,.182,.183))
    for s in (-1,1):
        # A thick watermelon slice on either cheek.
        for dx, r, color in [(.197,.181,"65df41"),(.216,.155,CREAM),(.23,.135,"ff314d")]:
            p.oval(color,(x+s*dx,y,.577),(.06,r,r))
        for j in range(3):
            p.oval(INK,(x+.291*s,y+.043*cos(j*2.1),.577+.068*sin(j*2.1)),
                   (.012,.026,.014),(j*.5,0,0),n=8)
        p.oval("97dc28",(x+.069*s,y+.374,.61),(.115,.046,.062),(0,0,.62*s))


def fizz(grip):
    p = orchard_prop("Fizz", grip, "153274")
    x, y = -.202, 1.20
    p.oval("0566ba",(x,y,.72),(.223,.227,.536),power=.56)
    p.oval("22d7ef",(x,y,.71),(.238,.239,.252),power=.47)
    for z in (.27,.436,.98,1.135):
        p.oval("291e54",(x,y,z),(.249,.247,.067),power=.56)
        p.oval(GOLD,(x,y,z+.03),(.255,.253,.03),power=.69)
    p.oval("eb2870",(x,y,1.201),(.181,.181,.177))
    for s in (-1,1):
        p.oval("df175a",(x+s*.21,y,.708),(.061,.177,.177))
        for j in range(4):
            p.oval(CREAM,(x+s*.268,y,.708),(.012,.139 if j%2 == 0 else .091,.029),
                   (j*tau/8,0,0),.7,10)
        p.oval("ff4086",(x+s*.122,y+.168,.32),(.061,.175,.113),(-.49,0,0),.55)
    for i in range(3):
        p.oval("94fbff",(x,y+.222,.575+i*.126),(.054,.051+i*.016,.051))


def cherry(grip):
    """Cherry soda enamel, a cream scalloped edge and a double cherry badge."""
    p = orchard_prop("Cherry", grip, "a21142")
    x, y = -.202, 1.18
    navy, red, mint = "23233e", "fa204d", "36f1bc"
    p.oval(navy,(x,y,.69),(.225,.216,.33),power=.42)
    p.oval(red,(x,y,.67),(.241,.226,.266),power=.48)
    p.oval(GOLD,(x,y,.93),(.18,.192,.055),power=.44)
    p.oval(navy,(x,y,1.31),(.063,.155,.49),power=.5,n=24)
    for side in (-1,1):
        p.oval("ffd987",(x+.062*side,y,1.31),(.013,.109,.422),power=.56)
        p.oval("de2548",(x+.075*side,y,1.32),(.009,.051,.33),power=.56)
        for i in range(7):
            p.oval(CREAM,(x,y+side*.155,1+i*.105),(.054,.05,.034),
                   (-side*.42,0,0),.48,8)
        p.oval(navy,(x+.234*side,y,.664),(.026,.177,.177))
        p.oval(GOLD,(x+.254*side,y,.664),(.016,.14,.14))
        for s in (-1,1):
            p.oval("cb0b37",(x+.27*side,y-.033,.664+s*.054),(.023,.055,.055))
            p.oval(mint,(x+.27*side,y+.055,.664+s*.034),(.018,.03,.053),
                   (s*.59,0,0))
    for i in range(-2,3):
        a = i*tau/12
        p.oval(CREAM,(x,y+.16*sin(a),1.64+.16*cos(a)),(.054,.036,.048),(-a,0,0),.48,8)
    p.sweep(navy,[(x-.203,y+.12,.8,.038),(x-.18,y+.31,.77,.044),
                  (x+.18,y+.31,.77,.044),(x+.203,y+.12,.8,.038)])
    p.oval(mint,(x,y+.31,.77),(.14,.052,.054),power=.55)


def orchard_prop(name, grip, color):
    p = Part(name, (-.202,1.164,.432), grip)
    p.oval("342839",(-.22,1.046,.48),(.103,.178,.085),(.22,0,0),.38)
    p.oval(color,(-.202,1.182,.625),(.151,.144,.364),power=.48)
    return p


def blueberry(grip):
    # A scalloped sundae cup with glossy blueberries and a swirl of taffy.
    p = orchard_prop("Blueberry", grip, "523394")
    x, y = -.202, 1.182
    p.profile("9b80ff",[(1.25,.118,.123,0,.7),(1.369,.19,.19,0,1),
                         (1.411,.195,.195,0,1)],(x,0,.63),n=40,pleats=.073)
    p.oval(CREAM,(x,1.404,.63),(.206,.04,.206))
    for dx, h, z, r in [(-.09,1.461,.62,.107),(.084,1.451,.599,.107),
                        (.015,1.447,.75,.098),(0,1.564,.648,.117)]:
        p.oval("4657ff",(x+dx,h,z),(r,r,r))
        p.oval("bdeaff",(x+dx-.49*r,h+.65*r,z+.54*r),(.029,.023,.025),n=8)
        p.profile("302576",[(.87*r,.45*r,.45*r,0,1),(r,.28*r,.28*r,0,.9)],
                  (x+dx,h,z),n=20,pleats=.21)
    for s in (-1,1):
        p.oval("68ebc5",(x+s*.161,1.527,.681),(.048,.107,.04),(.37,0,-s*.85),.8)
        p.oval("98dfff",(x+s*.148,y,.577),(.032,.077,.135),power=.45)
    p.oval("33215d",(x,y,1.068),(.135,.135,.32),power=.48)
    for i, color in enumerate(("666aff","b3edff","9975ff")):
        path = []
        for j in range(19):
            a = tau*(i/3 + j/24)
            path.append((x+.132*cos(a),y+.132*sin(a),.821+.027*j,.051))
        p.sweep(color,path)
        p.oval("98ebff",(*path[-1][:2],1.321),(.067,.067,.067))
    p.oval("9c7aff",(x,y,1.349),(.111,.111,.051))
    p.oval("c3f6ff",(x,y,1.387),(.063,.063,.017))


def pepper(grip):
    # The bell pepper opens into a wide fluted blossom with a fiery center.
    p = orchard_prop("Pepper", grip, "74234a")
    x, y = -.202, 1.182
    p.oval("fa3036",(x,y,.645),(.192,.193,.278))
    p.sweep("57a530",[(x,1.34,.66,.064),(x,1.444,.66,.05),
                      (x+.028,1.504,.608,.041),(x+.062,1.524,.563,.032)])
    for a in range(5):
        t = a*tau/5
        p.oval("8ac52e",(x+.082*sin(t),1.348,.66+.082*cos(t)),(.063,.031,.105),
               (.34,t,0),.84)
    p.profile("ec2832",[(.798,.129,.129,0,.56),(.92,.182,.182,0,1),
                         (1.194,.244,.244,0,1),(1.298,.228,.228,0,.8)],
              (x,y,0),(tau/4,0,0),n=40,pleats=.059)
    for i in range(5):
        t = i*tau/5
        p.oval("ff4732",(x+.171*sin(t),y+.171*cos(t),1.16),
               (.132,.102,.188),(0,0,-t),.8)
        p.oval("ffab34",(x+.246*sin(t),y+.246*cos(t),1.177),
               (.051,.031,.115),(0,0,-t))
    p.oval(GOLD,(x,y,1.318),(.206,.206,.067),power=.68)
    p.oval("ab1438",(x,y,1.365),(.157,.157,.032))
    p.oval("fff295",(x,y,1.384),(.098,.098,.021))


def lime(grip):
    # Twin citrus slices and a long mint candy tipped with a squeeze of juice.
    p = orchard_prop("Lime", grip, "068b60")
    x, y = -.202, 1.182
    for s in (-1,1):
        for offset, radius, color in [(.133,.216,"76cf27"),(.172,.186,"fffac8"),
                                      (.185,.156,"d2ff3f")]:
            p.oval(color,(x+s*offset,1.286,.647),(.023,radius,radius),power=.8,n=18)
        for i in range(8):
            a = i*tau/8
            p.oval("fffac8",(x+s*.206,1.286+.079*cos(a),.647+.079*sin(a)),
                   (.009,.089,.009),(a,0,0),n=6)
        p.oval("fffac8",(x+s*.209,1.286,.647),(.013,.032,.032))
        p.oval("55dc78",(x+s*.072,1.434,.643),(.056,.178,.036),(.73,0,-s*.41),.76)
    p.profile("9af62e",[(.83,.171,.171,0,.59),(.95,.145,.145,0,1),
                         (1.224,.073,.073,0,1),(1.307,.087,.087,0,.83)],
              (x,y,0),(tau/4,0,0),n=8)
    for z, r in [(.91,.18),(1.095,.139),(1.265,.109)]:
        p.oval("15575a",(x,y,z),(r,r,.049),power=.48)
        p.oval("e3ff70",(x,y,z+.024),(r+.006,r+.006,.021),power=.65)
    p.profile("b9ff53",[(1.286,.066,.066,0,.8),(1.327,.09,.09,0,1),
                         (1.403,.026,.026,0,1)],(x,y,0),(tau/4,0,0),n=8)


def confectionery(grip):
    """Two interchangeable confectionery props share the same animation pivot."""
    for flavor in ("Sherbet", "Honeycomb"):
        frost = flavor == "Sherbet"
        shell, rim, gem = ("247681", "d2eff7", "47eaff") if frost else ("833426", "f9b23c", "ff7519")
        p = Part(flavor, (-.202,1.164,.432), grip)
        p.oval("342839",(-.22,1.046,.48),(.103,.178,.085),(.22,0,0),.38)
        p.profile(shell,[(.218,.09,.089,0,.8),(.29,.146,.135,0,.92),
                         (.55,.168,.17,0,1),(.847,.157,.157,0,1),(.91,.101,.105,0,.85)],
                  (-.202,1.182,0),(tau/4,0,0),.48)
        p.oval("34283e",(-.202,1.182,1.035),(.115,.115,.319),power=.49)
        for s in (-1,1):
            p.oval(rim,(-.202+s*.16,1.2,.543),(.041,.114,.114),n=12)
            p.oval(gem,(-.202+s*.192,1.2,.543),(.028,.073,.073),n=10)
        if frost:
            p.oval("444066",(-.202,1.375,.535),(.153,.087,.15),power=.54)
            p.oval("9cf3fd",(-.202,1.45,.535),(.133,.154,.133),power=.72)
            for s in (-1,1):
                p.sweep(rim, [(-.202+s*.102,1.28,.627,.035),(-.202+s*.156,1.35,.8,.047),
                              (-.202+s*.161,1.334,1.12,.025)],10)
            for i in range(4):
                p.oval(gem,(-.202,1.182,.923+i*.099),(.165,.165,.029),n=16)
        else:
            for a in range(6):
                dx, dy = .142*cos(a*tau/6), .142*sin(a*tau/6)
                p.oval(rim,(-.202+dx,1.182+dy,1.083),(.067,.067,.202),power=.44,n=8)
            p.profile("e98524",[(1.31,.124,.131,0,.8),(1.39,.174,.165,0,1),
                                (1.462,.138,.14,0,.83),(1.516,.082,.084,0,1)],
                      (-.202,0,.593),n=10)
            p.oval(gem,(-.202,1.511,.59),(.079,.081,.078))
        p.profile(rim,[(1.246,.155,.155,0,.73),(1.28,.19,.19,0,.88),
                       (1.354,.203,.203,0,1),(1.389,.168,.168,0,.94)],
                  (-.202,1.182,0),(tau/4,0,0),n=16 if frost else 6)
        p.oval("2c213a",(-.202,1.182,1.38),(.131,.131,.021))
        p.oval(gem,(-.202,1.182,1.401),(.084,.084,.013))


def jam_caster(grip):
    # A toy-sized jam dispenser with a berry medallion and a fluted brass lip.
    p = Part("Preserver",(-.202,1.164,.432),grip)
    p.oval("39283a",(-.22,1.076,.495),(.104,.173,.086),(.22,0,0),.36)
    p.profile("424058", [
        (.21,.076,.085,0,.7),(.26,.123,.114,0,.88),(.465,.145,.143,0,1),
        (.814,.144,.146,0,.84),(.868,.118,.116,0,.86),(1.17,.102,.098,0,.94),
        (1.239,.118,.119,0,.66)],(-.202,1.182,0),(tau/4,0,0),.58)
    for z, r, w, color in [(.355,.151,.078,"382637"),(.455,.157,.052,GOLD),
                           (.77,.163,.069,GOLD),(.856,.156,.069,"282439"),(.959,.133,.066,"252239"),
                           (1.06,.132,.066,"252239"),(1.23,.163,.178,"252239"),(1.34,.167,.071,GOLD)]:
        p.profile(color, [(-w*.5,r*.86,r*.86,0,.82),(-w*.36,r,r,0,.93),
                          (w*.35,r,r,0,1),(w*.5,r*.9,r*.9,0,.71)],(-.202,1.182,z),(tau/4,0,0))
    p.oval("341931",(-.202,1.182,1.378),(.113,.113,.016))
    p.oval("ff6c33",(-.202,1.182,1.391),(.077,.077,.01))
    p.profile("ec174a",[(1.274,.13,.127,0,.63),(1.33,.139,.133,0,.92),
                        (1.481,.136,.128,0,1),(1.528,.121,.113,0,1)],(-.202,0,.614))
    p.profile(GOLD,[(1.509,.134,.124,0,.87),(1.558,.139,.138,0,1),
                    (1.573,.126,.124,0,1)],(-.202,0,.614),n=32,pleats=.022)
    for s in (-1,1):
        p.oval("ffecd3",(-.202+s*.13,1.408,.614),(.014,.073,.079))
        p.oval("bc113e",(-.202+s*.145,1.405,.614),(.012,.046,.039))
        p.oval("8fbd44",(-.202+s*.148,1.446,.627),(.012,.018,.034),(.5,0,0),n=8)


def ghoul_head(chest, kind, skin, dark):
    head = Part("Head",(0,1.635,.092),chest)
    head.profile(skin, [
        (1.537,.231,.201,.072,.63),(1.645,.276,.305,.059,.88),
        (1.78,.32,.334,.056,.95),(1.877,.371,.36,.06,1),(1.962,.406,.385,.042,.92),
        (2.095,.431,.421,.021,.9),(2.24,.434,.41,.012,1),(2.38,.398,.383,.009,1),
        (2.484,.319,.326,.003,1),(2.557,.196,.219,0,1),(2.582,.067,.089,0,1)],power=.91,n=24)
    if kind not in (15,19):
        head.oval("211723",(0,1.678,.365),(.243,.176,.088),(.017,0,.04),.56,20)
        head.oval("8b3542",(-.063,1.582,.432),(.129,.057,.032))
        head.oval("fff0bb",(-.139,1.799,.438),(.036,.054,.03),(.01,.01,.23),.35,10)
    jaw = Part("Jaw",(0,1.61,.154),head)
    if kind == 19:
        grin(head, jaw, skin)
    else:
        jaw.oval(skin,(0,1.515,.297),(.276,.074,.187),(-.05,0,.02),.44)
        jaw.oval("fff3bf",(.146,1.606,.44),(.033,.048,.03),(.07,0,-.091),.35,10)
    for s in [-1,1]:
        head.oval(skin,(s*.383,1.792,.01),(.102,.13,.068),(.05,0,-.35*s),.8)
        head.oval(dark,(s*.414,1.807,.062),(.041,.079,.024),(.04,0,-.32*s),.77,n=8)
        head.oval(skin,(s*.265,1.90,.289),(.114,.077,.072),(0,.52*s,.16*s),.72)
        head.oval("282220",(s*.034,1.88,.418),(.016,.03,.013),(.17,.21*s,.31*s),.74,n=8)
        eye_y = 2.071 + s*.014
        tilt = -.14*s
        head.oval("3d4223",(s*.177,eye_y,.365),(.195,.183,.107),(0,s*.31,-tilt),.91)
        eyes = {6:"6ffff0",7:"dfff31",8:"ff58db",14:"eeff58",15:"62faff",
                16:"ffad37",17:"74ff95",18:"ff4364",19:"cfff34"}.get(kind, "ff662b" if kind>=3 else "ffda36")
        head.oval(eyes, (s*.172,eye_y-.008,.398),
                  (.186,.155+s*.009,.13),(0,s*.29,-tilt),.93,16,True)
        head.sweep(skin,[(s*x,y,z,r) for x,y,z,r in [
            (.01,2.168,.403,.034),(.078,2.212,.401,.064),(.182,2.264,.363,.07),
            (.267,2.273,.303,.063),(.34,2.219,.212,.04)]],12)
    if kind == 19:
        ringmaster(head, chest)
    elif kind >= 14:
        [clown, screamer, burrower, medic, mime][kind-14](head, chest)
    elif kind == 13:
        hard_hat(head)
    elif kind == 12:
        crown(head)
    elif kind == 10:
        helm(head)
    elif kind == 9:
        for i in range(9):
            a = tau*i/9
            r = .083+.033*(i%3)
            center = (.33*sin(a),2.37+.08*cos(a*3),.298*cos(a)-.02)
            head.oval("ec361a",center,(r,r,r))
            head.oval("ffad16",(center[0],center[1]+r*.52,center[2]),(r*.72,)*3,glow=True)
    elif kind == 8:
        headphones(head)
    elif kind == 7:
        crest(head)
    elif kind == 6:
        top_hat(head)
    elif kind == 5:
        racing_helmet(head)
    elif kind == 4:
        straw_hat(head)
    elif kind == 2:
        head.profile("d87532",[
            (2.324,.494,.501,0,.55),(2.344,.524,.533,0,.92),(2.384,.513,.522,0,1),
            (2.394,.398,.406,0,.81),(2.61,.372,.38,0,1),(2.656,.336,.353,0,1),
            (2.672,.291,.312,0,1)],rot=(.08,0,-.099),at=(-.237,.068,-.193),n=20)
        head.profile("512833",[(2.398,.424,.435,0,.87),(2.468,.414,.426,0,1)],
                     rot=(.08,0,-.099),at=(-.237,.068,-.193),n=20)
    else:
        for i in range(7):
            t = (i-3)*.569+.08
            a = V((sin(t)*.393,2.155+.399*cos(t),-.09 if i%2 else .037))
            d = V((sin(t),cos(t),-.14))
            head.sweep("655026",[(*a,.028),(*a.lerp(a+d,.122),.018),(*a.lerp(a+d,.139),.01)],7)
        for t in (1.38,1.59,1.83,-2.14,-1.69):
            head.oval(dark,(sin(t)*.417,2.238+cos(4*t)*.04,cos(t)*.405),
                      (.037,.03,.014),(0,t,0),n=8)


def straw_hat(head):
    hat = Part("StrawHat",(0,2.38,0),head)
    base, tilt = (0,2.38,0), (-.12,0,.085)
    hat.profile("f9bb4e",[
        (-.05,.41,.42,0,.41),(-.035,.64,.65,0,.62),(.01,.7,.69,0,.85),
        (.056,.716,.701,0,1),(.074,.686,.68,0,1),(.036,.58,.58,0,.94),
        (.054,.429,.435,0,.62),(.28,.387,.397,0,.96),(.333,.352,.367,0,1),
        (.35,.298,.299,0,1),(.306,.19,.23,0,.8)],base,tilt,n=40,pleats=.018)
    hat.profile("ac2931",[(.068,.438,.444,0,.57),(.082,.44,.447,0,1),
                          (.157,.428,.431,0,1),(.167,.419,.43,0,.84)],base,tilt,n=32)
    for y,r in [(.21,.41),(.263,.4)]:
        hat.profile("ce7833",[(y,r,r+.006,0,.82),(y+.012,r,r+.006,0,1)],base,tilt,n=32)
    # A sunflower pinned to the ribbon reads from the overhead camera.
    for i in range(10):
        a = i*tau/10
        hat.oval("ffdc35",(-.282+.104*cos(a),2.602+.102*sin(a),.395),
                 (.092,.043,.039),(-.2,0,a),n=10)
    hat.oval("6b3128",(-.282,2.602,.427),(.103,.098,.061))
    for i in range(7):
        a = i*tau/7
        hat.oval("e9943b",(-.282+.058*cos(a),2.602+.058*sin(a),.48),(.011,.013,.01),n=6)


def overalls(chest, denim):
    chest.profile(denim,[(.61,.39,.30,0,.62),(.68,.447,.36,0,1),
                         (.87,.441,.362,0,1),(1,.411,.332,0,.91)],power=.8)
    chest.oval(denim,(0,1.103,.237),(.29,.215,.106),power=.36)
    chest.oval("438dc0",(0,1.107,.34),(.165,.102,.018),power=.4)
    chest.oval("ffe0a2",(0,1.19,.359),(.151,.009,.009))
    for s in (-1,1):
        chest.sweep(denim,[(s*.21,1.221,.294,.067),(s*.246,1.37,.244,.065),
                           (s*.237,1.481,.098,.064),(s*.219,1.48,-.104,.064),
                           (s*.181,1.326,-.248,.064),(s*.06,.95,-.309,.065)])
        chest.oval(GOLD,(s*.221,1.269,.346),(.052,.053,.024))
        chest.oval("245379",(s*.29,.788,.268),(.101,.079,.035),(0,s*.44,0),.48)


def hard_hat(head):
    hat = Part("HardHat",(0,2.32,0),head)
    hat.profile("ffae18",[(2.292,.47,.46,0,.7),(2.35,.482,.48,0,1),
                (2.55,.429,.435,0,1),(2.664,.308,.32,0,1),
                (2.703,.172,.181,0,1),(2.711,.04,.05,0,1)],n=28)
    hat.oval("ffc12a",(0,2.313,.075),(.52,.052,.548),power=.66,n=24)
    for s in (-1,0,1):
        hat.oval("ffbf23",(s*.193,2.51,0),(.05,.241-.049*abs(s),.369),power=.61)
    # Headlamp and ear defenders remain visible from the street camera.
    hat.oval(INK,(0,2.46,.45),(.151,.155,.078),power=.73)
    hat.oval("fff3a6",(0,2.46,.516),(.105,.103,.038),glow=True)
    for s in (-1,1):
        hat.sweep(INK,[(s*.4,2.46,0,.035),(s*.493,2.284,0,.034),(s*.509,2.08,0,.028)])
        hat.oval("252436",(s*.452,2.04,.012),(.087,.201,.154),power=.68)
        hat.oval("ff5512",(s*.52,2.04,.012),(.053,.151,.117),power=.65)


def racing_helmet(head):
    helmet = Part("Helmet",(0,2.32,0),head)
    helmet.profile("db2539",[(2.275,.467,.462,-.03,.62),(2.37,.478,.478,-.03,1),
                   (2.51,.432,.443,-.03,1),(2.63,.337,.35,-.03,1),
                   (2.71,.19,.207,-.03,1),(2.737,.056,.06,-.03,1)],n=28)
    helmet.profile(INK,[(2.259,.469,.473,-.03,.78),(2.301,.482,.48,-.03,1)],n=28)
    # A cream racing stripe follows the dome, visible from the gameplay camera.
    helmet.loft([[((x,y,z-.03),1) for x in (-.066,.066)] for y,z in [
        (2.303,.479),(2.37,.482),(2.51,.448),(2.63,.353),(2.71,.21),(2.74,.058),
        (2.74,-.058),(2.71,-.21),(2.63,-.353),(2.51,-.448),(2.37,-.482),(2.303,-.479)]],
        CREAM,closed=False,caps=False)
    helmet.oval(INK,(0,2.313,.417),(.406,.036,.161),power=.68)
    for s in [-1,1]:
        for x,r,col in [(.427,.188,INK),(.476,.144,SILVER),(.507,.093,"386778")]:
            helmet.oval(col,(s*x,2.19,-.038),(.054,r,r),power=.8)
        tilt = (0,s*.32,s*.18)
        helmet.oval("ffc757",(s*.175,2.436,.404),(.193,.099,.058),tilt,.61)
        helmet.oval("25253f",(s*.177,2.434,.426),(.164,.079,.055),tilt,.55)
        helmet.oval("72cce1",(s*.167,2.459,.479),(.084,.014,.009),tilt,.62)
        head.sweep("302137",[(s*.012,1.827,.451,.025),(s*.084,1.819,.46,.057),
                             (s*.19,1.785,.451,.061),(s*.269,1.797,.415,.04),
                             (s*.302,1.855,.396,.009)],10)


def top_hat(head):
    hat = Part("TopHat",(0,2.32,0),head)
    hat.profile("292044",[(2.292,.55,.548,0,.7),(2.323,.594,.572,0,1),
                         (2.36,.584,.561,0,1),(2.39,.404,.404,0,.83),
                         (2.67,.41,.42,0,.97),(2.88,.46,.463,0,1),
                         (2.918,.442,.442,0,1)],n=28)
    hat.profile("a536b5",[(2.373,.424,.427,0,.68),(2.49,.418,.421,0,1),
                         (2.531,.414,.42,0,1)],n=28)
    hat.profile(GOLD,[(2.508,.42,.426,0,.9),(2.538,.423,.425,0,1)],n=28)
    hat.oval(CREAM,(0,2.5,.436),(.115,.111,.047))
    hat.oval(CREAM,(0,2.41,.445),(.074,.042,.034),power=.38)
    for s in [-1,1]:
        hat.oval(INK,(s*.05,2.495,.476),(.032,.042,.013),(0,0,s*.25))
        for i in range(3):
            head.oval("d1c7ef",(s*(.372-i*.071),2.055,-.075-.106*i),(.084,.25,.147),
                      (.24,0,.13*s),.76)
    for i in range(3):
        hat.oval(["1fc3b5","58f6e1","13908d"][i],(-.412-.092*i,2.67-.062*i,.215),
                 (.071,.264-.033*i,.045),(0,-.57,.23+.35*i),.9)
    hat.oval(GOLD,(-.367,2.464,.233),(.084,.086,.07))


def handbell(hand):
    bell = Part("Bell",(-.48,1.22,.78),hand)
    bell.profile("642747",[(.89,.061,.061,.78,.7),(1.21,.046,.046,.78,1),
                          (1.406,.064,.064,.78,.9)],at=(-.48,0,0))
    bell.oval(GOLD,(-.48,1.419,.78),(.082,.081,.082))
    bell.profile("f5a328",[(.543,.268,.268,.78,.46),(.57,.285,.285,.78,1),
                          (.615,.247,.247,.78,.8),(.74,.19,.19,.78,.92),
                          (.89,.162,.162,.78,1),(.972,.091,.091,.78,1),
                          (.99,.058,.058,.78,.79)],at=(-.48,0,0),n=24)
    bell.profile("ffeb83",[(.568,.29,.29,.78,1),(.612,.264,.264,.78,1)],
                 at=(-.48,0,0),n=24)
    bell.oval("4a1f3a",(-.48,.547,.78),(.25,.023,.25))
    bell.oval("67ffda",(-.48,.498,.78),(.085,.084,.085),glow=True)


def crest(head):
    fin = Part("Crest",(0,2.4,0),head)
    for i in range(7):
        z = .31-i*.115
        y = 2.45-1.42*z*z
        fin.sweep("7ed519",[(0,y,z,.105),(0,y+.19,z-.046,.114),
                           (0,y+.32,z-.104,.079),(0,y+.397,z-.18,.012)],10)
        fin.oval("cbff35",(0,y+.312,z-.099),(.084,.106,.08),(.52,0,0),n=10,glow=True)
    for s in [-1,1]:
        head.oval("68ad23",(s*.302,1.724,.26),(.137,.157,.142))
        for i in range(3):
            head.oval("caf62c",(s*(.316+.039*i),1.748+.052*(i%2),.386-.022*i),
                      (.027,.027,.025),n=8,glow=True)
    head.sweep("a9eb1e",[(-.086,1.572,.433,.049),(-.097,1.514,.476,.032),
                         (-.122,1.437,.492,.022),(-.122,1.394,.492,.035)])


def headphones(head):
    cans = Part("Headphones",(0,2.18,0),head)
    for i in range(10):
        t = i*tau/10
        cans.oval("382047",(sin(t)*.355,2.395-.072*cos(t),cos(t)*.295-.072),
                  (.226,.235,.215),n=10)
    cans.oval("46234e",(0,2.542,-.109),(.452,.298,.42))
    for s in [-1,1]:
        cans.sweep(GOLD,[(s*.52,2.06,0,.048),(s*.57,2.44,-.014,.055),
                        (s*.393,2.732,-.04,.054),(s*.179,2.846,-.061,.052),
                        (0,2.861,-.061,.05)])
        for x,r,col in [(.445,.208,INK),(.514,.186,GOLD),(.556,.144,"d6218c"),(.596,.078,"ff65d6")]:
            cans.oval(col,(s*x,2.028,.018),(.064,r,r),power=.72,glow=x>.59)
        cans.oval(GOLD,(s*.186,2.089,.451),(.222,.15,.058),(0,s*.27,.084*s),.49)
        cans.oval("2a163e",(s*.187,2.09,.472),(.2,.13,.057),(0,s*.27,.084*s),.49)
        for i in range(3):
            cans.oval("ff5acf",(s*.18,2.024+i*.062,.528),(.161,.012,.011),
                      (0,s*.27,.084*s),.55,8,True)
    cans.oval(GOLD,(0,2.098,.524),(.056,.026,.026))


def crown(head):
    crown = Part("Crown",(0,2.4,0),head)
    crown.profile("ffbb18",[(2.292,.447,.444,0,.68),(2.337,.47,.47,0,1),
                            (2.381,.425,.424,0,.97),(2.542,.462,.46,0,.94),
                            (2.576,.478,.478,0,1)],n=24)
    crown.oval("bf1d48",(0,2.53,0),(.408,.148,.408))
    for i in range(8):
        a = i*tau/8
        x,z = sin(a),cos(a)
        crown.sweep("ffcc2b",[(.383*x,2.485,.383*z,.126),(.459*x,2.61,.459*z,.083),
                              (.517*x,2.792,.517*z,.021)],8)
        crown.oval("ffdf54",(.517*x,2.8,.517*z),(.052,)*3,n=8,glow=True)
        crown.oval("25eceb" if i%2 else "fb214c",(.466*x,2.437,.466*z),(.055,.078,.041),
                   (0,a,0),.66,8)


def helm(head):
    helmet = Part("Helm",(0,2.15,0),head)
    helmet.profile("466482",[(2.181,.475,.466,0,.68),(2.257,.489,.487,0,1),
                             (2.44,.433,.447,0,1),(2.594,.296,.302,0,1),
                             (2.67,.077,.098,0,1)],n=12)
    helmet.profile("bcd7dd",[(2.18,.493,.5,0,.78),(2.256,.509,.516,0,1)],n=12)
    helmet.oval("223648",(0,1.825,.356),(.371,.182,.194),power=.48)
    for i in range(-2,3):
        helmet.oval("b1c7d4",(.126*i,1.807,.555-.011*i*i),(.029,.143,.026),power=.4,n=8)
    for s in [-1,1]:
        helmet.oval("38506a",(s*.415,1.981,.04),(.088,.248,.268),power=.55)
        helmet.oval(GOLD,(s*.494,2.007,.065),(.029,.07,.07),n=8)
    for i in range(6):
        helmet.oval("e33839",(0,2.706-.022*i*i,.179-.106*i),(.069,.156,.087),(-.21*i,0,0),.68,8)


def clown(head, chest):
    cherry, candy, yellow = "ed1643", "ff227e", "ffe343"
    hat = Part("PartyHat",(-.106,2.526,0),head)
    tilt = (0,0,.32)
    for y,r,h,color in [(0,.21,.062,yellow),(.058,.184,.131,candy),
                        (.186,.135,.099,yellow),(.282,.102,.22,"1cadc3")]:
        hat.profile(color,[(y,r,r,0,.84),(y+h,r-.33*h,r-.33*h,0,1)],
                    (-.106,2.482,0),tilt)
    hat.oval(yellow,(-.266,2.976,0),(.098,)*3)
    for s in (-1,1):
        # Two bunches of tousled curls, with a bright edge on the crown.
        head.oval(cherry,(s*.439,2.28,-.091),(.277,.282,.299))
        for i in range(8):
            a = tau*i/8
            x,y = s*(.475+.176*sin(a)), 2.288+.194*cos(a)
            head.oval("ff5424" if i%3 else "ff283f",(x,y,.019),(.134,.13,.177),n=10)
        head.oval(candy,(s*.296,1.888,.353),(.067,.06,.035),(0,s*.52,0))
        head.oval("0691a7",(s*.203,2.269,.367),(.044,.094,.035),(0,s*.37,s*.12),.51)
        head.sweep(cherry,[(s*.185,1.667,.43,.031),(s*.232,1.717,.398,.038),
                           (s*.274,1.798,.356,.023)])
        chest.oval(candy,(s*.124,1.34,.359),(.132,.12,.064),(0,0,s*.15),.53)
        for i in range(3):
            chest.oval(yellow,(s*.26,.767+.20*i,.2),(.05,.05,.024),(0,s*.75,0),n=8)
    head.oval(cherry,(0,1.884,.514),(.127,.118,.121))
    head.oval("fff4df",(-.042,1.933,.614),(.028,.023,.012))
    chest.profile(yellow,[(1.345,.445,.366,0,.7),(1.392,.516,.391,0,1),
                         (1.475,.271,.279,0,1)],n=40,pleats=.117)
    chest.oval(yellow,(0,1.341,.42),(.08,)*3)
    for i in range(3):
        chest.oval([candy,yellow,candy][i],(0,.777+i*.183,.281),(.078,)*3,n=10)


def grin(head, jaw, skin):
    # Teeth follow the smile in two curved rows; the lower row moves with the chin.
    jaw.oval(skin,(0,1.506,.289),(.267,.096,.178),power=.6)
    head.oval("491431",(0,1.681,.339),(.292,.158,.135),power=.6)
    for s in (-1,1):
        head.sweep("db0a37",[(0,1.788,.47,.029),(s*.157,1.811,.436,.034),
                             (s*.265,1.865,.371,.038),(s*.333,1.898,.329,.046)])
        jaw.sweep("db0a37",[(0,1.542,.474,.036),(s*.141,1.551,.452,.041),
                            (s*.246,1.641,.399,.046),(s*.308,1.782,.323,.032)])
        for i in range(4):
            x = .037 + i*.073
            z = .485 - x*x*1.35
            head.oval(CREAM,(s*x,1.734+x*x,z),(.032,.064,.03),
                      (0,s*x*2,s*x),.38,8)
            if i < 3 and not (i == 1 and s == -1):
                jaw.oval(CREAM,(s*x,1.594+x*x,z),(.032,.047,.03),
                         (0,s*x*2,s*x),.38,8)


def ringmaster(head, chest):
    cherry, ink, jade = "ee163c", "211336", "00dfcb"
    # A gilt drum with a marquee of diamonds and a gold star visible from above.
    hat = Part("TopHat",(0,2.38,0),head)
    hat.profile(ink,[(2.334,.449,.425,0,.63),(2.359,.571,.559,0,.8),
                     (2.415,.579,.566,0,1),(2.433,.346,.346,0,.84),
                     (2.577,.348,.348,0,.79),(2.614,.385,.385,0,.85),
                     (2.863,.385,.385,0,1),(2.889,.425,.425,0,1),
                     (2.938,.412,.412,0,1)],n=32)
    for y,r,t,color in [(2.362,.582,.027,GOLD),(2.42,.383,.15,cherry),
                        (2.56,.388,.032,GOLD),(2.884,.433,.039,GOLD),
                        (2.939,.32,.01,cherry)]:
        hat.profile(color,[(y,r,r,0,.85),(y+t,r,r,0,1)],n=32)
    for i in range(12):
        a = i*tau/12
        facets = []
        for r,w in [(.366,.1),(.393,.093),(.409,.058)]:
            facets.append([((r*sin(a)+x*cos(a),2.742+y,r*cos(a)-x*sin(a)),value)
                           for x,y,value in [(w,0,.92),(0,w*1.25,1),(-w,0,.92),(0,-w*1.25,.78)]])
        hat.loft(facets,GOLD if i%2 else cherry)
    star = [.274,.133]*5
    hat.loft([[((r*sin(i*tau/10),y,r*cos(i*tau/10)),1) for i,r in enumerate(star)]
              for y in (2.944,2.956)],GOLD)
    for s in (-1,1):
        # Backlit curls frame the white face even at arena camera distance.
        head.oval("b30b60",(s*.46,2.179,-.137),(.314,.362,.297))
        for i in range(9):
            a = tau*i/9
            x,y = s*(.487+.213*sin(a)), 2.179+.242*cos(a)
            head.oval(["fa136e","ff3898","ff5247"][i%3],(x,y,.011),(.146,.166,.196),n=10)
        head.sweep(ink,[(s*.028,2.164,.448,.025),(s*.141,2.24,.434,.048),
                        (s*.248,2.286,.358,.055),(s*.354,2.286,.247,.012)])
        head.oval(jade,(s*.237,1.897,.373),(.046,.046,.023),(0,.48*s,.785),.32,8)
    head.oval(cherry,(0,1.892,.538),(.138,.124,.131))
    head.oval("fff4df",(-.049,1.943,.641),(.038,.027,.014))
    # Splayed swallowtails, braid, fringe and an oversized bow tie.
    for s in (-1,1):
        chest.profile("bd1239",[(.24,.026,.043,-.602,.64),(.48,.169,.054,-.469,.9),
                                (.681,.215,.089,-.313,.95),(.97,.159,.079,-.181,.82)],
                      (s*.193,0,0),power=.65)
        chest.sweep(GOLD,[(s*.193,.237,-.623,.021),(s*.352,.48,-.489,.022),
                          (s*.398,.672,-.339,.023),(s*.293,.89,-.21,.021)])
        chest.oval(ink,(s*.207,1.239,.248),(.094,.268,.044),(0,s*.434,-s*.426),.44)
        chest.sweep(GOLD,[(s*.314,1.408,.218,.019),(s*.186,1.194,.297,.022),
                          (s*.093,1.001,.297,.016)])
        chest.oval(jade,(s*.137,1.321,.387),(.145,.116,.061),(0,0,s*.194),.48)
        chest.oval(GOLD,(s*.454,1.429,.04),(.24,.09,.242),power=.68)
        chest.oval(cherry,(s*.454,1.488,.04),(.193,.055,.196))
        for i in range(9):
            a = tau*i/16
            chest.oval("ffcc47",(s*(.45+.216*sin(a)),1.322,.04+.217*cos(a)),
                       (.035,.102,.035),power=.57,n=8)
        for i in range(3):
            y = .76+.113*i
            chest.oval(GOLD,(s*.16,y,.268),(.036,.036,.03),n=8)
            chest.sweep(GOLD,[(0,y-.029,.28,.013),(s*.16,y,.268,.013)])
    chest.oval(GOLD,(0,1.321,.455),(.078,)*3)
    chest.sweep(ink,[(-.337,.962,-.099,.044),(-.239,.962,-.23,.044),
                     (0,.962,-.298,.044),(.239,.962,-.23,.044),(.337,.962,-.099,.044)])
    chest.oval(GOLD,(0,.962,-.342),(.082,.082,.022),(0,0,.785),.33,8)


def show_glove(sleeve, hand, s):
    for i in range(12):
        a = i*tau/12
        sleeve.oval("f32954" if i%2 else CREAM,(s*.47+.16*sin(a),1.30+.16*cos(a),.487),
                    (.049,.019,.106),(0,0,-a),.35,8)
    hand.oval(CREAM,(s*.49,1.265,.749),(.202,.188,.207),power=.69)
    for i in range(4):
        x = s*(.49+(i-1.5)*.097)
        hand.oval("fff7ec",(x,1.252+.025*cos(i),.898),(.052,.145,.081),power=.59,n=10)
    hand.oval(CREAM,(s*.322,1.23,.794),(.092,.087,.134),(.41,0,0),.65)


def screamer(head, chest):
    wail = Part("Wail",(0,1.68,.37),head)
    wail.oval("8f1662",(0,1.677,.415),(.262,.242,.118))
    wail.oval("200d31",(0,1.68,.46),(.225,.216,.121))
    wail.oval("ed257f",(0,1.536,.548),(.127,.061,.047))
    for s in (-1,1):
        for i in range(2):
            wail.oval(CREAM,(s*(.057+.091*i),1.847-.048*i,.546),
                      (.041,.041+.021*i,.029),(0,0,-s*.2),.49,8)
        head.oval("5c165e",(s*.389,1.826,.012),(.087,.132,.093))
        head.oval(GOLD,(s*.437,1.746,.063),(.06,.099,.037),(0,0,-s*.41),.45)
        # Streaming locks arc backwards, leaving the full mouth and eyes clear.
        for i in range(4):
            z = .17-.143*i
            x = .325+.048*sin(i*1.5)
            head.sweep("42288c" if i%2 else "772bbc",[
                (s*x,2.331,z,.133),(s*(x+.092),2.203,z-.075,.152),
                (s*(x+.136),1.945,z-.159,.121),(s*(x+.212),1.838,z-.256,.087),
                (s*(x+.273),1.864,z-.326,.017)],10)
        for i in range(3):
            chest.oval("71f5ff",(s*.195,1.041-.122*i,.246),(.024,)*3,n=8)
    for i in range(-3,4):
        x = i*.106
        y = 2.432-.017*i*i
        head.sweep("7731c8",[(x,y-.095,.213,.115),(x,y+.035,.195,.145),
                            (x*1.15,y+.222,-.016,.138),(x*1.29,y+.301,-.271,.105),
                            (x*1.56,y+.434,-.552,.015)],12)
        head.sweep("40e4f6",[(x,y-.025,.342,.019),(x,y+.108,.309,.036),
                            (x*1.18,y+.337,.021,.048),(x*1.36,y+.387,-.247,.032),
                            (x*1.56,y+.433,-.545,.009)])
    for i in range(3):
        chest.oval("52efff",((i-1)*.095,1.024,.301),(.022,.146-.055*abs(i-1),.027),
                   power=.6,n=8,glow=True)


def burrower(head, chest):
    leather, brass = "5c3031", "f9a329"
    lamp = Part("Headlamp",(0,2.39,.42),head)
    head.profile(leather,[(2.281,.451,.439,0,.62),(2.447,.421,.424,0,.96),
                          (2.547,.354,.351,0,1),(2.616,.224,.234,0,1),
                          (2.655,.098,.101,0,1)],n=24)
    head.profile("b86125",[(2.33,.46,.452,0,.75),(2.441,.441,.437,0,1)],n=24)
    for z,r,color in [(.435,.211,INK),(.51,.181,brass),(.568,.139,"fff575")]:
        lamp.oval(color,(0,2.453,z),(r,r,.077),power=.83,glow=z>.55)
    for s in (-1,1):
        head.oval(leather,(s*.396,2.073,-.077),(.112,.266,.181),power=.67)
        head.oval(brass,(s*.493,2.103,-.015),(.041,.045,.045),n=8)
        for z,r,color in [(.396,.22,leather),(.446,.199,brass),(.481,.167,INK),
                          (.508,.121,"ffbe48")]:
            head.oval(color,(s*.204,2.061,z),(r,r,.086),(0,s*.294,0),glow=z>.5)
        head.oval(CREAM,(s*.255,2.112,.569),(.037,.03,.021))
        chest.oval(leather,(s*.214,1.13,.263),(.074,.41,.057),(0,0,-s*.23),.53)
        chest.oval(brass,(s*.203,1.082,.316),(.083,.059,.02),power=.39)
    head.oval("492832",(0,1.871,.499),(.114,.077,.081))
    chest.profile(leather,[(.716,.421,.343,0,.65),(.863,.398,.329,0,1)])
    chest.oval(brass,(0,.792,.342),(.116,.076,.027),power=.35)


def digging_paw(hand,s):
    hand.oval("653637",(s*.493,1.275,.725),(.222,.167,.224),power=.68)
    for i in (-1,0,1):
        x = s*(.496+.143*i)
        hand.oval("ad5528",(x,1.269,.86),(.089,.146,.119),power=.62)
        hand.sweep("fff0bc",[(x,1.331,.906,.074),(x,1.303,.991,.082),
                            (x,1.19,1.067,.056),(x,1.033+.042*abs(i),1.081,.009)],10)
    hand.oval("f8a237",(s*.478,1.298,.593),(.215,.204,.065),power=.68)


def medic(head, chest):
    turquoise, mint, white = "008979", "74ffad", "fffaf1"
    cap = Part("MedicCap",(0,2.35,0),head)
    head.oval("c94825",(0,2.345,-.172),(.469,.329,.367))
    head.oval("f96b2c",(0,2.629,-.357),(.31,.271,.259))
    for s in (-1,1):
        head.oval("e96229",(s*.39,2.127,-.048),(.088,.211,.169),(0,0,-s*.091))
    cap.profile(white,[(2.264,.436,.436,0,.72),(2.344,.471,.452,0,1),
                       (2.499,.464,.42,0,1),(2.562,.421,.362,0,1)],power=.75)
    cap.profile(turquoise,[(2.277,.463,.458,0,.85),(2.353,.477,.463,0,1)],power=.75)
    cap.oval(white,(0,2.462,.364),(.318,.204,.109),(-.21,0,0),.44)
    chest.oval(turquoise,(0,1.167,-.371),(.394,.426,.207),power=.45)
    chest.oval(white,(0,1.105,-.538),(.324,.302,.093),power=.46)
    for size in [(.152,.054,.021),(.054,.153,.022)]:
        cap.oval(turquoise,(0,2.474,.477),size,(-.2,0,0),.26)
        chest.oval(turquoise,(0,1.107,-.635),size,power=.26)
    for s in (-1,1):
        chest.oval(turquoise,(s*.387,1.254,-.354),(.114,.311,.122),power=.61)
        chest.oval(mint,(s*.392,1.293,-.353),(.12,.176,.129),power=.65,glow=True)
        chest.sweep("174256",[(s*.25,1.45,.111,.025),(s*.227,1.34,.297,.027),
                             (s*.176,1.117,.325,.025),(s*.092,1.015,.335,.027),
                             (0,1.009,.343,.023)])
    chest.oval(turquoise,(0,.966,.349),(.101,.104,.035))
    chest.oval(mint,(0,.967,.379),(.061,.061,.024),glow=True)


def mime(head, chest):
    black, red = "201f36", "eb1541"
    hat = Part("Beret",(0,2.396,0),head)
    hat.oval(black,(.048,2.457,-.013),(.575,.196,.488),(0,0,-.238),.81,n=24)
    hat.oval(black,(.008,2.341,.004),(.449,.113,.436),(0,0,-.076),.81,n=24)
    hat.sweep(black,[(.038,2.617,0,.052),(.005,2.709,0,.039),(-.034,2.732,0,.034)])
    hat.oval(red,(.39,2.448,.343),(.085,.074,.039),(0,.64,0))
    for s in (-1,1):
        head.oval(black,(s*.388,2.084,-.057),(.079,.247,.155),(0,0,-s*.16))
        head.sweep(black,[(s*.067,2.224,.449,.018),(s*.16,2.281,.404,.027),
                          (s*.225,2.282,.362,.024),(s*.307,2.229,.306,.01)])
        head.oval(black,(s*.206,1.879,.417),(.024,.081,.017),(0,s*.26,s*.14),.69,n=8)
    head.oval(black,(-.227,1.793,.386),(.034,.044,.024))
    for i in range(8):
        y = .695+.09*i
        r = .381+.055*((i-3)/4)**2
        chest.profile(black if i%2 else "fff4ea",[(y,r,.315,0,.91),(y+.09,r,.315,0,1)],n=20)
    chest.oval(red,(0,1.411,0),(.432,.108,.352),power=.68)
    chest.oval(red,(.326,1.391,.248),(.116,.119,.097))
    for i in range(2):
        chest.oval(red,(.409+.123*i,1.197+.071*i,.203),(.085,.231,.039),
                   (0,0,.32+.43*i),.47)


def mime_glove(sleeve, hand, s):
    for z in (.17,.355):
        sleeve.sweep("fff4ea",[(s*.445,1.301,z,.169),(s*.451,1.302,z+.084,.166)],12)
    hand.oval("fffaf7",(s*.481,1.365,.663),(.161,.176,.095),power=.64)
    for i in range(4):
        x = s*(.477+.083*(i-1.5))
        hand.oval("fffaf7",(x,1.519-.033*abs(i-1),.682),(.042,.147,.049),
                  (0,0,s*(1.5-i)*.152),.78,10)
    hand.oval("fffaf7",(s*.312,1.358,.658),(.066,.113,.063),(0,0,s*.76))


def dog():
    fur, muzzle = "78983d","c9d675"
    body = Part("Chest",(0,.65,0))
    body.oval(fur,(0,.649,-.05),(.357,.343,.605),power=.86)
    body.oval(muzzle,(0,.663,.265),(.357,.387,.347))
    body.oval("c92a35",(0,.838,.312),(.414,.155,.39),power=.59)
    body.oval(GOLD,(0,.752,.705),(.089,.104,.032),n=10)
    tail = Part("Tail",(0,.744,-.519),body)
    tail.sweep(fur,[(0,.73,-.505,.094),(0,.833,-.746,.085),(0,.991,-.863,.074),
                    (0,1.167,-.865,.039)],10)
    tail.oval(muzzle,(0,1.161,-.863),(.064,.102,.069))
    head = Part("Head",(0,.888,.386),body)
    head.oval(fur,(0,1.139,.495),(.47,.431,.422),power=.79)
    head.oval("502034",(0,.919,.852),(.282,.163,.222))
    head.oval(muzzle,(0,1.028,.867),(.307,.166,.273),power=.69)
    head.oval("262434",(0,1.104,1.097),(.141,.093,.076),power=.6)
    jaw = Part("Jaw",(0,.916,.713),head)
    jaw.oval(fur,(0,.818,.856),(.242,.084,.229))
    jaw.oval("ff6282",(.037,.841,1.034),(.099,.057,.168),(.37,0,0))
    for s, suffix in [(-1,"L"),(1,"R")]:
        ear = Part("Ear"+suffix,(s*.299,1.411,.414),head)
        ear.sweep("465a33",[(s*.275,1.367,.427,.175),(s*.393,1.625,.351,.135),
                           (s*.496,1.806,.264,.021)],10)
        ear.oval("bd655c",(s*.365,1.573,.462),(.076,.15,.035),(-.32,0,-s*.426))
        head.oval(INK,(s*.208,1.256,.822),(.163,.151,.093),(0,s*.28,s*.19))
        head.oval("ff5f21",(s*.208,1.247,.857),(.132,.119,.084),(0,s*.28,s*.19),glow=True)
        head.profile(CREAM,[(.817,.01,.01,1.027,1),(.968,.058,.048,1.016,1)],at=(s*.187,0,0),n=8)
        for name,z in [("Front",.325),("Hind",-.409)]:
            x = .235*s
            leg = Part(name+suffix,(x,.62,z),body)
            leg.oval(fur,(x,.451,z),(.149,.251,.154))
            leg.oval("586a32",(x,.248,z),(.093,.182,.112))
            leg.oval(muzzle,(x,.105,z+.05),(.132,.104,.182),power=.63)
            for dx in [-.06,.06]:
                leg.oval(CREAM,(x+dx,.076,z+.202),(.033,.039,.061),n=8)


def ghoul(kind):
    skin, dark, coat, trim, denim = [
        ("ace15b","7ba440","ba782e","e29b45","3276ae"),
        ("b5e998","7eb869","167f7f","43b8a5","454885"),
        ("54be9a","31867c","404579","68699d","323352"),
        ("9ecc34","477f42","d34e31","ff9d42","256699"),
        ("4cd4c2","247075","c42338","ffb733","22324d"),
        ("b1a0e3","665090","392253","8753ab","222139"),
        ("66c44c","288245","e46c13","ffbf28","343543"),
        ("57cfc3","216977","ca2489","ffaddd","6a2c83"),
        ("ce5e32","8e321e","7b1d32","ff9124","542544"),
        ("6aab8a","347069","3b5471","a2b9c9","273145"),
        None,  # The dog uses a quadruped rig.
        ("ffcb37","ce741b","ff9817","ffe056","c66c15"),
        ("77c979","32694e","ff5414","ffd329","27304b"),
        ("fff5e3","dd7399","039eaa","ffe343","9e2383"),
        ("c6a9ec","814c9e","382358","f333a4","462e62"),
        ("bcce5b","756335","ad5121","ffa032","50333a"),
        ("91d9aa","4e957d","f6fffb","11ac9a","157e85"),
        ("f5f2e7","a99db1","201f36","faf1e7","201f36"),
        ("dcf6ce","79c2a2","e6193c","ffba33","292045")][kind-1]
    legs(False, denim, clown=kind in (14,19), striped=kind == 19)
    chest = Part("Chest",(0,.69,0))
    chest.oval(denim,(0,.694,0),(.334,.136,.219),power=.72)
    chest.profile("f4ebd0",[(.707,.281,.25,0,.7),(.748,.292,.272,0,.91),
                           (1.24,.311,.254,0,1),(1.386,.331,.24,0,.87),(1.506,.164,.16,0,.6)])
    chest.profile(coat,[
        (.637,.395,.306,0,.55),(.658,.408,.317,0,.92),(.731,.383,.292,0,1),
        (.863,.349,.28,0,.96),(1.06,.352,.277,0,1),(1.234,.383,.281,0,.96),
        (1.406,.412,.274,0,.82),(1.502,.26,.23,0,.78),(1.561,.14,.133,0,.58)],n=24,cut=.342)
    chest.oval(skin,(0,1.488,0),(.187,.207,.173))
    if kind == 13:
        chest.profile(denim,[(.75,.423,.339,0,.81),(1.21,.437,.332,0,1),
                             (1.411,.414,.301,0,.85),(1.501,.251,.227,0,.74)])
        for s in (-1,1):
            chest.oval(coat,(s*.264,1.121,.023),(.211,.433,.343),power=.55)
            chest.oval(trim,(s*.25,1.148,.349),(.077,.351,.026),power=.42)
            chest.oval(CREAM,(s*.25,1.148,.371),(.032,.348,.016),power=.38)
            chest.oval(denim,(s*.442,1.36,.017),(.216,.19,.272),power=.62)
        chest.oval(trim,(0,.975,.357),(.442,.048,.042),power=.43)
        chest.profile(INK,[(.707,.453,.383,0,.75),(.855,.455,.374,0,1)])
        chest.oval(GOLD,(0,.785,.384),(.133,.086,.036),power=.35)
    elif kind == 12:
        chest.oval("a91c47",(0,1.087,-.315),(.438,.541,.102),(.221,0,0),.6)
        chest.oval("ffe777",(0,1.438,0),(.426,.094,.355),power=.78)
        chest.oval("e3184b",(0,1.424,.347),(.073,.105,.041),power=.6)
    elif kind == 10:
        chest.oval("799ab9",(0,1.072,.174),(.381,.408,.234),power=.48)
        chest.oval("344e6a",(0,1.113,.396),(.213,.228,.045),(0,0,.785),.26)
        chest.oval(GOLD,(0,1.113,.444),(.114,.112,.029),(0,0,.785),.25)
        for s in [-1,1]:
            chest.oval("496687",(s*.411,1.397,.062),(.214,.163,.28),power=.54)
            for i in range(3):
                chest.oval(GOLD,(s*.607,1.394,-.06+.122*i),(.035,.035,.035),n=8)
    elif kind == 9:
        chest.oval("c8221a",(0,1,.047),(.517,.491,.496),power=.84)
        chest.oval("f8a311",(0,1,.53),(.258,.246,.044),(0,0,.785),.3)
        chest.oval(INK,(0,1.05,.581),(.044,.109,.016),power=.34)
        chest.oval(INK,(0,.869,.583),(.041,.041,.016))
        for i in range(9):
            a = i*tau/9
            chest.oval("ff8c17",(.475*sin(a),1,.481*cos(a)+.045),(.073,)*3,n=8,glow=True)
    elif kind == 8:
        chest.sweep(GOLD,[(-.203,1.447,.19,.022),(-.15,1.275,.294,.022),
                          (0,1.127,.32,.022),(.15,1.275,.294,.022),(.203,1.447,.19,.022)])
        chest.oval(GOLD,(0,1.054,.332),(.099,.099,.027))
        chest.oval("ff66cf",(0,1.054,.363),(.056,.056,.016),glow=True)
    elif kind == 7:
        for s in [-1,1]:
            chest.oval("24314b",(s*.153,1.112,-.307),(.149,.391,.162),power=.56)
            chest.oval("b0eb23",(s*.153,1.102,-.326),(.158,.234,.163),power=.56,glow=True)
            chest.sweep("343442",[(s*.148,1.413,-.306,.045),(s*.219,1.593,-.244,.045),
                                  (s*.364,1.544,-.097,.045),(s*.354,1.342,.045,.045)])
    elif kind == 6:
        for s in [-1,1]:
            chest.oval("aa297b",(s*.097,1.352,.317),(.101,.083,.05),(0,0,s*.36),.54)
            for i in range(3):
                chest.oval(GOLD,(s*.179,1.057-.14*i,.267),(.035,.035,.024))
        chest.oval(GOLD,(0,1.352,.359),(.058,.058,.037))
        chest.sweep(GOLD,[(.164,.95,.277,.014),(.255,.876,.239,.014),(.34,.885,.132,.014),
                          (.368,.942,.031,.014),(.349,1.045,-.012,.014)])
    elif kind == 5:
        chest.profile(denim,[(.745,.407,.323,0,.7),(.856,.385,.31,0,1)])
        chest.oval(GOLD,(0,.804,.32),(.126,.072,.035),power=.27)
        for s in [-1,1]:
            chest.oval(denim,(s*.368,1.386,.014),(.217,.193,.279),power=.71)
            for i in range(5):
                chest.oval("535573",(s*.413,1.545,.092*i-.17),(.141,.04,.031),power=.6)
    elif kind == 4:
        overalls(chest,denim)
    elif kind == 3:
        chest.oval("df2346",(0,1.308,.259),(.071,.061,.031),(0,0,.75),.36)
        chest.oval("ce1647",(.046,1.056,.28),(.064,.229,.026),(0,0,.21),.51)
    for s,suffix in [(-1,"L"),(1,"R")]:
        if kind not in (4,14,18,19):
            chest.oval(trim,(s*.194,1.333,.222),(.079,.193,.041),(0,s*.498,s*.377),.37)
            chest.oval(trim,(s*.175,1.145,.248),(.066,.145,.024),(0,s*.35,-s*.235),.38)
        sleeve = Part("Sleeve"+suffix,(s*.358,1.313,.018),chest)
        sleeve.sweep(coat,[(s*.295,1.325,-.054,.088),(s*.356,1.331,.012,.159),
                           (s*.411,1.312,.185,.165),(s*.442,1.281,.296,.149),
                           (s*.46,1.295,.422,.15),(s*.468,1.303,.561,.139)],12)
        sleeve.sweep(trim,[(s*.463,1.3,.492,.151),(s*.467,1.3,.506,.16),
                           (s*.47,1.302,.577,.161),(s*.47,1.302,.59,.133)],12)
        hand = Part("Hand"+suffix,(s*.472,1.303,.58),sleeve)
        if kind == 19:
            show_glove(sleeve,hand,s)
            continue
        if kind == 16:
            digging_paw(hand,s)
            continue
        if kind == 18:
            mime_glove(sleeve,hand,s)
            continue
        if kind == 13:
            hand.oval(denim,(s*.482,1.27,.766),(.255,.244,.25),power=.6)
            for i in range(4):
                x = s*(.48+(i-1.5)*.117)
                hand.oval("534359",(x,1.272,.975),(.056,.179,.095),power=.52)
                hand.oval(GOLD,(x,1.369,1.058),(.039,.042,.022),power=.62)
            hand.oval("493749",(s*.264,1.22,.854),(.109,.13,.143),power=.62)
            hand.oval(coat,(s*.478,1.3,.626),(.235,.232,.087),power=.65)
            continue
        if kind == 6 and s == -1:
            handbell(hand)
        if kind == 5:
            for i in range(12):
                a = tau*i/12
                sleeve.oval(CREAM if i%2 else INK,(s*.47+.158*sin(a),1.30+.158*cos(a),.535),
                            (.045,.014,.042),(0,0,-a),.32,8)
        hand.oval(skin,(s*.48,1.284,.662),(.148,.107,.166),(.18,0,0),.78)
        for i in range(4):
            x = s*(.48+(i-1.5)*.074)
            y = 1.095 + abs(i-1.4)*.042
            hand.sweep(skin,[(x,1.29,.733,.045),(x,1.276,.798,.049),
                             (x,1.217,.864,.045),(x,y,.878,.039),(x,y-.017,.866,.029)],8)
        hand.sweep(skin,[(s*.402,1.281,.634,.061),(s*.342,1.22,.671,.057),
                         (s*.331,1.154,.712,.047),(s*.342,1.123,.737,.029)],9)
    ghoul_head(chest, kind, skin, dark)


def dye(name, emission=None):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    surface = nodes.get("Principled BSDF")
    vertex = nodes.new("ShaderNodeVertexColor")
    vertex.layer_name = "Dye"
    material.node_tree.links.new(vertex.outputs["Color"], surface.inputs["Base Color"])
    surface.inputs["Roughness"].default_value = .69
    if emission:
        surface.inputs["Emission Color"].default_value = (*rgb(emission),1)
        surface.inputs["Emission Strength"].default_value = .61
    return material


if __name__ == "__main__":
    OUTPUT.mkdir(exist_ok=True, parents=True)
    paint = dye("Porcelain")
    for kind, name in enumerate(["granny","walker","runner","brute","gardener","big_joe","undertaker",
                                "spitter","disco","exploder","armored","dog","golden","foreman",
                                "clown","screamer","burrower","medic","mime","ringmaster"]):
        if "--specials-only" in sys.argv and not 14 <= kind <= 18:
            continue
        if "--ringmaster-only" in sys.argv and kind != 19:
            continue
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.object.delete()
        parts = []
        glow = {6:"44ffee",7:"bafa15",8:"ff3dcc",12:"ffce21",13:"ffb52e",
                14:"ffe423",15:"19f5ff",16:"ff982b",17:"32ff92",18:"ff2046",19:"beff17"}.get(
                    kind, "ff4817" if kind >= 3 else "ffbc17")
        light = dye("Embers", glow)
        if kind == 0:
            granny()
        elif kind == 11:
            dog()
        else:
            ghoul(kind)
        for part in parts:
            part.bake()
        bpy.ops.export_scene.gltf(filepath=str(OUTPUT / (name+".glb")), export_format="GLB",
                                  export_vertex_color="ACTIVE", export_animations=False)
        print(name, sum(len(p.verts) for p in parts), "vertices")
