/*
    HRU_ctab_fnc_isAdminUser
    Sprawdza, czy biezacy gracz posiada uprawnienia do zakladki Admin w HRUTAB:
    - Host lokalny / Serwer
    - Zalogowany Admin serwera dedykowanego (#kick)
    - Przypisany Zeus (Curator)
    - SteamID64 wpisany na biala liste w CBA Settings (HRU_ctab_adminUIDs)
*/

if (isServer && hasInterface) exitWith { true };
if (serverCommandAvailable "#kick") exitWith { true };
if (!isNull (getAssignedCuratorLogic player)) exitWith { true };

private _uidListRaw = missionNamespace getVariable ["HRU_ctab_adminUIDs", ""];
private _uids = (_uidListRaw splitString ",; ") apply { trim _x } select { _x != "" };

(getPlayerUID player) in _uids
