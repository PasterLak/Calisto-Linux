# Calisto: was drin ist und wie man es benutzt

Calisto ist ein normales Arch Linux mit fertigem Schreibtisch. Es wird aus den offiziellen Arch-Quellen aktualisiert, für Updates muss nichts neu installiert werden.

## Installation

1. Schreib das ISO auf einen USB-Stick (Ventoy, Rufus im DD-Modus oder Fedora Media Writer).
2. Schalte Secure Boot im BIOS aus.
3. Starte vom Stick und prüfe WLAN, Ton und Bildschirm. Bis zum Start des Installers wird nichts auf die Festplatte geschrieben.
4. Öffne auf dem Schreibtisch „Calisto installieren“. Die Sprache wählst du auf der ersten Seite.
5. Auf der Seite mit den Festplatten löscht „Festplatte löschen“ die ganze Platte. Lass das Dateisystem auf Btrfs, sonst gibt es keine Snapshots.
6. Dort kannst du auch „System verschlüsseln“ wählen: Ohne Passwort kann niemand die Platte lesen. Das Bootmenü fragt danach, noch vor der Wahl des Systems. Die Tastatur ist dort **englisch**, und auf einem alten Laptop dauert die Prüfung bis zu einer Minute. Ein vergessenes Passwort lässt sich nicht wiederherstellen.

Beim ersten Anmelden öffnet sich ein kurzer Assistent: Sprache, Internet, Aussehen, Office und Drucker. Jeder Schritt lässt sich überspringen, alles steht auch in den Calisto-Einstellungen.

Das Live-System meldet sich selbst an: Benutzer `live`, ohne Passwort. In das installierte System kommt er nicht.
Bleibt der Bildschirm schwarz, wähle im Bootmenü „einfache Grafik“.

## Tasten (Super ist die Windows-Taste)

| Tasten | Aktion |
|---|---|
| Super+F1 | Liste aller Tastenkürzel |
| Super+Enter | Terminal; ist ein Ordner offen, startet es dort |
| Leertaste auf einer Datei | Vorschau wie am Mac, auf dem Schreibtisch und in „Dateien“. Noch einmal schließt sie |
| Super (allein) oder Super+D | Programme und Suche |
| Super+R | Schnellsuche: Programme, Dateien, Befehle |
| Super+E, Super+B | Dateien, Browser |
| Super+T | Fenster kacheln und zurück |
| Super+Leertaste | ein Fenster: frei oder gekachelt |
| Super+C, Super+Q oder Alt+F4 | Fenster schließen |
| Super+F, Super+Umschalt+F | maximieren, Vollbild |
| Super+←, → | Fenster an den linken oder rechten Rand, wie in Windows. Der Pfeil zurück holt es wieder |
| Super+↑, ↓ | Fenster über den ganzen Schreibtisch, alte Größe, minimieren. Am Rand: obere oder untere Ecke |
| Super+Alt+Pfeile | zum Fenster daneben wechseln |
| Super+Umschalt+←, → | Fenster auf die linke oder rechte Bildschirmhälfte |
| Super+Umschalt+↑, ↓ | Fenster über den ganzen Schreibtisch, zurück zur alten Größe. Beim Kacheln tauschen alle vier die Fenster |
| Super+M, Super+Umschalt+M | minimieren, zurückholen |
| Super+H | Schreibtisch zeigen |
| Super+1…3, mit Umschalt | Arbeitsfläche, Fenster dorthin verschieben |
| Super+4, mit Umschalt | zweiter Monitor, Fenster dorthin verschieben |
| Super+Strg+←, → | Fenster auf den Nachbarmonitor |
| Super+Tab, Super+O, Alt+Tab | Übersicht der Arbeitsflächen, alle Fenster nebeneinander, nächstes Fenster |
| Super+P, F7 | Bildschirme: Anordnung, Skalierung. Am ThinkPad auch F9 Mitteilungen, F12 Calisto-Einstellungen |
| Super+V | Verlauf der Zwischenablage |
| Super+W, Super+Umschalt+W | zufälliges Hintergrundbild, Hintergrundbild wählen |
| Super+Umschalt+C | Koffein: nicht einschlafen |
| Super+Umschalt+N | Nachtlicht |
| Super+Umschalt+X | Farbpipette |
| Super+L, Super+X | sperren, ausschalten |
| Strg+Umschalt+Esc | Task-Manager, noch einmal schließt ihn |
| Super+U | System aktualisieren |
| Druck oder Super+Umschalt+S, Strg+Druck, Alt+Druck | Bildschirmfoto: Bereich, Bildschirm, Fenster |
| Super+Umschalt+R | Bildschirm mit Ton aufnehmen: starten und beenden. Videos liegen in `Videos/Screencasts` |
| Alt+Umschalt | Tastatur: Deutsch, Russisch |

