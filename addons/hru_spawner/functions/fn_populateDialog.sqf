/*
    HRU_spawner_fnc_populateDialog
    Skanuje (z buforowaniem w uiNamespace) dostepne pojazdy i drony z gry oraz modow (RHS, USAF, Hatchet, Vanilla)
    lub uzywa dedykowanej bialej listy misji i wypelnia liste kategorii w laptopie Durabook.
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_SpawnerDisplay", displayNull];
if (isNull _disp) exitWith {};

private _session = missionNamespace getVariable ["HRU_Spawner_ActiveSession", [[0,0,0], 0, []]];
private _whitelist = _session param [2, []];
private _cmb = _disp displayCtrl 84601;
lbClear _cmb;

if (count _whitelist > 0) exitWith {
    private _idx = _cmb lbAdd "Przydział Operacyjny (Biała Lista Misji)";
    _cmb lbSetData [_idx, "WHITELIST"];
    _cmb lbSetCurSel 0;
};

// Buforowanie katalogu wszystkich pojazdow w uiNamespace (jednorazowo na sesje gry!)
if (isNil {uiNamespace getVariable "HRU_Spawner_CachedCatalog"}) then {
    private _cars  = [];
    private _armor = [];
    private _helis = [];
    private _uavs  = [];
    private _boats = [];

    private _mySideNum = [east, west, independent, civilian] find (side group player);
    if (_mySideNum < 0) then { _mySideNum = 1; };

    private _allVehCfg = "getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgVehicles");
    {
        private _cls = configName _x;
        private _side = getNumber (_x >> "side");
        // Pokaz pojazdy BLUFOR (1) i Independent (2) — lub zgodne ze strona gracza — zeby obslugiwac RHSUSAF/USAF/Vanilla
        if (_side in [1, 2, _mySideNum]) then {
            private _isUav = (getNumber (_x >> "isUav")) == 1;
            if (_isUav && {_cls isKindOf "AllVehicles"} && {!(_cls isKindOf "Man")}) then {
                _uavs pushBack _cls;
            } else {
                if (_cls isKindOf "Car") then {
                    _cars pushBack _cls;
                } else {
                    if (_cls isKindOf "Tank" || {_cls isKindOf "Wheeled_APC_F"}) then {
                        _armor pushBack _cls;
                    } else {
                        if (_cls isKindOf "Air") then {
                            _helis pushBack _cls;
                        } else {
                            if (_cls isKindOf "Ship") then {
                                _boats pushBack _cls;
                            };
                        };
                    };
                };
            };
        };
    } forEach _allVehCfg;

    private _catMap = createHashMapFromArray [
        ["CARS", _cars],
        ["ARMOR", _armor],
        ["AIR", _helis],
        ["UAV", _uavs],
        ["BOAT", _boats]
    ];
    uiNamespace setVariable ["HRU_Spawner_CachedCatalog", _catMap];
};

{
    _x params ["_label", "_key"];
    private _i = _cmb lbAdd _label;
    _cmb lbSetData [_i, _key];
} forEach [
    ["Pojazdy Lekkobieżne / MRAP / Ciężarówki", "CARS"],
    ["Transportery i Wozy Bojowe (APC / IFV)", "ARMOR"],
    ["Śmigłowce i Lotnictwo (Air)", "AIR"],
    ["Drony i Bezzałogowce (UAV / UGV)", "UAV"],
    ["Łodzie i Jednostki Nawodne", "BOAT"]
];

_cmb lbSetCurSel 0;
