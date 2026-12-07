/*
    HRU_stats_fnc_clientReceiveAllStats
    Odbiera na kliencie Admina liste statystyk wszystkich graczy i zasila wyszukiwarke / liste w oknie ENDEX.
*/

if (!hasInterface) exitWith {};
params [["_allPlayers", [], [[]]]];

missionNamespace setVariable ["HRU_Stats_AdminAllPlayers", _allPlayers];

if (!isNull (uiNamespace getVariable ["HRU_EndexDisplay", displayNull])) then {
    call HRU_stats_fnc_filterAdminStats;
};
