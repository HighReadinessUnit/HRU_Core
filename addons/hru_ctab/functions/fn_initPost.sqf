/*
    HRU_ctab_fnc_initPost
    Rejestruje skrot klawiszowy CBA (domyslnie Shift + H), akcje ACE3 Self-Interaction
    oraz serwerowy puls diagnostyczny FPS / AI dla zakladki Admina w HRUTAB.
*/

if (isServer) then {
    [{
        private _srvFps = round diag_fps;
        private _aiCnt  = {alive _x && {!isPlayer _x} && {!(_x getVariable ["HRU_SoloDriver_Virtual", false])}} count allUnits;
        private _plrCnt = count allPlayers;
        missionNamespace setVariable ["HRU_Server_DiagStats", [_srvFps, _plrCnt, _aiCnt], true];
    }, 3.0, []] call CBA_fnc_addPerFrameHandler;
};

// Event lokalnego pelnego leczenia (kompatybilny z ACE3 Medical oraz KAT Advanced Medical!)
["HRU_ctab_fullHealUnit", {
    params [["_target", objNull, [objNull]]];
    if (!hasInterface || {_target != player}) exitWith {};

    player setDamage 0;
    if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then {
        [player, player] call ace_medical_treatment_fnc_fullHealLocal;
    };

    // Reset dodatkowych parametrow z KAT - Advanced Medical (drogi oddechowe, odma, SpO2, pH)
    player setVariable ["kat_airway_obstruction", false, true];
    player setVariable ["kat_airway_occluded", false, true];
    player setVariable ["kat_breathing_pneumothorax", 0, true];
    player setVariable ["kat_breathing_hemopneumothorax", false, true];
    player setVariable ["kat_breathing_tensionpneumothorax", false, true];
    player setVariable ["kat_breathing_spo2", 99, true];

    hint "Administrator przeprowadził pełne uleczenie medyczne Twojej postaci.";
}] call CBA_fnc_addEventHandler;

// Event zdalnego wydania radia SR + zatyczek przez Admina
["HRU_ctab_remoteGiveBasics", {
    params [["_target", objNull, [objNull]]];
    if (!hasInterface || {_target != player}) exitWith {};

    ["RADIO"] call HRU_ctab_fnc_giveEquipmentItem;
    ["EARPLUGS"] call HRU_ctab_fnc_giveEquipmentItem;
    hint "Administrator wydał Ci radio osobiste oraz zatyczki do uszu.";
}] call CBA_fnc_addEventHandler;

// Event aktualizacji kolejki logistycznej HRULOG (powiadomienie + odswiezenie otwartego tabletu!)
["HRU_logi_updated", {
    params [["_msg", "", [""]]];
    if (!hasInterface || {isNull player}) exitWith {};
    if (_msg != "") then {
        systemChat _msg;
        playSound "ReadoutClick";
    };
    if (!isNull (uiNamespace getVariable ["HRU_TabletDisplay", displayNull]) && {(missionNamespace getVariable ["HRU_Ctab_CurrentPage", ""]) == "LOGI"}) then {
        ["LOGI"] call HRU_ctab_fnc_switchTabPage;
    };
}] call CBA_fnc_addEventHandler;

if (!hasInterface) exitWith {};

// Zabezpieczenie przed bledem z samego moda @cTAB Advanced (fnc_open.sqf linia 151), gdy gracz testuje bez zaladowanego ACE3
if (isNil "ace_common_fnc_addEventHandler") then {
    ace_common_fnc_addEventHandler = {};
};

// Rejestracja skrotu klawiszowego w CBA Configure Addons -> HRU Operations (domyslnie Shift + H = DIK 35)
[
    "HRU Operations",
    "HRU_OpenTabletKey",
    ["Otwórz Tablet HRUTAB (Operator / Admin)", "Otwiera interfejs HRUTAB z samopomocą sprzętową, kartą ORBAT i panelem Admina."],
    { call HRU_ctab_fnc_openHruTab; true },
    {},
    [35, [true, false, false]]
] call CBA_fnc_addKeybind;

[] spawn {
    waitUntil { !isNull player };
    if (!isNil "ace_interact_menu_fnc_createAction") then {
        private _tabAct = [
            "HRU_OpenHruTabAce",
            "Otwórz Tablet HRUTAB",
            "\hru_main\data\logo_hru_ca.paa",
            { call HRU_ctab_fnc_openHruTab; },
            { alive _player }
        ] call ace_interact_menu_fnc_createAction;
        [player, 1, ["ACE_SelfActions", "ACE_Equipment"], _tabAct] call ace_interact_menu_fnc_addActionToObject;
    };

    // Automatyczne wstrzykiwanie ikon aplikacji "HRUTAB" oraz "HRUSTAFF" na pulpit oryginalnego tabletu cTab (IDD 1775154)
    // (omija fakt, ze cTab_Tablet_dlg nadpisuje wlasne onLoad = "_this call cTab_fnc_onIfOpen;")
    [{
        disableSerialization;
        private _ctabDisp = findDisplay 1775154;
        if (!isNull _ctabDisp && {isNull (_ctabDisp displayCtrl 84790)}) then {
            [_ctabDisp] spawn HRU_ctab_fnc_onCtabDisplayLoad;
        };
    }, 0.25, []] call CBA_fnc_addPerFrameHandler;
};
