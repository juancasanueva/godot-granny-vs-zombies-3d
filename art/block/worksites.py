"""Rebuild Downtown's fuel stop and construction kit with Blender --background --python."""
from math import atan2, cos, hypot, pi, sin
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
iron, rubber, steel, silver = "292937", "171621", "586078", "c0c6c7"
cream, red, teal, amber = "fff0cf", "df3631", "09797b", "ffb924"
orange, timber, rust, cement = "f0591e", "cc8955", "a3432f", "b6a99d"


def profile(points, z, depth, color):
    loft([[(x,y,z+t*depth/2) for x,y in points] for t in (-1,1)],color)


def beam(a, b, z, width, depth, color, bevel=0):
    x,y = a
    dx,dy = b[0]-x,b[1]-y
    box(x+dx/2,y+dy/2,z,hypot(dx,dy),width,depth,color,bevel,atan2(dy,dx))


def lettering(text, x, y, z, width, height, ink):
    # Fit the built-in type to both faces. Keep the letters in the assembly.
    font = bpy.data.curves.new(text,"FONT")
    font.body = text
    font.offset = .019
    font.resolution_u = 4
    obj = bpy.data.objects.new("Lettering",font)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.update()
    shape = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    shape.calc_loop_triangles()
    left, right = min(v.co.x for v in shape.vertices), max(v.co.x for v in shape.vertices)
    low, high = min(v.co.y for v in shape.vertices), max(v.co.y for v in shape.vertices)
    for side in (-1,1):
        start = len(kit["vertices"])
        for vert in shape.vertices:
            u = (vert.co.x-left)/(right-left)-.5
            v = (vert.co.y-low)/(high-low)-.5
            kit["vertices"].append((side*(x+width*u),-side*z,y+height*v))
            kit["colors"].extend((1,1,1,1))
        for tri in shape.loop_triangles:
            kit["faces"].append(tuple(start+i for i in tri.vertices))
            kit["surfaces"].append(ink)
    bpy.data.objects.remove(obj,do_unlink=True)


def flash(x, y, z, scale, roof=False):
    # The same lightning medallion is visible at street and rooftop height.
    axis = "y" if roof else "z"
    for r,depth,color in [(1,.09,cream),(.87,.12,red)]:
        wheel(x,y,z,r*scale,depth*scale,color,axis)
    bolt = [(-.03,.71),(.49,.71),(.07,.1),(.41,.1),(-.39,-.74),(-.1,-.12),(-.45,-.12)]
    loft([[(u*scale,t*scale,v*scale) for u,v in bolt] for t in (-.08,.08)],
         "Lemon",axis,center=(x,y,z))


def fuel_island():
    box(0,.1,0,6.12,.2,2.4,steel,.23)
    box(0,.205,0,6.02,.09,2.3,"afa9a6",.22)
    for s in (-1,1):
        x = s*1.29
        # The outer columns frame the pumps instead of hiding their meters.
        spindle(2.51*s,0,0,[(.24,.25),(.62,.226),(.69,.17),(2.81,.17),(3.1,.37)],teal,16)
        for h in (.74,2.72):
            spindle(2.51*s,0,0,[(h,.19),(h+.085,.19)],cream,16)
        box(x,.34,0,1.02,.18,.84,iron,.09)
        box(x,.90,0,.91,1.05,.72,red,.14)
        box(x,1.6,0,.97,.85,.77,cream,.15)
        box(x,2,0,.91,.16,.73,red,.10)
        box(x,1.22,0,1,.088,.79,silver,.05)
        for face in (-1,1):
            box(x,1.675,.388*face,.77,.395,.058,iron,.043)
            box(x,1.71,.419*face,.605,.183,.015,"Mint")
            for j in range(-2,3):
                box(x+j*.11,1.71,.43*face,.058,.112,.012,iron)
                box(x+j*.11,1.71,.439*face,.026,.069,.009,"Mint")
            for k,color in enumerate((amber,teal,red)):
                wheel(x+(k-1)*.172,1.38,.398*face,.06,.045,color)
            flash(x,.833,.36*face,.274)
            for h in (.53,.59):
                box(x,h,.364*face,.56,.028,.017,iron)
        # Hanging return hose, nozzle cradle and grip.
        hose = [(.39,1.85),(.6,1.85),(.72,1.71),(.77,1.12),(.75,.68),
                (.66,.52),(.53,.49),(.41,.59),(.39,.89),(.43,1.13)]
        for a,b in zip(hose,hose[1:]):
            beam((x+s*a[0],a[1]),(x+s*b[0],b[1]),.295,.072,.077,rubber,.03)
        beam((x+s*.43,1.1),(x+s*.56,1.44),.36,.134,.15,iron,.028)
        box(x+s*.53,1.385,.404,.18,.21,.122,teal,.032,-s*.33)
        box(x+s*.458,1.531,.377,.16,.071,.074,silver)
        for side in (-1,1):
            box(x,3.012,side*.88,1.77,.144,.45,iron,.066)
            box(x,2.939,side*.88,1.61,.062,.314,"Lemon",.025)
    # Streamlined layered fascia and a winged badge on top for the high camera.
    for y,w,h,d,color in [(3.1,6.23,.19,2.9,cream),(3.23,6.39,.14,3.07,teal),
                          (3.45,6.32,.37,3,red),(3.562,6.36,.066,3.024,"Lemon"),
                          (3.72,6.4,.16,3.1,cream),(3.805,6.1,.07,2.8,teal)]:
        box(0,y,0,w,h,d,color,.31)
    for side in (-1,1):
        box(0,3.526,side*1.469,2.13,.91,.214,cream,.19)
        box(0,3.526,side*1.515,1.955,.766,.159,red,.145)
        for j in range(3):
            box(side*(1.71-.09*j),3.845,(j-1)*.235,2.05-.31*j,.044,.168,cream,.061)
    lettering("GAS",0,3.527,1.60,1.578,.525,"Lemon")
    flash(0,3.856,0,1.045,True)
    mesh("FuelIsland",True)


