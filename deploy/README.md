# Deployment auf dem Raspberry Pi

Ein Skript richtet alles ein: Docker (falls nötig), **Portainer** und den **Vasen-Generator** als Docker-Stack mit automatischem Update aus diesem Repo.

```bash
ssh pi 'sudo bash -s' < deploy/setup-pi.sh
```

Wenn `sudo` auf dem Pi ein Passwort will, kopierst du das Skript hoch und startest es dort:
`scp deploy/setup-pi.sh pi:~ && ssh -t pi 'sudo bash ~/setup-pi.sh'`

## Was danach läuft

| Dienst | Adresse | Zweck |
|---|---|---|
| Portainer | `http://portainer.<hostname>.local` oder `https://<pi-ip>:9443` | Docker-Verwaltung. Beim ersten Aufruf das Admin-Konto anlegen (innerhalb von 5 Minuten nach dem Start, sonst `docker restart portainer`). |
| Vasen-Generator | `http://vasengenerator.<hostname>.local` | Die App über einen Namen im lokalen Netz |
| | `http://vasengenerator.local` | Kurzname, falls ein Gerät den langen Namen nicht auflöst |
| | `http://<pi-ip>:8080` | direkt, ohne Namen |

Der Stack heißt `vasen-generator` und erscheint in Portainer unter *Stacks*. Er besteht aus drei Containern:

- **web:** nginx liefert die Dateien aus.
- **proxy:** Caddy auf Port 80 leitet die Namen an nginx weiter.
- **updater:** Holt jede Minute den neuesten Stand von `main` und kopiert ihn für nginx. **Jeder Push auf `main` ist damit nach spätestens ca. einer Minute live.**

## Deploy-Key

Das Repo ist privat. Das Skript erzeugt auf dem Pi einen SSH-Schlüssel und gibt am Ende den öffentlichen Teil aus. Diesen hinterlegst du im Repo unter *Settings → Deploy keys* (nur Lesezugriff). Bis dahin meldet der Updater im Log „Klonen fehlgeschlagen“, danach geht die Seite von selbst online.

## Nützliches

```bash
ssh pi 'docker logs -f vasen-generator-updater-1'   # Update-Log
ssh pi 'cd /opt/vasen-generator && docker compose restart'
APP_PORT=8090 …                                      # anderer Port: beim Skriptaufruf voranstellen
```

## Namen im lokalen Netz

Der Pi veröffentlicht per mDNS (Avahi/Bonjour) zusätzliche Namen: `vasengenerator.<hostname>.local`, `vasengenerator.local` und `portainer.<hostname>.local`. Portainer wird dafür ins Netz des Stacks gehängt, und Caddy leitet auf dessen internen HTTP-Port 9000 weiter. Das erledigt der systemd-Dienst `mdns-alias@<name>.service`. Auf Mac und iPhone funktionieren beide Namen. Unter Windows und Android klappt mDNS je nach Gerät unterschiedlich gut, dann hilft der Kurzname oder die IP.

Ist Port 80 auf dem Pi schon belegt, startest du das Skript mit `PROXY_PORT=8088`. Die Adresse lautet dann `http://vasengenerator.<hostname>.local:8088`.

> **Hinweis:** `portainer.<hostname>.local` läuft über unverschlüsseltes HTTP. Im Heimnetz ist das in Ordnung. Wer das Passwort nicht im Klartext durchs WLAN schicken will, nimmt `https://<pi-ip>:9443`.
