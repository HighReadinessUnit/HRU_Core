/*
    HRU_safestart_fnc_initPost
    Obsluguje serwerowe odliczanie czasu SafeStartu, kliencka blokade ognia/granatow/obrazen,
    przyciski Ready Check i Start Operacji na mapie (M) oraz karte odprawy wzorowana na zdj. 1.
*/

if (is3DEN) exitWith {};

if (isServer) then {
    [] spawn {
        waitUntil { !isNil "CBA_missionTime" && {CBA_missionTime > 0.2} };
        if (call HRU_main_fnc_isMenuScene) exitWith {};
        if !(missionNamespace getVariable ["HRU_SafeStart_ModuleConfigured", false]) then {
            if (missionNamespace getVariable ["HRU_safestart_autoEnable", true]) then {
                private _durMin = missionNamespace getVariable ["HRU_safestart_durationMin", 0];
                [true, _durMin * 60] call HRU_safestart_fnc_serverSetSafeStart;
            };
        };

        // Odliczanie automatycznego konca SafeStartu (lub 10s odliczania startu) na serwerze
        [{
            if !(missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
            private _endAt = missionNamespace getVariable ["HRU_SafeStart_EndTime", -1];
            if (_endAt > 0 && {CBA_missionTime >= _endAt}) then {
                [false, 0, false] call HRU_safestart_fnc_serverSetSafeStart;
            };
        }, 0.5, []] call CBA_fnc_addPerFrameHandler;
    };
};

["HRU_safestart_countdownStarted", {
    params [["_secs", 10, [0]]];
    if (!hasInterface || {isNull player}) exitWith {};
    [_secs] spawn {
        params ["_s"];
        for "_i" from _s to 1 step -1 do {
            if !(missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
            playSound "ReadoutClick";
            titleText [
                format ["<t size='1.35' font='PuristaSemiBold' color='#b69971'>START OPERACJI ZA %1...</t>", _i],
                "PLAIN DOWN",
                0.25,
                true,
                true
            ];
            uiSleep 1.0;
        };
        titleText ["", "PLAIN DOWN", 0.1];
    };
}] call CBA_fnc_addEventHandler;

["HRU_safestart_stateChanged", {
    params [["_isActive", false, [false]]];
    if (!hasInterface || {isNull player}) exitWith {};

    if (_isActive) then {
        player allowDamage false;
        if (!isNil "ace_safemode_fnc_setWeaponSafety" && {currentWeapon player != ""}) then {
            [player, currentWeapon player, true] call ace_safemode_fnc_setWeaponSafety;
        };
        "HRU_SafeStartLayer" cutRsc ["HRU_SafeStartOverlay", "PLAIN", 0.2, true];
        call HRU_safestart_fnc_updateBriefingCard;
    } else {
        player allowDamage true;
        "HRU_SafeStartLayer" cutText ["", "PLAIN"];

        // Ukryj przyciski SafeStartu na mapie, jesli mapa jest otwarta
        private _mapDisp = findDisplay 12;
        if (!isNull _mapDisp) then {
            {
                private _c = _mapDisp displayCtrl _x;
                if (!isNull _c) then { _c ctrlShow false; };
            } forEach [84520, 84521];
        };

        playSound "FD_Start_F";
        systemChat "[HRU] SAFE START ZAKOŃCZONY — BROŃ ODBLOKOWANA! POWODZENIA!";

        private _doIntro = missionNamespace getVariable [
            "HRU_SafeStart_ModuleIntro",
            missionNamespace getVariable ["HRU_safestart_cinematicIntro", true]
        ];
        if (_doIntro) then {
            [] spawn HRU_safestart_fnc_playCinematicIntro;
        };
    };
}] call CBA_fnc_addEventHandler;

if (!hasInterface) exitWith {};

[] spawn {
    waitUntil { !isNull player && {!isNil "CBA_missionTime"} };
    if (call HRU_main_fnc_isMenuScene) exitWith {
        "HRU_SafeStartLayer" cutText ["", "PLAIN"];
    };

    // Blokada wystrzalow i rzucania granatow podczas SafeStartu (z natychmiastowym kasowaniem pocisku)
    player addEventHandler ["FiredMan", {
        params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile"];
        if !(missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
        if (!isNull _projectile) then { deleteVehicle _projectile; };
        hintSilent "SafeStart AKTYWNY — prowadzenie ognia i rzucanie granatów jest zablokowane.";
    }];

    // Jesli gracz wszedl JIP w trakcie aktywnego SafeStartu
    if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) then {
        player allowDamage false;
        "HRU_SafeStartLayer" cutRsc ["HRU_SafeStartOverlay", "PLAIN", 0.2, true];
    };

    // Przyciski Ready Check (dla Dowodcow) oraz Zakoncz SafeStart (dla Admina/Hosta) na Mapie [M]
    private _fncUpdateMapSafeBtns = {
        disableSerialization;
        private _mapDisp = findDisplay 12;
        if (isNull _mapDisp) exitWith {};

        private _active = missionNamespace getVariable ["HRU_SafeStart_Active", false];
        if (isNull (_mapDisp displayCtrl 84520)) then {
            private _btnReady = _mapDisp ctrlCreate ["HRU_RscButtonTeal", 84520];
            _btnReady ctrlSetPosition [0.235 * safezoneW + safezoneX, 0.045 * safezoneH + safezoneY, 0.145 * safezoneW, 0.036 * safezoneH];
            _btnReady ctrlAddEventHandler ["ButtonClick", {
                [group player] call HRU_safestart_fnc_toggleSquadReady;
            }];
            _btnReady ctrlCommit 0;

            private _btnEndSafe = _mapDisp ctrlCreate ["HRU_RscButtonAmber", 84521];
            _btnEndSafe ctrlSetPosition [0.385 * safezoneW + safezoneX, 0.045 * safezoneH + safezoneY, 0.125 * safezoneW, 0.036 * safezoneH];
            _btnEndSafe ctrlSetText "START OPERACJI (10s)";
            _btnEndSafe ctrlSetTooltip "Uruchom 10-sekundowe odliczanie i rozpocznij operacje dla wszystkich graczy.";
            _btnEndSafe ctrlAddEventHandler ["ButtonClick", {
                [false, 0, true] remoteExecCall ["HRU_safestart_fnc_serverSetSafeStart", 2];
            }];
            _btnEndSafe ctrlCommit 0;
        };

        private _btnR = _mapDisp displayCtrl 84520;
        private _btnE = _mapDisp displayCtrl 84521;
        private _isSL = (leader (group player) == player);
        private _isAdmin = isServer || {serverCommandAvailable "#kick"} || {!isNull (getAssignedCuratorLogic player)};
        private _grpReady = (group player) getVariable ["HRU_SafeStart_Ready", false];

        _btnR ctrlShow (_active && _isSL);
        _btnR ctrlSetText (if (_grpReady) then { "Sekcja: GOTOWA [Zmien]" } else { "Zglos gotowosc sekcji" });
        _btnR ctrlSetBackgroundColor (if (_grpReady) then { [0.38, 0.31, 0.20, 0.96] } else { [0.16, 0.14, 0.11, 0.95] });

        _btnE ctrlShow (_active && _isAdmin);
    };

    missionNamespace setVariable ["HRU_SafeStart_MapBtnsFn", _fncUpdateMapSafeBtns];

    addMissionEventHandler ["Map", {
        params ["_opened"];
        if (_opened) then {
            [] spawn {
                uiSleep 0.03;
                call (missionNamespace getVariable ["HRU_SafeStart_MapBtnsFn", {}]);
            };
        };
    }];

    // Odswiezanie karty SafeStartu co 1 sekunde
    [{
        if !(missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
        if (isNull player) exitWith {};
    if (call HRU_main_fnc_isMenuScene) exitWith {
        "HRU_SafeStartLayer" cutText ["", "PLAIN"];
    };

        player allowDamage false;

        // Nie zaslaniaj lewego panelu podczas wyboru roli w oknie 3D Stagingu (IDD 84100)
        private _stagingOpen = !isNull (findDisplay 84100);
        private _hudDisp = uiNamespace getVariable ["HRU_SafeStartHudDisp", displayNull];

        if (_stagingOpen) then {
            if (!isNull _hudDisp) then { "HRU_SafeStartLayer" cutText ["", "PLAIN"]; };
        } else {
            if (isNull _hudDisp) then {
                "HRU_SafeStartLayer" cutRsc ["HRU_SafeStartOverlay", "PLAIN", 0, true];
            };
            call HRU_safestart_fnc_updateBriefingCard;
        };

        if (!isNull (findDisplay 12)) then {
            call (missionNamespace getVariable ["HRU_SafeStart_MapBtnsFn", {}]);
        };
    }, 1.0, []] call CBA_fnc_addPerFrameHandler;
};
