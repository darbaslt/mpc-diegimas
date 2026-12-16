# MPC programos diegimas kitame kompiuteryje (XAMPP 8.2)

Čia rasite instrukciją ir diegimo skriptus. Programa su duomenų baze įkelta tik kaip **užšifruotas archyvas**
(skiltis **Releases**). Archyvo slaptažodis čia nesaugomas, jį gausite atskirai.

**Atsisiųsti:** [MPC_diegimas.exe](https://github.com/darbaslt/mpc-diegimas/releases/download/mpc-2026-12-16/MPC_diegimas.exe) (apie 390 MB)
**Jau turite naująją MPC versiją?** Užtenka atnaujinimo: [MPC_atnaujinimas.exe](https://github.com/darbaslt/mpc-diegimas/releases/download/mpc-2026-12-16/MPC_atnaujinimas.exe) (mažiau nei 1 MB, žr. „Atnaujinimas“)
Kas naujo šioje versijoje: [NAUJIENOS.txt](NAUJIENOS.txt)

## Greitas diegimas (MPC_diegimas.exe)

1. Sename MPC **sinchronizuokite ir išsiųskite visus dokumentus**.
2. Įdėkite el. parašo kortelę žmogaus, kuris dirbs šiame kompiuteryje.
3. Atsisiųskite `MPC_diegimas.exe` ir paleiskite jį.
   Jei Windows parodys „Windows apsaugojo jūsų kompiuterį“, spauskite **Daugiau informacijos → Vis tiek paleisti**.
4. Įveskite slaptažodį ir spauskite **Install / Įdiegti**. Failai išpakuojami į `C:\xampp_naujas` (keisti nereikia).
5. Atsidarys diegimo langas (Windows paklaus administratoriaus leidimo). Jis:
   - parodys naujienas;
   - paklaus, ar išsiuntėte dokumentus, ir sustabdys seną XAMPP;
   - seną `C:\xampp` perkels į `C:\xampp_senas`, naują į `C:\xampp`;
   - paprašys parašo kortelės ir įrašys sertifikatą į pasirašymo šablonus;
   - patikrins Visual C++, XolidoSign, portus ir automatinį paleidimą (kaip `diegti.bat`, žr. B dalies 6 punktą).
6. XAMPP Control Panel spauskite **Start** prie Apache ir MySQL, prisijunkite prie `http://127.0.0.1/mpc/public/`
   ir užsakymuose spauskite **Serveris → Perrašom DB**, kad gautumėte naujausius duomenis.
7. Paleiskite `C:\xampp\mpc_diegimas\diegti.bat` dar kartą: turi būti **„Viskas paruošta“**.

Jei diegimas sustojo (pvz., nepavyko sustabdyti seno XAMPP), sutvarkykite, ką jis parašė,
ir paleiskite `C:\xampp_naujas\mpc_diegimas\idiegti.bat`.

Rankinis būdas (USB raktu ar archyvu) aprašytas A ir B dalyse.

## Atnaujinimas (MPC_atnaujinimas.exe)

Atnaujina tik programos failus. Duomenų bazė, dokumentai ir parašo nustatymai nekeičiami.

**Kam tinka:** kompiuteriams, kuriuose MPC jau įdiegtas iš šio puslapio (pirmasis `xampp.rar` leidimas
2026-12-02 arba vėlesnis `MPC_diegimas.exe`), t. y. XAMPP 8.2 / PHP 8.
**Kam netinka:** senajam XAMPP 1.8.1 / PHP 5.4. Atnaujinimas tai patikrina pats, nieko nekeičia
ir pasako įdiegti pilną `MPC_diegimas.exe`.

1. Atsisiųskite `MPC_atnaujinimas.exe` ir paleiskite jį. Įveskite slaptažodį ir spauskite **Install / Įdiegti**.
   Failai išpakuojami į `C:\xampp_atnaujinimas`.
2. Atsidariusiame lange perskaitykite naujienas ir atsakykite **T**. Atnaujinimas:
   - patikrina PHP versiją ir `C:\xampp\mpc_versija.txt` (naujesnės versijos neperrašo);
   - senus failus išsaugo į `C:\xampp\mpc_backup\atnaujinimas_DATA`;
   - įrašo naujus failus ir patikrina PHP sintaksę. Jei randa klaidą, grąžina senus failus;
   - įrašo versiją į `C:\xampp\mpc_versija.txt` ir ištrina `C:\xampp_atnaujinimas`.
3. Naršyklėje atnaujinkite MPC puslapį su **Ctrl+F5**. Apache ir MySQL perkrauti nereikia.

Naujo atnaujinimo kūrimas: pakeistus failus surašykite į `atnaujinimo_failai.txt`, papildykite `NAUJIENOS.txt`
ir PowerShell lange paleiskite `C:\xampp\mpc_diegimas\pakuoti_atnaujinima.ps1`
(sukuria `C:\MPC_paketas\MPC_atnaujinimas.exe`, slaptažodis klausiamas pakuojant).

---

## Svarbiausia

| Klausimas | Atsakymas |
|---|---|
| Ar reikia diegti XAMPP? | **Ne.** Užtenka nukopijuoti visą aplanką `C:\xampp`. |
| Kur turi būti aplankas? | **Tik `C:\xampp`.** Kitoje vietoje programa neveiks. |
| Ar kopijuoti duomenų bazę? | **Taip, bent pirmą kartą.** Be jos neprisijungsite, o „Perrašom DB“ neturės kur įrašyti duomenų. |
| Kaip perkelti? | USB raktu, bendrinamu aplanku arba atsisiųsti užšifruotą `MPC_diegimas.exe` iš šio puslapio (žr. „Greitas diegimas“). Neužšifruoto aplanko į debesį nekelkite. |
| Dydis | Apie 2 GB. Vien duomenų bazė užima apie 560 MB. |

Kodėl negalima įdiegti švaraus XAMPP ir nukopijuoti tik `htdocs\mpc`:
- švariame XAMPP nėra programai reikalingų PHP nustatymų (GD, soap, sockets, 600 s laiko limitas), Apache `Timeout 600` ir vietinio MySQL slaptažodžio;
- „Perrašom DB“ duomenis įrašo tik į **jau esančią** vietinę `mpc` bazę. Jei bazės nėra, mygtukas nieko nepadaro ir klaidos neparodo.

---

## A. Kompiuteryje, iš kurio kopijuojama

1. Sinchronizuokite ir išsiųskite visus darbus.
2. Atidarykite **XAMPP Control Panel** ir spauskite **Stop** prie **Apache** ir **MySQL**.
   > Kol MySQL veikia, duomenų bazės kopijuoti negalima: kopija gali būti sugadinta.
3. Nukopijuokite visą aplanką `C:\xampp` į USB raktą arba bendrinamą aplanką.
   Arba sukurkite **užšifruotą diegimo failą** ir įkelkite jį į šios saugyklos **Releases** skiltį:
   - Atnaujinkite `C:\xampp\mpc_diegimas\NAUJIENOS.txt` ir PowerShell lange paleiskite `C:\xampp\mpc_diegimas\pakuoti.ps1`.
     Jis pats sustabdo Apache ir MySQL, sukuria `C:\MPC_paketas\MPC_diegimas.exe` ir vėl juos paleidžia.
   - Paprašytas įveskite ilgą slaptažodį ir saugokite jį **ne čia**: užsirašykite popieriuje arba slaptažodžių tvarkyklėje.
4. Vėl spauskite **Start** prie Apache ir MySQL.

---

## B. Naujame kompiuteryje

1. Jei kompiuteryje jau yra senas XAMPP, pirmiausia jame **sinchronizuokite ir išsiųskite darbus**.
2. Sename XAMPP Control Panel spauskite **Stop** prie Apache ir MySQL, tada **Quit**.
   Jei prie Apache ar MySQL pažymėta varnelė **Svc**, ją nuimkite.
3. Seną aplanką `C:\xampp` pervadinkite į `C:\xampp_senas`.
   Netrinkite jo, kol nepatikrinsite, kad nauja versija veikia.
4. Nukopijuotą aplanką įkelkite į `C:\xampp`.
   **Arba naudokite `MPC_diegimas.exe`** iš **Releases** (žr. „Greitas diegimas“ viršuje): jis pats atlieka 2–6 žingsnius.

   > Diegimo failo slaptažodis čia nesaugomas. Jį žino tik tas, kuris kūrė failą.
5. Įdėkite el. parašo kortelę žmogaus, kuris dirbs šiame kompiuteryje.
6. Du kartus spustelėkite **`C:\xampp\mpc_diegimas\diegti.bat`**.
   Skriptas patikrina viską ir prie kiekvieno žingsnio parodo **[OK]** arba **[!!]** su paaiškinimu:
   - **Visual C++ 2015–2022 x64.** Jei jo trūksta, skriptas pasiūlys atidaryti atsisiuntimo nuorodą. Įdiekite jį ir paleiskite `diegti.bat` dar kartą.
     Jei kompiuteris neprijungtas prie interneto, įdėkite `vc_redist.x64.exe` į `C:\xampp\mpc_diegimas`. Skriptas jį įdiegs pats.
   - **XolidoSign.** Jei jo trūksta, įdiekite į numatytą vietą.
   - **Sertifikatas.** Skriptas kortelėje suranda parašo sertifikatą (*Non-Repudiation*) ir įrašo jį į pasirašymo šablonus.
   - Kai paklaus, ar XAMPP paleisti automatiškai įjungus kompiuterį, atsakykite **T**.
7. Atidarykite `C:\xampp\xampp-control.exe` ir spauskite **Start** prie Apache ir MySQL.
8. Paleiskite `diegti.bat` dar kartą. Pabaigoje turi būti parašyta **„[OK] MPC atsidaro“** ir **„Viskas paruošta“**.
9. Patikrinkite programoje:
   - atidarykite užsakymą;
   - sugeneruokite PDF;
   - išbandykite pasirašymą (bandymai ir sertifikatai). XolidoSign turi atsidaryti su jau pasirinktu sertifikatu.
10. Jei norite naujausių duomenų iš serverio, spauskite **„Perrašom DB“**.

> ⚠️ **„Perrašom DB“ ištrina neišsiųstus dokumentus.** Kartu su duomenų bazės perrašymu išvalomi aplankai
> `vadovo_pdf_*`, `siusti_*`, `archyvas_*`, `pdf*`. Prieš spausdami mygtuką visada išsiųskite darbus.

---

## C. Kai pasikeičia sertifikatas

Kada tai daryti:
- baigėsi sertifikato galiojimas (dabartinis galioja iki **2028-01-06**);
- gauta nauja kortelė;
- kompiuteryje pradėjo dirbti kitas žmogus.

Įdėkite kortelę ir du kartus spustelėkite **`C:\xampp\mpc_diegimas\sertifikatas.bat`**.
Senas šablonas lieka tame pačiame aplanke kaip `sign.xml.bak-DATA`.

---

## Jei kas nors neveikia

- Padarykite ekrano nuotrauką su klaida arba su `diegti.bat` rezultatu ir atsiųskite ją.
- Seną versiją visada galite grąžinti:
  1. Spauskite **Stop** ir **Quit** XAMPP Control Panel.
  2. Aplanką `C:\xampp` pervadinkite, pvz., į `C:\xampp_naujas`.
  3. Aplanką `C:\xampp_senas` pervadinkite į `C:\xampp`.

---

## Failai

| Failas | Paskirtis |
|---|---|
| `diegti.bat` | Pilnas paruošimas ir patikrinimas naujame kompiuteryje |
| `sertifikatas.bat` | Tik sertifikato atnaujinimas pasirašymo šablonuose |
| `diegti.ps1` | Skriptas, kurį paleidžia abu `.bat` failai |
| `idiegti.ps1`, `idiegti.bat` | Paleidžiamas po `MPC_diegimas.exe` išpakavimo: sustabdo seną XAMPP, sukeičia aplankus, paleidžia `diegti.ps1` |
| `NAUJIENOS.txt` | Kas naujo programoje |
| `pakuoti.ps1`, `sfx_komentaras.txt` | `MPC_diegimas.exe` kūrimas (WinRAR, slaptažodis klausiamas pakuojant) |
| `atnaujinti.ps1`, `atnaujinti.bat` | Paleidžiamas po `MPC_atnaujinimas.exe` išpakavimo: patikrina versiją, išsaugo senus failus, įrašo naujus |
| `atnaujinimo_failai.txt` | Kurie failai dedami į atnaujinimą |
| `pakuoti_atnaujinima.ps1`, `sfx_atnaujinimas.txt` | `MPC_atnaujinimas.exe` kūrimas |
| `INSTRUKCIJA.txt` | Ta pati instrukcija paprasto teksto formatu |
