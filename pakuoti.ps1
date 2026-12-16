# Sukuria MPC_diegimas.exe: slaptažodžiu užšifruotą WinRAR SFX archyvą su visu C:\xampp.
# Slaptažodį WinRAR paklausia du kartus (jis nerodomas ir niekur neįrašomas).
# Pakavimo metu Apache ir MySQL sustabdomi, kad duomenų bazės failai būtų vientisi, po to paleidžiami vėl.

param([string]$Isvestis = 'C:\MPC_paketas\MPC_diegimas.exe')

$ErrorActionPreference = 'Stop'
$X   = 'C:\xampp'
$Rar = 'C:\Program Files\WinRAR\Rar.exe'
$Sfx = 'C:\Program Files\WinRAR\Default64.SFX'

function Veikia { @(Get-CimInstance Win32_Process | Where-Object { $_.Name -in 'httpd.exe', 'mysqld.exe' -and $_.ExecutablePath -like "$X\*" }) }

Write-Host '=== MPC paketo kūrimas ===' -ForegroundColor Cyan
$buvoPaleista = (Veikia).Count -gt 0
if ($buvoPaleista) {
    Write-Host 'Stabdomi Apache ir MySQL...'
    Veikia | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    for ($i = 0; $i -lt 15 -and (Veikia).Count -gt 0; $i++) { Start-Sleep -Seconds 1 }
    Remove-Item "$X\mysql\data\$env:COMPUTERNAME.pid", "$X\apache\logs\httpd.pid" -ErrorAction SilentlyContinue
}

New-Item -ItemType Directory -Force -Path (Split-Path $Isvestis) | Out-Null
if (Test-Path $Isvestis) { Remove-Item $Isvestis }

$nereikia = @(
    "$X\mpc_backup", "$X\mpc_backup\*",
    "$X\mpc_diegimas\.git", "$X\mpc_diegimas\.git\*",
    "$X\htdocs\mpc\public\sql\mpc.sql",
    "$X\htdocs\mpc\public\dizaino_*.html",
    # neissiusti pakuotojo dokumentai neturi patekti i kolegu kompiuterius
    "$X\htdocs\mpc\public\vadovo_pdf_b\*", "$X\htdocs\mpc\public\vadovo_pdf_s\*", "$X\htdocs\mpc\public\vadovo_pdf_d\*",
    "$X\htdocs\mpc\public\test\*",
    # pakuotojo versijos zyme gali atsilikti (failai keisti ranka); be jos atnaujinimas visada leidziamas
    "$X\mpc_versija.txt",
    # bandomoji aplinka (jei liktu) - niekada i paketa
    "$X\htdocs\mpc_test", "$X\htdocs\mpc_test\*", "$X\htdocs\mpc_test_serveris", "$X\htdocs\mpc_test_serveris\*",
    "$X\mysql\data\mpc_test_srv", "$X\mysql\data\mpc_test_srv\*", "$X\mysql\data\mpc_test_loc", "$X\mysql\data\mpc_test_loc\*",
    "$X\tmp\*", "$X\apache\logs\*.log", "$X\mysql\data\*.err"
) | ForEach-Object { "-x$_" }

Write-Host ''
Write-Host 'Įveskite archyvo slaptažodį du kartus (rašant jis nerodomas).' -ForegroundColor Yellow
try {
    & $Rar a -r -ep1 -ma5 -m3 -md128m -hp -idc "-sfx$Sfx" "-z$X\mpc_diegimas\sfx_komentaras.txt" @nereikia $Isvestis "$X\*"
    $kodas = $LASTEXITCODE
}
finally {
    if ($buvoPaleista) {
        Write-Host 'Vėl paleidžiami MySQL ir Apache...'
        Start-Process "$X\mysql\bin\mysqld.exe" -ArgumentList "--defaults-file=$X\mysql\bin\my.ini", '--standalone' -WorkingDirectory $X -WindowStyle Hidden
        Start-Process "$X\apache\bin\httpd.exe" -WorkingDirectory $X -WindowStyle Hidden
    }
}

Write-Host ''
if ($kodas -eq 0 -and (Test-Path $Isvestis)) {
    Write-Host ('Paruošta: {0} ({1:N0} MB)' -f $Isvestis, ((Get-Item $Isvestis).Length / 1MB)) -ForegroundColor Green
}
else { Write-Host "WinRAR baigė su klaida (kodas $kodas)." -ForegroundColor Yellow }
