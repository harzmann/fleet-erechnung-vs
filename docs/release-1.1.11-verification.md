# Releaseprüfung 1.1.11 – 16.12.2026

Dieser Bericht dokumentiert die ursprüngliche unsignierte Ausgabe. Für die
anschließend signierte Neuauflage gelten die neuen Prüfsummen und Ergebnisse
aus `docs/release-1.1.11-signed-verification.md`.

## Quellstände und Änderung

- App, Viewer und CLI: 1.1.11.0, Release, win-x86, frameworkabhängig.
- Binärquellstand: `08217fd3b0286766558d6fd446e67e9b992a7452`.
- Klassenbibliothek 1.3.11.1: `fb3cede1c6e232b5d0eb863b2a62966b95afacf6`.
- Gebaut aus separaten, sauberen Git-Arbeitskopien. Die nicht zum Release
  gehörenden Änderungen der ursprünglichen Arbeitskopien sind nicht enthalten.
- Die Berichtsparameterabfrage verwendet `[dbo].[Parameter]` in der Datenbank
  der übergebenen Verbindung statt `[EHFleet].[dbo].[Parameter]`.

## Bestandene Prüfungen

- Vollständiger Release-Rebuild: fünf Projekte erfolgreich, keines fehlgeschlagen.
  Viewer und Klassenbibliothek wurden für .NET Framework 4.8 und .NET 8 gebaut.
  Bestehende Compiler- und Plattformwarnungen wurden nicht im Rahmen dieses Fixes
  bereinigt.
- In beiden gebauten Viewer-DLLs ist die korrigierte Parameterabfrage vorhanden;
  die bisherige SQL-Abfrage mit dem festen Datenbanknamen ist nicht mehr enthalten.
- Weitere feste Datenbankqualifizierungen wurden im Anwendungscode, in SQL-Dateien,
  den Abfragen der Berichtsvorlagen und der Klassenbibliothek nicht gefunden.
  Konfigurierbare Standardverbindungen bleiben als Vorgabewerte vorhanden.
- MSI administrativ extrahiert und alle 268 Dateien per SHA-256 gegen die
  Publish-Ausgaben und zusätzlichen Setup-Eingaben geprüft. Die Klassenbibliothek
  entspricht dem isolierten Release-Build.
- App-/Viewer-/CLI-Dateiversionen, x86-Apphosts und COM-Host, EXE-Verknüpfungen und
  `REINSTALLMODE=emus` geprüft. Product-/Package-IDs sind erneuert, die Upgrade-ID
  bleibt `{3021B662-8FC1-4CA9-BF36-09CF6EBB31D8}`.
- Die MSI-Upgradebereiche erkennen die Ausgangsversion 1.1.10 und schützen vor
  der Installation über neuere Versionen.
- Offline-Bootstrapper: .NET Desktop Runtime 8.0.33 x86, SHA-512 und gültige
  Microsoft-Authenticode-Signatur geprüft.
- CLI-Hilfe erfolgreich gestartet. Die ausgelieferte log4net-DLL besteht beide
  XML-Regressionstests und den RollingFileAppender-Test.
- Original-MSI 1.1.10 separat extrahiert und alle 268 Ausgangsprüfsummen mit dem
  Originalmanifest verglichen. Ein erster Versuch in einem zu langen Pfad
  scheiterte mit MSI-Fehler 1304/1603; die vollständige Extraktion und Prüfung
  in einem kürzeren Temp-Verzeichnis war erfolgreich.
- Kundenpatch 1.1.10 → 1.1.11: Vorprüfung ohne Änderungen, beschädigtes Paket
  abgewiesen, gesperrte Datei erkannt und Rücknahme nach simuliertem Kopierfehler
  erfolgreich. Nach Anwendung stimmen alle 14 Zieldateien mit den erwarteten
  SHA-256-Prüfsummen überein. Kundenspezifische App- und Logkonfiguration blieben
  erhalten.
- Setup, Patch, lose MSI, Bootstrapper und Manifest ins normale Release-Verzeichnis
  kopiert und anhand ihrer Prüfsummen gegen den isolierten Build verglichen.

## Auslieferungsdateien und SHA-256

| Datei | Bytes | SHA-256 |
| --- | ---: | --- |
| EHFleetXRechnung.Setup-1.1.11.zip | 371377463 | `194A74DC5AAD56A8D61B5335D4B11937CD4C6837B429676C8B2D0624EA6E8C98` |
| EHFleetXRechnung.Patch-1.1.10-to-1.1.11.zip | 514933 | `BCD4DEB82C2F4B18181EA645D4FC979667B77561AD3C8C2AAA7467F7C5418738` |
| EHFleetXRechnung.Setup.msi | 316940800 | `B87A6BD1863F389DA9E7BE07ACEFB7E84EFDADF1F6F28A2FF99D7D561A09B95E` |
| setup.exe | 650752 | `D5D7E4A6AD2FDBAE24AFA5438A51A1A79B7CB5C3305281FF9098BADFD8EAC429` |

## Grenzen

Eine administrative Extraktion ist keine ausgeführte Neuinstallation oder ein
Upgrade eines registrierten Produkts. Neuinstallation auf einem leeren System,
Upgrade mit einem echten Kundenprofil und Berichtsausgabe gegen die Kundendatenbank
wurden nicht ausgeführt. Der direkte Zugriff auf die zuvor verwendete lokale
Testdatenbank war für diesen Fix mangels Zugriffsrechten nicht möglich.

Der Kundenpatch setzt unveränderte Programmdateien des Releases 1.1.10 voraus.
Er aktualisiert Dateien, aber nicht die MSI-Produktregistrierung. Für ein regulär
registriertes Update das vollständige Setup verwenden. Die Pakete führen keine
Datenbankmigration durch. Anleitung: `docs/release-1.1.11.md`.
