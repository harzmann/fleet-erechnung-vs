# Releaseprüfung 1.1.10 – 08.12.2026

Anwendungsstand 68986a2, Klassenbibliothek fb3cede. Build aus separaten Arbeitskopien.

- Werkstattrechnung 73746 in der lokalen Testdatenbank EHFleet_Fiwa: Validator ACCEPTABLE, 9.824 XML-Bytes, Status Issued, Locked = 1. Blob und Signatur sind verknüpft und der SHA-256 stimmt überein.
- MSI administrativ extrahiert und 268 Paketdateien geprüft. Offline-Bootstrapper für die x86-Desktop-Runtime verifiziert.
- Original-MSI 1.1.9 als Patchbasis extrahiert, 268 Ausgangsdateien gegen das Manifest geprüft. 14 Patchdateien verifiziert. Beschädigtes Paket, Dateisperre und Rücknahme nach Kopierfehler getestet. Kundenspezifische Konfiguration blieb erhalten.

## SHA-256

- EHFleetXRechnung.Setup-1.1.10.zip 2334BD42F565B6B279223D7F67110A79C363BFE39583A09FCFC1F206D33ED00E
- EHFleetXRechnung.Patch-1.1.9-to-1.1.10.zip BE5C0005A3E90BCA7344D596DF780B09230A6A481C0D840450F4BC1B7E3B1044
- EHFleetXRechnung.Setup.msi F6993E6F0C83A8794E95C06E8FA6520B717A413C87E9FBE3792E89BF9518FBCF
