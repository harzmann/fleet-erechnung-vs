# EHFleet XRechnung 1.1.11 – 16.12.2026

Die signierte Neuauflage ersetzt die zunächst unsignierten Auslieferungspakete
dieser Version. Eigene Programmdateien, MSI und `setup.exe` werden mit dem
Codesignatur-Zertifikat von eh-systemhaus e.K. und einem RFC-3161-Zeitstempel
signiert. Die Versionsnummer bleibt 1.1.11; der MSI-PackageCode ist erneuert.
Details zu Prüfung und Build: `docs/signing.md`.

## Änderung

Die Berichtsparameter für Werkstattrechnung (210), Tankabrechnung (1210) und
manuelle Rechnung (2210) werden jetzt aus `[dbo].[Parameter]` in der Datenbank
der aktiven App-Verbindung gelesen. Die feste Angabe `[EHFleet].[dbo].[Parameter]`
ist entfernt. Damit gilt die Datenbank aus der eingestellten Verbindungszeichenfolge
(`AppDbCnStr`), aus der Fleet-Registry-Verbindung oder aus dem VB6-/COM-Aufruf.
Beispielsweise wird bei `Initial Catalog=EHFleet_Fiwa` der Berichtsparameter aus
`EHFleet_Fiwa` gelesen.

App, Viewer und CLI tragen Version 1.1.11.0. Die Klassenbibliothek bleibt auf
Version 1.3.11.1. Die bisherigen Log-Ausweichpfade und die transaktionale
Speicherung der XML-Rechnung aus 1.1.10 sind weiterhin enthalten.

## Vollständiges Setup für Neuinstallation und Update

`EHFleetXRechnung.Setup-1.1.11.zip` vollständig entpacken und `setup.exe` starten.
Das MSI und der Ordner `net8desktopruntime_x86` müssen daneben bleiben. Das Paket
enthält die bisher verwendete Microsoft .NET Desktop Runtime 8.0.33 x86. Java
für die Validierung wird nicht mitinstalliert.

Vor einem Update Fleet-/VB6-Host, XRechnung und Hybrid-Viewer beenden und eigene
globale Konfigurationen und Berichtsvorlagen sichern. Das Setup benötigt
Administratorrechte. Neue Product-/Package-IDs bei unveränderter Upgrade-ID
ermöglichen das Update bestehender MSI-Installationen. Das Setup führt keine
Datenbankmigration durch.

Ist die ursprüngliche unsignierte 1.1.11 bereits als MSI installiert, vor der
Aktualisierung die Programme schließen und aus einer administrativen Konsole
das neue MSI neu cachen und mit Ersatz gleicher Dateiversionen reparieren:

```powershell
msiexec.exe /i '.\EHFleetXRechnung.Setup.msi' REINSTALL=ALL REINSTALLMODE=vemus
```

Dieser Wartungsaufruf ist nur für die bereits installierte Version 1.1.11
gedacht. Für Neuinstallation und Upgrade von 1.1.10 `setup.exe` verwenden.

## Dateipatch von 1.1.10 auf 1.1.11

Nur für die unveränderten Programmdateien des Releases 1.1.10 verwenden. Für
ältere oder abweichende Stände das vollständige Setup einsetzen.

`EHFleetXRechnung.Patch-1.1.10-to-1.1.11.zip` vollständig in einen separaten
Ordner entpacken. Alle Fleet-/XRechnung-Prozesse beenden und für ein Ziel unter
Programme eine PowerShell als Administrator öffnen. Den tatsächlichen
Installationspfad einsetzen:

```powershell
.\Apply-CustomerPatch.ps1 -InstallDirectory 'C:\Program Files (x86)\EHFleet Fuhrpark IM System\XRechnung' -VerifyOnly
.\Apply-CustomerPatch.ps1 -InstallDirectory 'C:\Program Files (x86)\EHFleet Fuhrpark IM System\XRechnung'
```

Der Patch prüft die Ausgangsversion und die SHA-256-Prüfsummen vor dem Kopieren,
sichert ersetzte Dateien unter `patch-backup` und stellt sie bei einem Kopierfehler
wieder her. Die App-/Datenbank-Konfiguration wird erhalten. Wird `logger.config`
ersetzt, wird auch eine kundenspezifische Fassung zuvor gesichert.

Dies ist ein Dateipatch, kein MSP. Die MSI-Produktregistrierung bleibt bei der
vorherigen Version. Eine Reparatur des alten MSI kann den Dateipatch zurücksetzen.
Für ein regulär registriertes Update und weitere Installer-Wartung das vollständige
Setup 1.1.11 verwenden.

## Prüfung und Grenzen

Die Paketprüfung kontrolliert Produkt-/Dateiversionen, Verknüpfungen, Laufzeit,
Upgrade-ID und sämtliche administrativ extrahierten MSI-Dateien per SHA-256
gegen den Release-Build. Der Dateipatch wird gegen eine extrahierte und anhand
ihres Manifests geprüfte Originalversion 1.1.10 getestet, einschließlich
beschädigter Nutzdateien, Dateisperren, Rücknahme und erhaltener Konfiguration.

Eine administrative Extraktion installiert kein Produkt. Eine Neuinstallation
auf einem leeren Kundensystem, ein Upgrade mit einem echten Kundenprofil und
eine Berichtsausgabe gegen die Kundendatenbank sind dadurch nicht getestet.
Der direkte Zugriff auf die zuvor verwendete lokale Testdatenbank war für
diesen Fix nicht möglich; die SQL-Änderung wurde kompiliert und im Quellcode
auf weitere feste Datenbankqualifizierungen geprüft.
