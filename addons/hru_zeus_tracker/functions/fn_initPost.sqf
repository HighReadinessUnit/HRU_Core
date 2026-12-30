/*
    HRU_zeus_tracker_fnc_initPost
    System wzajemnej widocznosci wielu Zeusow (Multi-Zeus Awareness):
    - 100% niewidzialne dla zwyklych graczy (zero fizycznych obiektow w powietrzu, zero kolizji ze smiglowcami, zero wplywu na FPS serwera!).
    - W widoku kamery 3D Zeusa (IDD 312): rysuje ikone Zeusa + nick + dystans + opcjonalna linie kierunku patrzenia innych aktywnych Zeusow.
    - Na mapie Zeusa (IDD 312 -> IDC 50) oraz na mapie [M] dla Zeusa: rysuje ikone kamery + polprzezroczysty stozek pola widzenia (FOV) + wysokosc AGL kazdego innego Zeusa!
    - Respektuje ukrycie UI Zeusa (BACKSPACE) oraz Tryb Kinowy HRU (Alt + HOME).
*/

if (is3DEN || {!hasInterface}) exitWith {};

// Ustawienia klienta w CBA Addon Options
if (!isNil "CBA_fnc_addSetting") then {
    private _cat = ["HRU Operations", "9. Multi-Zeus Tracker"];
    [
        "HRU_zeus_tracker_enabled",
        "CHECKBOX",
        ["Pokazuj innych Zeusów w kamerze 3D i na mapie", "Gdy na serwerze pracuje kilku Zeusów, widzisz pozycję ich kamer oraz kierunek patrzenia (niewidoczne dla zwykłych graczy)."],
        _cat,
        true,
        0
    ] call CBA_fnc_addSetting;

    [
        "HRU_zeus_tracker_showCone",
        "CHECKBOX",
        ["Rysuj stożek / linię kierunku patrzenia innych Zeusów", "Pokazuje w 3D oraz na mapie Zeusa, w który sektor i na co dokładnie patrzy drugi Zeus."],
        _cat,
        true,
        0
    ] call CBA_fnc_addSetting;
};

// Palette kolorow dla kolejnych Zeusow (zeby latwo odroznic np. 2-3 Game Masterow naraz!)
private _zeusPalette = [
    [0.714, 0.600, 0.443, 0.96], // Kremowo-zloty HRU
    [0.320, 0.820, 0.950, 0.96], // Błękitny taktyczny
    [0.520, 0.900, 0.460, 0.96], // Zielony
    [0.980, 0.660, 0.280, 0.96], // Bursztynowy
    [0.860, 0.500, 0.960, 0.96]  // Fioletowy
];
missionNamespace setVariable ["HRU_ZeusTracker_Palette", _zeusPalette];

