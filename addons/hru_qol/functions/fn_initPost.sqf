/*
    HRU_qol_fnc_initPost
    Inicjalizuje:
    1. Inteligentny Garbage Collector po stronie serwera (z 30s uprzedzeniem) + 5s odliczaniem z HRUSTAFF
    2. Crash / Reconnect Recovery
    3. Bezpieczny skrot klawiszowy END (DIK 207, nowe ID klawisza bez kolizji z Alt+F4!) -> Wyciszenie tla 15%
    4. Skrot klawiszowy Shift + T -> Taktyczny Ping 3D w stylu ACE (dwukolorowy #b69971 + obrys, Nick [Grupa])
    5. Smart 1PP/3PP + plynny Anty-Peek 3PP z miekkim przejsciem kamery
    6. Pasek FPS Serwera i AI w interfejsie Zeusa (#b69971)
    7. Kamera Headcam druzyny po smierci (MP oraz SP/Edytor)
*/

if (is3DEN) exitWith {};

if (isServer) then {
    missionNamespace setVariable ["HRU_QOL_SavedSnapshots", createHashMap];
    missionNamespace setVariable ["HRU_GC_LastRun", CBA_missionTime];

    // Sprzatanie wirtualnego kierowcy Trybu Solo, jesli gracz rozlaczyl sie z serwera podczas jazdy
    addMissionEventHandler ["HandleDisconnect", {
        params ["_unit", "_id", "_uid"];
        {
            if ((_x getVariable ["HRU_SoloDriver_Virtual", false]) && {(_x getVariable ["HRU_SoloDriver_OwnerUID", ""]) == _uid}) then {
                private _v = vehicle _x;
                private _g = group _x;
                moveOut _x;
                deleteVehicle _x;
                if (!isNull _v && {_v != _x}) then {
                    _v setVariable ["HRU_SoloDriver_Unit", objNull, true];
                    _v setVariable ["HRU_SoloDriver_Controller", objNull, true];
                };
                if (!isNull _g && {count (units _g) == 0}) then { deleteGroup _g; };
            };
        } forEach allUnits;
        false
    }];

    [{
        if !(missionNamespace getVariable ["HRU_qol_enableGC", true]) exitWith {};
        if (missionNamespace getVariable ["HRU_GC_CountdownActive", false]) exitWith {};
        private _modIntv = missionNamespace getVariable ["HRU_GC_CustomInterval", -1];
        private _intv = if (_modIntv > 0) then { _modIntv } else { missionNamespace getVariable ["HRU_qol_gcIntervalSec", 180] };
        if ((CBA_missionTime - (missionNamespace getVariable ["HRU_GC_LastRun", 0])) >= _intv) then {
            missionNamespace setVariable ["HRU_GC_LastRun", CBA_missionTime + 30];
            [-1, objNull, 30] spawn HRU_qol_fnc_runGarbageCollector;
        };
    }, 10.0, []] call CBA_fnc_addPerFrameHandler;
};

["HRU_qol_applyRecovery", {
    params [["_targetUnit", objNull, [objNull]], ["_snap", []]];
    if (!hasInterface || {_targetUnit != player} || {count _snap < 5}) exitWith {};

    _snap params ["_posATL", "_dir", "_loadout", "_roleId", "_roleName"];

    player setVariable ["HRU_Staging_Deployed", true, true];
    if (!isNull (findDisplay 84100)) then { closeDialog 0; };
    if (!isNil "HRU_staging_fnc_cleanupScene") then { call HRU_staging_fnc_cleanupScene; };

    if (count _loadout == 10) then { player setUnitLoadout _loadout; };
    if (_roleId != "") then { player setVariable ["HRU_Staging_RoleId", _roleId, true]; };
    if (_roleName != "") then { player setVariable ["HRU_Staging_RoleName", _roleName, true]; };
    [player] call HRU_main_fnc_applyUnitInsignia;

    if ((_posATL select 2) < 15) then {
        player setPosATL _posATL;
        player setDir _dir;
    };

    titleText ["<t size='0.95' color='#b69971'>[HRU Recovery] Przywrócono ekwipunek i pozycję sprzed rozłączenia.</t>", "PLAIN DOWN", 0.3, true, true];
}] call CBA_fnc_addEventHandler;

