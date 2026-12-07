/*
    HRU_qol_fnc_serverSavePlayerState
    Zapisuje migawke wyposazenia i pozycji gracza w pamieci serwera na wypadek crasha gry.
*/

if (!isServer) exitWith {};

params [
    ["_uid", "", [""]],
    ["_posATL", [0,0,0], [[]]],
    ["_dir", 0, [0]],
    ["_loadout", [], [[]]],
    ["_roleId", "", [""]],
    ["_roleName", "", [""]]
];

if (_uid == "") exitWith {};

private _snaps = missionNamespace getVariable ["HRU_QOL_SavedSnapshots", createHashMap];
_snaps set [_uid, [_posATL, _dir, _loadout, _roleId, _roleName, CBA_missionTime]];
missionNamespace setVariable ["HRU_QOL_SavedSnapshots", _snaps];
