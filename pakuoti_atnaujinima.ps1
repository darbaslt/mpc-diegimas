# Sukuria MPC_atnaujinimas.exe: slaptažodžiu užšifruotą WinRAR SFX su failais iš atnaujinimo_failai.txt.
# Slaptažodį WinRAR paklausia du kartus (jis nerodomas ir niekur neįrašomas).
# Apache ir MySQL stabdyti nereikia: duomenų bazė į atnaujinimą nededama.

param(
    [string]$Isvestis = 'C:\MPC_paketas\MPC_atnaujinimas.exe',
    [string]$Versija  = (Get-Date -Format 'yyyy-MM-dd')
)

$ErrorActionPreference = 'Stop'
$X     = 'C:\xampp'
$Rar   = 'C:\Program Files\WinRAR\Rar.exe'
$Sfx   = 'C:\Program Files\WinRAR\Default64.SFX'
$Darbo = Join-Path $env:TEMP 'mpc_atnaujinimas_pakuote'

Write-Host "=== MPC atnaujinimo kūrimas ($Versija) ===" -ForegroundColor Cyan

$failai = @(Get-Content "$X\mpc_diegimas\atnaujinimo_failai.txt" -Encoding UTF8 |
            ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') })
$truksta = @($failai | Where-Object { -not (Test-Path -LiteralPath (Join-Path $X $_)) })
if ($truksta.Count -gt 0) { throw ('Nerasti failai: ' + ($truksta -join ', ')) }

if (Test-Path $Darbo) { Remove-Item $Darbo -Recurse -Force }
foreach ($f in $failai) {
    $i = Join-Path $Darbo $f
    New-Item -ItemType Directory -Force -Path (Split-Path $i) | Out-Null
    Copy-Item -LiteralPath (Join-Path $X $f) -Destination $i
}
Set-Content -Path (Join-Path $Darbo 'versija.txt') -Value $Versija -Encoding ASCII
Write-Host "Paruošta failų: $($failai.Count)"

New-Item -ItemType Directory -Force -Path (Split-Path $Isvestis) | Out-Null
if (Test-Path $Isvestis) { Remove-Item $Isvestis }

Write-Host ''
Write-Host 'Įveskite archyvo slaptažodį du kartus (rašant jis nerodomas).' -ForegroundColor Yellow
try {
    & $Rar a -r -ep1 -ma5 -m5 -hp -idc "-sfx$Sfx" "-z$X\mpc_diegimas\sfx_atnaujinimas.txt" $Isvestis "$Darbo\*"
    $kodas = $LASTEXITCODE
}
finally {
    # Darbo aplanke yra programos failai su prisijungimais, todėl jis visada ištrinamas.
    Remove-Item $Darbo -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
if ($kodas -eq 0 -and (Test-Path $Isvestis)) {
    Write-Host ('Paruošta: {0} ({1:N0} KB)' -f $Isvestis, ((Get-Item $Isvestis).Length / 1KB)) -ForegroundColor Green
}
else { Write-Host "WinRAR baigė su klaida (kodas $kodas)." -ForegroundColor Yellow }
