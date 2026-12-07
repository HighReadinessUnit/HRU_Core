/*
    HRU_qol_fnc_toggleAudioDucking
    Przelacza szybkie przyciszenie dzwiekow gry (silnikow, strzalow w tle) do 15% pod klawiszem END.
    Uzywa subtelnej, dyskretnej ikonki w prawym dolnym rogu bez zasmiecania czatu i gornego kompasu.
*/

private _ducked = !(missionNamespace getVariable ["HRU_QOL_AudioDucked", false]);
missionNamespace setVariable ["HRU_QOL_AudioDucked", _ducked];
playSound "ReadoutClick";

if (_ducked) then {
    0.25 fadeSound 0.15;
    "HRU_DuckLayer" cutRsc ["HRU_AudioDuckBanner", "PLAIN", 0.12, true];
} else {
    0.25 fadeSound 1.0;
    "HRU_DuckLayer" cutText ["", "PLAIN"];
};
