/*
    HRU_ctab_fnc_serverLogiAction
    Serwerowy menedzer zlecen logistycznych HRULOG (lista przedmiotow z ilosciami, checklista, wlasne ETA, pozycja do znacznika, spawn skrzynki, statystyki).
*/

if (!isServer) exitWith {
    _this remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];
};

params [
    ["_action", "", [""]],
    ["_requester", objNull, [objNull]],
    ["_payload", []]
];

private _reqs = missionNamespace getVariable ["HRU_Logi_Requests", []];

switch (_action) do {
    case "CREATE": {
        _payload params [
            ["_squad", "Alpha 1-1"],
            ["_grid", "000000"],
            ["_reqType", "Skrzynka Zaopatrzeniowa"],
            ["_itemsText", ""],
            ["_priority", "Priorytet: Rutynowy"],
            ["_note", ""],
            ["_pos2d", [0, 0]]
        ];
        private _nextId = (missionNamespace getVariable ["HRU_Logi_NextId", 1]);
        missionNamespace setVariable ["HRU_Logi_NextId", _nextId + 1];

        private _entry = createHashMapFromArray [
            ["id", _nextId],
            ["requester", if (!isNull _requester) then { name _requester } else { "Dowodca" }],
            ["squad", _squad],
            ["grid", _grid],
            ["pos", _pos2d],
            ["reqType", _reqType],
            ["itemsText", _itemsText],
            ["priority", _priority],
            ["note", _note],
            ["status", "OCZEKUJE"],
            ["etaMin", 0],
            ["assignedTo", ""],
            ["chkPacked", false],
            ["chkEnroute", false],
            ["chkDelivered", false],
            ["createdSec", round CBA_missionTime],
            ["completedSec", -1],
            ["timeStr", [daytime, "HH:MM"] call BIS_fnc_timeToString]
        ];

        _reqs pushBack _entry;
        missionNamespace setVariable ["HRU_Logi_Requests", _reqs, true];
        ["HRU_logi_updated", [format ["[HRULOG #%1] Nowe zlecenie od %2 (%3) — %4 | Grid %5", _nextId, _squad, _priority, _reqType, _grid]]] call CBA_fnc_globalEvent;
    };

    case "SET_ETA": {
        _payload params [["_reqId", -1], ["_etaMin", 10]];
        private _logiName = if (!isNull _requester) then { name _requester } else { "Logistyka" };
        {
            if ((_x getOrDefault ["id", -1]) == _reqId) exitWith {
                _x set ["status", "W DRODZE"];
                _x set ["etaMin", _etaMin];
                _x set ["assignedTo", _logiName];
                _x set ["chkEnroute", true];
                missionNamespace setVariable ["HRU_Logi_Requests", _reqs, true];
                ["HRU_logi_updated", [format ["[HRULOG #%1] %2 przyjął zlecenie dla %3 — ETA: %4 min.", _reqId, _logiName, _x getOrDefault ["squad", "?"], _etaMin]]] call CBA_fnc_globalEvent;
            };
        } forEach _reqs;
    };

    case "COMPLETE": {
        _payload params [["_reqId", -1]];
        private _logiName = if (!isNull _requester) then { name _requester } else { "Logistyka" };
        {
            if ((_x getOrDefault ["id", -1]) == _reqId) exitWith {
                _x set ["status", "ZREALIZOWANE"];
                _x set ["chkPacked", true];
                _x set ["chkEnroute", true];
                _x set ["chkDelivered", true];
                _x set ["completedSec", round CBA_missionTime];
                if ((_x getOrDefault ["assignedTo", ""]) == "") then { _x set ["assignedTo", _logiName]; };
                missionNamespace setVariable ["HRU_Logi_Requests", _reqs, true];
                ["HRU_logi_updated", [format ["[HRULOG #%1] Zlecenie dla %2 oznaczone jako ZREALIZOWANE.", _reqId, _x getOrDefault ["squad", "?"]]]] call CBA_fnc_globalEvent;
            };
        } forEach _reqs;
    };

    case "SPAWN_CRATE": {
        _payload params [["_reqId", -1], ["_itemsText", ""]];
        if (isNull _requester) exitWith {};

        private _spawnPos = _requester getPos [3.2, getDir _requester];
        private _crate = createVehicle ["B_supplyCrate_F", [_spawnPos select 0, _spawnPos select 1, 0], [], 0, "NONE"];
        _crate setDir (getDir _requester);
        clearWeaponCargoGlobal _crate;
        clearMagazineCargoGlobal _crate;
        clearItemCargoGlobal _crate;
        clearBackpackCargoGlobal _crate;

        private _low = toLower _itemsText;
        private _addedAny = false;

        if ((_low find "magazyn") >= 0 || {(_low find "piechot") >= 0} || {(_low find "rkm") >= 0}) then {
            _crate addMagazineCargoGlobal ["30Rnd_65x39_caseless_black_mag", 30];
            _crate addMagazineCargoGlobal ["100Rnd_65x39_caseless_black_mag", 10];
            _addedAny = true;
        };
        if ((_low find "granat") >= 0 || {(_low find "dym") >= 0} || {(_low find "flar") >= 0}) then {
            _crate addMagazineCargoGlobal ["HandGrenade", 12];
            _crate addMagazineCargoGlobal ["SmokeShell", 16];
            _crate addMagazineCargoGlobal ["SmokeShellGreen", 8];
            _crate addMagazineCargoGlobal ["1Rnd_HE_Grenade_shell", 16];
            _addedAny = true;
        };
        if ((_low find "rakiet") >= 0 || {(_low find "at") >= 0}) then {
            _crate addWeaponCargoGlobal ["launch_NLAW_F", 2];
            _crate addMagazineCargoGlobal ["DemoCharge_Remote_Mag", 4];
            _addedAny = true;
        };
        if ((_low find "med") >= 0 || {(_low find "banda") >= 0}) then {
            if (isClass (configFile >> "CfgWeapons" >> "ACE_fieldDressing")) then {
                _crate addItemCargoGlobal ["ACE_fieldDressing", 40];
                _crate addItemCargoGlobal ["ACE_elasticBandage", 30];
                _crate addItemCargoGlobal ["ACE_tourniquet", 16];
                _crate addItemCargoGlobal ["ACE_morphine", 12];
                _crate addItemCargoGlobal ["ACE_epinephrine", 12];
                _crate addItemCargoGlobal ["ACE_salineIV_500", 12];
                _crate addItemCargoGlobal ["ACE_bloodIV_500", 6];
            } else {
                _crate addItemCargoGlobal ["FirstAidKit", 20];
                _crate addItemCargoGlobal ["Medikit", 2];
            };
            _addedAny = true;
        };
        if ((_low find "napraw") >= 0 || {(_low find "paliw") >= 0} || {(_low find "pojazd") >= 0}) then {
            _crate addItemCargoGlobal ["Toolkit", 3];
            _addedAny = true;
        };
        if (!_addedAny) then {
            _crate addMagazineCargoGlobal ["30Rnd_65x39_caseless_black_mag", 20];
            _crate addMagazineCargoGlobal ["SmokeShell", 10];
            _crate addItemCargoGlobal ["Toolkit", 1];
        };

        {
            if ((_x getOrDefault ["id", -1]) == _reqId) exitWith {
                _x set ["chkPacked", true];
                missionNamespace setVariable ["HRU_Logi_Requests", _reqs, true];
            };
        } forEach _reqs;

        ["HRU_logi_updated", [format ["[HRULOG #%1] Przygotowano skrzynkę zaopatrzeniową przed logistykiem %2.", _reqId, name _requester]]] call CBA_fnc_globalEvent;
    };
};
