"""Every character, prop and icon object of the game, modelled in code.
Run: python tools/models.py [name ...]   (needs numpy, scikit-image)
Feet stand on y = 0, faces look along +Z."""
import pathlib
import sys
import time

import numpy as np

from sdf import (FELT, GLOSS, KNIT, METAL, WOOD, Part, box, bumpy, cap, cyl, ell, path, rgb, rot, tor, write)

OUT = pathlib.Path(__file__).resolve().parent.parent / "models"
ORANGE, DARK, CREAM = rgb("#F29A3C"), rgb("#C9641F"), rgb("#FFF1D6")
INK, WHITE, PINK, BLUSH = "#241A1C", "#FFFFFF", "#F28C8C", "#F7A98B"
TEAL, CORAL, PLUM, MOSS, SUN = "#2FA6A0", "#EF6A57", "#8A5A9E", "#7FB04F", "#F7C948"
M = {}


def model(f):
    M[f.__name__] = f
    return f


def eyes(x, y, z, r=.08, tall=1.2, white=False, angry=0.0, brow="#3A2A2C", gap=.0):
    """Shiny button eyes, optionally on white felt, with angry brows."""
    o = []
    for s in (-1, 1):
        c = np.array([s * x, y, z])
        if white:
            o.append(ell(c, (r * 1.55, r * 1.55 * tall, r * .7), WHITE, FELT, .005))
            c = c + [-s * r * .25, 0, r * .55]
        o.append(ell(c, (r, r * tall, r * .6), INK, GLOSS, .004))
        o.append(ell(c + [r * .3, r * tall * .4, r * .5], r * .27, WHITE, GLOSS, .001))
        if angry:
            b = r * (1.7 if white else 1.35)
            o.append(cap([s * (x - b * .8), y + b * (1.05 - .35 * angry), z + r * .75],
                         [s * (x + b * .9), y + b * (1.05 + .5 * angry), z + r * .45], r * .3, r * .22, brow, FELT, .004))
    return o


def tabby(base, dark, k=1.0):
    def f(p):
        c = np.tile(base, (len(p), 1))
        x, y, z = p.T
        top = (y > 1.2) & (z > -.25) & (z < .36)
        w = .05 * np.clip((y - 1.16) * 7, 0, 1)
        m = top & ((np.abs(x) < w) | (np.abs(np.abs(x) - .155) < w * .8))
        side = (np.abs(x) > .33) & (y > .78) & (z < .24)
        m |= side & (np.abs(np.mod(y - .02, .17) - .085) < .034)
        back = (z < -.12) & (y < 1.2)
        m |= back & (np.abs(np.mod(y, .2) - .1) < .036) & (np.abs(x) < .3)
        c[m] = dark
        return c
    return f


@model
def mochi():
    fur = tabby(ORANGE, DARK)
    tailc = lambda p: np.where((np.mod(np.linalg.norm(p - [0, .3, -.28], axis=1), .17) < .055)[:, None], DARK, ORANGE)
    head = [ell([0, 1.04, 0], (.5, .425, .42), fur, KNIT), ell([.2, .93, .1], (.27, .24, .27), fur, KNIT, .1),
            ell([-.2, .93, .1], (.27, .24, .27), fur, KNIT, .1),
            ell([.078, .9, .36], (.115, .09, .085), CREAM, KNIT, .03), ell([-.078, .9, .36], (.115, .09, .085), CREAM, KNIT, .03),
            ell([0, .845, .33], (.09, .06, .07), CREAM, KNIT, .03),
            ell([.33, .915, .27], (.075, .05, .045), BLUSH, FELT, .004), ell([-.33, .915, .27], (.075, .05, .045), BLUSH, FELT, .004),
            ell([0, .957, .437], (.05, .034, .03), PINK, GLOSS, .004)]
    smile = [path([[0, .938, .446], [s * .004, .9, .452], [s * .035, .878, .452], [s * .07, .885, .442], [s * .092, .912, .43]], .0105, .0095, INK, FELT, .002, 12) for s in (-1, 1)]
    ps = [Part("body", [0, .32, 0], [ell([0, .4, 0], (.31, .33, .28), fur, KNIT), ell([0, .3, .02], (.33, .24, .3), fur, KNIT, .1),
                                     ell([0, .37, .16], (.2, .23, .155), CREAM, KNIT, .02)], .028),
          Part("head", [0, .7, 0], head, .025, "body"),
          Part("eyes", [0, 1.04, .36], eyes(.2, 1.05, .376, .092, 1.22), .015, "head", ao=.02),
          Part("mouth", [0, .9, .44], smile, .0085, "head", ao=.02)]
    for s, n in ((-1, "r"), (1, "l")):
        ps.append(Part("ear_" + n, [s * .3, 1.32, 0], [
            cap([s * .29, 1.33, 0], [s * .37, 1.6, 0], .155, .03, ORANGE, KNIT, .03),
            cap([s * .295, 1.35, .075], [s * .36, 1.53, .035], .09, .02, "#F6B7A0", FELT, .004)], .025, "head"))
        ps.append(Part("arm_" + n, [s * .25, .58, .05], [
            cap([s * .26, .56, .05], [s * .36, .33, .12], .085, .095, ORANGE, KNIT, .03),
            ell([s * .37, .3, .13], .1, CREAM, KNIT, .02)], .028, "body"))
        ps.append(Part("foot_" + n, [s * .16, .16, .02], [
            ell([s * .165, .1, .08], (.135, .1, .19), CREAM, KNIT), cap([s * .16, .22, .02], [s * .16, .14, .04], .12, .12, ORANGE, KNIT, .05)],
            .028))
    ps.append(Part("tail", [0, .3, -.25], [path([[0, .28, -.24], [0, .3, -.5], [0, .52, -.68], [0, .8, -.62], [0, .95, -.7]], .085, .1, tailc, KNIT, .02, 18)],
                   .028, "body"))
    ps.append(Part("scarf", [0, .7, 0], [tor([0, .695, .01], .245, .085, WHITE, KNIT, .02, sy=.95)], .028, "body"))
    ps.append(Part("scarf_end", [.13, .68, .24], [box([.14, .5, .3], (.075, .19, .035), WHITE, KNIT, .02, rot(-8, 0, -8)),
                                                   *[cap([.105 + i * .035, .33, .325], [.1 + i * .035, .27, .335], .014, .01, WHITE, FELT, .004) for i in range(4)]], .02, "body"))
    return ps


