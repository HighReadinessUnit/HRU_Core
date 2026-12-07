/*
    HRU_stats_fnc_serverTriggerEndex
    Wywoluje zakonczenie operacji z poziomu Admina (HRUTAB -> ENDEX):
    otwiera u wszystkich graczy ekran osobistych statystyk i oceny 1-5 gwiazdek oraz eksportuje JSON.
*/

if (!isServer) exitWith {};

["HRU_stats_openEndexUI", []] call CBA_fnc_globalEvent;

[] spawn {
    sleep 2;
    [true] call HRU_stats_fnc_serverExportJson;
};
