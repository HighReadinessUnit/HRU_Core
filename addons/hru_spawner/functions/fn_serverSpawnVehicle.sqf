/*
    HRU_spawner_fnc_serverSpawnVehicle
    Tworzy pojazd lub bezzałogowca na serwerze, sprawdza kolizje na plycie ladowiska,
    laduje wyposazenie medyczne/naprawcze ACE3 i automatycznie tworzy zaloge AI dla dronow UAV.
*/

if (!isServer) exitWith {};

params [
    ["_cls", "", [""]],
    ["_spawnPos", [0,0,0], [[]]],
    ["_spawnDir", 0, [0]],
    ["_requester", objNull, [objNull]]
];

if (_cls == "" || {!isClass (configFile >> "CfgVehicles" >> _cls)}) exitWith {};

// Automatycznie usun zniszczone wraki w promieniu 12m od punktu spawnu
{
    if (!alive _x) then { deleteVehicle _x; };
} forEach (nearestObjects [_spawnPos, ["AllVehicles"], 12]);

// Sprawdz czy na samej plycie nie stoi juz nieuszkodzony pojazd
private _blocking = (nearestObjects [_spawnPos, ["LandVehicle", "Air", "Ship"], 7]) select {alive _x};
if (count _blocking > 0) exitWith {
    if (!isNull _requester) then {
        ["Płyta lądowiska jest zajęta! Użyj przycisku 'Oczyść płytę' lub odjedź poprzednim pojazdem."] remoteExecCall ["hint", _requester];
    };
};

private _veh = createVehicle [_cls, _spawnPos, [], 0, "NONE"];
_veh setDir _spawnDir;
_veh setPosATL [_spawnPos select 0, _spawnPos select 1, (_spawnPos param [2, 0]) + 0.15];
[_veh] call HRU_main_fnc_applyVehicleInsignia;

// Wyposazenie taktyczne bagaznika (dla pojazdow zalogowych)
private _isUav = (getNumber (configFile >> "CfgVehicles" >> _cls >> "isUav")) == 1;

if (_isUav) then {
    createVehicleCrew _veh;
    if (!isNull _requester) then {
        private _reqSide = side (group _requester);
        private _uavGrp = createGroup [_reqSide, true];
        (crew _veh) joinSilent _uavGrp;
    };
} else {
    clearWeaponCargoGlobal _veh;
    clearMagazineCargoGlobal _veh;
    clearItemCargoGlobal _veh;
    clearBackpackCargoGlobal _veh;

    _veh addItemCargoGlobal ["Toolkit", 1];
    if (isClass (configFile >> "CfgWeapons" >> "ACE_fieldDressing")) then {
        _veh addItemCargoGlobal ["ACE_fieldDressing", 20];
        _veh addItemCargoGlobal ["ACE_elasticBandage", 20];
        _veh addItemCargoGlobal ["ACE_tourniquet", 8];
        _veh addItemCargoGlobal ["ACE_morphine", 6];
        _veh addItemCargoGlobal ["ACE_epinephrine", 6];
        _veh addItemCargoGlobal ["ACE_salineIV_500", 4];
    };
};

if (!isNull _requester) then {
    private _dispName = getText (configFile >> "CfgVehicles" >> _cls >> "displayName");
    [format ["[Logistyka HRU] Wydano na płytę: %1", _dispName]] remoteExecCall ["systemChat", _requester];
};
