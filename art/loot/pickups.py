"""Build the painted pickups and hinged supply crate using the street kit."""
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / "models/loot/pickups.glb"
kit = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material = (
    kit[k] for k in ("box", "spindle", "wheel", "mesh", "material")
)
cream, gold, ink = "fff4cd", "ffbc2d", "382541"


def cash():
    for i in range(3):
        y = -.115 + i*.115
        box(0,y,0,.94,.12,.52,"148553",.035)
        box(0,y+.014,0,.935,.068,.51,"8fe974",.012)
        box(0,y+.055,0,.956,.025,.536,"34df78",.011)
    box(0,.188,0,.864,.014,.446,"136645",.006)
    box(0,.198,0,.8,.013,.38,"52e873",.005)
    for x in (-.34,.34):
        wheel(x,.209,0,.062,.015,"197849","y")
    box(0,.006,0,.22,.414,.552,"d36a0f",.026)
    box(0,.007,0,.173,.43,.568,gold,.024)
    wheel(0,.232,0,.184,.064,"ff941c","y")
    wheel(0,.27,0,.152,.025,"ffe453","y")
    box(0,.29,0,.04,.018,.246,"995513")
    for s in (-1,1):
        box(.064*s,.29,-.046*s,.03,.018,.102,"995513")
    for z in (-.08,0,.08):
        box(0,.29,z,.148,.018,.033,"995513")
    mesh("Cash", True)


def medkit():
    box(0,-.045,0,.87,.61,.41,"be183d",.096)
    box(0,-.044,0,.89,.62,.135,"821339",.045)
    for s in (-1,1):
        box(0,-.044,.15*s,.854,.584,.182,"ff3946",.077)
        box(0,-.04,.245*s,.377,.13,.034,cream,.014)
        box(0,-.04,.247*s,.13,.377,.035,cream,.014)
        box(.275*s,.236,0,.105,.087,.276,gold,.022)
        box(.14*s,.31,0,.066,.175,.094,ink,.024)
    box(0,.391,0,.342,.074,.105,ink,.026)
    box(0,.399,0,.22,.066,.111,"ffe8b7",.019)
    mesh("Medkit", True)


def jam():
    spindle(0,0,0,[(-.405,.245),(-.37,.309),(-.28,.323),(.15,.323),
                   (.233,.269),(.305,.264)],["9132ba","c660ff","7628ae","c435d7","ff79ee","8726ac"],24)
    spindle(0,0,0,[(-.245,.332),(.103,.331)],cream,24)
    wheel(0,-.066,.328,.157,.034,"7c268e")
    # Gold lightning bolt on the label.
    for s in (-1,1):
        box(.015*s,-.067+.054*s,.354,.068,.128,.018,gold,.006,-.54)
    box(0,-.07,.354,.13,.036,.023,gold)
    wheel(0,.26,0,.303,.064,"862645","y")
    wheel(0,.337,0,.341,.13,gold,"y")
    for i in range(16):
        a = i*tau/16
        spindle(.328*cos(a),.34,.328*sin(a),[(-.036,.017),(.036,.017)],"fff086",6)
    wheel(0,.41,0,.235,.022,"ff7a19","y")
    wheel(0,.424,0,.166,.019,"ffcd3c","y")
    mesh("Jam", True)


def ammo():
    # A bright power pack with three glowing charge bars on either face.
    box(0,0,0,.87,.53,.49,"16386a",.08)
    box(0,.01,0,.72,.56,.51,"128ac3",.062)
    for s in (-1,1):
        box(s*.381,0,0,.117,.57,.53,"164475",.04)
        box(s*.381,.14,0,.128,.09,.54,gold,.016)
        box(0,0,s*.258,.53,.31,.05,ink,.03)
        for i in (-1,0,1):
            box(i*.152,0,s*.29,.11,.21,.036,"66faff",.014,-.22)
        box(s*.206,.309,0,.144,.075,.22,"92faff",.026)
    mesh("Ammo", True)


def supply_crate():
    iron, rim, wood = "273051", "55617c", "a24f21"
    box(0,.1,0,1.64,.18,1.04,iron,.06)
    box(0,.18,0,1.45,.12,.89,"472439",.03)
    for s in (-1,1):
        for i, color in enumerate([wood,"ce6c29","eb9037"]):
            box(0,.24+i*.174,s*.46,1.59,.17,.104,color,.019)
            box(s*.748,.24+i*.174,0,.112,.17,.85,color,.02)
        box(s*.54,.42,0,.158,.68,1.081,iron,.022)
        box(s*.54,.42,.543,.092,.68,.028,rim,.008)
        for y in (.16,.61):
            wheel(s*.54,y,.572,.043,.045,gold)
            wheel(s*.54,y,-.566,.043,.035,gold)
        box(s*.797,.426,0,.08,.113,.52,iron,.02)
    box(0,.695,0,1.67,.106,1.085,iron,.03)
    box(0,.746,0,1.55,.016,.977,"6c3629")
    mesh("SupplyBox", True)

    # Local origin on the rear hinge. The latch lifts with the lid.
    box(0,.102,.52,1.63,.196,1.044,wood,.035)
    for i in range(4):
        box(0,.2,.13+i*.26,1.61,.073,.25,"df8033" if i%2 else "f1973b",.018)
    for s in (-1,1):
        box(s*.54,.12,.52,.163,.279,1.09,iron,.028)
        box(s*.54,.257,.52,.098,.019,1.04,rim,.008)
        for z in (.105,.932):
            wheel(s*.54,.275,z,.046,.026,gold,"y")
    box(0,.245,.52,.52,.033,.52,"c52c3b",.045)
    for w,d in ((.124,.397),(.397,.124)):
        box(0,.268,.52,w,.017,d,cream,.008)
    box(0,-.013,1.073,.39,.42,.088,iron,.041)
    box(0,-.06,1.13,.276,.275,.066,gold,.04)
    wheel(0,-.033,1.172,.057,.024,ink)
    box(0,-.092,1.17,.063,.1,.029,ink,.01)
    mesh("SupplyLid", True)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Enamel")
    cash()
    medkit()
    jam()
    ammo()
    supply_crate()
    DEST.parent.mkdir(parents=True,exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(DEST),export_format="GLB",
                              export_texcoords=False,export_animations=False)
