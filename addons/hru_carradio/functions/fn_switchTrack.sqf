/*
    HRU_carradio_fnc_switchTrack
    Przelacza na kolejny utwor / stacje w pojezdzie.
*/

params [
    ["_veh", objNull, [objNull]],
    ["_step", 1, [0]]
];

if (isNull _veh || {!alive _veh}) exitWith {};

private _tracks = call HRU_carradio_fnc_getTracks;
if (count _tracks == 0) exitWith {};

private _curIdx = _veh getVariable ["HRU_Radio_TrackIdx", 0];
private _nextIdx = (_curIdx + _step + count _tracks) mod (count _tracks);

_veh setVariable ["HRU_Radio_TrackIdx", _nextIdx, true];
_veh setVariable ["HRU_Radio_StartTime", CBA_missionTime, true];
_veh setVariable ["HRU_Radio_On", true, true];

// Wymuszenie restartu lokalnego zrodla na nowej sciezce u wszystkich klientow
{
    if (!isNull _x) then { _veh setVariable ["HRU_Radio_LocalMode", ""]; };
} forEach [_veh];

private _trkTitle = (_tracks select _nextIdx) getOrDefault ["title", "Radio"];
systemChat format ["[Radio] Stacja: %1", _trkTitle];

["HRU_carradio_stateChanged", [_veh]] call CBA_fnc_globalEvent;
