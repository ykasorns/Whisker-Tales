"""Tiny plush modeller: smooth-blended distance shapes -> meshes -> one .glb.

Vertex colour carries the paint (linear RGB, contact shadow multiplied in);
its alpha says which cloth it is: 0 felt, 0.25 knit, 0.5 wood, 0.75 glossy, 1 metal.
UV is wrapped round the vertical axis for the knit pattern.
"""
import json
import struct

import numpy as np
import fast_simplification
from skimage.measure import marching_cubes

REDUCE = .35
FELT, KNIT, WOOD, GLOSS, METAL = 0.0, 0.25, 0.5, 0.75, 1.0


def rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def rot(x=0, y=0, z=0):
    x, y, z = np.radians([x, y, z])
    cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return ry @ rx @ rz


class S:
    """One shape: distance function, paint, cloth, and how softly it blends in."""

    def __init__(self, f, r, col, mat=FELT, k=0.04, cut=False):
        self.f, self.r, self.mat, self.k, self.cut = f, r, mat, k, cut
        self.col = rgb(col) if isinstance(col, str) else col  # colour or fn(P)->Nx3

    def paint(self, p):
        return np.broadcast_to(self.col(p) if callable(self.col) else self.col, p.shape)


def _local(p, c, R):
    q = p - np.asarray(c, float)
    return q if R is None else q @ R  # inverse rotation (R is orthonormal)


def ell(c, r, col, mat=FELT, k=0.04, R=None, cut=False):
    r = np.broadcast_to(np.asarray(r, float), 3)

    def f(p):
        q = _local(p, c, R)
        a = np.linalg.norm(q / r, axis=-1)
        b = np.linalg.norm(q / (r * r), axis=-1)
        return a * (a - 1) / np.maximum(b, 1e-6)
    return S(f, (np.asarray(c), r.max()), col, mat, k, cut)


def cap(a, b, ra, rb, col, mat=FELT, k=0.04, cut=False):
    a, b = np.asarray(a, float), np.asarray(b, float)

    def f(p):
        d = b - a
        t = np.clip(((p - a) @ d) / max(d @ d, 1e-9), 0, 1)
        return np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (ra + (rb - ra) * t)
    return S(f, ((a + b) / 2, np.linalg.norm(b - a) / 2 + max(ra, rb)), col, mat, k, cut)


def tor(c, R0, r, col, mat=FELT, k=0.02, R=None, sy=1.0, cut=False):
    def f(p):
        q = _local(p, c, R)
        x = np.sqrt(q[..., 0] ** 2 + q[..., 2] ** 2) - R0
        return np.sqrt(x * x + (q[..., 1] / sy) ** 2) - r
    return S(f, (np.asarray(c), R0 + r * max(1, sy)), col, mat, k, cut)


def cyl(c, r, h, col, mat=FELT, k=0.02, R=None, rd=0.02, r2=None, cut=False):
    """Rounded cylinder or cone frustum, h = half height."""
    r2 = r if r2 is None else r2

    def f(p):
        q = _local(p, c, R)
        t = np.clip((q[..., 1] + h) / (2 * h), 0, 1)
        x = np.sqrt(q[..., 0] ** 2 + q[..., 2] ** 2) - (r + (r2 - r) * t) + rd
        y = np.abs(q[..., 1]) - h + rd
        return np.minimum(np.maximum(x, y), 0) + np.sqrt(
            np.maximum(x, 0) ** 2 + np.maximum(y, 0) ** 2) - rd
    return S(f, (np.asarray(c), np.hypot(max(r, r2), h)), col, mat, k, cut)


def box(c, b, col, mat=FELT, k=0.02, R=None, rd=0.03, cut=False):
    b = np.asarray(b, float)

    def f(p):
        q = np.abs(_local(p, c, R)) - b + rd
        return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - rd
    return S(f, (np.asarray(c), np.linalg.norm(b)), col, mat, k, cut)


def bumpy(s, amp, freq, seed=0):
    """Turns a smooth shape into a tufted one."""
    g = s.f
    o = np.random.RandomState(seed).rand(3) * 9

    def f(p):
        q = p * freq + o
        n = np.sin(q[..., 0] + 1.7 * np.sin(q[..., 1])) * np.sin(q[..., 1] + 1.3 * np.sin(q[..., 2])) \
            * np.sin(q[..., 2] + 1.1 * np.sin(q[..., 0]))
        return g(p) - amp * n
    s.f, s.r = f, (s.r[0], s.r[1] + abs(amp))
    return s


def path(pts, r0, r1, col, mat=FELT, k=0.03, n=14):
    """A soft tube through points (Catmull-Rom)."""
    pts = np.asarray(pts, float)
    P = np.vstack([2 * pts[0] - pts[1], pts, 2 * pts[-1] - pts[-2]])
    out = []
    for t in np.linspace(0, len(pts) - 1, n):
        i = min(int(t), len(pts) - 2)
        u = t - i
        a, b, c, d = P[i:i + 4]
        out.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    rr = np.linspace(r0, r1, n)
    return [cap(out[i], out[i + 1], rr[i], rr[i + 1], col, mat, k) for i in range(n - 1)]


