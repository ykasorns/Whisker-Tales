"""Chapters 4-10 and the friends: foes, bosses, companions, props.
Run: python tools/models2.py [name ...]   (same rules as models.py)"""
import sys
import time

import numpy as np

import models as base
from models import BLUSH, CORAL, INK, MOSS, OUT, PINK, PLUM, SUN, TEAL, WHITE, eyes, feet
from sdf import FELT, GLOSS, KNIT, METAL, WOOD, Part, box, bumpy, cap, cyl, ell, path, rgb, rot, tor, write

M = {}
_cyl = cyl
def cyl(c, r, h, *a, **k): return _cyl(c, r, h / 2, *a, **k)  # whole height, not half
SIDES = ((-1, "r"), (1, "l"))
TAU = 2 * np.pi


def model(f):
    M[f.__name__] = f
    return f


def stripes(a, b, axis=1, w=.16, duty=.5, off=0.0):
    a, b = rgb(a), rgb(b)
    return lambda p: np.where((np.mod(p[:, axis:axis + 1] + off, w) < w * duty), a, b)


def belly(a, b, y=.5, x=.22, z=.05):
    f, b = a if callable(a) else (lambda p, c=rgb(a): c), rgb(b)
    return lambda p: np.where(((p[:, 2:3] > z) & (np.abs(p[:, 0:1]) < x) & (p[:, 1:2] < y)), b, f(p))


def legs3(col, y=.16, out=.52, x=.3, zs=(.18, -.08, -.32), r=.05):
    return [Part(f"leg{i}_{n}", [s * x, y, z], [cap([s * x, y, z], [s * out, .05, z + .02], r, r * 1.15, col, FELT, .02)], .03) for i, z in enumerate(zs) for s, n in SIDES]


def smile(y, z, w=.07, col=INK, r=.012, up=.03):
    return path([[-w, y + up, z - .012], [0, y, z], [w, y + up, z - .012]], r, r, col, FELT, .002, 10)


# --- 1-3: new faces in the old chapters ------------------------------------------------

@model
def bee():
    c = stripes("#4A3426", SUN, 2, .22, .42, .1)
    b = [bumpy(ell([0, .4, -.04], (.29, .28, .36), c), .015, 15), ell([0, .46, .27], (.23, .22, .18), SUN, FELT, .05), *eyes(.1, .5, .42, .065, 1.2), *smile(.4, .455, .05),
         cap([0, .36, -.38], [0, .34, -.56], .06, .008, "#4A3426", GLOSS, .02), ell([.17, .41, .38], (.05, .035, .03), BLUSH, FELT, .004), ell([-.17, .41, .38], (.05, .035, .03), BLUSH, FELT, .004)]
    for s in (-1, 1): b += path([[s * .07, .64, .3], [s * .1, .8, .36], [s * .17, .85, .42]], .018, .03, "#4A3426", FELT, .01, 6)
    ps = [Part("body", [0, .4, 0], b, .022, ao=.07)]
    for s, n in SIDES: ps.append(Part("wing_" + n, [s * .12, .6, -.06], [ell([s * .4, .78, -.1], (.32, .19, .04), "#EAF4FA", FELT, R=rot(0, 0, s * 28)), ell([s * .3, .56, -.12], (.2, .13, .035), "#D3E6F2", FELT, .02, rot(0, 0, -s * 12))], .024, "body"))
    return ps


@model
def snail():
    a, b2 = rgb("#C9785A"), rgb("#F2D3A2")
    def sp(p):
        y, z = p[:, 1] - .56, p[:, 2] + .12
        return np.where((np.mod(np.hypot(y, z) * 7.5 + np.arctan2(y, z) / TAU, 1) < .5)[:, None], a, b2)
    sk = "#A9C97C"
    return [Part("body", [0, .1, 0], [cap([0, .1, -.5], [0, .12, .3], .09, .17, sk, FELT), cap([0, .16, .34], [0, .46, .5], .15, .17, sk, FELT, .08), *eyes(.075, .52, .645, .048, 1.2), *smile(.43, .665, .05),
                                    *[x for s in (-1, 1) for x in (cap([s * .08, .58, .5], [s * .15, .82, .56], .03, .024, sk, FELT, .02), ell([s * .155, .85, .57], .05, "#6F9A4E", FELT, .005))]], .022, ao=.05),
            Part("shell", [0, .3, -.12], [ell([0, .56, -.12], (.3, .43, .44), sp, KNIT), tor([0, .56, -.12], .4, .06, a, KNIT, .04, rot(0, 0, 90))], .027, "body")]


@model
def spider():
    d = "#5A4668"
    b = [bumpy(ell([0, .42, -.16], (.36, .31, .35), "#7A5E92"), .02, 14), tor([0, .7, -.16], .15, .035, "#E7D3A8", GLOSS, .01), *[cyl([x, .7, -.16 + z], .03, .06, "#5A4030", GLOSS, .005) for x in (-.05, .05) for z in (-.05, .05)],
         ell([0, .36, .24], (.24, .21, .19), d, FELT, .04), *eyes(.1, .4, .4, .06, 1.15, True), ell([.05, .53, .37], .028, INK, GLOSS, .002), ell([-.05, .53, .37], .028, INK, GLOSS, .002), *[cap([s * .05, .25, .4], [s * .04, .18, .43], .025, .008, WHITE, GLOSS, .004) for s in (-1, 1)]]
    ps = [Part("body", [0, .3, 0], b, .023, ao=.07)]
    for i, z in enumerate((.2, 0, -.2)):
        for s, n in SIDES: ps.append(Part(f"leg{i}_{n}", [s * .22, .34, z], path([[s * .22, .34, z], [s * .48, .58, z * 1.5], [s * .62, .3, z * 2.1], [s * .68, .03, z * 2.3]], .045, .035, stripes(d, "#E98FA5", 1, .2, .7), FELT, .01, 14), .024))
    return ps


@model
def penguin():
    d = "#3E5375"
    b = [ell([0, .46, 0], (.35, .43, .32), belly(d, "#F6F4EC", .62, .22, .08), FELT), ell([0, .83, .01], (.29, .26, .27), d, FELT, .07), ell([.1, .81, .16], (.13, .14, .12), "#F6F4EC", FELT, .02), ell([-.1, .81, .16], (.13, .14, .12), "#F6F4EC", FELT, .02),
         *eyes(.11, .86, .265, .055, 1.2), cap([0, .77, .28], [0, .74, .42], .07, .02, "#F2A23C", FELT, .01), tor([0, .64, .01], .27, .06, "#E0685A", KNIT, .02), cap([.2, .62, .2], [.24, .4, .3], .07, .06, "#E0685A", KNIT, .02)]
    ps = [Part("body", [0, .2, 0], b, .025, ao=.07), *feet(.15, .13, "#F2A23C")]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .32, .62, 0], [cap([s * .33, .6, 0], [s * .47, .3, .03], .08, .05, d, FELT, .02)], .025, "body"))
    return ps


@model
def snowlet():
    w = "#F4F8FC"
    b = [bumpy(ell([0, .42, 0], (.42, .4, .4), w), .035, 11), *eyes(.14, .5, .355, .06, 1.2, False, .5, "#7FA0BE"), cap([0, .42, .38], [0, .41, .62], .06, .012, "#F0893C", FELT, .005), *smile(.3, .385, .08),
         tor([0, .46, 0], .425, .03, "#5E8FB8", FELT, .01, rot(90)), *[ell([s * .42, .5, 0], (.09, .15, .15), "#6CA6D0", KNIT, .02) for s in (-1, 1)]]
    return [Part("body", [0, .1, 0], b, .026, ao=.07), *feet(.16, .13, "#6CA6D0")]


# --- 4 button beach ------------------------------------------------------------------------

@model
def crab():
    r = rgb("#EF6F55")
    b = [ell([0, .34, 0], (.5, .27, .34), lambda p: np.where(p[:, 1:2] < .26, rgb("#FBD9B8"), r), FELT), *[ell([x, .56 - abs(x) * .3, .05], (.05, .025, .05), "#D9503A", FELT, .01) for x in (-.24, 0, .24)], *smile(.27, .355, .08),
         *[y for s in (-1, 1) for y in (cap([s * .14, .5, .16], [s * .17, .72, .22], .04, .035, r, FELT, .02), ell([s * .17, .8, .24], .095, WHITE, FELT, .006), ell([s * .16, .8, .32], (.05, .065, .03), INK, GLOSS, .003), ell([s * .16 + .015, .825, .345], .014, WHITE, GLOSS, .001))]]
    ps = [Part("body", [0, .2, 0], b, .023, ao=.07), *legs3("#D9503A", .24, .66, .4, (.14, -.04, -.22))]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .42, .36, .18], [cap([s * .42, .36, .18], [s * .6, .42, .34], .07, .06, r, FELT, .02), ell([s * .62, .5, .42], (.17, .2, .13), r, FELT, .03), ell([s * .6, .64, .46], (.05, .14, .2), r, FELT, .005, cut=True)], .025, "body"))
    return ps


@model
def jelly():
    c = lambda p: rgb("#F5A6CF") * (.8 + .35 * np.clip(p[:, 1:2] - .3, 0, .6))
    b = [ell([0, .62, 0], (.4, .36, .4), c, GLOSS), ell([0, .3, 0], (.36, .24, .36), "#D97DB4", FELT, .03, cut=True), *[ell([.36 * np.sin(a), .47, .36 * np.cos(a)], (.12, .08, .12), "#FBD0E6", FELT, .03) for a in np.linspace(0, TAU, 10)[:-1]],
         *eyes(.14, .66, .355, .065, 1.25), *smile(.55, .41, .05), ell([.24, .58, .33], (.05, .035, .03), "#EF6FA8", FELT, .003), ell([-.24, .58, .33], (.05, .035, .03), "#EF6FA8", FELT, .003)]
    ps = [Part("body", [0, .5, 0], b, .024, ao=.06)]
    t = []
    for i, a in enumerate(np.linspace(0, TAU, 7)[:-1]):
        x, z = .2 * np.sin(a), .2 * np.cos(a)
        t += path([[x, .5, z], [x * 1.3 + .05, .33, z * 1.3], [x * 1.1 - .05, .17, z * 1.1], [x * 1.4, .02, z * 1.4]], .045, .025, ["#F9C3DE", "#C993DD"][i % 2], FELT, .01, 12)
    return ps + [Part("tail", [0, .5, 0], t, .022, "body")]


@model
def puffer():
    b = [ell([0, .5, 0], (.42, .4, .4), lambda p: np.where(p[:, 1:2] < .42, rgb("#FFF4DC"), rgb("#F2C14B")), FELT), *eyes(.18, .58, .35, .075, 1.1, True, .4, "#B9822B"), tor([0, .43, .41], .055, .025, "#EF8A6A", FELT, .01, rot(90))]
    for i in range(24):
        y = 1 - 2 * (i + .5) / 24; a = i * 2.4; q = np.array([np.sin(a) * np.sqrt(1 - y * y), y, np.cos(a) * np.sqrt(1 - y * y)])
        if q[2] > .62 and y > -.4: continue
        c = np.array([0, .5, 0]); b += [cap(c + q * .36, c + q * .56, .016, .013, "#D8DEE8", METAL, .003), ell(c + q * .57, .036, [CORAL, TEAL, WHITE][i % 3], GLOSS, .002)]
    ps = [Part("body", [0, .4, 0], b, .022, ao=.05), Part("tail", [0, .5, -.38], [ell([0, .5, -.52], (.04, .19, .14), "#EF9A3C", FELT)], .024, "body")]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .38, .48, .05], [ell([s * .5, .46, .02], (.13, .09, .035), "#EF9A3C", FELT, R=rot(0, 0, -s * 20))], .022, "body"))
    return ps


