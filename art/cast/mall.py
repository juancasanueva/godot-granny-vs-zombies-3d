"""Export the Midnight Mall rigs via execute_code in an isolated Blender MCP session."""
import sys
from pathlib import Path

import bpy

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from night_shift import AMBER, COAL, IVORY, LEMON, MINT, NAVY, PINK, PLUM, SIDES, band, export, uniform
from build import GOLD, Part

BLUE, CYAN, ROSE = "3171d6", "19edff", "ee1969"
ORANGE, APRICOT = "ff6b24", "ffb552"


def security_guard():
    chest, head, hands = uniform("a8dc60", "668225", BLUE, NAVY, "a8dc60", NAVY)
    band(chest, COAL, .707, .12, .444, .35)
    chest.oval(GOLD, (0,.766,.356), (.112,.074,.026), power=.34)
    # Radio, epaulettes and reflective bands over the patrol uniform.
    for s, _ in SIDES:
        chest.oval(NAVY, (s*.411,1.455,.047), (.19,.069,.189), power=.56)
        chest.oval(LEMON, (s*.261,1.09,.238), (.069,.334,.05), (0,.49*s,.08*s), .43)
        hands[s].parent.sweep(LEMON, [(s*.481,1.28,.389,.18), (s*.486,1.28,.458,.177)])
    chest.oval(COAL, (-.247,1.162,.332), (.126,.168,.081), power=.38)
    chest.oval(CYAN, (-.247,1.241,.411), (.077,.037,.018), power=.33, glow=True)
    for i in range(3):
        chest.oval(NAVY, (-.247,1.069+.039*i,.413), (.079,.012,.016))
    chest.sweep(COAL, [(-.322,1.261,.331,.026), (-.34,1.58,.338,.023)])
    # A flared cap with gold piping and a two-tone shield.
    cap = Part("PatrolCap", (0,2.34,0), head)
    cap.profile(NAVY, [(2.315,.481,.47,0,.7), (2.43,.501,.49,0,1),
                       (2.584,.599,.57,.023,1), (2.666,.567,.54,.021,.9),
                       (2.712,.467,.456,.016,1)], n=28)
    cap.oval(COAL, (0,2.332,.399), (.493,.046,.414), (.033,0,0), n=24)
    band(cap, AMBER, 2.361, .049, .512, .495)
    cap.profile(GOLD, [(2.394,.027,.039,.539,.7), (2.5,.161,.044,.578,1),
                       (2.671,.159,.044,.569,1)], power=.54)
    cap.oval(BLUE, (0,2.55,.612), (.089,.087,.026), (0,0,.785), .34)
    for s, _ in SIDES:
        head.sweep(COAL, [(0,1.834,.445,.035), (s*.122,1.811,.469,.076),
                          (s*.241,1.813,.411,.04), (s*.331,1.873,.369,.007)])


def shopaholic():
    chest, head, hands = uniform("65dabc", "258c79", ROSE, GOLD, "65dabc", PLUM)
    chest.profile(PINK, [(.526,.501,.385,0,.79), (.694,.469,.367,0,1),
                         (.879,.412,.342,0,.94)], pleats=.034, n=32)
    band(chest, GOLD, .849, .072, .439, .355)
    # High bun, swept bangs and a pair of heart-shaped frames above the eyes.
    head.oval(PLUM, (0,2.395,-.096), (.508,.337,.489), n=24)
    head.oval(PLUM, (-.285,2.717,-.216), (.32,.307,.345), n=20)
    head.oval(GOLD, (-.25,2.603,-.165), (.326,.079,.346), (0,0,.39))
    head.oval(PLUM, (.163,2.388,.273), (.35,.158,.172), (0,0,-.43))
    head.sweep(GOLD, [(-.231,2.451,.5,.034),(.231,2.451,.5,.034)])
    for s, suffix in SIDES:
        x = s*.244
        for sign in (-1,1):
            head.oval(PINK, (x+.061*sign,2.46,.481), (.114,.176,.048), (0,0,-.61*sign))
            head.oval(NAVY, (x+.049*sign,2.461,.514), (.081,.138,.03), (0,0,-.61*sign))
        head.oval(AMBER, (s*.436,1.708,.114), (.081,.133,.05), (0,0,.37*s))
        # Rigid paper bags swing freely from their rope handles.
        x = s*.527
        bag = Part("Bag"+suffix, (x,1.215,.779), hands[s])
        color, ink = (PINK,IVORY) if s < 0 else (CYAN,PLUM)
        for z in (.681,.887):
            bag.sweep(IVORY, [(x-.15,.884,z,.023), (x-.126,1.119,z,.024),
                              (x,1.241,.771,.023), (x+.126,1.119,z,.024), (x+.15,.884,z,.023)])
        bag.profile(color, [(.366,.302,.145,0,.76), (.415,.308,.151,0,1),
                            (.929,.326,.153,0,1)], (x,0,.784), power=.21)
        bag.oval(ink, (x,.646,.936), (.112,.112,.021), (0,0,.785), .31)
        bag.oval(color, (x,.646,.953), (.046,.046,.012), (0,0,.785), .37)
        for y in (.434,.866):
            bag.oval(ink, (x,y,.937), (.299,.02,.012), power=.3)


def mascot():
    chest, head, hands = uniform("95d758", "568733", ORANGE, ROSE, APRICOT, ORANGE)
    chest.oval(ORANGE, (0,1.002,-.071), (.552,.56,.47), n=22)
    chest.oval(IVORY, (0,.941,.274), (.398,.428,.186), n=20)
    chest.oval(IVORY, (0,.749,-.563), (.251,.251,.251))
    # Plush rabbit hood wraps the exposed undead eyes and jaw.
    head.oval(ORANGE, (0,2.112,-.212), (.716,.677,.574), n=26)
    head.oval(ORANGE, (0,2.435,.091), (.646,.376,.465), n=24)
    head.oval(ROSE, (0,1.916,.533), (.115,.082,.08))
    for s, suffix in SIDES:
        head.oval(APRICOT, (s*.467,2.027,.179), (.218,.333,.223))
        head.oval(IVORY, (s*.208,1.852,.415), (.221,.114,.117))
        head.oval(IVORY, (s*.045,1.766,.501), (.04,.083,.032), power=.4)
        head.oval(COAL, (s*.244,2.332,.512), (.18,.045,.04), (0,.25*s,.38*s))
        ear = Part("Ear"+suffix, (s*.314,2.542,0), head)
        turn = (.09,0,-.316*s)
        ear.oval(ORANGE, (s*.476,3.019,.008), (.232,.631,.195), turn, .82, 20)
        ear.oval(PINK, (s*.476,3.044,.149), (.136,.451,.08), turn, .83)
        # Big mitts with paw pads and a satin bow.
        hands[s].oval(APRICOT, (s*.54,1.271,.768), (.249,.244,.234))
        hands[s].oval(ROSE, (s*.54,1.225,.987), (.112,.089,.031))
        for x in (-.122,0,.122):
            hands[s].oval(PINK, (s*.54+x,1.335,.958-abs(x)*.28), (.05,.069,.034))
        chest.oval(ROSE, (s*.175,1.368,.418), (.18,.143,.092), (0,0,.31*s), .61)
    chest.oval(GOLD, (0,1.36,.498), (.105,.105,.072))


if __name__ == "__main__":
    if "--factory-startup" not in sys.argv or bpy.data.filepath or bpy.data.is_dirty:
        raise RuntimeError("Run in a separate, untouched factory-startup session")
    for character, light in [(security_guard, CYAN), (shopaholic, MINT), (mascot, PINK)]:
        export(character, light)
