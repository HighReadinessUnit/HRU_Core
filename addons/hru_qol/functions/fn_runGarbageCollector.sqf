/*
    HRU_qol_fnc_runGarbageCollector
    Wykonuje czyszczenie porzuconych uchwytow broni, cial AI i wrakow poza bezpiecznym promieniem od graczy:
    - Automatyczne czyszczenie z addona: wyswietla powiadomienie na 30 sekund przed oczyszczeniem.
    - Reczne czyszczenie z tabletu HRUSTAFF: odlicza widoczny licznik 5... 1 s przed oczyszczeniem.
*/

if (!isServer) exitWith {};

params [
    ["_safeRadius", -1, [0]],
    ["_requester", objNull, [objNull]],
    ["_countdownSec", 0, [0]]
];

if (_countdownSec > 0) then {
    if (missionNamespace getVariable ["HRU_GC_CountdownActive", false]) exitWith {};
    missionNamespace setVariable ["HRU_GC_CountdownActive", true];

    if (_countdownSec <= 10) then {
        ["HRU_qol_gcCountdown", [_countdownSec, true]] call CBA_fnc_globalEvent;
        sleep _countdownSec;
    } else {
        if (missionNamespace getVariable ["HRU_qol_gcNotify", true]) then {
            ["HRU_qol_gcCountdown", [_countdownSec, false]] call CBA_fnc_globalEvent;
        };
        sleep _countdownSec;
    };

    missionNamespace setVariable ["HRU_GC_CountdownActive", false];
};

if (_safeRadius < 0) then {
    private _modRadius = missionNamespace getVariable ["HRU_GC_CustomRadius", -1];
    _safeRadius = if (_modRadius >= 0) then { _modRadius } else { missionNamespace getVariable ["HRU_qol_gcSafeRadius", 300] };
};

private _players = allPlayers select {alive _x};
private _removedHolders = 0;
private _removedDead = 0;

{
    private _holder = _x;
    if !(_holder getVariable ["HRU_GC_Ignore", false]) then {
        if (_safeRadius == 0 || {({_x distance2D _holder < _safeRadius} count _players) == 0}) then {
            deleteVehicle _holder;
            _removedHolders = _removedHolders + 1;
        };
    };
} forEach (allMissionObjects "GroundWeaponHolder" + allMissionObjects "WeaponHolderSimulated");

{
    private _dead = _x;
    if (!isPlayer _dead && {!(_dead getVariable ["HRU_GC_Ignore", false])}) then {
        if (_safeRadius == 0 || {({_x distance2D _dead < _safeRadius} count _players) == 0}) then {
            deleteVehicle _dead;
            _removedDead = _removedDead + 1;
        };
    };
} forEach allDead;

if (!isNull _requester || {(_removedDead + _removedHolders) > 0 && {missionNamespace getVariable ["HRU_qol_gcNotify", true]}}) then {
    ["HRU_qol_gcSummary", [_removedDead, _removedHolders, !isNull _requester]] call CBA_fnc_globalEvent;
};
