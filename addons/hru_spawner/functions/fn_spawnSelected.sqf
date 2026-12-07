/*
    HRU_spawner_fnc_spawnSelected
    Wysyla zadanie zespawnowania zaznaczonego pojazdu / drona do serwera.
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_SpawnerDisplay", displayNull];
if (isNull _disp) exitWith {};

private _listCtrl = _disp displayCtrl 84602;
private _sel = lbCurSel _listCtrl;
if (_sel < 0) exitWith {
    hint "Wybierz pojazd lub drona z listy po lewej stronie.";
};

private _cls = _listCtrl lbData _sel;
private _session = missionNamespace getVariable ["HRU_Spawner_ActiveSession", [player getPos [10, getDir player], getDir player, []]];
_session params ["_spawnPos", "_spawnDir"];

playSound "Click";
[_cls, _spawnPos, _spawnDir, player] remoteExecCall ["HRU_spawner_fnc_serverSpawnVehicle", 2];
closeDialog 0;