@model
def octopus():
    p1, p2 = rgb("#8E5FB8"), rgb("#C79BE0")
    spots = lambda p: np.where((np.sin(p[:, 0:1] * 13) * np.sin(p[:, 1:2] * 12) * np.sin(p[:, 2:3] * 13 + 1) > .42), p2, p1)
    b = [ell([0, 1.32, -.1], (.68, .66, .62), spots, FELT), ell([0, .78, 0], (.5, .36, .46), p1, FELT, .12), *eyes(.24, 1.08, .5, .115, 1.1, True, .9, "#4E2F70"), tor([0, .8, .5], .085, .035, "#E98FC0", FELT, .02, rot(90)),
         cyl([0, 1.93, -.12], .36, .12, "#2E3F66", KNIT, .01, R=rot(-6)), cyl([0, 2.05, -.13], .27, .16, "#F6F0DF", FELT, .03, R=rot(-6)), ell([0, 1.98, .2], (.1, .1, .04), SUN, METAL, .004), ell([0, 1.87, .22], (.3, .03, .16), "#1E2B49", GLOSS, .01)]
    ps = [Part("body", [0, .6, 0], b, .034, ao=.1)]
    for i in range(3):
        for s, n in SIDES:
            a = s * (.45 + i * .92); d = np.array([np.sin(a), 0, np.cos(a)]); e = np.array([d[2], 0, -d[0]]) * s
            pts = [d * .3 + [0, .6, 0], d * .72 + [0, .22, 0], d * 1.05 + e * .12 + [0, .12, 0], d * 1.25 + e * .3 + [0, .26, 0], d * 1.16 + e * .42 + [0, .42, 0]]
            sh = path(pts, .2, .07, p1, FELT, .04, 16)
            sh += [cyl(d * (.55 + k * .2) + [0, .1 + .22 * max(0, .75 - k) , 0] + e * .1 + d * .1, .065, .05, "#F7DCEB", GLOSS, .005, R=rot(0, np.degrees(a), 0) @ rot(75)) for k in range(3)]
            ps.append(Part(f"leg{i}_{n}", d * .3 + [0, .5, 0], sh, .033))
    return ps


# --- 5 sugar bakery -------------------------------------------------------------------------

@model
def gummy():
    g = lambda p: rgb("#6CC24A") * (.85 + .25 * np.clip(p[:, 1:2], 0, 1))
    b = [ell([0, .36, 0], (.29, .3, .25), g, GLOSS), ell([0, .34, .16], (.17, .19, .12), "#A6E07E", GLOSS, .03), ell([0, .78, .02], (.29, .26, .25), g, GLOSS, .05), ell([0, .71, .23], (.13, .1, .09), "#A6E07E", GLOSS, .02), ell([0, .75, .32], (.04, .03, .03), "#2F6B1E", GLOSS, .004), *eyes(.12, .84, .22, .05, 1.2),
         *[ell([s * .21, 1.0, 0], (.1, .1, .07), g, GLOSS, .02) for s in (-1, 1)]]
    ps = [Part("body", [0, .2, 0], b, .024, ao=.05)]
    for s, n in SIDES:
        ps += [Part("arm_" + n, [s * .26, .5, .02], [cap([s * .27, .5, .04], [s * .38, .36, .15], .1, .095, g, GLOSS, .02)], .024, "body"), Part("foot_" + n, [s * .15, .2, .05], [ell([s * .16, .12, .1], (.12, .12, .17), g, GLOSS)], .024)]
    return ps


@model
def donut():
    def dough(p):
        a = np.arctan2(p[:, 0], p[:, 1] - .52); r = np.hypot(p[:, 0], p[:, 1] - .52)
        ice = (p[:, 2] > -.02 + .05 * np.sin(a * 7)) & (np.abs(r - .32) < .155 + .025 * np.sin(a * 9 + 1))
        return np.where(ice[:, None], rgb("#F58CB4"), rgb("#D9A05F"))
    b = [tor([0, .52, 0], .32, .185, dough, FELT, .01, rot(90)), *eyes(.13, .8, .175, .062, 1.2, True, .3, "#B04A74")]
    rng = np.random.default_rng(4)
    for i in range(20):
        a = i * TAU / 20 + .1; r = .3 + rng.uniform(-.09, .09)
        if abs(a - TAU) < .5 or a < .5: continue
        c = np.array([r * np.sin(a), .52 + r * np.cos(a), .175 - abs(r - .32) * .35]); t = rng.uniform(0, 3); d = np.array([np.cos(t), np.sin(t), 0]) * .035
        b.append(cap(c - d, c + d, .015, .015, [SUN, WHITE, "#6CB8D9", "#8CC060"][i % 4], GLOSS, .002))
    return [Part("body", [0, .52, 0], b, .023, ao=.05)]


@model
def cupcake():
    cup = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 18 / TAU, 1) < .5), rgb("#6CC5C0"), rgb("#A8E2DC"))
    b = [cyl([0, .24, 0], .27, .4, cup, FELT, .02, r2=.38), tor([0, .5, 0], .27, .13, "#FFF0E2", FELT, .05), tor([0, .66, 0], .19, .12, "#FBD0DC", FELT, .05), ell([0, .8, 0], (.18, .14, .18), "#FFF0E2", FELT, .05), ell([0, .98, 0], .1, "#E0334C", GLOSS, .004), cap([0, 1.05, 0], [.06, 1.2, .02], .014, .012, "#5E7F3A", FELT, .005),
         *eyes(.12, .32, .345, .055, 1.2, False, .5, "#3E8F8A"), *smile(.2, .325, .05)]
    for i in range(12):
        a = i * 2.4; r = .33 - .013 * i; b.append(cap([r * np.sin(a), .55 + i * .022, r * np.cos(a)], [r * np.sin(a) + .04, .58 + i * .022, r * np.cos(a)], .017, .017, [SUN, CORAL, "#6CB8D9"][i % 3], GLOSS, .003))
    return [Part("body", [0, .1, 0], b, .023, ao=.06), *feet(.13, .11, "#D98A6C")]


@model
def gingerking():
    g, ic = rgb("#B9713A"), "#FFF8EC"
    b = [cap([0, .75, 0], [0, .98, 0], .42, .38, g, FELT), ell([0, .86, .32], (.24, .26, .1), g * 1.12, FELT, .06), *[ell([0, y, .43 - abs(y - .86) * .25], (.075, .075, .05), c, GLOSS, .004) for y, c in ((1.05, CORAL), (.86, "#6CC24A"), (.67, SUN))]]
    hd = [ell([0, 1.62, 0], (.52, .46, .34), g, FELT), *eyes(.19, 1.68, .3, .085, 1.15, True, .8, ic), *path([[-.2, 1.47, .31], [-.1, 1.4, .335], [0, 1.44, .34], [.1, 1.4, .335], [.2, 1.47, .31]], .022, .022, ic, GLOSS, .003, 18), ell([.33, 1.54, .25], (.07, .05, .04), "#EF8A7A", FELT, .004), ell([-.33, 1.54, .25], (.07, .05, .04), "#EF8A7A", FELT, .004),
          tor([0, 2.02, 0], .27, .055, SUN, METAL, .004)] + [cap([.27 * np.sin(a), 2.05, .27 * np.cos(a)], [.33 * np.sin(a), 2.33, .33 * np.cos(a)], .075, .02, SUN, METAL, .02) for a in np.linspace(0, TAU, 8)[:-1]] + [ell([.33 * np.sin(a), 2.35, .33 * np.cos(a)], .042, CORAL, GLOSS, .003) for a in np.linspace(0, TAU, 8)[:-1]]
    ps = [Part("body", [0, .5, 0], b, .034, ao=.1), Part("head", [0, 1.25, 0], hd, .03, "body")]
    zig = lambda c, d, r: path([np.array(c) + np.array(d) * [np.cos(a), np.sin(a), 0] + [0, .025 * (-1) ** i, 0] for i, a in enumerate(np.linspace(0, TAU, 13))], r, r, ic, GLOSS, .003, 30)
    for s, n in SIDES:
        ps.append(Part("arm_" + n, [s * .4, 1.1, 0], [cap([s * .42, 1.08, 0], [s * .78, .88, .12], .17, .19, g, FELT), *path([[s * .66, 1.12, .17], [s * .72, 1.0, .27], [s * .64, .86, .3], [s * .7, .76, .26]], .024, .024, ic, GLOSS, .003, 14)], .033, "body"))
        ps.append(Part("foot_" + n, [s * .2, .5, 0], [cap([s * .22, .48, 0], [s * .27, .2, .05], .2, .2, g, FELT), *path([[s * .1, .3, .2], [s * .2, .23, .26], [s * .3, .32, .25], [s * .42, .24, .18]], .024, .024, ic, GLOSS, .003, 14)], .033))
    return ps


# --- 6 pumpkin hollow ------------------------------------------------------------------------

@model
def bat():
    c = "#6A4C93"
    b = [bumpy(ell([0, .46, 0], (.27, .28, .25), c), .025, 16), *eyes(.11, .52, .22, .07, 1.15, True, .5, "#3B2856"), *[cap([s * .05, .39, .25], [s * .05, .31, .27], .022, .006, WHITE, GLOSS, .003) for s in (-1, 1)], ell([0, .45, .26], (.035, .025, .02), PINK, GLOSS, .003), *[cap([s * .08, .22, .05], [s * .09, .13, .1], .035, .025, "#3B2856", FELT, .01) for s in (-1, 1)]]
    ps = [Part("body", [0, .46, 0], b, .022, ao=.06)]
    for s, n in SIDES:
        ps.append(Part("ear_" + n, [s * .14, .68, 0], [cap([s * .15, .66, 0], [s * .24, .94, 0], .11, .015, c, FELT), cap([s * .155, .69, .055], [s * .23, .87, .03], .06, .012, "#E59ABF", FELT, .003)], .022, "body"))
        ps.append(Part("wing_" + n, [s * .18, .5, -.05], [ell([s * .5, .56, -.08], (.4, .25, .045), "#8A66B8", FELT), *[ell([s * x, y, -.08], (.13, .14, .2), c, FELT, .01, cut=True) for x, y in ((.3, .27), (.53, .25), (.76, .3))], *[cap([s * .2, .56, -.05], [s * x, y, -.05], .026, .014, "#4A3470", FELT, .01) for x, y in ((.42, .34), (.65, .36), (.9, .58))]], .023, "body"))
    return ps


@model
def ghost():
    w = lambda p: rgb("#F3F0FA") * (.82 + .18 * np.clip(p[:, 1:2] * 1.3, 0, 1))
    b = [cap([0, .4, 0], [0, .72, 0], .36, .33, w, FELT), *[ell([.32 * np.sin(a), .1, .32 * np.cos(a)], (.13, .17, .13), w, FELT, .05) for a in np.linspace(0, TAU, 8)[:-1]], ell([0, .02, 0], (.24, .2, .24), "#C9C2E0", FELT, .03, cut=True), ell([.13, .74, .3], (.06, .095, .04), INK, GLOSS, .003), ell([-.13, .74, .3], (.06, .095, .04), INK, GLOSS, .003), ell([.15, .78, .335], .02, WHITE, GLOSS, .001), ell([-.11, .78, .335], .02, WHITE, GLOSS, .001),
         ell([0, .56, .34], (.055, .075, .03), "#5A4A72", FELT, .003), ell([.22, .62, .29], (.055, .035, .03), "#F2A9C4", FELT, .003), ell([-.22, .62, .29], (.055, .035, .03), "#F2A9C4", FELT, .003), box([.2, .3, .335], (.09, .08, .015), "#F0A04B", KNIT, .004, rot(0, 20, 12), .015)]
    ps = [Part("body", [0, .3, 0], b, .026, ao=.05)]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .3, .6, .08], [cap([s * .32, .58, .08], [s * .5, .5, .22], .09, .07, w, FELT, .02)], .025, "body"))
    return ps


@model
def pumpkin():
    o = rgb("#EF8A34")
    b = [ell([.2 * np.sin(a), .42, .2 * np.cos(a)], (.27, .36, .27), lambda p: o * (.86 + .2 * np.clip(p[:, 1:2], 0, 1)), FELT, .012) for a in np.linspace(0, TAU, 9)[:-1]]
    b += [cap([0, .74, 0], [.07, .98, -.03], .075, .055, "#6F7F3A", FELT, .03), *path([[.06, .86, 0], [.22, .95, .08], [.26, .84, .16]], .02, .015, "#7FA04A", FELT, .01, 10), ell([-.18, .82, .06], (.15, .035, .1), "#7FA04A", FELT, .01, rot(0, 20, 18))]
    for s in (-1, 1): b.append(cap([s * .15 - .055, .5, .45], [s * .15 + .055, .5 , .45], .05, .05, "#4A2415", FELT, .004)); b.append(ell([s * .15, .5, .485], (.05, .042, .025), "#FFD75A", GLOSS, .003)); b.append(cap([s * .08, .575, .47], [s * .25, .64, .43], .025, .02, "#B9541F", FELT, .004))
    b += path([[-.2, .34, .43], [-.12, .27, .47], [-.05, .32, .475], [.05, .25, .48], [.12, .31, .47], [.2, .32, .43]], .026, .026, "#4A2415", FELT, .003, 20)
    return [Part("body", [0, .1, 0], b, .025, ao=.06), *feet(.17, .13, "#6F7F3A")]