**Maus:** Ein Fenster ziehst du an der oberen Leiste oder mit gedrückter Super-Taste an jeder Stelle. Die Größe änderst du am Rand oder mit Super und rechter Taste.

**Touchpad:**

| Geste | Was sie tut |
|---|---|
| tippen, mit zwei Fingern tippen | Klick, Rechtsklick |
| zwei Finger | scrollen; in Firefox links und rechts: zurück und vor; auf- und zuziehen: Zoom |
| drei oder vier Finger zur Seite | nächste Arbeitsfläche |
| drei oder vier Finger hoch, runter | alle Fenster nebeneinander, Programme; die Gegenrichtung schließt sie |
| Fenster an den linken oder rechten Rand, in eine Ecke, nach oben ziehen | Hälfte, Viertel, ganze Fläche; Wegziehen stellt die Größe wieder her |
| vier Finger zusammenziehen | Programme |
| vier Finger spreizen | Schreibtisch zeigen, noch einmal holt die Fenster zurück |

In der Übersicht aller Fenster (Finger hoch oder Super+O) lässt sich ein Fenster oben auf eine andere Arbeitsfläche ziehen und mit dem Kreuz schließen. Die Tasten 1, 2, 3 öffnen eine Arbeitsfläche.

Alte Touchpads (zum Beispiel ThinkPad X220) erkennen vielleicht nur zwei Finger. Dann helfen Super+Tab, Super+D und Super+H.

## Der Schreibtisch

- **Panel links:** Programme, drei Arbeitsflächen, angeheftete und offene Programme, Downloads, angeschlossene Laufwerke (Klick: öffnen oder auswerfen), Papierkorb. Laufwerke erscheinen auch auf dem Schreibtisch.
- **Panel Mitte:** Prozessortemperatur, belegter Speicher in Gigabyte, Uhr, Musik.
- **Panel rechts:** Tray, Zwischenablage, Koffein (Tasse), Tastatur, Ton, Netzwerk und Schnelleinstellungen, Akku, Benachrichtigungen, Updates, Einstellungen (Zahnrad), Ausschalten (rot).
- **Zahnrad:** Ein Klick öffnet die Calisto-Einstellungen, ein Rechtsklick alle Einstellungen der Oberfläche.
- **Ton:** Ein Klick schaltet stumm, das Mausrad ändert die Lautstärke.
- **Benachrichtigungen:** Ein Rechtsklick schaltet „Nicht stören“ ein.
- **Downloads:** Ein Klick zeigt die letzten Dateien, ein Rechtsklick öffnet den Ordner.
- **Papierkorb:** Ein Klick öffnet ihn, ein Rechtsklick leert ihn nach einer Rückfrage. Dateien lassen sich darauf ziehen.
- **Programme (Super+D):** Symbole mit der Maus sortieren. Ein Symbol auf die Mitte eines anderen gezogen ergibt einen Ordner. Rechtsklick: Ordner, ausblenden, auf den Schreibtisch.
- **Schreibtisch:** Rechtsklick, `Desktop Preferences`: Hintergrundbild, Symbolgröße, was angezeigt wird. Eigene Vorlagen für „Neu erstellen“ kommen nach `~/Templates`, eigene Hintergrundbilder nach `~/Wallpaper`.

## Aussehen

Alles steht in den Calisto-Einstellungen unter „Aussehen“. Im Terminal geht es genauso:

| Befehl | Was er ändert |
|---|---|
| `calisto-theme NAME` | Thema: `calisto`, `calisto-light`, `latte`, `mocha`, `tokyo`, `nord`, `gruvbox`, `rose`, `everforest`, `dracula`, `kanagawa`, `aurora`, `sunset`, `graphite` oder `auto` für Farben aus dem Hintergrundbild |
| `calisto-theme --colors muted` oder `vivid` | gedämpfte oder kräftige Farben |
| `calisto-theme --accent FARBE`, `--folders FARBE` | Farbe von Akzent und Ordnern |
| `calisto-theme --glass strong`, `soft`, `off` | Transparenz |
| `calisto-theme --effects full`, `light`, `off` | Grafik: hoch, mittel, niedrig. Niedrig hat keine Unschärfe, Schatten, Transparenz und Animationen |
| `calisto-theme --battery same`, `full`, `light`, `off` | Grafik im Akkubetrieb, am Netzteil kommt der alte Wert zurück |
| `calisto-theme --size`, `--gap`, `--bar`, `--icons` | Größe, Abstand, Form und Symbolfarben des Panels |
| `calisto-theme --shape`, `--border`, `--clock` | Fensterecken, Fensterrand, Uhr auf dem Schreibtisch |

