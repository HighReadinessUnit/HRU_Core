/*
    HRU_staging_fnc_moduleInitStaging
    Inicjalizacja modulu 3DEN: HRU: Scena Spawna 3D (Staging + Pojazdy).
    Wspiera zsynchronizowanie (Sync To):
    - Dowodcy / czlonkow wybranej druzyny (np. Alpha 1-1), ORAZ
    - Od 1 do 3 fizycznych pojazdow postawionych na mapie w 3DEN (przypisywanych bezposrednio tej druzynie!).
*/

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!_activated || {isNull _logic}) exitWith {};

private _allModules = missionNamespace getVariable ["HRU_Staging_Modules", []];
_allModules pushBackUnique _logic;
missionNamespace setVariable ["HRU_Staging_Modules", _allModules];

if (isServer) then {
    // Wykryj zsynchronizowane pojazdy (max 3) oraz grupy jednostek
    private _syncedAll  = synchronizedObjects _logic;
    private _syncedVehs = (_syncedAll select {
        (_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}) && {!(_x isKindOf "CAManBase")}
    }) select [0, 3];
    private _syncedMen  = _syncedAll select {_x isKindOf "CAManBase"};

    if (count _syncedVehs > 0) then {
        _logic setVariable ["HRU_SyncedVehicles", _syncedVehs, true];
        {
            (group _x) setVariable ["HRU_Staging_SyncedVehicles", _syncedVehs, true];
        } forEach _syncedMen;
    };

    {
        private _grp = group _x;
        if (isNil {_grp getVariable "HRU_Staging_FallbackPos"}) then {
            _grp setVariable ["HRU_Staging_FallbackPos", getPosATL (leader _grp), true];
            _grp setVariable ["HRU_Staging_FallbackDir", getDir (leader _grp), true];
        };
    } forEach (allUnits select {isPlayer _x || {_x in playableUnits}});
};
