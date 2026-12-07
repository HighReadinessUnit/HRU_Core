/*
    HRU_intel_fnc_initScreenClient
    Uruchamia lokalnie na kliencie ekran 3D (PiP z drona / wirtualnej kamery orbitujacej ALBO pokaz zdjec rozpoznania)
    na wszystkich obiektach zsynchronizowanych z modulem HRU_Module_TacticalScreen + dodaje interakcje ACE / addAction.
*/

params [["_mod", objNull, [objNull]]];
if (isNull _mod || {!hasInterface}) exitWith {};

private _title  = _mod getVariable ["ScreenTitle", "HRU TOC // LIVE ISR FEED"];
private _mode   = _mod getVariable ["ScreenMode", "CAMERA_LIVE"];
private _vision = _mod getVariable ["VisionMode", 2];
private _alt    = (_mod getVariable ["CameraAltitude", 140]) max 20;
private _imgStr = _mod getVariable ["ImageList", ""];
private _imgs   = ((_imgStr splitString ",;") apply { _x call CBA_fnc_trim }) select { _x != "" };

private _synced = synchronizedObjects _mod;
private _screens = [];
private _uavObj  = objNull;
private _tgtObj  = objNull;

{
    private _isUav = (getNumber (configOf _x >> "isUav")) == 1;
    if (_isUav || {_x isKindOf "Air"}) then {
        _uavObj = _x;
    } else {
        private _sels = getArray (configOf _x >> "hiddenSelections");
        if (count _sels > 0 && {!(_x isKindOf "CAManBase")}) then {
            _screens pushBack _x;
        } else {
            _tgtObj = _x;
        };
    };
} forEach _synced;

if (count _screens == 0) exitWith {};

private _rtId = format ["hru_isr_%1", (missionNamespace getVariable ["HRU_Screen_NextId", 1])];
missionNamespace setVariable ["HRU_Screen_NextId", (missionNamespace getVariable ["HRU_Screen_NextId", 1]) + 1];
private _rtTex = format ["#(argb,512,512,1)r2t(%1,1.333)", _rtId];

private _state = createHashMapFromArray [
    ["title", _title],
    ["mode", _mode],
    ["vision", _vision],
    ["rtId", _rtId],
    ["rtTex", _rtTex],
    ["imgs", _imgs],
    ["imgIdx", 0],
    ["screens", _screens],
    ["uav", _uavObj],
    ["targetObj", _tgtObj],
    ["centerPos", getPosATL _mod],
    ["alt", _alt],
    ["cam", objNull],
    ["angle", 0]
];

private _fncApplyTex = {
    params ["_st"];
    private _tex = if ((_st get "mode") == "CAMERA_LIVE") then {
        _st get "rtTex"
    } else {
        private _arr = _st get "imgs";
        if (count _arr > 0) then { _arr select ((_st get "imgIdx") mod (count _arr)) } else { "\hru_main\data\logo_hru_ca.paa" }
    };
    {
        private _sels = getArray (configOf _x >> "hiddenSelections");
        private _idx = if (count _sels > 1 && {(toLower (_sels select 0)) find "camo" >= 0}) then { 1 } else { 0 };
        _x setObjectTexture [_idx, _tex];
    } forEach (_st get "screens");
    _tex
};

[_state] call _fncApplyTex;

// Interakcja ACE + fallback addAction na kazdym zsynchronizowanym monitorze / laptopie / billboardzie
{
    private _scr = _x;
    _scr setVariable ["HRU_Screen_State", _state];

    if (!isNil "ace_interact_menu_fnc_createAction") then {
        private _actOpen = [
            "HRU_OpenTacScreen",
            format ["Powiększ ekran: %1", _title],
            "\a3\ui_f\data\IGUI\Cfg\Actions\ico_ON_ca.paa",
            {
                params ["_target"];
                [_target getVariable ["HRU_Screen_State", createHashMap]] call HRU_intel_fnc_openScreenViewer;
            },
            { true }
        ] call ace_interact_menu_fnc_createAction;
        [_scr, 0, ["ACE_MainActions"], _actOpen] call ace_interact_menu_fnc_addActionToObject;
    } else {
        _scr addAction [
            format ["<t color='#b69971'>[HRU] Powiększ ekran: %1</t>", _title],
            {
                params ["_target"];
                [_target getVariable ["HRU_Screen_State", createHashMap]] call HRU_intel_fnc_openScreenViewer;
            },
            nil, 1.5, true, true, "", "true", 6
        ];
    };
} forEach _screens;

// Lekki PFH zarzadzajacy kamera PiP tylko gdy gracz jest w promieniu 25m od ekranu (albo ma otwarty pelny ekran!)
if (_mode == "CAMERA_LIVE") then {
    [{
        params ["_args"];
        _args params ["_st"];

        private _screens = _st get "screens";
        private _near = ({(player distance _x) < 28} count _screens) > 0;
        private _viewerOpen = !isNull (uiNamespace getVariable ["HRU_ScreenViewerDisp", displayNull]);
        private _cam = _st get "cam";

        if (!_near && {!_viewerOpen}) exitWith {
            if (!isNull _cam) then {
                _cam cameraEffect ["TERMINATE", "BACK"];
                camDestroy _cam;
                _st set ["cam", objNull];
            };
        };

        private _uav = _st get "uav";
        private _tgtObj = _st get "targetObj";
        private _center = if (!isNull _tgtObj) then { getPosATL _tgtObj } else { _st get "centerPos" };
        private _alt = _st get "alt";

        if (isNull _cam) then {
            _cam = "camera" camCreate [_center select 0, _center select 1, _alt];
            _cam cameraEffect ["INTERNAL", "BACK", _st get "rtId"];
            _cam camSetFov 0.45;
            (_st get "rtId") setPiPEffect [_st get "vision"];
            _st set ["cam", _cam];
        };

        if (!isNull _uav && {alive _uav}) then {
            private _uPos = getPosATL _uav;
            _cam setPosATL [_uPos select 0, _uPos select 1, (_uPos select 2) - 1.4];
            _cam camSetTarget _center;
            _cam camCommit 0.15;
        } else {
            private _ang = ((_st get "angle") + 2.5) mod 360;
            _st set ["angle", _ang];
            private _r = (_alt * 0.65) max 45;
            private _cx = (_center select 0) + (sin _ang) * _r;
            private _cy = (_center select 1) + (cos _ang) * _r;
            _cam setPosATL [_cx, _cy, _alt];
            _cam camSetTarget _center;
            _cam camCommit 0.25;
        };
    }, 0.25, [_state]] call CBA_fnc_addPerFrameHandler;
};
