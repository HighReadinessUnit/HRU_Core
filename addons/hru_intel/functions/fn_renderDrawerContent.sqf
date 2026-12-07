/*
    HRU_intel_fnc_renderDrawerContent
    Rysuje zawartosc wysuwanego panelu na mapie [M]:
    - "PACKAGE": Briefing Operacyjny / Mission Package (w stylu dokumentu wojskowego)
    - "ORBAT":   Automatyczne drzewo ORBAT (LIVE) ze wszystkimi druzynami, ikonkami rang i sylwetkami broni (jak na zdj. 3!)
    - "INTEL":   Karty Objectives / Intel z obsluga osadzonych zdjec rozpoznania (+ powiekszanie na pelny ekran!) i centrowaniem mapy
*/

disableSerialization;
private _mapDisp = findDisplay 12;
if (isNull _mapDisp) exitWith {};

private _btnPkg   = _mapDisp displayCtrl 84201;
private _btnIntel = _mapDisp displayCtrl 84202;
private _btnOrbat = _mapDisp displayCtrl 84203;
private _drawer   = _mapDisp displayCtrl 84210;
if (isNull _drawer) exitWith {};

private _activeTab = missionNamespace getVariable ["HRU_Intel_ActiveTab", ""];
private _hasUnread = missionNamespace getVariable ["HRU_Intel_HasUnread", false];

_btnPkg ctrlSetBackgroundColor (if (_activeTab == "PACKAGE") then { [0.42, 0.34, 0.22, 1.0] } else { [0.22, 0.18, 0.12, 0.94] });
if (!isNull _btnOrbat) then {
    _btnOrbat ctrlSetBackgroundColor (if (_activeTab == "ORBAT") then { [0.42, 0.34, 0.22, 1.0] } else { [0.10, 0.10, 0.11, 0.94] });
};
if (_activeTab == "INTEL") then {
    _btnIntel ctrlSetBackgroundColor [0.42, 0.34, 0.22, 1.0];
} else {
    _btnIntel ctrlSetBackgroundColor (if (_hasUnread) then { [0.55, 0.32, 0.09, 0.96] } else { [0.10, 0.10, 0.11, 0.94] });
};

private _entries = (missionNamespace getVariable ["HRU_Intel_Entries", []]) select {
    private _s = _x getOrDefault ["side", sideUnknown];
    (_s isEqualTo sideUnknown) || {_s == side group player}
};
_btnIntel ctrlSetText (if (count _entries > 0) then {
    format ["Cele / Intel (%1)", count _entries]
} else {
    "Cele / Intel"
});

{ ctrlDelete _x; } forEach (allControls _mapDisp select {ctrlParentControlsGroup _x isEqualTo _drawer});

if (_activeTab == "") exitWith {
    _drawer ctrlShow false;
};

_drawer ctrlShow true;
private _panelW = (ctrlPosition _drawer) select 2;
private _innerW = _panelW - (0.016 * safezoneW);

