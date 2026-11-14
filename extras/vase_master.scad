// Vasen-Master als Rotationskörper (für Gießform / Positiv)
// Einheit: cm. Maße aus dem Foto geschätzt (kein Maßstab im Bild) -> bitte nachmessen.
// Den Lippen-Asymmetrie-Effekt bildet dieses Modell NICHT ab (wird manuell nachgearbeitet).

H       = 42;    // Gesamthöhe (cm)
wall    = 0.8;   // Wandstärke (cm) – für Druck/Gießform ggf. erhöhen
bottom  = 1.0;   // Bodenstärke (cm)
res     = 12;    // Stützpunkte-Auflösung pro Segment
scale_f = 1.0;   // Skalierung, z.B. 40/42 für 40 cm Höhe

// Außenprofil: Stützpunkte [Radius, Höhe] in cm
outer_pts = [
  [6.5,  0],
  [7.8,  3],
  [10.0, 8],
  [12.2, 14],
  [13.2, 22],
  [13.0, 27],
  [11.5, 32],
  [8.5,  36],
  [7.0,  38.5],
  [7.2,  H]
];

// Catmull-Rom-Interpolation zwischen p1 und p2
function cr(p0, p1, p2, p3, t) =
  0.5 * ( 2*p1
        + (-p0 + p2) * t
        + (2*p0 - 5*p1 + 4*p2 - p3) * t * t
        + (-p0 + 3*p1 - 3*p2 + p3) * t * t * t );

function spline(pts, n) =
  concat(
    [ for (i = [0 : len(pts) - 2])
        let(p0 = pts[max(i - 1, 0)],
            p1 = pts[i],
            p2 = pts[i + 1],
            p3 = pts[min(i + 2, len(pts) - 1)])
        for (j = [0 : n - 1]) cr(p0, p1, p2, p3, j / n) ],
    [pts[len(pts) - 1]]
  );

// Innenprofil: Außenkontur minus Wandstärke, Boden auf Höhe 'bottom'
inner_pts = concat(
  [[outer_pts[0][0] - wall, bottom]],
  [for (k = [1 : len(outer_pts) - 1])
     [outer_pts[k][0] - wall, outer_pts[k][1]]]
);

outer_s = spline(outer_pts, res);
inner_s = spline(inner_pts, res);

// Geschlossenes Wandprofil (Achse -> Außen -> Lippe -> Innen -> Achse)
profile = concat(
  [[0, 0]],
  outer_s,
  [for (k = [len(inner_s) - 1 : -1 : 0]) inner_s[k]],
  [[0, bottom]]
);

scale([scale_f, scale_f, scale_f])
  rotate_extrude($fn = 128)
    polygon(profile);
