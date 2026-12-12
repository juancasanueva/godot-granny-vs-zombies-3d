"""Rebuild the staging lot in a factory-default Blender scene."""
from math import cos, sin, tau, atan2, hypot
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / "models/depot/depot.glb"
# Share the neighborhood's Godot-space lofts and vertex paint.
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, loft, rounded, spindle, wheel, mesh, material, rng = (
    kit[k] for k in ("box", "loft", "rounded", "spindle", "wheel", "mesh", "material", "rng")
)
iron, steel, brass, ink = "383541", "a5a3a0", "db8b30", "1b1b2b"
wood, bark, cream, red = "a26241", "512e27", "ffda94", "b33121"


def bar(x1, y1, x2, y2, z, width, color, depth=None):
    box((x1+x2)/2, (y1+y2)/2, z, hypot(x2-x1, y2-y1)+width*.4,
        width, depth or width, color, roll=atan2(y2-y1, x2-x1))


def sign(title, color):
    box(0, 3.29, .15, 5.66, 1.07, .19, bark, .05)
    box(0, 3.29, .25, 5.51, .94, .06, cream, .02)
    # Block-painted lettering on an aged cream lightbox.
    strokes = {
        "W": ["0600224046"], "E": ["46060040", "0323"], "A": ["00064640", "0343"],
        "P": ["0006464303"], "O": ["0006464000"], "N": ["00064046"],
        "S": ["460603434000"], "R": ["0006464303","1340"], "K": ["0006","0246","1340"],
    }
    for i, letter in enumerate(title):
        for path in strokes[letter]:
            points = [((i-(len(title)-1)/2)*(.8 if title == "PERKS" else .65)+(int(a)-2)*.103, 3.29+(int(b)-3)*.097)
                      for a,b in zip(path[::2], path[1::2])]
            for a,b in zip(points, points[1:]):
                bar(*a, *b, .285, .132, color, .017)
    for s in (-1, 1):
        for y in (2.91, 3.67):
            wheel(s*2.65, y, .29, .036, .018, iron)
        for i in range(3):
            box(s*2.47, 3.15+i*.14, .29, .22, .074, .015, color)
        box(s*2.39, 3.89, .14, .06, .06, .94, iron)
        box(s*2.39, 3.84, .57, .41, .15, .27, iron, .06)
        box(s*2.39, 3.75, .57, .34, .05, .22, "Bulb")


def case(x, y, z, color):
    box(x, y+.18, z, 1.03, .36, .62, color, .055)
    box(x, y+.33, z, 1.09, .12, .66, color, .042)
    for side in (-1, 1):
        box(x+side*.34, y+.2, z, .1, .41, .68, iron, .026)
        box(x+side*.34, y+.26, z+.35, .074, .122, .036, steel)
    box(x, y+.17, z+.325, .25, .079, .062, bark)


def tonics(side):
    for shelf, y in enumerate((.85, 1.23)):
        for j, tint in enumerate(("fd5571","49edce","b079ff")):
            x, z = side*(1.08+j*.45), (-.12 if not shelf else -1.94)
            spindle(x, y, z, [(0,.12),(.04,.17),(.29,.17),(.39,.085),(.46,.085)], tint)
            spindle(x, y, z, [(.12,.174),(.255,.174)], cream)
            spindle(x, y, z, [(.45,.115),(.54,.115)], brass)
            box(x, y+.186, z+.175, .085, .087, .016, tint)


def booth(perks=False):
    box(0, 1.5, -2.35, 5.24, 3, .11, bark)
    for i in range(17):
        box((i-8)*.31, 1.43, -2.26, .30, 2.8, .08, rng.choice([wood,"764330","88482b"]))
    box(0, 1.18, -1.99, 5.1, .09, .67, bark)
    for i in (-1, 1):
        x = i*2.55
        box(x, 1.5, -1.21, .1, 3, 2.3, "613729")
        box(x, 1.52, -.02, .2, 3.04, .2, bark, .02)
        for y in (.16, .83, 2.57):
            box(x, y, -.02, .22, .18, .22, iron)
            wheel(x, y, .099, .038, .05, steel)
        if perks:
            tonics(i)
        else:
            case(i*1.49, .85, -.16, "698061")
            case(i*1.82, 1.23, -1.93, "916754")
            case(i*1.76, 1.62, -1.93, "77845e")
    box(0, .4, -.1, 5.2, .8, .6, "564a4a")
    box(0, .77, -.1, 5.59, .16, .84, wood, .023)
    box(0, .7, .3, 5.59, .061, .041, bark)
    box(0, .1, .23, 5.37, .1, .08, iron)
    box(0, 2.96, -1.22, 5.48, .13, 2.77, iron)
    for i in range(33):
        x = (i-16)*.16
        box(x, .41, .218, .075, .52, .072, rng.choice([steel,"826357","a4968c"]), .022)
        box(x, 3.05, -1.22, .097, .112, 2.71, rng.choice(["7a7778","767073","756361"]), .035)
    sign("PERKS" if perks else "WEAPONS", "472283" if perks else red)
    for i in range(11):
        x = (i-5)*.49
        y = 2.56 + .022*(i-5)**2/4
        if i:
            bar(x-.49, prev, x, y, .21, .023, ink)
        prev = y
        spindle(x,y,.21,[(-.095,.055), (0,.047)],iron)
        spindle(x,y,.21,[(-.245,.02),(-.21,.083),(-.15,.095),(-.087,.052)],"Bulb")
    mesh("PerksBooth" if perks else "Booth")


