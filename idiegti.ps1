# MPC diegimas iš MPC_diegimas.exe.
# Archyvas išsipakuoja į C:\xampp_naujas, tada šis skriptas:
#   parodo naujienas -> sustabdo seną XAMPP -> C:\xampp pervadina į C:\xampp_senas ->
#   C:\xampp_naujas pervadina į C:\xampp -> paprašo parašo kortelės -> paleidžia diegti.ps1.
#
#   -Naujas / -Tikslas   kiti aplankai (bandymams)
#   -BeDiegti            nepaleisti diegti.ps1 (bandymams)

param(
    [string]$Naujas  = 'C:\xampp_naujas',
    [string]$Tikslas = 'C:\xampp',
    [switch]$BeDiegti
)

$ErrorActionPreference = 'Stop'
try { $Host.UI.RawUI.WindowTitle = 'MPC diegimas' } catch {}

function Klausti([string]$klausimas) {
    $a = Read-Host ($klausimas + ' (T/N)')
    return ($a -match '^[TtYy]')
}
function Baigti([int]$kodas) {
    Write-Host ''
    Read-Host 'Spauskite Enter, kad uždarytumėte langą' | Out-Null
    exit $kodas
}
function Pervadinti([string]$is, [string]$i) {
    for ($k = 1; $k -le 10; $k++) {
        try { Rename-Item -LiteralPath $is -NewName (Split-Path $i -Leaf) -ErrorAction Stop; return $true }
        catch { Start-Sleep -Seconds 2 }
    }
    return $false
}

# Pervadinti aplanką C:\ šaknyje gali reikėti administratoriaus teisių.
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    $arg = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"",
             '-Naujas', "`"$Naujas`"", '-Tikslas', "`"$Tikslas`"")
    if ($BeDiegti) { $arg += '-BeDiegti' }
    try {
        Start-Process powershell -Verb RunAs -WorkingDirectory 'C:\' -ArgumentList $arg
        exit 0
    }
    catch {
        Write-Host 'Diegimui reikia administratoriaus teisių (Windows paklaus leidimo). Paleiskite iš naujo ir spauskite Taip.' -ForegroundColor Yellow
        Baigti 1
    }
}
Set-Location 'C:\'
[Environment]::CurrentDirectory = 'C:\'

Write-Host ''
Write-Host '=== MPC programos diegimas ===' -ForegroundColor Cyan
$naujienos = Join-Path $Naujas 'mpc_diegimas\NAUJIENOS.txt'
if (-not (Test-Path $naujienos)) { $naujienos = Join-Path $Tikslas 'mpc_diegimas\NAUJIENOS.txt' }
if (Test-Path $naujienos) {
    Write-Host ''
    Get-Content $naujienos -Encoding UTF8 | ForEach-Object { Write-Host ('  ' + $_) }
}