// Powiadomienia i licznik Garbage Collectora (30s z addona / 5s z tabletu HRUSTAFF) w kolorze #b69971
["HRU_qol_gcCountdown", {
    params [["_secs", 5, [0]], ["_isManual", false, [false]]];
    if (!hasInterface || {isNull player}) exitWith {};

    if (_isManual) then {
        [_secs] spawn {
            params ["_s"];
            for "_i" from _s to 1 step -1 do {
                playSound "ReadoutClick";
                titleText [
                    format ["<t size='0.95' font='PuristaMedium' color='#b69971'>[HRU GC] Czyszczenie mapy za %1 s...</t>", _i],
                    "PLAIN DOWN",
                    0.2,
                    true,
                    true
                ];
                uiSleep 1.0;
            };
            titleText ["", "PLAIN DOWN", 0.1];
        };
    } else {
        titleText [
            format ["<t size='0.88' color='#b69971'>[HRU GC] Automatyczne czyszczenie mapy za %1 sekund...</t>", _secs],
            "PLAIN DOWN",
            0.35,
            true,
            true
        ];
    };
}] call CBA_fnc_addEventHandler;

["HRU_qol_gcSummary", {
    params [["_deadCnt", 0, [0]], ["_holderCnt", 0, [0]], ["_isManual", false, [false]]];
    if (!hasInterface || {isNull player}) exitWith {};
    titleText [
        format ["<t size='0.86' color='#b69971'>[HRU GC] Oczyszczono mapę: %1 ciał/wraków, %2 przedmiotów.</t>", _deadCnt, _holderCnt],
        "PLAIN DOWN",
        0.3,
        true,
        true
    ];
}] call CBA_fnc_addEventHandler;

// Odbior taktycznego Pingu 3D od czlonkow strony w promieniu 45m (z kolorem grupy!)
["HRU_qol_tacticalPing", {
    params [["_sender", objNull], ["_targetPosASL", [0,0,0]], ["_senderName", ""], ["_grpName", ""], ["_rgb", [0.714, 0.600, 0.443]]];
    if (!hasInterface || {isNull player} || {isNull _sender}) exitWith {};
    if (side group _sender != side group player) exitWith {};
    if ((player distance _sender) > 45) exitWith {};

    private _pings = missionNamespace getVariable ["HRU_QOL_ActivePings", []];
    _pings pushBack [_targetPosASL, _senderName, _grpName, _rgb, diag_tickTime, diag_tickTime + 4.2];
    missionNamespace setVariable ["HRU_QOL_ActivePings", _pings];
    playSound "ReadoutClick";
}] call CBA_fnc_addEventHandler;

if (!hasInterface) exitWith {};

// Nowe, bezpieczne ID skrotu klawiszowego END (DIK 207) — usuwa dawny zapis F4 z profilu CBA (brak ryzyka Alt+F4!)
[
    "HRU Operations",
    "HRU_AudioDuckSafeKey",
    ["Wycisz hałas silników / tła do 15% (Odprawa)", "Bezpieczny skrót (domyślnie END) przytłumiający dźwięki gry do 15% na czas odprawy lub lotu śmigłowcem."],
    { call HRU_qol_fnc_toggleAudioDucking; true },
    {},
    [207, [false, false, false]]
] call CBA_fnc_addKeybind;

// Skrot klawiszowy Shift + T (DIK 20 + Shift) -> Taktyczne wskazanie kierunku / Ping 3D w stylu ACE
[
    "HRU Operations",
    "HRU_TacticalPingKey",
    ["Wskaż rejon drużynie (Ping 3D)", "Wskazuje orientacyjny rejon na celowniku dla sojuszników w promieniu 45m."],
    { call HRU_qol_fnc_sendTacticalPing; true },
    {},
    [20, [true, false, false]]
] call CBA_fnc_addKeybind;

