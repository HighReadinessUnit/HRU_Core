/*
    HRU_stats_fnc_filterAdminStats
    Filtruje na zywo liste graczy w pasku Admina (IDC 84812) wg tekstu z wyszukiwarki (IDC 84810)
    po nicku, nazwie druzyny (squad) lub roli (role / combatArea).
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_EndexDisplay", displayNull];
if (isNull _disp) exitWith {};

private _searchCtrl = _disp displayCtrl 84810;
private _comboCtrl  = _disp displayCtrl 84812;
if (isNull _comboCtrl) exitWith {};

private _query = toLower (trim (ctrlText _searchCtrl));
private _allPlrs = missionNamespace getVariable ["HRU_Stats_AdminAllPlayers", []];

private _prevUid = "";
private _prevSel = lbCurSel _comboCtrl;
if (_prevSel >= 0) then { _prevUid = _comboCtrl lbData _prevSel; };

lbClear _comboCtrl;
private _filtered = [];
private _selectIdx = 0;
private _myUid = getPlayerUID player;
if (_myUid == "") then { _myUid = name player; };

{
    private _pName = _x getOrDefault ["name", "Nieznany"];
    private _pSqd  = _x getOrDefault ["squad", ""];
    private _pRole = _x getOrDefault ["role", ""];
    private _pArea = _x getOrDefault ["combatArea", ""];
    private _pUid  = _x getOrDefault ["steamId", _pName];

    private _hay = toLower format ["%1 %2 %3 %4", _pName, _pSqd, _pRole, _pArea];
    if (_query == "" || {(_hay find _query) >= 0}) then {
        private _idx = _comboCtrl lbAdd format [
            "%1 [%2]  —  %3 zab. | %4%%",
            _pName,
            _pSqd,
            _x getOrDefault ["killsInf", 0],
            _x getOrDefault ["accuracyPct", 0]
        ];
        _comboCtrl lbSetData [_idx, _pUid];
        if ((_prevUid != "" && {_pUid == _prevUid}) || {_prevUid == "" && {_pUid == _myUid}}) then {
            _selectIdx = _idx;
        };
        _filtered pushBack _x;
    };
} forEach _allPlrs;

missionNamespace setVariable ["HRU_Stats_AdminFiltered", _filtered];

if (count _filtered > 0) then {
    _comboCtrl lbSetCurSel (_selectIdx min ((count _filtered) - 1));
} else {
    private _emptyIdx = _comboCtrl lbAdd "(Brak pasujących graczy)";
    _comboCtrl lbSetData [_emptyIdx, ""];
    _comboCtrl lbSetCurSel 0;
};

call HRU_stats_fnc_renderEndexDialog;
