/*
    HRU_qol_fnc_serverRequestRecovery
    Sprawdza, czy dla wracajacego gracza (SteamID64) istnieje zapisany stan operacyjny i odsyla go do klienta.
*/

if (!isServer) exitWith {};

params [
    ["_unit", objNull, [objNull]],
    ["_uid", "", [""]]
];

if (isNull _unit || {_uid == ""}) exitWith {};

private _snaps = missionNamespace getVariable ["HRU_QOL_SavedSnapshots", createHashMap];
if !(_uid in _snaps) exitWith {};

private _snap = _snaps get _uid;
["HRU_qol_applyRecovery", [_unit, _snap]] remoteExecCall ["CBA_fnc_localEvent", _unit];
