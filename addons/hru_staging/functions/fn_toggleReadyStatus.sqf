/*
    HRU_staging_fnc_toggleReadyStatus
    Przelacza status gotowosci (✓ Gotowy / ☐ Niegotowy) gracza i rozglasza zmiane do calej druzyny
    oraz do okienka podgladu Dowodcy Druzyny.
*/

private _newReady = !(player getVariable ["HRU_Staging_Ready", false]);
player setVariable ["HRU_Staging_Ready", _newReady, true];
playSound "Click";
["HRU_staging_unitUpdated", [player]] call CBA_fnc_globalEvent;
