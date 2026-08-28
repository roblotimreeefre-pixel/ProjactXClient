<#
    Registers the jegg:// URI scheme for the CURRENT USER only (HKCU) -
    no administrator rights required.

    Run:  powershell -NoProfile -ExecutionPolicy Bypass -File install-protocol.ps1
    or just double-click install-protocol.cmd
#>

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$Handler    = Join-Path $ScriptDir 'jegg-launcher.exe'
$RfdExe     = Join-Path $ScriptDir 'RFD.exe'

$Root = 'HKCU:\Software\Classes\jegg'

foreach ($needed in @($Handler, $RfdExe)) {
    if (-not (Test-Path -LiteralPath $needed)) {
        Write-Host "[!] Not found: $needed" -ForegroundColor Red
        exit 1
    }
}

# The GUI launcher shows a bootstrapper window - no console flashes up.
$command = '"{0}" "%1"' -f $Handler

# An older build may already own jegg:// here, pointing at a handler that no
# longer exists (jegg-handler.ps1, or a launcher in another directory).  Wipe
# the key before writing it, so a reinstall over the top really does re-point
# the protocol and leaves nothing stale behind.
if (Test-Path -LiteralPath $Root) {
    $previous = (Get-ItemProperty -LiteralPath "$Root\shell\open\command" -Name '(Default)' `
                     -ErrorAction SilentlyContinue).'(Default)'
    if ($previous) { Write-Host ("[*] replacing the existing handler: " + $previous) -ForegroundColor Yellow }
    Remove-Item -LiteralPath $Root -Recurse -Force
}

New-Item -Path $Root -Force | Out-Null
New-Item -Path "$Root\DefaultIcon" -Force | Out-Null
New-Item -Path "$Root\shell\open\command" -Force | Out-Null

Set-ItemProperty -Path $Root -Name '(Default)'    -Value 'URL:jegg Protocol'
Set-ItemProperty -Path $Root -Name 'URL Protocol' -Value ''
Set-ItemProperty -Path "$Root\DefaultIcon"        -Name '(Default)' -Value ('{0},0' -f $Handler)
Set-ItemProperty -Path "$Root\shell\open\command" -Name '(Default)' -Value $command

Write-Host ''
# Windows lets a user pin a protocol to one program; that choice wins over the
# registration above and would keep sending jegg:// links to the old handler.
$choice = 'HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\jegg'
if (Test-Path -LiteralPath $choice) {
    Remove-Item -LiteralPath $choice -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host '[*] cleared the stale jegg:// UserChoice association' -ForegroundColor Yellow
}

Write-Host '[+] jegg:// registered for the current user.' -ForegroundColor Green
Write-Host ("    handler : " + $Handler)
Write-Host ("    command : " + $command)
Write-Host ("    log     : " + (Join-Path $env:LOCALAPPDATA 'JEGG\jegg-launcher.log'))
Write-Host ''
Write-Host '    Test it from a browser with a link like:'
Write-Host '      jegg://play?host=jegg.lol&port=2005&code=0123456789abcdef'
Write-Host ''
Write-Host '    To remove: uninstall-protocol.cmd'
Write-Host ''
