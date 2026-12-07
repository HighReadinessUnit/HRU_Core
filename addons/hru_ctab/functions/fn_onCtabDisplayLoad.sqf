/*
    HRU_ctab_fnc_onCtabDisplayLoad
    Integruje aplikacje pulpitowe "HRUTAB" (Operator) oraz "HRUSTAFF" (Admin) bezposrednio na ekranie startowym
    oryginalnego tabletu @cTAB Advanced (IDD 1775154 -> Desktop Group IDC 4610).
    Fizyczne przyciski F1-F6 pozostaja w 100% natywnymi funkcjami cTab!
*/

disableSerialization;
params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
uiSleep 0.02;
if (isNull _display) exitWith {};

// 1. Podmiana tapety pulpitu tabletu cTab na taktyczna mape HRU
private _winBack = _display displayCtrl 1210;
if (!isNull _winBack) then {
    _winBack ctrlSetText "\hru_ctab\data\hrutab_desktop.jpg";
};

// 2. Dodanie kafelkow aplikacji "HRUTAB" (dla kazdego) oraz "HRUSTAFF" (dla Adminow/Zeusa) na pulpicie cTab (IDC 4610)
private _deskGrp = _display displayCtrl 4610;
if (!isNull _deskGrp && {isNull (_display displayCtrl 84790)}) then {
    // --- Aplikacja 1: HRUTAB (Operator) ---
    private _opBg = _display ctrlCreate ["RscText", 84789, _deskGrp];
    _opBg ctrlSetPosition [0.095 * safezoneW, 0.022 * safezoneH, 0.056 * safezoneW, 0.086 * safezoneH];
    _opBg ctrlSetBackgroundColor [0.08, 0.08, 0.08, 0.86];
    _opBg ctrlCommit 0;

    private _opIcon = _display ctrlCreate ["RscPictureKeepAspect", 84791, _deskGrp];
    _opIcon ctrlSetText "\hru_main\data\logo_hru_ca.paa";
    _opIcon ctrlSetPosition [0.103 * safezoneW, 0.026 * safezoneH, 0.040 * safezoneW, 0.052 * safezoneH];
    _opIcon ctrlCommit 0;

    private _opLbl = _display ctrlCreate ["RscStructuredText", 84792, _deskGrp];
    _opLbl ctrlSetPosition [0.095 * safezoneW, 0.081 * safezoneH, 0.056 * safezoneW, 0.024 * safezoneH];
    _opLbl ctrlSetStructuredText parseText "<t align='center' size='0.72' font='PuristaSemiBold' color='#b69971'>HRUTAB</t>";
    _opLbl ctrlCommit 0;

    private _appBtn = _display ctrlCreate ["HRU_CtabAppHotspot", 84790, _deskGrp];
    _appBtn ctrlSetPosition [0.095 * safezoneW, 0.022 * safezoneH, 0.056 * safezoneW, 0.086 * safezoneH];
    _appBtn ctrlSetText "";
    _appBtn ctrlSetTooltip "HRUTAB — Panel Operatora (Sprzęt, ORBAT, Rozmieszczenie)";
    _appBtn ctrlAddEventHandler ["ButtonClick", {
        missionNamespace setVariable ["HRU_Ctab_OpenedFromCtab", true];
        missionNamespace setVariable ["HRU_Ctab_InitialPage", "OPERATOR"];
        closeDialog 0;
        [] spawn {
            uiSleep 0.05;
            createDialog "HRU_TabletDialog";
        };
    }];
    _appBtn ctrlCommit 0;

    // --- Aplikacja 2: HRUSTAFF (Panel Administracyjny — widoczny dla Admina / Hosta / Zeusa) ---
    if (call HRU_ctab_fnc_isAdminUser) then {
        private _stBg = _display ctrlCreate ["RscText", 84793, _deskGrp];
        _stBg ctrlSetPosition [0.095 * safezoneW, 0.122 * safezoneH, 0.056 * safezoneW, 0.086 * safezoneH];
        _stBg ctrlSetBackgroundColor [0.16, 0.13, 0.09, 0.90];
        _stBg ctrlCommit 0;

        private _stIcon = _display ctrlCreate ["RscPictureKeepAspect", 84794, _deskGrp];
        _stIcon ctrlSetText "\hru_main\data\logo_hru_ca.paa";
        _stIcon ctrlSetPosition [0.103 * safezoneW, 0.126 * safezoneH, 0.040 * safezoneW, 0.052 * safezoneH];
        _stIcon ctrlSetTextColor [0.714, 0.600, 0.443, 1];
        _stIcon ctrlCommit 0;

        private _stLbl = _display ctrlCreate ["RscStructuredText", 84795, _deskGrp];
        _stLbl ctrlSetPosition [0.095 * safezoneW, 0.181 * safezoneH, 0.056 * safezoneW, 0.024 * safezoneH];
        _stLbl ctrlSetStructuredText parseText "<t align='center' size='0.70' font='PuristaSemiBold' color='#F2ECE1'>HRUSTAFF</t>";
        _stLbl ctrlCommit 0;

        private _staffBtn = _display ctrlCreate ["HRU_CtabAppHotspot", 84796, _deskGrp];
        _staffBtn ctrlSetPosition [0.095 * safezoneW, 0.122 * safezoneH, 0.056 * safezoneW, 0.086 * safezoneH];
        _staffBtn ctrlSetText "";
        _staffBtn ctrlSetTooltip "HRUSTAFF — Panel Administracyjny (SafeStart 10s, Zeus, GC 5s, Leczenie, ENDEX)";
        _staffBtn ctrlAddEventHandler ["ButtonClick", {
            missionNamespace setVariable ["HRU_Ctab_OpenedFromCtab", true];
            missionNamespace setVariable ["HRU_Ctab_InitialPage", "ADMIN"];
            closeDialog 0;
            [] spawn {
                uiSleep 0.05;
                createDialog "HRU_TabletDialog";
            };
        }];
        _staffBtn ctrlCommit 0;
    };

    // --- Aplikacja 3: HRULOG (Moduł Logistyki i Wsparcia — Zlecenia, Checklista, ETA, Skrzynki) ---
    private _lgBg = _display ctrlCreate ["RscText", 84797, _deskGrp];
    _lgBg ctrlSetPosition [0.095 * safezoneW, 0.222 * safezoneH, 0.056 * safezoneW, 0.086 * safezoneH];
    _lgBg ctrlSetBackgroundColor [0.09, 0.11, 0.09, 0.88];
    _lgBg ctrlCommit 0;

    private _lgIcon = _display ctrlCreate ["RscPictureKeepAspect", 84798, _deskGrp];
    _lgIcon ctrlSetText "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\box_ca.paa";
    _lgIcon ctrlSetPosition [0.105 * safezoneW, 0.228 * safezoneH, 0.036 * safezoneW, 0.048 * safezoneH];
    _lgIcon ctrlSetTextColor [0.714, 0.600, 0.443, 1];
    _lgIcon ctrlCommit 0;

    private _lgLbl = _display ctrlCreate ["RscStructuredText", 84799, _deskGrp];
    _lgLbl ctrlSetPosition [0.095 * safezoneW, 0.281 * safezoneH, 0.056 * safezoneW, 0.024 * safezoneH];
    _lgLbl ctrlSetStructuredText parseText "<t align='center' size='0.72' font='PuristaSemiBold' color='#b69971'>HRULOG</t>";
    _lgLbl ctrlCommit 0;

    private _logiBtn = _display ctrlCreate ["HRU_CtabAppHotspot", 84800, _deskGrp];
    _logiBtn ctrlSetPosition [0.095 * safezoneW, 0.222 * safezoneH, 0.056 * safezoneW, 0.086 * safezoneH];
    _logiBtn ctrlSetText "";
    _logiBtn ctrlSetTooltip "HRULOG — Moduł Logistyki (Zlecenia zaopatrzenia, ETA, Checklista, Skrzynki)";
    _logiBtn ctrlAddEventHandler ["ButtonClick", {
        missionNamespace setVariable ["HRU_Ctab_OpenedFromCtab", true];
        missionNamespace setVariable ["HRU_Ctab_InitialPage", "LOGI"];
        closeDialog 0;
        [] spawn {
            uiSleep 0.05;
            createDialog "HRU_TabletDialog";
        };
    }];
    _logiBtn ctrlCommit 0;
};