def fuel_sign():
    spindle(0,0,0,[(0,.39),(.19,.39),(.25,.21),(1.99,.16)],teal,16)
    for h in (.29,1.41):
        spindle(0,0,0,[(h,.235),(h+.117,.231)],cream)
    box(0,2.32,0,1.38,1.38,.28,red,.13)
    for y,price,ink in [(2.56,"3.59","Mint"),(2.02,"3.79","Lemon")]:
        box(0,y,0,1.226,.49,.32,iron,.07)
        lettering(price,.09,y,.166,.81,.335,ink)
        for face in (-1,1):
            wheel(-face*.438,y,.164*face,.087,.033,ink)
    box(0,3.12,0,1.56,.63,.36,teal,.13)
    lettering("GAS",0,3.1,.184,1.173,.398,"Lemon")
    wheel(0,4,0,.73,.265,cream)
    wheel(0,4,0,.647,.312,red)
    for s in (-1,1):
        box(-.1*s,4,.162*s,.474,.708,.057,"Lemon",.046)
        box(-.1*s,4.118,.192*s,.338,.239,.023,teal,.027)
        box(-.1*s,3.647,.163*s,.611,.079,.063,"Lemon",.024)
        for a,b in [((.123,3.84),(.33,3.84)),((.33,3.81),(.33,4.151)),
                    ((.35,4.13),(.209,4.301))]:
            beam((s*a[0],a[1]),(s*b[0],b[1]),s*.165,.077,.05,"Lemon")
    mesh("FuelSign",True)


def stockpile():
    for x in (-.79,0,.79):
        box(x,.081,0,.215,.162,1.584,timber,.016)
    for j in range(-2,3):
        box(0,.191,j*.309,2,.08,.29,"e0ac72",.013)
    # Bell-ended concrete pipes stacked in a cradle.
    for z,y in [(-.492,.48),(0,.48),(.492,.48),(-.246,.91),(.246,.91)]:
        spindle(0,y,z,[(-.95,.244),(-.79,.244),(-.736,.214),(.95,.214)],cement,16,"x")
        for s in (-1,1):
            spindle(0,y,z,[(s*.947,.158),(s*.956,.158)],iron,16,"x")
    for x in (-.64,.64):
        box(x,1.16,0,.084,.047,.59,teal,.01)
        for s in (-1,1):
            loft([rounded(x,y,s*z,.084,.064,0) for z,y in
                  [(.692,.23),(.749,.5),(.472,1.016),(.282,1.178)]],teal)
    mesh("Stockpile")


