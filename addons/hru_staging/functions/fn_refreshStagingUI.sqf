/*
    HRU_staging_fnc_refreshStagingUI
    Dynamicznie rysuje interfejs HRU_StagingDialog (IDD 84100):
    - Tryb "LINEUP": przesuwanie kamery po 1 operatorze (< W lewo [A] / W prawo [D] >) + zielone ptaszki gotowosci
    - Tryb "VEHICLES": czysty podglad stojacych na ziemi pojazdow druzyny (1-3) z TAKIM SAMYM przesuwaniem po kolei
      z pojazdu na pojazd (< Poprzedni pojazd [A] / Nastepny pojazd [D] >) oraz kartami parametrow kazdego pojazdu!
*/

disableSerialization;
params [["_animateCam", false, [false]]];

private _disp = uiNamespace getVariable ["HRU_StagingDisplay", displayNull];
if (isNull _disp) exitWith {};

private _presets = call HRU_main_fnc_getPresetsData;
private _roles   = _presets getOrDefault ["roles", []];
private _grp     = group player;
private _squadUnits = units _grp;

// 1. Gorny pasek MISSION PACKAGE + Lista 1-3 Pojazdow Druzyny
private _pkgTitle = _presets getOrDefault ["missionPackageTitle", "MISSION PACKAGE"];
private _perks    = _presets getOrDefault ["missionPackagePerks", []];
private _perkNames = _perks apply { _x param [0, ""] };
private _perkTipLines = _perks apply { format ["%1: %2", _x param [0, ""], _x param [1, ""]] };

private _vehSpecs = missionNamespace getVariable ["HRU_Staging_VehSpecs", []];
private _vehPositions = missionNamespace getVariable ["HRU_Staging_VehPositions", []];
private _vehCount = count _vehSpecs;
private _vehNames = _vehSpecs apply {
    private _c = _x param [0, ""];
    getText (configFile >> "CfgVehicles" >> _c >> "displayName")
};
private _vehDisplayName = if (_vehCount > 0) then { _vehNames joinString "  +  " } else { "Brak (Desant pieszy)" };

private _ctrlTop = _disp displayCtrl 84102;
_ctrlTop ctrlSetStructuredText parseText format [
    "<t size='0.78' color='#A89F91'>%1  //  POJAZDY DRUŻYNY (%4): <t color='#b69971'>%2</t></t><br/><t size='0.94' color='#F2ECE1'>%3</t>",
    _pkgTitle,
    _vehDisplayName,
    _perkNames joinString "   <t color='#6D6354'>|</t>   ",
    _vehCount
];
_ctrlTop ctrlSetTooltip (_perkTipLines joinString "\n");

// 2. Naglowek druzyny i licznik gotowosci
private _ctrlSub = _disp displayCtrl 84103;
_ctrlSub ctrlSetText format ["%1 / STAGING", toUpper (groupId _grp)];

private _humanSquad = _squadUnits select {isPlayer _x};
if (count _humanSquad == 0) then { _humanSquad = [player]; };
private _readyCount = {_x getVariable ["HRU_Staging_Ready", false]} count _humanSquad;

private _ctrlReady = _disp displayCtrl 84104;
_ctrlReady ctrlSetText format ["Gotowych: %1 / %2 | Wybierz zestaw", _readyCount, count _humanSquad];

// 3. Lista rol (LIMITED ROLES oraz UNLIMITED ROLES)
private _rolesGrp = _disp displayCtrl 84110;
{ ctrlDelete _x; } forEach (allControls _disp select {ctrlParentControlsGroup _x isEqualTo _rolesGrp});

private _myRoleId = player getVariable ["HRU_Staging_RoleId", ""];
private _curY = 0.004 * safezoneH;
private _rowH = 0.034 * safezoneH;
private _gapY = 0.005 * safezoneH;
private _fullW = 0.212 * safezoneW;

