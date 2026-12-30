/*
    HRU_staging_fnc_openStaging
    Buduje czysta scene 3D w stylu Medal of Honor: Warfighter (naturalne tlo mapy bez sztucznej brazowej sciany):
    - Szereg operatorow z pionowymi flagami narodowymi i przesuwaniem po 1 osobie (< / > lub A / D)
    - Od 1 do 3 przydzielonych pojazdow druzyny stojacych twardo kolami/gasienicami na ziemi (z = 0!)
      w bezpiecznych odstepach z tylu + pelny tryb przegladania pojazdow po kolei (< / > lub A / D)!
*/

params [
    ["_scenePos", [], [[]]],
    ["_sceneDir", 180, [0]],
    ["_vehClass", "", [""]],
    ["_deployPos", [], [[]]],
    ["_deployDir", 0, [0]],
    ["_moveInVeh", false, [false]],
    ["_syncedVehList", [], [[]]]
];

if (!hasInterface) exitWith {};

// Twarda blokada otwarcia Stagingu w trakcie misji (poza SafeStartem lub pierwszym wejsciem JIP z modulem)
private _hasModule = (count ((missionNamespace getVariable ["HRU_Staging_Modules", []]) select {!isNull _x})) > 0;
private _allowNoMod = missionNamespace getVariable ["HRU_staging_alwaysWithoutModule", false];
if (!_hasModule && {!_allowNoMod}) exitWith {};
if (!(missionNamespace getVariable ["HRU_SafeStart_Active", false]) && {player getVariable ["HRU_Staging_Deployed", false]} && {!(missionNamespace getVariable ["HRU_Staging_ReopeningArsenal", false])}) exitWith {
    hintSilent "Ekran Spawna 3D jest niedostępny po zakończeniu fazy SafeStart.";
};

if (_scenePos isEqualTo []) then { _scenePos = getPosATL player; };
if (_deployPos isEqualTo []) then { _deployPos = getPosATL player; };

private _myChosenFlag = missionNamespace getVariable ["HRU_staging_myFlag", "PL"];
if ((player getVariable ["HRU_Staging_Flag", ""]) != _myChosenFlag) then {
    player setVariable ["HRU_Staging_Flag", _myChosenFlag, true];
};

if (count _syncedVehList == 0) then {
    _syncedVehList = (group player) getVariable ["HRU_Staging_SyncedVehicles", []];
    if (count _syncedVehList == 0) then {
        _syncedVehList = ((synchronizedObjects (leader group player)) select {
            (_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}) && {!(_x isKindOf "CAManBase")}
        }) select [0, 3];
    };
};
_syncedVehList = (_syncedVehList select {!isNull _x && {alive _x}}) select [0, 3];

private _vehSpecs = [];
if (count _syncedVehList > 0) then {
    {
        _vehSpecs pushBack [typeOf _x, getObjectTextures _x];
    } forEach _syncedVehList;
} else {
    {
        private _c = _x call CBA_fnc_trim;
        if (_c != "" && {isClass (configFile >> "CfgVehicles" >> _c)}) then {
            _vehSpecs pushBack [_c, []];
        };
    } forEach ((_vehClass splitString ",;") select [0, 3]);
};

missionNamespace setVariable ["HRU_Staging_LastArgs", [_scenePos, _sceneDir, _vehClass, _deployPos, _deployDir, _moveInVeh, _syncedVehList]];
missionNamespace setVariable ["HRU_Staging_DeployData", [_vehClass, _deployPos, _deployDir, _moveInVeh, _syncedVehList]];
missionNamespace setVariable ["HRU_Staging_VehSpecs", _vehSpecs];
missionNamespace setVariable ["HRU_Staging_StartSlot", 0];
missionNamespace setVariable ["HRU_Staging_VehIdx", 0];
missionNamespace setVariable ["HRU_Staging_CamMode", "LINEUP"];
missionNamespace setVariable ["HRU_Staging_SceneOrigin", [_scenePos, _sceneDir]];

call HRU_staging_fnc_cleanupScene;

private _hiddenRealObjs = [];
{
    if ((_x distance2D _scenePos) < 60 && {!(isObjectHidden _x)}) then {
        _x hideObject true;
        _hiddenRealObjs pushBack _x;
    };
} forEach (allUnits + vehicles);
missionNamespace setVariable ["HRU_Staging_HiddenUnits", _hiddenRealObjs];

private _fwd         = [sin _sceneDir, cos _sceneDir, 0];
private _screenRight = [-(cos _sceneDir), sin _sceneDir, 0];

