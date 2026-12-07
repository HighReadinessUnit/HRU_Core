/*
    HRU_menu_fnc_pickRandomMedia
    Zwraca losowa sciezke zdjecia z tasowanej talii (shuffled deck) w uiNamespace,
    dzieki czemu zdjecia nie powtarzaja sie pod rzad i kazde z 21 ujec zostaje pokazane!

    Parametry:
      0: _type - "MENU" albo "LOAD"
*/

params [["_type", "MENU", [""]]];

private _isMenu  = (toUpper _type == "MENU");
private _cfgProp = if (_isMenu) then { "menuBackgrounds" } else { "loadingScreens" };
private _varName = if (_isMenu) then { "HRU_Menu_Deck" } else { "HRU_Load_Deck" };

private _deck = uiNamespace getVariable [_varName, []];

if (count _deck == 0) then {
    private _all = getArray (configFile >> "CfgHRUMedia" >> _cfgProp);
    if (count _all == 0) exitWith { "" };

    // Tasowanie Fisher-Yates w czystym SQF (dziala nawet na najwczesniejszym etapie RscDisplayStart przed zaladowaniem BIS_fnc)
    _deck = +_all;
    for "_i" from ((count _deck) - 1) to 1 step -1 do {
        private _j = floor (random (_i + 1));
        private _tmp = _deck select _i;
        _deck set [_i, _deck select _j];
        _deck set [_j, _tmp];
    };
};

if (count _deck == 0) exitWith { "" };

private _picked = _deck deleteAt 0;
uiNamespace setVariable [_varName, _deck];

_picked
