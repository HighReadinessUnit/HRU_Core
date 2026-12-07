/*
    HRU_staging_fnc_toggleTeamGadget
    Pozwala jednemu graczowi w druzynie pobrac lub oddac specjalny pakiet druzynowy (jak na zdj. 3).
*/

private _hasNow = player getVariable ["HRU_Staging_HasTeamGadget", false];

if (_hasNow) then {
    player setVariable ["HRU_Staging_HasTeamGadget", false, true];
    player removeMagazine "DemoCharge_Remote_Mag";
    player removeMagazine "ClaymoreDirectionalMine_Remote_Mag";
} else {
    private _alreadyTaken = {
        _x != player && {_x getVariable ["HRU_Staging_HasTeamGadget", false]}
    } count (units group player);

    if (_alreadyTaken > 0) exitWith {
        hint "Inny operator w Twojej druzynie pobral juz pakiet specjalny.";
    };

    player setVariable ["HRU_Staging_HasTeamGadget", true, true];
    player addMagazine "DemoCharge_Remote_Mag";
    player addMagazine "ClaymoreDirectionalMine_Remote_Mag";
};

playSound "Click";
["HRU_staging_unitUpdated", [player]] call CBA_fnc_globalEvent;
