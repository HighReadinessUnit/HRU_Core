/*
    HRU_staging_fnc_initPost
    Rejestracja eventow CBA dla synchronizacji MP oraz automatyczne otwarcie ekranu Stagingu:
    - zarowno z modulu 3DEN (HRU_Module_Staging),
    - jak i automatycznie wg polozenia jednostki na mapie (gdy modul nie zostal postawiony, a opcja CBA jest wlaczona).
*/

["HRU_staging_unitUpdated", {
    params [["_unit", objNull, [objNull]]];
    if (!hasInterface) exitWith {};
    if (isNull _unit || {group _unit != group player}) exitWith {};

    private _dummies = missionNamespace getVariable ["HRU_Staging_SlotEntries", []];
    {
        _x params ["_slotUnit", "_dummyObj"];
        if (_slotUnit isEqualTo _unit && {!isNull _dummyObj}) then {
            _dummyObj setUnitLoadout (getUnitLoadout _unit);
        };
    } forEach _dummies;

    if (!isNull (uiNamespace getVariable ["HRU_StagingDisplay", displayNull])) then {
        [] spawn HRU_staging_fnc_refreshStagingUI;
    };
}] call CBA_fnc_addEventHandler;

["HRU_staging_squadDeployed", {
    params [["_grp", grpNull, [grpNull]], ["_veh", objNull, [objNull]], ["_deployPos", [0,0,0], [[]]], ["_deployDir", 0, [0]], ["_moveInVeh", false, [false]], ["_singleUnit", objNull, [objNull]], ["_allVehs", [], [[]]]];
    if (!hasInterface) exitWith {};
    if (_grp != group player) exitWith {};
    if (!isNull _singleUnit && {_singleUnit != player}) exitWith {};

    player setVariable ["HRU_Staging_Deployed", true, true];
    missionNamespace setVariable ["HRU_Staging_ReopeningArsenal", false];

    if (!isNull (findDisplay 84100)) then {
        closeDialog 0;
    };
    call HRU_staging_fnc_cleanupScene;

    [_veh, _deployPos, _deployDir, _moveInVeh, _allVehs] spawn {
        params ["_veh", "_deployPos", "_deployDir", "_moveInVeh", "_allVehs"];
        cutText ["", "BLACK OUT", 0.30];
        sleep 0.35;

        if (_moveInVeh && {(count _allVehs > 0) || {!isNull _veh}}) then {
            private _vehPool = if (count _allVehs > 0) then { _allVehs } else { [_veh] };
            private _moved = false;
            {
                if (!isNull _x && {player moveInAny _x}) exitWith { _moved = true; };
            } forEach _vehPool;
            if (!_moved) then {
                player setPosATL (_deployPos getPos [4 + random 2, random 360]);
                player setDir _deployDir;
            };
        } else {
            private _idx = (units group player) find player;
            private _offsetPos = _deployPos getPos [3.2 + (_idx * 1.3), _deployDir + 90];
            if (!isNull _veh) then {
                _offsetPos = (_veh getPos [4.8, (_deployDir + 150 + (_idx * 22))]);
            };
            player setPosATL [_offsetPos select 0, _offsetPos select 1, 0];
            player setDir _deployDir;
        };

        if (!isNil "TFAR_fnc_haveSWRadio" && {!isNil "TFAR_fnc_activeSwRadio"} && {!isNil "TFAR_fnc_setSwFrequency"}) then {
            if (call TFAR_fnc_haveSWRadio) then {
                private _presets = call HRU_main_fnc_getPresetsData;
                private _squads = _presets getOrDefault ["squads", []];
                if (count _squads > 0) then {
                    private _srFreq = (_squads select 0) getOrDefault ["srFreq", ""];
                    private _swRadio = call TFAR_fnc_activeSwRadio;
                    if (_srFreq != "" && {!isNil "_swRadio"} && {_swRadio isEqualType "" && {_swRadio != ""}}) then {
                        [_swRadio, _srFreq] call TFAR_fnc_setSwFrequency;
                    };
                };
            };
        };

        sleep 0.35;
        cutText ["", "BLACK IN", 0.75];
    };
}] call CBA_fnc_addEventHandler;

