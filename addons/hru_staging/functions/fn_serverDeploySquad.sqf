/*
    HRU_staging_fnc_serverDeploySquad
    Wykonywane na Serwerze:
    - Jesli druzyna ma zsynchronizowane 1-3 fizyczne pojazdy z 3DEN -> uzywa ich bezposrednio (bez duplikowania!).
    - Jesli brak zsynchronizowanych pojazdow -> tworzy do 3 pojazdow z listy klas i laduje im pakiet taktyczny ACE3.
*/

if (!isServer) exitWith {};

params [
    ["_grp", grpNull, [grpNull]],
    ["_vehClass", "", [""]],
    ["_deployPos", [0,0,0], [[]]],
    ["_deployDir", 0, [0]],
    ["_moveInVeh", false, [false]],
    ["_singleUnit", objNull, [objNull]],
    ["_syncedVehList", [], [[]]]
];

if (isNull _grp) exitWith {};

private _spawnedVehs = _grp getVariable ["HRU_Staging_SpawnedVehicles", []];
_spawnedVehs = _spawnedVehs select {!isNull _x && {alive _x}};

if (count _spawnedVehs == 0) then {
    private _synced = (_syncedVehList select {!isNull _x && {alive _x}}) select [0, 3];
    if (count _synced == 0) then {
        _synced = ((_grp getVariable ["HRU_Staging_SyncedVehicles", []]) select {!isNull _x && {alive _x}}) select [0, 3];
    };

    if (count _synced > 0) then {
        _spawnedVehs = _synced;
    } else {
        private _clsList = (_vehClass splitString ",;") select [0, 3];
        {
            private _c = _x call CBA_fnc_trim;
            if (_c != "" && {isClass (configFile >> "CfgVehicles" >> _c)}) then {
                private _baseOffset = _deployPos getPos [_forEachIndex * 8.5, _deployDir + 90];
                private _safePos = _baseOffset findEmptyPosition [0, 25, _c];
                if (_safePos isEqualTo []) then { _safePos = _baseOffset; };

                private _sv = createVehicle [_c, _safePos, [], 0, "NONE"];
                _sv setDir _deployDir;
                _sv setPosATL [_safePos select 0, _safePos select 1, 0];

                clearWeaponCargoGlobal _sv;
                clearMagazineCargoGlobal _sv;
                clearItemCargoGlobal _sv;
                clearBackpackCargoGlobal _sv;

                private _presets = call HRU_main_fnc_getPresetsData;
                private _squads  = _presets getOrDefault ["squads", []];
                if (count _squads > 0) then {
                    private _cargoList = (_squads select 0) getOrDefault ["vehicleCargo", []];
                    {
                        _x params [["_itemCls", ""], ["_itemCnt", 1]];
                        if (_itemCls != "") then {
                            if (isClass (configFile >> "CfgMagazines" >> _itemCls)) then {
                                _sv addMagazineCargoGlobal [_itemCls, _itemCnt];
                            } else {
                                if (isClass (configFile >> "CfgWeapons" >> _itemCls)) then {
                                    _sv addItemCargoGlobal [_itemCls, _itemCnt];
                                };
                            };
                        };
                    } forEach _cargoList;
                };

                if (isClass (configFile >> "CfgWeapons" >> "ACE_fieldDressing")) then {
                    _sv addItemCargoGlobal ["ACE_fieldDressing", 25];
                    _sv addItemCargoGlobal ["ACE_elasticBandage", 20];
                    _sv addItemCargoGlobal ["ACE_tourniquet", 10];
                    _sv addItemCargoGlobal ["ACE_morphine", 8];
                    _sv addItemCargoGlobal ["ACE_epinephrine", 8];
                    _sv addItemCargoGlobal ["ACE_salineIV_500", 6];
                };

                _spawnedVehs pushBack _sv;
            };
        } forEach _clsList;
    };

    _grp setVariable ["HRU_Staging_SpawnedVehicles", _spawnedVehs, true];
};

private _primaryVeh = _spawnedVehs param [0, objNull];

// Przeniesienie jednostek AI (tylko raz, gdy dowodca wchodzi do gry)
if (isNull _singleUnit || {leader _grp == _singleUnit}) then {
    if !(_grp getVariable ["HRU_Staging_AIDeployed", false]) then {
        _grp setVariable ["HRU_Staging_AIDeployed", true, true];
        {
            if (!isPlayer _x && {local _x}) then {
                private _placed = false;
                if (_moveInVeh && {count _spawnedVehs > 0}) then {
                    private _unitAI = _x;
                    {
                        if (_unitAI moveInAny _x) exitWith { _placed = true; };
                    } forEach _spawnedVehs;
                };
                if (!_placed) then {
                    private _refPos = if (!isNull _primaryVeh) then { getPosATL _primaryVeh } else { _deployPos };
                    private _aiPos = _refPos getPos [5 + (_forEachIndex * 1.4), _deployDir + 120];
                    _x setPosATL [_aiPos select 0, _aiPos select 1, 0];
                    _x setDir _deployDir;
                };
            };
        } forEach (units _grp);
    };
};

["HRU_staging_squadDeployed", [_grp, _primaryVeh, _deployPos, _deployDir, _moveInVeh, _singleUnit, _spawnedVehs]] call CBA_fnc_globalEvent;
