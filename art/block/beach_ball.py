"""Export a striped inflatable in a fresh Blender MCP background session."""
import sys
from math import cos, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
COLORS = ("ff315a", "fff9ec", "168dff", "fff9ec", "ffca19", "fff9ec")


def beach_ball():
    KIT["material"]("Enamel")
    # Six gently puffed vinyl panels meet at the two white valve caps.
    for panel, color in enumerate(COLORS):
        rings = []
        for j in range(19):
            latitude = 1.37*(j/9-1)
            ring = []
            for i in range(9):
                angle = tau*(panel+i/8)/6
                radius = (.309+.011*sin(tau*i/16))*cos(latitude)
                ring.append((radius*cos(angle), .32*sin(latitude), radius*sin(angle)))
            ring.append((0, .32*sin(latitude), 0))
            rings.append(ring)
        KIT["loft"](rings, color)
    for end in (-1, 1):
        KIT["spindle"](0, 0, 0, [(end*.312, .068), (end*.318, .046), (end*.32, .012)], "fff9ec", 24)
    KIT["mesh"]("BeachBall", enamel=True)


if __name__ == "__main__":
    if not bpy.app.background or "--factory-startup" not in sys.argv:
        raise RuntimeError("Run in a separate factory-startup background session")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    beach_ball()
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/block/beach_ball.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