@model
def yarn():
    return [Part("yarn", [0, 0, 0], [ell([0, 0, 0], .25, WHITE, .625)], .026, ao=.02)]


def feet(x, r, col, y=.0, z=.06, h=.03):
    return [Part("foot_" + n, [s * x, r * 1.2 + y, 0], [ell([s * x, r * .8 + y, z], (r, r * .8, r * 1.35), col, FELT)], h) for s, n in ((-1, "r"), (1, "l"))]


@model
def pompom():
    c = lambda p: rgb(PLUM) * (.82 + .3 * np.clip((p[:, 1:2] - .15) / .8, 0, 1))
    return [Part("body", [0, .1, 0], [bumpy(ell([0, .5, 0], .4, c), .045, 15), *eyes(.145, .56, .37, .07, 1.1, True, .9)], .024, ao=.09)] + feet(.17, .11, "#5A3B6B")


@model
def beetle():
    red = rgb(CORAL)
    shell = [ell([0, .3, -.05], (.46, .36, .46), red, GLOSS), tor([0, .25, -.05], .425, .055, red * .82, GLOSS, .03)]
    shell += [cyl([x, .62, z - .05], .062, .16, red * .35, GLOSS, .01, cut=True) for x in (-.11, .11) for z in (-.11, .11)]
    ps = [Part("body", [0, .12, 0], shell, .024, ao=.07),
          Part("head", [0, .24, .32], [ell([0, .27, .42], (.24, .2, .2), "#3B2B3A", FELT), *eyes(.1, .33, .575, .055, 1.1, True, .9, "#EF6A57"),
                                        *[cap([s * .09, .42, .42], [s * .2, .62, .46], .02, .014, "#3B2B3A", FELT, .01) for s in (-1, 1)],
                                        *[ell([s * .2, .64, .46], .045, SUN, FELT, .004) for s in (-1, 1)]], .021, "body")]
    for i, z in enumerate((.18, -.08, -.32)):
        for s, n in ((-1, "r"), (1, "l")):
            ps.append(Part(f"leg{i}_{n}", [s * .32, .16, z], [cap([s * .3, .16, z], [s * .52, .05, z + .02], .05, .06, "#3B2B3A", FELT, .02)], .03))
    return ps


@model
def spool():
    wood, thread = "#D9A566", "#4F9FD0"
    t = lambda p: rgb(thread) * (.88 + .16 * np.sin(p[:, 1:2] * 95))
    return [Part("body", [0, .1, 0], [cyl([0, .5, 0], .27, .29, t, KNIT, .01), *[tor([0, .27 + i * .065, 0], .27, .034, t, KNIT, .008) for i in range(8)],
                                     cyl([0, .82, 0], .36, .06, wood, WOOD, .008, rd=.035), cyl([0, .18, 0], .37, .06, wood, WOOD, .008, rd=.035),
                                     cyl([0, .9, 0], .1, .03, "#6B4226", WOOD, .004),
                                     *eyes(.115, .56, .3, .062, 1.1, True, 1.0)], .023, ao=.08)] + feet(.17, .1, "#6B4226")


