/*
    HRU_intel_fnc_toggleMapDrawer
    Otwiera lub zamyka zakladke "PACKAGE" albo "INTEL" na mapie (M).
*/

params [["_tab", "", [""]]];

private _current = missionNamespace getVariable ["HRU_Intel_ActiveTab", ""];
if (_current == _tab) then {
    missionNamespace setVariable ["HRU_Intel_ActiveTab", ""];
} else {
    missionNamespace setVariable ["HRU_Intel_ActiveTab", _tab];
    if (_tab == "INTEL") then {
        missionNamespace setVariable ["HRU_Intel_HasUnread", false];
    };
};

playSound "Click";
call HRU_intel_fnc_renderDrawerContent;
