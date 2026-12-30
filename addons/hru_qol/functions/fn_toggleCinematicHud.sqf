/*
    HRU_qol_fnc_toggleCinematicHud
    Tryb Kinowy (domyslnie Alt + HOME): ukrywa / przywraca CALY HUD gry,
    lacznie z paskiem staminy ACE3/Vanilla oraz nakladkami modow (DUI, ACE, TFAR, ShackTac, HRU, czat, kompas).
*/

if (!hasInterface) exitWith {};
disableSerialization;

private _active = !(missionNamespace getVariable ["HRU_QOL_CinematicHud", false]);
missionNamespace setVariable ["HRU_QOL_CinematicHud", _active];

private _fncApplyHide = {
    params ["_hide"];
    private _hiddenCtrls = uiNamespace getVariable ["HRU_QOL_CinHiddenCtrls", []];

    if (_hide) then {
        showHUD false;
        showChat false;

        // Natywne wsparcie dla DUI Squad Radar
        if (!isNil "diwako_dui_main_toggled_off") then {
            if (isNil {missionNamespace getVariable "HRU_QOL_CinPrevDui"}) then {
                missionNamespace setVariable ["HRU_QOL_CinPrevDui", diwako_dui_main_toggled_off];
            };
            diwako_dui_main_toggled_off = true;
        };

        // Natywne ukrycie paska staminy ACE3 Advanced Fatigue (ctrlShow false przebija animacje fade ACE!)
        private _aceStam = uiNamespace getVariable ["ace_advanced_fatigue_staminaBarContainer", controlNull];
        if (!isNull _aceStam) then {
            _aceStam ctrlShow false;
            _hiddenCtrls pushBackUnique _aceStam;
        };

        // Ukryj wszystkie nakladki IGUI / RscTitles ze wszystkich modow (Stamina, TFAR, ACE, DUI, HRU, STHUD itp.)
        private _protectedIDDs = [0, 12, 46, 49, 312, 84100, 84700, 84800, 84280];
        private _allHudDisps = (allDisplays select {!(ctrlIDD _x in _protectedIDDs)}) + (uiNamespace getVariable ["IGUI_displays", []]);

        {
            private _d = _x;
            if (!isNull _d && {!(ctrlIDD _d in _protectedIDDs)}) then {
                {
                    if (ctrlShown _x || {(ctrlFade _x) < 0.99}) then {
                        _x ctrlShow false;
                        _x ctrlSetFade 1;
                        _x ctrlCommit 0;
                        _hiddenCtrls pushBackUnique _x;
                    };
                } forEach (allControls _d);
            };
        } forEach _allHudDisps;

        // W trybie Zeusa (IDD 312) ukryj takze pasek [HRU ZEUS] FPS/AI oraz panele boczne (zostawiajac aktywne sterowanie kamera IDC 50/51)
        private _zeusDisp = findDisplay 312;
        if (!isNull _zeusDisp) then {
            {
                if (!(ctrlIDC _x in [50, 51]) && {ctrlShown _x || {(ctrlFade _x) < 0.99}}) then {
                    _x ctrlShow false;
                    _x ctrlSetFade 1;
                    _x ctrlCommit 0;
                    _hiddenCtrls pushBackUnique _x;
                };
            } forEach (allControls _zeusDisp);
        };

        uiNamespace setVariable ["HRU_QOL_CinHiddenCtrls", _hiddenCtrls];
    } else {
        showHUD true;
        showChat true;

        if (!isNil "diwako_dui_main_toggled_off" && {!isNil {missionNamespace getVariable "HRU_QOL_CinPrevDui"}}) then {
            diwako_dui_main_toggled_off = missionNamespace getVariable ["HRU_QOL_CinPrevDui", false];
            missionNamespace setVariable ["HRU_QOL_CinPrevDui", nil];
        };

        private _aceStam = uiNamespace getVariable ["ace_advanced_fatigue_staminaBarContainer", controlNull];
        if (!isNull _aceStam) then {
            _aceStam ctrlShow true;
        };

        {
            if (!isNull _x) then {
                _x ctrlShow true;
                _x ctrlSetFade 0;
                _x ctrlCommit 0.12;
            };
        } forEach _hiddenCtrls;
        uiNamespace setVariable ["HRU_QOL_CinHiddenCtrls", []];
    };
};

private _pfhId = missionNamespace getVariable ["HRU_QOL_CinPfhId", -1];
if (_pfhId >= 0) then {
    [_pfhId] call CBA_fnc_removePerFrameHandler;
    missionNamespace setVariable ["HRU_QOL_CinPfhId", -1];
};

if (_active) then {
    [true] call _fncApplyHide;
    private _id = [{
        if !(missionNamespace getVariable ["HRU_QOL_CinematicHud", false]) exitWith {};
        if (visibleMap || {dialog && {isNull (findDisplay 312)}}) exitWith {};
        params ["_args"];
        [true] call (_args select 0);
    }, 0.25, [_fncApplyHide]] call CBA_fnc_addPerFrameHandler;
    missionNamespace setVariable ["HRU_QOL_CinPfhId", _id];
    playSound "ReadoutClick";
} else {
    [false] call _fncApplyHide;
    playSound "ReadoutClick";
};
