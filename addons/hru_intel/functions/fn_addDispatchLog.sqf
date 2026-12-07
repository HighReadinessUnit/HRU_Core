/*
    HRU_intel_fnc_addDispatchLog
    Dopisuje lokalnie komunikat do zakladki "Dispatch journal" na mapie gracza oraz opcjonalnie odtwarza subtelne powiadomienie.
*/

params [
    ["_message", "", [""]],
    ["_silent", false, [false]]
];

if (!hasInterface || {_message isEqualTo ""} || {isNull player}) exitWith {};

if !(player diarySubjectExists "hru_dispatch_journal") then {
    player createDiarySubject ["hru_dispatch_journal", "Dispatch journal"];
};

private _timeStr = [daytime, "HH:MM:SS"] call BIS_fnc_timeToString;
player createDiaryRecord [
    "hru_dispatch_journal",
    [
        format ["[%1] Meldunek", _timeStr],
        format ["<font color='#b69971'>[%1]</font> %2", _timeStr, _message]
    ]
];

if (!_silent) then {
    playSound "FD_Start_F";
    systemChat format ["[DISPATCH %1] %2", _timeStr, _message];
};
