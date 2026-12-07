/*
    HRU_intel_fnc_moduleInitIntel
    Obsluga modulu 3DEN: HRU: Wpis Objectives / Intel.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _title = _logic getVariable ["IntelTitle", "Cel operacyjny"];
private _body  = _logic getVariable ["IntelBody", ""];
private _img   = _logic getVariable ["ImagePath", ""];
private _mkr   = _logic getVariable ["CreateMarker", true];

// Jesli modul aktywowal sie na samym starcie misji (CBA_missionTime < 3), nie wyswietlaj glosnego alertu
private _isInitial = (CBA_missionTime < 3);

[_title, _body, getPosATL _logic, _mkr, sideUnknown, _isInitial, _img] call HRU_intel_fnc_addIntelEntry;
