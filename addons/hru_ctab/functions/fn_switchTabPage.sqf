/*
    HRU_ctab_fnc_switchTabPage
    Nowoczesny taktyczny interfejs tabletu HRUTAB (IDD 84700) w stylu ATAK / WinTAK:
    - Dynamiczny gorny pasek nawigacji (zero pustych dziur, gdy gracz nie jest Adminem!)
    - Wsparcie dla dodatkowych zakladek z modow rozszerzen (missionNamespace getVariable ["HRU_Ctab_ExtraTabs", []])
    - Wyrazne karty taktyczne z ramkami, ikonami sprzetu, statusem [POSIADASZ] / [BRAK] oraz szybkim wyborem Buddy Team
*/

disableSerialization;
params [["_page", "OPERATOR", [""]]];

private _disp = uiNamespace getVariable ["HRU_TabletDisplay", displayNull];
if (isNull _disp) exitWith {};

private _grpCtrl = _disp displayCtrl 84710;
if (isNull _grpCtrl) exitWith {};

{ ctrlDelete _x; } forEach (allControls _disp select {ctrlParentControlsGroup _x isEqualTo _grpCtrl});

private _pos = ctrlPosition _grpCtrl;
private _w = _pos select 2;
private _h = _pos select 3;

private _curPage = toUpper _page;
private _isAdmin = call HRU_ctab_fnc_isAdminUser;
if (_curPage == "ADMIN" && {!_isAdmin}) then { _curPage = "OPERATOR"; };
missionNamespace setVariable ["HRU_Ctab_CurrentPage", _curPage];

private _hdrTitle = _disp displayCtrl 84705;
private _hdrTelem = _disp displayCtrl 84706;

// Telemetria na gornym pasku statusu tabletu
if (!isNull _hdrTelem && {!isNull player}) then {
    private _timeStr = [daytime, "HH:MM"] call BIS_fnc_timeToString;
    _hdrTelem ctrlSetStructuredText parseText format [
        "<t align='right' size='0.72' font='PuristaMedium' color='#A89F91'>CALLSIGN: <t color='#F2ECE1'>%1</t>   |   GRID: <t color='#b69971'>%2</t>   |   LOC: <t color='#F2ECE1'>%3</t></t>",
        toUpper (groupId group player),
        mapGridPosition player,
        _timeStr
    ];
};

// Pomocniczy konstruktor obramowanej karty taktycznej ATAK
private _fncCreateCard = {
    params ["_cx", "_cy", "_cw", "_ch", "_titleText"];
    private _bg = _disp ctrlCreate ["HRU_RscPanel", -1, _grpCtrl];
    _bg ctrlSetPosition [_cx, _cy, _cw, _ch];
    _bg ctrlSetBackgroundColor [0.035, 0.048, 0.056, 0.90];
    _bg ctrlCommit 0;

    private _hdrBg = _disp ctrlCreate ["HRU_RscPanel", -1, _grpCtrl];
    _hdrBg ctrlSetPosition [_cx, _cy, _cw, _h * 0.046];
    _hdrBg ctrlSetBackgroundColor [0.07, 0.09, 0.10, 0.96];
    _hdrBg ctrlCommit 0;

    private _acc = _disp ctrlCreate ["HRU_RscAccentLine", -1, _grpCtrl];
    _acc ctrlSetPosition [_cx, _cy, _cw, _h * 0.0035];
    _acc ctrlSetBackgroundColor [0.714, 0.600, 0.443, 0.92];
    _acc ctrlCommit 0;

    private _ttl = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _ttl ctrlSetPosition [_cx + (_w * 0.012), _cy + (_h * 0.009), _cw - (_w * 0.024), _h * 0.034];
    _ttl ctrlSetStructuredText parseText format [
        "<t size='0.76' font='PuristaSemiBold' color='#b69971'>%1</t>",
        _titleText
    ];
    _ttl ctrlCommit 0;
};

// === 1. DYNAMICZNY GORNY PASEK ZAKLADEK NAWIGACYJNYCH (ZERO PUSTYCH PRZERW!) ===
private _navTabs = [
    ["OPERATOR", "PANEL OPERATORA", {}],
    ["LOGI", "LOGISTYKA (HRULOG)", {}]
];

// Dodatkowe zakladki z @HRU_Test_Core (np. SOI / ORBAT)
private _extraTabs = missionNamespace getVariable ["HRU_Ctab_ExtraTabs", []];
{
    _x params [["_eId", ""], ["_eLbl", ""], ["_eFn", {}]];
    if (_eId != "" && {_eLbl != ""}) then {
        _navTabs pushBack [toUpper _eId, _eLbl, _eFn];
    };
} forEach _extraTabs;

if (_isAdmin) then {
    _navTabs pushBack ["ADMIN", "HRUSTAFF (ADMIN)", {}];
};

private _navX   = _w * 0.022;
private _navY   = _h * 0.012;
private _navH   = _h * 0.062;
private _navGap = _w * 0.010;
private _navCnt = (count _navTabs) max 1;
private _navW   = ((_w * 0.956) - ((_navCnt - 1) * _navGap)) / _navCnt;

