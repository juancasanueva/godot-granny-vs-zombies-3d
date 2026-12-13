"""Generate The Conductor and two Walker accessories with local Blender MCP.

blender --background --factory-startup --offline-mode --python-exit-code 1 \
    --python art/cast/conductor.py -- /path/to/blender_mcp.py
"""
import sys
from math import cos, sin, tau
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).parent))
import build
from build import Part, CREAM, GOLD, INK

NAVY, BLUE, TEAL = "182247", "345189", "1f8494"
RED, BRASS, MINT = "ed344f", "b36328", "51fff0"
SKIN, SHADOW = "80e7c1", "328886"


def cap(head):
    hat = Part("PeakedCap", (0, 2.37, 0), head)
    # Flared crown with a forward rake and a patent leather peak.
    hat.profile(NAVY, [
        (2.31,.445,.425,0,.7), (2.48,.46,.445,0,.87),
        (2.62,.57,.53,.024,1), (2.7,.578,.544,.041,1),
        (2.75,.544,.506,.031,.93), (2.785,.369,.322,0,.9),
        (2.802,.126,.118,0,1)], n=32)
    hat.oval(GOLD, (0,2.323,.357), (.46,.033,.357), (-.087,0,0), .78, 28)
    hat.oval("121731", (0,2.345,.356), (.463,.035,.373), (-.087,0,0), .78, 28)
    for y,r,z,h,color in [(2.343,.466,0,.144,RED), (2.462,.475,0,.035,GOLD),
                          (2.677,.586,.04,.031,GOLD)]:
        hat.profile(color, [(y,r,r-.02,z,.8), (y+h,r,r-.02,z,1)], n=32)
    # Winged wheel insignia between the brass strap buttons.
    for s in (-1,1):
        hat.oval(GOLD,(s*.451,2.401,.136),(.058,.058,.06))
        hat.sweep(GOLD,[(s*.453,2.41,.138,.024),(s*.325,2.408,.342,.022),
                        (s*.19,2.411,.436,.022),(0,2.409,.47,.022)])
        for i in range(3):
            hat.sweep(GOLD,[(s*.075,2.501+i*.051,.547,.03),
                            (s*(.225+i*.059),2.529+i*.076,.493,.019)])
    for radius,z,color in [(.15,.563,GOLD),(.116,.59,NAVY),(.05,.607,MINT)]:
        hat.oval(color,(0,2.568,z),(radius,radius,.025),n=20,glow=color == MINT)
    for i in range(6):
        a = i*tau/6
        hat.sweep(GOLD,[(0,2.568,.615,.012),(.119*sin(a),2.568+.119*cos(a),.615,.011)])


def uniform(chest):
    chest.profile(NAVY, [
        (.575,.447,.344,-.025,.53),(.604,.465,.355,-.024,.94),
        (.75,.412,.325,0,.95),(1.01,.402,.311,0,1),
        (1.322,.463,.298,0,1),(1.431,.434,.279,0,.85),
        (1.538,.173,.162,0,.56)], n=24)
    chest.oval(CREAM,(0,1.333,.24),(.183,.22,.063))
    chest.oval(RED,(0,1.236,.31),(.079,.185,.033),power=.52)
    chest.oval(RED,(0,1.398,.338),(.09,.08,.04),(0,0,.785),.48)
    chest.profile(INK,[(.714,.441,.349,0,.8),(.841,.423,.334,0,1)])
    chest.oval(GOLD,(0,.777,.35),(.119,.078,.036),power=.39)
    chest.oval(INK,(0,.777,.38),(.073,.043,.018),power=.39)
    for s in (-1,1):
        chest.oval(BLUE,(s*.16,1.27,.271),(.092,.239,.05),(0,s*.419,-s*.51),.45)
        chest.sweep(GOLD,[(s*.303,1.412,.227,.017),(s*.177,1.205,.327,.019),
                          (s*.064,1.058,.329,.017)])
        for i in range(2):
            chest.oval(GOLD,(s*.168,.904+i*.106,.298),(.037,.037,.033),n=10)
        # Shoulder boards and piping continue all the way around the back.
        chest.oval(GOLD,(s*.418,1.438,0),(.205,.063,.223),power=.52)
        chest.oval(TEAL,(s*.418,1.482,0),(.177,.037,.193),power=.52)
        chest.sweep(GOLD,[(s*.442,1.411,-.135,.018),(s*.292,1.333,-.244,.02),
                          (0,1.246,-.316,.02)])
    # Oversized brass pocket watch on a short loop of chain.
    chest.sweep(GOLD,[(-.177,.912,.327,.019),(-.024,.865,.373,.017),
                      (.135,.879,.367,.017),(.265,.933,.324,.021)])
    for r,z,color in [(.15,.272,BRASS),(.143,.311,GOLD),(.116,.347,CREAM)]:
        chest.oval(color,(.288,.811,z),(r,r,.046),n=20)
    chest.sweep(INK,[(.224,.85,.39,.015),(.288,.811,.402,.016),(.288,.913,.39,.012)])


