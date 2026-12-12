"""Rebuild Downtown wrecks: blender -b --factory-startup -P art/block/wreck.py."""
from math import cos, sin, tau
from pathlib import Path
from random import Random
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
fleet = run_path(str(ROOT / "art/block/responders.py"))
kit = fleet["KIT"]
box, wheel, mesh, material, rounded, loft = (
    kit[k] for k in ("box", "wheel", "mesh", "material", "rounded", "loft")
)
char, soot, ash, steel, rust, ochre = "171521", "302932", "706263", "a79685", "8e4529", "e59526"
rng = Random(31)


def wheel_rim(x, side, bare):
    y = .295 if bare else .37
    if not bare:
        wheel(x, y, side*.91, .37, .255, char)
    wheel(x, y, side*.955, .294, .21, ash)
    wheel(x, y, side*1.065, .232, .025, soot)
    wheel(x, y, side*1.087, .154, .032, rust if bare else steel)
    wheel(x, y, side*1.109, .075, .05, char)
    for i in range(6):
        a = i*tau/6
        wheel(x+.123*cos(a), y+.123*sin(a), side*1.109, .022, .021, char)


def taxi():
    # The twisted frame sits low on the two bare front rims.
    box(0,.35,0,4.14,.28,1.71,char,.08,-.035)
    loft([rounded(0,h,0,w,d,.19) for h,w,d in [
        (.28,3.98,1.73),(.41,4.26,1.94),(.65,4.23,1.94),(.82,4.13,1.83)]],
        [char,ash,"554245",char],roll=-.035)
    box(-1.85,.85,0,.62,.18,1.76,ash,.06,-.07)
    box(-2.128,.48,0,.17,.17,1.88,steel,.045)
    # Burned seats visible through the missing windshield and side glass.
    for s in (-1,1):
        for x in (-1.36,1.33):
            wheel_rim(x,s,x>0)
        box(-.12,1.016,s*.405,.23,.49,.59,soot,.06,.22)
        box(-.18,1.3,s*.405,.17,.18,.32,ash,.04,.22)
        box(-.27,.766,s*.942,2.4,.375,.104,soot,.025,-.03)
        box(-.27,.973,s*.947,2.47,.051,.081,ash,.015,-.03)
        # Remnants of yellow paint and the cab's checker stripe.
        box(-.47,.665,s*.997,1.36,.41,.026,ochre,.01,-.03)
        for i in range(11):
            box(-1.05+i*.117,.696+(i%2)*.108-i*.003,s*1.015,.113,.108,.014,char)
        for i in range(12):
            box(rng.uniform(-.31,.18),rng.uniform(.52,.81),s*(1.025+i*.001),
                rng.uniform(.12,.38),rng.uniform(.05,.18),.018,rng.choice([soot,rust,char]),.008,rng.uniform(-.45,.45))
        box(-.55,.713,s*1.026,.028,.48,.015,ash)
        box(-.76,.905,s*.999,.175,.038,.045,steel,.012)
        for x,dx in [(-1.57,.4),(-.43,.04),(.89,-.39)]:
            loft([rounded(x,.925,s*.888,.129,.11,.015),
                  rounded(x+dx,1.605,s*.716,.108,.1,.015)],[soot,ash])
        box(-2.085,.784,s*.65,.105,.15,.36,"6f342b",.025)
        box(1.46,.762,s*.837,1.23,.244,.234,soot,.065,-.076)
        wheel(2.057,.645,s*.688,.165,.099,ash,"x")
        wheel(2.112,.645,s*.688,.127,.03,char,"x")
    # Buckled roof, holes in the soot, and a surviving taxi sign.
    box(-.329,1.59,0,1.9,.129,1.57,ash,.061,-.026)
    box(-.354,1.65,0,1.69,.035,1.39,soot,.015,-.026)
    for i in range(16):
        x, z = rng.uniform(-1.04,.26), rng.uniform(-.53,.53)
        r = rng.uniform(.07,.18)
        crown = 1.67-.026*(x+.35)+i*.001
        loft([rounded(x,crown+h,z,r*1.7,r*1.2,r*.58) for h in (-.02,.005)],
             rng.choice([char,ash,"563b32"]))
    box(-.27,1.78,0,.83,.265,.334,ochre,.06)
    fleet["lettering"]("TAXI",-.27,1.78,.169,.63,.171,char)
    # Folded hood exposes the charred engine bay; only a few coals glow.
    box(1.29,1.21,0,1.14,.087,1.48,soot,.04,.76)
    for z in (-.59,.59):
        box(1.3,1.23,z,1.14,.061,.084,ash,.015,.76)
    box(1.609,.782,0,.69,.19,1.31,char,.03)
    for i in range(5):
        box(1.66,.899,i*.188-.376,.41,.089,.092,ash,.018,-.22)
        box(1.865,.913,i*.188-.37,.085,.064,.108,"Coal",.014)
        if i < 4:
            box(1.658,.892,i*.188-.28,.286,.034,.052,"Coal",.01)
    box(2.075,.565,0,.137,.31,1.03,char,.031)
    for i in range(7):
        box(2.153,.564,(i-3)*.131,.036,.235,.047,ash,0,.1)
    box(2.123,.293,0,.186,.155,1.87,ash,.04)
    box(2.23,.252,.24,.046,.169,.466,ochre,.01)
    mesh("BurntCar")


