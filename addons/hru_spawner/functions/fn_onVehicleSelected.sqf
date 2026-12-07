/*
    HRU_spawner_fnc_onVehicleSelected
    Aktualizuje prawa kolumne podgladu (sylwetka, pomaranczowy tytul, parametry miejsc oraz zdjecie editorPreview).
*/

disableSerialization;
params ["_listCtrl", "_selIndex"];

private _disp = uiNamespace getVariable ["HRU_SpawnerDisplay", displayNull];
if (isNull _disp || {_selIndex < 0}) exitWith {};

private _cls = _listCtrl lbData _selIndex;
if (_cls == "") exitWith {};

private _cfg = configFile >> "CfgVehicles" >> _cls;
private _name = getText (_cfg >> "displayName");
private _pic  = getText (_cfg >> "picture");
private _edPrev = getText (_cfg >> "editorPreview");
private _totalSeats = [_cls, true] call BIS_fnc_crewCount;
private _cargoSeats = [_cls, false] call BIS_fnc_crewCount;
private _maxSpd = getNumber (_cfg >> "maxSpeed");
private _isUav  = (getNumber (_cfg >> "isUav")) == 1;

(_disp displayCtrl 84603) ctrlSetText _pic;
(_disp displayCtrl 84605) ctrlSetText (if (_edPrev != "") then { _edPrev } else { _pic });

(_disp displayCtrl 84604) ctrlSetStructuredText parseText format [
    "<t size='0.92' font='PuristaSemiBold' color='#EB8442'>%1</t><br/>" +
    "<t size='0.72' color='#B0BEC5'>%2  |  Vmax: %3 km/h</t>",
    _name,
    if (_isUav) then { "Bezzałogowiec UAV (Auto-AI)" } else { format ["Miejsca: %1 (Załoga: %2)", _totalSeats, _cargoSeats] },
    _maxSpd
];