def signal_lantern(hand):
    lamp = Part("Lantern",(-.5,1.242,.795),hand)
    lamp.profile(BRASS,[
        (.523,.15,.15,0,.7),(.56,.192,.192,0,.86),(.619,.191,.191,0,1),
        (.645,.122,.122,0,.85),(.91,.132,.132,0,.8),(.931,.203,.203,0,.91),
        (.965,.186,.186,0,1),(1.026,.117,.117,0,1),(1.067,.06,.06,0,.92)],
        at=(-.5,0,.795))
    lamp.oval(MINT,(-.5,.776,.795),(.167,.173,.167),power=.69,glow=True)
    for y in (.607,.925):
        lamp.profile(GOLD,[(y,.198,.198,0,.88),(y+.029,.198,.198,0,1)],at=(-.5,0,.795))
    for s in (-1,1):
        lamp.sweep(NAVY,[(-.5+s*.169,y,.795,.028) for y in (.58,.96)])
        lamp.sweep(GOLD,[(-.5+s*.135,1,.795,.026),(-.5+s*.194,1.148,.795,.027),
                         (-.5+s*.167,1.235,.795,.027),(-.5,1.259,.795,.029)])


def conductor():
    build.legs(False,NAVY)
    chest = Part("Chest",(0,.69,0))
    uniform(chest)
    build.ghoul_head(chest,3,SKIN,SHADOW)
    head = next(part for part in build.parts if part.name == "Head")
    cap(head)
    for s,suffix in [(-1,"L"),(1,"R")]:
        # A silver handlebar moustache and thunderous brows frame the eyes.
        head.sweep(CREAM,[(s*.027,1.838,.468,.044),(s*.132,1.807,.461,.075),
                          (s*.268,1.781,.396,.061),(s*.388,1.819,.33,.041),
                          (s*.433,1.905,.309,.008)],12)
        head.sweep(NAVY,[(s*.026,2.158,.489,.029),(s*.172,2.226,.466,.054),
                         (s*.314,2.274,.351,.041),(s*.378,2.28,.222,.012)])
        sleeve = Part("Sleeve"+suffix,(s*.367,1.313,.018),chest)
        sleeve.sweep(BLUE,[(s*.331,1.318,-.098,.124),(s*.444,1.304,.023,.191),
                           (s*.47,1.274,.251,.162),(s*.494,1.291,.58,.161)],14)
        for z,r,h,color in [(.39,.17,.036,GOLD),(.452,.18,.036,GOLD),(.512,.186,.079,RED)]:
            sleeve.sweep(color,[(s*.488,1.291,z,r),(s*.49,1.291,z+h,r)],14)
        hand = Part("Hand"+suffix,(s*.494,1.291,.58),sleeve)
        hand.oval(CREAM,(s*.5,1.277,.717),(.197,.166,.178),power=.72)
        for i in range(4):
            hand.oval("fff6df",(s*(.35+.098*i),1.25,.847),(.056,.136,.083),power=.57,n=10)
        hand.oval(CREAM,(s*.332,1.231,.773),(.088,.098,.132),(.41,0,0),.67)
        if s == -1:
            signal_lantern(hand)


def passenger():
    # Coordinates are relative to the Walker's Head and HandR pivots.
    hat = Part("PassengerHat",(0,0,0))
    hat.profile("cf7746",[
        (.663,.47,.457,0,.71),(.694,.57,.539,0,.94),(.726,.571,.543,0,1),
        (.746,.434,.422,0,.89),(.906,.406,.39,0,.99),
        (1.015,.31,.32,0,1),(1.062,.121,.125,0,1)],at=(0,0,-.092),n=24)
    hat.profile(TEAL,[(.745,.456,.443,0,.87),(.864,.439,.427,0,1)],at=(0,0,-.092),n=24)
    hat.oval(GOLD,(-.291,.81,.252),(.092,.077,.034),(0,-.659,0),.42)
    case = Part("Suitcase",(0,0,0))
    case.oval("8f3727",(.046,-.563,.215),(.325,.237,.117),power=.28)
    for s in (-1,1):
        case.oval(GOLD,(.046+s*.199,-.566,.219),(.029,.24,.124),power=.25)
        case.sweep(INK,[(.046+s*.155,-.361,.215,.031),(.046+s*.132,-.203,.215,.03),
                        (.046,-.198,.215,.03)])
    case.oval(CREAM,(.065,-.555,.336),(.108,.076,.01),(0,0,-.32),.28)
    case.oval(RED,(.065,-.555,.351),(.048,.048,.01))


def export():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    build.parts = []
    build.paint = build.dye("Porcelain")
    build.light = build.dye("Signal",MINT)
    conductor()
    passenger()
    for part in build.parts:
        part.bake()
    bpy.ops.export_scene.gltf(filepath=str(build.OUTPUT / "conductor.glb"), export_format="GLB",
                              export_vertex_color="ACTIVE", export_animations=False)
    print("Conductor:", len(build.parts), "parts,", sum(len(p.verts) for p in build.parts), "vertices")


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    addon = Path(sys.argv[sys.argv.index("--")+1])
    sys.path.insert(0, str(addon.parent))
    from blender_mcp import BlenderMCPServer
    # Initialize the offline scene flags without registering the socket startup timer.
    for service in ("polyhaven", "hyper3d", "sketchfab", "polypizza", "hunyuan3d"):
        setattr(bpy.types.Scene, "blendermcp_use_" + service, bpy.props.BoolProperty(default=False))
    response = BlenderMCPServer().execute_command({
        "type": "execute_code",
        "params": {"code": "import conductor; conductor.export()"},
    })
    if response["status"] != "success":
        raise RuntimeError(response)
    print("Blender MCP:", response["result"])