@model
def sock():
    a, b = rgb("#F4E7D0"), rgb("#59A889")
    st = lambda p: np.where((np.mod(p[:, 1:2], .2) < .1), a, b)
    return [Part("body", [0, .08, 0], [cap([0, .32, -.03], [0, .86, -.06], .27, .24, st, KNIT, .1), cap([0, .25, 0], [0, .24, .3], .26, .24, st, KNIT, .12),
                                      ell([0, .24, .4], (.245, .23, .19), "#E3704F", KNIT, .03), tor([0, .99, -.06], .2, .075, "#E3704F", KNIT, .02),
                                      ell([0, 1.07, -.06], (.16, .1, .16), "#3A2A2C", FELT, cut=True),
                                      *eyes(.11, .72, .185, .06, 1.2, True, .6)], .025, ao=.1)]


def moth_model(col, wing, spot, k=1.0, crown=False):
    c = rgb(col)
    fuzz = lambda p: c * (.85 + .25 * np.clip(p[:, 1:2], 0, 1))
    b = [bumpy(ell([0, .4, 0], (.23, .3, .23), fuzz), .03, 17), bumpy(ell([0, .68, .05], (.25, .2, .22), lambda p: c * 1.12), .025, 17, 3),
         *eyes(.115, .7, .24, .08, 1.15, False, .8 if crown else 0),
         *[x for s in (-1, 1) for x in path([[s * .08, .85, .08], [s * .16, 1.02, .16], [s * .3, 1.08, .2]], .02, .03, c * .7, FELT, .01, 6)]]
    if crown:
        b += [tor([0, .87, .04], .15, .035, SUN, METAL, .004)] + [cap([.15 * np.sin(a), .89, .04 + .15 * np.cos(a)], [.18 * np.sin(a), 1.04, .04 + .18 * np.cos(a)], .035, .01, SUN, METAL, .01) for a in np.linspace(0, 2 * np.pi, 6)[:-1]]
    ps = [Part("body", [0, .4, 0], b, .023, ao=.07)]
    w, sp = rgb(wing), rgb(spot)
    for s, n in ((-1, "r"), (1, "l")):
        def pw(p, s=s):
            d1 = np.hypot(p[:, 0] - s * .62, p[:, 1] - .78)
            d2 = np.hypot(p[:, 0] - s * .47, p[:, 1] - .3)
            o = np.tile(w, (len(p), 1))
            o[(d1 < .17) | (d2 < .12)] = sp
            o[(d1 < .085) | (d2 < .055)] = w * .45
            return o
        ps.append(Part("wing_" + n, [s * .15, .5, -.08], [ell([s * .55, .74, -.1], (.42, .3, .05), pw, FELT, R=rot(0, 0, s * 24)),
                                                            ell([s * .43, .3, -.1], (.29, .24, .05), pw, FELT, .02, rot(0, 0, -s * 20))], .025, "body"))
    return ps


@model
def moth():
    return moth_model("#F2D9B1", "#E9B872", "#FFF4DD")


@model
def mothqueen():
    return moth_model("#5B4B8A", "#7E6BC4", "#F7C948", crown=True)


@model
def cushion():
    r, g = rgb("#D9483B"), rgb("#6FA04A")
    def c(p):
        a = np.arctan2(p[:, 0], p[:, 2])
        return np.where((np.abs(np.sin(a * 3)) < .07)[:, None], r * .55, r * (.9 + .15 * np.abs(np.sin(a * 3)))[:, None])
    s = [ell([0, .36, 0], (.45, .34, .45), c, FELT)]
    s += [ell([.12 * np.sin(a), .69, .12 * np.cos(a) - .05], (.05, .025, .13), g, FELT, .01, rot(0, np.degrees(a), 0)) for a in np.arange(5) * 1.2566]
    s += eyes(.15, .4, .43, .065, 1.1, True, .8) + [ell([0, .27, .465], (.06, .045, .05), "#5A2A22", GLOSS, .004)]
    pins = []
    rs = np.random.RandomState(2)
    cols = [SUN, TEAL, "#F3F0EA", "#F28C8C", "#59A0D6"]
    for i in range(17):
        a, e = i * 2.4, .3 + 1.0 * ((i * .618) % 1)
        if np.cos(a) > .55 and e < .95:
            continue
        d = np.array([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)])
        q = np.array([0, .36, 0]) + d * [.43, .33, .43]
        pins += [cap(q - d * .05, q + d * .2, .013, .013, "#CFD3DA", METAL, .002), ell(q + d * .22, .045, cols[i % 5], GLOSS, .002)]
    return [Part("body", [0, .08, 0], s, .025, ao=.08), Part("pins", [0, .36, 0], pins, .022, "body", ao=.03)] + feet(.2, .1, "#8E2F27")


