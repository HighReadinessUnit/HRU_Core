/*
    HRU_safestart_fnc_playIntroSequence
    Odtwarza sekwencje ujec filmowych i animowanej mapy taktycznej skonfigurowanych modulami 3DEN:
    - HRU_Module_IntroShot (CAMERA_PAN, CAMERA_ORBIT, CAMERA_STATIC, MAP_OVERVIEW)
    - HRU_Module_IntroMapMove (ikony NATO APP-6 + wektorowe symbole Mission Verbs: Axis of Advance, CATK, Clear, Block, Fix, Destroy, Secure, Isolate, Support by Fire, Withdraw)
    - HRU_Module_IntroFrontline (stala lub animowana wojskowa linia frontu FLOT: niebieski pas wlasny + czerwony pas wroga + zabki stycznosci)
    Klawisz [SPACJA] pozwala pominac intro w dowolnym momencie.
*/

if (!hasInterface || {isNull player}) exitWith {};
if (missionNamespace getVariable ["HRU_Intro_Playing", false]) exitWith {};

private _rawShots = missionNamespace getVariable ["HRU_Intro_Shots", []];
if (count _rawShots == 0) exitWith {
    [] spawn HRU_safestart_fnc_playCinematicIntro;
};

missionNamespace setVariable ["HRU_Intro_Playing", true];
missionNamespace setVariable ["HRU_Intro_Skip", false];

