/*
    HRU_staging_fnc_openArsenalFromStaging
    Otwiera ACE Arsenal ze Stagingu z obsluga 3 metod konfiguracji przez Mission Makera:
    1. WIZUALNA (Zalecana): zsynchronizuj [F5] w 3DEN dowolna skrzynke z ustawionym ACE Arsenal (Atrybuty -> ACE Arsenal) do modulu HRU_Module_Staging!
    2. WKLEJENIE EXPORTU: wklej wynik przycisku Export z ACE Arsenal (tablice ["klasa1","klasa2"]) lub liste po przecinku w ArsenalWhitelist / ArsenalBlacklist.
    3. DOMYSLNIE: pelny ACE Arsenal (lub Vanilla Arsenal gdy testowane bez ACE3).
*/

if !(missionNamespace getVariable ["HRU_staging_allowArsenal", true]) exitWith {};

missionNamespace setVariable ["HRU_Staging_ReopeningArsenal", true];
closeDialog 0;

private _srcBox   = missionNamespace getVariable ["HRU_Staging_ArsenalSourceBox", objNull];
private _whiteStr = missionNamespace getVariable ["HRU_Staging_ActiveWhitelist", ""];
private _blackStr = missionNamespace getVariable ["HRU_Staging_ActiveBlacklist", ""];

// Dynamiczne wyszukanie modulu HRU_Module_Staging i zsynchronizowanej skrzynki ACE Arsenal w momencie klikniecia
// (dziala nawet jesli ACE3 skonczyl inicjalizowac skrzynke po starcie misji lub Staging zostal otwarty recznie!)
if (isNull _srcBox || {isNil {_srcBox getVariable "ace_arsenal_virtualItems"}}) then {
    private _mods = missionNamespace getVariable ["HRU_Staging_Modules", []];
    private _mod = objNull;
    {
        if ({group _x == group player} count (synchronizedObjects _x) > 0) exitWith { _mod = _x; };
    } forEach _mods;
    if (isNull _mod && {count _mods > 0}) then { _mod = _mods select 0; };
    if (!isNull _mod) then {
        if (_whiteStr == "") then { _whiteStr = _mod getVariable ["ArsenalWhitelist", ""]; };
        if (_blackStr == "") then { _blackStr = _mod getVariable ["ArsenalBlacklist", ""]; };
        {
            if (!isNull _x && {!isNil {_x getVariable "ace_arsenal_virtualItems"}}) exitWith { _srcBox = _x; };
        } forEach (synchronizedObjects _mod);
    };
};

private _whiteArr = ((_whiteStr splitString ",; []""'") apply { _x call CBA_fnc_trim }) select { _x != "" };
private _blackArr = ((_blackStr splitString ",; []""'") apply { _x call CBA_fnc_trim }) select { _x != "" };

if (!isNil "ace_arsenal_fnc_openBox") then {
    if (!isNull _srcBox && {!isNil {_srcBox getVariable "ace_arsenal_virtualItems"}}) then {
        // Metoda 1: Bezposrednie uzycie zsynchronizowanej skrzynki z wizualnym ACE Arsenal z 3DEN!
        [_srcBox, player, false] call ace_arsenal_fnc_openBox;
    } else {
        if (count _whiteArr > 0 && {!isNil "ace_arsenal_fnc_initBox"}) then {
            [player, _whiteArr, false] call ace_arsenal_fnc_initBox;
            [player, player, false] call ace_arsenal_fnc_openBox;
        } else {
            if (count _blackArr > 0 && {!isNil "ace_arsenal_fnc_initBox"} && {!isNil "ace_arsenal_fnc_removeVirtualItems"}) then {
                [player, true, false] call ace_arsenal_fnc_initBox;
                [player, _blackArr, false] call ace_arsenal_fnc_removeVirtualItems;
                [player, player, false] call ace_arsenal_fnc_openBox;
            } else {
                [player, player, true] call ace_arsenal_fnc_openBox;
            };
        };
    };
} else {
    // Fallback na Vanilla Arsenal (gdy testowane bez ACE3)
    ["Open", true] spawn BIS_fnc_arsenal;
    [] spawn {
        waitUntil { !isNull (uiNamespace getVariable ["RSCDisplayArsenal", displayNull]) };
        waitUntil { isNull (uiNamespace getVariable ["RSCDisplayArsenal", displayNull]) };
        if (missionNamespace getVariable ["HRU_Staging_ReopeningArsenal", false]) then {
            missionNamespace setVariable ["HRU_Staging_ReopeningArsenal", false];
            ["HRU_staging_unitUpdated", [player]] call CBA_fnc_globalEvent;
            private _savedArgs = missionNamespace getVariable ["HRU_Staging_LastArgs", []];
            _savedArgs call HRU_staging_fnc_openStaging;
        };
    };
};
