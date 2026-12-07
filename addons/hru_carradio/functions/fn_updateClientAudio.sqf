/*
    HRU_carradio_fnc_updateClientAudio
    Kluczowa logika efektu przytlumienia poza pojazdem:
    - W zamknietej kabinie pojazdu odtwarza sciezke czysta (pelne pasmo).
    - Po wyjsciu z auta lub wychyleniu sie z wlazu (isTurnedOut) natychmiast przelacza
      na przestrzenna sciezke 3D z filtrem dolnoprzepustowym (LPF) dokladnie od biezacej sekundy utworu!
*/

params [["_veh", objNull, [objNull]]];
if (!hasInterface || {isNull _veh}) exitWith {};

private _masterVol = missionNamespace getVariable ["HRU_carradio_masterVolume", 1.0];
private _isOn = (_veh getVariable ["HRU_Radio_On", false]) && {alive _veh} && {_masterVol > 0.01} && {missionNamespace getVariable ["HRU_carradio_enabled", true]};

private _oldHelper = _veh getVariable ["HRU_Radio_LocalHelper", objNull];

// Jesli radio wylaczone, pojazd zniszczony albo gracz jest za daleko (> 75m) -> wycisz lokalny helper
if (!_isOn || {(player distance _veh) > 75}) exitWith {
    if (!isNull _oldHelper) then { deleteVehicle _oldHelper; };
    _veh setVariable ["HRU_Radio_LocalHelper", objNull];
    _veh setVariable ["HRU_Radio_LocalMode", ""];

    if (!alive _veh || {!(_veh getVariable ["HRU_Radio_On", false])}) then {
        private _list = missionNamespace getVariable ["HRU_CarRadio_ActiveVehicles", []];
        missionNamespace setVariable ["HRU_CarRadio_ActiveVehicles", _list - [_veh, objNull]];
    };
};

private _tracks = call HRU_carradio_fnc_getTracks;
if (count _tracks == 0) exitWith {};

private _trkIdx    = (_veh getVariable ["HRU_Radio_TrackIdx", 0]) mod (count _tracks);
private _trkMap    = _tracks select _trkIdx;
private _duration  = (_trkMap getOrDefault ["duration", 16.0]) max 1.0;
private _startTime = _veh getVariable ["HRU_Radio_StartTime", CBA_missionTime];

private _elapsed   = (CBA_missionTime - _startTime) max 0;
private _loopCycle = floor (_elapsed / _duration);
private _offsetSec = _elapsed - (_loopCycle * _duration);

// Sprawdzenie, czy gracz jest w zamknietym wnetrzu tego pojazdu
private _isInsideClosed = (vehicle player == _veh) && {!(isTurnedOut player)};
private _desiredMode = format ["%1_%2_%3", if (_isInsideClosed) then {"IN"} else {"OUT"}, _trkIdx, _loopCycle];

private _currentMode = _veh getVariable ["HRU_Radio_LocalMode", ""];
if (_currentMode == _desiredMode && {!isNull _oldHelper}) exitWith {};

// Przelaczenie sciezki (np. gracz wlasnie otworzyl drzwi i wysiadl z auta w polowie piosenki!)
if (!isNull _oldHelper) then { deleteVehicle _oldHelper; };

private _newHelper = "#particlesource" createVehicleLocal (getPosATL _veh);
_newHelper attachTo [_veh, [0, 0.4, 0.2]];

private _soundClass = if (_isInsideClosed) then {
    _trkMap getOrDefault ["soundClean", ""]
} else {
    _trkMap getOrDefault ["soundMuffled", ""]
};

private _maxDist = if (_isInsideClosed) then { 35 } else { 65 };
private _isSpeechFlag = if (_isInsideClosed) then { 2 } else { false };

if (_soundClass != "") then {
    _newHelper say3D [_soundClass, _maxDist, 1.0, _isSpeechFlag, _offsetSec];
};

_veh setVariable ["HRU_Radio_LocalHelper", _newHelper];
_veh setVariable ["HRU_Radio_LocalMode", _desiredMode];
