/*
    HRU_ctab_fnc_openHruTab
    Otwiera interfejs tabletu HRUTAB / HRUSTAFF (IDD 84700).
    Bezpiecznie obsluguje zarowno wywolanie z argumentem tekstowym ["ADMIN"], jak i z CBA Keybind ([Display, ...]).
*/

private _page = "OPERATOR";
if (!isNil "_this") then {
    if (_this isEqualType "" && {_this != ""}) then {
        _page = _this;
    } else {
        if (_this isEqualType [] && {count _this > 0} && {(_this select 0) isEqualType ""}) then {
            _page = _this select 0;
        };
    };
};

if (!hasInterface || {isNull player} || {!alive player}) exitWith {};

if (!isNull (findDisplay 84700)) exitWith {
    closeDialog 0;
};

missionNamespace setVariable ["HRU_Ctab_OpenedFromCtab", false];
missionNamespace setVariable ["HRU_Ctab_InitialPage", _page];
createDialog "HRU_TabletDialog";