def barricade(x):
    for side in (-1,1):
        leg = x+side*1.21
        box(leg,.1,2.11,.261,.2,.77,iron,.032)
        box(leg,.737,2.11,.135,1.312,.131,orange,.018)
        wheel(leg,1.44,2.11,.146,.12,iron)
        wheel(leg,1.44,2.17,.102,.069,"Beacon")
    for y in (.491,1.058):
        box(x,y,2.22,3.085,.319,.121,cream,.025)
        for i in range(-3,4):
            profile([(x+i*.41+dx,y+dy) for dx,dy in
                     [(-.206,-.155),(.005,-.155),(.206,.155),(-.005,.155)]],2.285,.016,orange)
    box(x,.785,2.323,.682,.682,.075,iron,.022,pi/4)
    box(x,.785,2.36,.59,.59,.044,amber,.02,pi/4)
    box(x,.881,2.389,.118,.332,.031,iron,.018)
    wheel(x,.602,2.39,.07,.042,iron)


def site():
    box(0,.109,0,7,.218,4.99,"8b766b",.076)
    box(-.46,.241,-.26,5.61,.176,3.932,cement,.036)
    # Partially decked steel frame with exposed rebar above the rear lintel.
    for x in (-2.94,-.46,2.02):
        for z in (-1.88,1.3):
            box(x,.484,z,.649,.312,.635,"928c8b",.036)
            box(x,.649,z,.5,.082,.496,iron)
            for side in (-1,1):
                box(x,2.777,z+side*.134,.342,4.23,.077,rust)
                if z<0:
                    spindle(x+side*.091,0,z,[(4.83,.029),(5.247,.029)],iron,8)
            box(x,2.777,z,.077,4.23,.245,"79342e")
        for h in (2.463,4.658):
            box(x,h,-.29,.194,.279,3.177,rust)
    for h in (2.463,4.658):
        for z in (-1.88,1.3):
            box(-.46,h,z,5.371,.277,.076,rust)
            for dy in (-.142,.142):
                box(-.46,h+dy,z,5.45,.078,.32,"cb5a35")
    box(-.46,2.742,-.29,5.489,.186,3.81,cement,.027)
    box(-1.708,4.925,-.29,2.812,.182,3.81,cement,.027)
    for x in (-2.767,-1.621,-.475,.67,1.815):
        for y in (2.471,4.663):
            box(x,y,1.361,.187,.219,.068,"762d26")
            for d in (-.057,.057):
                spindle(x,y+d,1.407,[(-.027,.029),(.021,.029)],silver,8,"z")
    for i in range(4):
        box(.59,4.916,-1.76+i*.299,3.44,.125,.272,timber if i%2 else "efba73",.011)
    # A ladder and stacked roof planks fill out the silhouette from above.
    for x in (.12,.79):
        beam((x,.36),(x+.54,3.33),1.585,.083,.086,amber)
    for i in range(9):
        box(.484+i*.055,.536+i*.306,1.585,.731,.066,.071,amber)
    for j in range(4):
        box(-1.78,5.062+j*.081,.57,1.96,.079,.397,timber if j%2 else "d89b58",.014)
    # Side scaffolding: two levels, cross bracing, rails and orange couplers.
    for x in (2.353,3.285):
        for z in (-2.08,-.28,1.52):
            spindle(x,0,z,[(.21,.057),(4.618,.057)],steel,8)
            for h in (1.66,3.66,4.53):
                spindle(x,h,z,[(-.082,.084),(.082,.084)],orange,8)
        spindle(x,4.53,0,[(-2.127,.053),(1.56,.053)],steel,8,"z")
    for h in (1.651,3.649):
        for j in range(3):
            box(2.52+j*.297,h,-.28,.27,.112,3.94,"edb967",.012)
        for side in (-1,1):
            loft([rounded(3.282,y,z,.087,.087,0) for y,z in
                  [(h-1.397,-.28+side*1.8),(h,-.28-side*1.8)]],steel)
    for x in (-1.674,1.674):
        barricade(x)
    mesh("BuildingSite")


