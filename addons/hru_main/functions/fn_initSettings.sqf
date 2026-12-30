/*
    HRU_main_fnc_initSettings
    Rejestracja ustawien w CBA Addon Options (ESC -> Options -> Addon Options -> HRU Operations)
*/

if (isNil "CBA_fnc_addSetting") exitWith {};

private _catStaging = ["HRU Operations", "1. Ekran Spawna (Staging 3D)"];
private _catIntel   = ["HRU Operations", "2. Panel Mapy i Wywiadu"];
private _catRadio   = ["HRU Operations", "3. Radio Samochodowe"];
private _catAAR     = ["HRU Operations", "4. Nagrywanie Powtorek (AAR)"];

[
    "HRU_staging_autoOpen",
    "CHECKBOX",
    ["Automatyczny ekran Stagingu przy starcie", "Otwiera ekran wyboru rol po wejsciu do gry."],
    _catStaging,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_staging_alwaysWithoutModule",
    "CHECKBOX",
    ["Dzialaj wg pozycji gracza (bez modulu 3DEN)", "Jesli na mapie nie postawiono modulu HRU Staging, tworzy scene 3D bezposrednio w miejscu ustawienia postaci w edytorze (domyslnie wylaczone)."],
    _catStaging,
    false,
    1
] call CBA_fnc_addSetting;

[
    "HRU_staging_allowArsenal",
    "CHECKBOX",
    ["Zezwol na przycisk ACE Arsenal", "Pokazuje na ekranie Stagingu przycisk otwierajacy ACE Arsenal z automatycznym powrotem do podgladu 3D."],
    _catStaging,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_staging_defaultVehicle",
    "EDITBOX",
    ["Domyslna klasa pojazdu druzyny", "Uzywana tylko gdy modul definiuje lub wymaga domyslnego pojazdu (puste = brak pojazdu i brak spawnu auta)."],
    _catStaging,
    "",
    1
] call CBA_fnc_addSetting;

[
    "HRU_staging_myFlag",
    "LIST",
    ["Moja flaga pochodzenia (Ekran Spawna MoH)", "Wybierz swoja flage narodowa wyswietlana za Twoim operatorem na ekranie Stagingu 3D."],
    _catStaging,
    [
        ["PL", "US", "UK", "DE", "NO", "SE", "CA", "CZ", "UA", "FR", "AU", "HRU"],
        ["Polska (PL)", "USA (US)", "Wielka Brytania (UK)", "Niemcy (DE)", "Norwegia (NO)", "Szwecja (SE)", "Kanada (CA)", "Czechy (CZ)", "Ukraina (UA)", "Francja (FR)", "Australia (AU)", "Flaga Jednostki HRU"],
        0
    ],
    0,
    {
        params ["_val"];
        if (!isNull player) then {
            player setVariable ["HRU_Staging_Flag", _val, true];
        };
    }
] call CBA_fnc_addSetting;

[
    "HRU_staging_memberFlags",
    "EDITBOX",
    ["Przypisanie flag do czlonkow grupy (SteamID64 lub Nick)", "Opcjonalna lista serwerowa w formacie: 76561198274336815:PL,DrugiGracz:NO,Trzeci:US"],
    _catStaging,
    "",
    1
] call CBA_fnc_addSetting;

[
    "HRU_intel_enableMapOverlay",
    "CHECKBOX",
    ["Wlacz przyciski Mission Package / Intel na mapie", "Dodaje gorne przyciski operacyjne oraz zakladke Dispatch journal na ekranie mapy (M)."],
    _catIntel,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_carradio_enabled",
    "CHECKBOX",
    ["Wlacz radio samochodowe w pojazdach", "Dodaje interakcje ACE3 do sterowania muzyka z efektem wygluszenia na zewnatrz pojazdu."],
    _catRadio,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_carradio_masterVolume",
    "SLIDER",
    ["Glosnosc radia samochodowego (Klient)", "Lokalny mnoznik glosnosci muzyki z pojazdow dla gracza."],
    _catRadio,
    [0.0, 2.0, 1.0, 2],
    0
] call CBA_fnc_addSetting;

[
    "HRU_aar_enableRecording",
    "CHECKBOX",
    ["Nagrywaj telemetrie AAR do .rpt serwera", "Zapisuje pozycje jednostek i strzaly pod konwerter Drewski-Replay-Mod."],
    _catAAR,
    false,
    1
] call CBA_fnc_addSetting;

