/*
    HRU_intel_fnc_moduleZeusIntel
    Obsluga modulu Zeusa (Curator): otwiera okno wprowadzania nowego wpisu Intel / Dispatch w miejscu postawienia modulu.
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!_activated || {isNull _logic}) exitWith {};

if (local _logic && {hasInterface}) then {
    missionNamespace setVariable ["HRU_Intel_ZeusTargetPos", getPosATL _logic];
    createDialog "HRU_ZeusIntelDialog";
    private _disp = findDisplay 84250;
    if (!isNull _disp) then {
        private _cmb = _disp displayCtrl 84253;
        _cmb lbAdd "Marker na mapie: TAK + Powiadomienie dla wszystkich";
        _cmb lbAdd "Marker na mapie: NIE (tylko wpis tekstowy + Grid)";
        _cmb lbSetCurSel 0;
    };
};

if (isServer) then {
    deleteVehicle _logic;
};