private _customRenderFn = {};
{
    _x params ["_tId", "_tLbl", "_tFn"];
    private _isAct = (_curPage == _tId);
    if (_isAct && {!(_tFn isEqualTo {})}) then { _customRenderFn = _tFn; };

    private _tx = _navX + (_forEachIndex * (_navW + _navGap));
    private _tb = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _tb ctrlSetText _tLbl;
    _tb ctrlSetPosition [_tx, _navY, _navW, _navH];
    if (_isAct) then {
        _tb ctrlSetBackgroundColor [0.16, 0.14, 0.10, 0.97];
        _tb ctrlSetTextColor [0.96, 0.93, 0.86, 1];
    } else {
        _tb ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.92];
        _tb ctrlSetTextColor [0.68, 0.72, 0.74, 1];
    };
    _tb setVariable ["HRU_NavTarget", _tId];
    _tb ctrlAddEventHandler ["ButtonClick", {
        params ["_c"];
        playSound "Click";
        [_c getVariable ["HRU_NavTarget", "OPERATOR"]] call HRU_ctab_fnc_switchTabPage;
    }];
    _tb ctrlCommit 0;

    private _uLine = _disp ctrlCreate ["HRU_RscAccentLine", -1, _grpCtrl];
    _uLine ctrlSetPosition [_tx, _navY + _navH - (_h * 0.004), _navW, _h * 0.004];
    _uLine ctrlSetBackgroundColor (if (_isAct) then { [0.714, 0.600, 0.443, 1] } else { [0.18, 0.22, 0.24, 0.65] });
    _uLine ctrlCommit 0;
} forEach _navTabs;

// Jesli aktywna jest dodatkowa zakladka z moda rozszerzen, wyrenderuj jej zawartosc w obszarze roboczym
if !(_customRenderFn isEqualTo {}) exitWith {
    if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText format ["HRUTAB // %1", _curPage]; };
    [_disp, _grpCtrl, _w, _h] call _customRenderFn;
};

