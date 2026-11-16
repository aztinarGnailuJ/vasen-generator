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
| Portainer | `https://<pi-ip>:9443` | Docker-Verwaltung. Beim ersten Aufruf das Admin-Konto anlegen (innerhalb von 5 Minuten nach dem Start, sonst `docker restart portainer`). |
| Vasen-Generator | `http://<pi-ip>:8080` | Die App (nginx) |

Der Stack heißt `vasen-generator` und erscheint in Portainer unter *Stacks*. Er besteht aus zwei Containern:

- **web:** nginx liefert die Dateien aus.
- **updater:** Holt jede Minute den neuesten Stand von `main` und kopiert ihn für nginx. **Jeder Push auf `main` ist damit nach spätestens ca. einer Minute live.**

## Deploy-Key

Das Repo ist privat. Das Skript erzeugt auf dem Pi einen SSH-Schlüssel und gibt am Ende den öffentlichen Teil aus. Diesen hinterlegst du im Repo unter *Settings → Deploy keys* (nur Lesezugriff). Bis dahin meldet der Updater im Log „Klonen fehlgeschlagen“, danach geht die Seite von selbst online.

## Nützliches

```bash
ssh pi 'docker logs -f vasen-generator-updater-1'   # Update-Log
ssh pi 'cd /opt/vasen-generator && docker compose restart'
APP_PORT=8090 …                                      # anderer Port: beim Skriptaufruf voranstellen
```
