/*
    HRU_menu_fnc_onPauseMenuLoad
    Wyswietla przezroczysty herb High Readiness Unit oraz naglowek operacyjny w gornym prawym rogu menu pauzy (ESC).
*/

disableSerialization;
params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
if !(missionNamespace getVariable ["HRU_menu_showMapLogo", true]) exitWith {};

if (isNull (_display displayCtrl 84930)) then {
    private _logo = _display ctrlCreate ["RscPictureKeepAspect", 84930];
    _logo ctrlSetText "\hru_main\data\logo_hru_ca.paa";
    _logo ctrlSetPosition [
        0.885 * safezoneW + safezoneX,
        0.035 * safezoneH + safezoneY,
        0.095 * safezoneW,
        0.155 * safezoneH
    ];
    _logo ctrlCommit 0;

    private _lbl = _display ctrlCreate ["HRU_RscStructured", 84931];
    _lbl ctrlSetPosition [
        0.720 * safezoneW + safezoneX,
        0.072 * safezoneH + safezoneY,
        0.160 * safezoneW,
        0.085 * safezoneH
    ];
    private _grpStr = if (!isNull player) then { groupId (group player) } else { "HRU" };
    private _roleStr = if (!isNull player) then { player getVariable ["HRU_Staging_RoleName", "Operator"] } else { "" };
    _lbl ctrlSetStructuredText parseText format [
        "<t align='right' size='0.95' font='PuristaSemiBold' color='#E8DEC8'>HIGH READINESS UNIT</t><br/>" +
        "<t align='right' size='0.78' color='#b69971'>%1  //  %2</t><br/>" +
        "<t align='right' size='0.72' color='#90A4AE'>%3</t>",
        _grpStr, _roleStr, briefingName
    ];
    _lbl ctrlCommit 0;
};
