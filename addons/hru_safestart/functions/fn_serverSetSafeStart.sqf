/*
    HRU_safestart_fnc_serverSetSafeStart
    Wlacza lub wylacza globalny stan SafeStart na serwerze (z obsluga 10-sekundowego odliczania przed startem operacji).
*/

if (!isServer) exitWith {
    _this remoteExecCall ["HRU_safestart_fnc_serverSetSafeStart", 2];
};

params [
    ["_enable", true, [true]],
    ["_durationSec", 0, [0]],
    ["_useCountdown", false, [false]]
];

private _wasActive = missionNamespace getVariable ["HRU_SafeStart_Active", false];

// Jesli Admin kliknal START OPERACJI -> uruchom 10-sekundowe odliczanie dla calego serwera!
if (!_enable && {_wasActive} && {_useCountdown}) exitWith {
    if (missionNamespace getVariable ["HRU_SafeStart_CountingDown", false]) exitWith {};
    missionNamespace setVariable ["HRU_SafeStart_CountingDown", true, true];
    missionNamespace setVariable ["HRU_SafeStart_EndTime", CBA_missionTime + 10, true];
    ["HRU_safestart_countdownStarted", [10]] call CBA_fnc_globalEvent;
};

missionNamespace setVariable ["HRU_SafeStart_CountingDown", false, true];
missionNamespace setVariable ["HRU_SafeStart_Active", _enable, true];

if (_enable) then {
    missionNamespace setVariable ["HRU_SafeStart_StartTime", CBA_missionTime, true];
    private _endTime = if (_durationSec > 0) then { CBA_missionTime + _durationSec } else { -1 };
    missionNamespace setVariable ["HRU_SafeStart_EndTime", _endTime, true];
    ["HRU_safestart_stateChanged", [true]] call CBA_fnc_globalEvent;
} else {
    missionNamespace setVariable ["HRU_SafeStart_EndTime", -1, true];
    if (_wasActive) then {
        ["HRU_safestart_stateChanged", [false]] call CBA_fnc_globalEvent;
    };
};
