/*
    HRU_spawner_fnc_moduleInitSpawner
    Inicjalizuje terminal Durabook na zsynchronizowanym obiekcie (lub stawia stolik z laptopem w miejscu modulu)
    oraz podpina interakcje ACE3 i scroll-menu.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!_activated || {isNull _logic}) exitWith {};

private _mkrName    = _logic getVariable ["SpawnMarker", ""];
private _whitelist  = _logic getVariable ["CustomWhitelist", ""];
private _accessMode = _logic getVariable ["AccessLevel", 0];
private _createProp = _logic getVariable ["CreateLaptopProp", true];

private _synced = synchronizedObjects _logic;
private _terminals = [];
private _padObj = objNull;

{
    if (_x isKindOf "Helipad_base_F") then {
        _padObj = _x;
    } else {
        if !(_x isKindOf "Logic") then {
            _terminals pushBack _x;
        };
    };
} forEach _synced;

// Jesli na serwerze nie zsynchronizowano zadnego obiektu terminala, postaw stol polowy i laptopa!
if (isServer && {count _terminals == 0} && {_createProp}) then {
    private _lPos = getPosATL _logic;
    private _lDir = getDir _logic;
    private _table = createVehicle ["Land_CampingTable_small_F", _lPos, [], 0, "CAN_COLLIDE"];
    _table setDir _lDir;
    _table setPosATL _lPos;
    _table allowDamage false;

    private _laptop = createVehicle ["Land_Laptop_unfolded_F", _lPos, [], 0, "CAN_COLLIDE"];
    _laptop attachTo [_table, [0, 0, 0.56]];
    _laptop setDir 180;
    _laptop allowDamage false;
    _logic setVariable ["HRU_Spawner_AutoProp", _laptop, true];
};

// Wyznaczenie docelowej pozycji i kierunku spawnowania pojazdow
private _spawnPos = if (_mkrName != "" && {getMarkerColor _mkrName != ""}) then {
    getMarkerPos _mkrName
} else {
    if (!isNull _padObj) then {
        getPosATL _padObj
    } else {
        _logic getPos [12, getDir _logic]
    }
};
private _spawnDir = if (_mkrName != "" && {getMarkerColor _mkrName != ""}) then {
    markerDir _mkrName
} else {
    if (!isNull _padObj) then { getDir _padObj } else { getDir _logic }
};

private _parsedWhitelist = (_whitelist splitString ",; ") apply { trim _x } select { _x != "" };

if (!hasInterface) exitWith {};

[_logic, _terminals, _spawnPos, _spawnDir, _parsedWhitelist, _accessMode] spawn {
    params ["_logic", "_terminals", "_spawnPos", "_spawnDir", "_parsedWhitelist", "_accessMode"];
    waitUntil { !isNull player && {CBA_missionTime > 0.5} };

    if (count _terminals == 0) then {
        private _autoProp = _logic getVariable ["HRU_Spawner_AutoProp", objNull];
        if (!isNull _autoProp) then { _terminals pushBack _autoProp; };
    };

    {
        private _term = _x;
        _term setVariable ["HRU_Spawner_Config", [_spawnPos, _spawnDir, _parsedWhitelist, _accessMode]];

        if (!isNil "ace_interact_menu_fnc_createAction") then {
            private _act = [
                "HRU_OpenDurabookSpawner",
                "Terminal Pojazdów i Dronów (DURABOOK)",
                "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\car_ca.paa",
                { [_target] call HRU_spawner_fnc_openSpawner; },
                { (_player distance _target) < 4.5 }
            ] call ace_interact_menu_fnc_createAction;
            [_term, 0, ["ACE_MainActions"], _act] call ace_interact_menu_fnc_addActionToObject;
        };

        _term addAction [
            "<t color='#b69971'>[HRU Logistyka] Otwórz Terminal Pojazdów (DURABOOK)</t>",
            { params ["_target"]; [_target] call HRU_spawner_fnc_openSpawner; },
            nil, 6, true, true, "", "(_this distance _target) < 4"
        ];
    } forEach _terminals;
};
