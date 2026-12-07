/*
    HRU_intel_fnc_moduleInitScreen
    Inicjalizuje modul 3DEN: HRU: Ekran Taktyczny / Podglad Drona LIVE.
    Wykrywa zsynchronizowane ekrany (laptopy, monitory, billboardy) oraz opcjonalnego drona UAV / cel kamery.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!_activated || {isNull _logic} || {!hasInterface}) exitWith {};

[_logic] spawn {
    params ["_mod"];
    waitUntil { !isNull player && {!isNil "CBA_missionTime"} && {CBA_missionTime > 0.5} };
    if (call HRU_main_fnc_isMenuScene) exitWith {};
    [_mod] call HRU_intel_fnc_initScreenClient;
};