// === STRONA: MODUL LOGISTYKI HRULOG ===
if (_curPage == "LOGI") exitWith {
    if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText "HRULOG // SYSTEM WSPARCIA LOGISTYCZNEGO"; };

    [_w * 0.022, _h * 0.092, _w * 0.455, _h * 0.880, "KREATOR ZLECENIA ZAOPATRZENIA"] call _fncCreateCard;
    [_w * 0.495, _h * 0.092, _w * 0.483, _h * 0.880, "KOLEJKA ZLECEŃ // REALIZACJA I ETA"] call _fncCreateCard;

    private _lblNew = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _lblNew ctrlSetPosition [_w * 0.038, _h * 0.150, _w * 0.422, _h * 0.045];
    _lblNew ctrlSetStructuredText parseText format [
        "<t size='0.72' color='#A89F91'>Zgłaszający: <t color='#F2ECE1'>%1</t>  |  Auto-Grid MGRS: <t color='#b69971'>%2</t></t>",
        groupId (group player), mapGridPosition player
    ];
    _lblNew ctrlCommit 0;

    private _cmbType = _disp ctrlCreate ["RscCombo", 84761, _grpCtrl];
    _cmbType ctrlSetPosition [_w * 0.038, _h * 0.205, _w * 0.422, _h * 0.058];
    _cmbType ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
    { _cmbType lbAdd _x; } forEach [
        "Skrzynka Zaopatrzeniowa",
        "Paliwo (Refuel)",
        "Naprawa Pojazdu",
        "Dozbrojenie Zmech / Panc",
        "Zaopatrzenie Medyczne / MEDEVAC"
    ];
    _cmbType lbSetCurSel (missionNamespace getVariable ["HRU_Logi_LastTypeIdx", 0]);
    _cmbType ctrlCommit 0;

    private _cmbItem = _disp ctrlCreate ["RscCombo", 84762, _grpCtrl];
    _cmbItem ctrlSetPosition [_w * 0.038, _h * 0.278, _w * 0.255, _h * 0.058];
    _cmbItem ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
    { _cmbItem lbAdd _x; } forEach [
        "Magazynki (Piechota)",
        "Amunicja RKM / KM",
        "Granaty / Dymy / Flary",
        "Rakiety AT / Granatnik",
        "Medykamenty (ACE / ACM)",
        "Amunicja Pojazd / Czołg",
        "Paliwo (Kanistry / Cysterna)",
        "Zestaw Naprawczy / Części",
        "Radia / Baterie / Sprzęt"
    ];
    _cmbItem lbSetCurSel 0;
    _cmbItem ctrlCommit 0;

    private _edQty = _disp ctrlCreate ["RscEdit", 84766, _grpCtrl];
    _edQty ctrlSetPosition [_w * 0.300, _h * 0.278, _w * 0.068, _h * 0.058];
    _edQty ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
    _edQty ctrlSetText "10";
    _edQty ctrlSetTooltip "Ilość sztuk";
    _edQty ctrlCommit 0;

    private _btnAdd = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
    _btnAdd ctrlSetText "+ Dodaj";
    _btnAdd ctrlSetPosition [_w * 0.375, _h * 0.278, _w * 0.085, _h * 0.058];
    _btnAdd ctrlAddEventHandler ["ButtonClick", {
        private _d = uiNamespace getVariable ["HRU_TabletDisplay", displayNull];
        if (isNull _d) exitWith {};
        private _cT = _d displayCtrl 84761;
        private _cI = _d displayCtrl 84762;
        private _eQ = _d displayCtrl 84766;
        missionNamespace setVariable ["HRU_Logi_LastTypeIdx", (lbCurSel _cT) max 0];
        private _itemName = _cI lbText ((lbCurSel _cI) max 0);
        private _qtyNum = (round (parseNumber (ctrlText _eQ))) max 1;
        private _cart = missionNamespace getVariable ["HRU_Logi_Cart", []];
        _cart pushBack format ["%1x %2", _qtyNum, _itemName];
        missionNamespace setVariable ["HRU_Logi_Cart", _cart];
        playSound "Click";
        ["LOGI"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnAdd ctrlCommit 0;

    private _cart = missionNamespace getVariable ["HRU_Logi_Cart", []];
    private _cartStr = if (count _cart > 0) then { _cart joinString ", " } else { "(Dodaj pozycje powyżej lub wpisz własne w uwagach)" };
    private _cartTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _cartTxt ctrlSetPosition [_w * 0.038, _h * 0.350, _w * 0.335, _h * 0.115];
    _cartTxt ctrlSetStructuredText parseText format [
        "<t size='0.72' color='#b69971'>KOSZYK ZAMÓWIENIA (%1):</t><br/><t size='0.70' color='#E0D8CC'>%2</t>",
        count _cart, _cartStr
    ];
    _cartTxt ctrlCommit 0;

    private _btnClr = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _btnClr ctrlSetText "Wyczyść";
    _btnClr ctrlSetPosition [_w * 0.380, _h * 0.355, _w * 0.080, _h * 0.055];
    _btnClr ctrlAddEventHandler ["ButtonClick", {
        missionNamespace setVariable ["HRU_Logi_Cart", []];
        playSound "Click";
        ["LOGI"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnClr ctrlCommit 0;

    private _cmbPrio = _disp ctrlCreate ["RscCombo", 84763, _grpCtrl];
    _cmbPrio ctrlSetPosition [_w * 0.038, _h * 0.478, _w * 0.422, _h * 0.058];
    _cmbPrio ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
    { _cmbPrio lbAdd _x; } forEach ["Priorytet: Rutynowy", "Priorytet: Pilny", "Priorytet: KRYTYCZNY"];
    _cmbPrio lbSetCurSel 0;
    _cmbPrio ctrlCommit 0;

    private _edNote = _disp ctrlCreate ["RscEdit", 84764, _grpCtrl];
    _edNote ctrlSetPosition [_w * 0.038, _h * 0.550, _w * 0.422, _h * 0.064];
    _edNote ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
    _edNote ctrlSetText "";
    _edNote ctrlSetTooltip "Dodatkowe pozycje lub uwagi (np. kaliber, kolor dymu, typ pojazdu)";
    _edNote ctrlCommit 0;

    private _btnSend = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
    _btnSend ctrlSetText "WYŚLIJ ZLECENIE LOGISTYCZNE (MGRS)";
    _btnSend ctrlSetPosition [_w * 0.038, _h * 0.632, _w * 0.422, _h * 0.085];
    _btnSend ctrlAddEventHandler ["ButtonClick", {
        private _d = uiNamespace getVariable ["HRU_TabletDisplay", displayNull];
        if (isNull _d) exitWith {};
        private _cT = _d displayCtrl 84761;
        private _cR = _d displayCtrl 84763;
        private _eN = _d displayCtrl 84764;
        private _tStr = _cT lbText ((lbCurSel _cT) max 0);
        private _rStr = _cR lbText ((lbCurSel _cR) max 0);
        private _nStr = ctrlText _eN;
        private _curCart = missionNamespace getVariable ["HRU_Logi_Cart", []];
        private _itemsJoined = if (count _curCart > 0) then { _curCart joinString ", " } else { "Wg uwag / standard" };
        private _p2d = [getPosASL player select 0, getPosASL player select 1];
        ["CREATE", player, [groupId (group player), mapGridPosition player, _tStr, _itemsJoined, _rStr, _nStr, _p2d]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];
        missionNamespace setVariable ["HRU_Logi_Cart", []];
        playSound "Click";
    }];
    _btnSend ctrlCommit 0;

    private _allReqs = missionNamespace getVariable ["HRU_Logi_Requests", []];
    private _doneReqs = _allReqs select {(_x getOrDefault ["status", ""]) == "ZREALIZOWANE"};
    private _avgMin = 0;
    if (count _doneReqs > 0) then {
        private _totS = 0;
        { _totS = _totS + (((_x getOrDefault ["completedSec", 0]) - (_x getOrDefault ["createdSec", 0])) max 0); } forEach _doneReqs;
        _avgMin = ((_totS / (count _doneReqs)) / 60) toFixed 1;
    };

    private _statTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _statTxt ctrlSetPosition [_w * 0.038, _h * 0.745, _w * 0.422, _h * 0.16];
    _statTxt ctrlSetStructuredText parseText format [
        "<t size='0.75' font='PuristaSemiBold' color='#b69971'>PODSUMOWANIE LOGISTYKI</t><br/>" +
        "<t size='0.72' color='#CFD8DC'>Łącznie: <t color='#FFFFFF'>%1</t>  |  Oczekujące/W drodze: <t color='#FFD54F'>%2</t></t><br/>" +
        "<t size='0.72' color='#CFD8DC'>Zrealizowane: <t color='#5CD669'>%3</t>  |  Śr. czas realizacji: <t color='#b69971'>%4 min</t></t>",
        count _allReqs, (count _allReqs) - (count _doneReqs), count _doneReqs, _avgMin
    ];
    _statTxt ctrlCommit 0;

    private _cmbQ = _disp ctrlCreate ["RscCombo", 84765, _grpCtrl];
    _cmbQ ctrlSetPosition [_w * 0.512, _h * 0.155, _w * 0.450, _h * 0.064];
    _cmbQ ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
    private _revReqs = +_allReqs;
    reverse _revReqs;
    {
        private _rid = _x getOrDefault ["id", 0];
        private _st  = _x getOrDefault ["status", "OCZEKUJE"];
        private _eta = _x getOrDefault ["etaMin", 0];
        private _etaS = if (_eta > 0 && {_st == "W DRODZE"}) then { format [" ETA %1m", _eta] } else { "" };
        private _ix = _cmbQ lbAdd format ["#%1 [%2%3] %4 — %5", _rid, _st, _etaS, _x getOrDefault ["squad", "?"], _x getOrDefault ["reqType", ""]];
        _cmbQ lbSetValue [_ix, _rid];
    } forEach _revReqs;
    if (count _revReqs == 0) then {
        private _ix = _cmbQ lbAdd "(Brak aktywnych zleceń logistycznych)";
        _cmbQ lbSetValue [_ix, -1];
    };
    private _selReqId = missionNamespace getVariable ["HRU_Logi_SelectedId", -1];
    private _curSelIdx = 0;
    for "_k" from 0 to ((lbSize _cmbQ) - 1) do {
        if ((_cmbQ lbValue _k) == _selReqId) exitWith { _curSelIdx = _k; };
    };
    _cmbQ lbSetCurSel _curSelIdx;
    _cmbQ ctrlAddEventHandler ["LBSelChanged", {
        params ["_c", "_i"];
        missionNamespace setVariable ["HRU_Logi_SelectedId", _c lbValue _i];
        ["LOGI"] call HRU_ctab_fnc_switchTabPage;
    }];
    _cmbQ ctrlCommit 0;

    private _chosenId = _cmbQ lbValue _curSelIdx;
    missionNamespace setVariable ["HRU_Logi_SelectedId", _chosenId];
    private _chosen = createHashMap;
    { if ((_x getOrDefault ["id", -2]) == _chosenId) exitWith { _chosen = _x; }; } forEach _allReqs;

    private _detTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _detTxt ctrlSetPosition [_w * 0.512, _h * 0.240, _w * 0.450, _h * 0.380];
    if (count _chosen > 0) then {
        private _cPack = if (_chosen getOrDefault ["chkPacked", false]) then { "<t color='#5CD669'>[OK] Spakowano</t>" } else { "<t color='#8D8477'>[  ] Spakowano</t>" };
        private _cEnr  = if (_chosen getOrDefault ["chkEnroute", false]) then { "<t color='#5CD669'>[OK] W drodze</t>" } else { "<t color='#8D8477'>[  ] W drodze</t>" };
        private _cDel  = if (_chosen getOrDefault ["chkDelivered", false]) then { "<t color='#5CD669'>[OK] Dostarczono</t>" } else { "<t color='#8D8477'>[  ] Dostarczono</t>" };
        private _etaVal = _chosen getOrDefault ["etaMin", 0];
        _detTxt ctrlSetStructuredText parseText format [
            "<t size='0.78' color='#E0D8CC'>Zlecił: <t color='#b69971'>%1 (%2)</t>  |  Grid: <t color='#FFFFFF'>%3</t></t><br/>" +
            "<t size='0.74' color='#CFD8DC'>Typ: %4  (%5)</t><br/>" +
            "<t size='0.74' color='#FFFFFF'>Pozycje: %6</t><br/>" +
            "<t size='0.72' color='#A89F91'>Uwagi: %7</t><br/>" +
            "<t size='0.76' color='#FFD54F'>Status: %8  |  ETA: %9 min  |  Realizuje: %10</t><br/><br/>" +
            "<t size='0.74'>CHECKLISTA:  %11   %12   %13</t>",
            _chosen getOrDefault ["requester", "?"], _chosen getOrDefault ["squad", "?"], _chosen getOrDefault ["grid", "------"],
            _chosen getOrDefault ["reqType", ""], _chosen getOrDefault ["priority", ""],
            _chosen getOrDefault ["itemsText", "-"],
            if ((_chosen getOrDefault ["note", ""]) != "") then { _chosen get "note" } else { "-" },
            _chosen getOrDefault ["status", "OCZEKUJE"], _etaVal,
            if ((_chosen getOrDefault ["assignedTo", ""]) != "") then { _chosen get "assignedTo" } else { "Brak" },
            _cPack, _cEnr, _cDel
        ];
    } else {
        _detTxt ctrlSetStructuredText parseText "<t size='0.76' color='#8D8477'>Wybierz zlecenie z listy powyżej lub utwórz nowe zlecenie po lewej stronie.</t>";
    };
    _detTxt ctrlCommit 0;

    if (count _chosen > 0) then {
        private _lblEta = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
        _lblEta ctrlSetPosition [_w * 0.512, _h * 0.650, _w * 0.105, _h * 0.064];
        _lblEta ctrlSetStructuredText parseText "<t size='0.74' color='#b69971'>ETA (min):</t>";
        _lblEta ctrlCommit 0;

        private _edEta = _disp ctrlCreate ["RscEdit", 84767, _grpCtrl];
        _edEta ctrlSetPosition [_w * 0.618, _h * 0.645, _w * 0.075, _h * 0.068];
        _edEta ctrlSetBackgroundColor [0.05, 0.07, 0.08, 0.96];
        private _curEta = _chosen getOrDefault ["etaMin", 0];
        _edEta ctrlSetText (if (_curEta > 0) then { str _curEta } else { "10" });
        _edEta ctrlCommit 0;

        private _bAccept = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
        _bAccept ctrlSetText "Przyjmij z ETA (+Marker)";
        _bAccept ctrlSetPosition [_w * 0.702, _h * 0.645, _w * 0.260, _h * 0.068];
        _bAccept setVariable ["HRU_ReqPos", _chosen getOrDefault ["pos", [0, 0]]];
        _bAccept setVariable ["HRU_ReqSquad", _chosen getOrDefault ["squad", "?"]];
        _bAccept ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            private _d = uiNamespace getVariable ["HRU_TabletDisplay", displayNull];
            private _rid = missionNamespace getVariable ["HRU_Logi_SelectedId", -1];
            private _etaNum = (round (parseNumber (ctrlText (_d displayCtrl 84767)))) max 1;
            ["SET_ETA", player, [_rid, _etaNum]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];

            private _rPos = _c getVariable ["HRU_ReqPos", [0, 0]];
            private _rSqd = _c getVariable ["HRU_ReqSquad", "?"];
            if ((_rPos select 0) != 0 || {(_rPos select 1) != 0}) then {
                private _mName = format ["HRU_LOGI_MKR_%1", _rid];
                deleteMarkerLocal _mName;
                private _m = createMarkerLocal [_mName, _rPos];
                _m setMarkerTypeLocal "mil_pickup";
                _m setMarkerColorLocal "ColorOrange";
                _m setMarkerTextLocal format ["[HRULOG #%1] %2 (ETA %3m)", _rid, _rSqd, _etaNum];
                systemChat format ["[HRULOG] Utworzono Twój prywatny znacznik na mapie dla zlecenia #%1 (%2).", _rid, _rSqd];
            };
            playSound "Click";
        }];
        _bAccept ctrlCommit 0;

        private _bCrate = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
        _bCrate ctrlSetText "Zespawnuj Skrzynkę (Baza)";
        _bCrate ctrlSetPosition [_w * 0.512, _h * 0.740, _w * 0.220, _h * 0.082];
        _bCrate setVariable ["HRU_ItemsStr", _chosen getOrDefault ["itemsText", ""]];
        _bCrate ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            ["SPAWN_CRATE", player, [missionNamespace getVariable ["HRU_Logi_SelectedId", -1], _c getVariable ["HRU_ItemsStr", ""]]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];
        }];
        _bCrate ctrlCommit 0;

        private _bDone = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
        _bDone ctrlSetText "[OK] ZREALIZOWANE";
        _bDone ctrlSetBackgroundColor [0.12, 0.34, 0.16, 0.96];
        _bDone ctrlSetPosition [_w * 0.742, _h * 0.740, _w * 0.220, _h * 0.082];
        _bDone ctrlAddEventHandler ["ButtonClick", {
            private _rid = missionNamespace getVariable ["HRU_Logi_SelectedId", -1];
            deleteMarkerLocal (format ["HRU_LOGI_MKR_%1", _rid]);
            ["COMPLETE", player, [_rid]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];
        }];
        _bDone ctrlCommit 0;
    };
};

// === STRONA: PANEL ADMINISTRACYJNY HRUSTAFF ===
if (_curPage == "ADMIN" && {_isAdmin}) exitWith {
    if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText "HRUSTAFF // PANEL ADMINISTRACYJNY"; };

    [_w * 0.022, _h * 0.092, _w * 0.425, _h * 0.880, "ZARZĄDZANIE OPERACJĄ // SERWER"] call _fncCreateCard;
    [_w * 0.465, _h * 0.092, _w * 0.513, _h * 0.880, "DIAGNOSTYKA I ZDALNE WSPARCIE GRACZY"] call _fncCreateCard;

    private _leftBtns = [
        ["SafeStart ON / START (10s)", "TOGGLE_SAFESTART"],
        ["Odtwórz Intro wszystkim", "PLAY_INTRO_ALL"],
        ["Podgląd Statystyk (LIVE)", "VIEW_STATS"],
        ["ENDEX (Zapisz Statystyki)", "ENDEX"],
        ["Get ZEUS (Przypisz Kuratora)", "GET_ZEUS"],
        ["Open ACE Arsenal", "OPEN_ARSENAL"],
        ["Wyczyść wraki i ciała (GC 5s)", "RUN_GC"]
    ];

    {
        _x params ["_lbl", "_cmd"];
        private _b = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
        _b ctrlSetText _lbl;
        _b ctrlSetBackgroundColor [0.06, 0.08, 0.10, 0.96];
        _b ctrlSetPosition [_w * 0.038, _h * (0.158 + (_forEachIndex * 0.112)), _w * 0.393, _h * 0.092];
        _b setVariable ["HRU_AdminCmd", _cmd];
        _b ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            [_c getVariable ["HRU_AdminCmd", ""]] call HRU_ctab_fnc_adminExecuteAction;
        }];
        _b ctrlCommit 0;
    } forEach _leftBtns;

    private _diag = missionNamespace getVariable ["HRU_Server_DiagStats", [round diag_fps, count allPlayers, 0]];
    _diag params ["_sFps", "_pCnt", "_aiCnt"];
    private _safeStr = if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) then { "<t color='#b69971'>AKTYWNY</t>" } else { "<t color='#5CD669'>ZDJĘTY (LIVE)</t>" };

    private _diagTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _diagTxt ctrlSetPosition [_w * 0.484, _h * 0.155, _w * 0.475, _h * 0.19];
    _diagTxt ctrlSetStructuredText parseText format [
        "<t size='0.82' color='#E0D8CC'>FPS Serwera: <t font='PuristaSemiBold' color='%1'>%2 FPS</t>   |   Gracze: <t color='#FFFFFF'>%3</t>   |   AI: <t color='#FFFFFF'>%4</t></t><br/>" +
        "<t size='0.80' color='#E0D8CC'>Faza SafeStart: %5</t><br/><br/>" +
        "<t size='0.76' font='PuristaSemiBold' color='#b69971'>WYBIERZ OPERATORA DO ZDALNEJ POMOCY:</t>",
        if (_sFps >= 25) then {"#5CD669"} else {"#FF8A65"},
        _sFps, _pCnt, _aiCnt, _safeStr
    ];
    _diagTxt ctrlCommit 0;

    private _plrCombo = _disp ctrlCreate ["RscCombo", 84750, _grpCtrl];
    _plrCombo ctrlSetPosition [_w * 0.484, _h * 0.345, _w * 0.475, _h * 0.066];
    _plrCombo ctrlSetBackgroundColor [0.05, 0.07, 0.09, 0.96];
    private _allPlrs = allPlayers select {!(_x isKindOf "HeadlessClient_F")};
    if (count _allPlrs == 0) then { _allPlrs = [player]; };
    {
        private _idx = _plrCombo lbAdd format ["%1 (%2)", name _x, groupId (group _x)];
        _plrCombo lbSetData [_idx, netId _x];
    } forEach _allPlrs;
    _plrCombo lbSetCurSel 0;
    _plrCombo ctrlCommit 0;

    private _supportBtns = [
        ["Wydaj wybranemu Radio SR + Zatyczki", "GIVE_BASICS"],
        ["Pełne Leczenie (ACE3 / ACM / KAT)", "FULL_HEAL"],
        ["Przenieś gracza do jego Dowódcy (SL)", "TP_TO_SL"],
        ["Teleportuj mnie do wybranego gracza", "TP_ME_TO_PLR"]
    ];

    {
        _x params ["_sLbl", "_sCmd"];
        private _sb = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
        _sb ctrlSetText _sLbl;
        _sb ctrlSetPosition [_w * 0.484, _h * (0.435 + (_forEachIndex * 0.105)), _w * 0.475, _h * 0.084];
        _sb setVariable ["HRU_AdminCmd", _sCmd];
        _sb ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            [_c getVariable ["HRU_AdminCmd", ""]] call HRU_ctab_fnc_adminExecuteAction;
        }];
        _sb ctrlCommit 0;
    } forEach _supportBtns;

    // Dodatkowe przyciski administracyjne rejestrowane przez mody rozszerzen (np. Zapis/Odczyt FOB z @HRU_Test_Core)
    private _extraAdminBtns = missionNamespace getVariable ["HRU_Ctab_ExtraAdminActions", []];
    if (count _extraAdminBtns > 0) then {
        private _eaCnt = (count _extraAdminBtns) min 2;
        private _eaW = (0.475 - ((_eaCnt - 1) * 0.015)) / _eaCnt;
        {
            _x params ["_eaLbl", "_eaCode"];
            private _eb = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
            _eb ctrlSetText _eaLbl;
            _eb ctrlSetBackgroundColor [0.16, 0.14, 0.09, 0.96];
            _eb ctrlSetPosition [_w * (0.484 + (_forEachIndex * (_eaW + 0.015))), _h * 0.865, _w * _eaW, _h * 0.080];
            _eb setVariable ["HRU_ExtraFn", _eaCode];
            _eb ctrlAddEventHandler ["ButtonClick", {
                params ["_c"];
                playSound "Click";
                call (_c getVariable ["HRU_ExtraFn", {}]);
            }];
            _eb ctrlCommit 0;
        } forEach (_extraAdminBtns select [0, 2]);
    };
};

