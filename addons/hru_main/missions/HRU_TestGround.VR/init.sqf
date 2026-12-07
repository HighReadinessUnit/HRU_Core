/*
    ====================================================================================
    HRU_TestGround.VR — Uporzadkowany Poligon Testowy dla @HRU_Core oraz @HRU_Defender
    ====================================================================================
    UKLAD STANOWISK NA PLACU (wszystkie opisane fizycznymi tabliczkami + markerami):
      [4000, 4000]  PUNKT ZBIORKI   — Druzyna Viper 1-1 (SL, Medyk, RTO, AT) + Tablica Informacyjna
      [3994, 4010]  STANOWISKO 1    — Ekran Taktyczny TOC (Live Drone PiP + Pokaz Zdjec + Pelny Ekran)
      [4000, 4012]  STANOWISKO 2    — Skrzynka ACE Arsenal (przyklad pod synchronizacje F5 ze Stagingiem)
      [4012, 4010]  STANOWISKO 3    — Stolik z Laptopem DURABOOK (Spawner Pojazdow/Dronow)
      [4030, 4020]  LADOWISKO       — Plyta Spawnu Pojazdow + Punkt Serwisowy (Naprawa / Paliwo / Ammo)
      [4040, 4065]  STANOWISKO 4    — Strzelnica UNISTATS (3 cele OPFOR + 1 lekki pojazd wroga)
      [4120, 4120]  SITE 1 (OSIEDLE)— Zabudowania testowe + Kamery CCTV + Cel z foto rozpoznania
      [4050, 3985]  DEFENDER HQ     — Stanowisko Obroncy (@HRU_Defender) + Cywil do rozpytania

    WSKAZOWKA DLA MISSION MAKERA (3DEN):
      Jesli w 3DEN postawisz modul HRU_Module_Staging (np. ze zsynchronizowana skrzynka ACE Arsenal
      lub pojazdami), ten skrypt automatycznie NIE otworzy domyslnego Stagingu — uzyje Twojego modulu!
*/

// Pomocnicza funkcja: stawia tabliczke informacyjna z opisem stanowiska (widoczna pod rolka myszy + na mapie)
private _fncSpawnSign = {
    params ["_pos", "_dir", "_title", "_desc", "_mkrColor"];
    private _sign = createVehicle ["Land_InfoStand_V2_F", _pos, [], 0, "CAN_COLLIDE"];
    _sign setDir _dir;
    _sign allowDamage false;
    _sign setObjectTextureGlobal [0, "\hru_main\data\logo_hru_ca.paa"];
    _sign setVariable ["HRU_SignTitle", _title, true];
    _sign setVariable ["HRU_SignDesc", _desc, true];

    private _mkr = createMarker [format ["HRU_SignMkr_%1_%2", round (_pos select 0), round (_pos select 1)], _pos];
    _mkr setMarkerType "mil_dot";
    _mkr setMarkerColor _mkrColor;
    _mkr setMarkerText _title;
    _sign
};

