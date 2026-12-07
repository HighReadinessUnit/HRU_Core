/*
    HRU_stats_fnc_submitRating
    Wysyla ocene operacji na serwer i zamyka okno ENDEX.
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_EndexDisplay", displayNull];
private _note = if (!isNull _disp && {!isNull (_disp displayCtrl 84815)}) then {
    ctrlText (_disp displayCtrl 84815)
} else {
    missionNamespace getVariable ["HRU_Endex_DraftNote", ""]
};

private _stars = missionNamespace getVariable ["HRU_Endex_SelectedStars", 5];
private _tags  = missionNamespace getVariable ["HRU_Endex_SelectedTags", []];
private _uid   = getPlayerUID player;
if (_uid == "") then { _uid = name player; };

[_uid, name player, _stars, _tags, _note] remoteExecCall ["HRU_stats_fnc_serverReceiveRating", 2];

playSound "FD_Finish_F";
closeDialog 0;
systemChat format ["[HRU UNISTATS] Dziękujemy! Zapisano ocenę operacji (%1/5 ★).", _stars];
