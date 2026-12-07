/*
    HRU_ctab_fnc_giveEquipmentItem
    Wydaje graczowi podstawowy brakujacy sprzet z panelu samopomocy HRUTAB:
    "RADIO", "NVG", "EARPLUGS", "GPS".
*/

params [["_itemKind", "", [""]]];
if (isNull player || {!alive player}) exitWith {};

playSound "Click";

switch (toUpper _itemKind) do {
    case "RADIO": {
        private _radioCls = if (isClass (configFile >> "CfgWeapons" >> "TFAR_anprc152")) then { "TFAR_anprc152" } else { "ItemRadio" };
        player unlinkItem "ItemRadio";
        player linkItem _radioCls;
        systemChat format ["[HRUTAB] Pobrano radio osobiste (%1).", getText (configFile >> "CfgWeapons" >> _radioCls >> "displayName")];
    };

    case "NVG": {
        if !(missionNamespace getVariable ["HRU_ctab_allowFreeNVG", true]) exitWith {
            hint "Pobieranie noktowizji w tej operacji zostało zablokowane przez dowództwo.";
        };
        if (hmd player == "") then {
            player linkItem "NVGoggles_OPFOR";
            systemChat "[HRUTAB] Pobrano i zamontowano gogle noktowizyjne.";
        } else {
            systemChat "[HRUTAB] Posiadasz już założone gogle noktowizyjne.";
        };
    };

    case "EARPLUGS": {
        if (isClass (configFile >> "CfgWeapons" >> "ACE_EarPlugs")) then {
            if !("ACE_EarPlugs" in (items player)) then {
                player addItem "ACE_EarPlugs";
            };
            if (!isNil "ace_hearing_fnc_putInEarplugs" && {!(player getVariable ["ace_hearing_earplugsIn", false])}) then {
                [player, true] call ace_hearing_fnc_putInEarplugs;
            };
            systemChat "[HRUTAB] Wydano i założono zatyczki przeciwhałasowe ACE3.";
        } else {
            systemChat "[HRUTAB] Mod ACE3 Hearing nie jest załadowany (zatyczki niewymagane).";
        };
    };

    case "GPS": {
        if !("ItemGPS" in (assignedItems player)) then {
            player linkItem "ItemGPS";
        };
        if (isClass (configFile >> "CfgWeapons" >> "ACE_microDAGR") && {!("ACE_microDAGR" in (items player))}) then {
            player addItem "ACE_microDAGR";
        };
        systemChat "[HRUTAB] Pobrano odbiornik GPS / MicroDAGR.";
    };
};

if (!isNull (uiNamespace getVariable ["HRU_TabletDisplay", displayNull])) then {
    ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
};