@model
def tangle():
    cols = [rgb(x) for x in ("#D95B4A", "#E98A3C", "#C2476B")]
    s = [ell([0, .95, 0], .775, cols[0] * .8, KNIT)]
    r = np.random.RandomState(9)
    for i in range(20):
        a = rot(*r.uniform(0, 180, 3))
        n = a @ np.array([0, 1., 0])
        o = r.uniform(-.35, .35)
        for j in (-1, 0, 1):
            q = o + j * .1
            s.append(tor(n * q + [0, .95, 0], np.sqrt(max(.76 ** 2 - q * q, .05)), .055, cols[i % 3] * (1 + .07 * j), KNIT, .012, a))
    s += eyes(.27, 1.1, .74, .13, 1.1, True, 1.0) + [cap([-.17, .72, .8], [.17, .72, .8], .05, .05, INK, FELT, .006), *[cap([x, .77, .84], [x, .67, .84], .016, .016, WHITE, FELT, .002) for x in (-.1, 0, .1)]]
    ends = [path([[.5, 1.4, -.1], [.85, 1.75, 0], [1.05, 1.5, .1], [1.2, 1.75, .1]], .055, .045, cols[1], KNIT, .01, 14),
            path([[-.55, 1.35, .1], [-.95, 1.6, .1], [-.95, 1.95, .1], [-1.2, 1.9, .2]], .055, .045, cols[2], KNIT, .01, 14)]
    return [Part("body", [0, .95, 0], s, .042, ao=.14), Part("ends", [0, 1.3, 0], ends, .035, "body")]


@model
def wolf():
    g, d, w = rgb("#7F8AA3"), rgb("#5A6480"), rgb("#EEF1F6")
    fur = lambda p: np.where(((p[:, 1] > 1.35) & (np.abs(p[:, 0]) < .1))[:, None], d, g)
    head = [ell([0, 1.2, .42], (.42, .36, .36), fur, FELT), cap([0, 1.08, .65], [0, 1.03, .98], .19, .13, w, FELT, .06),
            ell([0, 1.13, 1.09], (.09, .07, .06), INK, GLOSS, .006), ell([.26, 1.05, .45], (.2, .2, .22), w, FELT, .08), ell([-.26, 1.05, .45], (.2, .2, .22), w, FELT, .08),
            *eyes(.17, 1.3, .73, .07, .9, False, 1.0, "#3C4560"), *[cap([s * .09, .97, 1.0], [s * .09, .87, 1.02], .03, .008, WHITE, GLOSS, .004) for s in (-1, 1)]]
    ps = [Part("body", [0, .6, 0], [bumpy(cap([0, .72, .2], [0, .66, -.5], .37, .33, lambda p: np.where((p[:, 1:2] < .5), w, g), FELT), .03, 9), tor([0, .95, .32], .34, .11, "#C93B3B", KNIT, .03, rot(35))], .036),
          Part("head", [0, 1.0, .35], head, .029, "body")]
    for s, n in ((-1, "r"), (1, "l")):
        ps.append(Part("ear_" + n, [s * .25, 1.45, .36], [cap([s * .24, 1.45, .36], [s * .32, 1.8, .33], .14, .025, g, FELT), cap([s * .245, 1.48, .43], [s * .31, 1.7, .38], .075, .02, "#D9A0A8", FELT, .004)], .028, "head"))
        for z, m in ((.25, "foot_"), (-.45, "hind_")):
            ps.append(Part(m + n, [s * .22, .5, z], [cap([s * .22, .5, z], [s * .23, .14, z + .02], .14, .11, d, FELT), ell([s * .23, .09, z + .07], (.13, .09, .18), w, FELT, .03)], .034))
    bl = []
    for s in (-1, 1):  # his tail is a pair of open scissors
        R = rot(0, 0, s * 17)
        bl += [box([s * -.13, 1.62, -.98], (.07, .5, .02), "#D8DEE8", METAL, .004, R, .015), tor([s * .19, .82, -.98], .13, .042, "#C93B3B", GLOSS, .02, rot(90))]
    bl += [ell([0, 1.13, -.95], .05, SUN, METAL, .004), cap([0, .75, -.72], [0, .95, -.92], .1, .07, g, FELT, .03)]
    ps.append(Part("tail", [0, .75, -.7], bl, .026, "body", ao=.03))
    return ps


# --- things standing on the page -------------------------------------------