private _fncAddCategory = {
    params ["_catLabel", "_roleList"];
    if (count _roleList == 0) exitWith {};

    private _hdr = _disp ctrlCreate ["HRU_RscLabelMuted", -1, _rolesGrp];
    _hdr ctrlSetText _catLabel;
    _hdr ctrlSetPosition [0, _curY, _fullW, 0.022 * safezoneH];
    _hdr ctrlCommit 0;
    _curY = _curY + (0.024 * safezoneH);

    {
        private _rId    = _x getOrDefault ["roleId", ""];
        private _rName  = _x getOrDefault ["displayName", _rId];
        private _rMax   = _x getOrDefault ["maxCount", -1];
        private _taken  = {(_x getVariable ["HRU_Staging_RoleId", ""]) == _rId} count _squadUnits;
        private _isMine = (_myRoleId == _rId);

        private _btnW = _fullW * 0.68;
        private _cntW = _fullW * 0.30;

        private _btn = _disp ctrlCreate ["HRU_RscButtonDark", -1, _rolesGrp];
        _btn ctrlSetText _rName;
        _btn ctrlSetPosition [0, _curY, _btnW, _rowH];
        if (_isMine) then {
            _btn ctrlSetBackgroundColor [0.22, 0.18, 0.12, 0.96];
        };
        if (_rMax > 0 && {_taken >= _rMax} && {!_isMine}) then {
            _btn ctrlEnable false;
        };
        _btn setVariable ["HRU_RoleId", _rId];
        _btn ctrlAddEventHandler ["ButtonClick", {
            params ["_ctrl"];
            [_ctrl getVariable ["HRU_RoleId", ""], false] call HRU_staging_fnc_selectRole;
        }];
        _btn ctrlCommit 0;

        if (_isMine) then {
            private _bar = _disp ctrlCreate ["HRU_RscAccentLine", -1, _rolesGrp];
            _bar ctrlSetPosition [0, _curY, 0.003 * safezoneW, _rowH];
            _bar ctrlCommit 0;
        };

        private _cntBox = _disp ctrlCreate ["HRU_RscPanel", -1, _rolesGrp];
        _cntBox ctrlSetPosition [_btnW + (_fullW * 0.02), _curY, _cntW, _rowH];
        _cntBox ctrlSetBackgroundColor [0.09, 0.09, 0.09, 0.88];
        _cntBox ctrlCommit 0;

        private _cntTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _rolesGrp];
        _cntTxt ctrlSetPosition [_btnW + (_fullW * 0.02), _curY + (0.005 * safezoneH), _cntW, _rowH];
        private _limitStr = if (_rMax > 0) then {
            format ["<t align='center' size='0.88' color='#F2ECE1'>%1 / %2</t>", _taken, _rMax]
        } else {
            "<t align='center' size='0.80' color='#9E9587'>Unlimited</t>"
        };
        _cntTxt ctrlSetStructuredText parseText _limitStr;
        _cntTxt ctrlCommit 0;

        _curY = _curY + _rowH + _gapY;
    } forEach _roleList;

    _curY = _curY + (0.010 * safezoneH);
};

["LIMITED ROLES", _roles select {(_x getOrDefault ["category", ""]) == "LIMITED"}] call _fncAddCategory;
["UNLIMITED ROLES", _roles select {(_x getOrDefault ["category", "UNLIMITED"]) != "LIMITED"}] call _fncAddCategory;

// 4. Przyciski lewego panelu (bez znaku Unicode U+2713 w zwyklym RscButton, bo czcionka Purista go nie wyswietla)
private _btnReadyToggle = _disp displayCtrl 84119;
private _amReady = player getVariable ["HRU_Staging_Ready", false];
if (!isNull _btnReadyToggle) then {
    if (_amReady) then {
        _btnReadyToggle ctrlSetText "[OK] GOTOWY (Kliknij, by cofnąć)";
        _btnReadyToggle ctrlSetBackgroundColor [0.12, 0.34, 0.16, 0.96];
        _btnReadyToggle ctrlSetTextColor [0.36, 0.92, 0.42, 1];
    } else {
        _btnReadyToggle ctrlSetText "[  ] Oznacz gotowość (Ready)";
        _btnReadyToggle ctrlSetBackgroundColor [0.10, 0.10, 0.10, 0.92];
        _btnReadyToggle ctrlSetTextColor [0.94, 0.92, 0.88, 1];
    };
};

private _btnDeploy = _disp displayCtrl 84120;
_btnDeploy ctrlSetText "Wejdź do gry (Poruszaj się)";

