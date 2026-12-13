"""Generate just the night shift in an isolated Blender session.

blender --background --factory-startup --offline-mode --python-exit-code 1 --python art/cast/night_shift.py
"""
import sys
from pathlib import Path

import bpy

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
import build
from build import Part, CREAM, GOLD, INK, V

NAVY, COAL, IVORY = "243456", "19152d", "fff8e4"
RED, LEMON, AMBER = "ed344f", "eeff60", "ffbe0d"
VIOLET, PINK, PLUM = "8235cb", "ff3c92", "442166"
TEAL, SEA, MINT = "135065", "139c93", "56ffbc"
SIDES = [(-1, "L"), (1, "R")]


def face(chest, skin, shadow):
    build.ghoul_head(chest, 3, skin, shadow)
    return next(part for part in build.parts if part.name == "Head")


def band(part, color, y, h, x, z):
    part.profile(color, [(y,x,z,0,.81), (y+h,x,z,0,1)], n=24)


def uniform(skin, shadow, coat, trim, gloves, pants):
    build.legs(False, pants)
    chest = Part("Chest", (0,.69,0))
    chest.profile(coat, [
        (.62,.393,.306,0,.57), (.674,.42,.328,0,.9), (.85,.405,.326,0,1),
        (1.14,.42,.32,0,.96), (1.352,.434,.316,0,1), (1.455,.35,.27,0,.91),
        (1.539,.208,.204,0,.73)], n=24)
    chest.oval(skin, (0,1.5,0), (.19,.19,.18))
    hands = {}
    for s, suffix in SIDES:
        sleeve = Part("Sleeve"+suffix, (s*.36,1.31,0), chest)
        sleeve.sweep(coat, [
            (s*.288,1.326,-.11,.113), (s*.404,1.32,.012,.178),
            (s*.47,1.29,.21,.178), (s*.487,1.28,.573,.15)], 14)
        sleeve.sweep(trim, [(s*.484,1.28,.467,.171), (s*.488,1.28,.587,.17)], 14)
        hand = Part("Hand"+suffix, (s*.49,1.28,.58), sleeve)
        hand.oval(gloves, (s*.5,1.268,.702), (.171,.126,.159), power=.65)
        for i in range(4):
            x = s*(.37+.087*i)
            hand.oval(gloves, (x,1.214,.816), (.049,.127,.071), (.26,0,0), .57, 10)
        hand.oval(gloves, (s*.342,1.224,.719), (.077,.073,.116), (.26,0,0))
        hands[s] = hand
    return chest, face(chest, skin, shadow), hands


def firefighter():
    chest, head, hands = uniform("a8dc60", "668225", NAVY, LEMON, COAL, NAVY)
    for y in (.672, 1.137):
        band(chest, LEMON, y, .125, .435, .34)
        band(chest, IVORY, y+.037, .049, .44, .346)
    band(chest, COAL, .865, .109, .416, .342)
    chest.oval(GOLD, (0,.918,.342), (.111,.075,.026), power=.31)
    for y in (1.054, 1.336):
        chest.oval(AMBER, (0,y,.325), (.118,.031,.023), power=.4)
    for s, _ in SIDES:
        sleeve = hands[s].parent
        sleeve.sweep(IVORY, [(s*.485,1.28,.506,.177), (s*.486,1.28,.553,.177)], 14)
        chest.oval(AMBER, (s*.178,1.151,-.353), (.158,.476,.164), power=.61)
        chest.oval(COAL, (s*.178,1.104,-.357), (.166,.087,.17), power=.48)
        chest.sweep(COAL, [(s*.17,1.55,-.342,.04), (s*.251,1.563,-.12,.056),
                           (s*.296,1.455,.177,.055), (s*.318,.942,.232,.054)])
    hat = Part("FireHelmet", (0,2.32,0), head)
    # A swept neck brim, raised center comb and enamel flame shield.
    hat.profile(AMBER, [
        (2.254,.56,.694,-.09,.75), (2.31,.594,.726,-.092,1),
        (2.343,.514,.523,-.02,1), (2.52,.451,.457,-.01,.92),
        (2.682,.331,.358,-.014,1), (2.729,.166,.201,-.01,1)], n=28)
    hat.oval("ff9314", (0,2.481,-.042), (.093,.329,.474), power=.63)
    band(hat, COAL, 2.343, .081, .517, .523)
    hat.oval(IVORY, (0,2.512,.525), (.199,.223,.053), power=.64)
    hat.oval(RED, (0,2.512,.558), (.164,.182,.049), power=.65)
    hat.profile(LEMON, [(-.117,.05,.024,0,1), (-.061,.088,.027,0,1),
                       (.044,.066,.023,0,1), (.139,.008,.01,0,1)],
                at=(0,2.516,.602), rot=(0,0,-.17))


def cape(chest, color, edge):
    cloak = Part("Cape", (0,1.418,-.183), chest)
    cloak.profile(color, [
        (.312,.76,.274,-.419,.64), (.426,.743,.282,-.41,.84),
        (1.104,.572,.251,-.269,.96), (1.438,.444,.222,-.19,1),
        (1.667,.509,.16,-.222,.85)], pleats=.036, n=40)
    cloak.profile(edge, [(.313,.771,.281,-.419,.87), (.397,.765,.293,-.412,1)],
                  pleats=.036, n=40)


