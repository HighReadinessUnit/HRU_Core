/*
    HRU_ctab_fnc_onCtabDisplayLoad
    Integruje kafelki aplikacji HRU ("HRUTAB", "HRULOG", opcjonalnie "HRUSTAFF" dla Admina/Zeusa
    oraz dynamiczne aplikacje z HRU_Ctab_ExtraApps) na ekranie startowym @cTAB Advanced (IDD 1775154 -> IDC 4610).
    Dynamiczny uklad siatki (auto-grid) gwarantuje zero pustych luk u zwyklych graczy!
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

// 2. Dynamiczne zbudowanie listy widocznych aplikacji (bez pustych przerw po HRUSTAFF!)
private _deskGrp = _display displayCtrl 4610;
if (!isNull _deskGrp && {isNull (_display displayCtrl 84790)}) then {
    private _apps = [
        [
            "HRUTAB",
            "OPERATOR",
            "\hru_main\data\logo_hru_ca.paa",
            [1, 1, 1, 1],
            [0.05, 0.07, 0.08, 0.90],
            "#b69971",
            "HRUTAB — Panel Operatora (Sprzęt osobisty, Karta taktyczna, Rozmieszczenie)",
            {}
        ]
    ];

    if (call HRU_ctab_fnc_isAdminUser) then {
        _apps pushBack [
            "HRUSTAFF",
            "ADMIN",
            "\hru_main\data\logo_hru_ca.paa",
            [0.714, 0.600, 0.443, 1],
            [0.16, 0.13, 0.08, 0.92],
            "#F2ECE1",
            "HRUSTAFF — Panel Administracyjny (SafeStart, Zeus, GC, Leczenie, ENDEX)",
            {}
        ];
    };

    _apps pushBack [
        "HRULOG",
        "LOGI",
        "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\box_ca.paa",
        [0.714, 0.600, 0.443, 1],
        [0.06, 0.09, 0.07, 0.90],
        "#b69971",
        "HRULOG — Moduł Logistyki (Zlecenia zaopatrzenia, ETA, Checklista, Skrzynki)",
        {}
    ];

    // Dodatkowe kafelki rejestrowane przez mody rozszerzen (np. @HRU_Test_Core)
    {
        _apps pushBack _x;
    } forEach (missionNamespace getVariable ["HRU_Ctab_ExtraApps", []]);

    private _tileW = 0.058 * safezoneW;
    private _tileH = 0.088 * safezoneH;
    private _baseX = 0.094 * safezoneW;
    private _baseY = 0.022 * safezoneH;
    private _stepX = 0.068 * safezoneW;
    private _stepY = 0.098 * safezoneH;

    {
        _x params ["_label", "_pageId", "_iconPath", "_iconCol", "_bgCol", "_lblHex", "_tip", ["_customAction", {}]];
        private _row = _forEachIndex mod 4;
        private _col = floor (_forEachIndex / 4);
        private _tx  = _baseX + (_col * _stepX);
        private _ty  = _baseY + (_row * _stepY);
        private _baseIdc = if (_forEachIndex == 0) then { 84790 } else { 84810 + (_forEachIndex * 5) };

        private _bg = _display ctrlCreate ["RscText", _baseIdc + 1, _deskGrp];
        _bg ctrlSetPosition [_tx, _ty, _tileW, _tileH];
        _bg ctrlSetBackgroundColor _bgCol;
        _bg ctrlCommit 0;

        private _acc = _display ctrlCreate ["RscText", _baseIdc + 2, _deskGrp];
        _acc ctrlSetPosition [_tx, _ty, _tileW, 0.003 * safezoneH];
        _acc ctrlSetBackgroundColor [0.714, 0.600, 0.443, 0.92];
        _acc ctrlCommit 0;

        private _ico = _display ctrlCreate ["RscPictureKeepAspect", _baseIdc + 3, _deskGrp];
        _ico ctrlSetText _iconPath;
        _ico ctrlSetTextColor _iconCol;
        _ico ctrlSetPosition [_tx + (0.010 * safezoneW), _ty + (0.008 * safezoneH), _tileW - (0.020 * safezoneW), 0.050 * safezoneH];
        _ico ctrlCommit 0;

        private _lbl = _display ctrlCreate ["RscStructuredText", _baseIdc + 4, _deskGrp];
        _lbl ctrlSetPosition [_tx, _ty + (0.062 * safezoneH), _tileW, 0.024 * safezoneH];
        _lbl ctrlSetStructuredText parseText format [
            "<t align='center' size='0.70' font='PuristaSemiBold' color='%1'>%2</t>",
            _lblHex, _label
        ];
        _lbl ctrlCommit 0;

        private _btn = _display ctrlCreate ["HRU_CtabAppHotspot", _baseIdc, _deskGrp];
        _btn ctrlSetPosition [_tx, _ty, _tileW, _tileH];
        _btn ctrlSetText "";
        _btn ctrlSetTooltip _tip;
        _btn setVariable ["HRU_TargetPage", _pageId];
        _btn setVariable ["HRU_CustomFn", _customAction];
        _btn ctrlAddEventHandler ["ButtonClick", {
            params ["_ctrl"];
            private _fn = _ctrl getVariable ["HRU_CustomFn", {}];
            private _pg = _ctrl getVariable ["HRU_TargetPage", "OPERATOR"];
            if !(_fn isEqualTo {}) exitWith {
                call _fn;
            };
            missionNamespace setVariable ["HRU_Ctab_OpenedFromCtab", true];
            missionNamespace setVariable ["HRU_Ctab_InitialPage", _pg];
            closeDialog 0;
            [] spawn {
                uiSleep 0.05;
                createDialog "HRU_TabletDialog";
            };
        }];
        _btn ctrlCommit 0;
    } forEach _apps;
};