def frame():
    box(0,.35,0,4.2,.32,1.77,char,.075)
    box(0,.57,0,4.29,.29,1.94,soot,.09)
    for s in (-1,1):
        wheel_rim(-1.42,s,True)
        wheel_rim(1.38,s,s<0)
        box(2.115,.675,s*.673,.12,.199,.379,char,.05)
        box(-2.141,.665,s*.799,.065,.24,.174,"74352e",.02)
        box(s*2.15,.42,0,.117,.125,1.83,ash,.026)
    for i in range(-2,3):
        box(2.145,.693+.066*i,0,.095,.03,.81,ash,0,i*.015)


def van():
    frame()
    teal = "44817b"
    # An empty sliding door and a burned-away roof reveal the cargo floor.
    box(-.73,.741,0,2.52,.083,1.85,char)
    for i in range(-4,5):
        box(-.78,.804,i*.19,2.31,.048,.045,ash)
    box(-2.034,1.424,0,.126,1.5,1.82,soot,.035)
    box(-1.013,1.12,-.926,2.025,.82,.078,soot,.02)
    for s in (-1,1):
        box(-1.705,1.41,s*.951,.781,1.58,.086,teal,.03)
        box(-1.706,1.24,s*1.001,.766,.116,.031,"d3b996")
        for x in (-2.044,-1.333,.27):
            box(x,1.45,s*.92,.096,1.563,.126,ash,.02)
        box(-.84,2.168,s*.931,2.54,.122,.136,soot,.025,.023)
        box(.999,1.025,s*.921,1.44,.55,.124,teal,.03)
        box(.587,1.204,s*.989,.29,.047,.034,steel)
        for i in range(9):
            box(.418+i*.144,1.04+sin(i)*.08,s*(.991+i*.001),.183,.219,.018,
                char if i%3 else rust,.008,.38)
        loft([rounded(1.873,1.08,s*.843,.147,.14,.026),
              rounded(1.386,2.09,s*.801,.112,.12,.02)],ash)
        box(1.114,1.337,s*1.031,.176,.178,.225,soot,.025)
        box(.707,1.34,s*.46,.208,.666,.573,char,.08,.19)
    box(1.641,.911,0,.877,.396,1.848,soot,.084,-.127)
    box(.913,2.124,0,1.27,.154,1.846,teal,.065,-.046)
    box(.68,2.211,0,.731,.08,1.347,ash,.029,-.046)
    box(-1.691,2.233,0,.818,.131,1.927,soot,.045)
    for i in range(6):
        box(-1.265,2.231,i*.288-.7,.23+.185*sin(i),.063,.193,ash,.013,-.27)
    for i in range(8):
        box(-.592+.19*sin(i),.875,i*.16-.54,.572,.091,.106,soot,.02,i*.041)
        box(-.589+.19*sin(i),.917,i*.16-.54,.193,.038,.045,"Coal",.009)
    mesh("BurntVan")


def pickup():
    frame()
    red = "aa4030"
    # Collapsed cab and a scorched, half-detached bed with a loose spare.
    box(-1.26,.714,0,1.654,.123,1.809,char)
    for i in range(-4,5):
        box(-1.26,.78,i*.191,1.515,.072,.062,ash)
    for s in (-1,1):
        box(-1.284,.947,s*.887,1.664,.437,.145,red,.042,s*.065)
        box(-1.284,1.147,s*.888,1.696,.085,.168,ash,.025,s*.065)
        box(-.38,1.197,s*.839,.109,1.051,.105,ash,.02,.132)
        box(.385,.922,s*.912,1.503,.49,.123,soot,.032,-.032)
        box(.136,1.084,s*.992,.226,.041,.046,steel,.01)
        box(.383,1.035,s*.45,.265,.641,.616,char,.071,.346)
        loft([rounded(1.115,1.07,s*.882,.163,.118,.023),
              rounded(.698,1.434,s*.765,.115,.109,.024)],ash)
        box(1.571,.87,s*.814,1.023,.392,.263,red,.06,-.136)
        for i in range(6):
            box(-1.868+i*.253,1.012+cos(i)*.051,s*(.964+i*.002),.296,
                .155+.104*sin(i),.017,soot if i%2 else rust,.008,-.18)
    wheel(-1.312,.931,.191,.478,.247,char,"y")
    wheel(-1.312,1.063,.191,.282,.076,rust,"y")
    wheel(-1.312,1.102,.191,.16,.078,soot,"y")
    box(-2.164,.766,0,.129,.526,1.764,ash,.03,-.57)
    box(-2.258,.726,0,.046,.149,.491,"bf8533",.019,-.57)
    box(.117,1.58,0,1.38,.149,1.766,soot,.053,-.238)
    box(.116,1.658,0,.999,.054,1.311,rust,.02,-.238)
    box(.018,1.705,0,.931,.066,1.203,char,.024,-.238)
    box(1.621,.928,0,.952,.162,1.365,char,.04,-.112)
    for i in range(-3,4):
        box(1.584,1.049,i*.174,.859,.067,.135,ash if i%3 else soot,.023,-.106+i*.039)
        box(1.425,1.054,i*.174+.08,.278,.047,.044,"Coal")
    mesh("BurntPickup")


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Paint")
    material("Coal", "ff450c", 5.2)
    taxi()
    van()
    pickup()
    bpy.ops.export_scene.gltf(filepath=str(ROOT / "models/block/wreck.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