[
    "HRU_aar_tickRate",
    "SLIDER",
    ["Czestotliwosc probkowania AAR (Hz)", "Zalecane 5-10 Hz dla sesji 25-40 graczy."],
    _catAAR,
    [1, 15, 10, 0],
    1
] call CBA_fnc_addSetting;

[
    "HRU_menu_hideSpotlight",
    "CHECKBOX",
    ["Ukryj kafelki reklamowe Spotlight w Menu Glownym", "Ukrywa 3 srodkowe kafelki kampanii/DLC w Menu Glownym, aby tlo ze zdjeciami grupy HRU bylo w pelni widoczne."],
    ["HRU Operations", "5. Branding, Menu i Logo"],
    true,
    0
] call CBA_fnc_addSetting;

[
    "HRU_menu_showMapLogo",
    "CHECKBOX",
    ["Pokazuj herb HRU na Mapie (M) oraz pod ESC", "Wyswietla przezroczyste logo High Readiness Unit w rogu mapy taktycznej oraz w menu pauzy ESC."],
    ["HRU Operations", "5. Branding, Menu i Logo"],
    true,
    0
] call CBA_fnc_addSetting;

[
    "HRU_main_autoInsignia",
    "CHECKBOX",
    ["Automatyczna naszywka HRU na ramieniu munduru", "Naklada oficjalne insygnia High Readiness Unit na ramie postaci gracza."],
    ["HRU Operations", "5. Branding, Menu i Logo"],
    true,
    1
] call CBA_fnc_addSetting;

private _catSafe = ["HRU Operations", "6. SafeStart i Intro Operacji"];

[
    "HRU_safestart_autoEnable",
    "CHECKBOX",
    ["Wlacz SafeStart automatycznie na poczatku misji", "Blokuje strzelanie/granaty i wyswietla karte odprawy SafeStart + Ready Check az do zdjecia przez Admina lub uplywu czasu."],
    _catSafe,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_safestart_durationMin",
    "SLIDER",
    ["Czas trwania SafeStartu w minutach (0 = bez limitu, reczny start Admina)", "Po ilu minutach SafeStart wylaczy sie samoczynnie (0 = czeka na klikniecie START przez Admina)."],
    _catSafe,
    [0, 30, 0, 0],
    1
] call CBA_fnc_addSetting;

[
    "HRU_safestart_cinematicIntro",
    "CHECKBOX",
    ["Wyswietl Cinematic Intro po zdjeciu SafeStartu", "Pokazuje wojskowy napis wprowadzajacy z nazwa operacji, data, lokacja i przydzialem po rozpoczeciu akcji."],
    _catSafe,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_safestart_introSpeedMult",
    "SLIDER",
    ["Tempo napisow maszynopisowych Intro (1.0 = spokojne czytanie)", "Reguluje czas pisania i wyswietlania informacji o misji i operatorze podczas Cinematic Intro (wyzsza wartosc = jeszcze wolniej i dluzej na ekranie)."],
    _catSafe,
    [0.5, 2.5, 1.0, 2],
    1
] call CBA_fnc_addSetting;

private _catTab = ["HRU Operations", "7. Tablet HRUTAB i Panel Admina"];

[
    "HRU_ctab_allowFreeNVG",
    "CHECKBOX",
    ["Zezwol na pobieranie Noktowizji w HRUTAB", "Kontroluje, czy przycisk 'Get NVGs' w tablecie HRUTAB jest aktywny dla graczy w biezacej misji."],
    _catTab,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_ctab_adminUIDs",
    "EDITBOX",
    ["Dodatkowe SteamID64 Adminow HRU (po przecinku)", "Gracze z tej listy maja zawsze dostep do zakladki Admin w HRUTAB (obok zalogowanego Admina serwera i Zeusa)."],
    _catTab,
    "",
    1
] call CBA_fnc_addSetting;

private _catQol = ["HRU Operations", "8. Systemy QoL, Respawn i Optymalizacja"];

