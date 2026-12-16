"""Export the Survival patient: blender -b --factory-startup -P art/cast/blind_zombie.py"""
import sys
from math import cos, sin, tau
from pathlib import Path

import bpy

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from build import Part, curve
from night_shift import SIDES, export, uniform

SKIN, SHADOW, HAIR = "b9de75", "608546", "203143"
SCRUBS, PIPING, PETROL = "199da2", "7ee9cc", "125268"
LINEN, FOLD, RUST = "fff4d6", "c6a585", "a33136"


def winding(cloth, y, tilt, width, outset, color):
    # Follow the cheekbones at the sides but leave room over both eye sockets.
    rings = []
    for level, bulge, shade in [(-1, 0, .51), (-.87, .012, .94), (.76, .009, 1), (1, 0, .79)]:
        ring = []
        for i in range(32):
            angle = tau*i/32
            x = curve(sin(angle), .74)
            z = curve(cos(angle), .74)
            height = y + x*tilt + level*width + .012*sin(3*angle + y*12)
            ring.append((((.463+outset+bulge)*x, height, .062+(.505+outset+bulge)*z), shade))
        rings.append(ring)
    cloth.loft(rings, color, caps=False)


def ribbon(cloth, path):
    # Thin, folded cloth with a darker underside, not a cylindrical rope.
    rings = []
    for x, y, z, width, slant in path:
        rings.append([((x+side*width, y+side*slant+dy, z), value)
                      for side, dy, value in [(-1, -.014, .55), (1, -.014, .66),
                                              (1, .014, .86), (0, .032, 1), (-1, .014, .91)]])
    cloth.loft(rings, LINEN)


def blindfold(head):
    cloth = Part("Blindfold", (0, 2.09, .03), head)
    cloth.profile(FOLD, [(1.883,.38,.38,.055,.72), (1.935,.464,.504,.062,.85),
                         (2.275,.464,.504,.062,.96), (2.335,.397,.394,.012,.82)],
                  power=.74, n=32)
    winding(cloth, 2.109, 0, .198, .003, LINEN)
    winding(cloth, 2.189, -.089, .093, .015, "ead6b2")
    winding(cloth, 2.073, .082, .099, .026, LINEN)
    # Rust-coloured stain and flecks leave the broad ivory band unmistakable at distance.
    for x, y, size in [(-.175,2.073,.055), (-.14,2.047,.041), (-.203,2.04,.024),
                       (-.088,2.094,.012), (-.227,2.1,.015)]:
        cloth.oval(RUST, (x,y,.602-.46*x*x), (size,.72*size,.012), (0,x*.98,0), n=10)
    cloth.oval(FOLD, (-.26,2.11,-.434), (.151,.145,.12), power=.65)
    cloth.oval(LINEN, (-.264,2.128,-.461), (.099,.149,.118), (0,0,.4), .66)
    ribbon(cloth, [(-.26,2.12,-.49,.065,0), (-.41,2.195,-.628,.112,.04),
                   (-.57,2.13,-.822,.095,.044), (-.75,2.07,-.997,.078,-.01),
                   (-.86,2.113,-1.082,.008,.003)])
    ribbon(cloth, [(-.26,2.1,-.49,.072,.036), (-.18,2.02,-.64,.109,.04),
                   (-.18,1.81,-.77,.093,-.035), (-.06,1.71,-.92,.1,-.064),
                   (.04,1.654,-.974,.01,-.01)])


def blind_zombie():
    chest, head, hands = uniform(SKIN, SHADOW, SCRUBS, PETROL, SKIN, "274061")
    blindfold(head)
    for s, _ in SIDES:
        # Flared ears sit clear of the ties on both sides.
        head.oval(SKIN, (s*.484,1.892,-.014), (.168,.236,.087), (.08,0,-s*.44))
        head.oval(SHADOW, (s*.526,1.921,.049), (.103,.151,.049), (.08,0,-s*.44))
        head.oval(SKIN, (s*.493,1.886,.086), (.048,.094,.027), (0,0,-s*.56))
        chest.sweep(PIPING, [(s*.207,1.5,.143,.029), (s*.137,1.417,.28,.036),
                             (0,1.235,.336,.032)])
        sleeve = hands[s].parent
        sleeve.sweep(PIPING, [(s*.484,1.28,.435,.169), (s*.486,1.28,.475,.175)], 14)
        for i in range(3):
            x = s*(.403+.063*i)
            sleeve.sweep(PETROL, [(x,1.453,.543,.031), (x+.013,1.435,.63+.037*i,.003)], 6)
            chest.sweep(SCRUBS, [(s*(.057+i*.084),.694,.299-i*.022,.064),
                                 (s*(.097+i*.07),.521+.045*i,.28-i*.018,.006)], 6)
    chest.oval(PETROL, (0,1.401,.292), (.135,.123,.032), power=.74)
    # Stitched pocket and clipped patient card.
    chest.oval(PETROL, (.2,1.077,.292), (.134,.122,.037), (0,.39,0), .32)
    chest.oval(LINEN, (.202,1.122,.326), (.113,.071,.016), (0,.39,-.08), .26)
    chest.oval(RUST, (.204,1.196,.332), (.035,.034,.017), (0,.39,0), .38)
    for i in range(2):
        chest.oval(PETROL, (.206,1.101+.034*i,.344), (.07,.007,.006), (0,.39,-.08), n=8)
    hands[-1].sweep(LINEN, [(-.49,1.278,.6,.158), (-.49,1.278,.672,.158)], 14)
    hands[-1].oval(RUST, (-.49,1.435,.636), (.05,.009,.031), power=.4)
    # Crooked tufts break the silhouette above the bandage in the overhead view.
    for x, z, length in [(-.19,-.09,.135), (-.055,.052,.225), (.093,.015,.19), (.18,-.087,.125)]:
        head.sweep(HAIR, [(x,2.475,z,.083), (x+.009,2.547+length*.4,z-.04,.062),
                          (x+.098,2.553+length,z-.112,.004)])
    for x,y,z,r in [(.227,2.474,.177,.045), (.296,2.447,.127,.022), (-.211,2.433,.244,.034)]:
        head.oval(SHADOW, (x,y,z), (r,r,r), n=9)


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    export(blind_zombie, "ffda36")
