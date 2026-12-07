/*
    HRU_safestart_fnc_moduleInitFrontline
    Rejestruje modul 3DEN: HRU: Intro — Linia Frontu (FLOT), stala (MoveDistance = 0) lub animowana (> 0).
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _pos   = getPosATL _logic;
private _dir   = getDir _logic;
private _width = (_logic getVariable ["FrontWidth", 700]) max 60;
private _dist  = (_logic getVariable ["MoveDistance", 0]) max 0;

private _flot = createHashMapFromArray [
    ["label",    _logic getVariable ["FrontLabel", "LINIA FRONTU (FLOT)"]],
    ["pos",      [_pos select 0, _pos select 1]],
    ["dir",      _dir],
    ["width",    _width],
    ["moveDist", _dist],
    ["delay",    (_logic getVariable ["DelaySec", 0.5]) max 0],
    ["duration", (_logic getVariable ["MoveDuration", 5]) max 1]
];

private _flots = missionNamespace getVariable ["HRU_Intro_Frontlines", []];
_flots pushBack _flot;
missionNamespace setVariable ["HRU_Intro_Frontlines", _flots, true];
