/*
    HRU_ctab_fnc_serverAdminCommand
    Wykonuje uprzywilejowane operacje serwerowe dla Admina (np. dynamiczne przydzielenie Zeusa Get ZEUS oraz ENDEX).
*/

if (!isServer) exitWith {};

params [
    ["_cmd", "", [""]],
    ["_adminUnit", objNull, [objNull]],
    ["_targetUnit", objNull, [objNull]]
];

switch (_cmd) do {
    case "GET_ZEUS": {
        if (isNull _adminUnit) exitWith {};

        private _existing = getAssignedCuratorLogic _adminUnit;
        if (isNull _existing) then {
            // Szukamy wolnego modulu kuratora lub tworzymy nowy na serwerze!
            {
                if (isNull (getAssignedCuratorUnit _x)) exitWith { _existing = _x; };
            } forEach allCurators;

            if (isNull _existing) then {
                private _logicGrp = createGroup [sideLogic, true];
                _existing = _logicGrp createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
                _existing setVariable ["Addons", 3, true];
                _existing setVariable ["BIS_fnc_initModules_disableAutoActivation", false, true];
            };

            unassignCurator _existing;
            _adminUnit assignCurator _existing;
        };

        // Udostepnij wszystkie istniejace obiekty na mapie w interfejsie Zeusa
        _existing addCuratorEditableObjects [(allMissionObjects "All"), true];

        ["[HRUSTAFF] Przydzielono pełne uprawnienia Zeusa (klawisz Y)."] remoteExecCall ["systemChat", _adminUnit];
    };

    case "ENDEX": {
        if (!isNil "HRU_stats_fnc_serverTriggerEndex") then {
            call HRU_stats_fnc_serverTriggerEndex;
        } else {
            ["[HRU DOWÓDZTWO] ENDEX — Operacja zakończona! Dziękujemy za udział."] remoteExecCall ["systemChat", 0];
        };
    };

    case "RUN_GC": {
        if (!isNil "HRU_qol_fnc_runGarbageCollector") then {
            [0, _adminUnit, 5] spawn HRU_qol_fnc_runGarbageCollector;
        };
    };
};