if (-not (Test-Path $Naujas)) {
    if (Test-Path (Join-Path $Tikslas 'mpc_diegimas\diegti.ps1')) {
        Write-Host ''
        Write-Host "Naujas XAMPP jau perkeltas į $Tikslas. Tęsiamas patikrinimas." -ForegroundColor Green
    }
    else {
        Write-Host "Nerastas aplankas $Naujas. Paleiskite MPC_diegimas.exe dar kartą." -ForegroundColor Yellow
        Baigti 1
    }
}
else {
    Write-Host ''
    Write-Host 'Prieš tęsiant' -ForegroundColor Cyan
    if ((Test-Path $Tikslas) -and -not (Klausti '  Ar sename MPC padarėte sinchronizaciją ir išsiuntėte visus dokumentus?')) {
        Write-Host ''
        Write-Host '  Padarykite sinchronizaciją ir išsiųskite dokumentus sename MPC,' -ForegroundColor Yellow
        Write-Host "  tada paleiskite $Naujas\mpc_diegimas\idiegti.bat" -ForegroundColor Yellow
        Baigti 1
    }

    if (Test-Path $Tikslas) {
        # Senojo XAMPP Windows servisai vėl paleistų procesus, todėl juos turi pašalinti žmogus.
        $svc = @(Get-CimInstance Win32_Service | Where-Object {
            $_.Name -match 'apache|mysql' -and $_.PathName -like "*$Tikslas\*" -and $_.StartMode -ne 'Disabled' })
        if ($svc.Count -gt 0) {
            Write-Host ''
            Write-Host '  Senas XAMPP įdiegtas kaip Windows servisas:' -ForegroundColor Yellow
            $svc | ForEach-Object { Write-Host ('   - ' + $_.Name) }
            Write-Host '  Sename XAMPP Control Panel nuimkite „Svc“ varneles prie Apache ir MySQL,' -ForegroundColor Yellow
            Write-Host "  tada paleiskite $Naujas\mpc_diegimas\idiegti.bat" -ForegroundColor Yellow
            Baigti 1
        }

        $proc = @(Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -like "$Tikslas\*" })
        if ($proc.Count -gt 0) {
            Write-Host ''
            Write-Host ('  Veikia senasis XAMPP: ' + (($proc.Name | Sort-Object -Unique) -join ', '))
            if (-not (Klausti '  Sustabdyti jį?')) {
                Write-Host '  Sustabdykite Apache ir MySQL sename XAMPP Control Panel, uždarykite jį (Quit)' -ForegroundColor Yellow
                Write-Host "  ir paleiskite $Naujas\mpc_diegimas\idiegti.bat" -ForegroundColor Yellow
                Baigti 1
            }
            # MySQL pirmiausia stabdomas tvarkingai, kad duomenų bazė liktų sveika.
            $mysqladmin = Join-Path $Tikslas 'mysql\bin\mysqladmin.exe'
            if ((Test-Path $mysqladmin) -and ($proc | Where-Object { $_.Name -eq 'mysqld.exe' })) {
                & $mysqladmin -u root shutdown 2>$null | Out-Null
                Start-Sleep -Seconds 5
            }
            Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -like "$Tikslas\*" } |
                ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
            Start-Sleep -Seconds 3
            Write-Host '  [OK]  Senasis XAMPP sustabdytas' -ForegroundColor Green
        }

        $senas = $Tikslas + '_senas'
        if (Test-Path $senas) { $senas = $Tikslas + '_senas_' + (Get-Date -Format 'yyyyMMdd-HHmmss') }
        if (-not (Pervadinti $Tikslas $senas)) {
            Write-Host "  [!!]  Nepavyko pervadinti $Tikslas į $senas." -ForegroundColor Yellow
            Write-Host '        Kažkuri programa dar naudoja jo failus (pvz., atidarytas aplankas ar failas).' -ForegroundColor Yellow
            Write-Host "        Uždarykite ją ir paleiskite $Naujas\mpc_diegimas\idiegti.bat" -ForegroundColor Yellow
            Baigti 1
        }
        Write-Host "  [OK]  Senas XAMPP perkeltas į $senas (netrinkite, kol neįsitikinsite, kad naujas veikia)" -ForegroundColor Green
    }

    if (-not (Pervadinti $Naujas $Tikslas)) {
        Write-Host "  [!!]  Nepavyko pervadinti $Naujas į $Tikslas. Uždarykite atidarytus jo aplankus ir paleiskite idiegti.bat dar kartą." -ForegroundColor Yellow
        Baigti 1
    }
    Write-Host "  [OK]  Naujas XAMPP perkeltas į $Tikslas" -ForegroundColor Green
}

if ($BeDiegti) { Write-Host '(bandymas: diegti.ps1 nepaleidžiamas)'; Baigti 0 }

Write-Host ''
Write-Host 'Elektroninis parašas' -ForegroundColor Cyan
Write-Host '  Įdėkite el. parašo kortelę to žmogaus, kuris dirbs šiame kompiuteryje,'
Read-Host '  palaukite kelias sekundes ir spauskite Enter' | Out-Null

& (Join-Path $Tikslas 'mpc_diegimas\diegti.ps1')

Write-Host ''
Write-Host 'Paleidimas' -ForegroundColor Cyan
if (Klausti '  Atidaryti XAMPP Control Panel dabar?') {
    Start-Process (Join-Path $Tikslas 'xampp-control.exe') -WorkingDirectory $Tikslas
}
Write-Host ''
Write-Host '  1. XAMPP Control Panel spauskite Start prie Apache ir MySQL.'
Write-Host '  2. Atidarykite http://127.0.0.1/mpc/public/ ir prisijunkite.'
Write-Host '  3. Užsakymuose: Serveris -> Perrašom DB, kad gautumėte naujausius duomenis.'
Write-Host "  4. Kai viskas veikia, paleiskite $Tikslas\mpc_diegimas\diegti.bat dar kartą: turi būti „Viskas paruošta“."
Baigti 0
