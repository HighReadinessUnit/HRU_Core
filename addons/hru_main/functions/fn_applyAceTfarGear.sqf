/*
    HRU_main_fnc_applyAceTfarGear
    Uzupelnia zalozony preset o wyposazenie medyczne ACE3, uprawnienia medyka/inzyniera ACE3 oraz radio TFAR,
    jesli mody ACE3 / TFAR sa aktywne na serwerze.
*/

params [
    ["_unit", objNull, [objNull]],
    ["_aceMedicLevel", 0, [0]],
    ["_aceEngineerLevel", 0, [0]]
];

if (isNull _unit || {!local _unit}) exitWith {};

// Uprawnienia ACE3
_unit setVariable ["ace_medical_medicClass", _aceMedicLevel, true];
_unit setVariable ["ace_isEngineer", _aceEngineerLevel, true];

// Automatyczna konwersja apteczek na pakiet medyczny ACE3 + narzedzia
if (isClass (configFile >> "CfgWeapons" >> "ACE_fieldDressing")) then {
    _unit removeItems "FirstAidKit";
    _unit removeItems "Medikit";

    for "_i" from 1 to 6 do { _unit addItemToUniform "ACE_fieldDressing"; };
    for "_i" from 1 to 4 do { _unit addItemToUniform "ACE_elasticBandage"; };
    for "_i" from 1 to 2 do { _unit addItemToUniform "ACE_tourniquet"; };
    _unit addItemToUniform "ACE_morphine";
    _unit addItemToUniform "ACE_epinephrine";
    _unit addItemToUniform "ACE_EarPlugs";
    _unit addItemToUniform "ACE_MapTools";

    if (isClass (configFile >> "CfgWeapons" >> "ACE_microDAGR")) then {
        _unit addItemToUniform "ACE_microDAGR";
    };

    if (_aceMedicLevel > 0) then {
        for "_i" from 1 to 15 do { _unit addItemToBackpack "ACE_fieldDressing"; };
        for "_i" from 1 to 15 do { _unit addItemToBackpack "ACE_elasticBandage"; };
        for "_i" from 1 to 10 do { _unit addItemToBackpack "ACE_packingBandage"; };
        for "_i" from 1 to 6  do { _unit addItemToBackpack "ACE_tourniquet"; };
        for "_i" from 1 to 6  do { _unit addItemToBackpack "ACE_morphine"; };
        for "_i" from 1 to 6  do { _unit addItemToBackpack "ACE_epinephrine"; };
        for "_i" from 1 to 4  do { _unit addItemToBackpack "ACE_salineIV_500"; };
        if (isClass (configFile >> "CfgWeapons" >> "ACE_surgicalKit")) then {
            _unit addItemToBackpack "ACE_surgicalKit";
        };
    };
};

// Automatyczna podmiana zwyklego radia na TFAR AN/PRC-152
if (isClass (configFile >> "CfgWeapons" >> "TFAR_anprc152")) then {
    _unit unlinkItem "ItemRadio";
    _unit linkItem "TFAR_anprc152";
};

// Nalozenie naszywki High Readiness Unit na ramie munduru
if (missionNamespace getVariable ["HRU_main_autoInsignia", true]) then {
    [_unit, "HRU_Insignia"] call BIS_fnc_setUnitInsignia;
};
