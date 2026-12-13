"""Rebuild the three beach actors in an isolated Blender MCP execute_code session."""
import sys
from math import cos, sin, tau
from pathlib import Path

import bpy

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from night_shift import AMBER, COAL, IVORY, RED, SIDES, band, export, uniform
from build import GOLD, Part

BLUE, AQUA, PINK = "1969c3", "24ecdf", "ff4785"
CORAL, SUN, SAND = "ff5a37", "ffbd29", "ffed96"
NAVY, SEA, FOAM = "152646", "1a5561", "abebd9"


def star(part, at, radius):
    x, y, z = at
    part.oval(CORAL, at, (radius*.5, radius*.5, radius*.23))
    for i in range(5):
        a = i*tau/5
        part.sweep(CORAL, [(x+sin(a)*r*radius, y+cos(a)*r*radius, z, width*radius)
                           for r, width in ((.22,.3), (.72,.19), (1.1,.035))])
        part.oval(SAND, (x+sin(a)*.58*radius,y+cos(a)*.58*radius,z+.22*radius),
                  (.07*radius,)*3, n=7)


def surfer():
    chest, head, hands = uniform("a8dc60", "719336", "10bebe", BLUE, "a8dc60", PINK)
    band(chest, PINK, .624, .173, .434, .343)
    band(chest, IVORY, .776, .046, .439, .347)
    # Setting sun above a broken line of surf on the rash vest.
    chest.oval(SUN, (0,1.203,.319), (.19,.191,.035), n=22)
    for i in range(3):
        chest.oval(IVORY, ((i-1)*.025,1.144-i*.074,.342), (.218-i*.025,.025,.02))
    # Windblown, salt-bleached locks with golden roots and bright tips.
    head.oval(SUN, (0,2.38,-.09), (.496,.372,.485), n=22)
    for i in range(15):
        a = i*tau/15
        x, z = sin(a), cos(a)
        y = 2.26+.2*z+.055*sin(4*a)
        head.sweep(SAND if i%3 else SUN, [
            (.24*x,2.57,.24*z,.115), (.415*x,2.49,.4*z,.158),
            (.48*x,y-.057,.47*z,.128), (.6*x-.1,y-.2,.49*z,.01)], 12)
    for i in range(3):
        head.sweep(SAND, [(.17,2.53,i*.119,.1), (.05,2.686,i*.118,.143),
                          (-.137,2.737,i*.109,.108), (-.367,2.8,i*.125,.009)])
    # The independent deck pivots from under the arm to under both feet.
    deck = Part("Surfboard", (0,0,0))
    deck.profile(PINK, [(-1.16,.22,.043,0,.7), (-1,.313,.068,0,.86),
                        (-.65,.418,.078,0,1), (0,.452,.087,0,1),
                        (.53,.415,.081,0,1), (.94,.312,.06,0,1),
                        (1.2,.162,.042,-.031,1), (1.33,.012,.014,-.058,1)],
                 power=.66, n=24)
    for s, _ in SIDES:
        deck.oval(IVORY, (0,-.074,s*.059), (.353,1.078,.038), power=.83, n=20)
        deck.oval(AQUA, (0,-.065,s*.093), (.097,1.027,.023), power=.62)
        deck.oval(BLUE, (0,.68,s*.11), (.224,.218,.019))
        deck.oval(SUN, (0,.68,s*.122), (.171,.166,.019))
        for y in (-.77, -.59):
            deck.oval(BLUE, (0,y,s*.106), (.35,.045,.02), rot=(0,0,-.28))