// Skrot klawiszowy Alt + HOME (DIK 199 + Alt, brak kolizji z ACE microDAGR pod samym HOME!) -> Tryb Kinowy
[
    "HRU Operations",
    "HRU_CinematicHudAltKey",
    ["Tryb Kinowy (Ukryj / Pokaż cały HUD + staminę + mody)", "Ukrywa cały interfejs gry wraz ze staminą i nakładkami modów (DUI, ACE, TFAR, czat, HRU) dla czystego, kinowego obrazu."],
    { call HRU_qol_fnc_toggleCinematicHud; true },
    {},
    [199, [false, false, true]]
] call CBA_fnc_addKeybind;

// Opcjonalny skrot klawiszowy CBA (domyslnie NIEPRZYPISANY — brak kolizji z klawiszem V do wysiadania z pojazdu!)
[
    "HRU Operations",
    "HRU_ToggleSoloVehicleKey",
    ["Tryb Solo w pojeździe (Kierowca + Strzelec jednocześnie)", "Opcjonalny skrót do przełączania Trybu Solo (domyślnie nieprzypisany; główna aktywacja jest pod klawiszem Win w ACE wewnątrz pojazdu)."],
    { call HRU_qol_fnc_toggleSoloVehicle; true },
    {},
    [0, [false, false, false]]
] call CBA_fnc_addKeybind;