// === STRONA DOMYSLNA: PANEL OPERATORA (HRUTAB — NOWY WYGLAD TAKTYCZNY ATAK) ===
if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText "HRUTAB // PANEL OPERATORA"; };

[_w * 0.022, _h * 0.092, _w * 0.455, _h * 0.752, "WYPOSAŻENIE OSOBISTE // SAMOPOMOC"] call _fncCreateCard;
[_w * 0.495, _h * 0.092, _w * 0.483, _h * 0.752, "KARTA OPERATORA // PROFIL TAKTYCZNY"] call _fncCreateCard;

// Sprawdzenie aktualnego wyposazenia gracza na zywo
private _assigned = assignedItems player;
private _allItems = (items player) + _assigned;
private _hasRadio = ({(_x find "TFAR_") == 0 || {_x == "ItemRadio"}} count _assigned) > 0;
private _hasNvg   = (hmd player != "") || {({"NVGoggles" in _x || {"nvg" in (toLower _x)}} count _allItems) > 0};
private _hasEar   = (player getVariable ["ace_hearing_earplugsIn", false]) || {"ACE_EarPlugs" in _allItems};
private _hasGps   = ("ItemGPS" in _assigned) || {"B_UavTerminal" in _assigned} || {"ACE_microDAGR" in _allItems} || {"ItemcTab" in _allItems} || {"ItemAndroid" in _allItems};
private _allowNvg = missionNamespace getVariable ["HRU_ctab_allowFreeNVG", true];

