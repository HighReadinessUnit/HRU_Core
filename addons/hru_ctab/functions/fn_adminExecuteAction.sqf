/*
    HRU_ctab_fnc_adminExecuteAction
    Wywoluje akcje administracyjna z ekranu Admin w tablecie HRUTAB.
*/

disableSerialization;
params [["_cmd", "", [""]]];

if !(call HRU_ctab_fnc_isAdminUser) exitWith {
    hint "Brak uprawnień Administratora.";
};

playSound "Click";

private _disp = uiNamespace getVariable ["HRU_TabletDisplay", displayNull];
private _selectedTarget = player;
if (!isNull _disp && {!isNull (_disp displayCtrl 84750)}) then {
    private _cmb = _disp displayCtrl 84750;
    private _sel = lbCurSel _cmb;
    if (_sel >= 0) then {
        private _obj = objectFromNetId (_cmb lbData _sel);
        if (!isNull _obj) then { _selectedTarget = _obj; };
    };
};

switch (_cmd) do {
    case "TOGGLE_SAFESTART": {
        private _cur = missionNamespace getVariable ["HRU_SafeStart_Active", false];
        [!_cur, 0, _cur] remoteExecCall ["HRU_safestart_fnc_serverSetSafeStart", 2];
        if (_cur) then {
            closeDialog 0;
        } else {
            [] spawn {
                uiSleep 0.15;
                if (!isNull (uiNamespace getVariable ["HRU_TabletDisplay", displayNull])) then {
                    ["ADMIN"] call HRU_ctab_fnc_switchTabPage;
                };
            };
        };
    };

    case "PLAY_INTRO_ALL": {
        closeDialog 0;
        if (!isNil "HRU_safestart_fnc_playIntroSequence") then {
            [] remoteExec ["HRU_safestart_fnc_playIntroSequence", 0];
            systemChat "[HRUSTAFF] Uruchomiono sekwencję Intro synchronicznie dla wszystkich graczy.";
        };
    };

    case "VIEW_STATS": {
        closeDialog 0;
        missionNamespace setVariable ["HRU_Stats_AdminLiveMode", true];
        [] spawn {
            uiSleep 0.05;
            createDialog "HRU_EndexDialog";
        };
    };

    case "ENDEX": {
        closeDialog 0;
        ["ENDEX", player, objNull] remoteExecCall ["HRU_ctab_fnc_serverAdminCommand", 2];
    };

    case "GET_ZEUS": {
        closeDialog 0;
        ["GET_ZEUS", player, objNull] remoteExecCall ["HRU_ctab_fnc_serverAdminCommand", 2];
    };

    case "OPEN_ARSENAL": {
        closeDialog 0;
        if (!isNil "ace_arsenal_fnc_openBox") then {
            [player, player, true] call ace_arsenal_fnc_openBox;
        } else {
            ["Open", true] spawn BIS_fnc_arsenal;
        };
    };

    case "RUN_GC": {
        closeDialog 0;
        ["RUN_GC", player, objNull] remoteExecCall ["HRU_ctab_fnc_serverAdminCommand", 2];
    };

    case "GIVE_BASICS": {
        ["HRU_ctab_remoteGiveBasics", [_selectedTarget]] call CBA_fnc_globalEvent;
        systemChat format ["[Admin] Wydano radio i zatyczki graczowi: %1", name _selectedTarget];
    };

    case "FULL_HEAL": {
        ["HRU_ctab_fullHealUnit", [_selectedTarget]] call CBA_fnc_globalEvent;
        systemChat format ["[Admin] Uleczono w pełni (ACE3/KAT): %1", name _selectedTarget];
    };

    case "TP_TO_SL": {
        private _ldr = leader (group _selectedTarget);
        if (_ldr == _selectedTarget) exitWith { hint "Wybrany gracz sam jest dowódcą swojej grupy."; };
        private _dest = _ldr getPos [2.5, (getDir _ldr) + 180];
        [_selectedTarget, [_dest select 0, _dest select 1, 0]] remoteExecCall ["setPosATL", _selectedTarget];
        systemChat format ["[Admin] Przeniesiono %1 do dowódcy (%2).", name _selectedTarget, name _ldr];
    };

    case "TP_ME_TO_PLR": {
        if (_selectedTarget == player) exitWith {};
        closeDialog 0;
        private _dest = _selectedTarget getPos [2.5, (getDir _selectedTarget) + 180];
        player setPosATL [_dest select 0, _dest select 1, 0];
    };
};
