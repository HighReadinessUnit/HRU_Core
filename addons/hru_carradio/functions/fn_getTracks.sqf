/*
    HRU_carradio_fnc_getTracks
    Zwraca liste dostepnych utworow radia samochodowego z CfgHRUCarRadioTracks (lub nadpisanych w description.ext misji).
*/

private _tracks = [];

private _fncReadCfg = {
    params ["_root"];
    if (!isClass _root) exitWith {};
    {
        private _m = createHashMap;
        _m set ["id", configName _x];
        _m set ["title", getText (_x >> "title")];
        _m set ["soundClean", getText (_x >> "soundClean")];
        _m set ["soundMuffled", getText (_x >> "soundMuffled")];
        _m set ["duration", (getNumber (_x >> "duration")) max 1.0];
        _tracks pushBack _m;
    } forEach ("true" configClasses _root);
};

[configFile >> "CfgHRUCarRadioTracks"] call _fncReadCfg;
[missionConfigFile >> "CfgHRUCarRadioTracks"] call _fncReadCfg;

_tracks
