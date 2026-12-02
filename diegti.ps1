# MPC programos (XAMPP 8.2) paruošimas naujame kompiuteryje.
# Paleidžiama per diegti.bat. Sertifikatui atnaujinti - per sertifikatas.bat (-TikSertifikatas).
#
#   -TikSertifikatas   atlieka tik sertifikato įrašymą į Xolido šablonus
#   -XolidoConfDir     kitas Xolido_conf aplankas (bandymams)
#   -BeKlausimu        nieko neklausia (bandymams)

param(
    [switch]$TikSertifikatas,
    [string]$XolidoConfDir = 'C:\xampp\htdocs\mpc\public\Xolido_conf',
    [switch]$BeKlausimu
)

$ErrorActionPreference = 'Stop'
$XamppDir   = 'C:\xampp'
$XolidoExe  = 'C:\Program Files\XolidoSystems\XolidoSign\XolidoSign.exe'
$XolidoData = Join-Path $env:APPDATA 'Xolido_Systems,_S_A_\XolidoSign'
$VcLink     = 'https://aka.ms/vs/17/release/vc_redist.x64.exe'

$script:Rezultatai = @()
function Pazymeti([string]$zingsnis, [bool]$gerai, [string]$pastaba = '') {
    $script:Rezultatai += [pscustomobject]@{ Zingsnis = $zingsnis; Gerai = $gerai; Pastaba = $pastaba }
    if ($gerai) { Write-Host ("  [OK]  " + $zingsnis) -ForegroundColor Green }
    else        { Write-Host ("  [!!]  " + $zingsnis) -ForegroundColor Yellow }
    if ($pastaba) { Write-Host ("        " + $pastaba) }
}
function Klausti([string]$klausimas) {
    if ($BeKlausimu) { return $false }
    $a = Read-Host ($klausimas + ' (T/N)')
    return ($a -match '^[TtYy]')
}

# ---------------------------------------------------------------------------
# Sertifikatas -> Xolido šablonai (bandymai, sertifikatai)
# ---------------------------------------------------------------------------
function Rasti-ParasoSertifikatus {
    $dabar = Get-Date
    Get-ChildItem Cert:\CurrentUser\My | Where-Object {
        $ku = $_.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.15' }
        $_.HasPrivateKey -and $ku -and
        ($ku.KeyUsages -band [Security.Cryptography.X509Certificates.X509KeyUsageFlags]::NonRepudiation) -and
        $_.NotBefore -le $dabar -and $_.NotAfter -ge $dabar
    } | Sort-Object NotAfter -Descending
}

function Irasyti-Sertifikata {
    Write-Host ''
    Write-Host 'Elektroninio parašo sertifikatas' -ForegroundColor Cyan
    $sertai = @(Rasti-ParasoSertifikatus)

    if ($sertai.Count -eq 0) {
        Pazymeti 'Parašo sertifikatas' $false ('Nerasta galiojančio parašo (Non-Repudiation) sertifikato. ' +
            'Įdėkite parašo kortelę į skaitytuvą, palaukite, kol Windows ją atpažins, ir paleiskite sertifikatas.bat.')
        return
    }

    $c = $sertai[0]
    if ($sertai.Count -gt 1) {
        Write-Host '  Rasti keli sertifikatai:'
        for ($i = 0; $i -lt $sertai.Count; $i++) {
            Write-Host ('   {0}. {1}  (galioja iki {2}, serija ...{3})' -f ($i + 1),
                $sertai[$i].GetNameInfo('SimpleName', $false), $sertai[$i].NotAfter.ToString('yyyy-MM-dd'),
                $sertai[$i].SerialNumber.Substring([Math]::Max(0, $sertai[$i].SerialNumber.Length - 6)))
        }
        if (-not $BeKlausimu) {
            $n = Read-Host '  Kurį naudoti? Įveskite numerį'
            $idx = 0
            if ([int]::TryParse($n, [ref]$idx) -and $idx -ge 1 -and $idx -le $sertai.Count) { $c = $sertai[$idx - 1] }
        }
    }

    $vardas = $c.GetNameInfo('SimpleName', $false)
    Write-Host ('  Naudojamas: {0}, galioja iki {1}' -f $vardas, $c.NotAfter.ToString('yyyy-MM-dd'))

    # Tie patys laukai, kuriuos XolidoSign pats įrašo pasirinkus sertifikatą.
    # hCert = .NET X509Certificate.GetHashCode() (pirmi 4 thumbprint baitai).
    $esc = { param($s) [Security.SecurityElement]::Escape([string]$s) }
    $infoCert = '<field name="infoCert"><struct name="Org.Xolido.XolidoSign.API_Firma.Crypto.StoreManager+preloadInfo">' +
        '<field name="nSerie">'  + (& $esc $c.SerialNumber)          + '</field>' +
        '<field name="sName">'   + (& $esc $c.Subject)               + '</field>' +
        '<field name="hCert">'   + $c.GetHashCode()                  + '</field>' +
        '<field name="pKeySt">'  + (& $esc $c.GetPublicKeyString())  + '</field>' +
        '<field name="certType">0</field></struct></field>'

    $utf8 = New-Object Text.UTF8Encoding($false)
    $pattern = '<field name="infoCert">.*?</struct></field>'
    $laikas = Get-Date -Format 'yyyyMMdd-HHmmss'

    foreach ($sub in 'bandymai', 'sertifikatai') {
        $f = Join-Path $XolidoConfDir "$sub\sign.xml"
        if (-not (Test-Path $f)) { Pazymeti "Šablonas $sub" $false "Nerastas failas $f"; continue }
        $t = [IO.File]::ReadAllText($f, $utf8)
        $n = [regex]::Matches($t, $pattern, 'Singleline').Count
        if ($n -ne 1) { Pazymeti "Šablonas $sub" $false "Faile rasta infoCert blokų: $n (tikėtasi 1). Nekeista."; continue }
        $naujas = [regex]::Replace($t, $pattern, [Text.RegularExpressions.MatchEvaluator]{ param($m) $infoCert }, 'Singleline')
        if ($naujas -eq $t) { Pazymeti "Šablonas $sub" $true 'Jau nustatytas šis sertifikatas.'; continue }
        Copy-Item $f "$f.bak-$laikas"
        [IO.File]::WriteAllText($f, $naujas, $utf8)
        Pazymeti "Šablonas $sub" $true "Įrašytas sertifikatas (senas failas: sign.xml.bak-$laikas)"
    }

    # bandymai.bat / sertifikatai.bat kopijuoja šabloną į šį aplanką; jei jo nėra, copy nepavyksta.
    if (-not (Test-Path $XolidoData)) {
        New-Item -ItemType Directory -Path $XolidoData -Force | Out-Null
        Pazymeti 'XolidoSign nustatymų aplankas' $true "Sukurtas $XolidoData"
    }
}

# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '=== MPC programos paruošimas šiame kompiuteryje ===' -ForegroundColor Cyan
Write-Host ('Kompiuteris: {0}, vartotojas: {1}' -f $env:COMPUTERNAME, $env:USERNAME)

if ($TikSertifikatas) {
    Irasyti-Sertifikata
}
else {
    Write-Host ''
    Write-Host 'Sistema' -ForegroundColor Cyan

    # 1. Vieta - visi keliai programoje rodo į C:\xampp
    $vieta = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.TrimEnd('\')
    if ($vieta -ne $XamppDir) {
        Pazymeti 'XAMPP vieta' $false "XAMPP yra $vieta, o turi būti $XamppDir. Perkelkite aplanką ir paleiskite iš naujo."
        Read-Host 'Spauskite Enter'
        exit 1
    }
    Pazymeti 'XAMPP vieta C:\xampp' $true

    # 2. 64 bitų Windows
    Pazymeti '64 bitų Windows' ([Environment]::Is64BitOperatingSystem) $(if (-not [Environment]::Is64BitOperatingSystem) { 'XAMPP 8.2 veikia tik 64 bitų Windows.' })

    # 3. Visual C++ 2015-2022 x64 (Apache ir PHP 8.2 be jo nepasileidžia)
    $vc = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64' -ErrorAction SilentlyContinue
    if ($vc -and $vc.Installed -eq 1 -and $vc.Major -eq 14 -and $vc.Minor -ge 30) {
        Pazymeti 'Visual C++ 2015-2022 x64' $true $vc.Version
    }
    else {
        $vietinis = Join-Path $PSScriptRoot 'vc_redist.x64.exe'
        if (Test-Path $vietinis) {
            Pazymeti 'Visual C++ 2015-2022 x64' $false 'Neįdiegta. Paleidžiamas diegimas (Windows paklaus leidimo)...'
            Start-Process $vietinis -ArgumentList '/install', '/passive', '/norestart' -Wait
            Write-Host '        Baigus diegimą paleiskite diegti.bat dar kartą.'
        }
        else {
            Pazymeti 'Visual C++ 2015-2022 x64' $false "Neįdiegta. Atsisiųskite iš Microsoft: $VcLink , įdiekite ir paleiskite diegti.bat dar kartą."
            if (Klausti '        Atidaryti atsisiuntimo nuorodą naršyklėje?') { Start-Process $VcLink }
        }
    }

    # 4. PHP pasileidžia
    try {
        $v = & "$XamppDir\php\php.exe" -r 'echo PHP_VERSION;' 2>&1
        Pazymeti 'PHP pasileidžia' ($LASTEXITCODE -eq 0) "PHP $v"
    }
    catch { Pazymeti 'PHP pasileidžia' $false $_.Exception.Message }

    # 5. Portai 80 / 3306 - ar jų neužima senas XAMPP ar kita programa
    foreach ($port in 80, 3306) {
        $l = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $l) { Pazymeti "Portas $port laisvas" $true; continue }
        $p = Get-CimInstance Win32_Process -Filter "ProcessId=$($l.OwningProcess)" -ErrorAction SilentlyContinue
        $kelias = if ($p) { $p.ExecutablePath } else { "PID $($l.OwningProcess)" }
        if ($kelias -like "$XamppDir\*") { Pazymeti "Portas $port (naujas XAMPP jau veikia)" $true }
        else { Pazymeti "Portas $port" $false "Jį užima $kelias. Sustabdykite seną XAMPP ar kitą programą." }
    }

    # 6. Seni Windows servisai (jei senas XAMPP buvo įdiegtas kaip servisas)
    $svc = Get-CimInstance Win32_Service | Where-Object { $_.Name -match 'apache|mysql' -and $_.PathName -notlike "*$XamppDir\*" }
    foreach ($s in $svc) {
        Pazymeti "Servisas $($s.Name)" $false "Rodo į $($s.PathName). Pašalinkite per seną XAMPP Control Panel (Svc varnelė)."
    }

    # 7. Neišsiųsti dokumentai, atkeliavę kopijuojant iš kito kompiuterio
    $likę = 0
    foreach ($k in 'vadovo_pdf_b', 'vadovo_pdf_s', 'vadovo_pdf_d') {
        $likę += @(Get-ChildItem "$XamppDir\htdocs\mpc\public\$k" -File -ErrorAction SilentlyContinue).Count
    }
    if ($likę -eq 0) { Pazymeti 'Neišsiųstų dokumentų aplankai tušti' $true }
    else { Pazymeti 'Neišsiųstų dokumentų aplankai' $false "Juose yra $likę failų. Jei jie atkeliavo iš kito kompiuterio, ištrinkite, kad nebūtų išsiųsti dar kartą." }

    # 8. XolidoSign
    Write-Host ''
    Write-Host 'Pasirašymas' -ForegroundColor Cyan
    Pazymeti 'XolidoSign įdiegtas' (Test-Path $XolidoExe) $(if (-not (Test-Path $XolidoExe)) { "Nerasta $XolidoExe. Įdiekite XolidoSign į numatytą vietą." })

    # 9. Sertifikatas
    Irasyti-Sertifikata

    # 10. Automatinis paleidimas
    Write-Host ''
    Write-Host 'Automatinis paleidimas' -ForegroundColor Cyan
    $ini = "$XamppDir\xampp-control.ini"
    if (Test-Path $ini) {
        $t = Get-Content $ini -Raw
        $auto = $t -match '(?s)\[Autostart\]\s*Apache=1\s*MySQL=1'
        Pazymeti 'Control Panel paleidžia Apache ir MySQL' $auto $(if (-not $auto) { 'XAMPP Control Panel -> Config -> Autostart of modules: pažymėkite Apache ir MySQL.' })
    }
    $nuoroda = Join-Path ([Environment]::GetFolderPath('Startup')) 'XAMPP Control Panel.lnk'
    if (Test-Path $nuoroda) {
        Pazymeti 'XAMPP pasileidžia įjungus kompiuterį' $true
    }
    elseif (Klausti '  Ar XAMPP turi pasileisti automatiškai įjungus kompiuterį?') {
        $sh = New-Object -ComObject WScript.Shell
        $lnk = $sh.CreateShortcut($nuoroda)
        $lnk.TargetPath = "$XamppDir\xampp-control.exe"
        $lnk.WorkingDirectory = $XamppDir
        $lnk.Save()
        Pazymeti 'XAMPP pasileidžia įjungus kompiuterį' $true 'Sukurta nuoroda paleisties aplanke.'
    }

    # 11. Ar programa atsidaro (jei Apache jau paleistas)
    Write-Host ''
    Write-Host 'Programa' -ForegroundColor Cyan
    try {
        $r = Invoke-WebRequest 'http://127.0.0.1/mpc/public/' -UseBasicParsing -TimeoutSec 15
        $klaida = $r.Content -match 'Programos klaida|Fatal error'
        Pazymeti 'MPC atsidaro (http://127.0.0.1/mpc/public/)' (-not $klaida) $(if ($klaida) { 'Puslapis rodo klaidą - atsiųskite ekrano nuotrauką.' })
    }
    catch {
        Pazymeti 'MPC atsidaro' $false 'Apache dar nepaleistas. Atidarykite C:\xampp\xampp-control.exe, spauskite Start prie Apache ir MySQL, tada atidarykite http://127.0.0.1/mpc/public/'
    }
}

# ---------------------------------------------------------------------------
Write-Host ''
$blogi = @($script:Rezultatai | Where-Object { -not $_.Gerai })
if ($blogi.Count -eq 0) { Write-Host 'Viskas paruošta.' -ForegroundColor Green }
else {
    Write-Host ("Reikia sutvarkyti ({0}):" -f $blogi.Count) -ForegroundColor Yellow
    $blogi | ForEach-Object { Write-Host (' - ' + $_.Zingsnis) }
}
Write-Host ''