private _selfItems = [
    ["Radio Osobiste SR", "RADIO", "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\radio_ca.paa", _hasRadio, true],
    ["Noktowizja (NVG)", "NVG", "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\scout_ca.paa", _hasNvg, _allowNvg],
    ["Zatyczki Ochronne", "EARPLUGS", "\a3\ui_f\data\IGUI\Cfg\Actions\ico_ON_ca.paa", _hasEar, true],
    ["GPS / Terminal BFT", "GPS", "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\navigate_ca.paa", _hasGps, true]
];

{
    _x params ["_lbl", "_kind", "_icoPath", "_owned", "_enabled"];
    private _ry = _h * (0.162 + (_forEachIndex * 0.165));

    private _rowBg = _disp ctrlCreate ["HRU_RscPanel", -1, _grpCtrl];
    _rowBg ctrlSetPosition [_w * 0.038, _ry, _w * 0.423, _h * 0.138];
    _rowBg ctrlSetBackgroundColor [0.06, 0.08, 0.09, 0.94];
    _rowBg ctrlCommit 0;

    private _sideStripe = _disp ctrlCreate ["HRU_RscAccentLine", -1, _grpCtrl];
    _sideStripe ctrlSetPosition [_w * 0.038, _ry, _w * 0.0045, _h * 0.138];
    _sideStripe ctrlSetBackgroundColor (if (_owned) then { [0.36, 0.84, 0.41, 0.95] } else { [0.714, 0.600, 0.443, 0.85] });
    _sideStripe ctrlCommit 0;

    private _ico = _disp ctrlCreate ["RscPictureKeepAspect", -1, _grpCtrl];
    _ico ctrlSetText _icoPath;
    _ico ctrlSetTextColor (if (_owned) then { [0.36, 0.84, 0.41, 1] } else { [0.714, 0.600, 0.443, 1] });
    _ico ctrlSetPosition [_w * 0.052, _ry + (_h * 0.026), _w * 0.042, _h * 0.086];
    _ico ctrlCommit 0;

    private _stBadge = if (_owned) then {
        "<t color='#5CD669'>[W EKWIPUNKU]</t>"
    } else {
        if (_enabled) then { "<t color='#b69971'>[BRAK — DOSTĘPNE]</t>" } else { "<t color='#EF5350'>[ZABLOKOWANE W MISJI]</t>" }
    };

    private _rTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _rTxt ctrlSetPosition [_w * 0.102, _ry + (_h * 0.020), _w * 0.225, _h * 0.100];
    _rTxt ctrlSetStructuredText parseText format [
        "<t size='0.80' font='PuristaSemiBold' color='#F2ECE1'>%1</t><br/><t size='0.66'>%2</t>",
        _lbl, _stBadge
    ];
    _rTxt ctrlCommit 0;

    private _btnGet = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
    _btnGet ctrlSetText (if (_owned) then { "POBIERZ" } else { "WEŹ" });
    _btnGet ctrlSetPosition [_w * 0.335, _ry + (_h * 0.024), _w * 0.114, _h * 0.090];
    _btnGet ctrlEnable _enabled;
    _btnGet setVariable ["HRU_GearKind", _kind];
    _btnGet ctrlAddEventHandler ["ButtonClick", {
        params ["_c"];
        [_c getVariable ["HRU_GearKind", ""]] call HRU_ctab_fnc_giveEquipmentItem;
        ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnGet ctrlCommit 0;
} forEach _selfItems;

// Prawa karta: Profil Taktyczny + Bezposredni wybor koloru sekcji (Buddy Team)
private _grp = group player;
private _ldr = leader _grp;
private _reportTo = if (_ldr == player) then { "Platoon HQ / TOC" } else { name _ldr };
private _roleName = player getVariable ["HRU_Staging_RoleName", getText (configFile >> "CfgVehicles" >> typeOf player >> "displayName")];
private _teamCode = assignedTeam player;
if (_teamCode == "") then { _teamCode = "MAIN"; };

private _teamColorHex = switch (_teamCode) do {
    case "RED":    { "#EF5350" };
    case "GREEN":  { "#66BB6A" };
    case "BLUE":   { "#42A5F5" };
    case "YELLOW": { "#FFEE58" };
    default        { "#CFD8DC" };
};

private _buddies = ((units _grp) select {_x != player && {assignedTeam _x == _teamCode}}) apply { name _x };
private _kgNum = (loadAbs player) * 0.0453592;
private _kgStr = _kgNum toFixed 1;
private _kgCol = if (_kgNum > 42) then { "#EF5350" } else { if (_kgNum > 33) then { "#FFB74D" } else { "#5CD669" } };

private _infoCtrl = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
_infoCtrl ctrlSetPosition [_w * 0.515, _h * 0.158, _w * 0.443, _h * 0.465];
_infoCtrl ctrlSetStructuredText parseText format [
    "<t size='0.72' color='#8D99A0'>CALLSIGN ODDZIAŁU</t><t align='right' size='0.72' color='#8D99A0'>PRZEŁOŻONY (REPORT TO)</t><br/>" +
    "<t size='0.92' font='PuristaSemiBold' color='#b69971'>%1</t><t align='right' size='0.86' color='#F2ECE1'>%2</t><br/><br/>" +
    "<t size='0.72' color='#8D99A0'>FUNKCJA / ROLA</t><t align='right' size='0.72' color='#8D99A0'>OBCIĄŻENIE BOJOWE</t><br/>" +
    "<t size='0.86' color='#F2ECE1'>%3</t><t align='right' size='0.88' font='PuristaSemiBold' color='%4'>%5 kg</t><br/><br/>" +
    "<t size='0.72' color='#8D99A0'>ZESPÓŁ OGNIOWY (BUDDY TEAM):</t>  <t size='0.84' font='PuristaSemiBold' color='%6'>%7</t><br/>" +
    "<t size='0.72' color='#8D99A0'>SKŁAD TWOJEGO ZESPOŁU:</t><br/>" +
    "<t size='0.76' color='#CFD8DC'>%8</t>",
    toUpper (groupId _grp),
    _reportTo,
    _roleName,
    _kgCol,
    _kgStr,
    _teamColorHex,
    _teamCode,
    if (count _buddies > 0) then { _buddies joinString ", " } else { "Cała drużyna (MAIN)" }
];
_infoCtrl ctrlCommit 0;

// 5 bezposrednich przyciskow koloru Buddy Team (1 klikniecie zamiast przeklikiwania w kolko!)
private _lblTeamPick = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
_lblTeamPick ctrlSetPosition [_w * 0.515, _h * 0.648, _w * 0.443, _h * 0.042];
_lblTeamPick ctrlSetStructuredText parseText "<t size='0.70' font='PuristaMedium' color='#b69971'>USTAW KOLOR SEKCJI (BUDDY COLOR):</t>";
_lblTeamPick ctrlCommit 0;

private _teamDefs = [
    ["MAIN",   "MAIN", [0.16, 0.18, 0.20, 0.96]],
    ["RED",    "RED",  [0.44, 0.12, 0.12, 0.96]],
    ["GREEN",  "GRN",  [0.12, 0.36, 0.16, 0.96]],
    ["BLUE",   "BLU",  [0.10, 0.24, 0.46, 0.96]],
    ["YELLOW", "YEL",  [0.44, 0.36, 0.08, 0.96]]
];
private _tBtnW = 0.082 * _w;
private _tGap  = 0.008 * _w;
{
    _x params ["_tCode", "_tShort", "_tRgba"];
    private _tbx = (_w * 0.515) + (_forEachIndex * (_tBtnW + _tGap));
    private _btnT = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _btnT ctrlSetText _tShort;
    _btnT ctrlSetPosition [_tbx, _h * 0.698, _tBtnW, _h * 0.095];
    _btnT ctrlSetBackgroundColor _tRgba;
    if (_teamCode == _tCode) then {
        private _selLine = _disp ctrlCreate ["HRU_RscAccentLine", -1, _grpCtrl];
        _selLine ctrlSetPosition [_tbx, _h * 0.793, _tBtnW, _h * 0.006];
        _selLine ctrlSetBackgroundColor [1, 1, 1, 0.95];
        _selLine ctrlCommit 0;
    };
    _btnT setVariable ["HRU_TeamSet", _tCode];
    _btnT ctrlAddEventHandler ["ButtonClick", {
        params ["_c"];
        player assignTeam (_c getVariable ["HRU_TeamSet", "MAIN"]);
        playSound "Click";
        ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnT ctrlCommit 0;
} forEach _teamDefs;

// Dolny symetryczny pasek akcji (2 rowne przyciski 45.5% + 48.3% — ZERO pustej przerwy po HRUSTAFF!)
private _isSafe = missionNamespace getVariable ["HRU_SafeStart_Active", false];
private _btnLeftAction = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
_btnLeftAction ctrlSetBackgroundColor [0.18, 0.15, 0.10, 0.96];
_btnLeftAction ctrlSetPosition [_w * 0.022, _h * 0.864, _w * 0.455, _h * 0.105];
if (_isSafe && {_ldr == player}) then {
    _btnLeftAction ctrlSetText (if (_grp getVariable ["HRU_SafeStart_Ready", false]) then { "STATUS SEKCJI: GOTOWA [COFNIJ]" } else { "ZGŁOŚ GOTOWOŚĆ SEKCJI (READY CHECK)" });
    _btnLeftAction ctrlAddEventHandler ["ButtonClick", {
        [group player] call HRU_safestart_fnc_toggleSquadReady;
        ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
    }];
} else {
    _btnLeftAction ctrlSetText "ROZMIEŚĆ PRZY DOWÓDCY (JIP TELEPORT)";
    _btnLeftAction ctrlSetTooltip "Bezpieczny powrót do swojego Dowódcy Drużyny po dołączeniu JIP / respawnie.";
    _btnLeftAction ctrlAddEventHandler ["ButtonClick", {
        if (!isNil "HRU_qol_fnc_jipTeleportToLeader") then {
            closeDialog 0;
            [] spawn HRU_qol_fnc_jipTeleportToLeader;
        };
    }];
};
_btnLeftAction ctrlCommit 0;

private _btnOrbat = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
_btnOrbat ctrlSetText "SYNCHRONIZUJ INSYGNIA & PROFIL ORBAT";
_btnOrbat ctrlSetBackgroundColor [0.32, 0.26, 0.14, 0.96];
_btnOrbat ctrlSetPosition [_w * 0.495, _h * 0.864, _w * 0.483, _h * 0.105];
_btnOrbat ctrlAddEventHandler ["ButtonClick", {
    playSound "Click";
    [player] call HRU_main_fnc_applyUnitInsignia;
    private _hasStagingMod = (count ((missionNamespace getVariable ["HRU_Staging_Modules", []]) select {!isNull _x})) > 0;
    private _savedArgs = missionNamespace getVariable ["HRU_Staging_LastArgs", []];
    if ((missionNamespace getVariable ["HRU_SafeStart_Active", false]) && _hasStagingMod && {count _savedArgs > 0} && {!isNil "HRU_staging_fnc_openStaging"}) then {
        closeDialog 0;
        _savedArgs call HRU_staging_fnc_openStaging;
    } else {
        systemChat "[HRUTAB] Zsynchronizowano profil ORBAT i naszywkę jednostki HRU.";
    };
}];
_btnOrbat ctrlCommit 0;
