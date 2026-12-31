$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $dll = [System.Management.Automation.PowerShell].Assembly.Location
    & "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:anycpu /optimize+ /out:DownloadsOrganizer.exe "/reference:$dll" /resource:Organizer.ps1 /resource:Tests.ps1 /resource:App.ps1 Organizer.cs
    if ($LASTEXITCODE) { throw 'Build failed' }
    $process = Start-Process .\DownloadsOrganizer.exe -WindowStyle Hidden -ArgumentList '--self-test' -PassThru -Wait -RedirectStandardError self-test.log
    if ($process.ExitCode) { Get-Content self-test.log; throw "Test failed $($process.ExitCode)" }
    'PASS - executable self-test'
    Get-FileHash .\DownloadsOrganizer.exe
} finally { Pop-Location }