@model
def scarecrow():
    cloth, hay, coat = rgb("#E3C893"), rgb("#F0C24E"), rgb("#7A5E92")
    patch = lambda p: np.where(((np.abs(p[:, 0:1] - .16) < .12) & (np.abs(p[:, 1:2] - .72) < .12)), rgb("#EF8A34"), np.where(((np.abs(p[:, 0:1] + .18) < .1) & (np.abs(p[:, 1:2] - 1.0) < .1)), rgb("#6CA36A"), coat))
    b = [cyl([0, .3, 0], .065, .6, "#8A5F3C", WOOD, .01), cyl([0, .85, 0], .42, .75, patch, FELT, .05, r2=.24), *[cap([.36 * np.sin(a), .5, .36 * np.cos(a)], [.45 * np.sin(a), .3, .45 * np.cos(a)], .045, .012, hay, FELT, .01) for a in np.linspace(0, TAU, 13)[:-1]], tor([0, .66, 0], .35, .035, "#8A5F3C", KNIT, .01), *[cyl([0, y, .33 - (y - .8) * .28], .045, .06, SUN, GLOSS, .004, R=rot(80)) for y in (.86, 1.02)]]
    hd = [ell([0, 1.55, .02], (.38, .36, .34), cloth, FELT), cyl([-.14, 1.6, .32], .085, .05, "#3B2A2A", GLOSS, .004, R=rot(85, 0, 0)), *[ell([.14 + d * .05, 1.6 + e * .05, .345], (.02, .02, .02), "#3B2A2A", GLOSS, .003) for d in (-1, 0, 1) for e in (-1, 0, 1) if abs(d) == abs(e)], *[cap([s * .06, 1.72, .34], [s * .25, 1.8, .28], .025, .02, "#8A5F3C", FELT, .003) for s in (-1, 1)],
          *path([[-.18, 1.42, .3], [0, 1.36, .345], [.18, 1.42, .3]], .013, .013, "#3B2A2A", FELT, .002, 14), *[cap([x, 1.355 + abs(x) * .22, .35 - abs(x) * .2], [x, 1.425 + abs(x) * .22, .35 - abs(x) * .2], .011, .011, "#3B2A2A", FELT, .002) for x in (-.12, -.04, .04, .12)],
          cap([0, 1.5, .34], [0, 1.47, .5], .05, .015, "#EF8A34", FELT, .004), ell([0, 1.8, 0], (.62, .05, .56), "#5B4332", FELT, .02), cap([0, 1.84, 0], [.1, 2.32, -.12], .3, .05, "#5B4332", FELT, .03), tor([0, 1.88, 0], .29, .045, "#EF8A34", KNIT, .01), *[cap([s * .25, 1.7, .1], [s * .42, 1.5, .14 + .05 * i], .035, .01, hay, FELT, .01) for s in (-1, 1) for i in range(3)]]
    ps = [Part("body", [0, .5, 0], b, .032, ao=.08), Part("head", [0, 1.28, 0], hd, .028, "body")]
    for s, n in SIDES:
        sh = [cap([s * .2, 1.12, 0], [s * .78, 1.1, .08], .13, .12, coat, FELT), *[cap([s * .82, 1.1, .08], [s * 1.02, 1.1 + .13 * np.sin(a), .08 + .13 * np.cos(a)], .04, .012, hay, FELT, .01) for a in np.linspace(0, TAU, 7)[:-1]]]
        if s < 0:  # the scythe
            sh += [cap([-.86, .35, .2], [-.86, 2.0, .1], .04, .035, "#8A5F3C", WOOD, .004), *path([[-.86, 1.95, .1], [-.62, 2.12, .2], [-.3, 2.06, .34], [-.08, 1.86, .44]], .06, .012, "#D8DEE8", METAL, .004, 16)]
        ps.append(Part("arm_" + n, [s * .22, 1.12, 0], sh, .03, "body"))
    return ps


# --- 7 clockwork toy box -----------------------------------------------------------------------

@model
def robot():
    c, d = "#7FB3C9", "#4C7A92"
    b = [box([0, .4, 0], (.29, .23, .22), c, METAL, .01, None, .05), box([0, .42, .22], (.17, .11, .02), "#F3E9CF", FELT, .004, None, .02), *[ell([x, .42, .25], .035, k, GLOSS, .003) for x, k in ((-.09, CORAL), (0, SUN), (.09, "#6CC24A"))]]
    hd = [box([0, .84, 0], (.26, .17, .2), c, METAL, .01, None, .06), box([0, .85, .2], (.2, .1, .02), "#24323E", GLOSS, .004, None, .03), *[ell([s * .09, .86, .225], (.045, .05, .02), "#FFE27A", GLOSS, .003) for s in (-1, 1)], cap([0, 1.0, 0], [0, 1.13, 0], .02, .015, d, METAL, .004), ell([0, 1.17, 0], .055, CORAL, GLOSS, .003), *[cyl([s * .28, .84, 0], .06, .06, d, METAL, .005, R=rot(0, 0, 90)) for s in (-1, 1)]]
    key = [cap([0, .45, -.22], [0, .45, -.36], .03, .03, SUN, METAL, .004), *[tor([s * .09, .45, -.4], .07, .028, SUN, METAL, .01, rot(90)) for s in (-1, 1)]]
    ps = [Part("body", [0, .2, 0], b, .023, ao=.06), Part("head", [0, .66, 0], hd, .023, "body"), Part("key", [0, .45, -.22], key, .02, "body")]
    for s, n in SIDES: ps += [Part("arm_" + n, [s * .3, .55, 0], [cap([s * .34, .54, 0], [s * .4, .32, .1], .055, .055, d, METAL, .01), tor([s * .41, .25, .14], .055, .025, d, METAL, .01, rot(0, 0, 90))], .022, "body"), Part("foot_" + n, [s * .14, .18, 0], [box([s * .14, .09, .04], (.11, .08, .16), d, METAL, .01, None, .03)], .023)]
    return ps


@model
def top():
    c = lambda p: np.select([p[:, 1:2] > .62, p[:, 1:2] > .5, p[:, 1:2] > .36], [rgb(CORAL), rgb(SUN), rgb("#4FA6D8")], rgb("#F6EFE0"))
    return [Part("body", [0, .1, 0], [cyl([0, .32, 0], .05, .44, c, WOOD, .02, r2=.42), ell([0, .54, 0], (.44, .17, .44), c, WOOD, .03), cap([0, .7, 0], [0, .96, 0], .05, .045, "#C98A4B", WOOD, .02), ell([0, 1.0, 0], .075, CORAL, GLOSS, .01), cap([0, .12, 0], [0, .02, 0], .035, .012, "#D8DEE8", METAL, .005)], .023, ao=.05),
            Part("face", [0, .5, 0], [*eyes(.13, .54, .41, .06, 1.2, True, .5, "#A8402F")], .016, ao=.02)]


@model
def jackbox():
    def star(p):
        q = np.where(np.abs(p[:, 0]) > .37, p[:, 2], p[:, 0]); y = p[:, 1] - .36; a = np.arctan2(q, y); r = np.hypot(q, y)
        edge = (np.abs(p[:, 1] - .36) > .27) | (np.abs(q) > .32)
        return np.where((edge)[:, None], rgb(SUN), np.where((r < .13 + .055 * np.cos(5 * a))[:, None], rgb("#FFF4DC"), rgb("#8A5FC0")))
    b = [box([0, .36, 0], (.38, .34, .38), star, FELT, .01, None, .04), cyl([.45, .34, 0], .035, .14, "#D8DEE8", METAL, .004, R=rot(0, 0, 90)), cap([.52, .34, 0], [.52, .5, .06], .025, .025, "#D8DEE8", METAL, .004), ell([.52, .54, .07], .055, CORAL, GLOSS, .004)]
    lid = [box([0, .74, -.02], (.4, .045, .4), "#6E47A3", FELT, .01, None, .03), ell([0, .8, .0], (.07, .05, .07), SUN, GLOSS, .01)]
    sp = [[.13 * np.cos(a), .66 + a * .026, .13 * np.sin(a)] for a in np.arange(0, 6.3 * 2.6, .55)]
    j = path(sp, .03, .03, "#C9D2DE", METAL, .004, 60)
    j += [ell([0, 1.28, .02], (.25, .24, .23), "#FBE3CC", FELT), *eyes(.09, 1.32, .225, .045, 1.3, False, .6, CORAL), ell([0, 1.26, .26], .055, CORAL, GLOSS, .003), *smile(1.14, .235, .1, "#C93F37", .018, .05), *[ell([.2 * np.sin(a), 1.06, .2 * np.cos(a)], (.09, .05, .09), [TEAL, SUN][i % 2], FELT, .02) for i, a in enumerate(np.linspace(0, TAU, 9)[:-1])]]
    for s, k in ((-1, CORAL), (1, TEAL)): j += [cap([s * .1, 1.44, 0], [s * .34, 1.62, 0], .13, .045, k, FELT, .03), ell([s * .37, 1.6, 0], .055, SUN, GLOSS, .004)]
    return [Part("body", [0, .02, 0], b, .024, ao=.06), Part("jack", [0, .6, 0], j, .022, ao=.05), Part("lid", [0, .72, -.4], lid, .024)]


@model
def nutcracker():
    red, blk, gold = "#C93B3B", "#2B2A38", SUN
    b = [cyl([0, .95, 0], .34, .62, red, WOOD, .03, r2=.4), cyl([0, .64, 0], .37, .1, "#F6EFE0", FELT, .01), box([0, .66, .37], (.08, .06, .03), gold, METAL, .004, None, .01), *[ell([s * .13, y, .385 + (y - .9) * .05], .04, gold, METAL, .003) for s in (-1, 1) for y in (.8, .95, 1.1)], *[cap([-.12, y, .39], [.12, y, .39], .018, .018, gold, METAL, .003) for y in (.8, .95, 1.1)]]
    hd = [cyl([0, 1.55, 0], .33, .5, "#F6CFA8", WOOD, .06), cyl([0, 2.08, 0], .33, .56, blk, FELT, .05, r2=.37), tor([0, 1.84, 0], .34, .04, gold, METAL, .004), ell([0, 1.83, .3], (.28, .035, .16), "#14141E", GLOSS, .01), ell([0, 2.1, .36], (.1, .13, .04), gold, METAL, .01), ell([0, 2.42, .1], (.1, .16, .1), CORAL, FELT, .02), *eyes(.13, 1.66, .31, .06, 1.15, True, .9, blk),
          ell([0, 1.56, .36], (.055, .06, .06), "#EFA98A", WOOD, .02), *[x for s in (-1, 1) for x in path([[0, 1.49, .36], [s * .13, 1.5, .37], [s * .25, 1.57, .32]], .045, .012, WHITE, FELT, .01, 10)], box([0, 1.38, .32], (.15, .065, .04), WHITE, GLOSS, .004, None, .01), *[box([x, 1.38, .365], (.006, .06, .01), blk, FELT, .001) for x in (-.1, -.05, 0, .05, .1)], ell([0, 1.24, .26], (.2, .15, .13), WHITE, FELT, .03), *[ell([s * .33, 1.55, 0], (.07, .2, .2), WHITE, FELT, .02) for s in (-1, 1)]]
    ps = [Part("body", [0, .6, 0], b, .032, ao=.08), Part("head", [0, 1.28, 0], hd, .028, "body")]
    for s, n in SIDES:
        a = [ell([s * .44, 1.2, 0], (.16, .09, .17), gold, METAL, .01), cap([s * .47, 1.12, 0], [s * .52, .74, .1], .11, .1, red, WOOD, .01), ell([s * .52, .66, .13], .1, "#F6EFE0", FELT, .01)]
        if s < 0: a += [cap([-.52, .66, .2], [-.52, .8, 1.15], .035, .012, "#D8DEE8", METAL, .004), tor([-.52, .67, .27], .09, .025, gold, METAL, .004, rot(80))]
        ps += [Part("arm_" + n, [s * .44, 1.18, 0], a, .03, "body"), Part("foot_" + n, [s * .17, .6, 0], [cyl([s * .17, .4, 0], .14, .44, "#F6EFE0", WOOD, .01), cyl([s * .17, .16, .02], .155, .26, blk, GLOSS, .03), ell([s * .17, .08, .12], (.15, .09, .22), blk, GLOSS, .03)], .032)]
    return ps