private _btnGadget = _disp displayCtrl 84121;
private _gadgetHolder = objNull;
{
    if (_x getVariable ["HRU_Staging_HasTeamGadget", false]) exitWith { _gadgetHolder = _x; };
} forEach _squadUnits;

private _myRoleMap = createHashMap;
{
    if ((_x getOrDefault ["roleId", ""]) == _myRoleId) exitWith { _myRoleMap = _x; };
} forEach _roles;
private _canTakeGadget = _myRoleMap getOrDefault ["canTakeTeamGadget", true];

_btnGadget ctrlSetTooltip (_presets getOrDefault ["teamGadgetTooltip", ""]);
if (_gadgetHolder isEqualTo player) then {
    _btnGadget ctrlSetText "Pakiet specjalny: POBRANY (Oddaj)";
    _btnGadget ctrlEnable true;
} else {
    if (!isNull _gadgetHolder) then {
        _btnGadget ctrlSetText format ["Pakiet specjalny: %1", name _gadgetHolder];
        _btnGadget ctrlEnable false;
    } else {
        _btnGadget ctrlSetText "Pobierz pakiet specjalny drużyny";
        _btnGadget ctrlEnable _canTakeGadget;
    };
};

private _btnArsenal = _disp displayCtrl 84122;
_btnArsenal ctrlShow (missionNamespace getVariable ["HRU_staging_allowArsenal", true]);

// 5. prawa strefa podgladu: Tryb SZEREGU OPERATOROW ("LINEUP") vs Tryb POJAZDOW DRUZYNY ("VEHICLES")
private _cardsGrp = _disp displayCtrl 84130;
{ ctrlDelete _x; } forEach (allControls _disp select {ctrlParentControlsGroup _x isEqualTo _cardsGrp});

private _slotEntries = missionNamespace getVariable ["HRU_Staging_SlotEntries", []];
private _numSlots = count _slotEntries;
if (_numSlots == 0) exitWith {};

private _camMode = missionNamespace getVariable ["HRU_Staging_CamMode", "LINEUP"];
if (_camMode == "VEHICLES" && {_vehCount == 0}) then {
    _camMode = "LINEUP";
    missionNamespace setVariable ["HRU_Staging_CamMode", "LINEUP"];
};

private _winSize  = 5 min _numSlots;
private _maxStart = (_numSlots - _winSize) max 0;
private _startIdx = (missionNamespace getVariable ["HRU_Staging_StartSlot", 0]) max 0 min _maxStart;
missionNamespace setVariable ["HRU_Staging_StartSlot", _startIdx];

private _vehIdx = (missionNamespace getVariable ["HRU_Staging_VehIdx", 0]) max 0 min ((_vehCount - 1) max 0);
missionNamespace setVariable ["HRU_Staging_VehIdx", _vehIdx];

// Przeliczenie pozycji kamery 3D (dla wybranego operatora ALBO wybranego pojazdu stojacego na ziemi!)
private _cam = missionNamespace getVariable ["HRU_Staging_Cam", objNull];
private _origin = missionNamespace getVariable ["HRU_Staging_SceneOrigin", []];
if (!isNull _cam && {count _origin == 2}) then {
    _origin params ["_scenePos", "_sceneDir"];
    private _fwd         = [sin _sceneDir, cos _sceneDir, 0];
    private _screenRight = [-(cos _sceneDir), sin _sceneDir, 0];

    if (_camMode == "VEHICLES" && {_vehIdx < count _vehPositions}) then {
        // Kamera staje ZA flagami (-2.2m), bezposrednio przed wybranym pojazdem stojacym kolami/gasienicami na ziemi (-9.2m)!
        (_vehPositions select _vehIdx) params ["_vx", "_vy", "_maxDim", "_vH"];
        private _distFromVeh = (_maxDim * 1.12) max 6.8 min 11.5;
        private _camAxisLat  = _vx - (_distFromVeh * 0.20);
        private _camPos = _scenePos vectorAdd (_fwd vectorMultiply (_vy + _distFromVeh)) vectorAdd (_screenRight vectorMultiply _camAxisLat) vectorAdd [0, 0, (_vH * 0.68) max 1.65];
        private _camTgt = _scenePos vectorAdd (_fwd vectorMultiply _vy) vectorAdd (_screenRight vectorMultiply (_vx - (_distFromVeh * 0.16))) vectorAdd [0, 0, (_vH * 0.42) max 1.05];
        _cam camPreparePos _camPos;
        _cam camPrepareTarget _camTgt;
        _cam camCommitPrepared (if (_animateCam) then { 0.32 } else { 0 });
    } else {
        private _visCount = count (_slotEntries select [_startIdx, _winSize]);
        private _midLat = (_startIdx + ((_visCount - 1) / 2.0)) * 1.14;
        private _camAxisLat = _midLat - 1.22;
        private _camPos = _scenePos vectorAdd (_fwd vectorMultiply 5.65) vectorAdd (_screenRight vectorMultiply _camAxisLat) vectorAdd [0, 0, 1.24];
        private _camTgt = _scenePos vectorAdd (_fwd vectorMultiply -0.75) vectorAdd (_screenRight vectorMultiply _camAxisLat) vectorAdd [0, 0, 1.06];
        _cam camPreparePos _camPos;
        _cam camPrepareTarget _camTgt;
        _cam camCommitPrepared (if (_animateCam) then { 0.22 } else { 0 });
    };
};