if (isServer) then {
    private _allSigns = [];

    // --- 0. TABLICA POWITALNA NA PUNKCIE ZBIORKI [4000, 4004] ---
    _allSigns pushBack ([[4000, 4005, 0], 180,
        "PUNKT ZBIORKI // POLIGON HRU",
        "Witaj na Poligonie Testowym @HRU_Core!<br/><br/>" +
        "• <t color='#FFD54F'>[Shift + H]</t> — Tablet HRUTAB / Logistyka HRULOG / Panel Admina HRUSTAFF<br/>" +
        "• <t color='#FFD54F'>[M]</t> — Mapa: Briefing, ORBAT (LIVE), Cele/Intel + po lewej <t color='#b69971'>HRU: Klawiszologia</t><br/>" +
        "• <t color='#FFD54F'>[Shift + T]</t> — Ping Taktyczny 3D  |  <t color='#FFD54F'>[Shift + J]</t> — Gotowość Drużyny<br/>" +
        "• Podejdź do ponumerowanych stanowisk obok, aby przetestować moduły.",
        "ColorWEST"
    ] call _fncSpawnSign);

    // --- 1. STANOWISKO 1: EKRAN TAKTYCZNY / LIVE DRONE PiP [3992, 4012] ---
    private _screen = createVehicle ["Land_TripodScreen_01_large_F", [3992, 4012, 0], [], 0, "CAN_COLLIDE"];
    _screen setDir 155;
    _screen allowDamage false;
    missionNamespace setVariable ["HRU_Test_TacScreen", _screen, true];

    _allSigns pushBack ([[3990, 4010, 0], 155,
        "1. Ekran Taktyczny (Live PiP / Foto)",
        "Demonstracja modułu <t color='#b69971'>HRU: Ekran Taktyczny / Podgląd Drona (PiP)</t>.<br/><br/>" +
        "• Podejdź do dużego monitora i użyj akcji (ACE / rolka), aby otworzyć pełnoekranowy podgląd z przełączaniem wizji (<t color='#FFD54F'>Dzień / NVG / Termowizja FLIR</t>) oraz pokaz zdjęć.<br/>" +
        "• W 3DEN wystarczy postawić moduł i zsynchronizować (F5) z ekranem + opcjonalnym dronem UAV.",
        "ColorBlue"
    ] call _fncSpawnSign);

    // --- 2. STANOWISKO 2: SKRZYNKA ACE ARSENAL [4000, 4012] ---
    private _crate = createVehicle ["B_supplyCrate_F", [4000, 4012, 0], [], 0, "CAN_COLLIDE"];
    _crate setDir 180;
    _crate allowDamage false;
    if (!isNil "ace_arsenal_fnc_initBox") then {
        [_crate, true] call ace_arsenal_fnc_initBox;
    };

    _allSigns pushBack ([[3998, 4012, 0], 180,
        "2. Skrzynka ACE Arsenal (Staging Sync)",
        "Demonstracja wizualnej konfiguracji Whitelisty / Blacklisty dla ekranu Stagingu 3D:<br/><br/>" +
        "1. W 3DEN kliknij PPM na dowolną skrzynkę → <t color='#FFD54F'>Atrybuty → ACE Arsenal</t> i wyklikaj dozwolony sprzęt.<br/>" +
        "2. Zsynchronizuj skrzynkę (<t color='#FFD54F'>F5</t>) z modułem <t color='#b69971'>HRU_Module_Staging</t>.<br/>" +
        "3. Przycisk Arsenału w Stagingu użyje dokładnie tej skrzynki (bez wpisywania ID!).",
        "ColorGreen"
    ] call _fncSpawnSign);

    // --- 3. STANOWISKO 3: STOLIK DURABOOK + LADOWISKO SERWISOWE [4010, 4010] & [4030, 4020] ---
    private _pad = createVehicle ["Land_HelipadSquare_F", [4030, 4020, 0], [], 0, "CAN_COLLIDE"];
    private _mkrPad = createMarker ["HRU_Test_SpawnerPad", [4030, 4020, 0]];
    _mkrPad setMarkerType "mil_box";
    _mkrPad setMarkerColor "ColorBlue";
    _mkrPad setMarkerText "Ladowisko Spawnera + Punkt Serwisowy";

    private _tbl = createVehicle ["Land_CampingTable_small_F", [4010, 4010, 0], [], 0, "CAN_COLLIDE"];
    _tbl setDir 215;
    _tbl allowDamage false;

    private _lap = createVehicle ["Land_Laptop_unfolded_F", [4010, 4010, 0], [], 0, "CAN_COLLIDE"];
    _lap attachTo [_tbl, [0, 0, 0.56]];
    _lap setDir 180;
    _lap allowDamage false;
    missionNamespace setVariable ["HRU_Test_DurabookObj", _lap, true];

    _allSigns pushBack ([[4008, 4011, 0], 215,
        "3. Terminal DURABOOK (Spawner + Serwis)",
        "Terminal Logistyczny Spawnera Pojazdów i Dronów (<t color='#b69971'>hru_spawner</t>).<br/><br/>" +
        "• Podejdź do laptopa na stoliku i wybierz pojazd/drona do spawnu na lądowisku obok.<br/>" +
        "• Wjedź pojazdem na niebieską płytę lądowiska, aby przetestować automatyczny <t color='#FFD54F'>Punkt Serwisowy</t> (Naprawa / Paliwo / Amunicja).",
        "ColorBlue"
    ] call _fncSpawnSign);

    // --- 4. STANOWISKO 4: STRZELNICA UNISTATS / HITBOX [4040..4052, 4065] ---
    private _tgtGrp = createGroup [east, true];
    {
        private _d = _tgtGrp createUnit ["O_Soldier_VR_F", _x, [], 0, "NONE"];
        _d disableAI "PATH";
        _d disableAI "AUTOTARGET";
        _d disableAI "TARGET";
        _d setDir 200;
    } forEach [[4036, 4065, 0], [4042, 4068, 0], [4048, 4065, 0]];

    // Lekki pojazd celu do testu statystyk vehDamaged / killsByCategory
    private _tgtVeh = createVehicle ["O_MRAP_02_F", [4058, 4066, 0], [], 0, "NONE"];
    _tgtVeh setDir 210;

    _allSigns pushBack ([[4030, 4050, 0], 200,
        "4. Strzelnica UNISTATS (Hitbox + Pojazd)",
        "Stanowisko do testowania telemetrii <t color='#b69971'>hru_stats (JSON Schema v3)</t>:<br/><br/>" +
        "• Strzelaj w głowy/tors/kończyny celów OPFOR oraz w pojazd MRAP.<br/>" +
        "• Otwórz <t color='#FFD54F'>HRUTAB → HRUSTAFF → Podgląd Statystyk (LIVE)</t> lub kliknij <t color='#FFD54F'>ENDEX</t>, aby zobaczyć statystyki i zapisać raport JSON.",
        "ColorRed"
    ] call _fncSpawnSign);

    // --- 5. SITE 1: OSIEDLE POLNOCNE [4120, 4120] + CELE INTEL ZE ZDJECIEM ---
    {
        _x params ["_cls", "_offset"];
        createVehicle [_cls, [4120 + (_offset select 0), 4120 + (_offset select 1), 0], [], 0, "NONE"];
    } forEach [
        ["Land_i_House_Big_01_V1_F", [0, 0]],
        ["Land_i_House_Small_01_V2_F", [28, -12]],
        ["Land_i_Shop_01_V1_F", [-24, 18]]
    ];

    if (!isNil "HRU_intel_fnc_addIntelEntry") then {
        [
            "Punkt Kontrolny Północ (Site 1)",
            "Zwiad satelitarny wykrył zabudowania oraz pojazdy patrolowe. Kliknij zdjęcie poniżej, aby otworzyć podgląd na pełnym ekranie.",
            [4120, 4120, 0],
            true,
            sideUnknown,
            true,
            "\hru_menu\data\menu\menu_01.jpg"
        ] call HRU_intel_fnc_addIntelEntry;

        [
            "Strefa Przeładunkowa (Site 2)",
            "Podejrzewany magazyn zaopatrzenia przeciwnika. Zachować ciszę ogniową w pobliżu domostw.",
            [4260, 3920, 0],
            true,
            sideUnknown,
            true
        ] call HRU_intel_fnc_addIntelEntry;
    };

    // --- 6. TRYB OBRONCY (@HRU_Defender), JESLI ZALADOWANY ---
    if (!isNil "HRU_civilians_fnc_serverStartLoop") then {
        missionNamespace setVariable ["HRU_Defender_Active", true, true];
        missionNamespace setVariable ["HRU_Defender_Side", independent, true];
        missionNamespace setVariable ["HRU_Defender_AttackerSide", west, true];
        missionNamespace setVariable ["HRU_Defender_FalseInterval", 120, true];
        call HRU_civilians_fnc_serverStartLoop;

        missionNamespace setVariable ["HRU_CCTV_Nodes", [
            createHashMapFromArray [
                ["id", 1],
                ["label", "Zabudowania Płn. (Site 1)"],
                ["posATL", [4095, 4095, 6.5]],
                ["baseDir", 45],
                ["allowNVG", true]
            ],
            createHashMapFromArray [
                ["id", 2],
                ["label", "Strefa Bazy BLUFOR"],
                ["posATL", [4025, 3985, 6.0]],
                ["baseDir", 320],
                ["allowNVG", true]
            ]
        ], true];

        [] spawn {
            sleep 5;
            if (!isNil "HRU_dispatch_fnc_serverRegisterCall") then {
                ["VEHICLE_LOUD", [4122, 4118, 0], [4110, 4130, 0], "Osiedle Północne VR", true] call HRU_dispatch_fnc_serverRegisterCall;
            };
        };
    };

    missionNamespace setVariable ["HRU_Test_Signs", _allSigns, true];
};

