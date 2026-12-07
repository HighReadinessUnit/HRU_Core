/*
    HRU_stats_fnc_serverReceiveRating
    Odbiera ocene operacji (1-5 gwiazdek + tagi + komentarz) od gracza na ENDEX i dopisuje do raportu JSON.
*/

if (!isServer) exitWith {};

params [
    ["_uid", "", [""]],
    ["_playerName", "", [""]],
    ["_stars", 5, [0]],
    ["_tags", [], [[]]],
    ["_comment", "", [""]]
];

private _ratings = missionNamespace getVariable ["HRU_Stats_Ratings", []];
_ratings pushBack (createHashMapFromArray [
    ["steamId", _uid],
    ["name", _playerName],
    ["stars", _stars],
    ["tags", _tags],
    ["comment", _comment]
]);
missionNamespace setVariable ["HRU_Stats_Ratings", _ratings];

[true] call HRU_stats_fnc_serverExportJson;
