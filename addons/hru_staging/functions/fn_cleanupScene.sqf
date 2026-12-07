/*
    HRU_staging_fnc_cleanupScene
    Usuwa wszystkie lokalne obiekty sceny podgladu 3D (1-3 pojazdy, atrapy zolnierzy, flagi, tlo MoH, swiatla, filtr PP, kamere)
    i przywraca widocznosc ukrytych obiektow.
*/

private _cam = missionNamespace getVariable ["HRU_Staging_Cam", objNull];
if (!isNull _cam) then {
    _cam cameraEffect ["TERMINATE", "BACK"];
    camDestroy _cam;
};
missionNamespace setVariable ["HRU_Staging_Cam", objNull];

private _pp = missionNamespace getVariable ["HRU_Staging_PpEffect", -1];
if (_pp isEqualType 0 && {_pp >= 0}) then {
    _pp ppEffectEnable false;
    ppEffectDestroy _pp;
};
missionNamespace setVariable ["HRU_Staging_PpEffect", -1];

{
    if (!isNull _x) then { deleteVehicle _x; };
} forEach (missionNamespace getVariable ["HRU_Staging_PreviewVehs", []]);
missionNamespace setVariable ["HRU_Staging_PreviewVehs", []];

{
    _x params ["_realUnit", "_dummy"];
    if (!isNull _dummy) then { deleteVehicle _dummy; };
} forEach (missionNamespace getVariable ["HRU_Staging_SlotEntries", []]);
missionNamespace setVariable ["HRU_Staging_SlotEntries", []];

{
    if (!isNull _x) then { deleteVehicle _x; };
} forEach (missionNamespace getVariable ["HRU_Staging_FlagObjs", []]);
missionNamespace setVariable ["HRU_Staging_FlagObjs", []];

{
    if (!isNull _x) then { deleteVehicle _x; };
} forEach (missionNamespace getVariable ["HRU_Staging_Lights", []]);
missionNamespace setVariable ["HRU_Staging_Lights", []];

{
    if (!isNull _x) then { _x hideObject false; };
} forEach (missionNamespace getVariable ["HRU_Staging_HiddenUnits", []]);
missionNamespace setVariable ["HRU_Staging_HiddenUnits", []];
