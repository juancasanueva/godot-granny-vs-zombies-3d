"""Rebuild the Maple Night set in an isolated, factory-default Blender scene."""
from math import cos, sin, tau, atan, hypot
from pathlib import Path
from random import Random

import bmesh
import bpy
from mathutils import Vector

DEST = Path(__file__).resolve().parents[2] / "models" / "block" / "neighborhood.glb"
rng = Random(82)
trim, iron, brass, slate, glass = "c8c6c5", "262436", "af794b", "303240", "181c2a"
mats = {}
vertices, faces, colors, surfaces = [], [], [], []


def material(name, color="ffffff", emission=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    tree = m.node_tree
    bs = tree.nodes.get("Principled BSDF")
    if emission:
        bs.inputs["Base Color"].default_value = (*rgb(color), 1)
        bs.inputs["Emission Color"].default_value = (*rgb(color), 1)
        bs.inputs["Emission Strength"].default_value = emission
    else:
        paint = tree.nodes.new("ShaderNodeVertexColor")
        paint.layer_name = "Paint"
        tree.links.new(paint.outputs["Color"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = .38 if name == "Enamel" else .74
    mats[name] = m


def rgb(code):
    return tuple((v / 255) ** 2.2 for v in bytes.fromhex(code))


def mesh(name, enamel=False):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    for key in dict.fromkeys(surfaces):
        data.materials.append(mats["Enamel" if enamel and key == "Paint" else key])
    indices = dict(zip(dict.fromkeys(surfaces), range(len(data.materials))))
    data.polygons.foreach_set("material_index", [indices[m] for m in surfaces])
    paint = data.color_attributes.new(name="Paint", type="BYTE_COLOR", domain="POINT")
    paint.data.foreach_set("color", colors)
    bm = bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(data)
    bm.free()
    bpy.context.collection.objects.link(bpy.data.objects.new(name, data))
    vertices.clear()
    faces.clear()
    colors.clear()
    surfaces.clear()


def loft(rings, color, axis="y", roll=0, center=(0, 0, 0)):
    # Work in Godot coordinates. Separate closed shells let paint stay crisp.
    start, n = len(vertices), len(rings[0])
    x, y, z = center
    tint = rgb("ffffff" if isinstance(color,list) or color in mats else color)
    c, s = cos(roll), sin(roll)
    for level,ring in enumerate(rings):
        if isinstance(color,list):
            tint = rgb(color[level])
        for i, j, k in ring:
            if axis == "z":
                j, k = k, j
            elif axis == "x":
                i, j = j, i
            vertices.append((x + c*i - s*j, -z - k, y + s*i + c*j))
            colors.extend((*tint, 1))
    faces.append(tuple(range(start, start + n)))
    for layer in range(len(rings)-1):
        a = start + n*layer
        for i in range(n):
            b, d = a+i, a+(i+1) % n
            faces.append((b, b+n, d+n, d))
    faces.append(tuple(range(len(vertices)-n, len(vertices))))
    surfaces.extend([color if isinstance(color,str) and color in mats else "Paint"] * (2+n*(len(rings)-1)))


def rounded(x, y, z, w, d, radius):
    w, d = w/2, d/2
    if not radius:
        return [(x+a*w, y, z+b*d) for a,b in [(1,1),(-1,1),(-1,-1),(1,-1)]]
    r = min(w*.97, d*.97, radius)
    return [(x+a*(w-r) + r*cos((i+j/3)*tau/4), y, z+b*(d-r) + r*sin((i+j/3)*tau/4))
            for i,(a,b) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for j in range(4)]


def box(x, y, z, w, h, d, color, bevel=0, roll=0):
    b = min(bevel, w*.4, h*.4, d*.4)
    profile = [(-h/2, b), (-h/2+b, 0), (h/2-b, 0), (h/2, b)] if b else [(-h/2,0),(h/2,0)]
    loft([rounded(0, t, 0, w-k, d-k, bevel) for t,k in profile], color,
         roll=roll, center=(x,y,z))


def spindle(x, y, z, profile, color, n=12, axis="y"):
    loft([[(r*cos(tau*i/n), t, r*sin(tau*i/n)) for i in range(n)]
          for t,r in profile], color, axis, center=(x,y,z))


def wheel(x, y, z, r, w, color, axis="z"):
    spindle(x,y,z,[(-w/2,r*.81),(-w*.32,r),(w*.32,r),(w/2,r*.81)],color,16,axis)


def lantern(x, y, z, k):
    def shell(points, col):
        spindle(x,y,z,[(t*k,r*k) for t,r in points],col,6)
    shell([(-.43,.08),(-.32,.23),(-.27,.23),(-.235,.19)],iron)
    shell([(-.24,.177),(.24,.278)],"Lantern")
    for a in range(6):
        u, v = cos(a*tau/6), sin(a*tau/6)
        loft([rounded(x+u*r*k, y+h*k, z+v*r*k, .028*k, .028*k, 0)
              for h,r in [(-.26,.176),(.26,.281)]],iron)
    shell([(.23,.31),(.27,.355),(.32,.357),(.45,.116),(.49,.084)],iron)
    shell([(.46,.101),(.50,.099),(.64,.017)],brass)


def window(x, y, z, w, h, on=False):
    box(x,y,z,w+.14,h+.14,.12,trim)
    box(x,y,z+.064,w,h,.03,"Window" if on else glass)
    for dx in [-w*.165,w*.165]:
        box(x+dx,y,z+.094,.04,h,.038,trim)
    box(x,y+.045,z+.095,w,.042,.04,trim)
    box(x,y-h*.5-.07,z+.042,w+.24,.082,.212,trim)
    box(x,y+h*.5+.064,z+.018,w+.217,.073,.15,trim)


def gable(x, y, z, w, d, height, paint):
    loft([[(x-w/2,t,y),(x+w/2,t,y),(x,t,y+height)] for t in (z-d,z)],paint,"z")
    for i in range(8):
        box(x,y+(i+.5)*height/8,z,w*(7.5-i)/8,.028,.041,paint)
    span = w/2+.24
    angle = atan(height/(w/2))
    run = span/cos(angle)
    for side in (-1,1):
        a = -side*angle
        box(x+side*span/2,y+height-span/2*sin(angle)/cos(angle),z-d/2,
            run+.04,.167,d+.58,slate,roll=a)
        for j in range(9):
            count = max(2, round(d/.53))
            for k in range(count):
                distance = (j+.5)*run/9
                box(x+side*cos(angle)*distance, y+height+.134-sin(angle)*distance,
                    z+.29-(k+.5)*(d+.58)/count,run/9+.033,.081,(d+.58)/count-.008,
                    rng.choice(["383947","323341","424250","363747"]),roll=a+side*.11)
        box(x+side*span/2,y+height-span/2*sin(angle)/cos(angle),z+.34,run+.055,.244,.111,trim,roll=a)
        box(x+side*span,y-.15,z-d/2,.132,.176,d+.58,trim)
    box(x,y+height+.118,z-d/2,.16,.12,d+.615,slate)


def cottage(name, paint, door, side, glow):
    # Recessed front porch and projecting gable, with a second smaller dormer.
    box(0,1.66,-2.16,6.21,3.32,4.23,"473c48")
    for i in range(13):
        y = .14+i*.253
        box(0,y,-.027,6.2,.245,.144,paint)
        box(0,y-.102,.045,6.2,.025,.049,paint)
        for s in (-1,1):
            box(s*3.09,y,-2.17,.155,.245,4.31,paint)
        box(-side*1.52,y,.329,3.207,.245,.956,paint)
        box(-side*1.52,y-.102,.803,3.207,.026,.057,paint)
    for x,z in [(3.1*side,.052),(-3.1*side,.81),(.075*side,.81)]:
        box(x,1.64,z,.151,3.28,.157,trim)
    gable(0,3.31,0,6.32,4.36,2.38,paint)
    gable(-1.51*side,3.31,.91,3.25,2.37,1.32,paint)
    window(-1.51*side,3.71,.977,.84,.59,glow)
    for x in [.79,2.25]:
        window(-side*x,1.77,.858,1.059,1.024,glow and x < 1)
    # Slate canopy, turned posts, paneled door and brass hardware.
    x = 1.57*side
    box(x,2.903,.556,2.912,.154,1.323,slate)
    box(x,2.791,1.163,3,.134,.117,trim)
    for a in (-1,1):
        box(x+a*1.267,1.5,1.041,.15,2.58,.15,trim)
        box(x+a*1.267,.478,1.041,.213,.41,.214,trim)
        box(x+a*1.267,2.592,1.041,.225,.188,.225,trim)
    box(x,.126,.612,2.947,.255,1.35,"938c88",.034)
    box(x,.085,1.393,1.515,.17,.312,"b3ada3",.033)
    box(x,.266,.593,1.07,.024,.493,"583b36",.01)
    box(x,.281,.593,.988,.012,.416,"8e6342")
    box(x,1.425,.09,1.456,2.441,.143,trim)
    box(x,1.409,.163,1.214,2.307,.104,door)
    box(x,1.88,.228,.993,.96,.04,glass)
    for i in [-1,1]:
        box(x+i*.17,1.88,.266,.033,.96,.052,trim)
        box(x,1.88+i*.16,.268,1,.032,.05,trim)
        box(x+i*.262,.852,.243,.417,.8,.059,door,.037)
    wheel(x-.48,1.256,.295,.081,.127,brass)
    box(x-.952,1.921,.167,.167,.5,.21,iron)
    lantern(x-.952,1.908,.36,.638)
    for row in range(21):
        for j in [-1,1]:
            box(-side*3.18, .145+row*.263,-1.59+j*.251,.716,.254,.49,
                rng.choice(["796c71","746972","867778","726575"]))
    box(-side*3.18,5.54,-1.59,.908,.199,1.215,"9f9491")
    mesh(name)


def tuft(x, y, z, height):
    # Three blades, each a tapered triangular extrusion.
    for i in range(3):
        dx, dz = rng.uniform(-.097,.097),rng.uniform(-.097,.097)
        loft([[(x-.016,y,z),(x+.016,y,z+.008),(x+.016,y,z-.012)],
              [(x+dx+a,y+height,z+dz+b) for a,b in
               [(-.002,0),(.002,.001),(.002,-.001)]]],
             rng.choice(["295227","315c30","40692d","517734","325524"]))


def yard():
    # Clipped hedges with a broken, leafy silhouette and dark feet.
    loft([rounded(0,y,0,w,d,r) for y,w,d,r in
          [(.015,.66,1.53,.115),(.17,.785,1.693,.133),(.774,.79,1.686,.118),
           (.902,.71,1.61,.143),(.939,.556,1.415,.162)]],"29582b")
    for i in range(118):
        x,z = rng.uniform(-.305,.305), rng.uniform(-.765,.765)
        y = rng.uniform(.14,.83)
        if i%2:
            x = rng.choice([-.366,.366])
        else:
            y = .901
        spindle(x,y,z,[(-.07,.052),(.005,.097),(.067,.041)],
                rng.choice(["26532a","346532","254d26","386335"]),5)
    mesh("Hedge")
    for i in range(205):
        tuft(rng.uniform(-1.69,1.69),0,rng.uniform(-.68,.68),rng.uniform(.05,.205))
    mesh("Grass")
    for h in [.296,.886]:
        box(0,h,-.086,3.072,.106,.08,trim)
    for i in range(-5,6):
        x = i*.296
        h = 1.21 if abs(i)==5 else 1.083
        loft([rounded(x,y,0,w,d,0) for y,w,d in
              [(.018,.156,.095),(h,.156,.095),(h+.115,.011,.014)]],trim)
        for y in [.296,.886]:
            spindle(x,y,.049,[(-.004,.012),(.007,.012)],"817b78",5,"z")
    mesh("Pickets")
    spindle(0,0,0,[(0,.223),(2.931,.111)],"543840")
    for i in range(5):
        h,r = 1.06+i*.81,1.68-i*.243
        rings = []
        for y,radius in [(h,r),(h+.732,r*.58),(h+1.98,.039)]:
            rings.append([(radius*cos(j*tau/24), y+(j%2)*.21+rng.uniform(-.1,.1),
                           radius*sin(j*tau/24)) for j in range(24)])
        loft(rings,["183329","1f3a29","26452c","2f5136","365c35"][i])
    mesh("Fir")


def street_furniture():
    spindle(0,0,0,[(0,.217),(.075,.217),(.112,.191),(.72,.161),(.757,.185),
                   (.815,.185),(.922,.103),(3.221,.063),(3.32,.132),(3.4,.136)],iron)
    for y,r in [(.128,.207),(.696,.184),(3.18,.098),(3.35,.15)]:
        spindle(0,y,0,[(-.022,r),(.022,r)],"494351")
    lantern(0,3.734,0,1.04)
    mesh("Lantern")
    box(0,.62,0,.142,1.24,.15,"89533b",.025)
    box(0,1.083,0,.155,.137,.944,"714335",.022)
    arch = [(-.204,1.157),(.204,1.157)]
    arch.extend([(.204*cos(i*tau/20),1.412+.204*sin(i*tau/20)) for i in range(11)])
    loft([[(x,z,y) for x,y in arch] for z in [-.349,.349]],"eee7dc","z")
    box(0,1.488,.356,.108,.038,.057,iron)
    box(.222,1.521,.032,.031,.389,.038,"d33231")
    box(.222,1.689,.137,.034,.137,.201,"da2b38")
    wheel(.224,1.341,.032,.048,.042,brass,"x")
    mesh("Postbox")
    for s in (-1,1):
        for t in (-1,1):
            box(s*.423,.233,t*.315,.074,.433,.076,"264799")
    box(0,.892,0,.953,1.111,.773,"3059b8",.074)
    spindle(0,1.412,0,[(-.463,.378),(.463,.378)],"3664c8",20,"x")
    box(0,1.294,.405,.762,.198,.164,"16264b",.036)
    box(0,1.197,.444,.833,.067,.265,"3964bc")
    box(.476,1.125,0,.03,.33,.525,trim)
    for sign in (-1,1):
        for i in range(8):
            box(.494,1.074+.023*i,sign*.028*i,.01,.031,.043,"244081")
    mesh("DropBox")
    red = "d83d31"
    spindle(0,0,0,[(0,.236),(.105,.234),(.119,.18),(.742,.175),(.79,.231),
                   (.856,.231),(.89,.188),(.993,.136),(1.024,.065)],red)
    spindle(0,1.027,0,[(0,.078),(.092,.074)],"93212a",6)
    wheel(0,.48,0,.144,.647,red,"x")
    for s in [-1,1]:
        wheel(s*.329,.48,0,.107,.081,"9d2630","x")
    wheel(0,.479,.178,.13,.186,"9e262a")
    mesh("Hydrant")
    for s in (-1,1):
        for t in (-1,1):
            wheel(s*.392,.15,t*.319,.157,.129,iron)
            wheel(s*.392,.15,t*.319,.073,.151,"d8cbb9")
        box(-.642,.674,s*.242,.068,1.213,.045,iron,roll=.607)
    box(-.984,1.149,0,.069,.083,.614,iron,.025)
    box(0,.213,0,.95,.253,.622,red,.088)
    box(.091,.437,0,.51,.321,.507,"921a23",.123)
    wheel(.104,.58,0,.2,.08,iron,"y")
    wheel(.211,.641,0,.077,.064,"48434b","y")
    mesh("Mower")
    wheel(0,.007,0,.467,.039,iron,"y")
    spindle(0,.032,0,[(0,.422),(.008,.421)],"11111c",24)
    for i in range(-5,6):
        w = 2*(.425**2-(i*.076)**2)**.5
        box(i*.076,.044,0,.027,.014,w,"4f4950")
        box(0,.044,i*.076,w,.014,.025,"534d52")
    mesh("Grate")
    for i in range(8):
        x = (i-3.5)*1.253
        box(x,.025,0,1.243,.199,1.143,rng.choice(["8b8b91","949194","898990"]),.017)
        box(x,.029,.979,1.246,.192,.189,"c6c1bd",.016)
    box(0,.029,.721,10.024,.14,.338,"20421b")
    for i in range(117):
        tuft(rng.uniform(-4.89,4.89),.093,rng.uniform(.617,.824),rng.uniform(.026,.054))
    mesh("Pavement")
    for i in range(4):
        box(0,.076,(i+.5)*.51,1.21,.135,.481,rng.choice(["aaa098","ab9e98","b2a7a5"]),.013)
    mesh("Walk")
    for i in range(-4,5):
        box(0,.196,i*1.07,.37,.391,1.051,trim if i%2 else "de7642",.04)
    mesh("Barrier")


def vehicle(van):
    paint = "da9e31" if van else "778696"
    # Loft the flanks, bonnet and sloping windshield with a rounded waist.
    x = -.019 if van else -.202
    length = 3.67 if van else 3.998
    top = 2.035 if van else 1.657
    flat = 3.119 if van else 2.032
    base = 3.527 if van else 2.881
    loft([rounded(0,h,0,w,d,r) for h,w,d,r in
          [(.304,length-.24,1.591,.216),(.369,length,1.706,.243),
           (.728,length+.059,1.819,.288),(.988,length,1.814,.238),
           (1.072,length-.154,1.675,.242)]],paint)
    loft([rounded(x,y,0,w,d,.19) for y,w,d in
          [(1.029,base,1.659),(1.134,base-.067,1.664),
           (top-.115,flat+.121,1.427),(top,flat,1.375)]],["151823","10131d","293140","343c4b"])
    loft([rounded(x,y,0,w,d,.198) for y,w,d in
          [(top-.058,flat+.182,1.482),(top+.028,flat+.109,1.438),
           (top+.095,flat-.192,1.281)]],paint)
    for s in (-1,1):
        box(0,.462,s*.883,length*.405,.08,.063,iron,.019)
        box(x,.988,s*.899,base*.868,.033,.024,iron)
        for dx in [-.53,.511] if van else [-.089]:
            loft([rounded(x+dx,y,s*z,.092,.073,0)
                  for y,z in [(1.073,.821),(top-.04,.718)]],iron)
        for t in (-1,1):
            loft([rounded(x+t*w/2,y,s*d/2,.095,.102,0) for y,w,d in
                  [(1.067,base-.202,1.525),(top-.018,flat-.05,1.329)]],paint)
            ax = 1.142 if van else 1.244
            wheel(ax*t,.408,s*.846,.432,.227,"24222d")
            wheel(ax*t,.408,s*.96,.266,.055,"686572")
            wheel(ax*t,.408,s*.984,.174,.046,iron)
            for i in range(5):
                wheel(ax*t+.118*cos(tau*i/5),.408+.118*sin(tau*i/5),s*1.011,.033,.019,"aca89e")
            h = .679 if van else .815
            wheel(t*length/2,h,s*.537,.137,.098,iron,"x")
            wheel(t*(length/2+.033),h,s*.537,.11,.096,"e8e4d9" if t>0 else "cc1e29","x")
        box(s*length/2,.446,0,.127,.144,1.606,"a69f99",.058)
        box(s*length/2,.409,0,.134,.043,1.566,iron,.015)
        box(s*(length/2+.035),.672,0,.037,.164,.423,iron)
        for letter in range(6):
            box(s*(length/2+.056),.674,(letter-2.5)*.056,.014,.074,.028,"d69836")
        box(.136,.949,s*.914,.221,.041,.038,"d3caca")
        box(.675,1.19,s*.955,.23,.145,.264,paint,.067)
        box(.568,1.19,s*.97,.032,.109,.167,glass,.011)
    if van:
        box(x,top+.098,0,flat-.211,.022,.657,trim)
        for s in [-1,1]:
            box(x,top+.098,s*.365,flat-.211,.022,.068,"a74627")
            box(s*(length/2+.023),.876,0,.017,.312,.654,trim)
    else:
        box(1.973,.883,0,.145,.144,.753,iron,.043)
    mesh("Van" if van else "Coupe",True)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Enamel")
    material("Lantern","ffce8b",3.1)
    material("Window","ffb569",.32)
    cottage("CottageRed","8d3023","143d4a",1,False)
    cottage("CottageBlue","334951","65252a",-1,False)
    cottage("CottageOak","744633","285849",1,True)
    yard()
    street_furniture()
    vehicle(True)
    vehicle(False)
    DEST.parent.mkdir(parents=True,exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(DEST),export_format="GLB",
                              export_texcoords=False,export_animations=False)