// === ZAKLADKA 1: MISSION PACKAGE / BRIEFING ===
if (_activeTab == "PACKAGE") exitWith {
    private _presets = call HRU_main_fnc_getPresetsData;
    private _pkgTitle = _presets getOrDefault ["missionPackageTitle", "PAKIET OPERACYJNY"];
    private _perks    = _presets getOrDefault ["missionPackagePerks", []];
    private _squads   = _presets getOrDefault ["squads", []];

    private _sqInfo = if (count _squads > 0) then { _squads select 0 } else { createHashMap };
    private _vehCls = _sqInfo getOrDefault ["vehicleClass", ""];
    private _vehName = if (_vehCls != "" && {isClass (configFile >> "CfgVehicles" >> _vehCls)}) then {
        getText (configFile >> "CfgVehicles" >> _vehCls >> "displayName")
    } else { "Brak przypisanego pojazdu" };

    private _perksHtml = (_perks apply {
        format ["<t color='#b69971' font='PuristaSemiBold'>• %1</t><br/><t color='#D4CEC4'>%2</t>", _x param [0, ""], _x param [1, ""]]
    }) joinString "<br/><br/>";

    private _html = format [
        "<t size='1.02' font='PuristaSemiBold' color='#b69971'>%1</t><br/>" +
        "<t size='0.80' color='#A89F91'>Grupa: %2  |  SR: %3 MHz  |  LR: %4 MHz</t><br/>" +
        "<t size='0.82' color='#F2ECE1'>Pojazd etatowy: %5</t><br/><br/>" +
        "<t size='0.84' font='PuristaMedium' color='#FFFFFF'>WYTYCZNE I ZASOBY PAKIETU:</t><br/>%6",
        _pkgTitle,
        groupId (group player),
        _sqInfo getOrDefault ["srFreq", "60.0"],
        _sqInfo getOrDefault ["lrFreq", "50.0"],
        _vehName,
        _perksHtml
    ];

    private _hasIntro = count (missionNamespace getVariable ["HRU_Intro_Shots", []]) > 0;
    private _boxH = if (_hasIntro) then { 0.49 * safezoneH } else { 0.44 * safezoneH };

    private _bg = _mapDisp ctrlCreate ["HRU_RscPanel", -1, _drawer];
    _bg ctrlSetPosition [0, 0, _innerW, _boxH];
    _bg ctrlSetBackgroundColor [0.05, 0.05, 0.06, 0.95];
    _bg ctrlCommit 0;

    private _topL = _mapDisp ctrlCreate ["HRU_RscAccentLine", -1, _drawer];
    _topL ctrlSetPosition [0, 0, _innerW, 0.003 * safezoneH];
    _topL ctrlCommit 0;

    private _txt = _mapDisp ctrlCreate ["HRU_RscStructured", -1, _drawer];
    _txt ctrlSetPosition [0.01 * safezoneW, 0.014 * safezoneH, _innerW - (0.02 * safezoneW), 0.41 * safezoneH];
    _txt ctrlSetStructuredText parseText _html;
    _txt ctrlCommit 0;

    if (_hasIntro && {!isNil "HRU_safestart_fnc_playIntroSequence"}) then {
        private _btnReplay = _mapDisp ctrlCreate ["HRU_RscButtonTeal", -1, _drawer];
        _btnReplay ctrlSetText "Odtwórz Intro operacji ponownie";
        _btnReplay ctrlSetPosition [0.01 * safezoneW, 0.438 * safezoneH, _innerW - (0.02 * safezoneW), 0.036 * safezoneH];
        _btnReplay ctrlAddEventHandler ["ButtonClick", {
            openMap [false, false];
            [] spawn HRU_safestart_fnc_playIntroSequence;
        }];
        _btnReplay ctrlCommit 0;
    };
};

