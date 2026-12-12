"""Rebuild the Downtown fleet: blender -b --factory-startup -P art/block/responders.py."""
from math import atan2, cos, hypot, sin, tau
from pathlib import Path
from runpy import run_path

import bpy

ROOT = Path(__file__).resolve().parents[2]
KIT = run_path(str(ROOT / "art/block/neighborhood.py"))
box, spindle, wheel, mesh, material, rounded, loft = (
    KIT[k] for k in ("box", "spindle", "wheel", "mesh", "material", "rounded", "loft")
)
black, tire, steel, white = "181d30", "11111d", "a6b6c7", "fffaf0"
navy, blue, gold, red = "202f50", "1553aa", "ffc548", "d72138"


def lettering(text, x, y, z, width, height, paint, roof=False):
    """Fit Blender's built-in font to each panel; bake both sides into the paint."""
    font = bpy.data.curves.new("Fleet", "FONT")
    font.body = text
    font.offset = .013
    font.space_character = 1.08
    font.resolution_u = 3
    obj = bpy.data.objects.new("Legend", font)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.update()
    letters = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    letters.calc_loop_triangles()
    xs, ys, _ = zip(*(v.co for v in letters.vertices))
    left, bottom = min(xs), min(ys)
    span_x, span_y = max(xs) - left, max(ys) - bottom
    for side in ([1] if roof else [-1, 1]):
        start = len(KIT["vertices"])
        for a, b in zip(xs, ys):
            u = width * ((a - left) / span_x - .5)
            v = height * ((b - bottom) / span_y - .5)
            # Convert from the kit's Godot coordinates to Blender Z-up.
            point = (x - v, u - z, y) if roof else (x + side*u, -side*z, y + v)
            KIT["vertices"].append(point)
            KIT["colors"].extend((*KIT["rgb"](paint), 1))
        for tri in letters.loop_triangles:
            KIT["faces"].append(tuple(start + i for i in tri.vertices))
            KIT["surfaces"].append("Paint")
    bpy.data.objects.remove(obj, do_unlink=True)


def chassis(medic):
    end = 2.16
    paint = white if medic else black
    box(0, .45, 0, 4.26, .36, 1.73, black, .09)
    loft([rounded(0, y, 0, w, d, .23) for y, w, d in [
        (.42, 4.18, 1.78), (.56, 4.32, 1.98), (1.01, 4.32, 1.98),
        (1.13, 4.21, 1.90), (1.18, 4.05, 1.78)]], paint)
    for s in (-1, 1):
        for ax in (-1.43, 1.43):
            wheel(ax, .43, s*.926, .43, .264, tire)
            wheel(ax, .43, s*1.056, .276, .043, steel)
            wheel(ax, .43, s*1.075, .224, .038, black)
            wheel(ax, .43, s*1.096, .128, .042, steel)
            for i in range(6):
                a = tau*i/6
                spindle(ax + .176*cos(a), .43 + .176*sin(a), s*1.095,
                        [(-.01, .029), (.01, .029)], steel, 8, "z")
            box(ax, .916, s*.987, 1.04, .083, .098, steel if medic else navy, .035)
        box(0, .477, s*.954, 1.80, .095, .103, steel, .027)
        box(s*end, .533, 0, .207, .195, 1.95, steel, .064)
        box(s*2.248, .517, 0, .073, .095, 1.69, black, .026)
        box(s*2.291, .525, 0, .04, .167, .405, gold, .012)
        for k in range(-2, 3):
            box(s*2.314, .529, k*.062, .022, .083, .029, black)

        # Paired sealed beams for the cruiser, rectangular lamps on the van.
        if medic:
            box(2.16, .87, s*.665, .128, .317, .435, black, .044)
            box(2.223, .87, s*.665, .093, .229, .33, "Head", .036)
        else:
            for z in (.564, .809):
                wheel(2.156, .87, s*z, .145, .143, steel, "x")
                wheel(2.224, .87, s*z, .112, .076, "Head", "x")
        box(-2.154, .843, s*.706, .137, .261, .383, black, .042)
        box(-2.216, .861, s*.706, .063, .166, .311, "Tail", .027)
        box(1.917, .796, s*.989, .186, .096, .049, "ff8b21", .02)
    box(2.165, .856, 0, .102, .361, .855, black, .039)
    for i in range(-1, 2):
        box(2.222, .855 + i*.088, 0, .038, .034, .765, steel)
    box(2.242, .86, 0, .037, .125, .146, gold if not medic else red, .025)


def cabin(x, length, top_length, top, paint):
    loft([rounded(x, h, 0, w, d, .131) for h, w, d in [
        (1.155, length, 1.785), (1.27, length - .085, 1.773),
        (top - .086, top_length, 1.484)]], ["0d1b32", "1a3453", "5287a5"])
    box(x, top - .041, 0, top_length + .135, .166, 1.61, paint, .102)
    for side in (-1, 1):
        for t in (-1, 1):
            loft([rounded(x + t*w/2, y, side*z, .149, .126, .027)
                  for w, y, z in [(length - .14, 1.16, .844),
                                  (length - .19, 1.27, .843),
                                  (top_length - .11, top - .057, .722)]], paint)
        mirror = x + length/2 - .23
        box(mirror, 1.286, side*.983, .185, .156, .351, black, .058)
        box(mirror - .093, 1.286, side*1.042, .036, .107, .175, steel, .014)


