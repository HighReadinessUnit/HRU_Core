/*
    HRU_intel_fnc_addIntelEntry
    Dodaje na serwerze nowy wpis do panelu Objectives / Intel (oraz opcjonalny marker taktyczny)
    i rozglasza go do klientow.

    Wywolanie (np. z wyzwalacza, skryptu misji lub modulu Zeusa):
    ["Sklad amunicji", "Wykryto patrole wokol magazynu.", getMarkerPos "cel_1", true, west, false] remoteExecCall ["HRU_intel_fnc_addIntelEntry", 2];
*/

if (!isServer) exitWith {
    _this remoteExecCall ["HRU_intel_fnc_addIntelEntry", 2];
};

params [
    ["_title", "Nowy cel", [""]],
    ["_body", "", [""]],
    ["_pos", [], [[]]],
    ["_createMarker", true, [true]],
    ["_sideFilter", sideUnknown, [west]],
    ["_silent", false, [false]],
    ["_imagePath", "", [""]]
];

private _entries = missionNamespace getVariable ["HRU_Intel_Entries", []];
private _newId = (count _entries) + 1;
private _grid = if (count _pos >= 2) then { mapGridPosition _pos } else { "------" };
private _dayTimeStr = [daytime, "HH:MM"] call BIS_fnc_timeToString;

private _mkrName = "";
if (_createMarker && {count _pos >= 2}) then {
    _mkrName = format ["HRU_Intel_Mkr_%1_%2", _newId, round random 9999];
    createMarker [_mkrName, _pos];
    _mkrName setMarkerType "mil_objective";
    _mkrName setMarkerColor "ColorBLUFOR";
    _mkrName setMarkerText format ["%1. %2", _newId, toUpper _title];
};

private _entry = createHashMap;
_entry set ["id", _newId];
_entry set ["title", _title];
_entry set ["body", _body];
_entry set ["pos", _pos];
_entry set ["grid", _grid];
_entry set ["timeStr", _dayTimeStr];
_entry set ["marker", _mkrName];
_entry set ["side", _sideFilter];
_entry set ["image", _imagePath];

_entries pushBack _entry;
missionNamespace setVariable ["HRU_Intel_Entries", _entries, true];

["HRU_intel_entryAdded", [_entry, _silent]] call CBA_fnc_globalEvent;
