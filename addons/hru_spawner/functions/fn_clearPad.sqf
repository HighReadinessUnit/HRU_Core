/*
    HRU_spawner_fnc_clearPad
    Usuwa puste pojazdy i wraki stojace na ladowisku / punkcie spawnu przypisanym do terminala Durabook.
*/

private _session = missionNamespace getVariable ["HRU_Spawner_ActiveSession", [player getPos [10, getDir player], 0, []]];
private _spawnPos = _session select 0;

private _nearVehs = nearestObjects [_spawnPos, ["LandVehicle", "Air", "Ship"], 14];
private _removed = 0;

{
    if (({alive _x && isPlayer _x} count (crew _x)) == 0) then {
        { deleteVehicle _x; } forEach (crew _x);
        deleteVehicle _x;
        _removed = _removed + 1;
    };
} forEach _nearVehs;

playSound "Click";
hint format ["Oczyszczono lądowisko (usunięto pustych pojazdów/wraków: %1).", _removed];
