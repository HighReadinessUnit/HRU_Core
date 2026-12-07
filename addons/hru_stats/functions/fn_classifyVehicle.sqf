/*
    HRU_stats_fnc_classifyVehicle
    Klasyfikuje zniszczony pojazd/cel do jednej z 8 kategorii Schema v3 (killsByCategory):
    "cars", "apc_ifv", "tanks", "helicopters", "planes", "drones", "boats", "statics"
*/

params [["_veh", objNull, [objNull]]];

if (isNull _veh) exitWith { "cars" };

private _cfg = configOf _veh;
if ((getNumber (_cfg >> "isUav")) == 1) exitWith { "drones" };
if (_veh isKindOf "StaticWeapon") exitWith { "statics" };
if (_veh isKindOf "Ship") exitWith { "boats" };
if (_veh isKindOf "Plane") exitWith { "planes" };
if (_veh isKindOf "Helicopter") exitWith { "helicopters" };

if (_veh isKindOf "Wheeled_APC_F") exitWith { "apc_ifv" };

if (_veh isKindOf "Tank") exitWith {
    private _cargo = getNumber (_cfg >> "transportSoldier");
    private _armor = getNumber (_cfg >> "armor");
    // BWP / Transportery opancerzone (BMP, Bradley, Warrior, Rosomak) maja przedzial desantu >= 4 lub nizszy pancerz niz MBT
    if (_cargo >= 4 || {_armor < 450}) exitWith { "apc_ifv" };
    "tanks"
};

"cars"