def vendor(perks=False):
    suit = "9966ed" if perks else "ffb42c"
    box(0, .82, 0, .84, .84, .61, suit, .14)
    box(0, .81, .3, .53, .59, .06, "693627", .022)
    for s in (-1,1):
        box(.45*s, 1.0, .14, .29, .43, .46, suit, .095, s*.24)
        box(.43*s, .99, .42, .27, .23, .29, iron, .08)
    spindle(0, 1.56, 0, [(-.45,.29),(-.31,.45),(.16,.5),(.34,.42),(.45,.24),(.48,.07)], suit, 20)
    box(0, 1.56, .39, .87, .44, .31, ink, .15)
    box(0, 1.58, .48, .78, .35, .21, "29566d", .102)
    for s in (-1,1):
        box(.176*s, 1.57, .59, .062, .133, .03, "Ice", .012)
        wheel(.245*s, 1.3, .45, .123, .17, iron)
        wheel(.245*s, 1.3, .54, .091, .037, brass)
    wheel(0, 1.298, .53, .167, .17, ink)
    for i in range(3):
        box(0, 1.231+i*.064, .62, .18, .027, .02, steel)
    spindle(0, 1.76, 0, [(0,.524),(.04,.54),(.14,.47),(.26,.37),(.33,.19),(.34,.012)], suit, 20)
    box(0, 1.776, .365, .84, .078, .54, suit, .04)
    if perks:
        box(0, 1.953, .438, .24, .075, .05, cream)
        box(0, 1.953, .44, .075, .24, .05, cream)
    mesh("PerksVendor" if perks else "Vendor")


