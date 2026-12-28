# Installs the manifest with Scoop and tries it. Only for CI: it installs Scoop for this user.
$ErrorActionPreference = 'Stop'
Invoke-RestMethod https://get.scoop.sh -OutFile "$env:TEMP\scoop.ps1"
& "$env:TEMP\scoop.ps1" -RunAsAdmin
$env:PATH = "$HOME\scoop\shims;$env:PATH"
scoop install "$PSScriptRoot\bucket\gambit.json"
$said = gambit --version
$wanted = (Get-Content "$PSScriptRoot\bucket\gambit.json" | ConvertFrom-Json).version
if ($said -ne "gambit $wanted") { throw "Got '$said', wanted 'gambit $wanted'" }
$said
