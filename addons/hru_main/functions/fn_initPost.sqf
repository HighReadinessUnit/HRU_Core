/*
    HRU_main_fnc_initPost
    Automatycznie naklada naszywke High Readiness Unit na ramie munduru gracza
    bez koniecznosci dolaczania do Arma 3 Units na stronie Bohemii.
*/

if (is3DEN || {!hasInterface}) exitWith {};

[] spawn {
    waitUntil { !isNull player && {alive player} };
    if (call HRU_main_fnc_isMenuScene) exitWith {};

    [player] call HRU_main_fnc_applyUnitInsignia;
    sleep 3.0;
    [player] call HRU_main_fnc_applyUnitInsignia;

    player addEventHandler ["Respawn", {
        [] spawn {
            sleep 0.6;
            [player] call HRU_main_fnc_applyUnitInsignia;
        };
    }];

    player addEventHandler ["Take", {
        params ["_unit", "_container", "_item"];
        if (_item == uniform _unit) then {
            [_unit] call HRU_main_fnc_applyUnitInsignia;
        };
    }];

    player addEventHandler ["InventoryClosed", {
        params ["_unit"];
        [_unit] call HRU_main_fnc_applyUnitInsignia;
    }];
};