def magician():
    chest, head, hands = uniform("7bd5eb", "427ea5", PLUM, PINK, IVORY, COAL)
    cape(chest, VIOLET, GOLD)
    hat = Part("TopHat", (0,2.337,0), head)
    hat.profile(VIOLET, [
        (2.308,.569,.569,0,.65), (2.355,.611,.607,0,.96),
        (2.397,.589,.586,0,1), (2.412,.412,.418,0,.62), (2.677,.414,.418,0,.82),
        (3.022,.51,.51,0,1), (3.087,.507,.505,0,1), (3.117,.456,.457,0,.81)], n=24)
    band(hat, PINK, 2.414, .165, .438, .44)
    band(hat, GOLD, 2.566, .032, .439, .443)
    for x, y, z, size in [(0,2.691,.463,.126), (.267,2.904,.397,.063), (-.274,2.88,.386,.062)]:
        hat.oval(GOLD, (x,y,z), (size,size,.024), (0,x*2,.785), .25)
    chest.oval(IVORY, (0,1.171,.318), (.169,.32,.036), power=.6)
    for s, _ in SIDES:
        chest.oval(PINK, (s*.125,1.314,.366), (.126,.099,.063), (0,0,.28*s), .58)
        head.sweep(COAL, [(0,1.826,.451,.019), (s*.097,1.809,.474,.048),
                          (s*.234,1.788,.416,.037), (s*.343,1.828,.366,.022),
                          (s*.344,1.895,.332,.004)])
    chest.oval(GOLD, (0,1.314,.407), (.071,.071,.036))
    for y in (1.106, .968):
        chest.oval(COAL, (0,y,.351), (.031,.031,.022))
    wand = Part("Wand", (-.5,1.28,.76), hands[-1])
    wand.sweep(COAL, [(-.425,1.044,.76,.042), (-.706,1.982,.76,.042)])
    wand.sweep(IVORY, [(-.675,1.866,.76,.045), (-.722,2.032,.76,.045)])
    wand.oval(PINK, (-.728,2.064,.76), (.077,.077,.077), glow=True)


def thief():
    chest, head, hands = uniform("87e2a2", "459777", COAL, IVORY, COAL, NAVY)
    for y in (.698, .94, 1.182):
        band(chest, IVORY, y, .116, .433, .337)
    for s, _ in SIDES:
        hands[s].parent.sweep(IVORY, [(s*.459,1.3,.19,.188), (s*.474,1.296,.31,.185)])
    band(chest, RED, 1.369, .098, .431, .336)
    # The mask wraps around the skull but leaves the luminous eyes exposed.
    head.profile(COAL, [(1.916,.414,.396,.059,.88), (2.068,.469,.443,.042,1),
                        (2.232,.451,.407,.031,1)], n=24)
    for s, _ in SIDES:
        head.oval(COAL, (s*.173,2.074,.391), (.234,.194,.097), (0,s*.32,.16*s), .81)
    cap = Part("Beanie", (0,2.336,0), head)
    cap.profile(RED, [
        (2.234,.485,.467,0,.62), (2.295,.503,.488,0,1), (2.401,.49,.478,0,.92),
        (2.416,.453,.444,0,.69), (2.544,.43,.423,0,1),
        (2.656,.326,.311,0,1), (2.696,.094,.1,0,1)], n=24)
    cap.oval(COAL, (.13,2.326,.464), (.112,.054,.021), (0,.28,0), .35)
    bag = Part("LootSack", (.325,1.51,-.247), chest)
    bag.oval("c07834", (.45,1.073,-.421), (.497,.483,.395), power=.79)
    bag.oval("db9241", (.498,1.545,-.453), (.22,.23,.201), (0,0,.23), .57)
    bag.oval(RED, (.512,1.477,-.449), (.262,.069,.229), power=.69)
    for y in (1.657, 1.726, 1.795):
        bag.oval(GOLD, (.573,y,-.379), (.186,.052,.191), power=.45)
    bag.oval(GOLD, (.884,1.106,-.315), (.053,.221,.218), (0,-.4,0))
    bag.oval(LEMON, (.923,1.106,-.293), (.029,.153,.151), (0,-.4,0))


