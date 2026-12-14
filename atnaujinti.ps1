# MPC atnaujinimas iš MPC_atnaujinimas.exe.
# Archyvas išsipakuoja į C:\xampp_atnaujinimas (ta pati aplankų tvarka kaip C:\xampp), tada šis skriptas:
#   patikrina, ar C:\xampp yra naujoji MPC versija (XAMPP 8.2 / PHP 8, pirmą kartą įkelta į GitHub 2026-12-02),
#   išsaugo keičiamus failus į C:\xampp\mpc_backup\atnaujinimas_DATA, įrašo naujus,
#   patikrina PHP sintaksę (nepavykus viską grąžina atgal) ir įrašo versiją į C:\xampp\mpc_versija.txt.
#
#   -Tikslas    kitas XAMPP aplankas (bandymams)
#   -Saltinis   kitas išpakuoto atnaujinimo aplankas (bandymams)

param(
    [string]$Tikslas  = 'C:\xampp',
    [string]$Saltinis = (Split-Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = 'Stop'
try { $Host.UI.RawUI.WindowTitle = 'MPC atnaujinimas' } catch {}

function Klausti([string]$klausimas) {
    $a = Read-Host ($klausimas + ' (T/N)')
    return ($a -match '^[TtYy]')
}
function Baigti([int]$kodas) {
    Write-Host ''
    Read-Host 'Spauskite Enter, kad uždarytumėte langą' | Out-Null
    exit $kodas
}
# Išpakuotame atnaujinime yra programos failai su prisijungimais, todėl jis ištrinamas
# ir sėkmingai baigus, ir atsisakius (atnaujinimą visada galima paleisti iš naujo iš exe).
function Isvalyti {
    if ($Saltinis -like 'C:\xampp_atnaujinimas*' -and (Test-Path -LiteralPath $Saltinis)) {
        Remove-Item -LiteralPath $Saltinis -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $Saltinis) {
            Write-Host "  [!!]  Nepavyko ištrinti $Saltinis, ištrinkite jį ranka." -ForegroundColor Yellow
        }
    }
}
function Atsisakyti([string[]]$eilutes) {
    Write-Host ''
    $eilutes | ForEach-Object { Write-Host ('  ' + $_) -ForegroundColor Yellow }
    Write-Host ''
    Write-Host '  Nieko nepakeista.' -ForegroundColor Yellow
    Isvalyti
    Baigti 1
}

Set-Location 'C:\'
[Environment]::CurrentDirectory = 'C:\'
$Tikslas  = [IO.Path]::GetFullPath($Tikslas).TrimEnd('\')
$Saltinis = [IO.Path]::GetFullPath($Saltinis).TrimEnd('\')

Write-Host ''
Write-Host '=== MPC programos atnaujinimas ===' -ForegroundColor Cyan

# --- Atnaujinimo failai ---
$versijosFailas = Join-Path $Saltinis 'versija.txt'
$sarasas        = Join-Path $Saltinis 'mpc_diegimas\atnaujinimo_failai.txt'
if ($Saltinis -eq $Tikslas -or -not (Test-Path $versijosFailas) -or -not (Test-Path $sarasas)) {
    Atsisakyti @('Šis skriptas paleidžiamas tik iš MPC_atnaujinimas.exe.',
                 'Atsisiųskite MPC_atnaujinimas.exe ir paleiskite jį.')
}
$versija = (Get-Content $versijosFailas -TotalCount 1).Trim()
$failai  = @(Get-Content $sarasas -Encoding UTF8 | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') })
# Sąraše leidžiami tik santykiniai keliai C:\xampp viduje.
$blogi = @($failai | Where-Object { [IO.Path]::IsPathRooted($_) -or $_ -match '(^|[\\/])\.\.([\\/]|$)' -or $_ -match ':' })
if ($blogi.Count -gt 0) {
    Atsisakyti (@('Atnaujinimo sąraše netinkami keliai:') + ($blogi | ForEach-Object { '  ' + $_ }))
}
$truksta = @($failai | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Saltinis $_)) })
if ($truksta.Count -gt 0) {
    Atsisakyti (@('Atnaujinimo archyvas nepilnas, trūksta:') + ($truksta | ForEach-Object { '  ' + $_ }) +
                @('Atsisiųskite MPC_atnaujinimas.exe iš naujo.'))
}
Write-Host "  Atnaujinimas iki versijos $versija ($($failai.Count) failai)"

# --- Versijos apsauga ---
# Atnaujinimas tinka tik XAMPP 8.2 / PHP 8 MPC versijai (pirmą kartą įkelta į GitHub 2026-12-02).
# Senojo XAMPP 1.8.1 / PHP 5.4 jis neatnaujina: ten reikia pilno MPC_diegimas.exe.
$mpc = Join-Path $Tikslas 'htdocs\mpc\application\controllers\IndexController.php'
$php = Join-Path $Tikslas 'php\php.exe'
if (-not (Test-Path $mpc) -or -not (Test-Path $php)) {
    Atsisakyti @("Aplanke $Tikslas nerasta MPC programa.",
                 'Pirmiausia įdiekite MPC su MPC_diegimas.exe.')
}
$phpTekstas = (Get-Item $php).VersionInfo.FileVersion
$phpVersija = if ($phpTekstas -match '^(\d+)\.(\d+)') { [version]"$($Matches[1]).$($Matches[2])" } else { [version]'0.0' }
if ($phpVersija.Major -lt 8) {
    $rodoma = if ($phpTekstas) { $phpTekstas } else { 'nežinoma' }
    Atsisakyti @("Šiame kompiuteryje senoji MPC versija (PHP $rodoma).",
                 'Atnaujinimas skirtas tik naujajai versijai (XAMPP 8.2 / PHP 8).',
                 'Įdiekite pilną MPC_diegimas.exe: jis perkels seną XAMPP į C:\xampp_senas ir įdiegs naują.')
}
Write-Host "  [OK]  Rasta naujoji MPC versija (PHP $phpTekstas)" -ForegroundColor Green

$zyme = Join-Path $Tikslas 'mpc_versija.txt'
if (Test-Path $zyme) {
    $dabartine = (Get-Content $zyme -TotalCount 1).Trim()
    if ([string]::CompareOrdinal($dabartine, $versija) -gt 0) {
        Atsisakyti @("Šiame kompiuteryje jau naujesnė versija ($dabartine) nei atnaujinimas ($versija).")
    }
    if ($dabartine -eq $versija -and -not (Klausti "  Versija $versija jau įdiegta. Įrašyti dar kartą?")) {
        Atsisakyti @('Atnaujinimas atšauktas.')
    }
}

# --- Teisės rašyti ---
$bandymas = Join-Path $Tikslas 'htdocs\mpc\.rasymo_bandymas'
try { Set-Content -Path $bandymas -Value 'x' -ErrorAction Stop; Remove-Item $bandymas -ErrorAction SilentlyContinue; $galimaRasyti = $true }
catch { $galimaRasyti = $false }
if (-not $galimaRasyti) {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
    if ($admin) { Atsisakyti @("Nepavyksta rašyti į $Tikslas. Uždarykite atidarytus MPC failus ir bandykite dar kartą.") }
    $arg = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"",
             '-Tikslas', "`"$Tikslas`"", '-Saltinis', "`"$Saltinis`"")
    try {
        Write-Host '  Reikia administratoriaus teisių, Windows paklaus leidimo...'
        Start-Process powershell -Verb RunAs -WorkingDirectory 'C:\' -ArgumentList $arg
        exit 0
    }
    catch { Atsisakyti @('Atnaujinimui reikia administratoriaus teisių. Paleiskite iš naujo ir spauskite Taip.') }
}

# --- Naujienos ---
$naujienos = Join-Path $Saltinis 'mpc_diegimas\NAUJIENOS.txt'
if (Test-Path $naujienos) {
    Write-Host ''
    Get-Content $naujienos -Encoding UTF8 | ForEach-Object { Write-Host ('  ' + $_) }
}
Write-Host ''
if (-not (Klausti '  Atnaujinti MPC dabar? Duomenų bazė ir dokumentai nekeičiami.')) { Atsisakyti @('Atnaujinimas atšauktas.') }

# --- Atsarginė kopija ---
$kopija = Join-Path $Tikslas ('mpc_backup\atnaujinimas_' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$nauji  = @()
foreach ($f in $failai) {
    $dabar = Join-Path $Tikslas $f
    if (Test-Path -LiteralPath $dabar) {
        $kur = Join-Path $kopija $f
        New-Item -ItemType Directory -Force -Path (Split-Path $kur) | Out-Null
        Copy-Item -LiteralPath $dabar -Destination $kur -Force
    }
    else { $nauji += $f }
}
Write-Host ''
Write-Host "  [OK]  Seni failai išsaugoti: $kopija" -ForegroundColor Green

function Grazinti {
    foreach ($f in $failai) {
        $kur = Join-Path $kopija $f
        if (Test-Path -LiteralPath $kur) { Copy-Item -LiteralPath $kur -Destination (Join-Path $Tikslas $f) -Force }
    }
    foreach ($f in $nauji) { Remove-Item -LiteralPath (Join-Path $Tikslas $f) -Force -ErrorAction SilentlyContinue }
}

# --- Įrašymas ---
try {
    foreach ($f in $failai) {
        $is = Join-Path $Saltinis $f
        $i  = Join-Path $Tikslas $f
        New-Item -ItemType Directory -Force -Path (Split-Path $i) | Out-Null
        Copy-Item -LiteralPath $is -Destination $i -Force
        if ((Get-FileHash -LiteralPath $is).Hash -ne (Get-FileHash -LiteralPath $i).Hash) { throw "Failas įrašytas netiksliai: $f" }
    }
}
catch {
    Grazinti
    Atsisakyti @("Nepavyko įrašyti failų: $($_.Exception.Message)", 'Seni failai grąžinti atgal.')
}
Write-Host "  [OK]  Įrašyti nauji failai ($($failai.Count))" -ForegroundColor Green

# --- PHP sintaksės patikra ---
# PowerShell 5.1 programos klaidų išvestį paverčia klaidomis, todėl čia jos nestabdo skripto.
$ErrorActionPreference = 'Continue'
$phpVeikia = $false
try { & $php -v 2>$null | Out-Null; $phpVeikia = ($LASTEXITCODE -eq 0) } catch {}
if ($phpVeikia) {
    $klaidos = @()
    foreach ($f in ($failai | Where-Object { $_ -match '\.(php|phtml)$' })) {
        $rez = & $php -n -l (Join-Path $Tikslas $f) 2>&1
        if ($LASTEXITCODE -ne 0) { $klaidos += "$f`: $(($rez | Out-String).Trim())" }
    }
    if ($klaidos.Count -gt 0) {
        Grazinti
        Atsisakyti (@('PHP rado klaidų naujuose failuose, seni failai grąžinti atgal:') + $klaidos)
    }
    Write-Host '  [OK]  PHP failų sintaksė tvarkinga' -ForegroundColor Green
}
else { Write-Host '  [!!]  PHP nepasileido, sintaksė nepatikrinta (paleiskite diegti.bat)' -ForegroundColor Yellow }

Set-Content -Path $zyme -Value $versija -Encoding ASCII
Write-Host "  [OK]  MPC atnaujintas iki $versija" -ForegroundColor Green

Isvalyti

Write-Host ''
Write-Host '  Apache ir MySQL perkrauti nereikia.'
Write-Host '  Naršyklėje atnaujinkite MPC puslapį su Ctrl+F5, kad įsikeltų naujas dizainas.'
Write-Host ''
Write-Host "  Jei kas nors neveikia, seni failai yra $kopija" -ForegroundColor DarkGray
Write-Host '  (nukopijuokite juos atgal į C:\xampp ta pačia aplankų tvarka).' -ForegroundColor DarkGray
Baigti 0
