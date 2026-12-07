/*
    HRU_stats_fnc_serverSendAllStatsToAdmin
    Na zadanie Admina (HRUSTAFF -> Podglad Statystyk lub otwarcie ENDEX) wysyla gotowa tablice rekordow
    wszystkich zaliczonych graczy (z wyliczonym closestBuddy) wylacznie do tego Admina (zero obciazenia w tle!).
*/

if (!isServer) exitWith {};
params [["_requester", objNull, [objNull]]];
if (isNull _requester) exitWith {};

// Popros aktywnych klientow o blyskawiczna synchronizacje tylko jesli to tryb LIVE (nie blokuje!)
["HRU_stats_syncNow", []] call CBA_fnc_globalEvent;

[_requester] spawn {
    params ["_req"];
    sleep 0.35;
    if (isNull _req) exitWith {};

    private _recordsMap = missionNamespace getVariable ["HRU_Stats_PlayerRecords", createHashMap];
    private _pairsMap   = missionNamespace getVariable ["HRU_Stats_BuddyPairs", createHashMap];
    private _uidNames   = missionNamespace getVariable ["HRU_Stats_UidNames", createHashMap];

    private _allList = [];
    {
        private _uid = _x;
        private _rec = +_y;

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

        // Sortowanie alfabetyczne po nicku
        _allList pushBack [toLower (_rec getOrDefault ["name", "zzz"]), _rec];
    } forEach _recordsMap;

    _allList sort true;
    private _sorted = _allList apply { _x select 1 };

    [_sorted] remoteExecCall ["HRU_stats_fnc_clientReceiveAllStats", _req];
};