@model
def flower():
    p = [cap([0, 0, 0], [.02, .42, 0], .03, .025, "#5C8F3C", FELT)]
    p += [ell([.12, .16, 0], (.13, .025, .06), "#6FA548", FELT, .01, rot(0, 0, 28)), ell([-.12, .22, .02], (.13, .025, .06), "#6FA548", FELT, .01, rot(0, 0, -28))]
    return [Part("flower", [0, 0, 0], p + [bumpy(ell([.02, .5, 0], .15, WHITE), .025, 26)], .022)]


@model
def mushroom():
    def c(p):
        o = np.tile(rgb(CORAL), (len(p), 1))
        for a, e in ((0, 1.2), (.7, .55), (2, .7), (3.2, .5), (4.2, .75), (5.4, .5)):
            q = np.array([np.sin(a) * np.cos(e) * .42, .5 + np.sin(e) * .3, np.cos(a) * np.cos(e) * .42])
            o[np.linalg.norm(p - q, axis=1) < .085] = CREAM
        return o
    return [Part("mushroom", [0, 0, 0], [ell([0, .5, 0], (.42, .3, .42), c, KNIT, .01), ell([0, .3, 0], (.5, .17, .5), CREAM, FELT, .01, cut=True), cap([0, 0, 0], [0, .5, 0], .15, .12, "#EBD9B8", FELT, .02)], .03)]


@model
def tree():
    s = [cap([0, 0, 0], [0, .5, 0], .13, .1, "#8A5A36", WOOD)]
    for i, (y, r) in enumerate(((.62, .56), (1.02, .45), (1.38, .31))):
        s.append(bumpy(cyl([0, y, 0], r, .26, rgb("#4E8F57") * (1 + .1 * i), KNIT, .02, None, .07, r * .35), .025, 9, i))
    return [Part("tree", [0, 0, 0], s, .045)]


@model
def bush():
    g = lambda p: rgb("#6CA548") * (.8 + .4 * np.clip(p[:, 1:2], 0, 1))
    return [Part("bush", [0, 0, 0], [bumpy(ell(c, r, g, FELT, .06), .035, 12, i) for i, (c, r) in enumerate((([0, .28, 0], .36), ([.36, .2, .05], .26), ([-.34, .2, 0], .28)))], .035)]


@model
def reel():
    t = lambda p: np.ones((len(p), 3)) * (.86 + .14 * np.sin(p[:, 1:2] * 80))
    return [Part("reel", [0, 0, 0], [cyl([0, .35, 0], .2, .28, t, KNIT, .01), cyl([0, .04, 0], .28, .05, "#D9A566", WOOD, .006, rd=.03), cyl([0, .66, 0], .28, .05, "#D9A566", WOOD, .006, rd=.03)], .028)]


@model
def rock():
    return [Part("rock", [0, 0, 0], [cyl([0, .09, 0], .34, .09, WHITE, GLOSS, .01, rot(6, 0, 4), .05), tor([0, .16, 0], .28, .04, WHITE, GLOSS, .02, rot(6, 0, 4)),
                                     *[cyl([x, .15, z], .045, .2, "#777777", GLOSS, .004, cut=True) for x in (-.08, .08) for z in (-.08, .08)]], .026)]


@model
def lantern():
    return [Part("lantern", [0, 0, 0], [cyl([0, .06, 0], .24, .06, "#4A3A5E", WOOD), cyl([0, .34, 0], .17, .22, "#FFD98A", GLOSS, .01), cyl([0, .62, 0], .22, .06, "#4A3A5E", WOOD, .01, None, .02, .1),
                                        *[cap([.18 * np.sin(a), .1, .18 * np.cos(a)], [.18 * np.sin(a), .6, .18 * np.cos(a)], .022, .022, "#4A3A5E", WOOD, .004) for a in np.arange(4) * 1.5708 + .78],
                                        tor([0, .75, 0], .08, .02, "#4A3A5E", METAL, .004, rot(90))], .024, ao=.02)]


@model
def books():
    s = []
    for i, (c, w, a) in enumerate((("#3F6FA8", .5, 4), ("#B9484A", .44, -9), ("#4B8D6B", .4, 14))):
        y = .11 + i * .2
        s += [box([0, y, 0], (w, .095, w * .72), c, FELT, .004, rot(0, a, 0), .03), box([.03, y, .02], (w * .97, .065, w * .7), "#F3E9D2", FELT, .001, rot(0, a, 0), .01)]
    return [Part("books", [0, 0, 0], s, .032)]


@model
def pine():
    s = [cap([0, 0, 0], [0, .4, 0], .11, .09, "#7A5A44", WOOD)]
    c = lambda p: np.where((np.mod(p[:, 1:2] - .3, .4) > .2), rgb("#F4F8FC"), rgb("#4F8C8F"))
    for y, r in ((.55, .5), (.95, .4), (1.3, .27)):
        s.append(cyl([0, y, 0], r, .25, c, KNIT, .02, None, .08, r * .3))
    return [Part("pine", [0, 0, 0], s + [ell([0, 1.62, 0], .1, SUN, FELT, .01)], .045)]


