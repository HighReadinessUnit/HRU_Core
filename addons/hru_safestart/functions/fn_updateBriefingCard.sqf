/*
    HRU_safestart_fnc_updateBriefingCard
    Rysuje karte odprawy SafeStart w lewym gornym rogu ekranu (dokladnie w stylu ShackTac/TMF ze zdj. 1):
    - Czas odprawy / odliczanie
    - Podsumowanie sprzetu gracza (Mapa, GPS, Radio, NVG, Zatyczki, Mundur, Bron)
    - Czestotliwosci SR / LR
    - Sklad wlasnej druzyny z rola i waga w kg
    - Status Ready Check wszystkich sekcji na serwerze
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_SafeStartHudDisp", displayNull];
if (isNull _disp || {isNull player}) exitWith {};

private _bgCtrl  = _disp displayCtrl 84501;
private _txtCtrl = _disp displayCtrl 84502;
if (isNull _txtCtrl) exitWith {};

// 1. Zegar SafeStartu
private _endAt   = missionNamespace getVariable ["HRU_SafeStart_EndTime", -1];
private _startAt = missionNamespace getVariable ["HRU_SafeStart_StartTime", 0];
private _secVal  = if (_endAt > 0) then { (_endAt - CBA_missionTime) max 0 } else { (CBA_missionTime - _startAt) max 0 };
private _mm = floor (_secVal / 60);
private _ss = floor (_secVal mod 60);
private _timerStr = format ["%1:%2", if (_mm < 10) then {format ["0%1", _mm]} else {_mm}, if (_ss < 10) then {format ["0%1", _ss]} else {_ss}];

// 2. Audyt ekwipunku gracza
private _assigned = assignedItems player;
private _allItems = (items player) + _assigned;

private _hasMap = "ItemMap" in _assigned;
private _hasGPS = ("ItemGPS" in _assigned) || {"B_UavTerminal" in _assigned} || {"ACE_microDAGR" in _allItems} || {"ItemcTab" in _allItems} || {"ItemAndroid" in _allItems};
private _hasEar = (player getVariable ["ace_hearing_earplugsIn", false]) || {"ACE_EarPlugs" in _allItems};
private _nvgCls = hmd player;
private _nvgStr = if (_nvgCls != "") then { getText (configFile >> "CfgWeapons" >> _nvgCls >> "displayName") } else { "Brak" };

private _radioStr = "Brak";
{
    if ((_x find "TFAR_") == 0 || {_x == "ItemRadio"}) exitWith {
        _radioStr = getText (configFile >> "CfgWeapons" >> _x >> "displayName");
    };
} forEach _assigned;

private _uniCls = uniform player;
private _uniStr = if (_uniCls != "") then { getText (configFile >> "CfgWeapons" >> _uniCls >> "displayName") } else { "Brak" };
private _wepCls = primaryWeapon player;
private _wepStr = if (_wepCls != "") then { getText (configFile >> "CfgWeapons" >> _wepCls >> "displayName") } else { "Nieuzbrojony" };

// 3. Czestotliwosci z presetu / TFAR
private _srFreq = "60.0";
private _lrFreq = "50.0";
private _presets = call HRU_main_fnc_getPresetsData;
private _squads  = _presets getOrDefault ["squads", []];
if (count _squads > 0) then {
    _srFreq = (_squads select 0) getOrDefault ["srFreq", "60.0"];
    _lrFreq = (_squads select 0) getOrDefault ["lrFreq", "50.0"];
};

// 4. Sklad wlasnej druzyny z masa ekwipunku w kg (1 jedn. loadAbs = 0.1 funta = 0.04536 kg)
private _grp = group player;
private _rosterLines = [];
{
    private _kg = ((loadAbs _x) * 0.0453592) toFixed 1;
    private _role = _x getVariable ["HRU_Staging_RoleName", getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName")];
    private _badge = if (leader _grp == _x) then { "SL" } else { "OPR" };
    _rosterLines pushBack format [
        "<t color='#b69971' font='PuristaSemiBold'>%1</t> <t color='#90A4AE'>%2, %3kg</t> <t align='right' color='#b69971'>%4</t>",
        name _x, _role, _kg, _badge
    ];
} forEach ((units _grp) select [0, 8]);

// 5. Ready Check wszystkich sekcji graczy po naszej stronie
private _mySide = side _grp;
private _playerGroups = [];
{
    if (side _x == _mySide && {{isPlayer _x} count (units _x) > 0}) then {
        _playerGroups pushBackUnique _x;
    };
} forEach allGroups;

private _readyLines = [];
{
    private _isRdy = _x getVariable ["HRU_SafeStart_Ready", false];
    _readyLines pushBack format [
        "<t color='%1'>• %2</t><t align='right' color='%1'>%3</t>",
        if (_isRdy) then { "#b69971" } else { "#90A4AE" },
        groupId _x,
        if (_isRdy) then { "GOTOWI" } else { "ODPRAWA" }
    ];
} forEach _playerGroups;

private _html = format [
    "<t size='1.12' font='PuristaSemiBold' color='#b69971'>SafeStart</t><br/>" +
    "<t size='0.92' color='#ECEFF1'>Briefing</t><t align='right' size='0.95' font='PuristaSemiBold' color='#FFFFFF'>%1</t><br/><br/>" +
    "<t size='0.82' color='#78909C'>Mapa / GPS:</t><t align='right' size='0.82' color='#CFD8DC'>%2 / %3</t><br/>" +
    "<t size='0.82' color='#78909C'>Radio:</t><t align='right' size='0.82' color='#CFD8DC'>%4</t><br/>" +
    "<t size='0.82' color='#78909C'>Noktowizja:</t><t align='right' size='0.82' color='#CFD8DC'>%5</t><br/>" +
    "<t size='0.82' color='#78909C'>Zatyczki:</t><t align='right' size='0.82' color='%6'>%7</t><br/>" +
    "<t size='0.82' color='#78909C'>Mundur:</t><t align='right' size='0.80' color='#ECEFF1'>%8</t><br/>" +
    "<t size='0.82' color='#78909C'>Uzbrojenie:</t><t align='right' size='0.80' color='#ECEFF1'>%9</t><br/><br/>" +
    "<t size='0.82' color='#78909C'>Sieć SR:</t><t align='right' size='0.82' color='#FFFFFF'>%10 (%11 MHz)</t><br/>" +
    "<t size='0.82' color='#78909C'>Sieć Plutonu LR:</t><t align='right' size='0.82' color='#FFFFFF'>HQ (%12 MHz)</t><br/><br/>" +
    "<t size='0.90' font='PuristaSemiBold' color='#b69971'>%10</t><br/>%13" +
    (if (count _readyLines > 0) then { "<br/><br/><t size='0.80' font='PuristaMedium' color='#b69971'>GOTOWOŚĆ SEKCJI (MAPA [M]):</t><br/>" + (_readyLines joinString "<br/>") } else { "" }),
    _timerStr,
    if (_hasMap) then {"Tak"} else {"Brak"},
    if (_hasGPS) then {"Tak"} else {"Brak"},
    _radioStr,
    _nvgStr,
    if (_hasEar) then {"#b69971"} else {"#FF8A65"},
    if (_hasEar) then {"OK"} else {"BRAK (HRUTAB)"},
    _uniStr,
    _wepStr,
    groupId _grp,
    _srFreq,
    _lrFreq,
    _rosterLines joinString "<br/>"
];

_txtCtrl ctrlSetStructuredText parseText _html;
private _reqH = (ctrlTextHeight _txtCtrl) + (0.020 * safezoneH);
_txtCtrl ctrlSetPosition [0.017 * safezoneW + safezoneX, 0.152 * safezoneH + safezoneY, 0.205 * safezoneW, _reqH];
_txtCtrl ctrlCommit 0;
_bgCtrl ctrlSetPosition [0.012 * safezoneW + safezoneX, 0.145 * safezoneH + safezoneY, 0.215 * safezoneW, _reqH + (0.014 * safezoneH)];
_bgCtrl ctrlCommit 0;
