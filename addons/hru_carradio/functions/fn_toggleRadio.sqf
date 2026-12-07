/*
    HRU_carradio_fnc_toggleRadio
    Wlacza lub wylacza radio w pojezdzie i synchronizuje czas startu po sieci.
*/

params [["_veh", objNull, [objNull]]];
if (isNull _veh || {!alive _veh}) exitWith {};

private _tracks = call HRU_carradio_fnc_getTracks;
if (count _tracks == 0) exitWith {
    hint "Brak skonfigurowanych utworow w CfgHRUCarRadioTracks.";
};

private _newState = !(_veh getVariable ["HRU_Radio_On", false]);
_veh setVariable ["HRU_Radio_On", _newState, true];

if (_newState) then {
    private _idx = (_veh getVariable ["HRU_Radio_TrackIdx", 0]) mod (count _tracks);
    _veh setVariable ["HRU_Radio_TrackIdx", _idx, true];
    _veh setVariable ["HRU_Radio_StartTime", CBA_missionTime, true];

    private _trkTitle = (_tracks select _idx) getOrDefault ["title", "Radio"];
    systemChat format ["[Radio] Wlaczono: %1", _trkTitle];
} else {
    systemChat "[Radio] Wylaczono odbiornik.";
};

["HRU_carradio_stateChanged", [_veh]] call CBA_fnc_globalEvent;
