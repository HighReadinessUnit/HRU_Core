/*
    HRU_spawner_fnc_filterVehicles
    Wyszukiwarka na zywo w terminalu garazowym HRU:
    - Gdy pole wyszukiwania jest puste -> wyswietla pojazdy z wybranej kategorii.
    - Gdy uzytkownik wpisze fraze (np. "M1151", "Blackhawk", "Mavic", "Hunter") -> przeszukuje
      zarowno nazwy wyswietlane jak i nazwy klas we wszystkich kategoriach (lub w bialej liscie misji)!
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_SpawnerDisplay", displayNull];
if (isNull _disp) exitWith {};

private _cmbCtrl  = _disp displayCtrl 84601;
private _listCtrl = _disp displayCtrl 84602;
private _srchCtrl = _disp displayCtrl 84609;

private _selIdx = lbCurSel _cmbCtrl;
if (_selIdx < 0) exitWith {};

private _catKey = _cmbCtrl lbData _selIdx;
private _query  = toLower (trim (ctrlText _srchCtrl));

lbClear _listCtrl;

private _pool = [];
if (_catKey == "WHITELIST") then {
    private _session = missionNamespace getVariable ["HRU_Spawner_ActiveSession", [[0,0,0], 0, []]];
    _pool = _session param [2, []];
} else {
    private _catMap = uiNamespace getVariable ["HRU_Spawner_CachedCatalog", createHashMap];
    if (_query != "") then {
        // Jesli wpisano tekst w wyszukiwarke -> przeszukuj caly katalog wszystkich kategorii!
        {
            _pool append _y;
        } forEach _catMap;
    } else {
        _pool = _catMap getOrDefault [_catKey, []];
    };
};

{
    private _cfg = configFile >> "CfgVehicles" >> _x;
    if (isClass _cfg) then {
        private _name = getText (_cfg >> "displayName");
        private _match = (_query == "") || {((toLower _name) find _query) != -1} || {((toLower _x) find _query) != -1};
        if (_match) then {
            private _icon = getText (_cfg >> "icon");
            private _pic  = getText (_cfg >> "picture");
            private _useIcon = if (_pic != "" && {_pic != "pictureThing"}) then { _pic } else { _icon };

            private _row = _listCtrl lbAdd _name;
            _listCtrl lbSetData [_row, _x];
            if (_useIcon != "") then {
                _listCtrl lbSetPicture [_row, _useIcon];
            };
        };
    };
} forEach _pool;

if ((lbSize _listCtrl) > 0) then {
    _listCtrl lbSetCurSel 0;
};
