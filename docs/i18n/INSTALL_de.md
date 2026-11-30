# Left 4 Dead 2 · Hextech-MOD Installationsanleitung (Deutsch)

Diese MOD besteht aus zwei Teilen. Wähle die Anleitung passend zu deiner Rolle:
- **A. Server-Installation**: Du möchtest einen Server hosten, damit andere bei dir spielen können (Host / Server-Admin)
- **B. PC-Installation (Spieler)**: Du möchtest nur auf einem fremden Hextech-Server spielen und die farbigen Karten in der Bildschirmmitte sehen

> Das Spielprinzip in einem Satz: Sammle durch Kills Punkte (normaler Infizierter 1 / Spezial-Infizierter 15 / Witch 60 / Tank 100), ziehe alle 120 Punkte eine Karte, Silber 60 % / Gold 30 % / Prismatisch 10 %, wähle 1 von 3 Karten, mit 2 Neuziehungen pro Spiel.

---

## A. Server-Installationsanleitung (Windows)

### A1. Neuer Server (Ein-Klick-Installation, empfohlen)
1. Öffne die Startseite des Repositories https://github.com/L-Someone/L4D2Hex , klicke auf **Code → Download ZIP** und entpacke die Datei in einen beliebigen Ordner, z. B. `D:\l4d2-hextech`
2. Doppelklicke auf **`install.bat`**. Das Skript erledigt automatisch Folgendes:
   - SteamCMD herunterladen und den dedizierten L4D2-Server (ca. 8 GB) in den Ordner `server\` installieren
   - MetaMod + SourceMod installieren
   - Das Hextech-Plugin kompilieren und installieren sowie die Konfigurationsdateien und Kartenmaterialien kopieren
3. Doppelklicke auf **`start_server.bat`**, um den Server zu starten (Standard: Koop-Modus, Karte c1m1_hotel, Port 27015)
4. Selbst beitreten: Spiel starten → mit `~` die Konsole öffnen → `connect 127.0.0.1:27015` eingeben
5. Freunde beitreten lassen: Gib ihnen deine IP, sie geben in der Konsole ebenfalls `connect <deine IP>:27015` ein
   - Lokales Netzwerk: Verwende deine interne IP (z. B. 192.168.1.x)
   - Öffentliches Internet: Der Port 27015 (UDP/TCP) muss im Router an deinen PC weitergeleitet und in der Windows-Firewall freigegeben werden

### A2. In einen vorhandenen Server / eine vorhandene Spielinstallation einbauen
Öffne PowerShell als Administrator und führe aus:
```powershell
.\install.ps1 -GameDir "Pfad\zu\deinem\left4dead2\Ordner"
```
Beispiel für den Steam-Spielordner: `C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2`

### A3. Installation überprüfen
Gib in der Serverkonsole `sm plugins list` ein. Wenn `l4d2_hextech` angezeigt wird, war die Installation erfolgreich. Gib im Spiel `!hexhelp` ein, um die Hilfe anzuzeigen.

### A4. Häufige Einstellungen (cfg/sourcemod/l4d2_hextech.cfg)
- `sm_hextech_points_per_draft 120` Alle wie viele Punkte eine Karte gezogen wird
- `sm_hextech_gold_chance 0.30` / `sm_hextech_prismatic_chance 0.10` Wahrscheinlichkeit für Gold / Prismatisch
- `sm_hextech_cardui 1` Schalter für die Karten-UI in der Bildschirmmitte (0 = nur das Menü auf der linken Seite)
Führe nach Änderungen `sm plugins reload l4d2_hextech` aus, damit sie wirksam werden.

---

## B. PC-Installationsanleitung (Spieler, nur spielen, kein Server)

Spieler haben zwei Möglichkeiten, die farbigen Karten in der Bildschirmmitte zu sehen – wähle eine davon:

### B1. Automatischer Download (kein Aufwand, empfohlen)
Du musst nichts installieren. Betritt einfach einen Hextech-Server. Der Server lädt die Kartenressourcen beim Beitreten automatisch auf deinen PC herunter, und beim Kartenziehen siehst du die Karten in der Bildschirmmitte.

### B2. Spieler-Ressourcenpaket manuell installieren (VPK)
Geeignet für Spieler, bei denen der automatische Download langsam ist oder die alles vorab installieren möchten:
1. Lade auf der Seite **Releases** des Repositories das Spieler-Ressourcenpaket `l4d2_hextech_client.vpk` herunter
   (falls es in den Releases noch nicht vorhanden ist, findest du diese Datei auch in der ZIP-Datei des vollständigen Installationspakets)
2. Lege `l4d2_hextech_client.vpk` in den **addons-Ordner** des Spiels:
   ```
   Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\
   ```
   In Steam kannst du per Rechtsklick auf das Spiel → Verwalten → Lokale Dateien durchsuchen schnell den Spielordner öffnen und dann zu `left4dead2\addons` wechseln
3. Starte das Spiel und spiele auf einem beliebigen Hextech-Server. Das Ressourcenpaket enthält nur die Kartenbilder und beeinträchtigt das Spielen auf anderen Servern nicht.

### B3. Spielerbefehle (nach dem Beitreten im Chat eingeben)
```
!hex       Kartenziehen öffnen (wenn eine Ziehung verfügbar ist)
!myskill   Meine erhaltenen Hextechs anzeigen
!hexhelp   Hilfe
```
Beim Kartenziehen: In der Bildschirmmitte erscheinen drei farbige Karten (Silber/Gold/Prismatisch). Wähle im Menü auf der linken Seite mit **1 / 2 / 3** die entsprechende Karte aus oder klicke im Menü auf „Neuziehen", um einen neuen Satz Karten zu erhalten (2-mal pro Spiel).

---

## Häufige Fragen
| Problem | Lösung |
|---|---|
| Die Konsole lässt sich nicht öffnen | Spieleinstellungen → Tastatur/Maus → „Entwicklerkonsole aktivieren" einschalten und dann `~` drücken |
| Keine Karten in der Bildschirmmitte, nur das Menü auf der linken Seite | Die Kartenressourcen sind noch nicht heruntergeladen: Installiere die VPK manuell wie unter B2 beschrieben; oder bitte den Server-Admin zu prüfen, ob auf dem Server v1.1 mit `sm_hextech_cardui 1` läuft |
| !hex zeigt keine Reaktion | Stelle sicher, dass du dich auf einem Server mit dieser MOD befindest und bereits als Überlebender gespawnt bist |
| Freunde können sich nicht mit dem Server verbinden | Prüfe die Firewall-Freigabe und die Portweiterleitung für 27015 im Router; ohne öffentliche IP könnt ihr ein virtuelles LAN-Tool zum Vernetzen verwenden |
| Die Serverkonsole meldet Unknown command "sm" | MetaMod ist nicht korrekt installiert, führe install.bat erneut aus |

Weitere Informationen zu den Fähigkeiten findest du im Repository unter `docs/AUGMENTS.md` (Übersicht aller 30 Fähigkeiten).