**Helle Themen** sind `calisto-light` und `latte`. Panel, Fenster, Terminal und Hintergrundbild wechseln zusammen. Schon offene Programme brauchen vielleicht einen Neustart. Der Anmeldebildschirm bleibt immer dunkel.

**Profilbild:** Einstellungen der Oberfläche (Super+Komma), das Personensymbol neben der Suche, der Stift: 16 fertige Bilder oder ein eigenes.

## Befehle

| Befehl | Was er tut |
|---|---|
| `calisto-update` | aktualisiert Calisto, Arch, AUR, Flatpak und die Fensterknöpfe |
| `calisto-office libre` oder `craft` | installiert LibreOffice oder ArtCraft Office |
| `calisto-nvidia` | lädt und installiert den NVIDIA-Treiber (GTX 16xx, RTX 20xx und neuer) |
| `calisto-rollback [Nummer]` | macht einen Snapshot zum Hauptsystem |
| `sudo calisto-rollback --clean` | löscht das alte System, das nach einem Rollback übrig ist |
| `calisto-plugins` | baut die Fensterknöpfe für eine neue Hyprland-Version |
| `calisto-wallpaper random` | zufälliges Hintergrundbild |
| `calisto-settings` | Calisto-Einstellungen |
| `calisto-guide` | diese Anleitung |
| `calisto-edit DATEI` | Editor für Text und Code |
| `calisto-view DATEI` | Bildbetrachter |
| `calisto-tasks` | Task-Manager |
| `calisto-record` | Bildschirm aufnehmen: starten, beenden |
| `calisto-record --encoder` | zeigt, womit aufgenommen wird: Grafikkarte (`vaapi`, `nvenc`) oder Prozessor (`x264`) |

## Programme

Firefox, Nautilus (Dateien), kitty (Terminal), Editor und Bildbetrachter von Calisto, Loupe (Fotos zuschneiden), Celluloid (Video), Amberol (Musik), Taschenrechner, Snapshot (Kamera), Iotas (Notizen), Fragments (Torrents), Papers (PDF), Dokumentenscanner, Bazaar (Programme laden).

**Editor:** Strg+S speichern, Strg+Umschalt+S speichern unter, Strg+O öffnen, Strg+T neuer Tab, Strg+W schließen, Strg+F suchen, Strg+H ersetzen, Strg+G zur Zeile, Strg+Mausrad Schriftgröße. Nicht gespeicherter Text geht nicht verloren: Nach dem Ausschalten oder einem Absturz öffnet ihn der Editor wieder.

**Fotos:** Die Pfeiltasten blättern im Ordner, das Mausrad zoomt, ein Doppelklick zeigt 1:1, R dreht, F Vollbild, Entf in den Papierkorb, Strg+C kopiert.

**Office** ist nicht im Image, du wählst es in den Calisto-Einstellungen. LibreOffice ist bewährt und öffnet fast alles. ArtCraft Office sieht aus wie Microsoft Office, ist aber sehr neu: Behalte Kopien wichtiger Dokumente. Beide zusammen gehen auch.

**Mehr installieren:** **Bazaar** (Flatpak von Flathub), `sudo pacman -S name` (Arch), `yay -S name` (AUR).

## Laptop

- **Energie:** Sparen, Ausgewogen und Höchstleistung stecken im Akkusymbol. In den Calisto-Einstellungen wählst du getrennt für Netzteil und Akku.
- **Akku schonen:** In den Calisto-Einstellungen „Akku schonen“ öffnen, die Grenze wählen und auf „Apply to hardware“ drücken. Kann der Laptop das nicht, steht es dort.
- **Externer Monitor:** Arbeitsflächen 1–3 sind auf dem Laptop, 4 auf dem Monitor. Beim Abziehen wandern die Fenster auf den Laptop, beim Anstecken zurück. Bei geschlossenem Deckel läuft nur der externe Bildschirm.
- **Ein/Aus-Taste:** Kurzes Drücken bewirkt nichts, damit der Laptop nicht aus Versehen ausgeht. Ausschalten: Super+X.
- **Akku fast leer:** Warnung bei 5 %, bei 2 % schaltet sich der Laptop aus.
- **Fingerabdruck:** Gibt es einen Leser, zeigen die Calisto-Einstellungen „Fingerabdruck“. Dort nimmst du einen Finger auf, danach nimmt ihn der Sperrbildschirm an. Beim Anmelden bleibt das Passwort.
- **Firmware:** `fwupdmgr update`.