@model
def snowman():
    w = "#F7FAFD"
    return [Part("snowman", [0, 0, 0], [bumpy(ell([0, .3, 0], .34, w), .015, 14), bumpy(ell([0, .78, 0], .24, w), .012, 14), cap([0, .78, .22], [0, .76, .42], .04, .01, "#F08A3C", FELT, .004), *eyes(.09, .85, .205, .03, 1),
                                        tor([0, .58, 0], .19, .06, CORAL, KNIT, .01), cyl([0, 1.02, 0], .2, .02, "#3A4358", FELT, .004), cyl([0, 1.14, 0], .13, .12, "#3A4358", FELT, .004)], .03)]


@model
def needle():
    return [Part("needle", [0, 0, 0], [cap([0, 0, 0], [0, .0, 1.0], .012, .05, "#DCE3EC", METAL), tor([0, 0, 1.06], .055, .022, "#DCE3EC", METAL, .02, rot(0, 0, 0), sy=1.2)], .02, ao=.01)]


@model
def pin():
    return [Part("pin", [0, 0, 0], [cap([0, 0, .28], [0, 0, -.18], .006, .018, "#DCE3EC", METAL), ell([0, 0, -.22], .075, WHITE, GLOSS, .004)], .017, ao=.01)]


@model
def button():
    return [Part("button", [0, 0, 0], [cyl([0, 0, 0], .26, .05, WHITE, GLOSS, .01, rot(90), .04), tor([0, 0, .03], .215, .035, WHITE, GLOSS, .02, rot(90)),
                                       *[cyl([x, y, 0], .036, .2, "#666666", GLOSS, .004, rot(90), cut=True) for x in (-.065, .065) for y in (-.065, .065)]], .02)]


@model
def heart():
    def f(p):
        x, y, z = p[..., 0] / .3, p[..., 1] / .3, p[..., 2] / .3
        x = np.abs(x)
        return (np.sqrt(x * x * .95 + (y * 1.05 - .55 * np.sqrt(x + .02)) ** 2 + (z * 1.7) ** 2) - 1) * .2
    from sdf import S
    return [Part("heart", [0, 0, 0], [S(f, (np.zeros(3), .42), CORAL, KNIT)], .022)]


@model
def chest():  # a knitting basket
    def w(p):
        a = np.arctan2(p[:, 0], p[:, 2])
        return rgb("#C98F4E") * (.78 + .22 * np.sign(np.sin(a * 14) * np.sin(p[:, 1] * 38)))[:, None]
    s = [cyl([0, .3, 0], .42, .29, w, WOOD, .01, None, .06, .55), tor([0, .58, 0], .53, .055, "#A86F35", WOOD, .01), cyl([0, .5, 0], .46, .16, "#5A3A20", FELT, .004, cut=True)]
    balls = [ell(c, r, k, KNIT, .008) for c, r, k in (([-.22, .56, .12], .22, CORAL), ([.2, .56, .16], .23, TEAL), ([0, .6, -.17], .25, SUN), ([.02, .74, .05], .19, "#F3EBDD"))]
    return [Part("basket", [0, 0, 0], s, .032), Part("balls", [0, 0, 0], balls, .03, ao=.1)]


# --- things Mochi wears (made on her head: same space as the mochi model) ---

def H(s, h=.024):
    return [Part("hat", [0, .7, 0], s, h)]


@model
def hat_beanie():
    c = lambda p: np.where((np.mod(p[:, 1:2], .13) < .065), rgb(CORAL), rgb("#F7E6CC"))
    return H([ell([0, 1.34, -.04], (.4, .29, .38), c, KNIT), ell([0, 1.1, 0], (.6, .2, .6), CREAM, cut=True), tor([0, 1.32, -.04], .375, .075, CORAL, KNIT, .02), bumpy(ell([0, 1.7, -.04], .13, WHITE), .02, 26)])


@model
def hat_acorn():
    c = lambda p: rgb("#9A6636") * (.8 + .2 * np.sign(np.sin(np.arctan2(p[:, 0], p[:, 2]) * 11 + p[:, 1] * 26) * np.sin(p[:, 1] * 30)))[:, None]
    return H([ell([0, 1.36, -.03], (.45, .25, .43), c, FELT), ell([0, 1.12, 0], (.6, .2, .6), "#6B4226", cut=True), cap([0, 1.58, -.03], [.05, 1.76, -.05], .05, .035, "#6B4226", WOOD)])