def necromancer():
    chest, head, hands = uniform("7edfb9", "308980", TEAL, SEA, "8eeec6", COAL)
    cape(chest, TEAL, SEA)
    for s, _ in SIDES:
        chest.sweep(SEA, [(s*.293,1.44,.218,.072), (s*.067,1.209,.34,.071),
                          (s*.16,.698,.312,.063)])
    chest.oval(GOLD, (0,1.25,.386), (.123,.124,.036), (0,0,.785), .45)
    chest.oval(MINT, (0,1.25,.418), (.083,.084,.024), (0,0,.785), .35, glow=True)
    hood = Part("Hood", (0,2.32,0), head)
    hood.profile(TEAL, [
        (1.441,.527,.323,-.107,.66), (1.815,.551,.435,-.055,.92),
        (2.408,.538,.515,-.01,1)], cut=.78, n=24)
    hood.profile(TEAL, [
        (2.382,.551,.53,-.01,.82), (2.456,.541,.515,-.01,1),
        (2.59,.465,.437,-.023,1), (2.766,.294,.311,-.118,.96),
        (2.869,.045,.06,-.394,.83)], n=24)
    for s, _ in SIDES:
        hood.sweep(SEA, [(s*.401,1.484,.149,.112), (s*.432,1.853,.239,.094),
                          (s*.407,2.158,.282,.088), (s*.301,2.35,.399,.087),
                          (0,2.441,.459,.084)], 12)
    hood.oval(MINT, (0,2.447,.553), (.079,.079,.031), (0,0,.785), .29, glow=True)
    staff = Part("SkullStaff", (.5,1.28,.76), hands[1])
    staff.sweep("63354b", [(.456,.157,.76,.051), (.509,1.21,.76,.067),
                           (.668,1.942,.76,.068), (.707,2.168,.76,.093)])
    staff.oval(GOLD, (.678,1.998,.76), (.133,.054,.119), power=.47)
    staff.oval(CREAM, (.713,2.282,.76), (.254,.238,.222), power=.73)
    for s, _ in SIDES:
        staff.oval(COAL, (.713+s*.106,2.294,.963), (.082,.095,.041))
        staff.oval(MINT, (.713+s*.106,2.294,1.001), (.042,.057,.026), glow=True)
        staff.sweep(SEA, [(.713+s*.167,2.42,.753,.089), (.713+s*.219,2.563,.743,.063),
                          (.713+s*.17,2.701,.739,.009)])
    for i in (-1, 0, 1):
        staff.oval(CREAM, (.713+i*.086,2.105,.897), (.036,.079,.074), power=.44)


def spider():
    chest = Part("Chest", (0,.457,0))
    chest.oval(PLUM, (0,.491,.01), (.448,.371,.54))
    chest.oval(COAL, (0,.585,-.588), (.57,.525,.643))
    # Paired arrow markings on the back of the abdomen.
    for s, suffix in SIDES:
        for i in range(2):
            z = -.405-i*.27
            chest.sweep(RED, [(0,1.108,z-.084,.042), (s*.212,1.063,z,.061),
                              (s*.355,.989,z+.092,.032)])
        # Front and rear pairs use the same joints as the death animation.
        for joint, tip, mount, x, z in [
            ("Sleeve"+suffix, "Hand"+suffix, .31, .76, 1.04),
            ("Middle"+suffix, "Toe"+suffix, .115, 1.174, .392),
            ("Flank"+suffix, "Claw"+suffix, -.12, 1.192, -.37),
            ("Left" if s < 0 else "Right", "Boot"+suffix, -.373, .825, -1.094),
        ]:
            knee = (s*x*.82, .774, mount+(z-mount)*.58)
            leg = Part(joint, (s*.269,.451,mount), None if tip.startswith("Boot") else chest)
            leg.sweep(PLUM, [(*leg.at,.122), (*knee,.099)], 12)
            leg.oval(RED, knee, (.122,.129,.117))
            foot = Part(tip, knee, leg)
            foot.sweep(COAL, [(*knee,.087), (s*x*.964,.503,z*.91,.114),
                              (s*x,.171,z,.063), (s*x*.897,.013,z,.017)], 12)
            foot.sweep(VIOLET, [(s*x*.926,.574,z*.874,.127),
                                (s*x*.967,.479,z*.917,.128)], 12)
    head = face(chest, "93ce9b", "427762")
    jaw = next(part for part in build.parts if part.name == "Jaw")
    # Meshes are already local to their pivots. Translate both pivots together.
    drop = V((0,-1.426,.478))
    head.at += drop
    jaw.at += drop
    fangs = Part("Mandibles", (0,.411,.865), head)
    for s, _ in SIDES:
        fangs.sweep(IVORY, [(s*.229,.427,.829,.065), (s*.261,.322,.948,.064),
                            (s*.237,.209,1.003,.049), (s*.169,.163,1.013,.009)])
        for x,y,z in [(.102,.963,.852), (.302,.875,.711)]:
            fangs.oval(COAL, (s*x,y,z), (.089,.087,.081))
            fangs.oval(RED, (s*x,y+.019,z+.042), (.065,.068,.063), glow=True)


def export(make, glow):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    build.parts = []
    build.paint = build.dye("Porcelain")
    build.light = build.dye("Embers", glow)
    make()
    for part in build.parts:
        part.bake()
    path = build.OUTPUT / (make.__name__+".glb")
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB",
                              export_vertex_color="ACTIVE", export_animations=False)
    print(path.name, len(build.parts), "parts,", sum(len(p.verts) for p in build.parts), "vertices")


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    for character, light in [(firefighter, AMBER), (spider, RED), (magician, PINK),
                             (thief, GOLD), (necromancer, MINT)]:
        export(character, light)
