# Signierte Neuauflage 1.1.11 – Prüfung vom 16.12.2026

Diese Auslieferung ersetzt die ursprünglich unsignierten Pakete von 1.1.11.
Die Versionsnummer bleibt 1.1.11; der zusätzliche Release-Tag ist
`v1.1.11-signed`. Die ursprüngliche Auslieferung und ihr Tag bleiben als
historischer Stand erhalten.

## Quellstände und Zertifikat

- Binärquellstand: `25d4071dcaaeba6802f77ce940e7650c2e5b69c5`.
- Klassenbibliothek 1.3.11.1: `fb3cede1c6e232b5d0eb863b2a62966b95afacf6`.
- App, Viewer und CLI: 1.1.11.0, Release, win-x86, frameworkabhängig.
- Build aus sauberen, separaten Git-Arbeitskopien.
- Herausgeber: **eh-systemhaus e.K.**, GlobalSign GCC R45 CodeSigning CA 2020.
- Codesignatur-Zertifikat: `48C3A93D92E6ED98D070851BE84A43506A5C8C49`,
  gültig bis 02.03.2027. Der private Schlüssel blieb auf dem USB-Token.
- SHA-256-Authenticode mit RFC-3161-Zeitstempel. Neue Zeitstempel wurden über
  DigiCert angefordert. Die bereits gültige Signatur des Hybrid-Viewers mit
  demselben Zertifikat und GlobalSign-Zeitstempel wurde erhalten.

## Bestandene Prüfungen

- Fünf Projekte erfolgreich neu gebaut, keines fehlgeschlagen. Bestehende
  Compiler-/Plattformwarnungen wurden nicht im Rahmen der Signierung bereinigt.
- Eigene generierte Build-Dateien vor Veröffentlichung und Verpackung signiert.
  Damit verwendet Installer Projects signierte Dateien bei unveränderten
  SDK-Dateipfaden. Die fünf App-Publish-Kopien entsprechen ihren signierten
  Build-Eingaben exakt.
- Alle 268 administrativ extrahierten MSI-Dateien entsprechen per SHA-256 dem
  aktuellen Publish-/Staging-Stand. Die Klassenbibliothek wurde zusätzlich dem
  isolierten Build und ihrem Signierbericht zugeordnet.
- Zehn ausgelieferte Dateien mit gültiger Signatur des erwarteten Herausgebers
  und vorhandenem Zeitstempel geprüft: App-EXE/-DLL, Viewer-DLL, COM-Host,
  Klassenbibliothek, CLI-EXE/-DLL, Hybrid-Viewer, MSI und `setup.exe`.
- Die Signierhilfe prüft mit `signtool verify /pa /all`; die anschließende
  Paketprüfung kontrolliert die Signaturen erneut an den ausgelieferten Dateien.
- Eine gezielt veränderte signierte Testkopie wurde als `HashMismatch` abgewiesen.
- Alle 268 MSI-Komponenten-IDs stimmen mit der ursprünglichen unsignierten
  1.1.11 überein. ProductCode und UpgradeCode bleiben unverändert; der neue
  PackageCode lautet `{6B3B84A7-079E-449E-94A3-2B3E9E7B7A21}`.
- CLI-Hilfe gestartet; beide log4net-XML-Regressionstests und RollingFileAppender
  erfolgreich. Microsoft-Signatur und SHA-512 der Offline-Laufzeit geprüft.
- Dateipatch gegen die zuvor anhand aller 268 Prüfsummen bestätigte Originalbasis
  1.1.10 getestet: beschädigtes Paket abgewiesen, Dateisperre erkannt, Rücknahme
  nach Kopierfehler erfolgreich und Kundenkonfiguration erhalten. Alle 14
  Patchdateien haben nach Anwendung die erwarteten SHA-256-Prüfsummen.
- Nach dem Patch besitzen alle acht eigenen PE-Dateien gültige Signaturen und
  Zeitstempel sowie die identischen SHA-256-Werte der MSI-Auslieferung.
- Die ins normale Release-Verzeichnis kopierten Pakete, MSI, Bootstrapper und
  das Manifest wurden gegen die isolierten Build-Ausgaben per SHA-256 verglichen.

## Auslieferungsdateien und SHA-256

| Datei | Bytes | SHA-256 |
| --- | ---: | --- |
| EHFleetXRechnung.Setup-1.1.11.zip | 371438488 | `25921F7CC17150AE1B1756A801A8D061A6811F6B38B2BED6EE767E6A9B2548B9` |
| EHFleetXRechnung.Patch-1.1.10-to-1.1.11.zip | 573922 | `0EF79DA667B8C93D99B2B702E93C6BC9DE459E222E65EE225E9707FFCFC57A4B` |
| EHFleetXRechnung.Setup.msi | 316985344 | `22C5674E2F456B0CF0FA3B450A1C52F516964D1F3F21900DE02598244DC618BF` |
| setup.exe | 661400 | `EC658C2888DD57CED75F6D9BF96553EEA6DF37A252E6EEDEFE4F10FCF5F174E2` |

## Installation und Grenzen

Für Neuinstallation oder Upgrade von 1.1.10 das vollständige Setup-ZIP entpacken
und `setup.exe` starten. Für eine bereits installierte unsignierte 1.1.11 die
Wartungsinstallation aus `docs/release-1.1.11.md` verwenden. Der Dateipatch ist
ausschließlich für die Originalversion 1.1.10 bestimmt und aktualisiert keine
MSI-Produktregistrierung.

Eine tatsächliche Neuinstallation, Wartungsinstallation oder ein Upgrade eines
registrierten Produkts wurde hier nicht ausgeführt. Die Prüfung umfasst die
administrative MSI-Extraktion und den Dateipatch auf einer extrahierten Basis.
Kundendatenbank, Rechnungsausgabe, Versand und produktive Festschreibung wurden
durch diesen Signiertest nicht verändert oder erneut fachlich geprüft.

ZIP-Dateien sind Transportarchive; Authenticode schützt die Programme und die
Installer darin. Weitere Angaben: `docs/signing.md` und `release-manifest.json`.