// Przycisk przelaczania widoku: Szereg Operatorow <-> Podglad Pojazdow Druzyny
if (_vehCount > 0) then {
    private _btnVehCam = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _cardsGrp];
    _btnVehCam ctrlSetText (if (_camMode == "VEHICLES") then { "Powrót: Szereg Operatorów" } else { format ["Podgląd Pojazdów (%1)", _vehCount] });
    _btnVehCam ctrlSetPosition [0.495 * safezoneW, 0.610 * safezoneH, 0.145 * safezoneW, 0.030 * safezoneH];
    _btnVehCam ctrlAddEventHandler ["ButtonClick", {
        private _cur = missionNamespace getVariable ["HRU_Staging_CamMode", "LINEUP"];
        missionNamespace setVariable ["HRU_Staging_CamMode", if (_cur == "VEHICLES") then { "LINEUP" } else { "VEHICLES" }];
        playSound "Click";
        [true] spawn HRU_staging_fnc_refreshStagingUI;
    }];
    _btnVehCam ctrlCommit 0;
};

// === TRYB A: PODGLAD POJAZDOW DRUZYNY Z PRZESUWANIEM PO KOLEI (< / > oraz A / D)! ===
if (_camMode == "VEHICLES") exitWith {
    if (_vehCount > 1) then {
        private _btnVPrev = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _cardsGrp];
        _btnVPrev ctrlSetText "< Poprzedni [A]";
        _btnVPrev ctrlSetPosition [0.115 * safezoneW, 0.610 * safezoneH, 0.095 * safezoneW, 0.030 * safezoneH];
        _btnVPrev ctrlEnable (_vehIdx > 0);
        _btnVPrev ctrlAddEventHandler ["ButtonClick", {
            missionNamespace setVariable ["HRU_Staging_VehIdx", ((missionNamespace getVariable ["HRU_Staging_VehIdx", 0]) - 1) max 0];
            playSound "Click";
            [true] spawn HRU_staging_fnc_refreshStagingUI;
        }];
        _btnVPrev ctrlCommit 0;

        private _vLbl = _disp ctrlCreate ["HRU_RscStructured", -1, _cardsGrp];
        _vLbl ctrlSetPosition [0.215 * safezoneW, 0.613 * safezoneH, 0.145 * safezoneW, 0.028 * safezoneH];
        _vLbl ctrlSetStructuredText parseText format [
            "<t align='center' size='0.82' color='#b69971'>Pojazd %1 z %2</t>",
            _vehIdx + 1, _vehCount
        ];
        _vLbl ctrlCommit 0;

        private _btnVNext = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _cardsGrp];
        _btnVNext ctrlSetText "Następny [D] >";
        _btnVNext ctrlSetPosition [0.365 * safezoneW, 0.610 * safezoneH, 0.095 * safezoneW, 0.030 * safezoneH];
        _btnVNext ctrlEnable (_vehIdx < (_vehCount - 1));
        _btnVNext ctrlAddEventHandler ["ButtonClick", {
            missionNamespace setVariable ["HRU_Staging_VehIdx", (missionNamespace getVariable ["HRU_Staging_VehIdx", 0]) + 1];
            playSound "Click";
            [true] spawn HRU_staging_fnc_refreshStagingUI;
        }];
        _btnVNext ctrlCommit 0;
    };

    private _grpW = 0.71 * safezoneW;
    private _vCardW = 0.215 * safezoneW;
    private _vGap   = 0.016 * safezoneW;
    private _totalW = (_vehCount * _vCardW) + (((_vehCount - 1) max 0) * _vGap);
    private _startX = ((_grpW - _totalW) * 0.5) max (0.01 * safezoneW);
    private _cardY  = 0.655 * safezoneH;
    private _cardH  = 0.172 * safezoneH;

    {
        _x params ["_vCls"];
        private _isFocused = (_forEachIndex == _vehIdx);
        private _cx = _startX + (_forEachIndex * (_vCardW + _vGap));
        private _vCfg = configFile >> "CfgVehicles" >> _vCls;
        private _vName = getText (_vCfg >> "displayName");
        private _vPic  = getText (_vCfg >> "picture");
        private _totalSeats = [_vCls, true] call BIS_fnc_crewCount;
        private _crewSeats  = [_vCls, false] call BIS_fnc_crewCount;
        private _cargoSeats = (_totalSeats - _crewSeats) max 0;

        private _cBg = _disp ctrlCreate ["HRU_RscPanel", -1, _cardsGrp];
        _cBg ctrlSetPosition [_cx, _cardY, _vCardW, _cardH];
        _cBg ctrlSetBackgroundColor (if (_isFocused) then { [0.10, 0.09, 0.07, 0.94] } else { [0.04, 0.04, 0.04, 0.88] });
        _cBg ctrlCommit 0;

        private _tLine = _disp ctrlCreate ["HRU_RscAccentLine", -1, _cardsGrp];
        _tLine ctrlSetPosition [_cx, _cardY, _vCardW, 0.003 * safezoneH];
        if (!_isFocused) then { _tLine ctrlSetBackgroundColor [0.28, 0.26, 0.23, 0.80]; };
        _tLine ctrlCommit 0;

        private _hTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _cardsGrp];
        _hTxt ctrlSetPosition [_cx + (0.005 * safezoneW), _cardY + (0.008 * safezoneH), _vCardW - (0.010 * safezoneW), 0.052 * safezoneH];
        _hTxt ctrlSetStructuredText parseText format [
            "<t align='center' size='0.76' color='#b69971'>POJAZD #%1</t><br/><t align='center' size='0.88' font='PuristaSemiBold' color='#FFFFFF'>%2</t>",
            _forEachIndex + 1, _vName
        ];
        _hTxt ctrlCommit 0;

        if (_vPic != "" && {_vPic != "pictureThing"}) then {
            private _pCtrl = _disp ctrlCreate ["HRU_RscPicKeepAspect", -1, _cardsGrp];
            _pCtrl ctrlSetText _vPic;
            _pCtrl ctrlSetPosition [_cx + (_vCardW * 0.22), _cardY + (0.062 * safezoneH), _vCardW * 0.56, 0.055 * safezoneH];
            _pCtrl ctrlCommit 0;
        };

        private _fTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _cardsGrp];
        _fTxt ctrlSetPosition [_cx + (0.005 * safezoneW), _cardY + (0.122 * safezoneH), _vCardW - (0.010 * safezoneW), 0.044 * safezoneH];
        _fTxt ctrlSetStructuredText parseText format [
            "<t align='center' size='0.76' color='#E0D8CC'>Załoga: <t color='#b69971'>%1</t>  |  Desant: <t color='#b69971'>%2</t>  (Razem: %3)</t>",
            _crewSeats, _cargoSeats, _totalSeats
        ];
        _fTxt ctrlCommit 0;

        // Klikniecie dowolnej karty pojazdu od razu przesuwa na niego kamere!
        private _hitBtn = _disp ctrlCreate ["HRU_RscButtonDark", -1, _cardsGrp];
        _hitBtn ctrlSetPosition [_cx, _cardY, _vCardW, _cardH];
        _hitBtn ctrlSetText "";
        _hitBtn ctrlSetBackgroundColor [0, 0, 0, 0];
        _hitBtn ctrlSetTooltip "Kliknij, aby wycentrować kamerę na tym pojeździe";
        _hitBtn setVariable ["HRU_TargetVehIdx", _forEachIndex];
        _hitBtn ctrlAddEventHandler ["ButtonClick", {
            params ["_c"];
            missionNamespace setVariable ["HRU_Staging_VehIdx", _c getVariable ["HRU_TargetVehIdx", 0]];
            playSound "Click";
            [true] spawn HRU_staging_fnc_refreshStagingUI;
        }];
        _hitBtn ctrlCommit 0;
    } forEach _vehSpecs;
};

