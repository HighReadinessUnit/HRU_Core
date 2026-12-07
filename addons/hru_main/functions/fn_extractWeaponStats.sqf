/*
    HRU_main_fnc_extractWeaponStats
    Analizuje tablice getUnitLoadout i zwraca dane do dolnych kart ekwipunku na ekranie Stagingu (zdj. 3):
    [_weaponDisplayName, _weaponPicture, _magPicture, _magCount, _grenadePicture, _grenadeCount]
*/

params [["_loadout", [], [[]]]];

if (count _loadout < 6) exitWith {
    ["Brak uzbrojenia", "", "", 0, "", 0]
};

private _primArr = _loadout select 0;
private _weaponClass = if (count _primArr > 0) then { _primArr select 0 } else { "" };

if (_weaponClass isEqualTo "") exitWith {
    ["Nieuzbrojony", "", "", 0, "", 0]
};

private _cfgWep = configFile >> "CfgWeapons" >> _weaponClass;
private _weaponName = getText (_cfgWep >> "displayName");
private _weaponPic  = getText (_cfgWep >> "picture");

// Wykrycie klasy glownego magazynka
private _loadedMagArr = _primArr param [4, []];
private _primaryMagClass = if (count _loadedMagArr > 0) then { _loadedMagArr select 0 } else {
    private _compatMags = compatibleMagazines _weaponClass;
    _compatMags param [0, ""]
};

private _magPic = if (_primaryMagClass != "") then {
    getText (configFile >> "CfgMagazines" >> _primaryMagClass >> "picture")
} else { "" };

// Zliczanie magazynkow broni glownej oraz granatow w mundurze, kamizelce i plecaku
private _magCount = if (_primaryMagClass != "" && {count _loadedMagArr > 0}) then { 1 } else { 0 };
private _grenadeCount = 0;
private _grenadePic = "";

private _compatSet = compatibleMagazines _weaponClass;

{
    private _containerArr = _loadout param [_x, []];
    if (count _containerArr > 1) then {
        private _items = _containerArr select 1;
        {
            if (_x isEqualType [] && {count _x >= 2}) then {
                private _cls = _x select 0;
                private _cnt = _x select 1;
                if (_cls isEqualType "" && {_cnt isEqualType 0}) then {
                    if (_cls == _primaryMagClass || {_cls in _compatSet}) then {
                        _magCount = _magCount + _cnt;
                    } else {
                        if (isClass (configFile >> "CfgMagazines" >> _cls)) then {
                            private _nameSound = toLower (getText (configFile >> "CfgMagazines" >> _cls >> "nameSound"));
                            if (_nameSound in ["handgrenade", "smokeshell"] || {(_cls find "Grenade") != -1} || {(_cls find "Smoke") != -1}) then {
                                _grenadeCount = _grenadeCount + _cnt;
                                if (_grenadePic isEqualTo "") then {
                                    _grenadePic = getText (configFile >> "CfgMagazines" >> _cls >> "picture");
                                };
                            };
                        };
                    };
                };
            };
        } forEach _items;
    };
} forEach [3, 4, 5];

[_weaponName, _weaponPic, _magPic, _magCount, _grenadePic, _grenadeCount]
