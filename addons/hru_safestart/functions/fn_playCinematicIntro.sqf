/*
    HRU_safestart_fnc_playCinematicIntro
    Wyswietla klimatyczny wojskowy napis maszynopisowy w prawym dolnym rogu po rozpoczeciu operacji.
*/

if (!hasInterface || {isNull player}) exitWith {};

disableSerialization;
"HRU_IntroLayer" cutRsc ["HRU_CinematicIntroOverlay", "PLAIN", 0.3, true];
uiSleep 0.1;

private _disp = uiNamespace getVariable ["HRU_IntroHudDisp", displayNull];
if (isNull _disp) exitWith {};
private _ctrl = _disp displayCtrl 84510;
if (isNull _ctrl) exitWith {};

private _opName = if (briefingName != "") then { toUpper briefingName } else { toUpper missionName };
private _dateArr = date;
private _timeStr = [daytime, "HH:MM"] call BIS_fnc_timeToString;
private _worldDisp = getText (configFile >> "CfgWorlds" >> worldName >> "description");
if (_worldDisp == "") then { _worldDisp = worldName; };

private _locs = nearestLocations [getPosATL player, ["NameCityCapital", "NameCity", "NameVillage", "NameLocal"], 2500];
private _nearStr = if (count _locs > 0) then { format ["%1, %2", text (_locs select 0), _worldDisp] } else { format ["%1 (Grid %2)", _worldDisp, mapGridPosition player] };

private _roleStr = player getVariable ["HRU_Staging_RoleName", getText (configFile >> "CfgVehicles" >> typeOf player >> "displayName")];
private _lines = [
    format ["<t size='1.12' font='PuristaSemiBold' color='#b69971'>%1</t>", _opName],
    format ["<t size='0.88' color='#E8DEC8'>%1.%2.%3 // %4 LOKALNEGO CZASU</t>", _dateArr select 2, _dateArr select 1, _dateArr select 0, _timeStr],
    format ["<t size='0.88' color='#CFD8DC'>REJON DZIAŁAŃ: %1</t>", toUpper _nearStr],
    format ["<t size='0.88' color='#FFB74D'>%1 — %2 (%3)</t>", toUpper (groupId group player), toUpper _roleStr, name player]
];

private _accum = "";
{
    _accum = if (_forEachIndex == 0) then { _x } else { _accum + "<br/>" + _x };
    _ctrl ctrlSetStructuredText parseText ("<t align='right'>" + _accum + "</t>");
    playSound "ReadoutClick";
    uiSleep 0.85;
} forEach _lines;

uiSleep 6.5;
"HRU_IntroLayer" cutFadeOut 1.5;
