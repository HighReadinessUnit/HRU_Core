/*
    HRU_intel_fnc_initMapOverlay
    Tworzy przyciski "Mission package" oraz "Objectives / Intel" i boczny wysuwany panel na ekranie mapy (IDD 12).
    Automatycznie dostosowuje pozycje przycisku, gdy gracz korzysta jednoczesnie z Konsoli Dyspozytora @HRU_Defender.
*/

if (!hasInterface) exitWith {};
if !(missionNamespace getVariable ["HRU_intel_enableMapOverlay", true]) exitWith {};

disableSerialization;
private _mapDisp = findDisplay 12;
if (isNull _mapDisp) exitWith {};

private _isDefenderUI = (missionNamespace getVariable ["HRU_Defender_Active", false]) &&
    {(side group player) == (missionNamespace getVariable ["HRU_Defender_Side", independent])};

// Tworzenie kompaktowych przyciskow tylko raz dla instancji mapy
if (isNull (_mapDisp displayCtrl 84201)) then {
    private _btnPkg = _mapDisp ctrlCreate ["HRU_RscButtonTeal", 84201];
    _btnPkg ctrlSetText "Briefing";
    _btnPkg ctrlSetTooltip "Pakiet Operacyjny / Briefing Misji";
    _btnPkg ctrlAddEventHandler ["ButtonClick", { ["PACKAGE"] call HRU_intel_fnc_toggleMapDrawer; }];

    private _btnIntel = _mapDisp ctrlCreate ["HRU_RscButtonDark", 84202];
    _btnIntel ctrlSetText "Cele / Intel";
    _btnIntel ctrlSetTooltip "Moduły Celów i Rozpoznania (Objectives / Intel)";
    _btnIntel ctrlAddEventHandler ["ButtonClick", { ["INTEL"] call HRU_intel_fnc_toggleMapDrawer; }];

    private _btnOrbat = _mapDisp ctrlCreate ["HRU_RscButtonDark", 84203];
    _btnOrbat ctrlSetText "ORBAT";
    _btnOrbat ctrlSetTooltip "ORBAT (LIVE) — Drużyny, Role, Broń i Radia TFAR";
    _btnOrbat ctrlAddEventHandler ["ButtonClick", { ["ORBAT"] call HRU_intel_fnc_toggleMapDrawer; }];

    private _drawer = _mapDisp ctrlCreate ["RscControlsGroup", 84210];
    _drawer ctrlShow false;
    _drawer ctrlCommit 0;
};

private _btnPkg   = _mapDisp displayCtrl 84201;
private _btnIntel = _mapDisp displayCtrl 84202;
private _btnOrbat = _mapDisp displayCtrl 84203;
private _drawer   = _mapDisp displayCtrl 84210;

if (_isDefenderUI) then {
    _btnPkg ctrlSetPosition [0.565 * safezoneW + safezoneX, 0.044 * safezoneH + safezoneY, 0.072 * safezoneW, 0.028 * safezoneH];
    _btnOrbat ctrlSetPosition [0.640 * safezoneW + safezoneX, 0.044 * safezoneH + safezoneY, 0.068 * safezoneW, 0.028 * safezoneH];
    _btnIntel ctrlSetPosition [0.375 * safezoneW + safezoneX, 0.952 * safezoneH + safezoneY, 0.140 * safezoneW, 0.028 * safezoneH];
    _drawer ctrlSetPosition [0.380 * safezoneW + safezoneX, 0.078 * safezoneH + safezoneY, 0.310 * safezoneW, 0.76 * safezoneH];
} else {
    _btnPkg ctrlSetPosition [0.715 * safezoneW + safezoneX, 0.044 * safezoneH + safezoneY, 0.078 * safezoneW, 0.028 * safezoneH];
    _btnOrbat ctrlSetPosition [0.796 * safezoneW + safezoneX, 0.044 * safezoneH + safezoneY, 0.072 * safezoneW, 0.028 * safezoneH];
    _btnIntel ctrlSetPosition [0.871 * safezoneW + safezoneX, 0.044 * safezoneH + safezoneY, 0.115 * safezoneW, 0.028 * safezoneH];
    _drawer ctrlSetPosition [0.674 * safezoneW + safezoneX, 0.078 * safezoneH + safezoneY, 0.312 * safezoneW, 0.78 * safezoneH];
};

_btnPkg ctrlCommit 0;
_btnOrbat ctrlCommit 0;
_btnIntel ctrlCommit 0;
_drawer ctrlCommit 0;

// Przezroczysty, kompaktowy herb High Readiness Unit na mapie taktycznej (M)
if (isNull (_mapDisp displayCtrl 84208)) then {
    private _mapLogo = _mapDisp ctrlCreate ["RscPictureKeepAspect", 84208];
    _mapLogo ctrlSetText "\hru_main\data\logo_hru_ca.paa";
    _mapLogo ctrlSetTextColor [1, 1, 1, 0.85];
};
private _mapLogo = _mapDisp displayCtrl 84208;
_mapLogo ctrlShow (missionNamespace getVariable ["HRU_menu_showMapLogo", true]);
private _logoY = if (_isDefenderUI) then { 0.705 * safezoneH + safezoneY } else { 0.870 * safezoneH + safezoneY };
_mapLogo ctrlSetPosition [0.012 * safezoneW + safezoneX, _logoY, 0.056 * safezoneW, 0.095 * safezoneH];
_mapLogo ctrlCommit 0;
