/*
    HRU_qol_fnc_moduleInitGC
    Ustawia niestandardowy interwal i bezpieczny promien dla serwerowego Garbage Collectora z poziomu 3DEN.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

missionNamespace setVariable ["HRU_GC_CustomInterval", (_logic getVariable ["IntervalSec", 180]) max 30];
missionNamespace setVariable ["HRU_GC_CustomRadius", (_logic getVariable ["SafeRadius", 300]) max 50];
missionNamespace setVariable ["HRU_qol_enableGC", true, true];