if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player && {alive player} && {!isNull (findDisplay 46)} && {!isNil "CBA_missionTime"} };
        waitUntil { CBA_missionTime > 0.5 };

        if (isNil "HRU_main_fnc_getPresetsData") exitWith {
            hint parseText (
                "<t size='1.20' color='#FF5252'>BRAK AKTYWNEGO MODA @HRU_Core!</t><br/><br/>" +
                "Zaznacz <t color='#b69971'>@HRU_Core</t> w Arma 3 Launcher → Mody."
            );
        };

        // Podpiecie podgladu tabliczek informacyjnych na stanowiskach
        {
            private _s = _x;
            if (!isNull _s) then {
                private _t = _s getVariable ["HRU_SignTitle", "Informacja"];
                _s addAction [
                    format ["<t color='#b69971'>[INFO] %1</t>", _t],
                    {
                        params ["_target"];
                        hint parseText format [
                            "<t size='1.08' font='PuristaSemiBold' color='#b69971'>%1</t><br/><br/><t size='0.90' align='left'>%2</t>",
                            _target getVariable ["HRU_SignTitle", ""],
                            _target getVariable ["HRU_SignDesc", ""]
                        ];
                    },
                    nil, 6, true, true, "", "(_this distance _target) < 5"
                ];
            };
        } forEach (missionNamespace getVariable ["HRU_Test_Signs", []]);

        // Podpiecie Ekranu Taktycznego TOC (Stanowisko 1: Live PiP nad strzelnica/osiedlem + pokaz zdjec)
        private _scr = missionNamespace getVariable ["HRU_Test_TacScreen", objNull];
        if (!isNull _scr && {!isNil "HRU_intel_fnc_initScreenClient"}) then {
            [
                _scr,
                "PODGLĄD TAKTYCZNY // STRZELNICA & SITE 1",
                "PIP",
                [4042, 4065, 1.5],
                ["\hru_menu\data\menu\menu_01.jpg", "\hru_menu\data\menu\menu_02.jpg"],
                8
            ] call HRU_intel_fnc_initScreenClient;
        };

        // Podpiecie terminala DURABOOK (Stanowisko 3) oraz Punktu Serwisowego na ladowisku
        private _lap = missionNamespace getVariable ["HRU_Test_DurabookObj", objNull];
        if (!isNull _lap && {!isNil "HRU_spawner_fnc_openSpawner"}) then {
            _lap setVariable ["HRU_Spawner_Config", [[4030, 4020, 0], 45, [], 0]];
            if (!isNil "ace_interact_menu_fnc_createAction") then {
                private _act = [
                    "HRU_TestDurabook",
                    "Terminal Pojazdów i Dronów (DURABOOK)",
                    "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\car_ca.paa",
                    { [_target] call HRU_spawner_fnc_openSpawner; },
                    { (_player distance _target) < 4.5 }
                ] call ace_interact_menu_fnc_createAction;
                [_lap, 0, ["ACE_MainActions"], _act] call ace_interact_menu_fnc_addActionToObject;
            };
            _lap addAction [
                "<t color='#b69971'>[HRU Logistyka] Otwórz Terminal Pojazdów (DURABOOK)</t>",
                { params ["_target"]; [_target] call HRU_spawner_fnc_openSpawner; },
                nil, 6, true, true, "", "(_this distance _target) < 4"
            ];
        };
        missionNamespace setVariable ["HRU_ServicePads", [[[4030, 4020, 0], 18]]];

        // Domyslny Staging 3D otwieramy TYLKO jesli w 3DEN nie postawiono modulu HRU_Module_Staging!
        // Dzieki temu postawienie HRU_Module_Staging w 3DEN (np. ze skrzynka ACE Arsenal) ma zawsze pierwszenstwo!
        if (count (missionNamespace getVariable ["HRU_Staging_Modules", []]) == 0 && {!isNil "HRU_staging_fnc_openStaging"} && {side group player == west}) then {
            [
                [3960, 3960, 0],
                180,
                "B_MRAP_01_F",
                [4000, 4000, 0],
                0,
                false
            ] call HRU_staging_fnc_openStaging;
        };

        // Wygodne akcje testowe pod rolka myszy
        player addAction [
            "<t color='#b69971'>[TEST HRU] Otwórz Tablet HRUTAB / HRULOG (Shift + H)</t>",
            { if (!isNil "HRU_ctab_fnc_openHruTab") then { call HRU_ctab_fnc_openHruTab; }; }
        ];

        player addAction [
            "<t color='#80DEEA'>[TEST HRU] Przełącz stronę: BLUFOR &lt;-&gt; Obrońca (@HRU_Defender)</t>",
            {
                if (side group player == west) then {
                    private _defGrp = createGroup [independent, true];
                    [player] joinSilent _defGrp;
                    player setPosATL [4051, 3986, 0];
                    hint parseText "<t size='1.1' color='#b69971'>TRYB OBROŃCY (INDEPENDENT)</t><br/>• Otwórz mapę <t color='#FFD54F'>[M]</t> dla Konsoli Dyspozytora LIVE i kamer CCTV.<br/>• Podejdź do cywila obok i rozpytaj go.";
                } else {
                    private _atkGrp = createGroup [west, true];
                    [player] joinSilent _atkGrp;
                    player setPosATL [4000, 4000, 0];
                    hint parseText "<t size='1.1' color='#b69971'>TRYB ATAKUJĄCEGO (BLUFOR)</t>";
                };
            }
        ];

        if (!isNil "HRU_dispatch_fnc_serverRegisterCall") then {
            player addAction [
                "<t color='#FFB74D'>[TEST HRU] Wygeneruj nowe zgłoszenie LIVE od cywila</t>",
                {
                    private _kind = selectRandom ["GUNFIRE", "VEHICLE_LOUD", "GLIMPSE_ARMED", "CELL_INTERFERENCE", "FALSE_ALARM"];
                    [_kind, [4120, 4120, 0], [4105, 4135, 0], "Osiedle Północne VR", true] remoteExecCall ["HRU_dispatch_fnc_serverRegisterCall", 2];
                }
            ];
        };
    };
};