## Updates

Programme und Einstellungen von Calisto sind normale Pakete, `calisto-update` installiert sie. Angenommen werden nur Pakete mit der Signatur von Calisto.

Deine Einstellungen bleiben erhalten. Beim nächsten Anmelden werden die alte, deine und die neue Fassung verglichen: Was du nicht geändert hast, wird aktualisiert, was du geändert hast, bleibt. Ältere Dateien liegen in `~/.local/state/calisto/backup` (die letzten fünf Updates).

`calisto-update --server ADRESSE` legt fest, woher die Calisto-Updates kommen (`https://…`, `file:///ordner`, `off`).

## Snapshots und Rollback

Vor und nach jeder Installation und jedem Update mit pacman entsteht ein Snapshot des Systems, alte werden von selbst gelöscht. Deine Dateien in `/home` gehören nicht dazu und ändern sich beim Rollback nicht: **Das ist keine Datensicherung.** Dafür gibt es Pika Backup in den Calisto-Einstellungen.

Wenn nach einem Update etwas kaputt ist:
1. Öffne im Bootmenü die Snapshots und wähle den letzten guten.
2. Das System startet vorübergehend daraus, Änderungen außerhalb von `/home` sind nach dem Neustart weg.
3. Zum Behalten: `sudo calisto-rollback`, dann neu starten. Das alte System bleibt als `@vor-rollback-…` auf der Platte. Nach einer Woche bietet das Update an, es zu löschen.

## Treiber und Anpassungen

- **Grafik:** AMD und Intel (Mesa, Vulkan, Videobeschleunigung). NVIDIA: nouveau läuft sofort. Für GTX 16xx, RTX 20xx und neuer gibt es in `Calisto Settings` den Punkt „NVIDIA-Treiber“: Er lädt und installiert den offenen Treiber (Befehl `calisto-nvidia`), danach neu starten.
- **Speicher:** komprimiertes zram bis 8 GB. Geht der Speicher aus, beendet `earlyoom` das größte Programm, bevor der Rechner einfriert.
- **Netzwerk:** Die Firewall ufw ist an, eingehende Verbindungen sind gesperrt.
- **SSD:** wöchentliches TRIM, Btrfs-Kompression.
- **Eigene Hyprland-Einstellungen:** Schreib sie in `~/.config/hypr/user.lua`, die Datei wird zuletzt geladen.

## Wenn etwas nicht stimmt

| Problem | Was tun |
|---|---|
| Nach einem Update fehlen die Fensterknöpfe | `calisto-plugins`, dann neu anmelden. Ist die Version zu neu, ein paar Tage warten |
| Fehler in den Hyprland-Einstellungen | deine `user.lua` prüfen, dann `hyprctl reload` |
| Das Panel ist weg | es kommt nach ein paar Sekunden von selbst zurück. Sonst: Super+Enter, dann `dms restart` |
| Einstellungen von Calisto zurückholen | Vorlagen liegen in `/etc/skel/.config`, deine älteren in `~/.local/state/calisto/backup` |
| `.pacnew`-Dateien nach einem Update | `sudo pacdiff` |

## Neben Windows oder einem anderen Linux

Sichere zuerst wichtige Dateien. Schalte in Windows BitLocker (oder sichere den Schlüssel) und den Schnellstart aus und fahre den Rechner dann ganz herunter.

1. **Partition ersetzen:** unten die Partition des anderen Linux wählen. Windows bleibt.
2. **Parallel installieren:** die Windows-Partition wählen und die Grenze verschieben. Windows wird kleiner.
3. **Festplatte löschen:** löscht die ganze Platte samt Windows.
4. **Manuelle Partitionierung:** die EFI-Partition als `/boot/efi` einbinden und nicht formatieren.

Auf dem Stick gibt es GParted. Windows erscheint von selbst im Bootmenü.

**Reihenfolge im Bootmenü:** In den Calisto-Einstellungen das **Bootmenü** öffnen, Systeme mit der Maus ziehen, Standard und Wartezeit wählen, speichern. Wer `grub-mkconfig` selbst startet, verliert die Reihenfolge. Nimm stattdessen `sudo calisto-boot apply`.
