/*
    HRU_stats_fnc_serverReceiveStats
    Scala nadeslane statystyki klienta (Schema v3) z polami autorytatywnymi liczonymi po stronie serwera
    (killsInf, killsVeh, killsByCategory, longestKillM, vehDamaged, vehMobilityKills, friendlyVehLostAsDriver,
    deaths, timeNearLeaderSec, soloWolfSec).
*/

if (!isServer) exitWith {};

params [["_clientMap", createHashMap]];
private _uid = _clientMap getOrDefault ["steamId", ""];
if (_uid == "") exitWith {};

private _existing = [_uid] call HRU_stats_fnc_getServerRec;

// Zachowaj pola autorytatywne serwera przed nadpisaniem przez pakiet klienta
private _serverKeys = [
    "killsInf", "killsVeh", "killsByCategory", "longestKillM",
    "vehDamaged", "vehMobilityKills", "friendlyVehLostAsDriver",
    "deaths", "timeNearLeaderSec", "soloWolfSec"
];
private _saved = createHashMap;
{
    if (_x in _existing) then { _saved set [_x, _existing get _x]; };
} forEach _serverKeys;

{
    _existing set [_x, _y];
} forEach _clientMap;

// Przywroc pola serwerowe (z wartosciami domyslnymi 0, zeby kazdy gracz mial pelny schemat JSON)
_existing set ["killsInf", _saved getOrDefault ["killsInf", 0]];
_existing set ["killsVeh", _saved getOrDefault ["killsVeh", 0]];
_existing set ["killsByCategory", _saved getOrDefault ["killsByCategory", createHashMapFromArray [
    ["cars", 0], ["apc_ifv", 0], ["tanks", 0], ["helicopters", 0],
    ["planes", 0], ["drones", 0], ["boats", 0], ["statics", 0]
]]];
_existing set ["longestKillM", _saved getOrDefault ["longestKillM", 0]];
_existing set ["vehDamaged", _saved getOrDefault ["vehDamaged", 0]];
_existing set ["vehMobilityKills", _saved getOrDefault ["vehMobilityKills", 0]];
_existing set ["friendlyVehLostAsDriver", _saved getOrDefault ["friendlyVehLostAsDriver", 0]];
_existing set ["deaths", _saved getOrDefault ["deaths", 0]];
_existing set ["timeNearLeaderSec", _saved getOrDefault ["timeNearLeaderSec", 0]];
_existing set ["soloWolfSec", _saved getOrDefault ["soloWolfSec", 0]];

private _shots = _existing getOrDefault ["shots", 0];
private _hits  = _existing getOrDefault ["hits", 0];
private _acc   = if (_shots > 0) then { parseNumber (((_hits / _shots) * 100) toFixed 1) } else { 0 };
_existing set ["accuracyPct", _acc];

private _records = missionNamespace getVariable ["HRU_Stats_PlayerRecords", createHashMap];
_records set [_uid, _existing];
missionNamespace setVariable ["HRU_Stats_PlayerRecords", _records];