["ace_arsenal_displayClosed", {
    if (!hasInterface) exitWith {};
    if (missionNamespace getVariable ["HRU_Staging_ReopeningArsenal", false]) then {
        missionNamespace setVariable ["HRU_Staging_ReopeningArsenal", false];
        ["HRU_staging_unitUpdated", [player]] call CBA_fnc_globalEvent;
        [] spawn {
            sleep 0.1;
            private _savedArgs = missionNamespace getVariable ["HRU_Staging_LastArgs", []];
            _savedArgs call HRU_staging_fnc_openStaging;
        };
    };
}] call CBA_fnc_addEventHandler;

["HRU_orbat_updated", {
    if (!hasInterface) exitWith {};
    if (!isNull (uiNamespace getVariable ["HRU_StagingDisplay", displayNull])) then {
        [] spawn HRU_staging_fnc_refreshStagingUI;
    };
}] call CBA_fnc_addEventHandler;

if (!hasInterface) exitWith {};

// Skrot klawiszowy Shift + J (DIK 36 + Shift) -> Wlaczenie / Wylaczenie okienka podgladu gotowosci druzyny dla Dowodcy
[
    "HRU Operations",
    "HRU_ToggleLeaderReadyHudKey",
    ["Okienko gotowości drużyny (Dowódca — Wł./Wył.)", "Przełącza boczne okienko podglądu na żywo kto w drużynie oznaczył gotowość (✓)."],
    {
        private _cur = missionNamespace getVariable ["HRU_Staging_ShowLeaderHud", true];
        missionNamespace setVariable ["HRU_Staging_ShowLeaderHud", !_cur];
        playSound "ReadoutClick";
        if (_cur) then {
            "HRU_LeaderReadyLayer" cutText ["", "PLAIN"];
        };
        true
    },
    {},
    [36, [true, false, false]]
] call CBA_fnc_addKeybind;