// === ZAKLADKA 2: ORBAT LIVE Z ROLAMI, RADIAMI TFAR (SR TYLKO DLA WLASNEJ DRUZYNY + LR DLA RTO) I SYLWETKAMI BRONI ===
if (_activeTab == "ORBAT") exitWith {
    private _mySide = side (group player);
    private _myGroup = group player;
    private _fGroups = allGroups select {
        side _x == _mySide && {count (units _x select {alive _x && {isPlayer _x || {_x in playableUnits} || {_x in (units group player)}}}) > 0}
    };

    private _fncExtractFreq = {
        params ["_raw"];
        if (isNil "_raw") exitWith { "" };
        if (_raw isEqualType "") exitWith {
            private _parts = (_raw splitString ",; ") select {_x != ""};
            if (count _parts > 0) then { _parts select 0 } else { "" };
        };
        if (_raw isEqualType []) exitWith {
            // TFAR array format: [activeCh, volume, [ch1, ch2, ...], ...] lub prosta tablica czestotliwosci
            if (count _raw >= 3 && {(_raw select 2) isEqualType []}) then {
                private _chIdx = (_raw select 0) max 0;
                private _chs = _raw select 2;
                if (count _chs > _chIdx) then { str (_chs select _chIdx) } else { "" };
            } else {
                if (count _raw > 0) then { str (_raw select 0) } else { "" };
            };
        };
        ""
    };

    private _grpColors = ["#b69971", "#EF5350", "#42A5F5", "#5CD669", "#FFB74D", "#AB47BC"];
    private _rankIcons = createHashMapFromArray [
        ["PRIVATE", "\a3\Ui_f\data\GUI\Cfg\Ranks\private_gs.paa"],
        ["CORPORAL", "\a3\Ui_f\data\GUI\Cfg\Ranks\corporal_gs.paa"],
        ["SERGEANT", "\a3\Ui_f\data\GUI\Cfg\Ranks\sergeant_gs.paa"],
        ["LIEUTENANT", "\a3\Ui_f\data\GUI\Cfg\Ranks\lieutenant_gs.paa"],
        ["CAPTAIN", "\a3\Ui_f\data\GUI\Cfg\Ranks\captain_gs.paa"],
        ["MAJOR", "\a3\Ui_f\data\GUI\Cfg\Ranks\major_gs.paa"],
        ["COLONEL", "\a3\Ui_f\data\GUI\Cfg\Ranks\colonel_gs.paa"]
    ];

    private _lines = [
        "<t size='0.96' font='PuristaSemiBold' color='#b69971'>ORBAT OPERACYJNY (LIVE)</t>",
        format ["<t size='0.70' color='#A89F91'>Skład, role, broń i radia TFAR (%1 grup | SR widoczne tylko dla Twojej sekcji)</t><br/>", count _fGroups]
    ];

    {
        private _g = _x;
        private _gCol = _grpColors select (_forEachIndex mod (count _grpColors));
        private _gUnits = (units _g) select {alive _x};

        // SR widoczne TYLKO dla wlasnej druzyny gracza (bez blokowania przechodzenia po kanalach TFAR!)
        private _srBadge = "";
        if (_g == _myGroup) then {
            private _srFreq = [_g getVariable ["tf_sw_frequency", nil]] call _fncExtractFreq;
            if (_srFreq == "") then { _srFreq = [(leader _g) getVariable ["tf_sw_frequency", nil]] call _fncExtractFreq; };
            if (_srFreq == "") then { _srFreq = [player getVariable ["tf_sw_frequency", nil]] call _fncExtractFreq; };
            if (_srFreq == "" && {!isNil "TFAR_fnc_activeSwRadio"} && {!isNil "TFAR_fnc_getSwFrequency"}) then {
                private _actSw = call TFAR_fnc_activeSwRadio;
                if (!isNil "_actSw" && {_actSw != ""}) then {
                    _srFreq = _actSw call TFAR_fnc_getSwFrequency;
                };
            };
            if (_srFreq != "") then {
                _srBadge = format ["  <t size='0.72' color='#5CD669'>[SR: %1 MHz]</t>", _srFreq];
            };
        };

        _lines pushBack format [
            "<t size='0.86' font='PuristaSemiBold' color='%1'>■ %2</t> <t size='0.70' color='#8D8477'>(%3 os.)</t>%4",
            _gCol, groupId _g, count _gUnits, _srBadge
        ];

        {
            private _u = _x;
            private _rIco = _rankIcons getOrDefault [rank _u, "\a3\Ui_f\data\GUI\Cfg\Ranks\private_gs.paa"];
            private _isLdr = (leader _g == _u);
            private _nCol = if (_isLdr) then { "#F5D652" } else { "#ECEFF1" };

            // Czytelna nazwa roli z 3DEN (np. D-ca, Medyk, RTO, Strzelec AT)
            private _rawRole = roleDescription _u;
            if (_rawRole != "") then {
                private _atIdx = _rawRole find "@";
                if (_atIdx >= 0) then { _rawRole = _rawRole select [0, _atIdx]; };
                private _parIdx = _rawRole find "(";
                if (_parIdx > 2) then { _rawRole = _rawRole select [0, _parIdx]; };
                _rawRole = trim _rawRole;
            };
            if (_rawRole == "") then {
                _rawRole = getText (configFile >> "CfgVehicles" >> typeOf _u >> "displayName");
            };

            // LR dla RTO / JTAC / Dowodcy lub kazdego z przypisanym LR w TFAR (3DEN Default LR-frequencies)
            private _lrBadge = "";
            private _lrFreq = [_u getVariable ["tf_lr_frequency", nil]] call _fncExtractFreq;
            if (_lrFreq == "" && {_isLdr || {(toLower _rawRole) find "rto" >= 0} || {(toLower _rawRole) find "jtac" >= 0}}) then {
                _lrFreq = [_g getVariable ["tf_lr_frequency", nil]] call _fncExtractFreq;
            };
            if (_lrFreq == "" && {_u == player} && {!isNil "TFAR_fnc_activeLrRadio"} && {!isNil "TFAR_fnc_getLrFrequency"}) then {
                private _actLr = call TFAR_fnc_activeLrRadio;
                if (!isNil "_actLr" && {count _actLr > 0}) then {
                    _lrFreq = _actLr call TFAR_fnc_getLrFrequency;
                };
            };
            if (_lrFreq != "") then {
                _lrBadge = format [" <t size='0.68' color='#FFD54F'>[LR: %1]</t>", _lrFreq];
            };

            private _wParts = [];
            private _pw = primaryWeapon _u;
            if (_pw != "") then {
                private _pwN = getText (configFile >> "CfgWeapons" >> _pw >> "displayName");
                private _pwP = getText (configFile >> "CfgWeapons" >> _pw >> "picture");
                _wParts pushBack format ["%1 <img size='1.05' image='%2'/>", _pwN, _pwP];
            };
            private _sw = secondaryWeapon _u;
            if (_sw != "") then {
                private _swN = getText (configFile >> "CfgWeapons" >> _sw >> "displayName");
                private _swP = getText (configFile >> "CfgWeapons" >> _sw >> "picture");
                _wParts pushBack format ["%1 <img size='1.00' image='%2'/>", _swN, _swP];
            };
            private _hg = handgunWeapon _u;
            if (_hg != "") then {
                private _hgP = getText (configFile >> "CfgWeapons" >> _hg >> "picture");
                _wParts pushBack format ["<img size='0.88' image='%1'/>", _hgP];
            };

            private _wStr = if (count _wParts > 0) then { format ["(%1)", _wParts joinString ", "] } else { "" };

            _lines pushBack format [
                "  <img size='0.80' color='%1' image='%2'/> <t size='0.76' color='%3'>%4</t> <t size='0.70' color='#b69971'>[%5]</t>%6 <t size='0.68' color='#B0BEC5'>%7</t>",
                _gCol, _rIco, _nCol, name _u, _rawRole, _lrBadge, _wStr
            ];
        } forEach _gUnits;

        _lines pushBack "";
    } forEach _fGroups;

    private _orbatHtml = _lines joinString "<br/>";
    private _bg = _mapDisp ctrlCreate ["HRU_RscPanel", -1, _drawer];
    _bg ctrlSetBackgroundColor [0.04, 0.04, 0.05, 0.95];

    private _txt = _mapDisp ctrlCreate ["HRU_RscStructured", -1, _drawer];
    _txt ctrlSetPosition [0.008 * safezoneW, 0.010 * safezoneH, _innerW - (0.016 * safezoneW), 0.72 * safezoneH];
    _txt ctrlSetStructuredText parseText _orbatHtml;
    private _reqH = ((ctrlTextHeight _txt) + (0.030 * safezoneH)) max (0.35 * safezoneH);
    _txt ctrlSetPosition [0.008 * safezoneW, 0.010 * safezoneH, _innerW - (0.016 * safezoneW), _reqH];
    _txt ctrlCommit 0;

    _bg ctrlSetPosition [0, 0, _innerW, _reqH + (0.020 * safezoneH)];
    _bg ctrlCommit 0;
};

