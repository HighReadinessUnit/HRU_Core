/*
    HRU_safestart_fnc_toggleSquadReady
    Dowodca druzyny zglasza lub cofa gotowosc swojej sekcji (Ready Check) przed startem operacji.
*/

params [["_grp", group player, [grpNull]]];
if (isNull _grp) exitWith {};

private _newReady = !(_grp getVariable ["HRU_SafeStart_Ready", false]);
_grp setVariable ["HRU_SafeStart_Ready", _newReady, true];

playSound "Click";
private _msg = if (_newReady) then {
    format ["[READY CHECK] Sekcja %1 zgłasza pełną gotowość bojową!", groupId _grp]
} else {
    format ["[READY CHECK] Sekcja %1 wstrzymała gotowość (trwa odprawa).", groupId _grp]
};
[_msg, side _grp, false] remoteExecCall ["systemChat", 0];
