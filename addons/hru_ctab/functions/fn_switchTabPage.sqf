/*
    HRU_ctab_fnc_switchTabPage
    Buduje zawartosc ekranu tabletu HRUTAB (IDD 84700) dopasowana procentowo do wnetrza ekranu 2048x2048 cTab:
    - "OPERATOR" (samopomoc sprzetowa, karta ORBAT, Buddy Color, Rozmiesc przy dowodcy z potwierdzeniem)
    - "ADMIN"    (SafeStart, ENDEX, Get ZEUS, ACE Arsenal, Wyczysc GC, Diagnostyka FPS + Zdalna pomoc)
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

missionNamespace setVariable ["HRU_Ctab_CurrentPage", toUpper _page];
private _hdrTitle = _disp displayCtrl 84705;

// === STRONA 3: MODUL LOGISTYKI HRULOG (Kreator zamowienia z ilosciami, Checklista, Wlasne ETA + Prywatny znacznik na mapie) ===
if (toUpper _page == "LOGI") exitWith {
    if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText "HRULOG // SYSTEM WSPARCIA LOGISTYCZNEGO"; };

    // Lewa kolumna: Kreator zamowienia (wybor pozycji + ilosc + Dodaj)
    private _lblNew = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _lblNew ctrlSetPosition [_w * 0.03, _h * 0.02, _w * 0.42, _h * 0.085];
    _lblNew ctrlSetStructuredText parseText format [
        "<t size='0.86' font='PuristaSemiBold' color='#b69971'>NOWE ZLECENIE LOGISTYCZNE</t><br/>" +
        "<t size='0.70' color='#A89F91'>Jednostka: %1  |  Grid MGRS: <t color='#FFFFFF'>%2</t></t>",
        groupId (group player), mapGridPosition player
    ];
    _lblNew ctrlCommit 0;

    private _cmbType = _disp ctrlCreate ["RscCombo", 84761, _grpCtrl];
    _cmbType ctrlSetPosition [_w * 0.03, _h * 0.115, _w * 0.42, _h * 0.062];
    _cmbType ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
    { _cmbType lbAdd _x; } forEach [
        "Skrzynka Zaopatrzeniowa",
        "Paliwo (Refuel)",
        "Naprawa Pojazdu",
        "Dozbrojenie Zmech / Panc",
        "Zaopatrzenie Medyczne / MEDEVAC"
    ];
    _cmbType lbSetCurSel (missionNamespace getVariable ["HRU_Logi_LastTypeIdx", 0]);
    _cmbType ctrlCommit 0;

    // Wybor pozycji do koszyka + pole ilosci + przycisk Dodaj
    private _cmbItem = _disp ctrlCreate ["RscCombo", 84762, _grpCtrl];
    _cmbItem ctrlSetPosition [_w * 0.03, _h * 0.190, _w * 0.255, _h * 0.062];
    _cmbItem ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
    { _cmbItem lbAdd _x; } forEach [
        "Magazynki (Piechota)",
        "Amunicja RKM / KM",
        "Granaty / Dymy / Flary",
        "Rakiety AT / Granatnik",
        "Medykamenty (ACE Medical)",
        "Amunicja Pojazd / Czołg",
        "Paliwo (Kanistry / Cysterna)",
        "Zestaw Naprawczy / Części",
        "Radia / Baterie / Sprzęt"
    ];
    _cmbItem lbSetCurSel 0;
    _cmbItem ctrlCommit 0;

    private _edQty = _disp ctrlCreate ["RscEdit", 84766, _grpCtrl];
    _edQty ctrlSetPosition [_w * 0.292, _h * 0.190, _w * 0.068, _h * 0.062];
    _edQty ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
    _edQty ctrlSetText "10";
    _edQty ctrlSetTooltip "Ilość sztuk";
    _edQty ctrlCommit 0;

    private _btnAdd = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
    _btnAdd ctrlSetText "+ Dodaj";
    _btnAdd ctrlSetPosition [_w * 0.366, _h * 0.190, _w * 0.084, _h * 0.062];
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

    // Podglad dodanych pozycji w koszyku + przycisk Wyczysc
    private _cart = missionNamespace getVariable ["HRU_Logi_Cart", []];
    private _cartStr = if (count _cart > 0) then { _cart joinString ", " } else { "(Dodaj pozycje powyżej lub wpisz własne w uwagach)" };
    private _cartTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _cartTxt ctrlSetPosition [_w * 0.03, _h * 0.262, _w * 0.34, _h * 0.115];
    _cartTxt ctrlSetStructuredText parseText format [
        "<t size='0.72' color='#b69971'>ZAMÓWIONE POZYCJE (%1):</t><br/><t size='0.70' color='#E0D8CC'>%2</t>",
        count _cart, _cartStr
    ];
    _cartTxt ctrlCommit 0;

    private _btnClr = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _btnClr ctrlSetText "Wyczyść";
    _btnClr ctrlSetPosition [_w * 0.375, _h * 0.268, _w * 0.075, _h * 0.055];
    _btnClr ctrlAddEventHandler ["ButtonClick", {
        missionNamespace setVariable ["HRU_Logi_Cart", []];
        playSound "Click";
        ["LOGI"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnClr ctrlCommit 0;

    private _cmbPrio = _disp ctrlCreate ["RscCombo", 84763, _grpCtrl];
    _cmbPrio ctrlSetPosition [_w * 0.03, _h * 0.390, _w * 0.42, _h * 0.062];
    _cmbPrio ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
    { _cmbPrio lbAdd _x; } forEach ["Priorytet: Rutynowy", "Priorytet: Pilny", "Priorytet: KRYTYCZNY"];
    _cmbPrio lbSetCurSel 0;
    _cmbPrio ctrlCommit 0;

    private _edNote = _disp ctrlCreate ["RscEdit", 84764, _grpCtrl];
    _edNote ctrlSetPosition [_w * 0.03, _h * 0.465, _w * 0.42, _h * 0.068];
    _edNote ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
    _edNote ctrlSetText "";
    _edNote ctrlSetTooltip "Dodatkowe pozycje lub uwagi (np. kaliber, kolor dymu, typ pojazdu)";
    _edNote ctrlCommit 0;

    private _btnSend = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
    _btnSend ctrlSetText "Wyślij Zlecenie (Auto-Grid MGRS)";
    _btnSend ctrlSetPosition [_w * 0.03, _h * 0.550, _w * 0.42, _h * 0.088];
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

    // Statystyki logistyki pod formularzem
    private _allReqs = missionNamespace getVariable ["HRU_Logi_Requests", []];
    private _doneReqs = _allReqs select {(_x getOrDefault ["status", ""]) == "ZREALIZOWANE"};
    private _avgMin = 0;
    if (count _doneReqs > 0) then {
        private _totS = 0;
        { _totS = _totS + (((_x getOrDefault ["completedSec", 0]) - (_x getOrDefault ["createdSec", 0])) max 0); } forEach _doneReqs;
        _avgMin = ((_totS / (count _doneReqs)) / 60) toFixed 1;
    };

    private _statTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _statTxt ctrlSetPosition [_w * 0.03, _h * 0.66, _w * 0.42, _h * 0.17];
    _statTxt ctrlSetStructuredText parseText format [
        "<t size='0.78' font='PuristaSemiBold' color='#b69971'>STATYSTYKI LOGISTYKI</t><br/>" +
        "<t size='0.72' color='#CFD8DC'>Łącznie zleceń: <t color='#FFFFFF'>%1</t>  |  Aktywne: <t color='#FFD54F'>%2</t></t><br/>" +
        "<t size='0.72' color='#CFD8DC'>Zrealizowane: <t color='#5CD669'>%3</t>  |  Śr. czas: <t color='#b69971'>%4 min</t></t>",
        count _allReqs, (count _allReqs) - (count _doneReqs), count _doneReqs, _avgMin
    ];
    _statTxt ctrlCommit 0;

    // Prawa kolumna: Kolejka zlecen + Checklista + Wlasne ETA + Prywatny znacznik na mapie
    private _lblQ = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
    _lblQ ctrlSetPosition [_w * 0.48, _h * 0.02, _w * 0.49, _h * 0.06];
    _lblQ ctrlSetStructuredText parseText "<t size='0.86' font='PuristaSemiBold' color='#b69971'>KOLEJKA ZLECEŃ I CHECKLISTA</t>";
    _lblQ ctrlCommit 0;

    private _cmbQ = _disp ctrlCreate ["RscCombo", 84765, _grpCtrl];
    _cmbQ ctrlSetPosition [_w * 0.48, _h * 0.09, _w * 0.49, _h * 0.068];
    _cmbQ ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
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
        private _ix = _cmbQ lbAdd "(Brak zleceń logistycznych)";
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
    _detTxt ctrlSetPosition [_w * 0.48, _h * 0.175, _w * 0.49, _h * 0.375];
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

    // Przyciski realizacji dla Logistyka: reczne wpisanie ETA + prywatny znacznik na mapie TYLKO dla przyjmujacego!
    if (count _chosen > 0) then {
        private _lblEta = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
        _lblEta ctrlSetPosition [_w * 0.48, _h * 0.575, _w * 0.11, _h * 0.068];
        _lblEta ctrlSetStructuredText parseText "<t size='0.74' color='#b69971'>ETA (min):</t>";
        _lblEta ctrlCommit 0;

        private _edEta = _disp ctrlCreate ["RscEdit", 84767, _grpCtrl];
        _edEta ctrlSetPosition [_w * 0.59, _h * 0.570, _w * 0.085, _h * 0.072];
        _edEta ctrlSetBackgroundColor [0.06, 0.07, 0.08, 0.96];
        private _curEta = _chosen getOrDefault ["etaMin", 0];
        _edEta ctrlSetText (if (_curEta > 0) then { str _curEta } else { "10" });
        _edEta ctrlSetTooltip "Wpisz szacowany czas dojazdu/dolotu w minutach";
        _edEta ctrlCommit 0;

        private _bAccept = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
        _bAccept ctrlSetText "Przyjmij z ETA (+Znacznik na mapie)";
        _bAccept ctrlSetPosition [_w * 0.685, _h * 0.570, _w * 0.285, _h * 0.072];
        _bAccept setVariable ["HRU_ReqPos", _chosen getOrDefault ["pos", [0, 0]]];
        _bAccept setVariable ["HRU_ReqSquad", _chosen getOrDefault ["squad", "?"]];
        _bAccept ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            private _d = uiNamespace getVariable ["HRU_TabletDisplay", displayNull];
            private _rid = missionNamespace getVariable ["HRU_Logi_SelectedId", -1];
            private _etaNum = (round (parseNumber (ctrlText (_d displayCtrl 84767)))) max 1;
            ["SET_ETA", player, [_rid, _etaNum]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];

            // Prywatny znacznik na mapie widoczny TYLKO dla logistyka przyjmujacego zlecenie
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
        _bCrate ctrlSetPosition [_w * 0.48, _h * 0.665, _w * 0.24, _h * 0.082];
        _bCrate setVariable ["HRU_ItemsStr", _chosen getOrDefault ["itemsText", ""]];
        _bCrate ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            ["SPAWN_CRATE", player, [missionNamespace getVariable ["HRU_Logi_SelectedId", -1], _c getVariable ["HRU_ItemsStr", ""]]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];
        }];
        _bCrate ctrlCommit 0;

        private _bDone = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
        _bDone ctrlSetText "[OK] ZREALIZOWANE";
        _bDone ctrlSetBackgroundColor [0.12, 0.34, 0.16, 0.96];
        _bDone ctrlSetPosition [_w * 0.73, _h * 0.665, _w * 0.24, _h * 0.082];
        _bDone ctrlAddEventHandler ["ButtonClick", {
            private _rid = missionNamespace getVariable ["HRU_Logi_SelectedId", -1];
            deleteMarkerLocal (format ["HRU_LOGI_MKR_%1", _rid]);
            ["COMPLETE", player, [_rid]] remoteExecCall ["HRU_ctab_fnc_serverLogiAction", 2];
        }];
        _bDone ctrlCommit 0;
    };

    private _btnBack = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _btnBack ctrlSetText "Powrót do HRUTAB";
    _btnBack ctrlSetBackgroundColor [0.42, 0.16, 0.14, 0.95];
    _btnBack ctrlSetPosition [_w * 0.68, _h * 0.85, _w * 0.29, _h * 0.10];
    _btnBack ctrlAddEventHandler ["ButtonClick", {
        playSound "Click";
        ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnBack ctrlCommit 0;
};
if (toUpper _page == "ADMIN" && {call HRU_ctab_fnc_isAdminUser}) exitWith {
    if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText "HRUSTAFF // PANEL ADMINISTRACYJNY"; };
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
        _b ctrlSetBackgroundColor [0.06, 0.08, 0.10, 0.94];
        _b ctrlSetPosition [_w * 0.04, _h * (0.04 + (_forEachIndex * 0.115)), _w * 0.38, _h * 0.088];
        _b setVariable ["HRU_AdminCmd", _cmd];
        _b ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            [_c getVariable ["HRU_AdminCmd", ""]] call HRU_ctab_fnc_adminExecuteAction;
        }];
        _b ctrlCommit 0;
    } forEach _leftBtns;

    private _diag = missionNamespace getVariable ["HRU_Server_DiagStats", [round diag_fps, count allPlayers, 0]];
    _diag params ["_sFps", "_pCnt", "_aiCnt"];
    private _safeStr = if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) then { "<t color='#b69971'>AKTYWNY</t>" } else { "<t color='#E0D8CC'>ZDJĘTY (LIVE)</t>" };

    private _diagTxt = _disp displayCtrl 84711;
    if (isNull _diagTxt) then { _diagTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl]; };
    _diagTxt ctrlSetPosition [_w * 0.46, _h * 0.06, _w * 0.50, _h * 0.23];
    _diagTxt ctrlSetStructuredText parseText format [
        "<t size='0.90' font='PuristaSemiBold' color='#b69971'>DIAGNOSTYKA SERWERA // HRUSTAFF</t><br/>" +
        "<t size='0.82' color='#E0D8CC'>FPS Serwera: <t color='%1'>%2 FPS</t>  |  Graczy: %3  |  AI: %4</t><br/>" +
        "<t size='0.82' color='#E0D8CC'>Status SafeStart: %5</t><br/><br/>" +
        "<t size='0.82' font='PuristaMedium' color='#b69971'>ZDALNE WSPARCIE OPERATORA:</t>",
        if (_sFps >= 25) then {"#b69971"} else {"#FF8A65"},
        _sFps, _pCnt, _aiCnt, _safeStr
    ];
    _diagTxt ctrlCommit 0;

    private _plrCombo = _disp ctrlCreate ["RscCombo", 84750, _grpCtrl];
    _plrCombo ctrlSetPosition [_w * 0.46, _h * 0.31, _w * 0.50, _h * 0.070];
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
        ["Pełne Leczenie (ACE3 + KAT Medical)", "FULL_HEAL"],
        ["Przenieś gracza do jego Dowódcy (SL)", "TP_TO_SL"],
        ["Teleportuj mnie do wybranego gracza", "TP_ME_TO_PLR"]
    ];

    {
        _x params ["_sLbl", "_sCmd"];
        private _sb = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
        _sb ctrlSetText _sLbl;
        _sb ctrlSetPosition [_w * 0.46, _h * (0.40 + (_forEachIndex * 0.095)), _w * 0.50, _h * 0.075];
        _sb setVariable ["HRU_AdminCmd", _sCmd];
        _sb ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            [_c getVariable ["HRU_AdminCmd", ""]] call HRU_ctab_fnc_adminExecuteAction;
        }];
        _sb ctrlCommit 0;
    } forEach _supportBtns;

    private _btnBack = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _btnBack ctrlSetText "Powrót";
    _btnBack ctrlSetBackgroundColor [0.72, 0.16, 0.12, 0.96];
    _btnBack ctrlSetPosition [_w * 0.68, _h * 0.85, _w * 0.28, _h * 0.10];
    _btnBack ctrlAddEventHandler ["ButtonClick", {
        playSound "Click";
        ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnBack ctrlCommit 0;
};

// --- STRONA 1: PANEL OPERATORA (HRUTAB) ---
if (!isNull _hdrTitle) then { _hdrTitle ctrlSetText "HRUTAB // PANEL OPERATORA"; };
private _selfItems = [
    ["Pobierz Radio SR", "RADIO"],
    ["Pobierz Noktowizję", "NVG"],
    ["Pobierz Zatyczki", "EARPLUGS"],
    ["Pobierz GPS / DAGR", "GPS"]
];

{
    _x params ["_lbl", "_kind"];
    private _b = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
    _b ctrlSetText _lbl;
    _b ctrlSetBackgroundColor [0.06, 0.08, 0.10, 0.94];
    _b ctrlSetPosition [_w * 0.14, _h * (0.08 + (_forEachIndex * 0.165)), _w * 0.34, _h * 0.115];
    _b setVariable ["HRU_GearKind", _kind];
    _b ctrlAddEventHandler ["ButtonClick", {
        params ["_c"];
        [_c getVariable ["HRU_GearKind", ""]] call HRU_ctab_fnc_giveEquipmentItem;
    }];
    _b ctrlCommit 0;
} forEach _selfItems;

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
private _kg = ((loadAbs player) * 0.0453592) toFixed 1;

private _infoCtrl = _disp ctrlCreate ["HRU_RscStructured", -1, _grpCtrl];
_infoCtrl ctrlSetPosition [_w * 0.56, _h * 0.07, _w * 0.40, _h * 0.62];
_infoCtrl ctrlSetStructuredText parseText format [
    "<t size='0.82' color='#A89F91'>Callsign</t><br/>" +
    "<t size='0.90' font='PuristaSemiBold' color='#b69971'>%1</t><br/><br/>" +
    "<t size='0.82' color='#A89F91'>Przełożony (Report To)</t><br/>" +
    "<t size='0.86' color='#b69971'>%2</t><br/><br/>" +
    "<t size='0.82' color='#A89F91'>Rola / Waga</t><br/>" +
    "<t size='0.86' color='#b69971'>%3 (%4 kg)</t><br/><br/>" +
    "<t size='0.82' color='#A89F91'>Kolor Sekcji (Buddy Color)</t><br/>" +
    "<t size='0.90' font='PuristaSemiBold' color='%5'>%6</t><br/><br/>" +
    "<t size='0.82' color='#A89F91'>Skład Twojej Sekcji</t><br/>" +
    "<t size='0.78' color='#E0D8CC'>%7</t>",
    toUpper (groupId _grp),
    _reportTo,
    _roleName,
    _kg,
    _teamColorHex,
    _teamCode,
    if (count _buddies > 0) then { _buddies joinString ", " } else { "Cała drużyna" }
];
_infoCtrl ctrlCommit 0;

private _btnColor = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
_btnColor ctrlSetText "Zmień kolor Buddy Team";
_btnColor ctrlSetPosition [_w * 0.56, _h * 0.70, _w * 0.36, _h * 0.072];
_btnColor ctrlAddEventHandler ["ButtonClick", {
    private _teams = ["MAIN", "RED", "GREEN", "BLUE", "YELLOW"];
    private _cur = assignedTeam player;
    private _nxt = _teams select (((_teams find _cur) + 1) mod (count _teams));
    player assignTeam _nxt;
    playSound "Click";
    ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
}];
_btnColor ctrlCommit 0;

private _isSafe = missionNamespace getVariable ["HRU_SafeStart_Active", false];
private _btnLeftAction = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
_btnLeftAction ctrlSetBackgroundColor [0.24, 0.20, 0.14, 0.95];
_btnLeftAction ctrlSetPosition [_w * 0.04, _h * 0.85, _w * 0.32, _h * 0.10];
if (_isSafe && {leader _grp == player}) then {
    _btnLeftAction ctrlSetText (if (_grp getVariable ["HRU_SafeStart_Ready", false]) then { "Sekcja: GOTOWA" } else { "Ready Check" });
    _btnLeftAction ctrlAddEventHandler ["ButtonClick", {
        [group player] call HRU_safestart_fnc_toggleSquadReady;
        ["OPERATOR"] call HRU_ctab_fnc_switchTabPage;
    }];
} else {
    _btnLeftAction ctrlSetText "Rozmieść przy dowódcy";
    _btnLeftAction ctrlSetTooltip "Przenieś się bezpiecznie do swojego Dowódcy Drużyny (wymaga potwierdzenia).";
    _btnLeftAction ctrlAddEventHandler ["ButtonClick", {
        if (!isNil "HRU_qol_fnc_jipTeleportToLeader") then {
            closeDialog 0;
            [] spawn HRU_qol_fnc_jipTeleportToLeader;
        };
    }];
};
_btnLeftAction ctrlCommit 0;

private _btnLogi = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
_btnLogi ctrlSetText "Logistyka (HRULOG)";
_btnLogi ctrlSetBackgroundColor [0.18, 0.20, 0.14, 0.96];
_btnLogi ctrlSetPosition [_w * 0.04, _h * 0.75, _w * 0.32, _h * 0.082];
_btnLogi ctrlAddEventHandler ["ButtonClick", {
    playSound "Click";
    ["LOGI"] call HRU_ctab_fnc_switchTabPage;
}];
_btnLogi ctrlCommit 0;

if (call HRU_ctab_fnc_isAdminUser) then {
    private _btnAdmin = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _grpCtrl];
    _btnAdmin ctrlSetText "HRUSTAFF";
    _btnAdmin ctrlSetBackgroundColor [0.30, 0.24, 0.16, 0.96];
    _btnAdmin ctrlSetPosition [_w * 0.41, _h * 0.85, _w * 0.24, _h * 0.10];
    _btnAdmin ctrlAddEventHandler ["ButtonClick", {
        playSound "Click";
        ["ADMIN"] call HRU_ctab_fnc_switchTabPage;
    }];
    _btnAdmin ctrlCommit 0;
};

private _btnOrbat = _disp ctrlCreate ["HRU_RscButtonDark", -1, _grpCtrl];
_btnOrbat ctrlSetText "Load ORBAT";
_btnOrbat ctrlSetBackgroundColor [0.55, 0.46, 0.22, 0.96];
_btnOrbat ctrlSetPosition [_w * 0.69, _h * 0.85, _w * 0.27, _h * 0.10];
_btnOrbat ctrlAddEventHandler ["ButtonClick", {
    playSound "Click";
    [player] call HRU_main_fnc_applyUnitInsignia;
    if (missionNamespace getVariable ["HRU_SafeStart_Active", false] && {!isNil "HRU_staging_fnc_openStaging"}) then {
        closeDialog 0;
        private _args = missionNamespace getVariable ["HRU_Staging_LastArgs", []];
        _args call HRU_staging_fnc_openStaging;
    } else {
        systemChat "[HRUTAB] Zsynchronizowano profil ORBAT i insygnia HRU.";
    };
}];
_btnOrbat ctrlCommit 0;
