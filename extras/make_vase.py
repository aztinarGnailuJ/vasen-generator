import numpy as np, struct, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

H = float(sys.argv[1]) if len(sys.argv) > 1 else 42.0  # Höhe in cm
s = H / 42.0
# Außenprofil [Radius, Höhe] in cm (Basis 42 cm)
pts = np.array([[6.5,0],[7.8,3],[10.0,8],[12.2,14],[13.2,22],[13.0,27],
                [11.5,32],[8.5,36],[7.0,38.5],[7.2,42]]) * s

def catmull(p, n=20):
    out = []
    for i in range(len(p)-1):
        p0, p1, p2, p3 = p[max(i-1,0)], p[i], p[i+1], p[min(i+2,len(p)-1)]
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5*(2*p1 + (-p0+p2)*t + (2*p0-5*p1+4*p2-p3)*t*t + (-p0+3*p1-3*p2+p3)*t**3))
    out.append(p[-1])
    return np.array(out)

prof = catmull(pts) * 10  # mm
N = 180
ang = np.linspace(0, 2*np.pi, N, endpoint=False)
tris = []
for i in range(len(prof)-1):
    r0, z0 = prof[i]; r1, z1 = prof[i+1]
    for j in range(N):
        a, b = ang[j], ang[(j+1) % N]
        A = (r0*np.cos(a), r0*np.sin(a), z0); B = (r0*np.cos(b), r0*np.sin(b), z0)
        C = (r1*np.cos(b), r1*np.sin(b), z1); D = (r1*np.cos(a), r1*np.sin(a), z1)
        tris += [(A, B, C), (A, C, D)]
# Boden und Deckel schließen (Vollkörper -> Slicer im Vasenmodus)
for (r, z), flip in ((prof[0], True), (prof[-1], False)):
    c = (0, 0, z)
    for j in range(N):
        a, b = ang[j], ang[(j+1) % N]
        P = (r*np.cos(a), r*np.sin(a), z); Q = (r*np.cos(b), r*np.sin(b), z)
        tris.append((c, Q, P) if flip else (c, P, Q))

def write_stl(fn, tris):
    with open(fn, "wb") as f:
        f.write(b"vase".ljust(80, b" ")); f.write(struct.pack("<I", len(tris)))
        for t in tris:
            v = np.array(t, float); n = np.cross(v[1]-v[0], v[2]-v[0]); l = np.linalg.norm(n)
            n = n/l if l else n
            f.write(struct.pack("<12fH", *n, *v[0], *v[1], *v[2], 0))

name = f"vase_{int(H)}cm.stl"
write_stl(name, tris)
print(name, len(tris), "Dreiecke, max Ø", round(prof[:,0].max()*2), "mm")

# Vorschaubild
fig = plt.figure(figsize=(6, 8)); ax = fig.add_subplot(111, projection="3d")
sub = tris[::3]
ax.add_collection3d(Poly3DCollection(sub, facecolor="#e8e4d8", edgecolor="#bdb6a3", linewidth=0.1))
R = prof[:,0].max()
ax.set_xlim(-R, R); ax.set_ylim(-R, R); ax.set_zlim(0, prof[-1,1]); ax.set_box_aspect((1,1,prof[-1,1]/(2*R)))
ax.view_init(12, 30); ax.axis("off")
plt.savefig("vase_preview.png", dpi=110, bbox_inches="tight")