[_rawShots] spawn {
    params ["_rawShots"];
    disableSerialization;

    private _sorted = [_rawShots, [], { _x getOrDefault ["order", 1] }, "ASCEND"] call BIS_fnc_sortBy;

    private _skipEH = -1;
    if (!isNull (findDisplay 46)) then {
        _skipEH = (findDisplay 46) displayAddEventHandler ["KeyDown", {
            params ["_d", "_key"];
            if (_key == 57) then {
                missionNamespace setVariable ["HRU_Intro_Skip", true];
                true
            } else { false };
        }];
    };

    showHUD false;
    [0, 0.4, false] call BIS_fnc_cinemaBorder;

    private _cam = "camera" camCreate (getPosATL player);
    private _tempMarkers = [];
    private _mapDrawEH = -1;
    private _mapCtrl = controlNull;

    {
        if (missionNamespace getVariable ["HRU_Intro_Skip", false]) exitWith {};

        private _type   = _x getOrDefault ["type", "CAMERA_PAN"];
        private _dur    = (_x getOrDefault ["duration", 7]) max 2;
        private _hgt    = (_x getOrDefault ["height", 12]) max 2;
        private _title  = _x getOrDefault ["title", ""];
        private _sub    = _x getOrDefault ["subtitle", ""];
        private _vis    = _x getOrDefault ["vision", 0];
        private _music  = _x getOrDefault ["music", ""];
        private _pos    = _x getOrDefault ["pos", getPosATL player];
        private _dir    = _x getOrDefault ["dir", 0];
        private _tgtObj = _x getOrDefault ["target", objNull];

        if (_music != "") then { playMusic _music; };

        if (_title != "" || {_sub != ""}) then {
            titleText [
                format [
                    "<t size='1.75' font='PuristaBold' color='#b69971'>%1</t><br/><t size='0.95' font='PuristaMedium' color='#E8DEC8'>%2</t><br/><t size='0.65' color='#8D8477'>[SPACJA — Pomiń Intro]</t>",
                    _title, _sub
                ],
                "PLAIN DOWN", ((_dur * 0.14) max 0.90), true, true
            ];
        } else {
            titleText ["<t size='0.65' color='#8D8477'>[SPACJA — Pomiń Intro]</t>", "PLAIN DOWN", ((_dur * 0.14) max 0.65), true, true];
        };

        // --- TRYB A: ANIMOWANA MAPA TAKTYCZNA NATO (APP-6 MISSION VERBS + LINIA FRONTU FLOT) ---
        if (_type == "MAP_OVERVIEW") then {
            _cam cameraEffect ["TERMINATE", "BACK"];
            openMap [true, true];
            uiSleep 0.15;

            private _mDisp = findDisplay 12;
            _mapCtrl = if (!isNull _mDisp) then { _mDisp displayCtrl 51 } else { controlNull };
            private _moves = missionNamespace getVariable ["HRU_Intro_MapMoves", []];
            private _flots = missionNamespace getVariable ["HRU_Intro_Frontlines", []];

            // Wylicz srodek mapy obejmujacy znaczniki i linie frontu
            private _pts = [];
            {
                _pts pushBack (_x get "startPos");
                _pts pushBack (_x get "endPos");
            } forEach _moves;
            { _pts pushBack (_x get "pos"); } forEach _flots;

            private _centerX = _pos select 0;
            private _centerY = _pos select 1;
            if (count _pts > 0) then {
                private _sx = 0; private _sy = 0;
                { _sx = _sx + (_x select 0); _sy = _sy + (_x select 1); } forEach _pts;
                _centerX = _sx / (count _pts);
                _centerY = _sy / (count _pts);
            };

            if (!isNull _mapCtrl) then {
                _mapCtrl ctrlMapAnimAdd [0, 0.15, [_centerX, _centerY]];
                ctrlMapAnimCommit _mapCtrl;
                uiSleep 0.1;
                _mapCtrl ctrlMapAnimAdd [_dur, 0.085, [_centerX, _centerY]];
                ctrlMapAnimCommit _mapCtrl;
            };

            // Stan animacji jednostek NATO
            private _animState = [];
            {
                private _ico = _x getOrDefault ["icon", "b_inf"];
                private _mId = "";
                if (_ico != "") then {
                    _mId = format ["HRU_IntroMkr_%1", _forEachIndex];
                    deleteMarkerLocal _mId;
                    private _m = createMarkerLocal [_mId, _x get "startPos"];
                    _m setMarkerTypeLocal _ico;
                    _m setMarkerColorLocal (_x get "color");
                    _m setMarkerTextLocal (_x get "text");
                    _m setMarkerSizeLocal [1.15, 1.15];
                    _tempMarkers pushBack _mId;
                };

                private _cCol = switch (_x get "color") do {
                    case "ColorEAST":   { [0.85, 0.14, 0.14, 0.92] };
                    case "ColorOrange": { [0.95, 0.55, 0.10, 0.95] };
                    case "ColorGreen":  { [0.20, 0.78, 0.30, 0.92] };
                    case "ColorYellow": { [0.95, 0.85, 0.20, 0.95] };
                    default             { [0.16, 0.48, 0.92, 0.95] };
                };

                _animState pushBack [
                    _mId,
                    _x get "startPos",
                    _x get "endPos",
                    _x get "delay",
                    _x get "duration",
                    _x getOrDefault ["trail", true],
                    _cCol,
                    _x get "startPos",
                    _x getOrDefault ["tacSym", "AXIS_ATTACK"],
                    _x getOrDefault ["dir", 0],
                    _x getOrDefault ["text", ""]
                ];
            } forEach _moves;

            // Stan animacji linii frontu FLOT (stalej lub ruchomej)
            private _flotState = [];
            {
                _flotState pushBack [
                    _x getOrDefault ["label", "FLOT"],
                    _x get "pos",
                    _x getOrDefault ["dir", 0],
                    _x getOrDefault ["width", 700],
                    _x getOrDefault ["moveDist", 0],
                    _x getOrDefault ["delay", 0.5],
                    _x getOrDefault ["duration", 5],
                    _x get "pos"
                ];
            } forEach _flots;

            missionNamespace setVariable ["HRU_Intro_MapAnimState", _animState];
            missionNamespace setVariable ["HRU_Intro_FlotAnimState", _flotState];

            // Wektorowy renderer NATO APP-6 + FLOT w 60 FPS!
            if (!isNull _mapCtrl) then {
                _mapDrawEH = _mapCtrl ctrlAddEventHandler ["Draw", {
                    params ["_map"];

                    // 1. Rysuj wyrazna linie frontu (FLOT) w stylu map sztabowych (wypelnione terytoria + zolto-czarny pas kreskowany!)
                    {
                        _x params ["_lbl", "_baseP", "_dir", "_w", "_mDist", "_del", "_mdur", "_curC"];
                        private _half = _w * 0.5;

                        // Naturalna, lekko lamana linia frontu (5 wezlow taktycznych)
                        private _nodes = [];
                        private _offsets = [0, 26, -18, 22, 0];
                        for "_n" from 0 to 4 do {
                            private _lat = -_half + (_w * (_n / 4));
                            private _pSide = _curC getPos [_lat, _dir + 90];
                            private _pNode = _pSide getPos [_offsets select _n, _dir];
                            _nodes pushBack [_pNode select 0, _pNode select 1, 0];
                        };

                        // Glebokie wypelnione terytorium (czerwone wroga z przodu, niebieskie wlasne z tylu) przez drawTriangle!
                        private _depth = (_w * 0.45) max 260;
                        private _bandW = 24;
                        for "_i" from 0 to 3 do {
                            private _a = _nodes select _i;
                            private _b = _nodes select (_i + 1);

                            private _aE = _a getPos [_depth, _dir]; _aE = [_aE select 0, _aE select 1, 0];
                            private _bE = _b getPos [_depth, _dir]; _bE = [_bE select 0, _bE select 1, 0];
                            private _aF = _a getPos [_depth, _dir + 180]; _aF = [_aF select 0, _aF select 1, 0];
                            private _bF = _b getPos [_depth, _dir + 180]; _bF = [_bF select 0, _bF select 1, 0];

                            // Czerwone terytorium przeciwnika + niebieskie terytorium sojusznicze
                            _map drawTriangle [[_a, _b, _bE, _a, _bE, _aE], [0.78, 0.12, 0.10, 0.24], "#(rgb,8,8,3)color(1,1,1,1)"];
                            _map drawTriangle [[_a, _b, _bF, _a, _bF, _aF], [0.12, 0.42, 0.88, 0.22], "#(rgb,8,8,3)color(1,1,1,1)"];

                            // Wyrazny zolto-bursztynowy pas graniczny FLOT (jak na zrzutach stref frontowych!)
                            private _aTop = _a getPos [_bandW * 0.5, _dir]; _aTop = [_aTop select 0, _aTop select 1, 0];
                            private _bTop = _b getPos [_bandW * 0.5, _dir]; _bTop = [_bTop select 0, _bTop select 1, 0];
                            private _aBot = _a getPos [_bandW * 0.5, _dir + 180]; _aBot = [_aBot select 0, _aBot select 1, 0];
                            private _bBot = _b getPos [_bandW * 0.5, _dir + 180]; _bBot = [_bBot select 0, _bBot select 1, 0];

                            _map drawTriangle [[_aBot, _bBot, _bTop, _aBot, _bTop, _aTop], [0.92, 0.72, 0.14, 0.52], "#(rgb,8,8,3)color(1,1,1,1)"];

                            // Grube ciemne krawedzie pasa FLOT
                            _map drawLine [_aTop, _bTop, [0.10, 0.08, 0.04, 0.95]];
                            _map drawLine [_aBot, _bBot, [0.10, 0.08, 0.04, 0.95]];

                            // Gestosciowe ukosne kreskowanie (/// paski ostrzegawcze wewnatrz pasa FLOT)
                            private _segLen = _a distance2D _b;
                            private _hatches = (round (_segLen / 18)) max 4;
                            for "_h" from 0 to (_hatches - 1) do {
                                private _f1 = _h / _hatches;
                                private _f2 = ((_h + 0.55) / _hatches) min 1;
                                private _hB = [(_aBot select 0) + ((_bBot select 0) - (_aBot select 0)) * _f1, (_aBot select 1) + ((_bBot select 1) - (_aBot select 1)) * _f1, 0];
                                private _hT = [(_aTop select 0) + ((_bTop select 0) - (_aTop select 0)) * _f2, (_aTop select 1) + ((_bTop select 1) - (_aTop select 1)) * _f2, 0];
                                _map drawLine [_hB, _hT, [0.08, 0.06, 0.03, 0.90]];
                            };
                        };

                        // Etykieta FLOT na srodku linii
                        if (_lbl != "") then {
                            private _lblP = _curC getPos [34, _dir];
                            _map drawIcon [
                                "\a3\ui_f\data\map\markers\military\dot_CA.paa",
                                [1, 0.88, 0.35, 1],
                                [_lblP select 0, _lblP select 1, 0],
                                0, 0, 0,
                                _lbl, 2, 0.046, "PuristaBold"
                            ];
                        };
                    } forEach (missionNamespace getVariable ["HRU_Intro_FlotAnimState", []]);

                    // 2. Rysuj wektorowe symbole taktyczne NATO (Mission Verbs)
                    {
                        _x params ["_mId", "_p0", "_p1", "_del", "_mdur", "_trail", "_col", "_curP", "_sym", "_dir", "_lbl"];
                        if (!_trail || {_sym == "NONE"}) then { continue };

                        private _dNow = _p0 distance2D _curP;
                        private _ang  = if (_dNow > 2) then { _p0 getDir _curP } else { _dir };

                        switch (_sym) do {
                            case "AXIS_ATTACK";
                            case "COUNTER_ATTACK": {
                                // Klasyczna szeroka strzalka osi natarcia NATO (z pelnym polprzezroczystym wypelnieniem drawTriangle!)
                                if (_dNow > 15) then {
                                    private _sw = 18;
                                    private _hw = 38;
                                    private _hl = (_dNow * 0.28) min 50 max 20;
                                    private _neck = _curP getPos [_hl, _ang + 180];

                                    private _sL = _p0 getPos [_sw, _ang - 90]; _sL = [_sL select 0, _sL select 1, 0];
                                    private _sR = _p0 getPos [_sw, _ang + 90]; _sR = [_sR select 0, _sR select 1, 0];
                                    private _nL = _neck getPos [_sw, _ang - 90]; _nL = [_nL select 0, _nL select 1, 0];
                                    private _nR = _neck getPos [_sw, _ang + 90]; _nR = [_nR select 0, _nR select 1, 0];
                                    private _hL = _neck getPos [_hw, _ang - 90]; _hL = [_hL select 0, _hL select 1, 0];
                                    private _hR = _neck getPos [_hw, _ang + 90]; _hR = [_hR select 0, _hR select 1, 0];
                                    private _tip = [_curP select 0, _curP select 1, 0];

                                    private _fillCol = [_col select 0, _col select 1, _col select 2, 0.24];
                                    _map drawTriangle [[_sL, _nL, _nR, _sL, _nR, _sR, _hL, _tip, _hR], _fillCol, "#(rgb,8,8,3)color(1,1,1,1)"];

                                    if (_sym == "COUNTER_ATTACK") then {
                                        private _segs = 6;
                                        for "_i" from 0 to (_segs - 1) step 2 do {
                                            private _f1 = _i / _segs;
                                            private _f2 = ((_i + 1) / _segs) min 1;
                                            _map drawLine [
                                                [(_sL select 0) + ((_nL select 0) - (_sL select 0)) * _f1, (_sL select 1) + ((_nL select 1) - (_sL select 1)) * _f1, 0],
                                                [(_sL select 0) + ((_nL select 0) - (_sL select 0)) * _f2, (_sL select 1) + ((_nL select 1) - (_sL select 1)) * _f2, 0],
                                                _col
                                            ];
                                            _map drawLine [
                                                [(_sR select 0) + ((_nR select 0) - (_sR select 0)) * _f1, (_sR select 1) + ((_nR select 1) - (_sR select 1)) * _f1, 0],
                                                [(_sR select 0) + ((_nR select 0) - (_sR select 0)) * _f2, (_sR select 1) + ((_nR select 1) - (_sR select 1)) * _f2, 0],
                                                _col
                                            ];
                                        };
                                        _map drawLine [_nL, _hL, _col];
                                        _map drawLine [_hL, _tip, _col];
                                        _map drawLine [_tip, _hR, _col];
                                        _map drawLine [_hR, _nR, _col];
                                        private _mid = _p0 getPos [_dNow * 0.45, _ang];
                                        _map drawIcon ["\a3\ui_f\data\map\markers\military\dot_CA.paa", _col, [_mid select 0, _mid select 1, 0], 0, 0, 0, "CATK", 2, 0.042, "PuristaBold"];
                                    } else {
                                        _map drawLine [_sL, _nL, _col];
                                        _map drawLine [_nL, _hL, _col];
                                        _map drawLine [_hL, _tip, _col];
                                        _map drawLine [_tip, _hR, _col];
                                        _map drawLine [_hR, _nR, _col];
                                        _map drawLine [_nR, _sR, _col];
                                        _map drawLine [_sL, _sR, _col];
                                    };
                                };
                            };

                            case "CLEAR": {
                                // 3 rownolegle strzalki natarcia zakonczone pionowa linia graniczna (Clear)
                                if (_dNow > 15) then {
                                    private _barL = _curP getPos [34, _ang - 90];
                                    private _barR = _curP getPos [34, _ang + 90];
                                    _map drawLine [_barL, _barR, _col];
                                    {
                                        private _a0 = _p0 getPos [_x, _ang + 90];
                                        private _a1 = _curP getPos [_x, _ang + 90];
                                        _map drawArrow [_a0, _a1, _col];
                                    } forEach [-26, 0, 26];
                                    private _mid = _p0 getPos [_dNow * 0.5, _ang];
                                    _map drawIcon ["\a3\ui_f\data\map\markers\military\dot_CA.paa", _col, _mid, 0, 0, 0, "C", 2, 0.042, "PuristaBold"];
                                };
                            };

                            case "BLOCK": {
                                // Linia natarcia + szeroka poprzeczka T (Block)
                                private _bP = if (_dNow > 10) then { _curP } else { _p0 getPos [55, _ang] };
                                _map drawLine [_p0, _bP, _col];
                                _map drawLine [_bP getPos [42, _ang - 90], _bP getPos [42, _ang + 90], _col];
                                _map drawIcon ["\a3\ui_f\data\map\markers\military\dot_CA.paa", _col, _bP getPos [14, _ang + 180], 0, 0, 0, "BLK", 2, 0.038, "PuristaBold"];
                            };

                            case "ATTACK_BY_FIRE": {
                                // Skrzydelka stanowiska + strzalka ognia (Attack by Fire)
                                private _bL = _curP getPos [28, _ang - 90];
                                private _bR = _curP getPos [28, _ang + 90];
                                _map drawLine [_bL, _bR, _col];
                                _map drawLine [_bL, _bL getPos [20, _ang - 135], _col];
                                _map drawLine [_bR, _bR getPos [20, _ang + 135], _col];
                                _map drawArrow [_curP, _curP getPos [60, _ang], _col];
                            };

                            case "SUPPORT_BY_FIRE": {
                                // Dwustronna baza + 2 strzalki wsparcia ogniowego (Support by Fire)
                                private _bL = _curP getPos [32, _ang - 90];
                                private _bR = _curP getPos [32, _ang + 90];
                                _map drawLine [_bL, _bR, _col];
                                _map drawLine [_bL, _bL getPos [18, _ang - 135], _col];
                                _map drawLine [_bR, _bR getPos [18, _ang + 135], _col];
                                _map drawArrow [_bL, _bL getPos [55, _ang], _col];
                                _map drawArrow [_bR, _bR getPos [55, _ang], _col];
                            };

                            case "FIX": {
                                // Zygzak wiazania przeciwnika + strzalka (Fix)
                                if (_dNow > 20) then {
                                    private _q1 = _p0 getPos [_dNow * 0.25, _ang];
                                    private _q2 = (_p0 getPos [_dNow * 0.42, _ang]) getPos [24, _ang - 90];
                                    private _q3 = (_p0 getPos [_dNow * 0.58, _ang]) getPos [24, _ang + 90];
                                    private _q4 = _p0 getPos [_dNow * 0.75, _ang];
                                    _map drawLine [_p0, _q1, _col];
                                    _map drawLine [_q1, _q2, _col];
                                    _map drawLine [_q2, _q3, _col];
                                    _map drawLine [_q3, _q4, _col];
                                    _map drawArrow [_q4, _curP, _col];
                                };
                            };

                            case "DESTROY": {
                                // Krzyz X na celu (Destroy)
                                private _sz = 38;
                                _map drawLine [_curP getPos [_sz, 45], _curP getPos [_sz, 225], _col];
                                _map drawLine [_curP getPos [_sz, 135], _curP getPos [_sz, 315], _col];
                                _map drawIcon ["\a3\ui_f\data\map\markers\military\dot_CA.paa", _col, _curP, 0, 0, 0, "D", 2, 0.044, "PuristaBold"];
                            };

                            case "SECURE";
                            case "ISOLATE": {
                                // Otwarty luk otaczajacy (Secure) lub pierscien z zabkami do srodka (Isolate)
                                private _r = 46;
                                private _prev = [];
                                for "_a" from 25 to 335 step 20 do {
                                    private _pt = _curP getPos [_r, _ang + _a];
                                    if (count _prev > 0) then { _map drawLine [_prev, _pt, _col]; };
                                    if (_sym == "ISOLATE" && {(_a mod 40) == 25}) then {
                                        _map drawLine [_pt, _curP getPos [_r - 14, _ang + _a + 10], _col];
                                    };
                                    _prev = _pt;
                                };
                                _map drawArrow [_curP getPos [_r, _ang + 325], _curP getPos [_r, _ang + 345], _col];
                                private _tag = if (_sym == "ISOLATE") then { "ISO" } else { "SEC" };
                                _map drawIcon ["\a3\ui_f\data\map\markers\military\dot_CA.paa", _col, _curP getPos [_r + 12, _ang + 90], 0, 0, 0, _tag, 2, 0.038, "PuristaBold"];
                            };

                            case "WITHDRAW": {
                                // Luk wycofania ze strzalka (Withdraw / Disengage)
                                if (_dNow > 15) then {
                                    private _turn = _p0 getPos [32, _ang + 90];
                                    _map drawLine [_p0, _turn, _col];
                                    _map drawArrow [_turn, _curP, _col];
                                    _map drawIcon ["\a3\ui_f\data\map\markers\military\dot_CA.paa", _col, _curP getPos [18, _ang + 180], 0, 0, 0, "W", 2, 0.042, "PuristaBold"];
                                };
                            };
                        };
                    } forEach (missionNamespace getVariable ["HRU_Intro_MapAnimState", []]);
                }];
            };

            // Plynna interpolacja 60 FPS dla jednostek NATO i linii frontu FLOT
            private _t0 = diag_tickTime;
            while { (diag_tickTime - _t0) < _dur && {!(missionNamespace getVariable ["HRU_Intro_Skip", false])} } do {
                private _el = diag_tickTime - _t0;
                {
                    _x params ["_mId", "_p0", "_p1", "_del", "_mdur"];
                    private _t = ((_el - _del) / (_mdur max 0.1)) max 0 min 1;
                    private _sm = _t * _t * (3 - 2 * _t);
                    private _nx = (_p0 select 0) + ((_p1 select 0) - (_p0 select 0)) * _sm;
                    private _ny = (_p0 select 1) + ((_p1 select 1) - (_p0 select 1)) * _sm;
                    if (_mId != "") then { _mId setMarkerPosLocal [_nx, _ny]; };
                    _x set [7, [_nx, _ny]];
                } forEach _animState;

                {
                    _x params ["_lbl", "_baseP", "_fDir", "_w", "_mDist", "_del", "_mdur"];
                    if (_mDist > 0) then {
                        private _t = ((_el - _del) / (_mdur max 0.1)) max 0 min 1;
                        private _sm = _t * _t * (3 - 2 * _t);
                        _x set [7, _baseP getPos [_mDist * _sm, _fDir]];
                    };
                } forEach _flotState;

                uiSleep 0.016;
            };

            if (!isNull _mapCtrl && {_mapDrawEH >= 0}) then {
                _mapCtrl ctrlRemoveEventHandler ["Draw", _mapDrawEH];
                _mapDrawEH = -1;
            };
            openMap [false, false];
        } else {
            // --- TRYB B: UJECIA KAMERY FILMOWEJ (PAN / ORBIT / STATIC) ---
            _cam cameraEffect ["INTERNAL", "BACK"];
            camUseNVG (_vis == 1);
            if (_vis == 2) then { true setCamUseTi 0; } else { false setCamUseTi 0; };

            private _tgtPos = if (!isNull _tgtObj) then {
                private _tp = getPosATL _tgtObj;
                [_tp select 0, _tp select 1, (_tp select 2) + 1.5]
            } else {
                private _fp = _pos getPos [65, _dir];
                [_fp select 0, _fp select 1, 2]
            };

            if (_type == "CAMERA_ORBIT") then {
                private _rad = ((_pos distance2D _tgtPos) max 18) min 90;
                private _startAng = _tgtPos getDir _pos;
                private _t0 = diag_tickTime;
                while { (diag_tickTime - _t0) < _dur && {!(missionNamespace getVariable ["HRU_Intro_Skip", false])} } do {
                    private _p = ((diag_tickTime - _t0) / _dur) min 1;
                    private _ang = _startAng + (_p * 120);
                    private _cx = (_tgtPos select 0) + (sin _ang) * _rad;
                    private _cy = (_tgtPos select 1) + (cos _ang) * _rad;
                    _cam camSetPos [_cx, _cy, _hgt];
                    _cam camSetTarget _tgtPos;
                    _cam camSetFov (0.72 - (_p * 0.16));
                    _cam camCommit 0.05;
                    uiSleep 0.03;
                };
            } else {
                private _startPos = [_pos select 0, _pos select 1, _hgt];
                private _endPos = if (_type == "CAMERA_PAN") then {
                    private _ep = _pos getPos [35, _dir + 15];
                    [_ep select 0, _ep select 1, (_hgt * 0.75) max 3]
                } else {
                    _startPos
                };

                _cam camSetPos _startPos;
                _cam camSetTarget _tgtPos;
                _cam camSetFov 0.78;
                _cam camCommit 0;

                _cam camSetPos _endPos;
                _cam camSetTarget _tgtPos;
                _cam camSetFov 0.50;
                _cam camCommit _dur;

                private _t0 = diag_tickTime;
                while { (diag_tickTime - _t0) < _dur && {!(missionNamespace getVariable ["HRU_Intro_Skip", false])} } do {
                    uiSleep 0.05;
                };
            };
        };
    } forEach _sorted;

    titleText ["", "PLAIN DOWN", 0.3];
    camUseNVG false;
    false setCamUseTi 0;
    _cam cameraEffect ["TERMINATE", "BACK"];
    camDestroy _cam;
    if (!isNull _mapCtrl && {_mapDrawEH >= 0}) then { _mapCtrl ctrlRemoveEventHandler ["Draw", _mapDrawEH]; };
    { deleteMarkerLocal _x; } forEach _tempMarkers;
    openMap [false, false];
    [1, 0.5, false] call BIS_fnc_cinemaBorder;
    showHUD true;

    if (_skipEH >= 0 && {!isNull (findDisplay 46)}) then {
        (findDisplay 46) displayRemoveEventHandler ["KeyDown", _skipEH];
    };

    missionNamespace setVariable ["HRU_Intro_Playing", false];
};
