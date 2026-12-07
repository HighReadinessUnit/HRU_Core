/*
    HRU_spawner_fnc_onCategoryChanged
    Przeladowuje liste pojazdow po wyborze kategorii (z uwzglednieniem pola wyszukiwania).
*/

disableSerialization;
params ["_cmbCtrl", "_selIndex"];
if (_selIndex < 0) exitWith {};
call HRU_spawner_fnc_filterVehicles;