[] spawn {
    waitUntil { !isNull player && {alive player} && {!isNull (findDisplay 46)} && {CBA_missionTime > 0.6} };
    if (call HRU_main_fnc_isMenuScene) exitWith {};

    // Akcje ACE Self-Interaction: widoczne WYLACZNIE gdy na misji postawiono modul HRU_Module_Staging
    // oraz trwa SafeStart LUB gracz wszedl pierwszy raz (JIP) i nie odbyl jeszcze startowego Stagingu!
    if (!isNil "ace_interact_menu_fnc_createAction") then {
        private _reopenAct = [
            "HRU_ReopenStaging",
            "Ekran Spawna 3D (Wybór roli)",
            "\a3\ui_f\data\IGUI\Cfg\Actions\gear_ca.paa",
            {
                private _savedArgs = missionNamespace getVariable ["HRU_Staging_LastArgs", []];
                if (count _savedArgs > 0) then {
                    _savedArgs call HRU_staging_fnc_openStaging;
                };
            },
            {
                (count ((missionNamespace getVariable ["HRU_Staging_Modules", []]) select {!isNull _x}) > 0)
                && {(count (missionNamespace getVariable ["HRU_Staging_LastArgs", []])) > 0}
                && {
                    (missionNamespace getVariable ["HRU_SafeStart_Active", false])
                    || {!(player getVariable ["HRU_Staging_Deployed", false])}
                }
            }
        ] call ace_interact_menu_fnc_createAction;
        [player, 1, ["ACE_SelfActions", "ACE_Equipment"], _reopenAct] call ace_interact_menu_fnc_addActionToObject;

        private _rdyAct = [
            "HRU_ToggleMyReady",
            "Zgłoś / Cofnij Gotowość (✓)",
            "\a3\ui_f\data\IGUI\Cfg\Actions\ico_ON_ca.paa",
            { call HRU_staging_fnc_toggleReadyStatus; },
            {
                (missionNamespace getVariable ["HRU_SafeStart_Active", false])
                || {
                    (count ((missionNamespace getVariable ["HRU_Staging_Modules", []]) select {!isNull _x}) > 0)
                    && {!(player getVariable ["HRU_Staging_Deployed", false])}
                }
            }
        ] call ace_interact_menu_fnc_createAction;
        [player, 1, ["ACE_SelfActions", "ACE_Equipment"], _rdyAct] call ace_interact_menu_fnc_addActionToObject;
    };

    // Boczne okienko podgladu gotowosci czlonkow druzyny na zywo dla Dowodcy Druzyny (przelaczane klawiszem Shift + J)
    missionNamespace setVariable ["HRU_Staging_ShowLeaderHud", true];
    [{
        disableSerialization;
        if (isNull player || {!alive player} || {call HRU_main_fnc_isMenuScene}) exitWith {
            "HRU_LeaderReadyLayer" cutText ["", "PLAIN"];
        };

        private _zeusDisp = findDisplay 312;
        private _zeusUiHidden = !isNull _zeusDisp && {
            ({ (ctrlIDC _x != 84980) && !(ctrlIDC _x in [50, 51]) && ctrlShown _x && ((ctrlFade _x) < 0.5) } count (allControls _zeusDisp)) == 0
        };
        private _cinHide = (missionNamespace getVariable ["HRU_QOL_CinematicHud", false]) || _zeusUiHidden;

        private _grp = group player;
        private _isSL = (leader _grp == player);
        private _wantShow = missionNamespace getVariable ["HRU_Staging_ShowLeaderHud", true];
        private _inStaging = !isNull (findDisplay 84100);

        if (!_isSL || {!_wantShow} || {_inStaging} || {_cinHide}) exitWith {
            if (!isNull (uiNamespace getVariable ["HRU_LeaderReadyDisp", displayNull])) then {
                "HRU_LeaderReadyLayer" cutText ["", "PLAIN"];
            };
        };

        private _disp = uiNamespace getVariable ["HRU_LeaderReadyDisp", displayNull];
        if (isNull _disp) then {
            "HRU_LeaderReadyLayer" cutRsc ["HRU_LeaderReadinessHud", "PLAIN", 0.15, true];
            _disp = uiNamespace getVariable ["HRU_LeaderReadyDisp", displayNull];
        };
        if (isNull _disp) exitWith {};

        private _bg  = _disp displayCtrl 84191;
        private _txt = _disp displayCtrl 84192;
        private _members = units _grp;
        private _rdyCnt = {(_x getVariable ["HRU_Staging_Ready", false]) || {!(isPlayer _x)}} count _members;

        private _lines = [];
        {
            private _rdy = (_x getVariable ["HRU_Staging_Ready", false]) || {!(isPlayer _x)};
            private _role = _x getVariable ["HRU_Staging_RoleName", "Operator"];
            private _ico = if (_rdy) then {
                "<img size='0.84' color='#5CD669' image='\a3\ui_f\data\IGUI\Cfg\Actions\ico_ON_ca.paa'/>"
            } else {
                "<img size='0.78' color='#787066' image='\a3\ui_f\data\IGUI\Cfg\Actions\ico_OFF_ca.paa'/>"
            };
            private _nCol = if (_rdy) then { "#F2ECE1" } else { "#9E9587" };
            _lines pushBack format ["%1 <t color='%2'>%3</t> <t size='0.72' color='#8D8477'>(%4)</t>", _ico, _nCol, name _x, _role];
        } forEach (_members select [0, 16]);

        _txt ctrlSetStructuredText parseText format [
            "<t size='0.82' font='PuristaSemiBold' color='#b69971'>GOTOWOŚĆ DRUŻYNY // %1 (%2/%3)</t><br/>" +
            "<t size='0.76'>%4</t><br/>" +
            "<t size='0.68' color='#8D8477'>[Shift + J] Ukryj / Pokaż okienko</t>",
            toUpper (groupId _grp),
            _rdyCnt,
            count _members,
            _lines joinString "<br/>"
        ];
        private _reqH = (ctrlTextHeight _txt) + (0.014 * safezoneH);
        _txt ctrlSetPosition [0.810 * safezoneW + safezoneX, 0.226 * safezoneH + safezoneY, 0.172 * safezoneW, _reqH];
        _txt ctrlCommit 0;
        _bg ctrlSetPosition [0.805 * safezoneW + safezoneX, 0.220 * safezoneH + safezoneY, 0.182 * safezoneW, _reqH + (0.012 * safezoneH)];
        _bg ctrlCommit 0;
    }, 0.8, []] call CBA_fnc_addPerFrameHandler;

    // Jesli init.sqf misji otworzyl juz Staging recznie, nie otwieramy go drugi raz
    sleep 0.25;
    if (!isNull (findDisplay 84100)) exitWith {};
    if !(missionNamespace getVariable ["HRU_staging_autoOpen", true]) exitWith {};

    // Jesli w misji aktywny jest tryb Manhunt i gracz jest po stronie Obroncow, nie otwieraj mu ekranu desantu atakujacych
    if ((missionNamespace getVariable ["HRU_Defender_Active", false]) && {(side group player) == (missionNamespace getVariable ["HRU_Defender_Side", independent])}) exitWith {};

    private _modules = missionNamespace getVariable ["HRU_Staging_Modules", []];
    private _myModule = objNull;
    {
        private _synced = synchronizedObjects _x;
        if ({group _x == group player} count _synced > 0) exitWith { _myModule = _x; };
    } forEach _modules;

    if (isNull _myModule) then {
        {
            private _syncedUnits = (synchronizedObjects _x) select {_x isKindOf "CAManBase"};
            if (count _syncedUnits == 0) exitWith { _myModule = _x; };
        } forEach _modules;
    };

    if (!isNull _myModule) exitWith {
        private _vehClass = _myModule getVariable ["VehicleClass", missionNamespace getVariable ["HRU_staging_defaultVehicle", ""]];
        private _deployMarker = _myModule getVariable ["DeployMarker", ""];
        private _moveInVeh = _myModule getVariable ["MoveInVehicle", false];
        missionNamespace setVariable ["HRU_Staging_ActiveWhitelist", _myModule getVariable ["ArsenalWhitelist", ""]];
        missionNamespace setVariable ["HRU_Staging_ActiveBlacklist", _myModule getVariable ["ArsenalBlacklist", ""]];

        // Wizualna konfiguracja Arsenalu z 3DEN: jesli do modulu zsynchronizowano skrzynke z ustawionym ACE Arsenal, uzyj jej bez wpisywania klas!
        private _arsenalSrc = objNull;
        {
            if (!isNull _x && {!isNil {_x getVariable "ace_arsenal_virtualItems"}}) exitWith { _arsenalSrc = _x; };
        } forEach (synchronizedObjects _myModule);
        missionNamespace setVariable ["HRU_Staging_ArsenalSourceBox", _arsenalSrc];
        private _syncedVehs = (_myModule getVariable ["HRU_SyncedVehicles", []]) select {!isNull _x && {alive _x}};
        if (count _syncedVehs == 0) then {
            _syncedVehs = ((synchronizedObjects _myModule) select {
                (_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}) && {!(_x isKindOf "CAManBase")}
            }) select [0, 3];
        };

        private _deployPos = if (_deployMarker != "" && {getMarkerColor _deployMarker != ""}) then {
            getMarkerPos _deployMarker
        } else {
            if (count _syncedVehs > 0) then {
                getPosATL (_syncedVehs select 0)
            } else {
                (group player) getVariable ["HRU_Staging_FallbackPos", getPosATL (leader group player)]
            }
        };
        private _deployDir = if (_deployMarker != "" && {getMarkerColor _deployMarker != ""}) then {
            markerDir _deployMarker
        } else {
            if (count _syncedVehs > 0) then {
                getDir (_syncedVehs select 0)
            } else {
                (group player) getVariable ["HRU_Staging_FallbackDir", getDir (leader group player)]
            }
        };

        [getPosATL _myModule, getDir _myModule, _vehClass, _deployPos, _deployDir, _moveInVeh, _syncedVehs] call HRU_staging_fnc_openStaging;
    };

    // Tryb automatyczny wg polozenia gracza na mapie (tylko gdy admin jawnie wlaczyl te opcje w CBA)
    if (missionNamespace getVariable ["HRU_staging_alwaysWithoutModule", false]) then {
        private _ldr = leader (group player);
        private _basePos = getPosATL _ldr;
        private _baseDir = getDir _ldr;
        private _defaultVeh = missionNamespace getVariable ["HRU_staging_defaultVehicle", ""];
        [_basePos, _baseDir, _defaultVeh, _basePos, _baseDir, false] call HRU_staging_fnc_openStaging;
    } else {
        // Brak modulu HRU_Module_Staging na misji -> zablokuj dostep do Stagingu/Arsenalu w trakcie misji
        player setVariable ["HRU_Staging_Deployed", true, true];
    };
};