# --- 8 needle desert -------------------------------------------------------------------------------

@model
def snake():
    a, c, d = rgb("#E2A33A"), rgb("#B4532F"), rgb("#FFF0CF")
    pat = lambda p: np.where(p[:, 1:2] < .06, d, np.where((np.mod(p[:, 2:3] * 5 + np.abs(p[:, 0:1]) * 3, 1) < .38), c, a))
    pts = [[.0, .5, .3], [.02, .34, .12], [.16, .13, -.05], [.2, .12, -.25], [-.02, .12, -.38], [-.24, .12, -.5], [-.2, .11, -.72], [.02, .09, -.82], [.18, .07, -.95]]
    b = [*path(pts, .13, .035, pat, KNIT, .02, 26), ell([0, .6, .36], (.2, .15, .23), a, KNIT, .04), *eyes(.12, .67, .48, .05, 1.2, True, .4, "#8A3A1E"), *path([[0, .56, .58], [0, .54, .72], [.04, .56, .8]], .014, .008, "#E0334C", FELT, .003, 8), *path([[0, .54, .7], [-.04, .56, .79]], .01, .007, "#E0334C", FELT, .003, 4)]
    return [Part("body", [0, .05, 0], b, .022, ao=.06), Part("tail", [.18, .07, -.95], [ell([.2 + .02 * i, .09, -.98 - i * .07], .055 - i * .008, SUN, GLOSS, .01) for i in range(3)], .02, "body")]


@model
def cactus():
    g = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 12 / TAU, 1) < .22), rgb("#3F7F52"), rgb("#62A86A"))
    b = [cyl([0, .14, 0], .25, .28, "#D9764A", WOOD, .01, r2=.32), tor([0, .28, 0], .31, .045, "#EE9566", WOOD, .01), cap([0, .3, 0], [0, .82, 0], .26, .25, g, KNIT, .01), *eyes(.11, .72, .225, .058, 1.2, False, .5, "#2C5A3A"), *smile(.6, .255, .05), ell([.08, 1.08, 0], .06, SUN, FELT, .02), *[ell([.08 + .09 * np.sin(a), 1.08, .09 * np.cos(a)], (.065, .035, .065), "#F27BA5", FELT, .015) for a in np.linspace(0, TAU, 7)[:-1]]]
    for i in range(16):
        a = i * 2.4 + .8; y = .42 + (i % 8) * .075
        if np.cos(a) > .55 and .5 < y < .85: continue
        q = np.array([np.sin(a), .15, np.cos(a)]); c = np.array([0, y, 0]); b += [cap(c + q * .24, c + q * .37, .012, .008, "#E8EDF4", METAL, .002)]
        if i % 2: b.append(ell(c + q * .38, .03, [CORAL, SUN][i % 4 // 2], GLOSS, .002))
    ps = [Part("body", [0, .05, 0], b, .022, ao=.05)]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .24, .56, 0], [*path([[s * .22, .54 + s * .05, 0], [s * .42, .55 + s * .05, 0], [s * .45, .8 + s * .05, 0]], .1, .09, "#62A86A", KNIT, .02, 10)], .024, "body"))
    return ps


@model
def scorpion():
    c, d = "#8C4A6B", "#5E2F4C"
    b = [ell([0, .28, .08], (.34, .2, .3), c, FELT), ell([0, .27, -.22], (.27, .17, .2), stripes(c, d, 2, .12), FELT, .05), *eyes(.12, .4, .3, .058, 1.15, True, .8, d), *smile(.22, .375, .06)]
    tl = path([[0, .28, -.38], [0, .42, -.66], [0, .78, -.72], [0, 1.04, -.5], [0, 1.06, -.26]], .12, .08, stripes(c, d, 1, .17), FELT, .02, 14) + [cap([0, 1.05, -.24], [0, .92, -.02], .05, .008, "#E8EDF4", METAL, .01), tor([0, 1.05, -.24], .06, .02, SUN, METAL, .004, rot(60))]
    ps = [Part("body", [0, .15, 0], b, .023, ao=.06), Part("tail", [0, .28, -.38], tl, .024, "body"), *legs3(d, .22, .58, .3, (.08, -.1, -.28), .042)]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .3, .28, .26], [cap([s * .3, .28, .26], [s * .5, .32, .44], .06, .055, c, FELT, .02), ell([s * .5, .36, .6], (.13, .11, .18), c, FELT, .03), ell([s * .48, .38, .76], (.035, .16, .13), c, FELT, .004, cut=True)], .023, "body"))
    return ps


@model
def cobra():
    y, k = rgb("#F2CE4E"), rgb("#4A3426")
    ticks = lambda ax, w: (lambda p: np.where((np.mod(p[:, ax:ax + 1], w) < w * .14) & (np.abs(p[:, 0:1]) > .1), k, y))
    ang = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 34 / TAU, 1) < .18), k, y)
    b = [tor([0, .16, -.1], .62, .17, ang, FELT, .02), tor([.03, .44, -.12], .48, .16, ang, FELT, .02), tor([0, .7, -.12], .33, .15, ang, FELT, .02), *path([[.3, .78, -.1], [.05, .95, -.25], [0, 1.25, -.12], [0, 1.55, .08]], .2, .19, ticks(1, .13), FELT, .05, 12), cap([.6, .14, .1], [.86, .1, .42], .1, .09, y, FELT, .04), box([.92, .1, .5], (.11, .1, .06), "#C9D2DE", METAL, .004, rot(0, 40), .02)]
    def hood(p):
        t = (np.mod(p[:, 1:2], .13) < .02) & (np.abs(p[:, 0:1]) > .33)
        e = np.hypot(np.abs(p[:, 0:1]) - .27, p[:, 1:2] - 1.5)
        return np.where((e < .1) & (e > .05), rgb("#D9503A"), np.where(t, k, y))
    hd = [ell([0, 1.55, .04], (.58, .55, .12), hood, FELT), ell([0, 1.92, .2], (.27, .21, .32), y, FELT, .1), *eyes(.15, 2.0, .42, .07, 1.05, True, 1.0, "#A8402F"), *path([[0, 1.84, .5], [0, 1.8, .68], [.05, 1.83, .78]], .022, .01, "#E0334C", FELT, .003, 8), *path([[0, 1.81, .66], [-.05, 1.83, .77]], .016, .01, "#E0334C", FELT, .003, 4), *[cap([s * .09, 1.82, .47], [s * .09, 1.7, .5], .024, .006, WHITE, GLOSS, .003) for s in (-1, 1)]]
    return [Part("body", [0, .1, 0], b, .033, ao=.08), Part("head", [0, 1.25, -.05], hd, .029, "body", ao=.06)]


# --- 9 cloud castle ----------------------------------------------------------------------------------

@model
def crane():
    w, pat = "#FBF8F0", stripes("#E0685A", "#FBF8F0", 0, .19, .3)
    b = [cap([0, .42, .14], [0, .44, -.3], .19, .07, w, FELT), cap([0, .48, .2], [0, .82, .4], .075, .06, w, FELT, .05), ell([0, .88, .43], (.11, .1, .13), w, FELT, .03), ell([0, .97, .41], (.07, .035, .08), "#D9443A", FELT, .01), cap([0, .87, .54], [0, .8, .76], .035, .008, "#3A3A46", FELT, .006), *eyes(.075, .9, .5, .03, 1.2), cap([0, .5, -.28], [0, .74, -.56], .07, .012, "#5FA3C9", FELT, .03)]
    ps = [Part("body", [0, .42, 0], b, .021, ao=.05)]
    for s, n in SIDES: ps.append(Part("wing_" + n, [s * .12, .5, -.02], [ell([s * .45, .64, -.05], (.4, .035, .2), pat, FELT, R=rot(0, s * 14, s * 22)), ell([s * .3, .57, -.16], (.24, .03, .14), "#5FA3C9", FELT, .02, rot(0, s * 20, s * 20))], .021, "body"))
    return ps


@model
def storm():
    g = lambda p: rgb("#6E7FA6") * (.75 + .4 * np.clip(p[:, 1:2] - .2, 0, .7))
    b = [bumpy(ell([x, y, z], r, g), .02, 12) for x, y, z, r in ((0, .56, 0, .36), (.32, .47, -.02, .25), (-.32, .47, -.02, .25), (.16, .78, -.06, .23), (-.18, .74, -.04, .22), (0, .44, .14, .27))]
    b += eyes(.13, .55, .37, .065, 1.15, True, 1.0, "#33405E")
    bo = lambda x, z: [cap([x, .26, z], [x - .08, .12, z], .045, .04, SUN, GLOSS, .005), cap([x - .08, .13, z], [x + .06, .11, z], .038, .036, SUN, GLOSS, .005), cap([x + .06, .11, z], [x - .04, -.06, z], .036, .01, SUN, GLOSS, .005)]
    return [Part("body", [0, .4, 0], b, .026, ao=.05), Part("tail", [0, .3, 0], bo(.22, .02) + bo(-.18, .04) + bo(.02, .1), .02, "body")]


@model
def balloon():
    c = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 5 / TAU + .1, 1) < .5), rgb("#EF6A57"), rgb("#FFF1D6"))
    b = [ell([0, .94, 0], (.42, .44, .42), c, FELT), cap([0, .7, 0], [0, .5, 0], .3, .15, c, FELT, .06), tor([0, .46, 0], .15, .03, SUN, METAL, .004), *eyes(.15, .96, .38, .065, 1.2, True, .6, "#A8402F"), *smile(.8, .39, .07)]
    k = [cyl([0, .14, 0], .16, .2, stripes("#B9824B", "#D9A86C", 1, .08), WOOD, .01, r2=.19), tor([0, .24, 0], .18, .03, "#8A5F3C", WOOD, .01), *[cap([.15 * np.sin(a), .25, .15 * np.cos(a)], [.15 * np.sin(a), .47, .15 * np.cos(a)], .013, .013, "#8A5F3C", FELT, .003) for a in np.linspace(.8, TAU + .8, 5)[:-1]], ell([.0, .29, .02], (.11, .1, .11), "#2B2A38", GLOSS, .01), cap([.02, .38, .02], [.07, .47, .03], .016, .014, "#C9A66B", FELT, .003)]
    return [Part("body", [0, .5, 0], b, .025, ao=.05), Part("tail", [0, .48, 0], k, .02, "body")]


@model
def kite():
    q = [rgb("#E0483E"), rgb("#F3B23C"), rgb("#2FA6A0"), rgb("#8A5FC0")]
    def quad(p):
        i = (p[:, 0] > 0).astype(int) + 2 * (p[:, 1] > 1.0)
        o = np.array(q)[[2, 3, 1, 0]][i]; o[(np.abs(p[:, 0]) < .025) | (np.abs(p[:, 1] - 1.0) < .025)] = rgb("#FFF4DC"); return o
    b = [cap([0, 1.55, -.1], [0, .75, -.1], .26, .2, "#E0483E", FELT, .05), ell([0, 1.05, .08], (.2, .36, .14), stripes("#FFE3A3", "#F3B23C", 1, .13), FELT, .04), *[cap([0, 1.75 - i * .2, -.28], [0, 1.85 - i * .2, -.46], .075, .015, SUN, FELT, .02) for i in range(5)]]
    r = "#E0483E"
    hd = [ell([0, 1.82, .12], (.36, .31, .33), r, FELT), cap([0, 1.72, .36], [0, 1.68, .6], .22, .17, r, FELT, .08), *[ell([s * .09, 1.78, .75], (.045, .035, .03), "#8A2A24", FELT, .01) for s in (-1, 1)], *eyes(.19, 1.97, .36, .085, 1.1, True, 1.0, SUN), *[x for s in (-1, 1) for x in path([[s * .2, 2.05, .02], [s * .32, 2.3, -.1], [s * .28, 2.5, -.22]], .075, .02, SUN, GLOSS, .02, 10)], *[x for s in (-1, 1) for x in path([[s * .16, 1.68, .72], [s * .4, 1.6, .85], [s * .52, 1.72, .9]], .022, .01, SUN, FELT, .006, 10)], *[cap([s * .1, 1.56, .66], [s * .1, 1.47, .68], .028, .008, WHITE, GLOSS, .003) for s in (-1, 1)], *[cap([s * .28, 1.85, 0], [s * .6, 1.92 - i * .2, -.12], .09, .015, [SUN, "#2FA6A0"][i % 2], FELT, .02) for s in (-1, 1) for i in range(3)]]
    ps = [Part("body", [0, 1.0, 0], b, .032, ao=.07), Part("head", [0, 1.62, 0], hd, .028, "body")]
    for s, n in SIDES: ps.append(Part("wing_" + n, [s * .2, 1.2, -.12], [box([s * .62, 1.16, -.14], (.42, .42, .03), quad, FELT, .01, rot(0, 0, 45), .02), cap([s * .2, 1.16, -.1], [s * 1.18, 1.16, -.1], .028, .022, "#C98A4B", WOOD, .004), cap([s * .62, 1.72, -.1], [s * .62, .6, -.1], .022, .022, "#C98A4B", WOOD, .004)], .03, "body"))
    t = path([[0, .8, -.12], [.18, .5, -.3], [-.1, .3, -.6], [.12, .16, -.95], [-.08, .1, -1.3]], .12, .03, stripes("#E0483E", SUN, 2, .2), FELT, .02, 22)
    for i, (x, y, z) in enumerate(((.1, .42, -.42), (0, .24, -.76), (.03, .14, -1.1))): t += [ell([x + s * .13, y + .04, z], (.12, .07, .04), ["#2FA6A0", "#F6EFE0", "#8A5FC0"][i], FELT, .01, rot(0, 0, s * 22)) for s in (-1, 1)]
    return ps + [Part("tail", [0, .8, -.12], t, .03, "body")]


