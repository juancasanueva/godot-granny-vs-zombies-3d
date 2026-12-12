"""Rebuild the four cast GLBs in a fresh Blender scene (factory startup only).

Author in Godot axes: X across the face, Y up, Z forward. Each Part is a
single vertex-painted mesh with its own anatomical pivot. All coordinates
are absolute here; localize them only at the Blender boundary.
"""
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


def legs(granny, denim):
    for s, suffix in [(-1, "L"), (1, "R")]:
        x = s*(0.229 if granny else 0.235)
        leg = Part("Left" if s < 0 else "Right", (x,.62,0))
        r = .105 if granny else .164
        leg.profile(SKIN if granny else denim, [
            (.26,r*.88,r,.01,.8),(.32,r,r,.025,1),(.48,r*.99,r,0,1),
            (.61,r*1.12,r*1.05,0,.68),(.73,r*.83,r,-.01,.5)], (x,0,0))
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
    head.oval("211723",(0,1.678,.365),(.243,.176,.088),(.017,0,.04),.56,20)
    head.oval("8b3542",(-.063,1.582,.432),(.129,.057,.032))
    head.oval("fff0bb",(-.139,1.799,.438),(.036,.054,.03),(.01,.01,.23),.35,10)
    jaw = Part("Jaw",(0,1.61,.154),head)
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
        head.oval("ff662b" if kind==3 else "ffda36", (s*.172,eye_y-.008,.398),
                  (.186,.155+s*.009,.13),(0,s*.29,-tilt),.93,16,True)
        head.sweep(skin,[(s*x,y,z,r) for x,y,z,r in [
            (.01,2.168,.403,.034),(.078,2.212,.401,.064),(.182,2.264,.363,.07),
            (.267,2.273,.303,.063),(.34,2.219,.212,.04)]],12)
    if kind == 2:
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


def ghoul(kind):
    skin, dark, coat, trim, denim = [
        ("ace15b","7ba440","ba782e","e29b45","3276ae"),
        ("b5e998","7eb869","167f7f","43b8a5","454885"),
        ("54be9a","31867c","404579","68699d","323352")][kind-1]
    legs(False, denim)
    chest = Part("Chest",(0,.69,0))
    chest.oval(denim,(0,.694,0),(.334,.136,.219),power=.72)
    chest.profile("f4ebd0",[(.707,.281,.25,0,.7),(.748,.292,.272,0,.91),
                           (1.24,.311,.254,0,1),(1.386,.331,.24,0,.87),(1.506,.164,.16,0,.6)])
    chest.profile(coat,[
        (.637,.395,.306,0,.55),(.658,.408,.317,0,.92),(.731,.383,.292,0,1),
        (.863,.349,.28,0,.96),(1.06,.352,.277,0,1),(1.234,.383,.281,0,.96),
        (1.406,.412,.274,0,.82),(1.502,.26,.23,0,.78),(1.561,.14,.133,0,.58)],n=24,cut=.342)
    chest.oval(skin,(0,1.488,0),(.187,.207,.173))
    if kind == 3:
        chest.oval("df2346",(0,1.308,.259),(.071,.061,.031),(0,0,.75),.36)
        chest.oval("ce1647",(.046,1.056,.28),(.064,.229,.026),(0,0,.21),.51)
    for s,suffix in [(-1,"L"),(1,"R")]:
        chest.oval(trim,(s*.194,1.333,.222),(.079,.193,.041),(0,s*.498,s*.377),.37)
        chest.oval(trim,(s*.175,1.145,.248),(.066,.145,.024),(0,s*.35,-s*.235),.38)
        sleeve = Part("Sleeve"+suffix,(s*.358,1.313,.018),chest)
        sleeve.sweep(coat,[(s*.295,1.325,-.054,.088),(s*.356,1.331,.012,.159),
                           (s*.411,1.312,.185,.165),(s*.442,1.281,.296,.149),
                           (s*.46,1.295,.422,.15),(s*.468,1.303,.561,.139)],12)
        sleeve.sweep(trim,[(s*.463,1.3,.492,.151),(s*.467,1.3,.506,.16),
                           (s*.47,1.302,.577,.161),(s*.47,1.302,.59,.133)],12)
        hand = Part("Hand"+suffix,(s*.472,1.303,.58),sleeve)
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
    for kind, name in enumerate(["granny","walker","runner","brute"]):
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.object.delete()
        parts = []
        light = dye("Embers", "ff4817" if kind == 3 else "ffbc17")
        if kind == 0:
            granny()
        else:
            ghoul(kind)
        for part in parts:
            part.bake()
        bpy.ops.export_scene.gltf(filepath=str(OUTPUT / (name+".glb")), export_format="GLB",
                                  export_vertex_color="ACTIVE", export_animations=False)
        print(name, sum(len(p.verts) for p in parts), "vertices")
