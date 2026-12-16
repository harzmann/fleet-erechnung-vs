# Authenticode-Signierung

Release-Setups werden mit einem gültigen Codesignatur-Zertifikat aus dem
Windows-Zertifikatsspeicher signiert. Der private Schlüssel kann auf dem
USB-Token bleiben; er wird weder exportiert noch in das Repository kopiert.
Eine Token-PIN wird ausschließlich im Dialog des Kryptografieanbieters eingegeben.

## Release erstellen

```powershell
./tools/Build-Setup.ps1 -CertificateThumbprint '<40-stelliger Thumbprint>' -RestoreSources 'https://api.nuget.org/v3/index.json'
```

Alternativ den öffentlichen Thumbprint über `EHFLEET_SIGNING_THUMBPRINT` setzen.
Standard ist der persönliche Speicher des ausführenden Benutzers (`CurrentUser\My`).
Für ein Zertifikat im Computerspeicher `-StoreLocation LocalMachine` verwenden.
`-TimestampUrl` kann einen anderen RFC-3161-Server angeben; der Standard ist
`http://timestamp.digicert.com`. Signatur und Zeitstempel verwenden SHA-256.

Benötigt werden SignTool aus dem Windows SDK, die vorhandenen Build-Werkzeuge,
der erreichbare Zeitstempelserver und gegebenenfalls das entsperrte USB-Token.
Fehlt das Zertifikat, ist es abgelaufen oder scheitert eine Signatur bzw. deren
Prüfung, wird der Build abgebrochen. Es gibt keinen stillen unsignierten Ersatz.

## Reihenfolge

1. Der externe eigene Hybrid-Viewer wird als Kopie im Staging signiert.
2. `AuthenticodeSigning.targets` signiert die eigenen generierten Build-Dateien
   von App, Viewer, Klassenbibliothek, COM-Host und CLI, bevor sie veröffentlicht
   und verpackt werden. Die Dateipfade des SDK und damit die MSI-Komponenten-IDs
   bleiben erhalten. Bereits gültig mit demselben
   Zertifikat und Zeitstempel signierte Dateien werden erhalten.
3. Das MSI wird nach allen Änderungen durch `Finalize-Setup.ps1` signiert.
4. Der Offline-Bootstrapper wird aus dem signierten MSI erstellt und danach signiert.
5. `Verify-Setup.ps1` extrahiert das MSI, prüft alle Nutzdateien und kontrolliert
   Herausgeber, Gültigkeit und Zeitstempel der acht eigenen PE-Dateien sowie von
   MSI und Bootstrapper. Erst dann werden Manifest und Setup-ZIP erzeugt.
6. Anschließend den Dateipatch mit `Build-CustomerPatch.ps1` aus den signierten
   Nutzdateien erstellen und mit `Test-CustomerPatch.ps1` gegen die Originalbasis
   prüfen. Der Patch enthält damit dieselben signierten Programme wie das MSI.

Fremdherstellerdateien werden nicht mit dem eigenen Zertifikat neu signiert.
Die enthaltene Microsoft-Laufzeit behält ihre geprüfte Microsoft-Signatur.
Das ZIP ist ein Transportarchiv; die Authenticode-Signaturen befinden sich in
den Programmdateien und Installern. Seine Integrität wird zusätzlich über die
ausgelieferten SHA-256-Prüfsummen kontrolliert.

## Prüfung und Herkunft

`Sign-ReleaseFiles.ps1` protokolliert die SHA-256-Prüfsumme vor und nach dem
Signieren unter `EHFleetXRechnung.Setup/staging/signatures`. Dadurch kann die
signierte Klassenbibliothek der ursprünglichen, unveränderten Build-Ausgabe
zugeordnet werden. Die Kontrolle wiederholt sich gegen die tatsächlichen
MSI-Dateien. Der Release-Manifest enthält die Signaturinformationen und die
Prüfsummen der endgültigen Dateien. Manuell prüfen:

```powershell
Get-AuthenticodeSignature '.\setup.exe'
Get-AuthenticodeSignature '.\EHFleetXRechnung.Setup.msi'
signtool.exe verify /pa /all '.\setup.exe'
```

Nachträgliche Änderungen an signierten EXE-/DLL- oder MSI-Dateien sind zu
vermeiden. Jede Paketänderung erfordert erneute Signierung und neue Prüfsummen.
Die bestehenden Strong-Name-Schlüssel ersetzen keine Authenticode-Signatur.

Die signierte Neuauflage bleibt bei Version 1.1.11 mit unverändertem ProductCode
und neuer PackageCode-ID. Bereits installierte unsignierte 1.1.11 benötigt die
in `release-1.1.11.md` beschriebene Wartungsinstallation; der Dateipatch setzt
weiterhin die Originalversion 1.1.10 voraus. Der zusätzliche Git-Tag
`v1.1.11-signed` unterscheidet die signierte Auslieferung von der ursprünglichen.

Referenzen: [Microsoft SignTool](https://learn.microsoft.com/en-us/windows/win32/seccrypto/signtool),
[signierte MSI-Pakete](https://learn.microsoft.com/en-us/windows/win32/msi/authoring-a-fully-verified-signed-installation),
[Wartungsinstallation](https://learn.microsoft.com/en-us/windows/win32/msi/applying-small-updates-by-reinstalling-the-product),
[REINSTALLMODE](https://learn.microsoft.com/en-us/windows/win32/msi/reinstallmode).
