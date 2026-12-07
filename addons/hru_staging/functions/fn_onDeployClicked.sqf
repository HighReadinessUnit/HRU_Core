/*
    HRU_staging_fnc_onDeployClicked
    Pozwala kazdemu graczowi indywidualnie wyjsc z ekranu Stagingu i swobodnie poruszac sie w bazie
    (bez koniecznosci czekania az reszta druzyny wybierze sprzet!).
*/

private _grp = group player;
private _deployData = missionNamespace getVariable ["HRU_Staging_DeployData", ["", getPosATL player, getDir player, false, []]];
_deployData params ["_vehClass", "_deployPos", "_deployDir", "_moveInVeh", ["_syncedVehList", []]];

playSound "Click";
player setVariable ["HRU_Staging_Deployed", true, true];
missionNamespace setVariable ["HRU_Staging_ReopeningArsenal", false];

if (!isNull (findDisplay 84100)) then {
    closeDialog 0;
};
call HRU_staging_fnc_cleanupScene;

[_grp, _vehClass, _deployPos, _deployDir, _moveInVeh, player, _syncedVehList] remoteExecCall ["HRU_staging_fnc_serverDeploySquad", 2];
["HRU_staging_unitUpdated", [player]] call CBA_fnc_globalEvent;
