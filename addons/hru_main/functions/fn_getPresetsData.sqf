/*
    HRU_main_fnc_getPresetsData
    Zwraca ujednolicona strukture HashMap z presetami rol, pakietem misji i pojazdami druzyn.
    Priorytet zrodel danych:
      1. Dane zaladowane ze strony WWW grupy (HRU_WebOrbatData w missionNamespace)
      2. Konfiguracja misji (missionConfigFile >> "CfgHRUPresets")
      3. Domyslna konfiguracja moda (configFile >> "CfgHRUPresets")
*/

private _webData = missionNamespace getVariable ["HRU_WebOrbatData", createHashMap];
if (count _webData > 0) exitWith { _webData };

private _cfgRoot = configFile >> "CfgHRUPresets";
if (isClass (missionConfigFile >> "CfgHRUPresets")) then {
    _cfgRoot = missionConfigFile >> "CfgHRUPresets";
};

private _result = createHashMap;
_result set ["missionPackageTitle", getText (_cfgRoot >> "missionPackageTitle")];
_result set ["missionPackagePerks", getArray (_cfgRoot >> "missionPackagePerks")];
_result set ["teamGadgetTitle", getText (_cfgRoot >> "teamGadgetTitle")];
_result set ["teamGadgetTooltip", getText (_cfgRoot >> "teamGadgetTooltip")];

// Parsowanie druzyn i przypisanych pojazdow
private _squads = [];
{
    private _sqMap = createHashMap;
    _sqMap set ["squadId", configName _x];
    _sqMap set ["callsign", getText (_x >> "callsign")];
    _sqMap set ["vehicleClass", getText (_x >> "vehicleClass")];
    _sqMap set ["vehicleSkin", getText (_x >> "vehicleSkin")];
    _sqMap set ["srFreq", getText (_x >> "srFreq")];
    _sqMap set ["lrFreq", getText (_x >> "lrFreq")];
    _sqMap set ["vehicleCargo", getArray (_x >> "vehicleCargo")];
    _squads pushBack _sqMap;
} forEach ("true" configClasses (_cfgRoot >> "DefaultSquads"));
_result set ["squads", _squads];

// Parsowanie rol (LIMITED oraz UNLIMITED)
private _roles = [];
{
    private _roleMap = createHashMap;
    _roleMap set ["roleId", configName _x];
    _roleMap set ["displayName", getText (_x >> "displayName")];
    _roleMap set ["category", toUpper (getText (_x >> "category"))];
    _roleMap set ["maxCount", getNumber (_x >> "maxCount")];
    _roleMap set ["aceMedic", getNumber (_x >> "aceMedic")];
    _roleMap set ["aceEngineer", getNumber (_x >> "aceEngineer")];
    _roleMap set ["canTakeTeamGadget", (getNumber (_x >> "canTakeTeamGadget")) > 0];
    _roleMap set ["lockedSteamUID", getText (_x >> "lockedSteamUID")];
    _roleMap set ["loadout", getArray (_x >> "loadout")];
    _roles pushBack _roleMap;
} forEach ("true" configClasses (_cfgRoot >> "Roles"));
_result set ["roles", _roles];

_result
