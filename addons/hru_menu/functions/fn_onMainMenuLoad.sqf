/*
    HRU_menu_fnc_onMainMenuLoad
    Menu Glowne: herb High Readiness Unit na gorze + losowy pokaz slajdow 21 zdjec grupy
    (przenikanie 1.5 s co 12 s). Wywolywane z hooka CBA oraz ze straznika HRU_menu_fnc_menuWatchdog.
*/

disableSerialization;
params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
if (_display getVariable ["HRU_MenuSlideshow", false]) exitWith {};
_display setVariable ["HRU_MenuSlideshow", true];

private _fncPick = uiNamespace getVariable ["HRU_menu_fnc_pickRandomMedia", {""}];

private _ctrlBack  = _display displayCtrl 84901;
private _ctrlFront = _display displayCtrl 84902;

// Jesli inny mod nadpisal controlsBackground RscDisplayMain, tworzymy warstwy dynamicznie
if (isNull _ctrlBack) then {
    _ctrlBack = _display ctrlCreate ["RscPicture", 84901];
    _ctrlBack ctrlSetPosition [safezoneXAbs, safezoneY, safezoneWAbs, safezoneH];
    _ctrlBack ctrlCommit 0;
};
if (isNull _ctrlFront) then {
    _ctrlFront = _display ctrlCreate ["RscPicture", 84902];
    _ctrlFront ctrlSetPosition [safezoneXAbs, safezoneY, safezoneWAbs, safezoneH];
    _ctrlFront ctrlCommit 0;
};

// Przeniesienie warstw zdjec na sam spod (pod przyciski menu)
{ ctrlSetFocus _x; } forEach [];
_ctrlBack ctrlEnable false;
_ctrlFront ctrlEnable false;

// Wymuszenie herbu HRU i podpiecia ORBAT na natywnych kontrolkach Logo (1202) i LogoApex (2005)
// oraz usuniecie dodatkowego czarnego prostokata za logo na srodku gornego paska
{
    private _a3Logo = _display displayCtrl _x;
    if (!isNull _a3Logo) then {
        _a3Logo ctrlSetText "\hru_main\data\logo_hru_ca.paa";
        _a3Logo ctrlSetTooltip "High Readiness Unit — Kliknij, aby otworzyć strukturę ORBAT grupy";
    };
} forEach [1202, 2005];

{
    if (ctrlType _x == 0 && {!(ctrlIDC _x in [84901, 84902, 1202, 2005])}) then {
        private _pos = ctrlPosition _x;
        _pos params ["_px", "_py", "_pw", "_ph"];
        if (_py <= (safezoneY + 0.04 * safezoneH) && {_ph <= 0.12 * safezoneH} && {_pw > 0.03 * safezoneW} && {_pw < 0.25 * safezoneW} && {_px > (safezoneX + 0.35 * safezoneW)} && {_px < (safezoneX + 0.55 * safezoneW)}) then {
            _x ctrlShow false;
        };
    };
} forEach (allControls _display);

private _firstImg = [] call { ["MENU"] call _fncPick };
if (_firstImg == "") exitWith {};

_ctrlBack ctrlSetText _firstImg;
_ctrlFront ctrlSetText _firstImg;
_ctrlFront ctrlSetFade 0;
_ctrlFront ctrlCommit 0;

while { !isNull _display } do {
    uiSleep 12;
    if (isNull _display) exitWith {};

    private _nextImg = ["MENU"] call _fncPick;
    if (_nextImg != "") then {
        _ctrlBack ctrlSetText _nextImg;
        _ctrlFront ctrlSetFade 1;
        _ctrlFront ctrlCommit 1.5;

        uiSleep 1.55;
        if (isNull _display) exitWith {};

        _ctrlFront ctrlSetText _nextImg;
        _ctrlFront ctrlSetFade 0;
        _ctrlFront ctrlCommit 0;
    };
};
