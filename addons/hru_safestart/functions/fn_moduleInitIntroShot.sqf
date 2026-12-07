/*
    HRU_safestart_fnc_moduleInitIntroShot
    Rejestruje modul 3DEN: HRU: Intro — Ujecie Kamery / Animowana Mapa Taktyczna.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _synced = synchronizedObjects _logic;
private _tgtObj = objNull;
if (count _synced > 0) then { _tgtObj = _synced select 0; };

private _shot = createHashMapFromArray [
    ["order",    _logic getVariable ["ShotOrder", 1]],
    ["type",     _logic getVariable ["ShotType", "CAMERA_PAN"]],
    ["duration", (_logic getVariable ["DurationSec", 7]) max 2],
    ["height",   (_logic getVariable ["CameraHeight", 12]) max 2],
    ["title",    _logic getVariable ["TitleText", ""]],
    ["subtitle", _logic getVariable ["SubtitleText", ""]],
    ["vision",   _logic getVariable ["VisionMode", 0]],
    ["music",    _logic getVariable ["MusicTrack", ""]],
    ["trigger",  _logic getVariable ["AutoTrigger", "ON_SAFESTART_END"]],
    ["pos",      getPosATL _logic],
    ["dir",      getDir _logic],
    ["target",   _tgtObj]
];

private _shots = missionNamespace getVariable ["HRU_Intro_Shots", []];
_shots pushBack _shot;
missionNamespace setVariable ["HRU_Intro_Shots", _shots, true];