class Part:
    def __init__(self, name, pivot, shapes, h=0.03, parent=None, ao=0.12):
        flat = []
        for s in shapes:
            flat += s if isinstance(s, list) else [s]
        self.name, self.pivot, self.h, self.parent, self.ao = name, np.asarray(pivot, float), h, parent, ao
        self.shapes = flat

    def dist(self, p, each=False):
        d, ds = None, []
        for s in self.shapes:
            e = s.f(p)
            ds.append(e)
            if d is None:
                d = e
            elif s.cut:
                d = np.maximum(d, -e)
            else:
                k = max(s.k, 1e-4)
                h = np.clip(.5 + .5 * (d - e) / k, 0, 1)
                d = d * (1 - h) + e * h - k * h * (1 - h)
        return (d, ds) if each else d

    def mesh(self):
        lo = np.min([s.r[0] - s.r[1] for s in self.shapes if not s.cut], 0) - 3 * self.h
        hi = np.max([s.r[0] + s.r[1] for s in self.shapes if not s.cut], 0) + 3 * self.h
        ax = [np.arange(lo[i], hi[i] + self.h, self.h) for i in range(3)]
        g = np.stack(np.meshgrid(*ax, indexing="ij"), -1)
        vol = self.dist(g)
        v, f, _, _ = marching_cubes(vol, 0.0, spacing=(self.h,) * 3)
        v = v + lo
        # flat areas need few triangles; painted details keep enough points
        v, f = fast_simplification.simplify(v.astype(np.float32), f.astype(np.int64), target_reduction=REDUCE)
        v = v.astype(float)
        e = self.h * .5
        n = np.stack([self.dist(v + np.eye(3)[i] * e) - self.dist(v - np.eye(3)[i] * e) for i in range(3)], -1)
        n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
        v = v - n * self.dist(v)[:, None]  # settle on the true surface
        _, ds = self.dist(v, True)
        best = np.full(len(v), 9.0)
        col, mat = np.zeros((len(v), 3)), np.zeros(len(v))
        for s, d in zip(self.shapes, ds):
            if s.cut:
                m = np.abs(d) < self.h * .35
                if s.col is not None:
                    col[m] = s.paint(v)[m]
                continue
            m = d < best
            col[m] = s.paint(v)[m]
            mat[m] = s.mat
            best = np.minimum(best, d)
        occ = np.zeros(len(v))
        for i in (1, 2, 3):
            q = self.ao * i / 3
            occ += np.clip(q - self.dist(v + n * q), 0, None) / q / 3
        col = np.clip(col, 0, 1) * (1 - .55 * np.clip(occ, 0, 1))[:, None]
        c = (v.max(0) + v.min(0)) / 2
        uv = np.stack([np.arctan2(v[:, 0] - c[0], v[:, 2] - c[2]) / (2 * np.pi) + .5, v[:, 1]], -1)
        # close the seam of the wrapped pattern: faces that cross it get their own points
        lap = np.ptp(uv[f][..., 0], axis=1) > .5
        low = np.unique(f[lap][uv[f[lap]][..., 0] < .5])
        if len(low):
            to = np.full(len(v), -1)
            to[low] = np.arange(len(low)) + len(v)
            g = f[lap]
            f = f.copy()
            f[lap] = np.where(to[g] >= 0, to[g], g)
            v, n, col, mat = (np.concatenate([a, a[low]]) for a in (v, n, col, mat))
            uv = np.concatenate([uv, uv[low] + [1, 0]])
        return v - self.pivot, n, np.concatenate([col, mat[:, None]], 1), uv, f


def write(path_, parts):
    blob, views, acc, meshes, nodes = b"", [], [], [], []

    def add(a, target, typ, comp, mm=False):
        nonlocal blob
        blob += b"\0" * (-len(blob) % 4)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": a.nbytes, "target": target})
        blob += a.tobytes()
        d = {"bufferView": len(views) - 1, "componentType": comp, "count": len(a), "type": typ}
        if mm:
            d.update(min=[float(x) for x in a.min(0)], max=[float(x) for x in a.max(0)])
        acc.append(d)
        return len(acc) - 1

    idx = {p.name: i for i, p in enumerate(parts)}
    tris = 0
    for p in parts:
        v, n, c, uv, f = p.mesh()
        tris += len(f)
        a = {"POSITION": add(v.astype("<f4"), 34962, "VEC3", 5126, True),
             "NORMAL": add(n.astype("<f4"), 34962, "VEC3", 5126),
             "COLOR_0": add(c.astype("<f4"), 34962, "VEC4", 5126),
             "TEXCOORD_0": add(uv.astype("<f4"), 34962, "VEC2", 5126)}
        # marching_cubes winds clockwise for negative-inside volumes: make it outward
        t = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        if (t * n[f[:, 0]]).sum() < 0:
            f = f[:, ::-1]
        ix = add(f.astype("<u4").reshape(-1), 34963, "SCALAR", 5125)
        meshes.append({"name": p.name, "primitives": [{"attributes": a, "indices": ix}]})
        par = parts[idx[p.parent]].pivot if p.parent else np.zeros(3)
        nodes.append({"name": p.name, "mesh": len(meshes) - 1, "translation": [float(x) for x in p.pivot - par]})
    for i, p in enumerate(parts):
        kids = [j for j, q in enumerate(parts) if q.parent == p.name]
        if kids:
            nodes[i]["children"] = kids
    js = {"asset": {"version": "2.0", "generator": "whisker sdf"}, "scene": 0,
          "scenes": [{"nodes": [i for i, p in enumerate(parts) if not p.parent]}],
          "nodes": nodes, "meshes": meshes, "accessors": acc, "bufferViews": views,
          "buffers": [{"byteLength": len(blob)}]}
    j = json.dumps(js, separators=(",", ":")).encode()
    j += b" " * (-len(j) % 4)
    blob += b"\0" * (-len(blob) % 4)
    with open(path_, "wb") as o:
        o.write(struct.pack("<III", 0x46546C67, 2, 28 + len(j) + len(blob)))
        o.write(struct.pack("<II", len(j), 0x4E4F534A) + j)
        o.write(struct.pack("<II", len(blob), 0x004E4942) + blob)
    return tris