// === ZAKLADKA 3: OBJECTIVES / INTEL (z obsluga zdjec rozpoznania i powiekszaniem!) ===
private _curY = 0;

if (count _entries == 0) exitWith {
    private _bg = _mapDisp ctrlCreate ["HRU_RscPanel", -1, _drawer];
    _bg ctrlSetPosition [0, 0, _innerW, 0.10 * safezoneH];
    _bg ctrlSetBackgroundColor [0.05, 0.05, 0.06, 0.95];
    _bg ctrlCommit 0;

    private _txt = _mapDisp ctrlCreate ["HRU_RscStructured", -1, _drawer];
    _txt ctrlSetPosition [0.01 * safezoneW, 0.02 * safezoneH, _innerW - (0.02 * safezoneW), 0.07 * safezoneH];
    _txt ctrlSetStructuredText parseText "<t color='#A89F91'>Brak aktywnych kart celów lub raportów wywiadowczych.</t>";
    _txt ctrlCommit 0;
};

private _reversed = +_entries;
reverse _reversed;

{
    private _id    = _x getOrDefault ["id", 1];
    private _title = _x getOrDefault ["title", "Cel"];
    private _body  = _x getOrDefault ["body", ""];
    private _grid  = _x getOrDefault ["grid", "------"];
    private _time  = _x getOrDefault ["timeStr", "00:00"];
    private _pos   = _x getOrDefault ["pos", []];
    private _img   = _x getOrDefault ["image", ""];
    private _hasImg = (_img != "");

    private _cardH = if (_hasImg) then { 0.285 * safezoneH } else { 0.145 * safezoneH };
    private _bg = _mapDisp ctrlCreate ["HRU_RscPanel", -1, _drawer];
    _bg ctrlSetPosition [0, _curY, _innerW, _cardH];
    _bg ctrlSetBackgroundColor [0.05, 0.05, 0.06, 0.95];
    _bg ctrlCommit 0;

    private _bar = _mapDisp ctrlCreate ["HRU_RscAccentLine", -1, _drawer];
    _bar ctrlSetPosition [0, _curY, 0.003 * safezoneW, _cardH];
    _bar ctrlCommit 0;

    private _txt = _mapDisp ctrlCreate ["HRU_RscStructured", -1, _drawer];
    _txt ctrlSetPosition [0.010 * safezoneW, _curY + (0.008 * safezoneH), _innerW - (0.020 * safezoneW), 0.092 * safezoneH];
    _txt ctrlSetStructuredText parseText format [
        "<t size='0.76' color='#b69971'>[%1] CEL #%2  //  GRID %3</t><br/>" +
        "<t size='0.92' font='PuristaSemiBold' color='#FFFFFF'>%4</t><br/>" +
        "<t size='0.78' color='#CFD8DC'>%5</t>",
        _time, _id, _grid, _title, _body
    ];
    _txt ctrlCommit 0;

    private _btnY = _curY + (0.103 * safezoneH);
    if (_hasImg) then {
        private _pic = _mapDisp ctrlCreate ["RscPictureKeepAspect", -1, _drawer];
        _pic ctrlSetText _img;
        _pic ctrlSetPosition [0.010 * safezoneW, _curY + (0.102 * safezoneH), _innerW - (0.020 * safezoneW), 0.135 * safezoneH];
        _pic ctrlCommit 0;

        private _zoomBtn = _mapDisp ctrlCreate ["HRU_RscButtonDark", -1, _drawer];
        _zoomBtn ctrlSetText "";
        _zoomBtn ctrlSetBackgroundColor [0, 0, 0, 0];
        _zoomBtn ctrlSetTooltip "Kliknij, aby powiększyć zdjęcie rozpoznania na pełny ekran";
        _zoomBtn ctrlSetPosition [0.010 * safezoneW, _curY + (0.102 * safezoneH), _innerW - (0.020 * safezoneW), 0.135 * safezoneH];
        _zoomBtn setVariable ["HRU_ZoomImg", _img];
        _zoomBtn setVariable ["HRU_ZoomTitle", _title];
        _zoomBtn ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            [_c getVariable ["HRU_ZoomImg", ""], _c getVariable ["HRU_ZoomTitle", "ROZPOZNANIE"]] call HRU_intel_fnc_openScreenViewer;
        }];
        _zoomBtn ctrlCommit 0;

        _btnY = _curY + (0.244 * safezoneH);
    };

    if (count _pos >= 2) then {
        private _btnLoc = _mapDisp ctrlCreate ["HRU_RscButtonTeal", -1, _drawer];
        _btnLoc ctrlSetText format ["Zlokalizuj na mapie (Grid %1)", _grid];
        _btnLoc ctrlSetPosition [0.010 * safezoneW, _btnY, _innerW - (0.020 * safezoneW), 0.032 * safezoneH];
        _btnLoc setVariable ["HRU_TargetPos", _pos];
        _btnLoc ctrlAddEventHandler ["ButtonClick", {
            params ["_ctrl"];
            private _p = _ctrl getVariable ["HRU_TargetPos", []];
            private _mapCtrl = (findDisplay 12) displayCtrl 51;
            if (!isNull _mapCtrl && {count _p >= 2}) then {
                _mapCtrl ctrlMapAnimAdd [0.45, 0.06, _p];
                ctrlMapAnimCommit _mapCtrl;
            };
        }];
        _btnLoc ctrlCommit 0;
    };

    _curY = _curY + _cardH + (0.008 * safezoneH);
} forEach _reversed;
