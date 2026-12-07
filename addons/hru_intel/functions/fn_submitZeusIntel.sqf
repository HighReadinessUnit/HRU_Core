/*
    HRU_intel_fnc_submitZeusIntel
    Zatwierdzenie okna Zeusa i rozgloszenie nowego celu Intel + komunikatu Dispatch journal.
*/

disableSerialization;
private _disp = findDisplay 84250;
if (isNull _disp) exitWith {};

private _title = ctrlText (_disp displayCtrl 84251);
private _body  = ctrlText (_disp displayCtrl 84252);
private _mode  = lbCurSel (_disp displayCtrl 84253);
private _pos   = missionNamespace getVariable ["HRU_Intel_ZeusTargetPos", getPosATL player];

closeDialog 0;

if (_title isEqualTo "") exitWith {};

private _createMkr = (_mode == 0);
[_title, _body, _pos, _createMkr, sideUnknown, false] remoteExecCall ["HRU_intel_fnc_addIntelEntry", 2];
