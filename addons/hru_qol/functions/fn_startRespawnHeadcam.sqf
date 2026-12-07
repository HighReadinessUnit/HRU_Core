/*
    HRU_qol_fnc_startRespawnHeadcam
    Uruchamia stabilny podglad z kamery zamontowanej z boku helmu zyjacych czlonkow druzyny:
    - Dziala zarowno na serwerze MP, jak i w testach z Edytora / Singleplayer (automatycznie zamyka czarny ekran Team Switch IDD 632,
      zostawiajac opcje otwarcia Team Switch pod klawiszem [T]!).
*/

if (!hasInterface) exitWith {};
if (missionNamespace getVariable ["HRU_Headcam_Running", false]) exitWith {};

uiSleep 0.75;
if (alive player) exitWith {};

private _mates = (units (group player)) select {alive _x && {_x != player}};
if (count _mates == 0) exitWith {};

missionNamespace setVariable ["HRU_Headcam_Running", true];
missionNamespace setVariable ["HRU_Headcam_ManualTS", false];

// W Edytorze / SP Arma 3 otwiera domyslnie czarne okno Team Switch (IDD 632) zaslaniajace ekran — zamykamy je na rzecz Headcamu!
if (!isNull (findDisplay 632)) then {
    (findDisplay 632) closeDisplay 2;
    uiSleep 0.05;
};

missionNamespace setVariable ["HRU_Headcam_Index", 0];
missionNamespace setVariable ["HRU_Headcam_NVG", false];

private _curUnit = _mates select 0;
private _cam = "camera" camCreate (getPosATL _curUnit);
_cam cameraEffect ["INTERNAL", "BACK"];
_cam attachTo [_curUnit, [0.18, 0.14, 0.08], "head"];
_cam camSetFov 0.85;
_cam camSetTarget (_curUnit modelToWorldVisual [0.18, 45, 1.5]);
_cam camCommit 0;
showCinemaBorder false;

private _pp = ppEffectCreate ["FilmGrain", 2412];
_pp ppEffectEnable true;
_pp ppEffectAdjust [0.08, 1.15, 1.35, 0.18, 0.18, true];
_pp ppEffectCommit 0;

"HRU_HeadcamLayer" cutRsc ["HRU_RespawnHeadcamHud", "PLAIN", 0.2, true];

private _kh = (findDisplay 46) displayAddEventHandler ["KeyDown", {
    params ["_d", "_dik"];
    if (_dik in [16, 30]) then {
        missionNamespace setVariable ["HRU_Headcam_Index", (missionNamespace getVariable ["HRU_Headcam_Index", 0]) - 1];
    };
    if (_dik in [18, 32]) then {
        missionNamespace setVariable ["HRU_Headcam_Index", (missionNamespace getVariable ["HRU_Headcam_Index", 0]) + 1];
    };
    if (_dik == 49) then {
        private _nv = !(missionNamespace getVariable ["HRU_Headcam_NVG", false]);
        missionNamespace setVariable ["HRU_Headcam_NVG", _nv];
        camUseNVG _nv;
    };
    // [T] (DIK 20) w SP/Edytorze pozwala recznie przejsc do okna przejecia bota (Team Switch), jesli wlaczone w misji
    if (_dik == 20 && {teamSwitchEnabled}) then {
        missionNamespace setVariable ["HRU_Headcam_ManualTS", true];
        teamSwitch;
    };
    false
}];

private _lastAttached = _curUnit;

while { !alive player && {!isNull _cam} && {!(missionNamespace getVariable ["HRU_Headcam_ManualTS", false])} } do {
    // Jesli silnik SP ponownie otworzyl okno 632 bez prosby gracza, zamknij je
    if (!isNull (findDisplay 632) && {!(missionNamespace getVariable ["HRU_Headcam_ManualTS", false])}) then {
        (findDisplay 632) closeDisplay 2;
    };

    private _aliveMates = (units (group player)) select {alive _x && {_x != player}};
    if (count _aliveMates == 0) exitWith {};

    private _idx = ((missionNamespace getVariable ["HRU_Headcam_Index", 0]) % (count _aliveMates) + (count _aliveMates)) % (count _aliveMates);
    private _unit = _aliveMates select _idx;

    if (_unit != _lastAttached) then {
        detach _cam;
        _cam attachTo [_unit, [0.18, 0.14, 0.08], "head"];
        _lastAttached = _unit;
    };

    private _eyePos = eyePos _unit;
    private _lookDir = eyeDirection _unit;
    if (_lookDir isEqualTo [0,0,0]) then { _lookDir = vectorDirVisual _unit; };
    _cam camSetTarget (ASLToAGL (_eyePos vectorAdd (_lookDir vectorMultiply 60)));
    _cam camCommit 0;

    private _tsHint = if (teamSwitchEnabled && {!isMultiplayer}) then { "  |  [T] Przejmij AI" } else { "" };
    private _hud = uiNamespace getVariable ["HRU_HeadcamHudDisp", displayNull];
    if (!isNull _hud) then {
        (_hud displayCtrl 84960) ctrlSetStructuredText parseText format [
            "<t size='0.88' font='PuristaSemiBold' color='#b69971'>HELMET CAM // %1 (%2)</t><br/>" +
            "<t size='0.74' color='#E0D8CC'>[A / D] Zmień operatora z drużyny  |  [N] Noktowizja%4  |  [%3]</t>",
            toUpper (name _unit),
            toUpper (groupId group _unit),
            [daytime, "HH:MM:SS"] call BIS_fnc_timeToString,
            _tsHint
        ];
    };

    uiSleep 0.02;
};

if (!isNull (findDisplay 46)) then {
    (findDisplay 46) displayRemoveEventHandler ["KeyDown", _kh];
};
"HRU_HeadcamLayer" cutText ["", "PLAIN"];
camUseNVG false;
detach _cam;
_cam cameraEffect ["TERMINATE", "BACK"];
camDestroy _cam;
_pp ppEffectEnable false;
ppEffectDestroy _pp;
missionNamespace setVariable ["HRU_Headcam_Running", false];
