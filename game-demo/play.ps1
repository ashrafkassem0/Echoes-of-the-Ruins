$ErrorActionPreference = "Stop"
$sdk = "D:\english\sdk\renpy-8.6.2-sdk\renpy.exe"
if (-not (Test-Path $sdk)) {
    Write-Error "Ren'Py not found: $sdk"
}
& $sdk $PSScriptRoot