private _presets = call HRU_main_fnc_getPresetsData;
private _roles   = _presets getOrDefault ["roles", []];

if ((player getVariable ["HRU_Staging_RoleId", ""]) isEqualTo "" && {count _roles > 0}) then {
    private _unlimited = _roles select {(_x getOrDefault ["category", "UNLIMITED"]) == "UNLIMITED"};
    private _defaultRole = if (count _unlimited > 0) then { _unlimited select 0 } else { _roles select 0 };
    [_defaultRole getOrDefault ["roleId", ""], true] call HRU_staging_fnc_selectRole;
};

private _realSquad = units (group player);
private _slotCount = (count _realSquad) max 5 min 16;
private _spacing   = 1.14;

private _flagObjs     = [];
private _lights       = [];
private _previewVehs  = [];
private _vehPositions = [];
private _nightFactor  = (1.0 - sunOrMoon) max 0.25;

// 1. Od 1 do 3 Pojazdow Druzyny ustawionych TWARDO NA ZIEMI (z = 0!) w bezpiecznym szeregu parkowym za flagami (-9.2m)
//    Dynamiczny odstep wg rzeczywistego rozmiaru (boundingBoxReal) — nawet 3 Abramsy czy smiglowce nigdy na siebie nie nachodza!
private _centerX = (((5 min _slotCount) - 1) / 2.0) * _spacing;
private _curVehX = _centerX;
private _tempVehData = [];
private _totalSpan = 0;

{
    _x params ["_vCls", "_vTexList"];
    private _pv = _vCls createVehicleLocal _scenePos;
    _pv allowDamage false;
    _pv enableSimulation false;
    private _bb = 0 boundingBoxReal _pv;
    _bb params ["_bMin", "_bMax"];
    private _vW = (_bMax select 0) - (_bMin select 0);
    private _vL = (_bMax select 1) - (_bMin select 1);
    private _vH = (_bMax select 2) - (_bMin select 2);
    private _span = ((_vW max _vL) * 0.85 + 3.2) max 8.5;
    _tempVehData pushBack [_pv, _vTexList, _span, (_vW max _vL) max 4.5, _vH max 2.2];
    _totalSpan = _totalSpan + _span;
} forEach _vehSpecs;

if (count _tempVehData > 0) then {
    private _firstSpan = (_tempVehData select 0) select 2;
    private _lastSpan  = (_tempVehData select ((count _tempVehData) - 1)) select 2;
    private _usableSpan = _totalSpan - ((_firstSpan + _lastSpan) * 0.5);
    _curVehX = _centerX - (_usableSpan * 0.5);

    {
        _x params ["_pv", "_vTexList", "_span", "_maxDim", "_vH"];
        if (_forEachIndex > 0) then {
            private _prevSpan = (_tempVehData select (_forEachIndex - 1)) select 2;
            _curVehX = _curVehX + ((_prevSpan + _span) * 0.5);
        };

        private _vWorld = _scenePos vectorAdd (_fwd vectorMultiply -9.2) vectorAdd (_screenRight vectorMultiply _curVehX);
        _pv setDir (_sceneDir + 28);
        // Zawsze z = 0 na gruncie — zero lewitowania kol i gasienic!
        _pv setPosATL [_vWorld select 0, _vWorld select 1, 0];
        {
            if (_x != "") then { _pv setObjectTexture [_forEachIndex, _x]; };
        } forEach _vTexList;
        _pv setPilotLight true;
        _pv engineOn false;

        _previewVehs pushBack _pv;
        _vehPositions pushBack [_curVehX, -9.2, _maxDim, _vH];

        private _vlPos = _vWorld vectorAdd (_fwd vectorMultiply 4.5) vectorAdd [0, 0, 3.6];
        private _vLt = "#lightpoint" createVehicleLocal _vlPos;
        _vLt setPosATL _vlPos;
        _vLt setLightBrightness (0.45 * _nightFactor);
        _vLt setLightAmbient [0.16, 0.16, 0.16];
        _vLt setLightColor [0.95, 0.90, 0.82];
        _lights pushBack _vLt;
    } forEach _tempVehData;
};

// 2. Szereg operatorow + pionowe flagi narodowe (w czystym, naturalnym oswietleniu mapy jak wczesniej!)
private _slotEntries = [];
private _baseClass   = typeOf player;
private _has1x2      = isClass (configFile >> "CfgVehicles" >> "UserTexture_1x2_F");
private _poses       = ["AmovPercMstpSlowWrflDnon", "AmovPercMstpLowWrflDnon"];

