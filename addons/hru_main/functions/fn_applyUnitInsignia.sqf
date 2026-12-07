/*
    HRU_main_fnc_applyUnitInsignia
    Niezawodnie naklada oficjalna naszywke High Readiness Unit (HRU_Insignia) na ramie munduru jednostki.
    Dziala zarowno przez BIS_fnc_setUnitInsignia, jak i bezposrednio po hiddenSelections ('insignia'),
    pomijajac mundury bez selekcji naramiennej (np. Ghillie) bez zasmiecania logow RPT.
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit || {!alive _unit}) exitWith { false };
if !(missionNamespace getVariable ["HRU_main_autoInsignia", true]) exitWith { false };

private _texPath = "\hru_main\data\insignia_hru_ca.paa";
private _uClass = uniform _unit;
if (_uClass == "") exitWith { false };

// Sprawdz w konfiguracji klasy postaci / munduru czy posiada selekcje "insignia"
private _unitCfg = configOf _unit;
private _uModelClass = getText (configFile >> "CfgWeapons" >> _uClass >> "ItemInfo" >> "uniformClass");
private _selCfg = if (_uModelClass != "" && {isClass (configFile >> "CfgVehicles" >> _uModelClass)}) then {
    configFile >> "CfgVehicles" >> _uModelClass
} else {
    _unitCfg
};

private _hiddenSels = (getArray (_selCfg >> "hiddenSelections")) apply { toLower _x };
private _idx = _hiddenSels find "insignia";

// Jesli mundur (np. Ghillie) nie ma selekcji 'insignia', nie wywolujemy BIS_fnc_setUnitInsignia
if (_idx < 0) exitWith { false };

// Reset cache BIS_fnc_setUnitInsignia, aby wymusic swieze nalozenie tekstury po zmianie munduru
_unit setVariable ["BIS_fnc_setUnitInsignia_class", nil];
[_unit, "HRU_Insignia"] call BIS_fnc_setUnitInsignia;
_unit setObjectTextureGlobal [_idx, _texPath];
true