// === TRYB B: SZEREG OPERATOROW Z PRZESUWANIEM PO 1 OSOBIE (< / > oraz A / D) ===
private _visibleSlots = _slotEntries select [_startIdx, _winSize];
private _visCount = count _visibleSlots;

private _grpW = 0.71 * safezoneW;
private _cardW = ((_grpW / (_visCount max 1)) - (0.012 * safezoneW)) min (0.132 * safezoneW);
private _cardH = 0.178 * safezoneH;
private _cardLocalY = 0.652 * safezoneH;

if (_numSlots > _winSize) then {
    private _btnPrev = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _cardsGrp];
    _btnPrev ctrlSetText "< W lewo [A]";
    _btnPrev ctrlSetPosition [0.115 * safezoneW, 0.610 * safezoneH, 0.088 * safezoneW, 0.030 * safezoneH];
    _btnPrev ctrlEnable (_startIdx > 0);
    _btnPrev ctrlAddEventHandler ["ButtonClick", {
        missionNamespace setVariable ["HRU_Staging_StartSlot", ((missionNamespace getVariable ["HRU_Staging_StartSlot", 0]) - 1) max 0];
        playSound "Click";
        [true] spawn HRU_staging_fnc_refreshStagingUI;
    }];
    _btnPrev ctrlCommit 0;

    private _pageLbl = _disp ctrlCreate ["HRU_RscStructured", -1, _cardsGrp];
    _pageLbl ctrlSetPosition [0.208 * safezoneW, 0.613 * safezoneH, 0.148 * safezoneW, 0.028 * safezoneH];
    _pageLbl ctrlSetStructuredText parseText format [
        "<t align='center' size='0.80' color='#b69971'>Operatorzy %1–%2 z %3</t>",
        _startIdx + 1, (_startIdx + _visCount) min _numSlots, _numSlots
    ];
    _pageLbl ctrlCommit 0;

    private _btnNext = _disp ctrlCreate ["HRU_RscButtonTeal", -1, _cardsGrp];
    _btnNext ctrlSetText "W prawo [D] >";
    _btnNext ctrlSetPosition [0.360 * safezoneW, 0.610 * safezoneH, 0.088 * safezoneW, 0.030 * safezoneH];
    _btnNext ctrlEnable (_startIdx < _maxStart);
    _btnNext ctrlAddEventHandler ["ButtonClick", {
        missionNamespace setVariable ["HRU_Staging_StartSlot", (missionNamespace getVariable ["HRU_Staging_StartSlot", 0]) + 1];
        playSound "Click";
        [true] spawn HRU_staging_fnc_refreshStagingUI;
    }];
    _btnNext ctrlCommit 0;
};

