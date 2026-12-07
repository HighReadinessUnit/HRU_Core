/*
    HRU_safestart_fnc_moduleInit
    Inicjalizacja modulu 3DEN: HRU: SafeStart i Ready Check (wraz ze strefa ZoneRadius i blokada botow AI).
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _mins     = (_logic getVariable ["DurationMinutes", 0]) max 0;
private _zoneRad  = (_logic getVariable ["ZoneRadius", 0]) max 0;
private _freezeAI = _logic getVariable ["FreezeAI", true];
private _intro    = _logic getVariable ["PlayIntro", true];

missionNamespace setVariable ["HRU_SafeStart_ModuleConfigured", true, true];
missionNamespace setVariable ["HRU_SafeStart_ModuleIntro", _intro, true];
missionNamespace setVariable ["HRU_SafeStart_ZoneCenter", getPosATL _logic, true];
missionNamespace setVariable ["HRU_SafeStart_ZoneRadius", _zoneRad, true];
missionNamespace setVariable ["HRU_SafeStart_FreezeAI", _freezeAI, true];

[true, _mins * 60] call HRU_safestart_fnc_serverSetSafeStart;
