<#
    Removes the jegg:// URI scheme registration for the current user.
    Only touches HKCU\Software\Classes\jegg - nothing else.
#>

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$Root = 'HKCU:\Software\Classes\jegg'

if (Test-Path -LiteralPath $Root) {
    Remove-Item -LiteralPath $Root -Recurse -Force
    Write-Host '[+] jegg:// registration removed.' -ForegroundColor Green
} else {
    Write-Host '[i] jegg:// was not registered - nothing to do.' -ForegroundColor Yellow
}

Write-Host '    (jegg-handler.ps1 and jegg-handler.log were left in place.)'