# --- 10 knitted stars ---------------------------------------------------------------------------------

@model
def alien():
    g = "#7ED0A8"
    b = [ell([0, .32, 0], (.25, .28, .22), g, FELT), ell([0, .3, .13], (.15, .17, .11), "#C9F0DA", FELT, .02), ell([0, .74, .02], (.35, .3, .29), g, FELT, .05), ell([0, .77, .22], (.18, .18, .13), WHITE, FELT, .005), ell([0, .77, .335], (.085, .1, .03), "#5B3FA0", GLOSS, .003), ell([0, .77, .355], (.045, .06, .02), INK, GLOSS, .002), ell([.03, .81, .372], .02, WHITE, GLOSS, .001), *smile(.53, .27, .06),
         *[x for s in (-1, 1) for x in (*path([[s * .14, .98, 0], [s * .2, 1.14, .04], [s * .3, 1.2, .08]], .028, .02, g, FELT, .01, 8), ell([s * .32, 1.21, .08], .065, "#F27BD0", GLOSS, .004))], *[ell([s * .24, .62, .2], (.05, .035, .03), "#F2A9C4", FELT, .003) for s in (-1, 1)]]
    ps = [Part("body", [0, .15, 0], b, .023, ao=.06), *feet(.12, .11, "#4FA382")]
    for s, n in SIDES: ps.append(Part("arm_" + n, [s * .22, .42, 0], [cap([s * .24, .42, .02], [s * .4, .32, .12], .065, .07, g, FELT, .02)], .023, "body"))
    return ps


@model
def ufo():
    m = lambda p: np.where((np.abs(p[:, 1:2] - .36) < .03), rgb("#8A5FC0"), rgb("#B9C3D8"))
    b = [ell([0, .38, 0], (.56, .15, .56), m, METAL), ell([0, .28, 0], (.3, .12, .3), "#7E8BA8", METAL, .03), ell([0, .52, 0], (.29, .3, .29), "#8FE0E6", GLOSS, .01), tor([0, .5, 0], .29, .035, SUN, METAL, .005), *eyes(.1, .63, .252, .055, 1.25), *smile(.55, .29, .045)]
    b += [ell([.47 * np.sin(a), .41, .47 * np.cos(a)], .055, [CORAL, SUN, "#6CC24A", "#F27BD0"][i % 4], GLOSS, .003) for i, a in enumerate(np.linspace(0, TAU, 9)[:-1])] + [cap([0, .8, 0], [0, .95, 0], .018, .014, "#7E8BA8", METAL, .004), ell([0, .98, 0], .05, CORAL, GLOSS, .003)]
    return [Part("body", [0, .35, 0], b, .024, ao=.05)]


@model
def comet():
    g = rgb("#FFD75A")
    b = [ell([0, .5, .1], .26, g, KNIT)] + [cap([.12 * np.sin(a), .5 + .12 * np.cos(a), .1], [.42 * np.sin(a), .5 + .42 * np.cos(a), .08], .16, .035, g, KNIT, .05) for a in np.linspace(0, TAU, 6)[:-1]]
    b += [*eyes(.1, .53, .34, .06, 1.25, False, .4, "#C9772B"), *smile(.42, .36, .06), *[ell([s * .2, .45, .3], (.05, .035, .03), "#F29A6A", FELT, .003) for s in (-1, 1)]]
    t = []
    for i, (x, y) in enumerate(((0, .5), (.16, .6), (-.16, .58), (.12, .38), (-.13, .4))): t += path([[x, y, -.05], [x * 1.2, y + .05, -.35], [x * .9, y, -.65], [x * 1.1, y + .06, -.95 + .1 * (i % 3)]], .09, .015, ["#EF6A57", "#F3A04B", "#F27BD0", "#8A5FC0", "#6CB8D9"][i], KNIT, .02, 12)
    return [Part("body", [0, .5, 0], b, .024, ao=.05), Part("tail", [0, .5, -.05], t, .023, "body")]


@model
def unraveler():
    a, d, th = rgb("#4B3F86"), rgb("#2B2350"), ["#EF6A57", SUN, TEAL, "#F27BD0", "#8CC060"]
    cl = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 9 / TAU + p[:, 1:2] * .4, 1) < .5), a, a * .82)
    b = [cyl([0, .78, 0], .62, 1.2, cl, KNIT, .06, r2=.26), tor([0, 1.32, 0], .27, .07, SUN, KNIT, .02), ell([0, 1.24, .3], (.09, .09, .05), CORAL, GLOSS, .004)]
    for i, q in enumerate(np.linspace(0, TAU, 15)[:-1]):
        s, c = np.sin(q), np.cos(q); b += path([[.6 * s, .26, .6 * c], [.72 * s, .12, .72 * c], [.82 * s + .12 * c, .05, .82 * c - .12 * s], [.98 * s + .1 * c, .05, .98 * c]], .045, .025, th[i % 5], KNIT, .01, 10)
    hd = [ell([0, 1.66, 0], (.42, .43, .4), cl, KNIT), cap([0, 1.9, -.1], [0, 2.25, -.42], .27, .05, a, KNIT, .08), ell([0, 1.62, .27], (.28, .29, .22), "#120E26", FELT, .02, cut=True), ell([0, 2.27, -.46], .08, SUN, GLOSS, .01)]
    ps = [Part("body", [0, .3, 0], b, .034, ao=.08), Part("head", [0, 1.36, 0], hd, .028, "body")]
    ps.append(Part("face", [0, 1.62, 0], [ell([0, 1.62, .08], (.31, .33, .14), "#120E26", FELT, .01), *[ell([s * .12, 1.68, .27], (.065, .085, .035), "#FFE27A", GLOSS, .003) for s in (-1, 1)], *[cap([s * .05, 1.77, .3], [s * .22, 1.85, .25], .022, .016, "#EF6A57", FELT, .003) for s in (-1, 1)], *path([[-.12, 1.5, .26], [-.05, 1.46, .28], [.03, 1.5, .285], [.12, 1.45, .26]], .016, .016, "#EF6A57", FELT, .003, 14)], .02, "head", ao=.02))
    halo = [tor([0, 1.75, -.42], .82, .035, CORAL, KNIT, .005, rot(90)), *[ell([.82 * np.sin(q), 1.75 + .82 * np.cos(q), -.42], .13, th[i % 5], KNIT, .01) for i, q in enumerate(np.linspace(-1.9, 1.9, 5))]]
    ps.append(Part("tail", [0, 1.75, -.42], halo, .03, "body"))
    for s, n in SIDES:
        h = [cap([s * .26, 1.14, .05], [s * .66, .92, .3], .13, .16, cl, KNIT), ell([s * .72, .9, .38], (.11, .1, .11), "#C9BFE6", FELT, .01)]
        if s < 0: h += [cap([-.74, .2, .42], [-.74, 1.95, .38], .035, .035, "#C9D2DE", METAL, .004), *path([[-.74, 1.9, .38], [-.72, 2.12, .4], [-.56, 2.16, .46], [-.5, 2.0, .5]], .036, .012, "#C9D2DE", METAL, .004, 12), ell([-.74, .2, .42], .07, CORAL, GLOSS, .004)]
        else: h += [ell([.76, 1.08, .44], .17, CORAL, KNIT, .01), *path([[.76, .95, .5], [.7, .6, .6], [.86, .3, .55], [.74, .06, .62]], .022, .02, CORAL, KNIT, .004, 14)]
        ps.append(Part("arm_" + n, [s * .28, 1.14, .05], h, .03, "body"))
    return ps


# --- friends: about two thirds of Mochi, big heads -----------------------------------------------------

def pal(col, light, ear, hw=.3, cheeks=BLUSH, mat=FELT, body=None, eye=.058, nose=None, muzzle=True, face=None, foot=None):
    b = body or [ell([0, .24, 0], (.21, .22, .19), belly(col, light, .34, .13, .06), mat)]
    hd = [ell([0, .6, .02], (hw, .26, .26), face or col, mat), *eyes(hw * .42, .62, .245, eye, 1.25), *[ell([s * hw * .68, .54, .2], (.05, .032, .03), cheeks, FELT, .003) for s in (-1, 1)]]
    if muzzle: hd += [ell([0, .53, .23], (.11, .075, .07), light, mat, .02), ell([0, .565, .3], (.035, .025, .02), nose or INK, GLOSS, .003), *smile(.5, .3, .035, INK, .008, .02)]
    ps = [Part("body", [0, .15, 0], b, .021, ao=.05), Part("head", [0, .4, 0], hd + ear.get("on", []), .021, "body")]
    for s, n in SIDES:
        if "f" in ear: ps.append(Part("ear_" + n, ear["at"](s), ear["f"](s), .019, "head"))
        ps.append(Part("foot_" + n, [s * .1, .12, .03], [ell([s * .1, .055, .06], (.075, .055, .1), foot or col, mat)], .019))
    return ps


@model
def chick():
    y = "#FFD95A"
    p = pal(y, "#FFF0B0", {"on": [*[cap([.03 * s, .84, 0], [.07 * s, .96, .02], .035, .012, "#F5B93C", FELT, .01) for s in (-1, 0, 1)], cap([0, .57, .26], [0, .55, .37], .055, .012, "#F0893C", FELT, .005)]}, muzzle=False, foot="#F0893C")
    return p + [Part("arm_" + n, [s * .19, .3, 0], [ell([s * .24, .25, 0], (.06, .12, .1), "#F5C63C", FELT, R=rot(0, 0, s * 20))], .019, "body") for s, n in SIDES]


@model
def mouse():
    g = "#A9A6B8"
    p = pal(g, "#F3EEF2", {"at": lambda s: [s * .2, .76, 0], "f": lambda s: [ell([s * .27, .87, -.02], (.17, .17, .05), g, FELT), ell([s * .27, .87, .03], (.115, .115, .03), "#F2B3BE", FELT, .003)]}, nose=PINK, foot="#F2B3BE")
    return p + [Part("tail", [0, .14, -.16], path([[0, .14, -.16], [.1, .12, -.32], [.0, .16, -.46], [.12, .26, -.54]], .025, .014, "#F2B3BE", FELT, .01, 14), .018, "body")]


@model
def seal():
    c = lambda p: np.where((np.sin(p[:, 0:1] * 19) * np.sin(p[:, 1:2] * 17 + 1) * np.sin(p[:, 2:3] * 19) > .45), rgb("#9FB4C9"), rgb("#D5E3EE"))
    b = [cap([0, .26, .05], [0, .13, -.4], .22, .08, c, FELT), ell([0, .24, .14], (.16, .18, .11), "#F7FBFE", FELT, .03)]
    p = pal(c, "#F7FBFE", {}, body=b, eye=.07)[:2]
    for s, n in SIDES: p += [Part("arm_" + n, [s * .17, .16, .08], [ell([s * .28, .07, .1], (.15, .04, .085), "#B4C8DA", FELT, R=rot(0, 0, -s * 14))], .019, "body")]
    return p + [Part("tail", [0, .12, -.4], [ell([s * .09, .1, -.52], (.09, .03, .13), "#B4C8DA", FELT, .02, rot(0, s * 28)) for s in (-1, 1)], .019, "body")]


