# Vasen-Generator

Ein parametrischer Vasen-Generator im Browser. Die Form wird aus Formeln erzeugt und mit Schiebereglern eingestellt. Exportiert wird die Vase selbst oder eine druckbare **Gießform für Jesmonite-Rotationsguss**.

![Vase](docs-vase.png)

## Benutzung

`index.html` im Browser öffnen. Es wird nichts installiert, aber die Seite braucht Internet, weil three.js und JSZip von einem CDN geladen werden.

- **Größe:** Knöpfe für 23 / 25 / 42 cm skalieren die ganze Form proportional. Mit 23 cm passt jede Formhälfte auf einem Bambu P1S (256 mm) in einem Stück.
- **Form:** V-Flanke, Schulter, Hals, Lippe, Rand-Schwung, Zusatzwelle (2-, 3-, 4-, 5-phasig, auch unregelmäßig) und eine leichte handgemachte Unregelmäßigkeit.
- **Silhouette:** Startformen (Amphore, Karaffe, Urne, Zylinder, Kalebasse, Sanduhr, Ei), eine Ausbuchtung oder Taille, eine geneigte, gebogene oder S-förmige Achse und ein freier Profil-Editor zum Ziehen der Kontur.
- **Querschnitt:** Rillen (Welle, Grate, Kanneluren), weiches Polygon, Oval, Twist und Facetten in der Höhe, jeweils mit Verlauf über Fuß, Bauch und Hals.
- **Organik:** fraktales Rauschen, Dellen, Drehrillen, Absacken, unregelmäßige Lippe (mit Variante-Seed).
- **Textur:** Riffel, Raster, Waben, Hammerschlag, Stoff, Tropfen oder ein eigenes Reliefbild, vertieft oder erhaben, auf einen Höhenbereich begrenzt.

![Formen](docs-formen.png)
- **Silhouette & Foto:** Ein Referenzfoto lässt sich hinter die Kontur legen, um die Form daran auszurichten.
- **Parameter speichern:** Die Einstellungen kannst du als JSON kopieren und wieder einfügen. Außerdem merkt sich der Browser den letzten Stand.

## Lampenschirme und Lampenfüße

![Lampen](docs-lampen.png)

Oben unter **Objekt** stellst du Vase, Lampenschirm oder Lampenfuß ein.

- **Lampenschirm:** Er wird gebaut wie eine umgedrehte Vase. Der Fuß wird zum Kragen mit dem Fassungsloch (E27 mit Schraubring, E14 oder Nippel M10), der geschwungene Rand zum Saum. Die Startformen Glocke, Kegel, Kuppel, Trommel und Tulpe (ca. Ø 20 cm) passen als Gießform in einen Bauraum von 256 mm. Alle Silhouetten, Querschnitte, Texturen und die Gießform funktionieren genauso wie bei der Vase. Eine Ringrille im Guss markiert das Fassungsloch, das du mit einer Lochsäge öffnest.
- **Lampenfuß:** Eine Vase mit zusätzlichem **Fassungseinsatz** (druckbarer Stopfen für den Hals mit Loch für den Gewindenippel). Er ist in der Gießform-ZIP enthalten bzw. wird beim STL-Export mit heruntergeladen. Für das Kabel bohrst du seitlich am Fuß ein Loch Ø 8 mm.
- **Sicherheit:** Nur LED-Leuchtmittel verwenden, nur geprüfte Fassungen, Kabel und Zugentlastungen. Lochmaße am gekauften Bauteil prüfen.

## Gießform

![Gießform](docs-giessform.png)

Der Button „Gießform exportieren (ZIP)“ erzeugt alle Teile als STL (mm) plus eine `LIESMICH.txt`:

| Teil | Beschreibung |
|---|---|
| `Form_A1…`, `Form_B1…` | Zwei senkrecht geteilte Formhälften, je nach Bauraum in Segmente unterteilt, mit Seitenflanschen und Kränzen an den Fugen, alles mit M5-Löchern |
| `Bodenplatte` | Wird verschraubt, mit Zentrierring |
| `Deckel` | Wird verschraubt, mit Einfüllloch |
| `Stopfen` | Verschließt das Einfüllloch |

Eine Rille im Hohlraum markiert den geschwungenen Rand. Der Guss wird nach dem Entformen bis zu dieser Rille gekürzt und geschliffen.

**Schrauben:** M5×25 Zylinderkopf (ISO 4762) mit Flügelmuttern (DIN 315) und Unterlegscheiben, am besten aus Edelstahl A2. Die benötigte Anzahl zeigt die Gießform-Ansicht.

**Druck:** Das untere Segment wird aufrecht gedruckt, das obere kopfüber. Stützen braucht es nur außen, unter dem Kranz am jeweils anderen Ende und unter der Schulter.

### Ablauf (Kurzfassung)

1. Teile drucken und zusammenschrauben. Die Segmente verbindet ein Kranz an der Fuge, geklebt wird nichts.
2. Den Hohlraum schleifen, mit Epoxid versiegeln (z. B. XTC-3D), fein schleifen und Trennmittel auftragen.
3. Die Fugen innen abdichten, Boden und Deckel verschrauben.
4. Jesmonite AC100 anmischen (Base : Liquid = 2,5 : 1 nach Gewicht) und in 2–3 Schichten schwenkgießen. Die Materialmenge zeigt die Seite an.
5. Nach ca. 2 h entformen, den Rand bis zur Rille kürzen und schleifen. Für Wasser innen versiegeln oder ein Glas einsetzen.

## Rotationsgussmaschine

Die Ansicht „Maschine“ im Generator zeigt einen zweiachsigen Rotationsgießer. Du drehst nur eine Kurbel, und beide Achsen laufen mit. Die Maschine wird einmal für die größte Form gebaut, kleinere Formen spannst du im verstellbaren Spannrahmen ein. Zum Eingießen arretierst du sie mit Rastbolzen. Dazu gibt es eine live berechnete Stückliste. Bauanleitung: [MASCHINE.md](MASCHINE.md)

## Die Formeln

`t` ist die relative Höhe (0 = Fuß, 1 = Rand).

- **V-Flanke:** `r = r_Fuß + (r_max − r_Fuß) · (1 − (1 − t/t_max)^k)`
- **Schulter (Superellipse):** `r = r_Hals + (r_max − r_Hals) · (1 − v^n)^(1/n)`
- **Hals:** `r = r_Hals − Einzug · sin(πu)(1−u) + Ausstellung · u²`, danach eine Gauß-Glättung des Übergangs
- **Rand:** `H(θ) = H + A₁ cos(θ − φ₁) + A₂(θ) · cos(n·θ' − φ₂)`, mit `θ' = θ + u·0,9/n · sin(θ − ψ)` und `A₂(θ) = A₂(1 + 0,6u · cos(θ − ψ + 0,7))`

## Deployment

Raspberry Pi mit Portainer und automatischem Update bei jedem Push: [deploy/README.md](deploy/README.md)

## Extras

- `extras/vase_master.scad`: erster OpenSCAD-Entwurf als Rotationskörper
- `extras/make_vase.py`: Python-Skript, das eine einfache STL erzeugt

Das Projekt dient als Inspiration und für den Eigenbedarf. Die Formen sind eigene Interpretationen.