@model
def hat_frog():
    g = "#74B84A"
    return H([ell([0, 1.33, -.05], (.45, .3, .42), g, KNIT), ell([0, 1.07, .05], (.62, .2, .6), g, cut=True)] + [x for s in (-1, 1) for x in (ell([s * .2, 1.6, .06], .13, g, KNIT, .04), ell([s * .2, 1.62, .15], (.09, .095, .06), WHITE, FELT, .004), ell([s * .2, 1.625, .205], (.045, .055, .025), INK, GLOSS, .003))])


@model
def hat_witch():
    c = "#5B4B8A"
    return H([cyl([0, 1.36, -.04], .56, .03, c, FELT, .02, rot(-5), .028), cap([0, 1.42, -.04], [.02, 1.8, -.08], .28, .12, c, FELT, .03), cap([.02, 1.8, -.08], [.2, 2.0, -.1], .12, .03, c, FELT, .05), tor([0, 1.45, -.04], .275, .045, SUN, KNIT, .008), box([0, 1.47, .25], (.075, .065, .03), "#F3EBDD", METAL, .004)])


@model
def hat_crown():
    s = [cyl([0, 1.42, -.03], .3, .1, SUN, METAL, .01, None, .03, .33), cyl([0, 1.5, -.03], .25, .16, "#B8862A", METAL, .004, cut=True)]
    for i, a in enumerate(np.arange(6) * 1.0472):
        q = np.array([np.sin(a) * .32, 1.5, np.cos(a) * .32 - .03])
        s += [cap(q, q + [np.sin(a) * .04, .2, np.cos(a) * .04], .07, .018, SUN, METAL, .02), ell(q + [np.sin(a) * .045, .23, np.cos(a) * .045], .045, (CORAL, TEAL)[i % 2], GLOSS, .004)]
    return H(s)


# --- hats that come with the yarn outfits from the shop ---

@model
def hat_sakura():  # a beret with one big blossom
    s = [ell([0, 1.36, -.05], (.47, .2, .44), "#F7A9BD", KNIT), ell([0, 1.1, 0], (.6, .2, .6), "#F7A9BD", cut=True), tor([0, 1.3, -.04], .37, .055, "#E57F9C", KNIT, .02), cap([-.05, 1.55, -.08], [-.05, 1.65, -.08], .035, .03, "#E57F9C", FELT)]
    c, x, y, n = np.array([.27, 1.45, .25]), np.array([.8, .05, -.6]), np.array([-.22, .93, -.3]), np.array([.55, .37, .75])
    for a in np.arange(5) * 2 * np.pi / 5:
        d = x * np.sin(a) + y * np.cos(a)
        s.append(ell(c + d * .115 + n * .02, .085, "#FFE3EA", FELT, .012))
    return H(s + [ell(c + n * .085, .05, SUN, FELT, .004)], .02)


@model
def hat_night():  # a sleeping cap that hangs over one ear
    c = lambda p: np.where((np.mod(p[:, 0:1] * .7 + p[:, 1:2], .17) < .06), rgb("#7C8FE0"), rgb("#38427F"))
    return H([ell([0, 1.35, -.04], (.41, .27, .39), c, KNIT), ell([0, 1.1, 0], (.6, .2, .6), CREAM, cut=True), cap([.04, 1.5, -.05], [.3, 1.74, -.06], .23, .13, c, KNIT, .07), cap([.3, 1.74, -.06], [.55, 1.56, -.02], .13, .06, c, KNIT, .06), tor([0, 1.3, -.04], .38, .075, "#F3EBDD", KNIT, .02), ell([.59, 1.44, 0], .105, SUN, FELT, .01)])


@model
def hat_matcha():  # a cup of green tea, a little too full
    s = [cyl([0, 1.45, -.03], .27, .17, "#F6F0DF", GLOSS, .02, None, .05, .36), cyl([0, 1.6, -.03], .3, .12, "#F6F0DF", GLOSS, .004, cut=True), cyl([0, 1.5, -.03], .3, .07, "#9CC65A", FELT, .004), tor([0, 1.61, -.03], .345, .032, "#F6F0DF", GLOSS, .01), tor([0, 1.44, -.03], .315, .022, "#6FA24A", GLOSS, .006), tor([.4, 1.45, -.03], .1, .035, "#F6F0DF", GLOSS, .02, rot(90))]
    return H(s + [ell([-.1, 1.6, .05], (.13, .03, .1), "#F9FBE9", FELT, .02), ell([.09, 1.6, -.1], (.1, .03, .08), "#F9FBE9", FELT, .02), cap([-.02, 1.6, -.03], [.02, 1.74, -.03], .02, .02, "#5E8F3E", FELT, .02), ell([.1, 1.79, -.03], (.11, .035, .06), "#7DB34A", FELT, .02, rot(0, 0, 25))])