private _slotPitch = _grpW / (_visCount max 1);

{
    _x params ["_realUnit", "_dummy", "_sampleRoleName", "_slotIdx", ["_flagCode", "PL"]];
    if (!isNull _dummy) then {
        private _localX = ((_forEachIndex * _slotPitch) + ((_slotPitch - _cardW) / 2)) max 0 min (_grpW - _cardW);

        private _unitTitle = if (!isNull _realUnit) then { name _realUnit } else { format ["Slot %1", _slotIdx] };
        private _loadout = if (!isNull _realUnit) then { getUnitLoadout _realUnit } else { getUnitLoadout _dummy };
        private _wStats = [_loadout] call HRU_main_fnc_extractWeaponStats;
        _wStats params ["_wepName", "_wepPic", "_magPic", "_magCnt", "_grenPic", "_grenCnt"];

        private _roleLabel = if (!isNull _realUnit) then {
            _realUnit getVariable ["HRU_Staging_RoleName", "Operator"]
        } else {
            _sampleRoleName
        };

        private _isUnitReady = !isNull _realUnit && {(_realUnit getVariable ["HRU_Staging_Ready", false]) || {!(isPlayer _realUnit)}};
        private _tickIcon = if (isNull _realUnit) then {
            ""
        } else {
            if (_isUnitReady) then {
                "<img size='0.88' color='#5CD669' image='\a3\ui_f\data\IGUI\Cfg\Actions\ico_ON_ca.paa'/> "
            } else {
                "<img size='0.82' color='#787066' image='\a3\ui_f\data\IGUI\Cfg\Actions\ico_OFF_ca.paa'/> "
            }
        };

        private _statusStr = if (isNull _realUnit) then {
            "<t color='#8D8477'>WOLNY SLOT</t>"
        } else {
            if (_isUnitReady) then {
                "<img size='0.82' color='#5CD669' image='\a3\ui_f\data\IGUI\Cfg\Actions\ico_ON_ca.paa'/> <t color='#5CD669'>GOTOWY</t>"
            } else {
                "<t color='#9E9587'>PRZYGOTOWANIE</t>"
            }
        };

        private _cardBg = _disp ctrlCreate ["HRU_RscPanel", -1, _cardsGrp];
        _cardBg ctrlSetPosition [_localX, _cardLocalY, _cardW, _cardH];
        _cardBg ctrlSetBackgroundColor [0.04, 0.04, 0.04, 0.90];
        _cardBg ctrlCommit 0;

        private _topLine = _disp ctrlCreate ["HRU_RscAccentLine", -1, _cardsGrp];
        _topLine ctrlSetPosition [_localX, _cardLocalY, _cardW, 0.0025 * safezoneH];
        if (_isUnitReady) then {
            _topLine ctrlSetBackgroundColor [0.36, 0.84, 0.41, 0.95];
        } else {
            _topLine ctrlSetBackgroundColor [0.28, 0.26, 0.23, 0.85];
        };
        _topLine ctrlCommit 0;

        private _hdrTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _cardsGrp];
        _hdrTxt ctrlSetPosition [_localX + (0.003 * safezoneW), _cardLocalY + (0.005 * safezoneH), _cardW - (0.006 * safezoneW), 0.068 * safezoneH];
        _hdrTxt ctrlSetStructuredText parseText format [
            "<t align='center' size='0.76' font='PuristaSemiBold' color='#b69971'>%5%1  [%2]</t><br/>" +
            "<t align='center' size='0.80' font='PuristaSemiBold' color='#FFFFFF'>%3</t><br/>" +
            "<t align='center' size='0.68' color='#A89F91'>%4</t>",
            toUpper _unitTitle,
            _flagCode,
            toUpper _roleLabel,
            _wepName,
            _tickIcon
        ];
        _hdrTxt ctrlCommit 0;

        if (_wepPic != "") then {
            private _picCtrl = _disp ctrlCreate ["HRU_RscPicKeepAspect", -1, _cardsGrp];
            _picCtrl ctrlSetText _wepPic;
            _picCtrl ctrlSetPosition [_localX + (_cardW * 0.12), _cardLocalY + (0.074 * safezoneH), _cardW * 0.76, 0.046 * safezoneH];
            _picCtrl ctrlCommit 0;
        };

        private _ammoHtml = format [
            "<t align='center' size='0.76' color='#E0D8CC'>%1x%2    %3x%4</t><br/><t align='center' size='0.72' font='PuristaMedium'>%5</t>",
            if (_magPic != "") then { format ["<img size='0.92' image='%1'/> ", _magPic] } else { "MAG " },
            _magCnt,
            if (_grenPic != "") then { format ["<img size='0.92' image='%1'/> ", _grenPic] } else { "GREN " },
            _grenCnt,
            _statusStr
        ];

        private _ftrTxt = _disp ctrlCreate ["HRU_RscStructured", -1, _cardsGrp];
        _ftrTxt ctrlSetPosition [_localX + (0.003 * safezoneW), _cardLocalY + (0.124 * safezoneH), _cardW - (0.006 * safezoneW), 0.048 * safezoneH];
        _ftrTxt ctrlSetStructuredText parseText _ammoHtml;
        _ftrTxt ctrlCommit 0;
    };
} forEach _visibleSlots;
