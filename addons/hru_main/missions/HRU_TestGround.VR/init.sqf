/*
    ====================================================================================
    HRU_TestGround.VR — Szablon Edukacyjny 3DEN + Poligon Testowy (@HRU_Core & @HRU_Defender)
    ====================================================================================
    Wszystkie glowne moduly HRU (Staging, Ekran PiP, Spawner, Serwis, SafeStart,
    UNISTATS, GC, Intel) sa postawione i zsynchronizowane bezposrednio w mission.sqm (3DEN)
    z gotowymi komentarzami!

    Ten plik init.sqf stawia jedynie:
      - fizyczne tabliczki informacyjne przy kazdym stanowisku,
      - strzelnice UNISTATS [4000..4018, 4075] (3 cele OPFOR + 1 MRAP),
      - zabudowania Site 1 [4120, 4120],
      - konfiguracje demonstracyjna @HRU_Defender (kamery CAM-01/CAM-02 + symulator zgloszen),
      - wygodne akcje testowe pod rolka myszy.
*/

private _fncSpawnSign = {
    params ["_pos", "_dir", "_title", "_desc"];
    private _sign = createVehicle ["Land_InfoStand_V2_F", _pos, [], 0, "CAN_COLLIDE"];
    _sign setDir _dir;
    _sign allowDamage false;
    _sign setObjectTextureGlobal [0, "\hru_main\data\logo_hru_ca.paa"];
    _sign setVariable ["HRU_SignTitle", _title, true];
    _sign setVariable ["HRU_SignDesc", _desc, true];
    _sign
};

