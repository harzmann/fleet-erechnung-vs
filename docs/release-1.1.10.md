# EHFleet XRechnung 1.1.10

Der Export speichert XML, Signatur und Belegstatus gemeinsam. Zeitwerte werden mit Millisekunden an SQL Server übergeben. Schlägt ein Schritt fehl, bricht der Export mit Angabe des Schritts ab.

Für die vollständige Installation das Setup-ZIP entpacken und setup.exe starten. Für eine unveränderte Installation 1.1.9 steht der Dateipatch auf 1.1.10 bereit. Die Anwendung vorher schließen. Im entpackten Patch zuerst Apply-CustomerPatch.ps1 mit -InstallDirectory und -VerifyOnly ausführen, anschließend mit demselben Installationspfad ohne -VerifyOnly. Für die Aktualisierung der MSI-Produktregistrierung das vollständige Setup verwenden.
