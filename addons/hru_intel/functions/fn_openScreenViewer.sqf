/*
    HRU_intel_fnc_openScreenViewer
    Otwiera pelnoekranowy podglad Ekranu Taktycznego (PiP z drona / kamery z przelaczaniem wizji ALBO slajd zdjecia z Briefingu).
*/

disableSerialization;
params [
    ["_stateOrImg", createHashMap],
    ["_customTitle", "HRU // PODGLĄD ROZPOZNANIA", [""]]
];

createDialog "HRU_ScreenViewerDialog";
private _disp = uiNamespace getVariable ["HRU_ScreenViewerDisp", displayNull];
if (isNull _disp) exitWith {};

private _titleCtrl = _disp displayCtrl 84251;
private _picCtrl   = _disp displayCtrl 84252;
private _btnVis    = _disp displayCtrl 84253;
private _btnNext   = _disp displayCtrl 84254;

// Tryb prostego powiekszenia zdjecia z Briefingu (gdy przekazano sciezke string)
if (_stateOrImg isEqualType "") exitWith {
    _titleCtrl ctrlSetStructuredText parseText format ["<t size='1.05' font='PuristaSemiBold' color='#b69971'>%1</t>", _customTitle];
    _picCtrl ctrlSetText _stateOrImg;
    _btnVis ctrlShow false;
    _btnNext ctrlShow false;
};

private _st = _stateOrImg;
private _mode = _st getOrDefault ["mode", "CAMERA_LIVE"];
_titleCtrl ctrlSetStructuredText parseText format [
    "<t size='1.05' font='PuristaSemiBold' color='#b69971'>%1</t>  <t size='0.78' color='#A89F91'>[%2]</t>",
    _st getOrDefault ["title", _customTitle],
    if (_mode == "CAMERA_LIVE") then { "LIVE ISR" } else { "ROZPOZNANIE" }
];

if (_mode == "CAMERA_LIVE") then {
    _picCtrl ctrlSetText (_st get "rtTex");
    _btnVis ctrlShow true;
    _btnNext ctrlShow false;
    missionNamespace setVariable ["HRU_Screen_ActiveState", _st];
    missionNamespace setVariable ["HRU_Screen_CycleVisionFn", {
        private _s = missionNamespace getVariable ["HRU_Screen_ActiveState", createHashMap];
        if (count _s == 0) exitWith {};
        private _modes = [0, 1, 2, 7];
        private _cur = _s getOrDefault ["vision", 0];
        private _nxt = _modes select (((_modes find _cur) + 1) mod (count _modes));
        _s set ["vision", _nxt];
        (_s get "rtId") setPiPEffect [_nxt];
        playSound "Click";
    }];
} else {
    private _imgs = _st getOrDefault ["imgs", []];
    private _idx  = _st getOrDefault ["imgIdx", 0];
    private _tex  = if (count _imgs > 0) then { _imgs select (_idx mod (count _imgs)) } else { "\hru_main\data\logo_hru_ca.paa" };
    _picCtrl ctrlSetText _tex;
    _btnVis ctrlShow false;
    _btnNext ctrlShow (count _imgs > 1);
    missionNamespace setVariable ["HRU_Screen_ActiveState", _st];
    missionNamespace setVariable ["HRU_Screen_NextSlideFn", {
        private _s = missionNamespace getVariable ["HRU_Screen_ActiveState", createHashMap];
        private _arr = _s getOrDefault ["imgs", []];
        if (count _arr == 0) exitWith {};
        private _nIdx = ((_s getOrDefault ["imgIdx", 0]) + 1) mod (count _arr);
        _s set ["imgIdx", _nIdx];
        private _t = _arr select _nIdx;
        private _d = uiNamespace getVariable ["HRU_ScreenViewerDisp", displayNull];
        if (!isNull _d) then { (_d displayCtrl 84252) ctrlSetText _t; };
        {
            private _sels = getArray (configOf _x >> "hiddenSelections");
            private _si = if (count _sels > 1 && {(toLower (_sels select 0)) find "camo" >= 0}) then { 1 } else { 0 };
            _x setObjectTexture [_si, _t];
        } forEach (_s getOrDefault ["screens", []]);
        playSound "Click";
    }];
};
