# Rotationsgussmaschine

![Maschine](docs-maschine.png)

Ein zweiachsiger Rotationsgießer, den du mit **einer Kurbel** antreibst. Die Maschine wird einmal für die größte Form gebaut (Regler „Maschine ausgelegt bis“), und **alle kleineren Formen passen ebenfalls**: Sie werden in einem verstellbaren Spannrahmen mittig eingespannt. Maße und Stückliste zeigt der Generator in der Ansicht **„Maschine“** (`index.html`).

## Prinzip

1. **Hauptachse (waagerecht):** Die Kurbel dreht den Außenrahmen aus Alu-Profil 30×30 in zwei Stehlagern am Ständer.
2. **Innenachse (quer dazu):** Der Käfig aus Multiplex mit der Form ist im Außenrahmen gelagert.
3. **Kopplung:** Ein Kegelrad ist **fest** am rechten Ständerpfosten verschraubt. Das Gegenrad (1:1) sitzt auf einer Welle am Außenrahmen. Wenn der Rahmen sich dreht, rollt das Gegenrad am festen Rad ab und dreht sich mit. Ein GT2-Zahnriemen überträgt diese Drehung auf die Innenachse.
4. **Übersetzung:** Sie ergibt sich aus den Riemenscheiben (60 Z. außen / 48 Z. innen = 1,25 : 1). Mit einer krummen Übersetzung wiederholt sich die Bewegung erst nach mehreren Umdrehungen, und das Material verteilt sich gleichmäßig. Für verwinkeltere Formen tauschst du die innere Scheibe gegen 36 Z. (1,67 : 1).

## Eckdaten

| ausgelegt bis | Außenmaße (B×T×H) | Achshöhe |
|---|---|---|
| 25 cm | ca. 1010 × 550 × 680 mm | 380 mm |
| 42 cm | ca. 1200 × 560 × 880 mm | 480 mm |

- **Spannrahmen:** 4 Gewindestangen M10, darauf verschiebbar Bodenplatte und Druckplatte (Multiplex), dazu ein Joch aus Flachalu mit den Achsstummeln. Die Form sitzt immer mittig zur Innenachse und ist damit ausgewuchtet, egal wie groß sie ist.
- **Langlöcher:** Die Platten haben radiale Langlöcher, deshalb passen die Bodenplatten und Deckel aller Formgrößen. Die Druckplatte hat ein Mittelloch Ø50 zum Einfüllen.
- **Tempo:** Kurbel ca. 6–10 U/min, also eine Umdrehung alle 6–10 Sekunden.

## Aufbau

1. **Ständer:** Pfosten, Fußquerträger, Bodenlängsträger und Streben verschrauben (Winkel und Nutensteine). Oben auf jeden Pfosten kommt ein Stehlager KP001.
2. **Außenrahmen:** Vier Profile zum Rechteck verbinden. In die Mitte der Stirnseiten je einen Wellenhalter SHF12 für die Hauptachsen-Stummel. In die Mitte der Längsseiten je ein Flanschlager KFL001 für die Innenachse.
3. **Antrieb:** Das Kegelrad mit auf 13 mm aufgeriebener Bohrung fest an den rechten Pfosten schrauben, sodass der rechte Achsstummel frei hindurchläuft. Am Außenrahmen einen Ausleger mit zwei KFL001 für die Gegenrad-Welle anbringen, dann das Gegenrad einstellen, bis es spielfrei, aber leichtgängig eingreift. Riemenscheiben aufsetzen, Riemen auflegen und mit der Spannrolle spannen.
4. **Spannrahmen:** Die zwei Joche aus Flachalu kommen mit je einem SHF12 und dem Innenachsen-Stummel genau in die Mitte der 4 Gewindestangen. Darüber und darunter je eine Platte auf Muttern.
5. **Arretierung:** Eine Rastscheibe auf der Hauptachse am linken Pfosten mit Rastbolzen hält den Rahmen waagerecht. Die innere Riemenscheibe sitzt lose auf der Innenachse. Eine Rastscheibe mit 12 Löchern ist fest auf der Welle, und der Rastbolzen in der Riemenscheibe ist die Kupplung. Ein dritter Rastbolzen am Längsprofil greift ins Joch, wenn die Form senkrecht steht.
6. **Kurbel** auf den linken Achsstummel stecken. Optional kann stattdessen ein 12-V-Schneckengetriebemotor (8–10 U/min) die Kurbel ersetzen, dann läuft alles von allein.

## Einspannen

1. Form komplett verschrauben, Fugen innen abdichten, Trennmittel auftragen.
2. Bodenplatte auf den Gewindestangen so einstellen, dass die Formmitte auf Höhe der Innenachse liegt. Die Form mit M5×45 durch die Langlöcher auf die Platte schrauben.
3. Druckplatte von oben auf den Deckel setzen, mit Muttern festziehen und mit M5×45 durch die Langlöcher in den Deckel sichern.

## Eingießen im eingespannten Zustand

1. Rahmen waagerecht kurbeln und **Rastbolzen 1** (linker Pfosten) einrasten.
2. **Kupplungsbolzen 2** an der inneren Riemenscheibe ziehen und in Raststellung drehen. Die Form dreht sich jetzt frei.
3. Die Form senkrecht drehen, bis **Rastbolzen 3** am Längsprofil ins Joch rastet. Das Einfüllloch zeigt nach oben, durch das Mittelloch der Druckplatte.
4. Jesmonite eingießen und den Stopfen setzen. Ein konischer Gummistopfen geht schneller als der gedruckte.
5. Kupplung 2 wieder einrasten (Riemenscheibe ein Stück drehen, bis sie schnappt), dann Bolzen 3 und 1 lösen.
6. Gleichmäßig kurbeln, bis das Material anzieht (ca. 10–15 Minuten). Für die nächste Schicht wieder ab Schritt 1.

## Sicherheit

- Die Form mit Material wiegt bis zu ca. 6 kg. Prüfe vor dem ersten Guss mit der leeren Form, dass sich alles frei dreht.
- Die Innenachse liegt auf halber Formhöhe, damit der Käfig ungefähr ausgewuchtet ist. Läuft die Kurbel deutlich ungleichmäßig, gleichst du das mit einem Gewicht an der leichten Seite des Käfigs aus.
- Bei Motorbetrieb: Finger weg vom Riemen und vom Kegelrad, eine einfache Abdeckung aus Plexi oder Blech ist sinnvoll.