for "_i" from 0 to (_slotCount - 1) do {
    private _latX = _i * _spacing;
    private _uPos = _scenePos vectorAdd (_screenRight vectorMultiply _latX);

    private _realUnit = if (_i < count _realSquad) then { _realSquad select _i } else { objNull };
    private _unitType = if (!isNull _realUnit) then { typeOf _realUnit } else { _baseClass };

    private _dummy = _unitType createVehicleLocal _uPos;
    _dummy allowDamage false;
    _dummy disableAI "ALL";
    _dummy enableSimulation false;
    _dummy setDir _sceneDir;
    _dummy setPosATL [_uPos select 0, _uPos select 1, 0];

    private _sampleRoleName = "Open Slot";
    if (!isNull _realUnit) then {
        _dummy setUnitLoadout (getUnitLoadout _realUnit);
    } else {
        if (count _roles > 0) then {
            private _rMap = _roles select (_i mod (count _roles));
            _sampleRoleName = _rMap getOrDefault ["displayName", "Open Slot"];
            _dummy setUnitLoadout (_rMap getOrDefault ["loadout", []]);
        };
    };

    private _uCls = uniform _dummy;
    if (_uCls != "") then {
        private _uMod = getText (configFile >> "CfgWeapons" >> _uCls >> "ItemInfo" >> "uniformClass");
        private _sels = (getArray ((configFile >> "CfgVehicles" >> _uMod) >> "hiddenSelections")) apply { toLower _x };
        private _insIdx = _sels find "insignia";
        if (_insIdx >= 0) then {
            _dummy setObjectTexture [_insIdx, "\hru_main\data\insignia_hru_ca.paa"];
        };
    };

    _dummy switchMove (_poses select (_i mod (count _poses)));

    private _flagInfo = [_realUnit, _i] call HRU_staging_fnc_getUnitFlag;
    _flagInfo params ["_flagCode", "_flagTex"];

    private _fBase = _uPos vectorAdd (_fwd vectorMultiply -0.72);
    if (_has1x2) then {
        {
            private _fObj = "UserTexture_1x2_F" createVehicleLocal _fBase;
            _fObj enableSimulation false;
            _fObj setDir (_sceneDir + _x);
            _fObj setPosATL [_fBase select 0, _fBase select 1, 1.02];
            _fObj setObjectTexture [0, _flagTex];
            _flagObjs pushBack _fObj;
        } forEach [0, 180];
    };

    if ((_i mod 3) == 1 || {_i == 0}) then {
        private _lPos = _uPos vectorAdd (_fwd vectorMultiply 3.5) vectorAdd [0, 0, 2.3];
        private _lt = "#lightpoint" createVehicleLocal _lPos;
        _lt setPosATL _lPos;
        _lt setLightBrightness (0.34 * _nightFactor);
        _lt setLightAmbient [0.15, 0.15, 0.15];
        _lt setLightColor [0.95, 0.90, 0.82];
        _lights pushBack _lt;
    };

    _slotEntries pushBack [_realUnit, _dummy, _sampleRoleName, _i + 1, _flagCode];
};

missionNamespace setVariable ["HRU_Staging_PreviewVehs", _previewVehs];
missionNamespace setVariable ["HRU_Staging_VehPositions", _vehPositions];
missionNamespace setVariable ["HRU_Staging_SlotEntries", _slotEntries];
missionNamespace setVariable ["HRU_Staging_FlagObjs", _flagObjs];
missionNamespace setVariable ["HRU_Staging_Lights", _lights];

// 3. Czysta kamera na wysokosci klatki/oczu (z=1.24m) na pierwszych 5 operatorow
private _camAxisLat = _centerX - 1.22;
private _camPos = _scenePos vectorAdd (_fwd vectorMultiply 5.65) vectorAdd (_screenRight vectorMultiply _camAxisLat) vectorAdd [0, 0, 1.24];
private _camTgt = _scenePos vectorAdd (_fwd vectorMultiply -0.75) vectorAdd (_screenRight vectorMultiply _camAxisLat) vectorAdd [0, 0, 1.06];

private _cam = "camera" camCreate _camPos;
_cam cameraEffect ["INTERNAL", "BACK"];
_cam camPrepareTarget _camTgt;
_cam camPrepareFov 0.70;
_cam camCommitPrepared 0;
showCinemaBorder false;

missionNamespace setVariable ["HRU_Staging_Cam", _cam];

createDialog "HRU_StagingDialog";
