/*
    HRU_stats_fnc_moduleInitMeta
    Odczytuje metadane operacji ustawione przez Tworce Misji w module 3DEN (HRU_Module_OperationMeta)
    i zapisuje je na serwerze pod eksport JSON (eventType, campaignName, missionType, faction).
*/

if (!isServer) exitWith {};

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];

if (!_activated || {isNull _logic}) exitWith {};

private _evType  = _logic getVariable ["EventType", "Operation"];
private _camp    = _logic getVariable ["CampaignName", ""];
private _mType   = _logic getVariable ["MissionType", "Conventional War"];
private _facName = _logic getVariable ["FactionName", ""];

missionNamespace setVariable ["HRU_Stats_Meta_EventType", _evType, true];
missionNamespace setVariable ["HRU_Stats_Meta_CampaignName", _camp, true];
missionNamespace setVariable ["HRU_Stats_Meta_MissionType", _mType, true];
missionNamespace setVariable ["HRU_Stats_Meta_Faction", _facName, true];