def digger():
    # Compact crawler with separate track pads and recessed rollers.
    box(-.89,.476,0,2.29,.42,1.725,iron,.071)
    spindle(-.91,0,0,[(.595,.85),(.867,.852)],steel,16)
    for s in (-1,1):
        for r,z,d,color in [(.38,.904,.524,rubber),(.315,1.151,.053,steel)]:
            loft([rounded(-.887,h,.422,2.032+2*r,2*r,r) for h in (-d/2,d/2)],
                 color,"z",center=(0,0,s*z))
        for i in range(5):
            x = -1.874+.492*i
            wheel(x,.422,1.173*s,.227,.044,iron)
            wheel(x,.422,1.187*s,.111,.025,amber if i%4==0 else steel)
        for side in (-1,1):
            for i in range(10):
                box(-1.817+.207*i,.422+.381*side,.902*s,.128,.082,.536,"363140")
            for j in range(-2,3):
                a = pi*j/6
                box(-.887+side*(1.018+.381*cos(a)),.422+.381*sin(a),.902*s,
                    .081,.139,.536,"363140",0,side*a)
    box(-.958,1.064,0,2.73,.468,1.995,amber,.191)
    box(-1.92,1.426,0,.819,.719,1.936,amber,.172)
    box(-2.297,1.27,0,.081,.204,1.615,iron,.03)
    for i in range(-3,4):
        box(-2.325,1.547,i*.163,.029,.225,.082,iron)
    for s in (-1,1):
        box(-1.926,1.444,s*.972,.589,.289,.039,iron,.025)
        for i in range(4):
            box(-2.12+i*.131,1.446,s,.05,.212,.019,amber,0,-.28)
        box(-2.296,1.27,s*.68,.099,.125,.216,red,.018)
    # Forward-raked cab with a blue glass gradient and narrow pillar frames.
    loft([rounded(x,y,0,w,d,.104) for x,y,w,d in
          [(-.83,1.287,1.49,1.691),(-.83,1.424,1.48,1.68),(-.949,2.541,1.213,1.546)]],
         ["223143","274463","71aec6"])
    for s in (-1,1):
        for a,b in [((-1.524,1.298),(-1.524,2.555)),((-.14,1.298),(-.391,2.546))]:
            beam(a,b,s*.766,.12,.171,iron,.025)
        box(-1.172,1.944,s*.809,.062,1.194,.077,iron)
        box(-.82,1.475,s*.839,1.297,.113,.083,iron)
        box(-.959,1.64,s*.847,.215,.049,.043,silver)
        box(-.315,2.586,s*.594,.169,.187,.231,iron,.036)
        box(-.23,2.586,s*.594,.022,.122,.161,"Lemon")
    box(-.957,2.598,0,1.587,.159,1.832,amber,.101)
    box(-1.032,2.685,0,.707,.054,.903,"ffe18b",.034)
    spindle(-1.439,2.655,0,[(0,.146),(.08,.15)],iron)
    spindle(-1.439,2.73,0,[(0,.12),(.156,.109),(.194,.068)],"Beacon")
    # Boom, dipper and paired polished hydraulic pistons.
    profile([(-.17,1.04),(.197,1.014),(1.028,2.492),(2.016,2.734),
             (1.974,3.057),(.814,2.968),(.61,2.802)],0,.518,amber)
    profile([(1.649,2.827),(1.87,3.204),(2.216,3.122),(2.11,.772),(1.831,.61)],0,.369,"ed871b")
    for s in (-1,1):
        for a,b,c in [((.227,1.097),(.683,1.975),(.977,2.616)),
                      ((1.105,2.82),(1.669,2.963),(1.98,3.029)),
                      ((1.948,2.527),(1.948,1.692),(1.947,.765))]:
            beam(a,b,s*.285,.133,.119,iron,.013)
            beam(b,c,s*.285,.069,.067,silver)
        for x,y in [(.097,1.172),(.949,2.678),(1.942,2.927),(1.951,.758)]:
            wheel(x,y,.326*s,.137,.085,steel)
            wheel(x,y,.373*s,.063,.029,silver)
    bucket = [(1.167,.271),(1.97,.108),(2.265,.312),(2.345,.609),
              (2.152,.831),(1.802,.851),(1.737,.513)]
    for s in (-1,1):
        profile(bucket,s*.535,.086,steel)
        wheel(1.967,.674,s*.591,.125,.067,iron)
    profile(bucket[:6]+[(1.836,.71),(2.129,.707),(2.114,.367),(1.938,.274)],0,1.067,iron)
    for j in range(-2,3):
        box(1.168,.232,j*.22,.364,.099,.145,silver,.022,-.197)
    mesh("Digger",True)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    material("Lemon","fff0ac",1.24)
    material("Mint","83ffe0",1.18)
    material("Beacon","ff9a17",1.92)
    fuel_island()
    fuel_sign()
    stockpile()
    site()
    digger()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/worksites.glb"),
                              export_format="GLB",export_texcoords=False,export_animations=False)
