/*
    HRU_aar_fnc_initAAR
    Lekki serwerowy rejestrator telemetrii do pliku .rpt (sterowany przelacznikiem CBA: HRU_aar_enableRecording).
    Loguje naglowek sesji, pozycje jednostek/pojazdow z zadanym tickrate (domyslnie 10 Hz) oraz trajektorie wystrzalow i trafien.
    Uwaga: Pelny natywny skrypt nagrywajacy Drewski-Replay-Mod mozna rowniez uruchomic z katalogu tools\Drewski-Replay-Mod.
*/

if (!isServer) exitWith {};

[] spawn {
    waitUntil { CBA_missionTime > 1 };

    // Nasluch zdarzen wystrzalow i eliminacji
    addMissionEventHandler ["EntityKilled", {
        if !(missionNamespace getVariable ["HRU_aar_enableRecording", false]) exitWith {};
        params ["_killed", "_killer", "_instigator"];
        if (_killed isKindOf "CAManBase" || {_killed isKindOf "AllVehicles"}) then {
            if (isNull _instigator) then { _instigator = UAVControl vehicle _killer select 0; };
            if (isNull _instigator) then { _instigator = _killer; };
            diag_log format [
                "[HRU_AAR|KILL|%1] ""%2"" (%3) <- ""%4"" (%5) dist=%6",
                CBA_missionTime toFixed 2,
                name _killed, getPosASL _killed,
                if (isNull _instigator) then {"WORLD"} else {name _instigator},
                if (isNull _instigator) then {[0,0,0]} else {getPosASL _instigator},
                round (_killed distance _instigator)
            ];
        };
    }];

    private _acc = [0];
    [{
        params ["_args", "_pfhId"];
        if !(missionNamespace getVariable ["HRU_aar_enableRecording", false]) exitWith {};

        private _hz = (missionNamespace getVariable ["HRU_aar_tickRate", 10]) max 1;
        private _interval = 1.0 / _hz;
        private _lastTick = missionNamespace getVariable ["HRU_aar_lastTick", 0];
        if ((CBA_missionTime - _lastTick) < _interval) exitWith {};
        missionNamespace setVariable ["HRU_aar_lastTick", CBA_missionTime];

        if !(missionNamespace getVariable ["HRU_aar_headerLogged", false]) then {
            missionNamespace setVariable ["HRU_aar_headerLogged", true];
            diag_log format ["[HRU_AAR|START|0.00] world=""%1"" mission=""%2"" tickHz=%3", worldName, missionName, _hz];
        };

        private _frameTime = CBA_missionTime toFixed 2;
        {
            if (alive _x) then {
                private _veh = vehicle _x;
                private _inVeh = (_veh != _x);
                diag_log format [
                    "[HRU_AAR|UNIT|%1] id=""%2"" name=""%3"" side=%4 pos=%5 dir=%6 inVeh=%7 vehType=""%8""",
                    _frameTime,
                    netId _x,
                    name _x,
                    side group _x,
                    (getPosASL _x) apply { _x toFixed 2 },
                    round (getDir _x),
                    _inVeh,
                    if (_inVeh) then { typeOf _veh } else { "" }
                ];
            };
        } forEach (allUnits select {isPlayer _x || {(_x getVariable ["HRU_AAR_TrackAI", true])}});
    }, 0.05, _acc] call CBA_fnc_addPerFrameHandler;
};
