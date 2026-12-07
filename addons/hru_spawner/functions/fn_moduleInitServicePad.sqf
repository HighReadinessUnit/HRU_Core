/*
    HRU_spawner_fnc_moduleInitServicePad
    Rejestruje strefe serwisowa w bazie/FOB i dodaje kierowcom/pilotom akcje pelnej obslugi technicznej pojazdu.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!_activated || {isNull _logic}) exitWith {};

private _rad = (_logic getVariable ["ServiceRadius", 18]) max 5;
private _pads = missionNamespace getVariable ["HRU_ServicePads", []];
_pads pushBack [getPosATL _logic, _rad];
missionNamespace setVariable ["HRU_ServicePads", _pads];

if (!hasInterface) exitWith {};
if (missionNamespace getVariable ["HRU_ServiceActionRegistered", false]) exitWith {};
missionNamespace setVariable ["HRU_ServiceActionRegistered", true];

private _condNearPad = {
    private _veh = vehicle _player;
    if (_veh == _player || {driver _veh != _player} || {abs (speed _veh) > 3}) exitWith { false };
    private _pads = missionNamespace getVariable ["HRU_ServicePads", []];
    ({ (_veh distance2D (_x select 0)) <= (_x select 1) } count _pads) > 0
};

if (!isNil "ace_interact_menu_fnc_createAction") then {
    private _srvAct = [
        "HRU_ServicePadAction",
        "Punkt Serwisowy: Napraw, Zatankuj i Przezbrój",
        "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\repair_ca.paa",
        { [vehicle _player] spawn HRU_spawner_fnc_serviceVehicle; },
        _condNearPad
    ] call ace_interact_menu_fnc_createAction;

    ["AllVehicles", 1, ["ACE_SelfActions"], _srvAct, true] call ace_interact_menu_fnc_addActionToClass;
};