@model
def turtle():
    def sh(p):
        a = np.sin(p[:, 0:1] * 15) * np.sin(p[:, 2:3] * 15 + 1)
        return np.where(np.abs(a) < .16, rgb("#E8D9A0"), rgb("#4F9A6E"))
    g = "#A7D08C"
    b = [ell([0, .2, -.06], (.3, .13, .32), "#E8D9A0", FELT), ell([0, .26, -.08], (.31, .24, .32), sh, KNIT, .01)]
    hd = [ell([0, .46, .28], (.22, .2, .2), g, FELT), *eyes(.1, .49, .445, .052, 1.25), *smile(.39, .475, .045, INK, .009, .02), *[ell([s * .15, .42, .42], (.04, .028, .025), BLUSH, FELT, .003) for s in (-1, 1)]]
    ps = [Part("body", [0, .1, 0], b, .021, ao=.05), Part("head", [0, .3, .18], hd, .02, "body")]
    for s, n in SIDES: ps += [Part("foot_" + n, [s * .2, .12, .14], [ell([s * .23, .06, .16], (.09, .06, .11), g, FELT)], .019), Part("hind_" + n, [s * .2, .12, -.26], [ell([s * .22, .055, -.28], (.085, .055, .1), g, FELT)], .019)]
    return ps


@model
def piglet():
    k = "#F7B3BE"
    p = pal(k, "#FBD3D9", {"at": lambda s: [s * .17, .8, .02], "f": lambda s: [cap([s * .17, .8, .02], [s * .25, .93, .1], .085, .02, "#EE93A3", FELT)], "on": [ell([0, .54, .26], (.105, .08, .07), "#EE93A3", FELT, .01), *[ell([s * .035, .545, .33], (.016, .025, .01), "#B9566A", FELT, .002) for s in (-1, 1)]]}, muzzle=False, cheeks="#F08A9C", foot="#EE93A3")
    return p + [Part("tail", [0, .24, -.18], path([[0, .24, -.17], [.05, .28, -.24], [0, .33, -.27], [-.04, .28, -.3], [.02, .25, -.34]], .02, .014, "#EE93A3", FELT, .006, 14), .016, "body")]


@model
def owl():
    c, l = "#9A6E4B", "#F2DEBB"
    sc = lambda p: np.where(((p[:, 2:3] > .05) & (np.abs(p[:, 0:1]) < .15)), np.where(np.mod(p[:, 1:2] * 14 + np.abs(np.sin(p[:, 0:1] * 22)), 1) < .35, rgb("#C99C6B"), rgb(l)), rgb(c))
    hd = [ell([0, .58, .02], (.29, .24, .24), c, FELT), *[ell([s * .11, .6, .18], (.125, .125, .075), l, FELT, .006) for s in (-1, 1)], *[y for s in (-1, 1) for y in (ell([s * .105, .6, .25], (.06, .068, .025), INK, GLOSS, .003), ell([s * .105 + .02, .625, .272], .018, WHITE, GLOSS, .001))], cap([0, .55, .26], [0, .49, .31], .035, .01, "#F0A03C", FELT, .005)]
    ps = [Part("body", [0, .15, 0], [ell([0, .25, 0], (.23, .24, .2), sc, FELT)], .021, ao=.05), Part("head", [0, .4, 0], hd, .021, "body")]
    for s, n in SIDES: ps += [Part("ear_" + n, [s * .18, .76, 0], [cap([s * .17, .74, .02], [s * .27, .93, .0], .07, .012, "#7A5236", FELT)], .019, "head"), Part("arm_" + n, [s * .2, .34, 0], [ell([s * .25, .25, -.02], (.055, .17, .12), "#7A5236", FELT, R=rot(0, 0, s * 12))], .019, "body"), Part("foot_" + n, [s * .09, .08, .05], [ell([s * .09, .035, .08], (.06, .035, .08), "#F0A03C", FELT)], .018)]
    return ps


@model
def pup():
    c, d = "#F3E3C6", "#A8683E"
    fc = lambda p: np.where(((p[:, 0:1] > .04) & (p[:, 1:2] > .56)), rgb(d), rgb(c))
    p = pal(c, "#FFF8EA", {"at": lambda s: [s * .24, .76, 0], "f": lambda s: [cap([s * .25, .75, .0], [s * .36, .52, .04], .075, .09, d, FELT)], "on": []}, face=fc)
    return p + [Part("tail", [0, .28, -.17], [cap([0, .28, -.16], [0, .44, -.28], .055, .035, d, FELT)], .018, "body"), Part("collar", [0, .4, 0], [tor([0, .39, .01], .17, .035, CORAL, KNIT, .005), ell([0, .35, .19], .04, SUN, METAL, .003)], .018, "body")]


@model
def fennec():
    c = "#F2C185"
    p = pal(c, "#FFF3DF", {"at": lambda s: [s * .17, .76, 0], "f": lambda s: [cap([s * .18, .78, 0], [s * .38, 1.12, -.02], .15, .025, c, FELT), cap([s * .19, .82, .06], [s * .355, 1.06, .03], .09, .015, "#F6CFC4", FELT, .003)]})
    return p + [Part("tail", [0, .2, -.16], [*path([[0, .2, -.16], [.06, .24, -.34], [.03, .4, -.46]], .07, .1, c, FELT, .02, 10), ell([.03, .46, -.48], (.08, .09, .08), "#7A5236", FELT, .03)], .019, "body")]


@model
def dragonet():
    c, l = "#6CC5B0", "#FFE9A8"
    b = [ell([0, .25, 0], (.22, .23, .2), lambda p: np.where((p[:, 2:3] > .06) & (np.abs(p[:, 0:1]) < .13), np.where(np.mod(p[:, 1:2], .08) < .016, rgb("#E8C46A"), rgb(l)), rgb(c)), FELT)]
    p = pal(c, "#C7EFE2", {"on": [*[cap([s * .12, .8, 0], [s * .19, .96, -.05], .045, .012, SUN, GLOSS, .01) for s in (-1, 1)], *[cap([0, .85 - i * .1, -.1 - i * .07], [0, .95 - i * .11, -.17 - i * .09], .05, .01, "#F0A03C", FELT, .01) for i in range(3)]]}, body=b, nose="#2F7F70")
    for s, n in SIDES: p.append(Part("wing_" + n, [s * .1, .36, -.14], [ell([s * .32, .48, -.16], (.22, .15, .03), "#F0A03C", FELT, R=rot(0, 0, s * 30)), *[ell([s * x, .3 + i * .1, -.16], (.07, .07, .1), "#F0A03C", FELT, .01, cut=True) for i, x in enumerate((.3, .47))]], .019, "body"))
    return p + [Part("tail", [0, .16, -.17], [*path([[0, .16, -.16], [.08, .1, -.36], [.0, .14, -.52]], .075, .025, c, FELT, .02, 10), cap([0, .14, -.52], [-.02, .22, -.62], .06, .01, "#F0A03C", FELT, .01)], .019, "body")]


@model
def starfox():
    c = "#7C6BC9"
    st = lambda p: np.where((np.sin(p[:, 0:1] * 31 + 1) * np.sin(p[:, 1:2] * 29) * np.sin(p[:, 2:3] * 33 + 2) > .72), rgb("#FFE9A8"), rgb(c))
    p = pal(st, "#EDE6FF", {"at": lambda s: [s * .18, .77, 0], "f": lambda s: [cap([s * .18, .77, 0], [s * .27, 1.02, 0], .115, .02, c, FELT), cap([s * .185, .8, .05], [s * .255, .96, .025], .065, .012, "#F27BD0", FELT, .003)], "on": [ell([.06 * np.sin(a), .77 + .06 * np.cos(a), .225], (.02, .03, .02), "#FFE27A", GLOSS, .01, rot(0, 0, -np.degrees(a))) for a in np.linspace(0, TAU, 6)[:-1]]}, cheeks="#F2A9DC")
    t = path([[0, .2, -.16], [.08, .22, -.36], [.05, .42, -.5], [0, .56, -.46]], .07, .11, st, FELT, .02, 12)
    return p + [Part("tail", [0, .2, -.16], t + [ell([0, .64, -.44], (.08, .09, .08), "#FFE9A8", FELT, .03)], .02, "body")]


# --- things that fly ----------------------------------------------------------------------------------------

@model
def ball(): return [Part("ball", [0, 0, 0], [ell([0, 0, 0], .17, WHITE, GLOSS)], .024, ao=.02)]
@model
def snowball(): return [Part("ball", [0, 0, 0], [bumpy(ell([0, 0, 0], .17, "#F4F8FC"), .02, 26)], .022, ao=.02)]
@model
def candy():
    c = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 1:2]) * 5 / TAU + np.hypot(p[:, 0:1], p[:, 1:2]) * 3, 1) < .5), rgb("#E0483E"), rgb("#FFF8F0"))
    return [Part("ball", [0, 0, 0], [ell([0, 0, 0], (.17, .17, .12), c, GLOSS), *[cap([s * .15, 0, 0], [s * .29, 0, 0], .02, .1, "#F9C3DE", FELT, .01) for s in (-1, 1)]], .02, ao=.02)]


@model
def bow(): return [Part("bow", [0, 0, 0], [*[ell([s * .11, 0, 0], (.12, .08, .04), CORAL, KNIT, .01, rot(0, 0, s * 18)) for s in (-1, 1)], ell([0, 0, .02], .045, SUN, GLOSS, .005)], .018, ao=.03)]


# --- the daily dungeons ---------------------------------------------------------------------------

def cookie_at(c, r, k=.01, R=None, seed=1):
    c = np.array(c, float); R = np.eye(3) if R is None else R; q = np.random.default_rng(seed)
    chips = [ell(c + R @ np.array([r * .68 * d * np.cos(a), r * .2, r * .68 * d * np.sin(a)]), r * .13, "#5A3420", GLOSS, .003) for a, d in zip(np.linspace(0, TAU, 7)[:-1] + q.uniform(-.3, .3, 6), q.uniform(.35, 1, 6))]
    return [bumpy(ell(c, (r, r * .26, r), "#D9A05B", FELT, k, R), r * .05, 16), *chips]


@model
def cookie(): return [Part("cookie", [0, 0, 0], cookie_at([0, .2, 0], .34, .01, rot(62, 0, -14)), .022, ao=.03)]


@model
def goldpom():
    g = lambda p: rgb("#F7C437") * (.9 + .22 * np.sin(p[:, 0:1] * 31) * np.sin(p[:, 1:2] * 29) * np.sin(p[:, 2:3] * 33))
    b = [bumpy(ell([0, .44, 0], (.36, .35, .35), g), .035, 13), *eyes(.13, .5, .335, .07, 1.3), *smile(.38, .36, .05), *[ell([s * .22, .41, .29], (.055, .035, .03), "#F08A6B", FELT, .004) for s in (-1, 1)]]
    crown = [cyl([0, .8, 0], .17, .09, "#EF6A57", KNIT, .01), *[cap([.16 * np.sin(a), .83, .16 * np.cos(a)], [.19 * np.sin(a), .96, .19 * np.cos(a)], .035, .02, "#EF6A57", KNIT, .01) for a in np.linspace(0, TAU, 6)[:-1]], *[ell([.19 * np.sin(a), .98, .19 * np.cos(a)], .035, "#FFF4DC", GLOSS, .003) for a in np.linspace(0, TAU, 6)[:-1]]]
    return [Part("body", [0, .1, 0], b + crown, .022, ao=.05), *[Part("foot_" + n, [s * .13, .12, .05], [ell([s * .13, .06, .08], (.085, .06, .12), "#D98A2C", FELT)], .02) for s, n in SIDES]]


