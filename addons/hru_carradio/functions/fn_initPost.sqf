/*
    HRU_carradio_fnc_initPost
    Rejestruje drzewo ACE3 Self-Interaction w pojazdach ("Radio samochodowe") oraz lekka petle CBA PFH
    zarzadzajaca przelaczaniem dzwieku czystego (wewnatrz) i stlumionego filtrem LPF (na zewnatrz pojazdu).
*/

// Event natychmiastowego przelaczenia stanu radia na pojezdzie u wszystkich klientow w poblizu
["HRU_carradio_stateChanged", {
    params [["_veh", objNull, [objNull]]];
    if (!hasInterface || {isNull _veh}) exitWith {};

    private _activeList = missionNamespace getVariable ["HRU_CarRadio_ActiveVehicles", []];
    if (_veh getVariable ["HRU_Radio_On", false]) then {
        _activeList pushBackUnique _veh;
    } else {
        private _oldHelper = _veh getVariable ["HRU_Radio_LocalHelper", objNull];
        if (!isNull _oldHelper) then { deleteVehicle _oldHelper; };
        _veh setVariable ["HRU_Radio_LocalHelper", objNull];
        _veh setVariable ["HRU_Radio_LocalMode", ""];
        _activeList = _activeList - [_veh, objNull];
    };
    missionNamespace setVariable ["HRU_CarRadio_ActiveVehicles", _activeList];

    [_veh] call HRU_carradio_fnc_updateClientAudio;
}] call CBA_fnc_addEventHandler;

if (!hasInterface) exitWith {};

// 1. Integracja z ACE3 Self-Interaction dla wszystkich pojazdow ladowych i smiglowcow
if (!isNil "ace_interact_menu_fnc_createAction") then {
    private _condInVeh = {
        (missionNamespace getVariable ["HRU_carradio_enabled", true]) &&
        {vehicle _player != _player} &&
        {(driver (vehicle _player) == _player) || {(vehicle _player) getCargoIndex _player in [-1, 0]}}
    };

    private _rootAct = [
        "HRU_CarRadio_Root",
        "Radio samochodowe",
        "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\radio_ca.paa",
        {},
        _condInVeh
    ] call ace_interact_menu_fnc_createAction;

    private _toggleAct = [
        "HRU_CarRadio_Toggle",
        "Wlacz / Wylacz radio",
        "",
        { [vehicle _player] call HRU_carradio_fnc_toggleRadio; },
        { true }
    ] call ace_interact_menu_fnc_createAction;

    private _nextAct = [
        "HRU_CarRadio_Next",
        "Nastepna stacja / utwor",
        "",
        { [vehicle _player, 1] call HRU_carradio_fnc_switchTrack; },
        { (vehicle _player) getVariable ["HRU_Radio_On", false] }
    ] call ace_interact_menu_fnc_createAction;

    ["LandVehicle", 1, ["ACE_SelfActions"], _rootAct, true] call ace_interact_menu_fnc_addActionToClass;
    ["LandVehicle", 1, ["ACE_SelfActions", "HRU_CarRadio_Root"], _toggleAct, true] call ace_interact_menu_fnc_addActionToClass;
    ["LandVehicle", 1, ["ACE_SelfActions", "HRU_CarRadio_Root"], _nextAct, true] call ace_interact_menu_fnc_addActionToClass;

    ["Helicopter", 1, ["ACE_SelfActions"], _rootAct, true] call ace_interact_menu_fnc_addActionToClass;
    ["Helicopter", 1, ["ACE_SelfActions", "HRU_CarRadio_Root"], _toggleAct, true] call ace_interact_menu_fnc_addActionToClass;
    ["Helicopter", 1, ["ACE_SelfActions", "HRU_CarRadio_Root"], _nextAct, true] call ace_interact_menu_fnc_addActionToClass;
} else {
    // Fallback na addAction wylacznie wtedy, gdy ACE3 nie jest zaladowany podczas szybkich testow
    [] spawn {
        waitUntil { !isNull player };
        player addEventHandler ["GetInMan", {
            params ["_unit", "_role", "_veh"];
            if (_veh getVariable ["HRU_Radio_FallbackAdded", false]) exitWith {};
            _veh setVariable ["HRU_Radio_FallbackAdded", true];
            _veh addAction [
                "<t color='#b69971'>[HRU Radio] Wlacz / Wylacz muzyke</t>",
                { params ["_target"]; [_target] call HRU_carradio_fnc_toggleRadio; },
                nil, 1.5, false, true, "",
                "(missionNamespace getVariable ['HRU_carradio_enabled', true]) && {_this in _target}"
            ];
        }];
    };
};

// 2. Lekki Per-Frame Handler (co 0.25s) wykrywajacy wejscie/wyjscie z auta, otwarcie wlazu i zapetlenie utworu
[{
    if (isNull player) exitWith {};
    private _activeList = missionNamespace getVariable ["HRU_CarRadio_ActiveVehicles", []];
    if (count _activeList == 0) exitWith {};

    {
        if (!isNull _x) then {
            [_x] call HRU_carradio_fnc_updateClientAudio;
        };
    } forEach (+_activeList);
}, 0.25, []] call CBA_fnc_addPerFrameHandler;
