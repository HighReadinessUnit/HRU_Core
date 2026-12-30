/*
    HRU_safestart_fnc_playCinematicIntro
    Wyswietla klimatyczny wojskowy napis maszynopisowy (znak po znaku, w spokojnym, czytelnym tempie!)
    w prawym dolnym rogu po rozpoczeciu operacji.
*/

if (!hasInterface || {isNull player}) exitWith {};

disableSerialization;
"HRU_IntroLayer" cutRsc ["HRU_CinematicIntroOverlay", "PLAIN", 0.4, true];
uiSleep 0.15;

private _disp = uiNamespace getVariable ["HRU_IntroHudDisp", displayNull];
if (isNull _disp) exitWith {};
private _ctrl = _disp displayCtrl 84510;
if (isNull _ctrl) exitWith {};

private _speedMult = (missionNamespace getVariable ["HRU_safestart_introSpeedMult", 1.0]) max 0.5 min 2.5;

private _opName = if (briefingName != "") then { toUpper briefingName } else { toUpper missionName };
private _dateArr = date;
private _dayS = if ((_dateArr select 2) < 10) then { format ["0%1", _dateArr select 2] } else { str (_dateArr select 2) };
private _monS = if ((_dateArr select 1) < 10) then { format ["0%1", _dateArr select 1] } else { str (_dateArr select 1) };
private _timeStr = [daytime, "HH:MM"] call BIS_fnc_timeToString;
private _worldDisp = getText (configFile >> "CfgWorlds" >> worldName >> "description");
if (_worldDisp == "") then { _worldDisp = worldName; };

private _locs = nearestLocations [getPosATL player, ["NameCityCapital", "NameCity", "NameVillage", "NameLocal"], 2500];
private _nearStr = if (count _locs > 0) then { format ["%1, %2", text (_locs select 0), _worldDisp] } else { format ["%1 (GRID %2)", _worldDisp, mapGridPosition player] };

private _roleStr = player getVariable ["HRU_Staging_RoleName", getText (configFile >> "CfgVehicles" >> typeOf player >> "displayName")];

// Pary: [otwierajacy tag formatowania, czysty tekst do wystukania litera po literze]
private _lineSpecs = [
    ["<t size='1.14' font='PuristaSemiBold' color='#b69971'>", _opName],
    ["<t size='0.88' color='#E8DEC8'>", format ["%1.%2.%3 // %4 LOKALNEGO CZASU", _dayS, _monS, _dateArr select 0, _timeStr]],
    ["<t size='0.88' color='#CFD8DC'>", format ["REJON DZIAŁAŃ: %1", toUpper _nearStr]],
    ["<t size='0.88' color='#FFB74D'>", format ["%1 — %2 (%3)", toUpper (groupId group player), toUpper _roleStr, name player]]
];

private _completedHtmlLines = [];
private _charDelay = 0.048 * _speedMult;
private _linePause = 1.45 * _speedMult;

{
    if (isNull _disp || {isNull _ctrl}) exitWith {};
    _x params ["_openTag", "_rawText"];

    private _chars = toArray _rawText;
    private _totalChars = count _chars;

    for "_cIdx" from 1 to _totalChars do {
        if (isNull _disp || {isNull _ctrl}) exitWith {};
        private _partial = toString (_chars select [0, _cIdx]);
        private _cursor  = if (_cIdx < _totalChars) then { "_" } else { "" };
        private _curLineHtml = format ["%1%2%3</t>", _openTag, _partial, _cursor];

        private _allNow = +_completedHtmlLines;
        _allNow pushBack _curLineHtml;
        _ctrl ctrlSetStructuredText parseText ("<t align='right'>" + (_allNow joinString "<br/>") + "</t>");

        if ((_cIdx mod 3) == 1) then {
            playSound "ReadoutClick";
        };
        uiSleep _charDelay;
    };

    _completedHtmlLines pushBack (format ["%1%2</t>", _openTag, _rawText]);
    if (!isNull _ctrl) then {
        _ctrl ctrlSetStructuredText parseText ("<t align='right'>" + (_completedHtmlLines joinString "<br/>") + "</t>");
    };
    uiSleep _linePause;
} forEach _lineSpecs;

// Dluzszy czas utrzymania pelnej karty informacyjnej na ekranie przed miekkim wygaszeniem
uiSleep (9.5 * _speedMult);
"HRU_IntroLayer" cutFadeOut 2.0;
