/*
    HRU_stats_fnc_serverExportJson
    Kompiluje kompletny raport operacji w formacie JSON Schema v3 (100% gotowy pod baze danych WWW i UPSERT po operationId):
    - Metadane: schemaVersion=3, operationId, hitboxLabels, platform, eventType, campaignName, missionType, faction, slotsOffered
    - Telemetria graczy: pelny pakiet bojowy, pojazdy (8 kategorii), logistyka ACE3, medycyna, social (closestBuddy), TFAR i For Fun
*/

if (!isServer) exitWith {};
params [["_isFinalEndex", false, [false]]];

private _recordsMap = missionNamespace getVariable ["HRU_Stats_PlayerRecords", createHashMap];
private _pairsMap   = missionNamespace getVariable ["HRU_Stats_BuddyPairs", createHashMap];
private _uidNames   = missionNamespace getVariable ["HRU_Stats_UidNames", createHashMap];

private _playersArr = [];
{
    private _uid = _x;
    private _rec = _y;

    // Wyznacz closestBuddy (sojusznik z najdluzszym wspolnym czasem <= 25m)
    private _bestUid = "";
    private _bestSec = 0;
    private _myBuds = _pairsMap getOrDefault [_uid, createHashMap];
    {
        if (_y > _bestSec) then {
            _bestSec = _y;
            _bestUid = _x;
        };
    } forEach _myBuds;

    private _bestName = if (_bestUid != "") then { _uidNames getOrDefault [_bestUid, _bestUid] } else { "" };
    _rec set ["closestBuddy", createHashMapFromArray [
        ["steamId", _bestUid],
        ["name", _bestName],
        ["timeTogetherSec", _bestSec]
    ]];

    _playersArr pushBack _rec;
} forEach _recordsMap;

private _hour = date select 3;
private _dayPhase = if (_hour >= 5 && _hour < 8) then { "Dawn" } else {
    if (_hour >= 8 && _hour < 18) then { "Day" } else {
        if (_hour >= 18 && _hour < 21) then { "Dusk" } else { "Night" }
    }
};

private _factionName = missionNamespace getVariable ["HRU_Stats_Meta_Faction", ""];
if (_factionName == "") then {
    private _sampleUnit = (allPlayers select {!(_x isKindOf "HeadlessClient_F")}) param [0, objNull];
    if (isNull _sampleUnit) then { _sampleUnit = playableUnits param [0, objNull]; };
    if (!isNull _sampleUnit) then {
        private _facCls = faction _sampleUnit;
        _factionName = getText (configFile >> "CfgFactionClasses" >> _facCls >> "displayName");
        if (_factionName == "") then { _factionName = _facCls; };
    };
    if (_factionName == "") then { _factionName = "HRU"; };
};

private _slotsOffered = missionNamespace getVariable ["HRU_Stats_SlotsOffered", (count playableUnits) max (count _playersArr) max 1];

private _report = createHashMapFromArray [
    ["schemaVersion", 3],
    ["operationId", missionNamespace getVariable ["HRU_Stats_OperationId", format ["op_%1", missionName]]],
    ["platform", "Arma 3"],
    ["isFinalEndex", _isFinalEndex],
    ["eventType", missionNamespace getVariable ["HRU_Stats_Meta_EventType", "Operation"]],
    ["campaignName", missionNamespace getVariable ["HRU_Stats_Meta_CampaignName", ""]],
    ["missionType", missionNamespace getVariable ["HRU_Stats_Meta_MissionType", "Conventional War"]],
    ["faction", _factionName],
    ["slotsOffered", _slotsOffered],
    ["hitboxLabels", ["head", "chest", "abdomen", "arms", "legs", "other"]],
    ["missionName", missionName],
    ["briefingName", briefingName],
    ["worldName", worldName],
    ["durationSec", round CBA_missionTime],
    ["dayPhase", _dayPhase],
    ["utcStart", missionNamespace getVariable ["HRU_Stats_SessionStartDate", []]],
    ["players", _playersArr],
    ["ratings", missionNamespace getVariable ["HRU_Stats_Ratings", []]]
];

private _jsonText = toJSON _report;

// 1. Trwaly zapis w profilu serwera (ostatnie 50 operacji)
private _history = profileNamespace getVariable ["HRU_SavedOperationsHistory", []];
if (_isFinalEndex) then {
    missionNamespace setVariable ["HRU_Stats_FinalExported", true];
    _history pushBack _report;
    if (count _history > 50) then { _history deleteRange [0, (count _history) - 50]; };
    profileNamespace setVariable ["HRU_SavedOperationsHistory", _history];
    saveProfileNamespace;
};

// 2. Bezpieczny zapis w kawalkach po 400 znakow do logu .rpt (omija limit 1023 znakow linii diag_log w Arma 3 — dziala nawet dla 50 graczy!)
diag_log "[HRU_STATS_CHUNK_START]";
private _jLen = count _jsonText;
for "_ci" from 0 to (_jLen - 1) step 400 do {
    diag_log format ["[HRU_STATS_CHUNK]%1[/HRU_STATS_CHUNK]", _jsonText select [_ci, 400]];
};
diag_log "[HRU_STATS_CHUNK_END]";

// 3. Automatyczny mostek HTTP REST pod przyszly dodatek @HRU_Server (hru_web_x64.dll)
if (_isFinalEndex) then {
    "hru_web" callExtension ["POST_STATS", [_jsonText]];
};