[] spawn {
    waitUntil { !isNull player && {!isNil "CBA_missionTime"} && {CBA_missionTime > 0.8} };
    if (call HRU_main_fnc_isMenuScene) exitWith {};

    // Akcje ACE3 dla Trybu Solo w pojezdzie (Kierowca + Strzelec jednoczesnie)
    // Dostepne pod samym klawiszem Win (ACE_MainActions = 0) ORAZ pod Ctrl+Win (ACE_SelfActions = 1) wewnatrz pojazdu!
    if (!isNil "ace_interact_menu_fnc_createAction") then {
        private _soloVehAct = [
            "HRU_SoloVehicleToggle",
            "Tryb Solo: Kierowca + Strzelec (WŁ./WYŁ.)",
            "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\car_ca.paa",
            { call HRU_qol_fnc_toggleSoloVehicle; },
            {
                (missionNamespace getVariable ["HRU_qol_allowSoloVehicle", true])
                && {alive _player}
                && {alive _target}
                && {vehicle _player == _target}
                && {
                    private _d = driver _target;
                    ((count (allTurrets [_target, false])) > 0)
                    && {(isNull _d) || {_d == _player} || {!isPlayer _d}}
                }
            }
        ] call ace_interact_menu_fnc_createAction;
        ["LandVehicle", 0, ["ACE_MainActions"], _soloVehAct, true] call ace_interact_menu_fnc_addActionToClass;
        ["Air", 0, ["ACE_MainActions"], _soloVehAct, true] call ace_interact_menu_fnc_addActionToClass;
        ["Ship", 0, ["ACE_MainActions"], _soloVehAct, true] call ace_interact_menu_fnc_addActionToClass;
        ["LandVehicle", 1, ["ACE_SelfActions"], _soloVehAct, true] call ace_interact_menu_fnc_addActionToClass;
        ["Air", 1, ["ACE_SelfActions"], _soloVehAct, true] call ace_interact_menu_fnc_addActionToClass;
        ["Ship", 1, ["ACE_SelfActions"], _soloVehAct, true] call ace_interact_menu_fnc_addActionToClass;

        // Pozwala innemu zywemu graczowi zwolnic fotel kierowcy, gdy woz jest w Trybie Solo
        private _releaseSoloAct = [
            "HRU_SoloVehicleReleaseDriver",
            "Zwolnij fotel kierowcy (Wyłącz Tryb Solo)",
            "\a3\ui_f\data\IGUI\Cfg\Actions\getindriver_ca.paa",
            {
                params ["_target", "_player"];
                private _vDrv = _target getVariable ["HRU_SoloDriver_Unit", objNull];
                if (!isNull _vDrv) then {
                    [[_target, _vDrv], {
                        params ["_v", "_d"];
                        if (!isNull _d) then {
                            private _g = group _d;
                            moveOut _d;
                            deleteVehicle _d;
                            if (!isNull _g && {count (units _g) == 0}) then { deleteGroup _g; };
                        };
                        if (!isNull _v) then {
                            _v setVariable ["HRU_SoloDriver_Unit", objNull, true];
                            _v setVariable ["HRU_SoloDriver_Controller", objNull, true];
                        };
                    }] remoteExec ["call", 2];
                    systemChat "[HRU] Zwolniono fotel kierowcy — możesz wsiąść za kierownicę.";
                };
            },
            {
                alive _target
                && {!isNull (_target getVariable ["HRU_SoloDriver_Unit", objNull])}
            }
        ] call ace_interact_menu_fnc_createAction;
        ["LandVehicle", 0, ["ACE_MainActions"], _releaseSoloAct, true] call ace_interact_menu_fnc_addActionToClass;
    };

    // Rysowanie taktycznych Pingow 3D w kolorze grupy nadawcy + ciemny obrys kontrastowy widoczny na jasnych budynkach Altis!
    addMissionEventHandler ["Draw3D", {
        private _pings = missionNamespace getVariable ["HRU_QOL_ActivePings", []];
        if (count _pings == 0) exitWith {};
        private _now = diag_tickTime;
        private _showGrp = missionNamespace getVariable ["HRU_qol_pingShowGroup", true];
        private _keep = [];
        {
            _x params ["_posASL", "_who", "_grpId", "_rgb", "_startT", "_exp"];
            if (_now < _exp) then {
                private _life = ((_now - _startT) / ((_exp - _startT) max 0.1)) max 0 min 1;
                private _alpha = if (_life < 0.12) then { _life / 0.12 } else { (1 - ((_life - 0.12) / 0.88)) max 0 };
                private _pulse = 1.25 + (0.38 * ((1 - _life) max 0));
                private _posAGL = ASLToAGL _posASL;
                private _lbl = if (_showGrp && {_grpId != ""}) then {
                    format ["%1 [%2]", _who, _grpId]
                } else {
                    _who
                };
                _rgb params [["_cr", 0.714], ["_cg", 0.600], ["_cb", 0.443]];
                drawIcon3D [
                    "\hru_qol\data\ping_ring_ca.paa",
                    [_cr, _cg, _cb, _alpha * 0.96],
                    _posAGL,
                    _pulse, _pulse, 0,
                    _lbl,
                    2, 0.029, "PuristaMedium"
                ];
                _keep pushBack _x;
            };
        } forEach _pings;
        if (count _keep != count _pings) then {
            missionNamespace setVariable ["HRU_QOL_ActivePings", _keep];
        };
    }];

    // Crash Recovery przy powrocie JIP po zdjeciu SafeStartu
    if (didJIP && {missionNamespace getVariable ["HRU_qol_crashRecovery", true]} && {!(missionNamespace getVariable ["HRU_SafeStart_Active", false])}) then {
        [player, getPlayerUID player] remoteExecCall ["HRU_qol_fnc_serverRequestRecovery", 2];
    };

    // Kamera z helmu czlonkow druzyny po smierci (dziala zarowno w MP, jak i w Edytorze / SP!)
    player addEventHandler ["Killed", {
        if (missionNamespace getVariable ["HRU_qol_respawnHeadcam", true]) then {
            [] spawn HRU_qol_fnc_startRespawnHeadcam;
        };
    }];

    // Auto-zapis stanu gracza co 30 sekund (Crash Recovery)
    [{
        if (isNull player || {!alive player}) exitWith {};
        if !(missionNamespace getVariable ["HRU_qol_crashRecovery", true]) exitWith {};
        if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
        private _uid = getPlayerUID player;
        if (_uid == "") exitWith {};
        [_uid, getPosATL player, getDir player, getUnitLoadout player, player getVariable ["HRU_Staging_RoleId", ""], player getVariable ["HRU_Staging_RoleName", ""]] remoteExecCall ["HRU_qol_fnc_serverSavePlayerState", 2];
    }, 30.0, []] call CBA_fnc_addPerFrameHandler;

    // Smart 1PP/3PP + Plynny, dwukierunkowy Anty-Peek 3PP:
    // - Uruchamia sie dopiero tuz przy samym murze (<= 4.6m od sciany >1.45m wys.) — bez zbyt wczesnego wyrywania kamery z daleka!
    // - Zero migajacego napisu: powolne, miekkie wejscie w czern (0.42s) -> zmiana do 1PP -> powolne wyjscie z czerni (0.48s)
    // - Po odjechaniu od przeszkody (> 6.5m) rownie plynnie przywraca widok 3PP!
    [{
        private _smart3PP = missionNamespace getVariable ["HRU_qol_smart3PP", false];
        private _antiPeek = missionNamespace getVariable ["HRU_qol_antiPeek3PP", true];
        if (!_smart3PP && {!_antiPeek}) exitWith {};
        if (isNull player || {!alive player}) exitWith {};
        if (missionNamespace getVariable ["HRU_QOL_CamTransitioning", false]) exitWith {};

        private _veh = vehicle player;
        if (_veh == player) exitWith {
            missionNamespace setVariable ["HRU_QOL_Forced1PP", false];
            if (_smart3PP && {cameraView == "EXTERNAL"}) then {
                player switchCamera "INTERNAL";
            };
        };

        private _isSoloCtl = (_veh getVariable ["HRU_SoloDriver_Controller", objNull]) == player;
        if (_smart3PP && {driver _veh != player} && {!_isSoloCtl} && {cameraView == "EXTERNAL"}) exitWith {
            _veh switchCamera "INTERNAL";
        };

        if (!_antiPeek || {_veh isKindOf "Air"}) exitWith {};

        // Pomocniczy pomiar odleglosci do wysokich murow / budynkow (> 1.45m wys.)
        private _fncHasWallWithin = {
            params ["_radius"];
            if (count (nearestTerrainObjects [_veh, ["HOUSE", "WALL", "BUILDING"], _radius, false]) > 0) exitWith { true };
            private _edenWalls = (nearestObjects [_veh, ["Static", "Building", "House", "Wall"], _radius]) select {
                _x != _veh && {
                    private _bb = boundingBoxReal _x;
                    (((_bb select 1) select 2) - ((_bb select 0) select 2)) > 1.45
                }
            };
            (count _edenWalls > 0)
        };

        if (cameraView == "EXTERNAL") then {
            private _camASL = AGLToASL (positionCameraToWorld [0, 0, 0]);
            private _losBlocked = count (lineIntersectsSurfaces [eyePos player, _camASL, player, _veh, true, 1, "GEOM", "VIEW"]) > 0;
            private _wallClose  = [4.6] call _fncHasWallWithin;

            if (_losBlocked || _wallClose) then {
                missionNamespace setVariable ["HRU_QOL_CamTransitioning", true];
                missionNamespace setVariable ["HRU_QOL_Forced1PP", true];
                [_veh] spawn {
                    params ["_v"];
                    "HRU_AntiPeekFade" cutText [
                        "<t size='0.95' font='PuristaMedium' color='#b69971'>ANTY-PEEK // WIDOK 1. OSOBY</t>",
                        "BLACK OUT",
                        0.42,
                        true,
                        true
                    ];
                    uiSleep 0.42;
                    if (!isNull _v && {vehicle player == _v} && {cameraView == "EXTERNAL"}) then {
                        _v switchCamera "INTERNAL";
                    };
                    uiSleep 0.08;
                    "HRU_AntiPeekFade" cutText [
                        "<t size='0.95' font='PuristaMedium' color='#b69971'>ANTY-PEEK // WIDOK 1. OSOBY</t>",
                        "BLACK IN",
                        0.48,
                        true,
                        true
                    ];
                    uiSleep 0.48;
                    "HRU_AntiPeekFade" cutText ["", "PLAIN", 0.1];
                    missionNamespace setVariable ["HRU_QOL_CamTransitioning", false];
                };
            };
        } else {
            // Jesli kamera zostala wczesniej przelaczona przez Anty-Peek, po odjechaniu (> 6.5m) plynnie wroc do 3PP
            if ((missionNamespace getVariable ["HRU_QOL_Forced1PP", false]) && {cameraView == "INTERNAL"}) then {
                private _stillNearWall = [6.5] call _fncHasWallWithin;
                if (!_stillNearWall) then {
                    missionNamespace setVariable ["HRU_QOL_CamTransitioning", true];
                    missionNamespace setVariable ["HRU_QOL_Forced1PP", false];
                    [_veh] spawn {
                        params ["_v"];
                        "HRU_AntiPeekFade" cutText [
                            "<t size='0.90' font='PuristaMedium' color='#b69971'>ANTY-PEEK // POWRÓT DO 3. OSOBY</t>",
                            "BLACK OUT",
                            0.38,
                            true,
                            true
                        ];
                        uiSleep 0.38;
                        if (!isNull _v && {vehicle player == _v} && {cameraView == "INTERNAL"}) then {
                            _v switchCamera "EXTERNAL";
                        };
                        uiSleep 0.08;
                        "HRU_AntiPeekFade" cutText [
                            "<t size='0.90' font='PuristaMedium' color='#b69971'>ANTY-PEEK // POWRÓT DO 3. OSOBY</t>",
                            "BLACK IN",
                            0.45,
                            true,
                            true
                        ];
                        uiSleep 0.45;
                        "HRU_AntiPeekFade" cutText ["", "PLAIN", 0.1];
                        missionNamespace setVariable ["HRU_QOL_CamTransitioning", false];
                    };
                };
            };
        };
    }, 0.12, []] call CBA_fnc_addPerFrameHandler;

    // Pasek Monitora FPS Serwera i AI w interfejsie Zeusa (Y -> IDD 312) w palecie #b69971
    // Respektuje zarowno ukrycie UI Zeusa klawiszem BACKSPACE, jak i Tryb Kinowy HRU (Alt + HOME)!
    [{
        disableSerialization;
        private _zeusDisp = findDisplay 312;
        if (isNull _zeusDisp) exitWith {};

        private _bar = _zeusDisp displayCtrl 84980;
        if (isNull _bar) then {
            _bar = _zeusDisp ctrlCreate ["HRU_RscStructured", 84980];
            _bar ctrlSetPosition [0.34 * safezoneW + safezoneX, 0.004 * safezoneH + safezoneY, 0.32 * safezoneW, 0.026 * safezoneH];
            _bar ctrlSetBackgroundColor [0.04, 0.04, 0.04, 0.86];
            _bar ctrlCommit 0;
        };

        // Wykryj czy Zeus schowal swoj interfejs (BACKSPACE wygasza panele boczne i kompas na IDD 312)
        private _zeusNativeVisible = ({
            (ctrlIDC _x != 84980) && !(ctrlIDC _x in [50, 51]) && ctrlShown _x && ((ctrlFade _x) < 0.5)
        } count (allControls _zeusDisp)) > 0;

        private _shouldHide = (!_zeusNativeVisible) || {missionNamespace getVariable ["HRU_QOL_CinematicHud", false]};
        if (_shouldHide) exitWith {
            if (ctrlShown _bar || {(ctrlFade _bar) < 0.99}) then {
                _bar ctrlShow false;
                _bar ctrlSetFade 1;
                _bar ctrlCommit 0;
            };
        };

        if (!(ctrlShown _bar) || {(ctrlFade _bar) > 0.01}) then {
            _bar ctrlShow true;
            _bar ctrlSetFade 0;
            _bar ctrlCommit 0;
        };

        private _diag = missionNamespace getVariable ["HRU_Server_DiagStats", [round diag_fps, count allPlayers, 0]];
        _diag params ["_sFps", "_pCnt", "_aiCnt"];
        private _fpsCol = if (_sFps >= 25) then {"#b69971"} else {"#FF8A65"};
        _bar ctrlSetStructuredText parseText format [
            "<t align='center' size='0.78' color='#E0D8CC'><t color='#b69971' font='PuristaSemiBold'>[HRU ZEUS]</t>  Serwer: <t color='%1'>%2 FPS</t>  |  Gracze: %3  |  AI: %4</t>",
            _fpsCol, _sFps, _pCnt, _aiCnt
        ];
    }, 0.25, []] call CBA_fnc_addPerFrameHandler;
};
