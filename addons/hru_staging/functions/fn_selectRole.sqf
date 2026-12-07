/*
    HRU_staging_fnc_selectRole
    Wybiera preset roli z listy, weryfikuje limity druzyny (oraz opcjonalna blokade SteamID64 ze strony WWW),
    naklada wyposazenie + pakiet ACE3/TFAR i rozglosza aktualizacje do reszty druzyny.
*/

params [
    ["_roleId", "", [""]],
    ["_silent", false, [false]]
];

if (_roleId isEqualTo "") exitWith {};

private _presets = call HRU_main_fnc_getPresetsData;
private _roles   = _presets getOrDefault ["roles", []];

private _roleMap = createHashMap;
{
    if ((_x getOrDefault ["roleId", ""]) == _roleId) exitWith { _roleMap = _x; };
} forEach _roles;

if (count _roleMap == 0) exitWith {};

// Weryfikacja opcjonalnej blokady SteamID64 (pod integracje ze strona WWW grupy HRU)
private _lockedUid = _roleMap getOrDefault ["lockedSteamUID", ""];
if (_lockedUid != "" && {getPlayerUID player != _lockedUid}) exitWith {
    if (!_silent) then {
        hint "Ta rola jest zarezerwowana w ORBAT na stronie grupy dla innego operatora.";
    };
};

// Weryfikacja limitu roli w druzynie
private _maxCount = _roleMap getOrDefault ["maxCount", -1];
if (_maxCount > 0) then {
    private _otherTaken = {
        _x != player && {(_x getVariable ["HRU_Staging_RoleId", ""]) == _roleId}
    } count (units group player);

    if (_otherTaken >= _maxCount) exitWith {
        if (!_silent) then {
            hint format ["Limit dla roli %1 (%2/%2) w Twojej druzynie zostal osiagniety.", _roleMap getOrDefault ["displayName", _roleId], _maxCount];
        };
        _roleMap = createHashMap;
    };
};
if (count _roleMap == 0) exitWith {};

// Nalozenie ekwipunku 1:1
private _loadout = _roleMap getOrDefault ["loadout", []];
if (count _loadout == 10) then {
    player setUnitLoadout _loadout;
    [player] call HRU_main_fnc_applyUnitInsignia;
};

// Automatyczne dostosowanie pod ACE3 Medical / Inzyniera oraz radio TFAR
[
    player,
    _roleMap getOrDefault ["aceMedic", 0],
    _roleMap getOrDefault ["aceEngineer", 0]
] call HRU_main_fnc_applyAceTfarGear;

// Jesli nowa rola nie moze niesc pakietu specjalnego (np. Operator UAV), zwolnij pakiet
if !(_roleMap getOrDefault ["canTakeTeamGadget", true]) then {
    if (player getVariable ["HRU_Staging_HasTeamGadget", false]) then {
        player setVariable ["HRU_Staging_HasTeamGadget", false, true];
    };
};

// Jesli gracz mial aktywny pakiet specjalny, dodaj go ponownie po zmianie zestawu
if (player getVariable ["HRU_Staging_HasTeamGadget", false]) then {
    player addMagazine "DemoCharge_Remote_Mag";
    player addMagazine "ClaymoreDirectionalMine_Remote_Mag";
};

player setVariable ["HRU_Staging_RoleId", _roleId, true];
player setVariable ["HRU_Staging_RoleName", _roleMap getOrDefault ["displayName", _roleId], true];

if (!_silent) then {
    playSound "Click";
};

// Synchronizacja modelu 3D i kart u wszystkich graczy w druzynie
["HRU_staging_unitUpdated", [player]] call CBA_fnc_globalEvent;
