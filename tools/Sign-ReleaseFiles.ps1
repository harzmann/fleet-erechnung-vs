[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Directory,
    [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string]$CertificateThumbprint,
    [ValidateSet('CurrentUser','LocalMachine')][string]$StoreLocation = 'CurrentUser',
    [string]$TimestampUrl = 'http://timestamp.digicert.com',
    [ValidateSet('Application','Msi','Bootstrapper')][string]$Scope = 'Application',
    [Parameter(Mandatory)][string]$ReportPath
)
$ErrorActionPreference = 'Stop'
$CertificateThumbprint = $CertificateThumbprint.ToUpperInvariant()
$certificate = Get-Item -LiteralPath "Cert:/$StoreLocation/My/$CertificateThumbprint"
$eku = @($certificate.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.37' } |
    ForEach-Object { $_.EnhancedKeyUsages } | ForEach-Object { $_.Value })
if (-not $certificate.HasPrivateKey -or $eku -notcontains '1.3.6.1.5.5.7.3.3' -or
    $certificate.NotBefore -gt (Get-Date) -or $certificate.NotAfter -le (Get-Date)) {
    throw 'Ein gültiges Codesignatur-Zertifikat mit privatem Schlüssel wird benötigt.'
}
$uri = [Uri]$TimestampUrl
if (-not $uri.IsAbsoluteUri -or $uri.Scheme -notin @('http','https')) { throw 'Ungültiger RFC-3161-Zeitstempelserver.' }
$signTool = Get-Command signtool.exe -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
if (-not $signTool) {
    $sdk = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\bin'
    $architecture = if ([Environment]::Is64BitOperatingSystem) { 'x64' } else { 'x86' }
    $signTool = Get-ChildItem -LiteralPath $sdk -Directory | Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } |
        Sort-Object { [version]$_.Name } -Descending | ForEach-Object { Join-Path $_.FullName "$architecture\signtool.exe" } |
        Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
if (-not $signTool) { throw 'SignTool aus dem Windows SDK wurde nicht gefunden.' }
$root = (Resolve-Path -LiteralPath $Directory).Path
$names = switch ($Scope) {
    'Application' { @('EHFleetXRechnung.App.exe','EHFleetXRechnung.App.dll','EHFleetXRechnung.Viewer.dll',
        'EHFleetXRechnung.Viewer.comhost.dll','ehfleet_classlibrary.dll','EHFleetXRechnung.CliTester.exe',
        'EHFleetXRechnung.CliTester.dll','FleetXRechnungHybridViewer.exe') }
    'Msi' { @('EHFleetXRechnung.Setup.msi') }
    'Bootstrapper' { @('setup.exe') }
}
$files = @($names | Where-Object { Test-Path -LiteralPath (Join-Path $root $_) -PathType Leaf })
if (-not $files.Count) { throw "Keine eigenen Dateien zum Signieren in $root ($Scope)." }
$previous = @{}
if (Test-Path -LiteralPath $ReportPath) {
    foreach ($entry in (Get-Content -LiteralPath $ReportPath -Raw | ConvertFrom-Json).Files) { $previous[$entry.Path] = $entry }
}
$original = @{}
$toSign = @()
foreach ($name in $files) {
    $file = Join-Path $root $name
    $hash = (Get-FileHash -LiteralPath $file).Hash
    $signature = Get-AuthenticodeSignature -LiteralPath $file
    $record = $previous[$name]
    if ($signature.Status -eq 'Valid' -and
        $signature.SignerCertificate.Thumbprint -eq $CertificateThumbprint -and $signature.TimeStamperCertificate) {
        $original[$name] = if ($record -and $record.SignedSHA256 -eq $hash) { $record.OriginalSHA256 } else { $hash }
    } else {
        $original[$name] = $hash
        $toSign += $file
    }
}
if ($toSign.Count) {
    $arguments = @('sign','/sha1',$CertificateThumbprint,'/s','My','/fd','SHA256',
        '/tr',$TimestampUrl,'/td','SHA256','/d','EHFleet XRechnung')
    if ($StoreLocation -eq 'LocalMachine') { $arguments += '/sm' }
    & $signTool @arguments @toSign
    if ($LASTEXITCODE -ne 0) { throw 'Authenticode-Signierung oder Zeitstempel fehlgeschlagen.' }
}
$results = foreach ($name in $files) {
    $file = Join-Path $root $name
    & $signTool verify /pa /all $file | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Authenticode-Prüfung fehlgeschlagen: $name" }
    $signature = Get-AuthenticodeSignature -LiteralPath $file
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ne $CertificateThumbprint -or
        -not $signature.TimeStamperCertificate) { throw "Signatur oder Zeitstempel ungültig: $name" }
    [pscustomobject]@{ Path=$name; OriginalSHA256=$original[$name]; SignedSHA256=(Get-FileHash -LiteralPath $file).Hash;
        CertificateThumbprint=$signature.SignerCertificate.Thumbprint; Signer=$signature.SignerCertificate.Subject;
        TimestampSigner=$signature.TimeStamperCertificate.Subject }
}
New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($ReportPath))) -Force | Out-Null
@{ CertificateThumbprint=$CertificateThumbprint; TimestampUrl=$TimestampUrl; Files=@($results) } |
    ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $ReportPath -Encoding UTF8
Write-Host "Authenticode: $(@($results).Count) Dateien mit SHA-256 und RFC-3161-Zeitstempel geprüft."
