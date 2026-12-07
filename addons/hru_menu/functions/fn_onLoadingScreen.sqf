/*
    HRU_menu_fnc_onLoadingScreen
    Wywolywane automatycznie przy kazdym ekranie ladowania (start gry, wczytywanie mapy, edytor, dolaczanie do serwera MP, ladowanie misji).
    Podmienia tlo na losowe zdjecie z herbem High Readiness Unit!
*/

disableSerialization;
params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

private _loadImg = ["LOAD"] call HRU_menu_fnc_pickRandomMedia;
if (_loadImg == "") exitWith {};

// Pomocnicze sprawdzenie czy styl kontrolki CT_STATIC (0) ma flage ST_PICTURE (48 = 0x30)
private _fncIsPictureCtrl = {
    params ["_ctrl"];
    if (ctrlType _ctrl != 0) exitWith { false };
    private _st = ctrlStyle _ctrl;
    ((floor (_st / 16)) mod 4) == 3
};

// 1. Nasza dedykowana warstwa tla HRU_LoadBg (IDC 84910)
private _hruBg = _display displayCtrl 84910;
if (!isNull _hruBg) then {
    _hruBg ctrlSetText _loadImg;
};

// 2. Podmiana natywnej kontrolki LoadingPic (IDC 1 w RscDisplayLoading)
private _loadingPic = _display displayCtrl 1;
if (!isNull _loadingPic && {ctrlType _loadingPic == 0}) then {
    _loadingPic ctrlSetText _loadImg;
};

// 3. Na ekranie startowym gry (RscDisplayStart) ukrywamy szare tlo grupy LoadingStart (IDC 2300),
//    aby losowy ekran ladowania HRU z logo byl widoczny od pierwszej sekundy uruchamiania Arma 3
private _loadingStartGrp = _display displayCtrl 2300;
if (!isNull _loadingStartGrp) then {
    {
        if (ctrlParentControlsGroup _x isEqualTo _loadingStartGrp && {ctrlType _x == 0}) then {
            private _pos = ctrlPosition _x;
            if ((_pos select 2) > (0.8 * safezoneW)) then {
                if ([_x] call _fncIsPictureCtrl) then {
                    _x ctrlSetText _loadImg;
                    _x ctrlSetTextColor [1, 1, 1, 1];
                } else {
                    _x ctrlSetBackgroundColor [0, 0, 0, 0];
                };
            };
        };
    } forEach (allControls _display);
};

// 4. Na ekranach RscDisplayLoadMission / RscDisplayClient podmieniamy domyslne pelnoekranowe obrazy tla
//    oraz ukrywamy pusty bialy prostokat (IDC 102) gdy misja nie ustawila wlasnego loadScreen
private _missionThumb = _display displayCtrl 102;
if (!isNull _missionThumb && {ctrlText _missionThumb == ""}) then {
    _missionThumb ctrlShow false;
};

{
    if (_x != _hruBg && {[_x] call _fncIsPictureCtrl}) then {
        private _pos = ctrlPosition _x;
        if ((_pos select 2) >= (0.9 * safezoneW) && {(_pos select 3) >= (0.8 * safezoneH)}) then {
            _x ctrlSetText _loadImg;
            _x ctrlSetTextColor [1, 1, 1, 1];
        };
    };
} forEach (allControls _display);

// 5. Losowa wskazowka taktyczna SOP grupy High Readiness Unit nad paskiem postepu ladowania
if (isNull (_display displayCtrl 84915)) then {
    private _sopTips = [
        "SOP LACZNOSCI: Komunikaty na sieci plutonowej (LR) ogranicz do formatu KTO -> DO KOGO -> ZWIĘZŁY MELDUNEK.",
        "SOP MEDYCYNA (MARCHE): Najpierw opanuj masywne krwotoki staza taktyczna (CAT), zanim przejdziesz do udrazniania drog oddechowych.",
        "SOP BEZPIECZENSTWO: Podczas SafeStartu sprawdz zatyczki do uszu, czestotliwosci TFAR oraz kolor swojej sekcji (Buddy Color) w HRUTAB.",
        "SOP ODPRAWA: Uzyj klawisza wyciszenia tla (domyslnie END), aby sciszyc warkot silnikow smiglowca podczas sluchania rozkazow dowodcy.",
        "SOP CQB: Przed wejsciem do pomieszczenia upewnij sie o gotowosci dwojki szturmowej ('Stack Up') i zglos rzut granatu hukowego.",
        "SOP LOGISTYKA: Jesli zabraklo Ci radia lub zatyczek na starcie, pobierz je samodzielnie w tablecie HRUTAB (Shift + H) zamiast wzywac Zeusa.",
        "SOP RECONNECT: W razie wyrzucenia z gry podczas operacji po powrocie na serwer system HRU automatycznie przywroci Twoj ekwipunek i pozycje."
    ];
    private _pickedTip = _sopTips select (floor (random (count _sopTips)));

    private _tipCtrl = _display ctrlCreate ["RscStructuredText", 84915];
    _tipCtrl ctrlSetPosition [
        0.15 * safezoneW + safezoneX,
        0.845 * safezoneH + safezoneY,
        0.70 * safezoneW,
        0.042 * safezoneH
    ];
    _tipCtrl ctrlSetBackgroundColor [0.04, 0.06, 0.07, 0.78];
    _tipCtrl ctrlSetStructuredText parseText format [
        "<t align='center' size='0.86' color='#E8DEC8'><t color='#b69971' font='PuristaSemiBold'>[HRU SOP]</t>  %1</t>",
        _pickedTip
    ];
    _tipCtrl ctrlCommit 0;
};