def lifeguard():
    chest, head, hands = uniform("64d3a0", "227266", SUN, RED, "64d3a0", RED)
    band(chest, RED, .628, .227, .43, .347)
    band(chest, IVORY, .833, .062, .437, .351)
    # Tied-back hair and the long sunshade of the patrol visor.
    head.oval(COAL, (0,2.37,-.116), (.456,.323,.424))
    head.oval(COAL, (0,2.624,-.397), (.256,.244,.25))
    band(head, RED, 2.296, .165, .491, .473)
    head.oval(RED, (0,2.343,.388), (.531,.057,.408), rot=(.07,0,0), n=28)
    head.oval(IVORY, (0,2.439,.47), (.13,.103,.024))
    head.oval(RED, (0,2.439,.492), (.075,.06,.02))
    for s, _ in SIDES:
        chest.sweep(NAVY, [(s*.21,1.48,.154,.02), (s*.142,1.36,.312,.021),
                           (0,1.121,.35,.017)])
    chest.oval(IVORY, (0,1.095,.359), (.068,.083,.05))
    chest.oval(NAVY, (0,1.095,.405), (.03,.038,.019))
    # Rescue can, with two recessed handles and reflective bands.
    can = Part("RescueFloat", (0,0,0), chest)
    can.profile(RED, [(-.814,.094,.084,0,.65), (-.748,.174,.149,0,.8),
                      (-.57,.187,.178,0,1), (.531,.187,.173,0,1),
                      (.71,.136,.112,0,1), (.829,.036,.034,0,1)], power=.71)
    can.oval(SUN, (0,.809,0), (.064,.066,.059))
    for s, _ in SIDES:
        can.sweep(RED, [(s*.125,-.419,0,.048), (s*.26,-.32,0,.05),
                        (s*.263,.29,0,.05), (s*.128,.396,0,.048)])
        band(can, IVORY, s*.496-.061, .115, .209, .195)
    can.oval(SUN, (0,0,.182), (.054,.226,.02), power=.35)
    can.oval(SUN, (0,0,.182), (.145,.054,.024), power=.35)


def captain():
    chest, head, hands = uniform("5ab4af", "316674", NAVY, GOLD, "5ab4af", NAVY)
    band(chest, SEA, .647, .094, .439, .35)
    for s, _ in SIDES:
        chest.oval(IVORY, (s*.133,1.327,.304), (.08,.27,.039), rot=(0,0,-s*.44), power=.43)
        chest.oval(GOLD, (s*.416,1.461,.064), (.215,.075,.233), power=.51)
        for i in range(4):
            chest.oval(GOLD, (s*.156,.809+i*.115,.318), (.042,.046,.04), n=9)
            chest.oval(AMBER, (s*(.314+.064*i),1.378,.251), (.026,.097,.022), n=7)
        hands[s].parent.sweep(IVORY, [(s*.48,1.28,.372,.177), (s*.486,1.28,.423,.177)])
    # Barnacle beard, curled whiskers and salt-white eyebrows.
    for i in range(-4,5):
        x = i*.076
        end = 1.155+.044*abs(i)
        head.sweep(FOAM if i%2 else IVORY, [
            (x,1.62,.29,.097), (x,1.474,.428,.096), (x*.92,end+.097,.53,.083),
            (x*.93-.06,end,.543,.012)], 11)
    for s, _ in SIDES:
        head.sweep(FOAM, [(s*.316,1.514,.31,.095), (s*.373,1.743,.199,.085),
                          (s*.391,1.939,.091,.088)])
        head.sweep(IVORY, [(s*.03,1.815,.426,.062), (s*.146,1.761,.476,.089),
                           (s*.341,1.715,.437,.066), (s*.458,1.81,.367,.008)])
        head.sweep(IVORY, [(s*.038,2.171,.461,.045), (s*.153,2.218,.42,.074),
                           (s*.366,2.284,.282,.05), (s*.457,2.308,.179,.01)])
    star(head, (-.212,1.445,.548), .14)
    cap = Part("SkipperCap", (0,2.36,0), head)
    cap.profile(IVORY, [(2.324,.494,.49,0,.65), (2.461,.508,.492,0,.82),
                        (2.637,.635,.606,.034,1), (2.742,.607,.582,.042,1),
                        (2.795,.49,.445,.024,1)], n=32)
    band(cap, NAVY, 2.312, .161, .524, .512)
    band(cap, GOLD, 2.361, .044, .538, .519)
    cap.oval(COAL, (0,2.323,.343), (.518,.046,.424), rot=(.08,0,0), n=24)
    cap.oval(NAVY, (0,2.581,.609), (.209,.214,.06))
    cap.oval(GOLD, (0,2.687,.673), (.047,.047,.021))
    cap.oval(GOLD, (0,2.576,.676), (.021,.113,.016))
    cap.sweep(GOLD, [(-.129,2.562,.665,.024), (-.083,2.504,.678,.025),
                     (0,2.47,.678,.026), (.083,2.504,.678,.025), (.129,2.562,.665,.024)])


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    for character, light in [(surfer, PINK), (lifeguard, AMBER), (captain, AQUA)]:
        export(character, light)