[] spawn {
    waitUntil { !isNull player && {!isNil "CBA_missionTime"} && {CBA_missionTime > 0.5} };
    if (call HRU_main_fnc_isMenuScene) exitWith {};

    // Pomocnicza funkcja: czy gracz ma teraz otwarty interfejs Zeusa z widocznym UI?
    private _fncCanDrawZeus = {
        if !(missionNamespace getVariable ["HRU_zeus_tracker_enabled", true]) exitWith { false };
        if (missionNamespace getVariable ["HRU_QOL_CinematicHud", false]) exitWith { false };
        private _zDisp = findDisplay 312;
        if (isNull _zDisp) exitWith { false };
        // Jesli Zeus schowal interfejs klawiszem BACKSPACE, ukryj tez znaczniki innych Zeusow (czyste nagrywanie/screeny)
        private _nativeVis = ({
            (ctrlIDC _x != 84980) && !(ctrlIDC _x in [50, 51]) && ctrlShown _x && ((ctrlFade _x) < 0.5)
        } count (allControls _zDisp)) > 0;
        _nativeVis
    };
    missionNamespace setVariable ["HRU_ZeusTracker_CanDrawFn", _fncCanDrawZeus];

    // 1. Publikacja pozycji i kierunku wlasnej kamery Zeusa co 0.25s (tylko gdy kamera Zeusa jest aktywna i sie poruszyla!)
    [{
        if (isNull player) exitWith {};
        private _cam = curatorCamera;
        private _wasActive = player getVariable ["HRU_ZeusTracker_Active", false];

        if (isNull _cam) exitWith {
            if (_wasActive) then {
                player setVariable ["HRU_ZeusTracker_Active", false, true];
                player setVariable ["HRU_ZeusTracker_State", [], true];
            };
        };

        private _posASL = getPosASL _cam;
        private _dirVec = vectorDir _cam;
        private _altAGL = round ((getPosATL _cam) select 2);

        private _last = missionNamespace getVariable ["HRU_ZeusTracker_LastSent", [[0,0,0], [0,1,0]]];
        private _moved = ((_posASL distance (_last select 0)) > 0.35) || {((_dirVec vectorDotProduct (_last select 1)) < 0.9985)};

        if (!_wasActive || _moved) then {
            missionNamespace setVariable ["HRU_ZeusTracker_LastSent", [_posASL, _dirVec]];
            player setVariable ["HRU_ZeusTracker_Active", true, true];
            player setVariable ["HRU_ZeusTracker_State", [_posASL, _dirVec, _altAGL], true];
        };
    }, 0.25, []] call CBA_fnc_addPerFrameHandler;

    // 2. Render 3D w widoku kamery Zeusa (ikona kamery/oka Zeusa + nick + dystans + wektor wzroku)
    addMissionEventHandler ["Draw3D", {
        if !(call (missionNamespace getVariable ["HRU_ZeusTracker_CanDrawFn", {false}])) exitWith {};
        private _myCam = curatorCamera;
        if (isNull _myCam) exitWith {};

        private _palette  = missionNamespace getVariable ["HRU_ZeusTracker_Palette", [[0.714, 0.600, 0.443, 0.96]]];
        private _showCone = missionNamespace getVariable ["HRU_zeus_tracker_showCone", true];
        private _myPosASL = getPosASL _myCam;

        {
            if (_x != player && {_x getVariable ["HRU_ZeusTracker_Active", false]}) then {
                private _st = _x getVariable ["HRU_ZeusTracker_State", []];
                if (count _st >= 3) then {
                    _st params ["_zPosASL", "_zDirVec", "_zAlt"];
                    private _zPosAGL = ASLToAGL _zPosASL;
                    private _distM = round (_myPosASL distance _zPosASL);
                    private _col = _palette select ((_forEachIndex) mod (count _palette));

                    // Ikona kamery / oka Zeusa unoszaca sie w 3D (widoczna wylacznie dla innych Zeusow!)
                    drawIcon3D [
                        "\a3\Modules_F_Curator\Data\iconCamera_ca.paa",
                        _col,
                        _zPosAGL,
                        1.15, 1.15, 0,
                        format ["ZEUS: %1 (%2 m)", name _x, _distM],
                        2, 0.032, "PuristaSemiBold"
                    ];

                    // Linia wzroku pokazujaca na co patrzy drugi Zeus (promien 35 m)
                    if (_showCone) then {
                        private _lookEndASL = _zPosASL vectorAdd (_zDirVec vectorMultiply 35);
                        private _lineCol = [_col select 0, _col select 1, _col select 2, 0.62];
                        drawLine3D [_zPosAGL, ASLToAGL _lookEndASL, _lineCol];
                    };
                };
            };
        } forEach allPlayers;
    }];

    // 3. Render na Mapie Zeusa (findDisplay 312 -> IDC 50) — ikona Zeusa + obrotowy stozek FOV + wysokosc AGL!
    private _fncDrawZeusOnMap = {
        params ["_map"];
        if !(missionNamespace getVariable ["HRU_zeus_tracker_enabled", true]) exitWith {};
        if (isNull (getAssignedCuratorLogic player)) exitWith {};

        private _palette  = missionNamespace getVariable ["HRU_ZeusTracker_Palette", [[0.714, 0.600, 0.443, 0.96]]];
        private _showCone = missionNamespace getVariable ["HRU_zeus_tracker_showCone", true];

        {
            if (_x != player && {_x getVariable ["HRU_ZeusTracker_Active", false]}) then {
                private _st = _x getVariable ["HRU_ZeusTracker_State", []];
                if (count _st >= 3) then {
                    _st params ["_zPosASL", "_zDirVec", "_zAlt"];
                    private _p2d = [_zPosASL select 0, _zPosASL select 1, 0];
                    private _az  = ((_zDirVec select 0) atan2 (_zDirVec select 1) + 360) mod 360;
                    private _col = _palette select ((_forEachIndex) mod (count _palette));

                    // Polprzezroczysty stozek pola widzenia (FOV) na mapie
                    if (_showCone) then {
                        private _coneLen = (120 + (_zAlt * 1.6)) min 450;
                        private _pL = _p2d getPos [_coneLen, _az - 28]; _pL = [_pL select 0, _pL select 1, 0];
                        private _pR = _p2d getPos [_coneLen, _az + 28]; _pR = [_pR select 0, _pR select 1, 0];
                        private _fillCol = [_col select 0, _col select 1, _col select 2, 0.18];
                        private _edgeCol = [_col select 0, _col select 1, _col select 2, 0.72];

                        _map drawTriangle [[_p2d, _pL, _pR], _fillCol, "#(rgb,8,8,3)color(1,1,1,1)"];
                        _map drawLine [_p2d, _pL, _edgeCol];
                        _map drawLine [_p2d, _pR, _edgeCol];
                    };

                    // Ikona Zeusa + etykieta na mapie
                    _map drawIcon [
                        "\a3\Modules_F_Curator\Data\iconCamera_ca.paa",
                        _col,
                        _p2d,
                        26, 26, _az,
                        format ["ZEUS: %1 (%2m)", name _x, _zAlt],
                        2, 0.044, "PuristaSemiBold"
                    ];
                };
            };
        } forEach allPlayers;
    };
    missionNamespace setVariable ["HRU_ZeusTracker_MapDrawFn", _fncDrawZeusOnMap];

    // Podpiecie pod mape wewnatrz Zeusa (IDD 312 -> IDC 50) oraz zwykla mape [M] (IDD 12 -> IDC 51) dla posiadaczy Zeusa
    [{
        disableSerialization;
        private _zDisp = findDisplay 312;
        if (!isNull _zDisp) then {
            private _zMap = _zDisp displayCtrl 50;
            if (!isNull _zMap && {!(_zMap getVariable ["HRU_ZeusTracker_Hooked", false])}) then {
                _zMap setVariable ["HRU_ZeusTracker_Hooked", true];
                _zMap ctrlAddEventHandler ["Draw", {
                    _this call (missionNamespace getVariable ["HRU_ZeusTracker_MapDrawFn", {}]);
                }];
            };
        };

        private _mDisp = findDisplay 12;
        if (!isNull _mDisp && {!isNull (getAssignedCuratorLogic player)}) then {
            private _mCtrl = _mDisp displayCtrl 51;
            if (!isNull _mCtrl && {!(_mCtrl getVariable ["HRU_ZeusTracker_Hooked", false])}) then {
                _mCtrl setVariable ["HRU_ZeusTracker_Hooked", true];
                _mCtrl ctrlAddEventHandler ["Draw", {
                    _this call (missionNamespace getVariable ["HRU_ZeusTracker_MapDrawFn", {}]);
                }];
            };
        };
    }, 0.5, []] call CBA_fnc_addPerFrameHandler;
};
