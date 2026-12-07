/*
    HRU_qol_fnc_sendTacticalPing
    Wskazuje palcem orientacyjny rejon na srodku ekranu (Shift + T) dla sojusznikow w promieniu 45m:
    - Naturalny rozrzut katowy na dystansie (w stylu ACE3)
    - Priorytet koloru:
      1. Atrybut ustawiony na Grupie w Edytorze 3DEN (HRU_Group_PingColor)
      2. Ustawienie w Addon Options (HRU_qol_pingColorOverride, jesli inne niz AUTO)
      3. Automatyczny kolor wg Buddy Teamu (RED/GREEN/BLUE/YELLOW) lub nazwy druzyny!
*/

if (!hasInterface || {isNull player} || {!alive player}) exitWith {};

private _lastPing = missionNamespace getVariable ["HRU_QOL_LastPingTime", -10];
if ((diag_tickTime - _lastPing) < 1.3) exitWith {};
missionNamespace setVariable ["HRU_QOL_LastPingTime", diag_tickTime];

private _beg = eyePos player;
private _dirVec = vectorNormalized ((AGLToASL (positionCameraToWorld [0, 0, 500])) vectorDiff _beg);
private _end = _beg vectorAdd (_dirVec vectorMultiply 500);

private _hits = lineIntersectsSurfaces [_beg, _end, player, vehicle player, true, 1, "GEOM", "FIRE"];
private _targetASL = if (count _hits > 0) then {
    (_hits select 0) select 0
} else {
    AGLToASL (positionCameraToWorld [0, 0, 180])
};

private _dist = _beg vectorDistance _targetASL;
private _spread = ((_dist - 12) max 0) * 0.036;
if (_spread > 0) then {
    _targetASL = _targetASL vectorAdd [
        (random (_spread * 2)) - _spread,
        (random (_spread * 2)) - _spread,
        ((random (_spread * 1.2)) - (_spread * 0.6))
    ];
};
_targetASL = _targetASL vectorDiff (_dirVec vectorMultiply 0.25);

private _grp = group player;
private _grpName = groupId _grp;

// 1. Sprawdzenie koloru przypisanego do Grupy w Edytorze 3DEN (1..7)
private _edenColorIdx = _grp getVariable ["HRU_Group_PingColor", 0];
private _overrideMode = missionNamespace getVariable ["HRU_qol_pingColorOverride", "AUTO"];

private _pingRGB = [];

if (_edenColorIdx > 0) then {
    _pingRGB = switch (_edenColorIdx) do {
        case 1: { [0.714, 0.600, 0.443] };
        case 2: { [0.42, 0.88, 0.48] };
        case 3: { [0.36, 0.72, 0.98] };
        case 4: { [0.95, 0.34, 0.30] };
        case 5: { [0.98, 0.85, 0.30] };
        case 6: { [0.96, 0.58, 0.24] };
        case 7: { [0.78, 0.52, 0.94] };
        default { [] };
    };
};

// 2. Sprawdzenie ewentualnego wymuszenia w Addon Options
if (count _pingRGB == 0 && {_overrideMode != "AUTO"}) then {
    _pingRGB = switch (_overrideMode) do {
        case "CREAM":  { [0.714, 0.600, 0.443] };
        case "GREEN":  { [0.42, 0.88, 0.48] };
        case "BLUE":   { [0.36, 0.72, 0.98] };
        case "RED":    { [0.95, 0.34, 0.30] };
        case "YELLOW": { [0.98, 0.85, 0.30] };
        case "ORANGE": { [0.96, 0.58, 0.24] };
        case "PURPLE": { [0.78, 0.52, 0.94] };
        default        { [] };
    };
};

// 3. Automatyczny dobor wg Buddy Teamu lub nazwy druzyny
if (count _pingRGB == 0) then {
    private _teamCode = assignedTeam player;
    _pingRGB = switch (_teamCode) do {
        case "RED":    { [0.95, 0.34, 0.30] };
        case "GREEN":  { [0.42, 0.88, 0.48] };
        case "BLUE":   { [0.36, 0.72, 0.98] };
        case "YELLOW": { [0.98, 0.85, 0.30] };
        default {
            private _up = toUpper _grpName;
            if ((_up find "BRAVO") >= 0 || {(_up find "1-2") >= 0} || {(_up find "2-2") >= 0}) exitWith { [0.38, 0.72, 0.96] };
            if ((_up find "CHARLIE") >= 0 || {(_up find "1-3") >= 0} || {(_up find "2-3") >= 0}) exitWith { [0.45, 0.86, 0.52] };
            if ((_up find "DELTA") >= 0 || {(_up find "1-4") >= 0}) exitWith { [0.94, 0.42, 0.36] };
            if ((_up find "HQ") >= 0 || {(_up find "COMMAND") >= 0} || {(_up find "ECHO") >= 0}) exitWith { [0.96, 0.78, 0.30] };
            if ((_up find "ALPHA") >= 0 || {(_up find "1-1") >= 0}) exitWith { [0.714, 0.600, 0.443] };
            private _palette = [
                [0.714, 0.600, 0.443],
                [0.38, 0.72, 0.96],
                [0.45, 0.86, 0.52],
                [0.95, 0.62, 0.28],
                [0.78, 0.52, 0.94],
                [0.36, 0.88, 0.82]
            ];
            private _sum = 0;
            { _sum = _sum + _x; } forEach (toArray _up);
            _palette select (_sum mod (count _palette))
        };
    };
};

if (vehicle player == player && {isClass (configFile >> "CfgGesturesMale" >> "States" >> "ace_gestures_point")}) then {
    player playActionNow "ace_gestures_point";
};

missionNamespace setVariable ["HRU_Stats_PingsPlaced", (missionNamespace getVariable ["HRU_Stats_PingsPlaced", 0]) + 1];
["HRU_qol_tacticalPing", [player, _targetASL, name player, _grpName, _pingRGB]] call CBA_fnc_globalEvent;
