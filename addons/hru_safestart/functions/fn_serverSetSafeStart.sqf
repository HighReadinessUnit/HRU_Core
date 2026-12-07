/*
    HRU_safestart_fnc_serverSetSafeStart
    Wlacza lub wylacza globalny stan SafeStart na serwerze:
    - obsluguje 10-sekundowe odliczanie przed startem operacji,
    - rysuje/usuwa strefe SafeStart na mapie (jesli ZoneRadius > 0),
    - zdejmuje blokade ze wszystkich zamrozonych botow AI (3DEN + Zeus) po zakonczeniu SafeStartu.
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

if (!_enable && {_wasActive} && {_useCountdown}) exitWith {
    if (missionNamespace getVariable ["HRU_SafeStart_CountingDown", false]) exitWith {};
    missionNamespace setVariable ["HRU_SafeStart_CountingDown", true, true];
    missionNamespace setVariable ["HRU_SafeStart_EndTime", CBA_missionTime + 10, true];
    ["HRU_safestart_countdownStarted", [10]] call CBA_fnc_globalEvent;
};

missionNamespace setVariable ["HRU_SafeStart_CountingDown", false, true];
missionNamespace setVariable ["HRU_SafeStart_Active", _enable, true];

private _zonePos = missionNamespace getVariable ["HRU_SafeStart_ZoneCenter", [0, 0, 0]];
private _zoneRad = missionNamespace getVariable ["HRU_SafeStart_ZoneRadius", 0];

if (_enable) then {
    missionNamespace setVariable ["HRU_SafeStart_StartTime", CBA_missionTime, true];
    private _endTime = if (_durationSec > 0) then { CBA_missionTime + _durationSec } else { -1 };
    missionNamespace setVariable ["HRU_SafeStart_EndTime", _endTime, true];

    // Strefa SafeStart na mapie (jesli ustawiono promien ZoneRadius > 0)
    if (_zoneRad > 0) then {
        deleteMarker "HRU_SafeStart_ZoneMkr";
        deleteMarker "HRU_SafeStart_ZoneLbl";

        private _mZone = createMarker ["HRU_SafeStart_ZoneMkr", _zonePos];
        _mZone setMarkerShape "ELLIPSE";
        _mZone setMarkerSize [_zoneRad, _zoneRad];
        _mZone setMarkerBrush "SolidBorder";
        _mZone setMarkerColor "ColorGreen";
        _mZone setMarkerAlpha 0.30;

        private _mLbl = createMarker ["HRU_SafeStart_ZoneLbl", _zonePos];
        _mLbl setMarkerType "mil_dot";
        _mLbl setMarkerColor "ColorGreen";
        _mLbl setMarkerText format ["STREFA SAFESTART (%1 m)", round _zoneRad];
    };

    ["HRU_safestart_stateChanged", [true]] call CBA_fnc_globalEvent;
} else {
    missionNamespace setVariable ["HRU_SafeStart_EndTime", -1, true];
    deleteMarker "HRU_SafeStart_ZoneMkr";
    deleteMarker "HRU_SafeStart_ZoneLbl";

    // Natychmiastowe odblokowanie wszystkich zamrozonych botow AI (3DEN + Zeus)
    {
        if (!isPlayer _x && {_x getVariable ["HRU_SS_Frozen", false]}) then {
            _x setVariable ["HRU_SS_Frozen", false, true];
            [_x, {
                params ["_u"];
                if (isNull _u) exitWith {};
                _u allowDamage true;
                _u setCaptive (_u getVariable ["HRU_SS_OrigCaptive", false]);
                _u enableAI "TARGET";
                _u enableAI "AUTOTARGET";
                _u enableAI "AUTOCOMBAT";
            }] remoteExec ["call", _x];
        };
    } forEach allUnits;

    if (_wasActive) then {
        ["HRU_safestart_stateChanged", [false]] call CBA_fnc_globalEvent;
    };
};
