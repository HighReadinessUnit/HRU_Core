/*
    HRU_intel_fnc_initPost
    Inicjalizacja systemu wywiadowczego mapy, zakladki Dispatch journal w menu mapy oraz integracji z ZEN.
    Odporna na tryb Multiplayer, respawn oraz zmiane slotu / strony w trakcie sesji.
*/

if (isServer && {isNil {missionNamespace getVariable "HRU_Intel_Entries"}}) then {
    missionNamespace setVariable ["HRU_Intel_Entries", [], true];
};

["HRU_intel_entryAdded", {
    params [["_entry", createHashMap], ["_silent", false]];
    if (!hasInterface) exitWith {};

    private _sideFilter = _entry getOrDefault ["side", sideUnknown];
    if (!(_sideFilter isEqualTo sideUnknown) && {side group player != _sideFilter}) exitWith {};

    missionNamespace setVariable ["HRU_Intel_HasUnread", true];

    private _title = _entry getOrDefault ["title", "Nowy cel"];
    private _body  = _entry getOrDefault ["body", ""];
    private _grid  = _entry getOrDefault ["grid", "------"];
    [format ["[INTEL // GRID %1] %2 — %3", _grid, _title, _body], _silent] call HRU_intel_fnc_addDispatchLog;

    if (!isNull (findDisplay 12)) then {
        call HRU_intel_fnc_initMapOverlay;
        call HRU_intel_fnc_renderDrawerContent;
    };
}] call CBA_fnc_addEventHandler;

["HRU_intel_dispatchAdded", {
    params [["_message", ""], ["_sideFilter", sideUnknown], ["_notify", true]];
    if (!hasInterface || {_message isEqualTo ""}) exitWith {};
    if (!(_sideFilter isEqualTo sideUnknown) && {side group player != _sideFilter}) exitWith {};

    [_message, !_notify] call HRU_intel_fnc_addDispatchLog;
}] call CBA_fnc_addEventHandler;

if (!isNil "zen_custom_modules_fnc_register") then {
    ["HRU Operations", "Wyslij Intel / Dispatch", {
        params ["_pos", "_attachedObj"];
        missionNamespace setVariable ["HRU_Intel_ZeusTargetPos", ASLToAGL _pos];
        createDialog "HRU_ZeusIntelDialog";
        private _disp = findDisplay 84250;
        if (!isNull _disp) then {
            private _cmb = _disp displayCtrl 84253;
            _cmb lbAdd "Marker na mapie: TAK + Powiadomienie dla wszystkich";
            _cmb lbAdd "Marker na mapie: NIE (tylko wpis tekstowy + Grid)";
            _cmb lbSetCurSel 0;
        };
    }] call zen_custom_modules_fnc_register;
};

if (!hasInterface) exitWith {};

[] spawn {
    waitUntil { !isNull player };

    private _fncEnsureDiary = {
        if (isNull player) exitWith {};
        if !(player diarySubjectExists "hru_dispatch_journal") then {
            player createDiarySubject ["hru_dispatch_journal", "Dispatch journal"];
            [
                "System łączności operacyjnej HRU aktywny. W tej zakładce zapisywane są wszystkie komunikaty dowództwa i aktualizacje wywiadowcze.",
                true
            ] call HRU_intel_fnc_addDispatchLog;

            {
                private _title = _x getOrDefault ["title", "Intel"];
                private _body  = _x getOrDefault ["body", ""];
                private _grid  = _x getOrDefault ["grid", "------"];
                [format ["[INTEL // GRID %1] %2 — %3", _grid, _title, _body], true] call HRU_intel_fnc_addDispatchLog;
            } forEach (missionNamespace getVariable ["HRU_Intel_Entries", []]);
        };

        if !(player diarySubjectExists "hru_keybinds") then {
            player createDiarySubject ["hru_keybinds", "HRU: Klawiszologia"];
            player createDiaryRecord ["hru_keybinds", [
                "Skróty Klawiszowe HRU Core",
                "<font color='#b69971' size='15'>PODSTAWOWE SKRÓTY MODA @HRU_Core</font><br/><br/>" +
                "<font color='#FFD54F'>[Shift + H]</font> — Otwórz tablet <b>HRUTAB</b> (Operator / Logistyka HRULOG / Panel Admina HRUSTAFF)<br/>" +
                "<font color='#FFD54F'>[Shift + T]</font> — <b>Ping Taktyczny 3D</b> w kolorze Twojej sekcji / drużyny<br/>" +
                "<font color='#FFD54F'>[Shift + J]</font> — Przełącz boczne okienko <b>Gotowości Drużyny</b> (dla Dowódcy / SL)<br/>" +
                "<font color='#FFD54F'>[END]</font> — Bezpieczne wyciszenie dźwięku (Audio Ducking)<br/>" +
                "<font color='#FFD54F'>[Alt + HOME]</font> — <b>Tryb Kinowy</b> (ukryj / pokaż cały HUD gry łącznie ze staminą i modami)<br/>" +
                "<font color='#FFD54F'>[M]</font> — Mapa taktyczna: górny pasek <b>Briefing</b> | <b>ORBAT (LIVE)</b> | <b>Cele / Intel</b><br/>" +
                "<font color='#FFD54F'>[Win / ACE Self-Interact]</font> → Wyposażenie → <b>Ekran Spawna 3D</b> (podczas SafeStartu) / <b>Zgłoś Gotowość</b><br/><br/>" +
                "<font color='#b69971' size='14'>TABLET cTab / LOGISTYKA</font><br/>" +
                "• Na pulpicie tabletu <b>@cTAB Advanced</b> dostępne są aplikacje: <b>HRUTAB</b>, <b>HRULOG</b> (Logistyka) oraz <b>HRUSTAFF</b> (Admin/Zeus).<br/>" +
                "• Wszystkie skróty możesz zmienić w: <i>ESC → Opcje → Sterowanie → Konfiguruj dodatki → HRU Operations</i>."
            ]];
        };
    };

    call _fncEnsureDiary;

    addMissionEventHandler ["Map", {
        params ["_mapIsOpened"];
        if (_mapIsOpened && {missionNamespace getVariable ["HRU_intel_enableMapOverlay", true]}) then {
            [] spawn {
                uiSleep 0.02;
                if !(player diarySubjectExists "hru_dispatch_journal") then {
                    player createDiarySubject ["hru_dispatch_journal", "Dispatch journal"];
                };
                call HRU_intel_fnc_initMapOverlay;
                call HRU_intel_fnc_renderDrawerContent;
            };
        };
    }];

    // Zabezpieczenie na wypadek przelaczenia postaci (TeamSwitch / Respawn) lub wczesniej otwartej mapy
    [{
        if (isNull player) exitWith {};
        if !(player diarySubjectExists "hru_dispatch_journal") then {
            player createDiarySubject ["hru_dispatch_journal", "Dispatch journal"];
        };
        private _mapDisp = findDisplay 12;
        if (!isNull _mapDisp && {visibleMap} && {isNull (_mapDisp displayCtrl 84201)} && {missionNamespace getVariable ["HRU_intel_enableMapOverlay", true]}) then {
            call HRU_intel_fnc_initMapOverlay;
            call HRU_intel_fnc_renderDrawerContent;
        };
    }, 1.0, []] call CBA_fnc_addPerFrameHandler;
};