[
    "HRU_qol_crashRecovery",
    "CHECKBOX",
    ["Crash / Reconnect Recovery (Auto-zapis gracza)", "Zapisuje ekwipunek i pozycje graczy na serwerze i przywraca je po ponownym polaczeniu po crashu gry."],
    _catQol,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_respawnHeadcam",
    "CHECKBOX",
    ["Kamera z helmu druzyny (Headcam) podczas respawnu", "Podczas oczekiwania na respawn pozwala obserwowac obraz z kamery naramiennej/helmowej zyjacych czlonkow wlasnej sekcji."],
    _catQol,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_smart3PP",
    "CHECKBOX",
    ["Wymus Smart 1PP/3PP (Piechota i strzelcy 1PP, Kierowcy/Piloci 3PP)", "Blokuje kamere 3. osoby na ziemi oraz dla strzelcow/pasazerow, zostawiajac 3PP wylacznie kierowcy i pilotowi."],
    _catQol,
    false,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_antiPeek3PP",
    "CHECKBOX",
    ["Anty-Peek 3PP w pojezdzie przy scianach i zabudowaniach", "Blokuje kamere 3. osoby kierowcy pojazdu w poblizu murow, budynkow i przeszkod (zapobiega zagladaniu za sciany)."],
    _catQol,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_allowSoloVehicle",
    "CHECKBOX",
    ["Tryb Solo w pojazdach (Kierowca + Strzelec jednocześnie)", "Pozwala jednemu graczowi prowadzić pojazd (WASD) i jednocześnie obsługiwać wieżę/strzelca (jak przy przejęciu wozu w Zeusie)."],
    _catQol,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_enableGC",
    "CHECKBOX",
    ["Inteligentny Garbage Collector serwera (Auto)", "Automatycznie usuwa porzucony sprzet, wraki i ciala AI oddalone od graczy (dziala bez potrzeby stawiania modulu)."],
    _catQol,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_gcIntervalSec",
    "SLIDER",
    ["Garbage Collector: Interwal czyszczenia (sekundy)", "Co ile sekund serwer automatycznie oczyszcza mape z cial, wrakow i porzuconych przedmiotow."],
    _catQol,
    [60, 900, 180, 0],
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_gcSafeRadius",
    "SLIDER",
    ["Garbage Collector: Bezpieczny dystans od graczy (metry)", "Obiekty blizej niz podany promien od jakiegokolwiek gracza nie zostana usuniete."],
    _catQol,
    [50, 1000, 300, 0],
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_gcNotify",
    "CHECKBOX",
    ["Garbage Collector: Subtelne powiadomienie o czyszczeniu", "Wyswietla subtelne kremowe powiadomienie (#b69971) na 30s przed czyszczeniem oraz podsumowanie."],
    _catQol,
    true,
    1
] call CBA_fnc_addSetting;

[
    "HRU_qol_pingShowGroup",
    "CHECKBOX",
    ["Ping Taktyczny 3D: Pokazuj nazwe grupy obok nicku", "Lokalna opcja gracza: wylacz, jesli chcesz widziec przy Pingu 3D (Shift+T) sam nick wskazujacego bez nazwy druzyny."],
    _catQol,
    true,
    0
] call CBA_fnc_addSetting;

[
    "HRU_qol_pingColorOverride",
    "LIST",
    ["Ping Taktyczny 3D: Kolor pingu", "Domyslnie pobiera kolor ustawiony na grupie w Edytorze 3DEN lub wg Buddy Teamu / nazwy sekcji. Mozna wymusic jeden kolor."],
    _catQol,
    [
        ["AUTO", "CREAM", "GREEN", "BLUE", "RED", "YELLOW", "ORANGE", "PURPLE"],
        ["Automatyczny (3DEN Grupy / Sekcja)", "Kremowy HRU (#b69971)", "Zielony Taktyczny", "Niebieski Taktyczny", "Czerwony Taktyczny", "Żółty / Złoty", "Pomarańczowy", "Fioletowy"],
        0
    ],
    0
] call CBA_fnc_addSetting;

private _catZeus = ["HRU Operations", "9. Multi-Zeus Tracker"];

[
    "HRU_zeus_tracker_enabled",
    "CHECKBOX",
    ["Pokazuj innych Zeusów w kamerze 3D i na mapie", "Gdy na serwerze pracuje kilku Zeusów, widzisz pozycję ich kamer oraz kierunek patrzenia (niewidoczne dla zwykłych graczy)."],
    _catZeus,
    true,
    0
] call CBA_fnc_addSetting;

[
    "HRU_zeus_tracker_showCone",
    "CHECKBOX",
    ["Rysuj stożek / linię kierunku patrzenia innych Zeusów", "Pokazuje w 3D oraz na mapie Zeusa, w który sektor i na co dokładnie patrzy drugi Zeus."],
    _catZeus,
    true,
    0
] call CBA_fnc_addSetting;
