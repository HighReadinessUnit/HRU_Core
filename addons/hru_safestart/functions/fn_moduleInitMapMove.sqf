/*
    HRU_safestart_fnc_moduleInitMapMove
    Rejestruje modul 3DEN: HRU: Intro — Ruch Znacznika na Mapie Taktycznej (z symbolami NATO APP-6).
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _startPos = getPosATL _logic;
private _dir      = getDir _logic;
private _dist     = (_logic getVariable ["MoveDistance", 350]) max 0;
private _endPos   = _startPos getPos [_dist, _dir];

private _move = createHashMapFromArray [
    ["text",     _logic getVariable ["MarkerText", "VIPER 1-1"]],
    ["icon",     _logic getVariable ["MarkerIcon", "b_inf"]],
    ["tacSym",   _logic getVariable ["TacticalSymbol", "AXIS_ATTACK"]],
    ["color",    _logic getVariable ["MarkerColor", "ColorWEST"]],
    ["startPos", [_startPos select 0, _startPos select 1]],
    ["endPos",   [_endPos select 0, _endPos select 1]],
    ["dir",      _dir],
    ["delay",    (_logic getVariable ["DelaySec", 0.5]) max 0],
    ["duration", (_logic getVariable ["MoveDuration", 5]) max 1],
    ["trail",    _logic getVariable ["DrawArrowTrail", true]]
];

private _moves = missionNamespace getVariable ["HRU_Intro_MapMoves", []];
_moves pushBack _move;
missionNamespace setVariable ["HRU_Intro_MapMoves", _moves, true];
