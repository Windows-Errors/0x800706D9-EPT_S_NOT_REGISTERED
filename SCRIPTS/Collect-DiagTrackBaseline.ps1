# Read-only diagnostic helper. Does not alter service, policy, drivers or telemetry.
param([Parameter(Mandatory)][string]$OutputDirectory)
$ErrorActionPreference = 'Stop'
$folder = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Path $folder -Force | Out-Null
function Save-Text($Name,[scriptblock]$Action) {
    & $Action *>&1 | Out-File -LiteralPath (Join-Path $folder $Name) -Encoding utf8
}
Save-Text 'service.txt' { sc.exe queryex DiagTrack; sc.exe qc DiagTrack; Get-Service DiagTrack,RpcSs,RpcEptMapper,DcomLaunch }
Save-Text 'service-host.txt' { Get-CimInstance Win32_Service -Filter "Name='DiagTrack'" | Select-Object Name,State,StartMode,ProcessId,PathName }
Save-Text 'mitigation.txt' { Get-ProcessMitigation -System | Select-Object -ExpandProperty CFG; Get-ProcessMitigation -Name "$env:SystemRoot\System32\svchost.exe" | Select-Object -ExpandProperty CFG }
Save-Text 'DDV.txt' { if(Get-Module -ListAvailable Microsoft.DiagnosticDataViewer){Import-Module Microsoft.DiagnosticDataViewer;Get-DiagnosticDataViewingSetting}else{'Module not installed in this PowerShell host; not evidence of service failure.'} }
Save-Text 'binary-hash.txt' { Get-FileHash -Algorithm SHA256 "$env:SystemRoot\System32\diagtrack.dll","$env:SystemRoot\System32\ntoskrnl.exe"; Get-AuthenticodeSignature "$env:SystemRoot\System32\diagtrack.dll" | Select-Object Path,Status }
Save-Text 'capture-time.txt' { Get-Date -Format o; [Environment]::OSVersion.VersionString }
Get-ChildItem -LiteralPath $folder -File | Where-Object Name -ne 'SHA256SUMS.csv' | Get-FileHash -Algorithm SHA256 | Export-Csv -LiteralPath (Join-Path $folder 'SHA256SUMS.csv') -NoTypeInformation