@model
def ant():
    d, l = "#8C4A34", "#A9604A"
    b = [ell([0, .34, -.36], (.24, .22, .29), stripes(d, "#743A28", 2, .16), FELT), ell([0, .3, 0], (.13, .13, .15), l, FELT, .04), ell([0, .42, .28], (.22, .2, .19), l, FELT, .04), *eyes(.1, .46, .43, .062, 1.3), *smile(.35, .465, .05), ell([.16, .38, .4], (.04, .028, .025), BLUSH, FELT, .003), ell([-.16, .38, .4], (.04, .028, .025), BLUSH, FELT, .003)]
    for s in (-1, 1): b += [*path([[s * .08, .58, .3], [s * .13, .76, .34], [s * .2, .8, .44]], .02, .018, d, FELT, .01, 7), ell([s * .2, .8, .45], .035, d, FELT, .005)]
    ps = [Part("body", [0, .25, 0], b, .021, ao=.06)]
    for i, (z, o) in enumerate(((.12, .2), (0, 0), (-.12, -.2))):
        for s, n in SIDES: ps.append(Part(f"leg{i}_{n}", [s * .1, .28, z], path([[s * .1, .28, z], [s * .28, .36, z + o * .5], [s * .4, .03, z + o]], .032, .028, d, FELT, .01, 9), .02))
    return ps + [Part("load", [0, .62, -.1], cookie_at([0, .7, -.16], .27, .01, rot(10, 0, 8)), .022, "body", ao=.03)]


@model
def mimic():
    w = lambda p: np.where((np.mod(p[:, 1:2] * 5.2, 1) < .07), rgb("#6E3F22"), rgb("#A8683A") * (.93 + .1 * np.sin(p[:, 0:1] * 23 + 4 * np.sin(p[:, 1:2] * 9))))
    G = "#F0B93C"
    b = [box([0, .38, 0], (.78, .34, .52), w, WOOD, .01, None, .05), *[box([s * .55, .38, 0], (.09, .355, .545), G, METAL, .004, None, .03) for s in (-1, 1)], box([0, .7, 0], (.68, .1, .43), "#4A1F2B", FELT, .004, None, .02, cut=True),
         *[cap([x, .7, .47], [x, .86 - .04 * (i % 2), .46], .065, .012, "#FFF6E2", GLOSS, .006) for i, x in enumerate(np.linspace(-.62, .62, 9))],
         *[ell([s * .42, .06, .3], (.17, .08, .2), "#8A5230", FELT, .02) for s in (-1, 1)]]
    b += [ell([x, .62 + .05 * ((i * 7) % 3), z], (.13, .05, .13), k, GLOSS, .003, rot(20 * ((i % 3) - 1), 0, 15 * ((i % 2) * 2 - 1))) for i, (x, z, k) in enumerate(((-.45, -.1, SUN), (-.2, .1, CORAL), (.08, -.12, TEAL), (.33, .08, SUN), (.52, -.14, "#B682C9"), (-.05, .2, SUN), (.2, -.25, CORAL)))]
    def lidc(p): return np.where((np.abs(np.abs(p[:, 0:1]) - .55) < .1), rgb(G), w(p))
    lid = [cap([-.68, .82, -.02], [.68, .82, -.02], .46, .46, lidc, WOOD), box([0, .42, -.02], (1.2, .37, .8), "#4A1F2B", FELT, .004, None, .01, cut=True), box([0, .84, -.02], (.8, .06, .5), G, METAL, .01, None, .02),
           *[cap([x, .82, .44], [x, .64 + .03 * (i % 2), .46], .06, .012, "#FFF6E2", GLOSS, .006) for i, x in enumerate(np.linspace(-.55, .55, 8))],
           *[y for s in (-1, 1) for y in (ell([s * .27, 1.12, .33], (.17, .18, .12), "#FFF9EA", FELT, .01), ell([s * .24, 1.11, .44], (.08, .1, .04), INK, GLOSS, .003), ell([s * .24 + .03, 1.15, .475], .025, WHITE, GLOSS, .001), cap([s * .1, 1.24, .42], [s * .42, 1.37, .34], .05, .04, "#6E3F22", FELT, .01))]]
    tongue = [*path([[0, .7, .1], [0, .84, .5], [.03, .68, .8], [.05, .42, .92]], .19, .15, "#EF6A7D", FELT, .02, 14), cap([0, .86, .42], [.03, .72, .84], .02, .02, "#C9485E", FELT, .005)]
    lock = [ell([0, .6, .55], (.14, .16, .05), G, METAL, .01), ell([0, .62, .6], .035, INK, GLOSS, .003), cap([0, .6, .6], [0, .53, .595], .02, .028, INK, GLOSS, .003)]
    return [Part("body", [0, .02, 0], b + lock, .027, ao=.07), Part("lid", [0, .78, -.46], lid, .027, "body", ao=.05), Part("tongue", [0, .7, .1], tongue, .024, "body")]


@model
def star():
    return [Part("star", [0, .42, 0], [*star5([0, .42, 0], .34, .135, "#FFD75A", KNIT, k=.07), *[ell([s * .085, .46, .125], (.03, .042, .02), INK, GLOSS, .002) for s in (-1, 1)], *[ell([s * .085 + .01, .475, .143], .01, WHITE, GLOSS, .001) for s in (-1, 1)], *smile(.375, .135, .035), *[ell([s * .15, .4, .105], (.035, .022, .02), "#F08A6B", FELT, .003) for s in (-1, 1)]], .021, ao=.03)]


@model
def picnic():
    def wv(p):
        a = np.arctan2(p[:, 0], p[:, 2]); return rgb("#D9A765") * (.8 + .2 * np.sign(np.sin(a * 16) * np.sin(p[:, 1] * 40)))[:, None]
    gg = lambda p: np.where((np.mod(p[:, 0:1] * 4.5, 1) < .5) ^ (np.mod(p[:, 2:3] * 4.5, 1) < .5), rgb("#E8604F"), rgb("#FFF4E2"))
    s = [cyl([0, .3, 0], .62, .56, wv, WOOD, .01, None, .06, .76), tor([0, .6, 0], .75, .06, "#B5793A", WOOD, .01), cyl([0, .56, 0], .66, .24, "#FFF4E2", FELT, .004, cut=True),
         *[ell([.76 * np.sin(a), .5, .76 * np.cos(a)], (.2, .19, .09), gg, FELT, .05, rot(0, np.degrees(a), 0)) for a in np.linspace(0, TAU, 10)[:-1]]]
    return [Part("prop", [0, 0, 0], s, .032, ao=.08)]


@model
def skein():
    def yarnc(c): return lambda p: rgb(c) * (.86 + .16 * np.sin(p[:, 0:1] * 30 + p[:, 1:2] * 44))
    return one([ell([0, .42, 0], (.46, .43, .46), yarnc("#EF7A62"), KNIT), ell([.56, .27, .16], (.29, .27, .29), yarnc("#4FB0A6"), KNIT, .01), ell([-.46, .23, .3], (.25, .23, .25), yarnc("#F3C667"), KNIT, .01), ell([.1, .98, -.02], (.3, .28, .3), yarnc("#B682C9"), KNIT, .02),
                *path([[-.4, .12, .5], [-.1, .05, .7], [.3, .05, .6], [.6, .05, .75]], .035, .03, "#F3C667", KNIT, .01, 12)])


@model
def stack():
    b = []
    y = .07
    for i, (r, k) in enumerate(((.42, SUN), (.36, CORAL), (.39, TEAL), (.3, "#F6EFE0"), (.33, "#B682C9"), (.24, SUN))):
        x, z = .07 * np.sin(i * 2.4), .06 * np.cos(i * 1.7)
        b += [cyl([x, y, z], r, .12, k, GLOSS, .004, rd=.04), tor([x, y + .05, z], r * .8, .03, k, GLOSS, .01)]
        y += .135
    b += [cyl([.02 + sx * .07, y - .06, .02 + sz * .07], .028, .1, INK, GLOSS, .002) for sx in (-1, 1) for sz in (-1, 1)]
    return one(b + [cyl([.55, .08, .2], .24, .1, "#EF8A78", GLOSS, .004, rot(14, 0, 10), .04), cyl([-.5, .07, .28], .2, .1, "#F6EFE0", GLOSS, .004, rot(-10, 0, 8), .04)], .028)


# --- props ------------------------------------------------------------------------------------------

def one(sh, h=.034, ao=.09): return [Part("prop", [0, 0, 0], sh, h, ao=ao)]
def star5(c, R, r, col, mat, y=1.0, k=.05, R3=None):
    c = np.array(c, float); R3 = np.eye(3) if R3 is None else R3
    return [cap(c, c + R3 @ np.array([R * np.sin(a), R * np.cos(a), 0]), r, r * .35, col, mat, k) for a in np.linspace(0, TAU, 6)[:-1]]


@model
def palm():
    t = path([[0, 0, 0], [.08, .6, 0], [.05, 1.2, 0], [-.08, 1.75, 0]], .15, .1, stripes("#B98A5A", "#D6AC78", 1, .2), WOOD, .01, 14)
    for a in np.linspace(0, TAU, 8)[:-1]:
        s, c = np.sin(a), np.cos(a); t += path([[-.08, 1.76, 0], [-.08 + s * .45, 1.95, c * .45], [-.08 + s * .85, 1.66, c * .85]], .11, .03, "#5FAE6C" if int(a * 3) % 2 else "#7CC482", FELT, .02, 8)
    return one(t + [ell([-.08 + .12 * np.sin(a), 1.68, .12 * np.cos(a)], .095, "#7A5236", FELT, .01) for a in (0, 2.1, 4.2)])


@model
def parasol():
    c = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3] + .05) * 4 / TAU, 1) < .5), rgb("#EF6A57"), rgb("#FFF4DC"))
    return one([cyl([0, .6, 0], .035, 1.3, "#C98A4B", WOOD, .01), ell([0, 1.12, 0], (.72, .36, .72), c, FELT, .01), ell([0, .9, 0], (.74, .34, .74), "#D9503A", FELT, .01, cut=True), ell([0, 1.5, 0], .065, SUN, GLOSS, .01), ell([.35, .06, .3], (.42, .05, .24), stripes("#6CB8D9", "#F6EFE0", 0, .2), FELT, .01, rot(0, 25))])


@model
def castle():
    s = "#E9C98A"; b = [ell([0, .04, 0], (.62, .12, .52), s), box([0, .3, 0], (.28, .28, .26), s, FELT, .02, None, .03)]
    for x, z, h in ((-.34, .1, .62), (.34, .1, .56), (.02, -.2, .9)): b += [cyl([x, h / 2, z], .16, h, s, FELT, .02, r2=.14), *[box([x + .12 * np.sin(a), h + .03, z + .12 * np.cos(a)], (.035, .05, .035), s, FELT, .01, None, .01) for a in np.linspace(0, TAU, 6)[:-1]]]
    return one(b + [ell([0, .16, .27], (.1, .16, .05), "#A8804C", FELT, .01), cap([.02, .9, -.2], [.02, 1.28, -.2], .015, .015, "#8A5F3C", WOOD, .004), box([.13, 1.2, -.2], (.11, .07, .015), CORAL, FELT, .004)], .03)


@model
def starfish(): return one([*star5([0, .1, 0], .4, .13, "#F29A6A", FELT, k=.08, R3=rot(-90, 0, 0)), *[ell([.2 * np.sin(a), .2, .2 * np.cos(a)], .035, "#FFD9B0", FELT, .005) for a in np.linspace(0, TAU, 6)[:-1]]], .026)


@model
def candycane():
    pts = [[0, 0, 0], [0, .5, 0], [0, 1.05, 0], [.1, 1.35, 0], [.34, 1.42, 0], [.52, 1.25, 0], [.54, 1.08, 0]]
    c = lambda p: np.where((np.mod(p[:, 1:2] * 3.2 + p[:, 0:1] * 2.4, 1) < .5), rgb("#E0483E"), rgb("#FFF8F0"))
    return one([*path(pts, .115, .115, c, GLOSS, .01, 40), *[ell([s * .16, .52, .08], (.17, .11, .07), "#6CC24A", FELT, .01, rot(0, 0, s * 25)) for s in (-1, 1)], ell([0, .52, .13], .07, SUN, GLOSS, .005)], .03)


@model
def cone():
    w = lambda p: np.where((np.mod((p[:, 0:1] + p[:, 1:2]) * 7, 1) < .16) | (np.mod((p[:, 0:1] - p[:, 1:2]) * 7, 1) < .16), rgb("#B97A3C"), rgb("#E2A860"))
    return one([ell([0, .32, 0], (.48, .38, .48), "#F9C3DE", FELT), *[ell([.42 * np.sin(a), .1, .42 * np.cos(a)], (.17, .1, .17), "#F9C3DE", FELT, .05) for a in np.linspace(0, TAU, 8)[:-1]], cyl([.04, 1.0, 0], .36, .9, w, FELT, .02, R=rot(0, 0, -6), r2=.03), ell([-.3, .5, .28], .1, "#E0334C", GLOSS, .005)])


