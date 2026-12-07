/*
    HRU_main_fnc_loadOrbatFromJson
    Punkt wejscia dla przyszlego dodatku @HRU_Server (callExtension REST GET ze strony WWW grupy HRU).
    Przyjmuje tekst JSON zgodny ze schematem HashMap ORBAT, zapisuje go w missionNamespace i synchronizuje JIP.

    Przyklad wywolania na serwerze:
    [_jsonStringFromWebApi] call HRU_main_fnc_loadOrbatFromJson;
*/

params [["_jsonText", "", [""]]];

if (!isServer || {_jsonText isEqualTo ""}) exitWith { false };

private _parsed = fromJSON _jsonText;
if (isNil "_parsed" || {!(_parsed isEqualType createHashMap)}) exitWith {
    diag_log "[HRU Core] BLAD: Nie udalo sie sparsowac danych ORBAT JSON ze strony WWW.";
    false
};

missionNamespace setVariable ["HRU_WebOrbatData", _parsed, true];
["HRU_orbat_updated", []] call CBA_fnc_globalEvent;

diag_log format ["[HRU Core] Zaladowano ORBAT ze strony WWW (Rol: %1).", count (_parsed getOrDefault ["roles", []])];
true
