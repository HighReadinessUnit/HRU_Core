/*
    HRU_menu_fnc_menuWatchdog
    Niezalezny "straznik" Menu Glownego dzialajacy w uiNamespace.
    Wykrywa otwarcie RscDisplayMain (IDD 0) i uruchamia pokaz slajdow + logo HRU,
    nawet jesli inny mod (np. Antistasi / USAF) nadpisal onLoad Menu Glownego i hook CBA nie zadzialal.
*/

if (!hasInterface) exitWith {};
if ((diag_tickTime - (uiNamespace getVariable ["HRU_MenuWatchdog_Beat", -100])) < 4) exitWith {};
uiNamespace setVariable ["HRU_MenuWatchdog_Beat", diag_tickTime];

[] spawn {
    disableSerialization;
    while {true} do {
        uiNamespace setVariable ["HRU_MenuWatchdog_Beat", diag_tickTime];
        private _d = findDisplay 0;
        if (!isNull _d && {!(_d getVariable ["HRU_MenuSlideshow", false])}) then {
            [_d] spawn (uiNamespace getVariable ["HRU_menu_fnc_onMainMenuLoad", {}]);
        };
        uiSleep 1;
    };
};
