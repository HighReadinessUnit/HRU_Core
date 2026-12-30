/*
    HRU_menu_fnc_onMainMenuLoad
    Menu Glowne: niepodmienialny herb High Readiness Unit na gorze (odporny na wyprzedaze Steam -30% oraz inne mody!)
    + losowy pokaz slajdow 21 zdjec grupy (przenikanie 1.5 s co 12 s).
*/

disableSerialization;
params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
if (_display getVariable ["HRU_MenuSlideshow", false]) exitWith {};
_display setVariable ["HRU_MenuSlideshow", true];

private _fncPick = uiNamespace getVariable ["HRU_menu_fnc_pickRandomMedia", {""}];

private _ctrlBack  = _display displayCtrl 84901;
private _ctrlFront = _display displayCtrl 84902;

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

_ctrlBack ctrlEnable false;
_ctrlFront ctrlEnable false;

// Funkcja straznika herbu HRU — blokuje asynchroniczne banery promocji Steam (-30% / Spotlight) i logo innych modow
private _fncEnforceHruCrest = {
    params ["_disp"];
    if (isNull _disp) exitWith {};

    // 1. Wygas natywne kontrolki Logo (1202), LogoApex (1203) oraz ewentualne 2005
    {
        private _nativeLogo = _disp displayCtrl _x;
        if (!isNull _nativeLogo) then {
            _nativeLogo ctrlSetText "";
            _nativeLogo ctrlShow false;
            _nativeLogo ctrlSetFade 1;
            _nativeLogo ctrlSetPosition [0, 0, 0, 0];
            _nativeLogo ctrlCommit 0;
        };
    } forEach [1202, 1203, 2005];

    // 2. Ukryj wszystkie obce obrazki / banery wyprzedazy / czarne prostokaty w strefie gornego logo
    {
        private _idc = ctrlIDC _x;
        if (!(_idc in [84901, 84902, 84905]) && {(ctrlType _x) in [0, 11]}) then {
            private _pos = ctrlPosition _x;
            _pos params ["_px", "_py", "_pw", "_ph"];
            if (
                _py <= (safezoneY + 0.06 * safezoneH)
                && {_ph > 0.015 * safezoneH} && {_ph <= 0.18 * safezoneH}
                && {_pw > 0.025 * safezoneW} && {_pw < 0.32 * safezoneW}
                && {_px > (safezoneX + 0.32 * safezoneW)} && {_px < (safezoneX + 0.62 * safezoneW)}
            ) then {
                _x ctrlShow false;
                _x ctrlSetFade 1;
                _x ctrlCommit 0;
            };
        };
    } forEach (allControls _disp);

    // 3. Upewnij sie, ze dedykowana kontrolka herbu HRU (IDC 84905) istnieje i wyswietla herb grupy
    private _hruLogo = _disp displayCtrl 84905;
    if (isNull _hruLogo) then {
        _hruLogo = _disp ctrlCreate ["RscActivePicture", 84905];
        _hruLogo ctrlAddEventHandler ["ButtonClick", {
            playSound "Click";
            private _cfgRoot = configFile >> "CfgORBAT" >> "HRU_ORBAT" >> "HRUSTAFF";
            if (isClass _cfgRoot) then {
                [_cfgRoot, ctrlParent (_this select 0)] call BIS_fnc_ORBATOpen;
            };
        }];
    };

    private _lw = 5.6 * (pixelW * pixelGrid * 2);
    private _lh = 5.6 * (pixelH * pixelGrid * 2);
    private _lx = 0.5 - (_lw * 0.5);
    private _ly = safezoneY + 0.1 * (pixelH * pixelGrid * 2);

    if ((ctrlText _hruLogo) != "\hru_main\data\logo_hru_ca.paa" || {!(ctrlShown _hruLogo)}) then {
        _hruLogo ctrlSetText "\hru_main\data\logo_hru_ca.paa";
        _hruLogo ctrlSetTooltip "High Readiness Unit — Kliknij, aby otworzyć strukturę ORBAT grupy";
        _hruLogo ctrlSetTextColor [0.96, 0.96, 0.96, 1];
        _hruLogo ctrlSetActiveColor [1, 1, 1, 1];
        _hruLogo ctrlSetPosition [_lx, _ly, _lw, _lh];
        _hruLogo ctrlShow true;
        _hruLogo ctrlSetFade 0;
        _hruLogo ctrlCommit 0;
    };
};

[_display] call _fncEnforceHruCrest;

private _firstImg = [] call { ["MENU"] call _fncPick };
if (_firstImg != "") then {
    _ctrlBack ctrlSetText _firstImg;
    _ctrlFront ctrlSetText _firstImg;
    _ctrlFront ctrlSetFade 0;
    _ctrlFront ctrlCommit 0;
};

// Petla pilnujaca herbu co 0.5s oraz przelaczajaca slajdy co 12s
private _elapsed = 0;
while { !isNull _display } do {
    uiSleep 0.5;
    if (isNull _display) exitWith {};

    [_display] call _fncEnforceHruCrest;
    _elapsed = _elapsed + 0.5;

    if (_elapsed >= 12) then {
        _elapsed = 0;
        private _nextImg = ["MENU"] call _fncPick;
        if (_nextImg != "") then {
            _ctrlBack ctrlSetText _nextImg;
            _ctrlFront ctrlSetFade 1;
            _ctrlFront ctrlCommit 1.5;

            uiSleep 1.55;
            if (isNull _display) exitWith {};

            [_display] call _fncEnforceHruCrest;
            _ctrlFront ctrlSetText _nextImg;
            _ctrlFront ctrlSetFade 0;
            _ctrlFront ctrlCommit 0;
        };
    };
};