if (isServer) then {
    private _allSigns = [];

    // 1. Inicjalizacja przykladowej skrzynki ACE Arsenal zsynchronizowanej w 3DEN ze Stagingiem
    if (!isNil "hru_staging_arsenal_box" && {!isNil "ace_arsenal_fnc_initBox"}) then {
        [hru_staging_arsenal_box, true] call ace_arsenal_fnc_initBox;
    };

    // 2. Tabliczki informacyjne przy stanowiskach (z duzym odstepem — zero tloku!)
    _allSigns pushBack ([[4000, 4006, 0], 180,
        "1. STAGING 3D + ACE ARSENAL",
        "Moduł <t color='#b69971'>HRU_Module_Staging</t> zsynchronizowany (F5) z 2 pojazdami i skrzynką ACE Arsenal.<br/><br/>" +
        "• W 3DEN wyklikaj Whitelist/Blacklist na skrzynce (PPM → Atrybuty → ACE Arsenal) i zsynchronizuj ją ze Stagingiem.<br/>" +
        "• Skróty: <t color='#FFD54F'>[Shift+H]</t> Tablet HRUTAB/HRULOG  |  <t color='#FFD54F'>[M]</t> Mapa + Klawiszologia.",
        ""
    ] call _fncSpawnSign);

    _allSigns pushBack ([[3962, 4012, 0], 150,
        "2. EKRAN TAKTYCZNY (Live PiP / Foto)",
        "Moduł <t color='#b69971'>HRU_Module_TacticalScreen</t> zsynchronizowany (F5) z tym monitorem.<br/><br/>" +
        "• Podejdź do monitora i użyj akcji (ACE lub rolka), aby otworzyć pełnoekranowy podgląd z przełączaniem <t color='#FFD54F'>Dzień / NVG / Termowizja FLIR</t>.",
        ""
    ] call _fncSpawnSign);

    _allSigns pushBack ([[4035, 4010, 0], 210,
        "3. SPAWNER DURABOOK + SERWIS",
        "Moduł <t color='#b69971'>HRU_Module_VehicleSpawner</t> zsynchronizowany z laptopem oraz <t color='#b69971'>HRU_Module_ServicePad</t> na lądowisku obok.<br/><br/>" +
        "• Podejdź do laptopa, aby zespawnować pojazd/drona na płycie obok.",
        ""
    ] call _fncSpawnSign);

    _allSigns pushBack ([[4000, 4055, 0], 180,
        "4. STRZELNICA UNISTATS (Hitbox + Pojazd)",
        "Cele do testowania telemetrii <t color='#b69971'>hru_stats (JSON Schema v3)</t>:<br/><br/>" +
        "• Strzelaj w cele OPFOR oraz pojazd MRAP, a następnie otwórz <t color='#FFD54F'>HRUTAB → HRUSTAFF → Podgląd Statystyk (LIVE)</t> lub kliknij <t color='#FFD54F'>ENDEX</t>.",
        ""
    ] call _fncSpawnSign);

    // 3. Strzelnica UNISTATS [4000..4018, 4075] — 75m na polnoc od bazy
    private _tgtGrp = createGroup [east, true];
    {
        private _d = _tgtGrp createUnit ["O_Soldier_VR_F", _x, [], 0, "NONE"];
        _d disableAI "PATH";
        _d disableAI "AUTOTARGET";
        _d disableAI "TARGET";
        _d setDir 180;
    } forEach [[3994, 4075, 0], [4000, 4078, 0], [4006, 4075, 0]];

    private _tgtVeh = createVehicle ["O_MRAP_02_F", [4018, 4076, 0], [], 0, "NONE"];
    _tgtVeh setDir 200;

    // 4. Osiedle Polnocne (Site 1) [4120, 4120]
    {
        _x params ["_cls", "_offset"];
        createVehicle [_cls, [4120 + (_offset select 0), 4120 + (_offset select 1), 0], [], 0, "NONE"];
    } forEach [
        ["Land_i_House_Big_01_V1_F", [0, 0]],
        ["Land_i_House_Small_01_V2_F", [28, -12]],
        ["Land_i_Shop_01_V1_F", [-24, 18]]
    ];

    // 5. Tryb Obroncy (@HRU_Defender), jesli zaladowany
    if (!isNil "HRU_civilians_fnc_serverStartLoop") then {
        missionNamespace setVariable ["HRU_Defender_Active", true, true];
        missionNamespace setVariable ["HRU_Defender_Side", independent, true];
        missionNamespace setVariable ["HRU_Defender_AttackerSide", west, true];
        missionNamespace setVariable ["HRU_Defender_FalseInterval", 120, true];
        call HRU_civilians_fnc_serverStartLoop;

        missionNamespace setVariable ["HRU_CCTV_Nodes", [
            createHashMapFromArray [
                ["id", 1],
                ["label", "Osiedle Północne (Site 1)"],
                ["posATL", [4095, 4095, 7.0]],
                ["baseDir", 45],
                ["allowNVG", true]
            ],
            createHashMapFromArray [
                ["id", 2],
                ["label", "Baza BLUFOR / Plac Zbiórki"],
                ["posATL", [4028, 3982, 6.5]],
                ["baseDir", 320],
                ["allowNVG", true]
            ]
        ], true];

        // Zapisz przykladowy slad blisko cywili, zeby od razu moc przetestowac rozpytanie ze szczegolami!
        private _initSightings = missionNamespace getVariable ["HRU_Defender_RecentSightings", []];
        _initSightings pushBack [[4015, 4035, 0], 35, "uzbrojony patrol piechoty w ciemnych mundurach", CBA_missionTime];
        missionNamespace setVariable ["HRU_Defender_RecentSightings", _initSightings, true];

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
            hint parseText "<t size='1.20' color='#FF5252'>BRAK AKTYWNEGO MODA @HRU_Core!</t><br/><br/>Zaznacz <t color='#b69971'>@HRU_Core</t> w Arma 3 Launcher → Mody.";
        };

        // Podpiecie podgladu tabliczek informacyjnych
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

        // Akcje testowe pod rolka myszy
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
                    player setPosATL [4075, 3972, 0];
                    hint parseText "<t size='1.1' color='#b69971'>TRYB OBROŃCY (INDEPENDENT)</t><br/>• Otwórz mapę <t color='#FFD54F'>[M]</t> — kliknij kamery <t color='#FFD54F'>CAM-01 / CAM-02</t> i sprawdź Konsolę Dyspozytora.<br/>• Podejdź do cywili obok i użyj akcji <t color='#b69971'>[HRU Defender] Rozpytaj cywila</t> (rolka lub ACE).";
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
