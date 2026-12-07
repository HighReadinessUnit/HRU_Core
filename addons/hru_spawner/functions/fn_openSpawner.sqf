/*
    HRU_spawner_fnc_openSpawner
    Weryfikuje uprawnienia gracza i otwiera okno terminala DURABOOK (IDD 84600).
*/

params [["_terminalObj", objNull, [objNull]]];

private _cfg = if (!isNull _terminalObj) then {
    _terminalObj getVariable ["HRU_Spawner_Config", [player getPos [10, getDir player], getDir player, [], 0]]
} else {
    [player getPos [10, getDir player], getDir player, [], 0]
};

_cfg params ["_spawnPos", "_spawnDir", "_whitelist", "_accessMode"];

private _isAdmin = isServer || {serverCommandAvailable "#kick"} || {!isNull (getAssignedCuratorLogic player)};
private _isLeaderOrSpec = (leader (group player) == player) ||
    {(player getVariable ["ace_isEngineer", 0]) > 0} ||
    {((toLower (typeOf player)) find "pilot") != -1} ||
    {((toLower (typeOf player)) find "crew") != -1};

if (_accessMode == 2 && {!_isAdmin}) exitWith {
    hint "Dostęp zablokowany: Ten terminal pojazdów jest zastrzeżony wyłącznie dla Administratora / Zeusa.";
};
if (_accessMode == 1 && {!_isLeaderOrSpec} && {!_isAdmin}) exitWith {
    hint "Dostęp zablokowany: Pojazdy mogą pobierać wyłącznie Dowódcy Sekcji, Piloci oraz Inżynierowie.";
};

missionNamespace setVariable ["HRU_Spawner_ActiveSession", [_spawnPos, _spawnDir, _whitelist]];
createDialog "HRU_SpawnerDialog";