def shield(side):
    outline = [(-.18, .16), (0, .212), (.18, .16), (.16, -.061),
               (.12, -.125), (0, -.207), (-.12, -.125), (-.16, -.061)]
    for scale, depth, color in [(1, 1.017, gold), (.79, 1.027, blue)]:
        loft([[(.61 + u*scale, side*d, .836 + v*scale) for u, v in outline]
              for d in (depth, depth + .011)], color, "z")
    star = [(r*sin(i*tau/10), r*cos(i*tau/10))
            for i in range(10) for r in [.132 if i % 2 == 0 else .058]]
    loft([[(.61 + u, side*d, .859 + v) for u, v in star]
          for d in (1.036, 1.047)], gold, "z")


def cruiser():
    chassis(False)
    cabin(-.159, 2.67, 1.764, 1.78, white)
    for s in (-1, 1):
        loft([rounded(-.209, y, s*z, .097, .082, .014)
              for y, z in [(1.168, .887), (1.716, .744)]], black)
        box(-.032, .809, s*.963, 1.799, .614, .083, white, .03)
        box(-.032, .838, s*1.004, 1.784, .359, .023, navy)
        box(0, .623, s*1.004, 1.708, .051, .022, blue)
        box(-.032, .671, s*1.013, 1.774, .024, .012, gold)
        for dx in (-.706, .026):
            box(dx, 1.06, s*1.008, .193, .039, .035, black, .014)
        shield(s)
        box(2.238, .801, s*.39, .109, .614, .076, black, .032, -.106)
        box(2.285, .96, s*.39, .032, .173, .058, steel)
    lettering("POLICE", -.236, .844, 1.021, 1.209, .237, white)
    lettering("POLICE", 1.593, 1.186, 0, 1.37, .321, white, roof=True)
    lettering("27", -.69, 1.829, 0, .636, .397, navy, roof=True)
    box(-.12, 1.874, 0, .388, .099, 1.562, black, .049)
    box(-.12, 1.958, 0, .264, .135, .254, steel, .031)
    for s, bulb in [(-1, "BeaconRed"), (1, "BeaconBlue")]:
        box(-.12, 1.98, s*.43, .351, .185, .637, bulb, .08)
    mesh("PoliceCruiser", True)


def ambulance():
    chassis(True)
    cabin(.841, 1.696, 1.143, 2.038, white)
    box(-.918, 1.451, 0, 2.494, 1.989, 2.012, white, .106)
    box(-.918, 2.442, 0, 2.522, .137, 2.045, white, .073)
    box(-.918, 2.334, 0, 2.507, .056, 2.023, red, .018)
    # A pulse line flanks the medical roundel, above the transport stripe.
    for s in (-1, 1):
        box(-.918, 1.18, s*1.005, 2.455, .402, .03, red)
        box(-.918, .913, s*1.006, 2.427, .053, .026, red)
        box(.62, .779, s*.989, .643, .331, .037, red)
        box(.568, 1.051, s*.969, .199, .057, .065, black, .013)
        wheel(-.918, 1.844, s*1.013, .383, .053, blue)
        box(-.918, 1.844, s*1.047, .467, .153, .022, white)
        box(-.918, 1.844, s*1.047, .153, .467, .025, white)
        for t in (-1, 1):
            pulse = [(.374, 0), (.563, 0), (.648, .162), (.751, -.132),
                     (.826, 0), (1.118, 0)]
            for index, ((a, b), (c, d)) in enumerate(zip(pulse, pulse[1:])):
                box(-.918 + t*(a+c)/2, 1.844 + (b+d)/2, s*(1.017 + .003*(index % 2)),
                    hypot(c-a, d-b) + .028, .043, .022, red, roll=t*atan2(d-b, c-a))
            box(-.918 + t*1.071, 2.178, s*1.021, .229, .144, .08, black, .025)
        box(-2.169, 1.659, s*.445, .057, 1.353, .86, steel, .021)
        box(-2.202, 1.659, s*.445, .043, 1.283, .803, white, .019)
        box(-2.224, 1.868, s*.445, .04, .578, .656, navy, .017)
        box(-2.224, 1.18, s*.445, .037, .345, .804, red)
        box(-2.251, 1.446, s*.119, .042, .135, .071, black, .016)
    lettering("AMBULANCE", -.918, 1.186, 1.026, 2.169, .237, white)
    # Oversized rooftop insignia for the high street camera.
    wheel(-.963, 2.523, 0, .743, .041, blue, "y")
    box(-.963, 2.552, 0, 1.057, .025, .342, white)
    box(-.963, 2.552, 0, .342, .028, 1.057, white)
    box(.32, 2.521, 0, .345, .116, 1.808, black, .047)
    box(.32, 2.616, 0, .286, .156, .397, steel, .028)
    for s in (-1, 1):
        box(.32, 2.64, s*.54, .318, .188, .653, "BeaconRed", .065)
        for t in (-1, 1):
            box(-.918 + t*1.071, 2.178, s*1.061, .165, .092, .049, "BeaconRed", .017)
    mesh("Ambulance", True)


if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    material("Enamel")
    material("Head", "ffe3ae", 1.3)
    material("Tail", "ff3628", .86)
    material("BeaconRed", "ff163c", 2.8)
    material("BeaconBlue", "167aff", 2.8)
    cruiser()
    ambulance()
    bpy.ops.export_scene.gltf(filepath=str(ROOT / "models/block/responders.glb"),
                              export_format="GLB", export_texcoords=False, export_animations=False)