@model
def mitt():
    return [Part("mitt", [0, 0, 0], [cap([0, .1, 0], [0, .42, 0], .22, .2, WHITE, KNIT), cap([.12, .2, 0], [.33, .38, 0], .1, .095, WHITE, KNIT, .05), cyl([0, -.06, 0], .2, .1, "#F7E6CC", KNIT, .02, rd=.05)], .024)]


@model
def bell():
    return [Part("bell", [0, 0, 0], [ell([0, .25, 0], .25, WHITE, METAL), tor([0, .24, 0], .245, .03, WHITE, METAL, .01), box([0, .08, .0], (.02, .12, .3), "#4A3420", METAL, .004, None, .01, True), ell([0, .1, .19], .05, "#4A3420", METAL, .004, cut=True), tor([0, .54, 0], .07, .025, WHITE, METAL, .02, rot(90)), box([.13, .62, 0], (.14, .075, .05), CORAL, FELT, .01, rot(0, 0, 18), .04), box([-.13, .62, 0], (.14, .075, .05), CORAL, FELT, .01, rot(0, 0, -18), .04)], .021)]


@model
def paw():
    c = "#F7B29B"
    return [Part("paw", [0, 0, 0], [ell([0, 0, 0], (.24, .2, .09), c, FELT), *[ell([x, y, 0], (.085, .11, .08), c, FELT, .006) for x, y in ((-.27, .17), (-.1, .31), (.1, .31), (.27, .17))]], .02)]


@model
def moon():
    return [Part("moon", [0, 0, 0], [ell([0, 0, 0], (.36, .36, .15), SUN, FELT), cyl([.19, .1, 0], .275, .4, SUN, FELT, .03, rot(x=90), cut=True)], .02)]


@model
def flame():
    return [Part("flame", [0, 0, 0], [ell([0, -.06, 0], (.23, .25, .14), "#F0622F", FELT), cap([0, .05, 0], [.03, .42, 0], .16, .02, "#F0622F", FELT, .06), cap([-.14, 0, 0], [-.2, .22, 0], .08, .015, "#F0622F", FELT, .04), ell([0, -.12, .1], (.13, .16, .08), SUN, FELT, .006)], .021)]


@model
def flake():
    s = [ell([0, 0, 0], .07, "#CFF0FF", GLOSS)]
    for a in np.arange(6) * np.pi / 3:
        d, n = np.array([np.sin(a), np.cos(a), 0]), np.array([np.cos(a), -np.sin(a), 0])
        s += [cap(d * 0, d * .38, .042, .035, "#CFF0FF", GLOSS, .01)] + [cap(d * .22, d * .32 + n * q, .03, .025, "#CFF0FF", GLOSS, .01) for q in (-.12, .12)]
    return [Part("flake", [0, 0, 0], s, .018, ao=.02)]


@model
def bolt():
    z = lambda a, b, r: cap([*a, 0], [*b, 0], r, r * .8, SUN, FELT, .02)
    return [Part("bolt", [0, 0, 0], [z((.1, .38), (-.13, .04), .085), z((-.13, .04), (.13, .03), .08), z((.13, .03), (-.1, -.38), .06)], .02)]


@model
def fish():
    c = lambda p: np.where((np.mod(p[:, 0:1] + .02, .16) < .05), rgb("#4E86B8"), rgb("#7DB6E0"))
    return [Part("fish", [0, 0, 0], [ell([0, 0, 0], (.34, .19, .11), c, FELT), cap([-.3, 0, 0], [-.46, .15, 0], .07, .06, "#4E86B8", FELT, .04), cap([-.3, 0, 0], [-.46, -.15, 0], .07, .06, "#4E86B8", FELT, .04), ell([.2, .05, .09], .035, INK, GLOSS, .003)], .021)]


@model
def spring():
    pts = [[.17 * np.cos(a), a * .034 - .32, .17 * np.sin(a)] for a in np.arange(0, 6.3 * 3, .55)]
    return [Part("spring", [0, 0, 0], [path(pts, .035, .035, "#C9D2DE", METAL, .004, 90)], .02, ao=.03)]


@model
def knot():
    pts = [[.17 * (np.sin(t) + 2 * np.sin(2 * t)) * .8, .17 * (np.cos(t) - 2 * np.cos(2 * t)) * .8, -.12 * np.sin(3 * t)] for t in np.linspace(0, 2 * np.pi, 26)]
    return [Part("knot", [0, 0, 0], [path(pts, .062, .062, CORAL, KNIT, .004, 80)], .022)]


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    names = sys.argv[1:] or list(M)
    t0, total = time.time(), 0
    for n in names:
        k = write(OUT / f"{n}.glb", M[n]())
        total += k
        print(f"{n}:{k}", end=" ", flush=True)
    print(f"\n{len(names)} models, {total} triangles, {time.time() - t0:.0f} s")