def helicopter():
    jade, deep, sage = "527774", "2e494d", "75a096"
    loft([rounded(x,y,0,w,d,r) for x,y,w,d,r in [
        (0,.39,3.1,1.31,.4),(.05,.46,3.65,1.59,.48),(.18,.75,4.14,1.92,.76),
        (.22,1.12,4.19,1.98,.75),(.15,1.29,4.06,1.96,.68),(.07,1.41,3.87,1.89,.59)]],
        [deep, deep, jade, jade, jade, sage])
    loft([rounded(x,y,0,w,d,.38) for x,y,w,d in
          [(.01,1.34,3.66,1.89),(-.17,2.06,3.2,1.69),(-.19,2.14,3.13,1.62)]],
         ["101724","233d52","43627a"])
    loft([rounded(-.19,y,0,w,d,.32) for y,w,d in
          [(2.05,3.28,1.77),(2.19,3.21,1.76),(2.34,2.87,1.53)]],jade)
    for s in (-1, 1):
        for x in (-1.38, .68, 1.53):
            loft([rounded(x-dx,y,s*z,.104,.114,.01) for dx,y,z in
                  [(0,1.34,.92),(.12 if x>1 else .018,2.14,.837)]],jade)
        box(-.39, 1.34, s*.959, 1.39, 1.56, .123, deep, .06)
        box(-.39, 1.33, s*1.03, 1.24, 1.39, .061, "101521", .025)
        box(-.39, .61, s*1.12, 1.36, .12, .39, steel, .024)
        box(.55, 1.23, s*.984, .19, .053, .079, cream)
        box(.97, 1, s*.984, 1.04, .129, .052, brass)
        wheel(1.38, .815, s*.94, .08, .045, "Red")
        # Engine nacelles, exhaust cowls and skids.
        spindle(-.32,2.36,s*.475,[(-1.22,.22),(-1,.34),(.68,.33),(1,.19)],deep,16,"x")
        wheel(.692, 2.36, s*.475, .172, .06, ink, "x")
        for i in range(5):
            box(-1+i*.11, 2.43, s*.783, .06, .23, .046, ink, roll=-.24)
        for x in (-1.13, 1.08):
            loft([rounded(x, y, z*s, .124, .103, .024)
                  for y,z in [(.084,1.12),(.59,.62)]],steel)
        bar(-1.74, .09, 1.66, .09, s*1.113, .159, iron)
        bar(1.66, .09, 1.978, .246, s*1.113, .154, iron)
        bar(1.94, .231, 2.04, .277, s*1.113, .157, brass)
        wheel(2.26, 1.01, s*.33, .122, .131, iron, "x")
        wheel(2.33, 1.01, s*.33, .091, .043, "Bulb", "x")
    bar(1.47, 2.08, 1.89, 1.36, 0, .089, jade)
    loft([rounded(y, x, 0, w, d, .14) for x,y,w,d in
          [(-4.52,1.78,.41,.29),(-3.9,1.74,.44,.36),(-1.5,1.49,1.17,1.11)]],jade,"x")
    bar(-4.21, 1.72, -4.61, 2.67, 0, .449, deep, .23)
    bar(-4.55, 2.54, -4.61, 2.67, 0, .457, brass, .24)
    box(-3.73, 1.78, 0, .54, .12, 2.09, jade, .04)
    for s in (-1, 1):
        box(-3.73, 1.78, s*1.02, .54, .126, .14, brass, .036)
    wheel(-4.26, 1.86, .23, .154, .353, iron)
    spindle(0,2.55,0,[(-.29,.49),(.086,.346),(.112,.13),(.36,.129)],iron)
    mesh("Helicopter", True)
    spindle(0,0,0,[(-.12,.235),(.095,.241),(.187,.114)],steel)
    for s in (-1,1):
        for axis in (0,1):
            box(s*1.73*axis, 0, s*1.73*(1-axis), 3.13 if axis else .206, .064,
                .206 if axis else 3.13, iron, .02)
            box(s*3.176*axis, 0, s*3.176*(1-axis), .155 if axis else .21, .078,
                .21 if axis else .155, brass)
    mesh("Rotor")
    for sign in (-1,1):
        box(0,0,0,.114,1.33,.056,steel,roll=sign*tau/8)
    wheel(0,0,.063,.117,.086,brass)
    mesh("TailRotor")


def furniture():
    box(0, .56, 0, 1.09, 1.095, 1.06, "814833", .018)
    for s in (-1, 1):
        for y in (.075, 1.04):
            box(0,y,s*.542,1.12,.127,.067,wood)
            box(s*.544,y,0,.071,.127,1.09,wood)
        box(.49*s,.56,.553,.128,1.09,.075,wood)
        box(.49*s,1.118,0,.133,.067,1.13,wood)
        bar(.39*s,.164,-.39*s,.946,.56,.111,wood,.075)
        for y in (.077,1.044):
            wheel(.49*s,y,.599,.03,.044,iron)
    mesh("Crate")
    for s in (-1, 1):
        box(s*1.5, 1.38, 0, .107, 2.8, .107, steel)
    for y in (.17, 2.43, 2.74):
        box(0,y,0,3.01,.058,.06,steel)
    for i in range(18):
        x = i*.3-3.6
        for sign in (-1,1):
            a, b = maxfence(x), maxfence(x+2.1)
            bar(sign*a, .173+(a-x)*1.074, sign*b, .173+(b-x)*1.074, 0, .018, "726d76")
    mesh("Fence")
    spindle(0,0,0,[(0,.27),(.324,.26),(.399,.093),(4.36,.06)],steel)
    box(.52, 4.29, 0, 1.12, .085, .087, steel)
    box(1.12, 4.259, 0, .757, .154, .367, iron, .075)
    box(1.12, 4.17, 0, .654, .059, .286, "Bulb", .029)
    mesh("Lamp")
    box(0,.035,0,.491,.07,.491,iron,.018)
    spindle(0,0,0,[(.065,.194),(.25,.141),(.403,.098),(.596,.041)],"fe5d24")
    spindle(0,0,0,[(.25,.148),(.403,.104)],cream)
    mesh("Cone")


def maxfence(x):
    return min(1.5,max(-1.5,x))


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    material("Bulb","ffcf88",4.5)
    material("Red","ff351f",5.2)
    material("Ice","b9f4ff",1.3)
    booth()
    vendor()
    helicopter()
    furniture()
    booth(True)
    vendor(True)
    DEST.parent.mkdir(parents=True,exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(DEST),export_format="GLB",
                              export_texcoords=False,export_animations=False)