@model
def gumdrop():
    c = lambda p: rgb("#8CD06C") * (.85 + .2 * p[:, 1:2])
    return one([bumpy(cap([0, .16, 0], [0, .38, 0], .33, .23, c, GLOSS), .012, 34), bumpy(cap([.5, .1, .14], [.5, .2, .14], .2, .15, "#F2A03C", GLOSS, .01), .01, 34)], .03)


@model
def cake():
    b = []
    for y, r, c in ((.2, .56, "#F7D9A8"), (.55, .41, "#FBC9D8"), (.86, .26, "#FFF4E2")): b += [cyl([0, y, 0], r, .32, c, FELT, .02, rd=.04), *[ell([r * .98 * np.sin(a), y + .13, r * .98 * np.cos(a)], (.075, .065, .075), "#FFF8F0", FELT, .02) for a in np.linspace(0, TAU, int(r * 26))[:-1]]]
    return one(b + [cyl([0, 1.14, 0], .035, .26, stripes(CORAL, "#FFF8F0", 1, .09), FELT, .01), ell([0, 1.34, 0], (.045, .075, .045), "#FFC24A", GLOSS, .01)], .03)


@model
def deadtree():
    d = "#5D4A5E"; t = path([[0, 0, 0], [.05, .5, 0], [-.05, 1.0, 0], [.1, 1.5, 0]], .2, .07, d, FELT, .02, 12)
    for q in ([[0, .8, 0], [.35, 1.15, .1], [.4, 1.5, .1], [.62, 1.6, .05]], [[-.02, 1.0, 0], [-.4, 1.3, -.05], [-.42, 1.62, 0]], [[-.3, 1.22, -.04], [-.62, 1.3, .1]], [[.05, 1.35, 0], [.0, 1.8, .05]]): t += path(q, .08, .02, d, FELT, .03, 10)
    return one(t + [ell([.03, .62, .15], (.07, .1, .05), "#2E2232", FELT, .01)] + [cap([.18 * np.sin(a), .06, .18 * np.cos(a)], [.4 * np.sin(a), .02, .4 * np.cos(a)], .08, .03, d, FELT, .05) for a in np.linspace(0, TAU, 6)[:-1]])


@model
def grave():
    return one([cap([0, .1, 0], [0, .52, 0], .3, .3, "#9A93AE", FELT), box([0, .04, .05], (.42, .07, .28), "#7E8C5A", FELT, .03, None, .03), box([0, .5, .3], (.02, .13, .06), "#6B6482", FELT, .005), box([0, .55, .3], (.09, .02, .06), "#6B6482", FELT, .005), ell([.26, .16, .24], (.12, .1, .1), "#EF8A34", FELT, .01), cap([.26, .24, .24], [.28, .31, .24], .02, .015, "#6F7F3A", FELT, .005)], .028)


@model
def lamp():
    o = rgb("#EF8A34"); b = [ell([.13 * np.sin(a), .32, .13 * np.cos(a)], (.2, .27, .2), o, FELT, .012) for a in np.linspace(0, TAU, 8)[:-1]]
    return one(b + [cap([0, .56, 0], [.05, .72, 0], .05, .035, "#6F7F3A", FELT, .02), *[ell([s * .11, .38, .29], (.05, .055, .04), "#FFE27A", GLOSS, .003) for s in (-1, 1)], *path([[-.14, .25, .28], [-.05, .2, .32], [.05, .24, .32], [.14, .24, .28]], .03, .03, "#FFE27A", GLOSS, .003, 12)], .026)


@model
def blocks():
    f = lambda c0, c1, o: (lambda p: np.where(((np.abs(p[:, 0:1] - o[0]) < .2) & (np.abs(p[:, 1:2] - o[1]) < .2)), rgb(c1), rgb(c0)))
    b = [box([-.3, .28, 0], (.27, .27, .27), f("#E0685A", "#FBD9B8", (-.3, .28)), WOOD, .01, None, .03), box([.32, .28, .05], (.27, .27, .27), f("#4FA6D8", "#D6ECF7", (.32, .28)), WOOD, .01, rot(0, 0), .03), box([0, .83, 0], (.27, .27, .27), f("#8CC060", "#E9F4D6", (0, .83)), WOOD, .01, None, .03)]
    b += [tor([-.3, .28, .27], .09, .03, "#C93F37", FELT, .004, rot(90)), *star5([.32, .28, .31], .12, .04, SUN, FELT, k=.02), cap([-.08, .73, .27], [0, .93, .27], .03, .03, "#4F8A3A", FELT, .005), cap([.08, .73, .27], [0, .93, .27], .03, .03, "#4F8A3A", FELT, .005), cap([-.05, .8, .27], [.05, .8, .27], .025, .025, "#4F8A3A", FELT, .005)]
    return one(b, .028)


@model
def crayon():
    b = []
    for x, z, h, c in ((-.2, 0, 1.3, "#EF6A57"), (.12, .1, 1.05, "#F3B23C"), (.05, -.25, 1.55, "#8A5FC0")): b += [cyl([x, h / 2, z], .14, h, stripes(c, "#FFF4DC", 1, h * .5, .8), FELT, .01), cap([x, h, z], [x, h + .24, z], .115, .03, c, GLOSS, .01)]
    return one(b, .03)


@model
def drum():
    c = lambda p: np.where((np.abs(np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 8 / TAU, 1) - .5) * .9 < np.abs(p[:, 1:2] - .36) + .06) & (np.abs(np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 8 / TAU, 1) - .5) * .9 > np.abs(p[:, 1:2] - .36) - .06), rgb("#FFF4DC"), rgb("#4FA6D8"))
    return one([cyl([0, .36, 0], .46, .6, c, WOOD, .01), tor([0, .66, 0], .46, .05, CORAL, WOOD, .01), tor([0, .07, 0], .46, .05, CORAL, WOOD, .01), cyl([0, .66, 0], .43, .05, "#FFF8EC", FELT, .01), cap([-.3, .74, .1], [.3, .8, .2], .03, .03, "#C98A4B", WOOD, .004), ell([.34, .81, .21], .07, SUN, GLOSS, .01)])


@model
def saguaro():
    g = lambda p: np.where((np.mod(np.arctan2(p[:, 0:1], p[:, 2:3]) * 10 / TAU, 1) < .25), rgb("#4E8F5C"), rgb("#6BB072"))
    b = [cap([0, .1, 0], [0, 1.5, 0], .24, .22, g, KNIT), *path([[.2, .6, 0], [.55, .65, 0], [.58, 1.1, 0]], .14, .13, "#6BB072", KNIT, .03, 10), *path([[-.2, .85, 0], [-.5, .9, 0], [-.52, 1.25, 0]], .12, .11, "#6BB072", KNIT, .03, 10), *[ell([.09 * np.sin(a), 1.75, .09 * np.cos(a)], (.07, .04, .07), "#F27BA5", FELT, .01) for a in np.linspace(0, TAU, 6)[:-1]], ell([0, 1.77, 0], .05, SUN, FELT, .01)]
    return one(b + [cap([.21 * np.sin(a), y, .21 * np.cos(a)], [.34 * np.sin(a), y + .03, .34 * np.cos(a)], .012, .008, "#E8EDF4", METAL, .002) for y in (.35, .75, 1.15, 1.4) for a in np.linspace(y, TAU + y, 6)[:-1]], .028)


@model
def pot():
    c = lambda p: np.where(np.abs(p[:, 1:2] - .36 - .05 * np.sin(np.arctan2(p[:, 0:1], p[:, 2:3]) * 9)) < .045, rgb("#FFF0CF"), rgb("#CF7048"))
    return one([ell([0, .33, 0], (.38, .34, .38), c, WOOD), cyl([0, .66, 0], .2, .2, "#CF7048", WOOD, .05), tor([0, .76, 0], .22, .05, "#E58A5E", WOOD, .01), ell([0, .8, 0], (.17, .05, .17), "#6B3524", FELT, .01), *[tor([s * .3, .56, 0], .1, .03, "#E58A5E", WOOD, .01, rot(90)) for s in (-1, 1)]], .028)


@model
def pins():
    b = [ell([0, .03, 0], (.4, .08, .34), "#E0B77C")]
    for i, (x, z, h) in enumerate(((-.2, 0, .95), (.08, .1, 1.25), (.24, -.12, .8), (-.02, -.16, 1.1))): b += [cap([x, 0, z], [x * 1.5, h, z], .022, .022, "#D8DEE8", METAL, .003), ell([x * 1.55, h + .05, z], .11, [CORAL, SUN, TEAL, "#F27BA5"][i], GLOSS, .004)]
    return one(b, .026)


@model
def cloud():
    c = lambda p: rgb("#FFFFFF") * (.88 + .12 * np.clip(p[:, 1:2] * 1.6, 0, 1))
    return one([bumpy(ell([x, y, z], r, c), .02, 9) for x, y, z, r in ((0, .34, 0, .38), (.4, .24, .05, .27), (-.42, .25, 0, .28), (.18, .52, -.08, .27), (-.18, .48, -.05, .25), (.05, .2, .25, .24))])


@model
def tower():
    b = [cyl([0, .7, 0], .34, 1.4, lambda p: np.where((np.mod(p[:, 1:2], .24) < .025), rgb("#CFC3DC"), rgb("#F6F0FA")), FELT, .02, r2=.29), tor([0, 1.4, 0], .31, .06, SUN, METAL, .01), cap([0, 1.46, 0], [0, 2.1, 0], .4, .03, "#6FA8DC", KNIT, .02), ell([0, 2.16, 0], .07, SUN, GLOSS, .01), ell([0, .95, .28], (.1, .16, .08), "#5A7FB0", FELT, .01), *[ell([.36 * np.sin(a), .06, .36 * np.cos(a)], .19, WHITE, FELT, .08) for a in np.linspace(0, TAU, 8)[:-1]]]
    return one(b)


@model
def rainbow():
    b = []
    for i, c in enumerate(("#EF6A57", "#F3A04B", "#F7D95A", "#7CC482", "#6CB8D9", "#9A7FD0")): r = .85 - i * .1; b.extend(path([[r * np.cos(a), .12 + r * np.sin(a), 0] for a in np.linspace(0, np.pi, 14)], .056, .056, c, KNIT, .003, 26))
    return one(b + [ell([s * (.6 + d), .12, z], r, WHITE, FELT, .06) for s in (-1, 1) for d, z, r in ((0, .05, .24), (.22, 0, .18), (-.2, .06, .17))], .03)


@model
def planet():
    c = stripes("#F2A46A", "#F9D09A", 1, .19, .5)
    return one([ell([0, .75, 0], .46, c, KNIT, R=rot(0, 0, 20)), tor([0, .75, 0], .72, .05, "#B99AE6", FELT, .01, rot(12, 0, 20)), tor([0, .75, 0], .6, .03, "#8FE0E6", FELT, .01, rot(12, 0, 20)), cyl([0, .16, 0], .03, .34, "#C98A4B", WOOD, .01), cyl([0, .03, 0], .24, .07, "#C98A4B", WOOD, .02)])


@model
def crystal():
    b = []
    for x, z, h, t, c in ((0, 0, 1.1, 0, "#8FE0E6"), (.24, .1, .7, -18, "#B99AE6"), (-.26, .06, .8, 16, "#F2A9DC"), (.05, .24, .45, -4, "#8FE0E6")):
        R = rot(0, 0, t); d = R @ np.array([0, 1, 0]); a = np.array([x, 0, z]); b += [cap(a, a + d * h * .7, .14, .15, c, GLOSS, .005), cap(a + d * h * .7, a + d * h, .14, .015, c, GLOSS, .01)]
    return one(b, .028)


@model
def starlet(): return one([*star5([0, .62, 0], .36, .14, "#FFD75A", KNIT, k=.07), cyl([0, .16, 0], .025, .36, "#C98A4B", WOOD, .01), cyl([0, .02, 0], .16, .05, "#C98A4B", WOOD, .02), *eyes(.08, .64, .125, .032, 1.3)], .026)


if __name__ == "__main__":
    names = sys.argv[1:] or list(M)
    t0 = time.time()
    for n in names:
        print(f"{n}:{write(OUT / f'{n}.glb', M[n]())}", end=" ", flush=True)
    print(f"\n{len(names)} models, {time.time() - t0:.0f} s")
