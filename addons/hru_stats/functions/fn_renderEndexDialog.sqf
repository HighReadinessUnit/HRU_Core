/*
    HRU_stats_fnc_renderEndexDialog
    Wyswietla czytelny, dwukolumnowy podglad pelnych statystyk UNISTATS (JSON Schema v3):
    - Dla zwyklego gracza: jego wlasne statystyki (bez paska wyszukiwania).
    - Dla Admina / Zeusa / Hosta: dodatkowo pasek wyszukiwarki graczy + przelaczanie < / > i lista rozwijana
      wszystkich zaliczonych graczy (dziala zarowno na ENDEX, jak i w trybie LIVE z HRUSTAFF!).
*/

disableSerialization;
private _disp = uiNamespace getVariable ["HRU_EndexDisplay", displayNull];
if (isNull _disp) exitWith {};

private _isAdmin = !isNil "HRU_ctab_fnc_isAdminUser" && {call HRU_ctab_fnc_isAdminUser};
private _isLive  = missionNamespace getVariable ["HRU_Stats_AdminLiveMode", false];

// Pokaz / ukryj pasek wyszukiwarki i przelaczania graczy (tylko dla Admina!)
{
    private _c = _disp displayCtrl _x;
    if (!isNull _c) then { _c ctrlShow _isAdmin; };
} forEach [84810, 84811, 84812, 84813, 84814];

// Jesli brak paska Admina, rozszerz obszar statystyk lekko w gore
private _scrollGrp = _disp displayCtrl 84820;
if (!isNull _scrollGrp) then {
    if (_isAdmin) then {
        _scrollGrp ctrlSetPosition [0.212 * safezoneW + safezoneX, 0.226 * safezoneH + safezoneY, 0.576 * safezoneW, 0.614 * safezoneH];
    } else {
        _scrollGrp ctrlSetPosition [0.212 * safezoneW + safezoneX, 0.186 * safezoneH + safezoneY, 0.576 * safezoneW, 0.654 * safezoneH];
    };
    _scrollGrp ctrlCommit 0;
};

// Wybor rekordu gracza do wyswietlenia (z listy Admina albo biezace statystyki lokalnego klienta)
private _rec = createHashMap;
private _combo = _disp displayCtrl 84812;
private _filtered = missionNamespace getVariable ["HRU_Stats_AdminFiltered", []];
if (_isAdmin && {count _filtered > 0} && {!isNull _combo}) then {
    private _sel = (lbCurSel _combo) max 0 min ((count _filtered) - 1);
    _rec = _filtered select _sel;
};

// Fallback na lokalne zmienne gracza (zanim serwer odesle liste lub dla zwyklych graczy)
if (count _rec == 0) then {
    private _shots = missionNamespace getVariable ["HRU_Stats_Shots", 0];
    private _hits  = missionNamespace getVariable ["HRU_Stats_Hits", 0];
    private _acc   = if (_shots > 0) then { parseNumber (((_hits / _shots) * 100) toFixed 1) } else { 0 };
    private _wSum  = missionNamespace getVariable ["HRU_Stats_WeightSumKg", 0];
    private _wCnt  = missionNamespace getVariable ["HRU_Stats_WeightSamples", 0];
    private _avgKg = if (_wCnt > 0) then { parseNumber ((_wSum / _wCnt) toFixed 1) } else { parseNumber (((loadAbs player) * 0.0453592) toFixed 1) };
    private _roleN = player getVariable ["HRU_Staging_RoleName", getText (configFile >> "CfgVehicles" >> typeOf player >> "displayName")];
    private _srvS  = missionNamespace getVariable ["HRU_Stats_TimeServedSec", 0];
    private _zeusS = missionNamespace getVariable ["HRU_Stats_TimeZeusSec", 0];

    _rec = createHashMapFromArray [
        ["name", name player],
        ["squad", groupId (group player)],
        ["role", _roleN],
        ["combatArea", [player, _roleN, _zeusS, _srvS] call HRU_stats_fnc_classifyCombatArea],
        ["shots", _shots],
        ["hits", _hits],
        ["accuracyPct", _acc],
        ["friendlyFireHits", missionNamespace getVariable ["HRU_Stats_FriendlyFireHits", 0]],
        ["grenades", missionNamespace getVariable ["HRU_Stats_Grenades", 0]],
        ["smokesThrown", missionNamespace getVariable ["HRU_Stats_SmokesThrown", 0]],
        ["rocketsFired", missionNamespace getVariable ["HRU_Stats_RocketsFired", 0]],
        ["explosivesPlanted", missionNamespace getVariable ["HRU_Stats_ExplosivesPlanted", 0]],
        ["magazinesReloaded", missionNamespace getVariable ["HRU_Stats_MagazinesReloaded", 0]],
        ["weaponJamsCleared", missionNamespace getVariable ["HRU_Stats_WeaponJamsCleared", 0]],
        ["longestHitM", missionNamespace getVariable ["HRU_Stats_LongestHitM", 0]],
        ["longestKillM", 0],
        ["killsInf", 0],
        ["killsVeh", 0],
        ["deaths", 0],
        ["hitbox", missionNamespace getVariable ["HRU_Stats_Hitbox", [0,0,0,0,0,0]]],
        ["killsByCategory", createHashMapFromArray [["cars",0],["apc_ifv",0],["tanks",0],["helicopters",0],["planes",0],["drones",0],["boats",0],["statics",0]]],
        ["vehDamaged", 0],
        ["vehMobilityKills", 0],
        ["friendlyVehLostAsDriver", 0],
        ["timeDriverSec", missionNamespace getVariable ["HRU_Stats_TimeDriverSec", 0]],
        ["timePilotSec", missionNamespace getVariable ["HRU_Stats_TimePilotSec", 0]],
        ["timeGunnerSec", missionNamespace getVariable ["HRU_Stats_TimeGunnerSec", 0]],
        ["timeCommanderSec", missionNamespace getVariable ["HRU_Stats_TimeCommanderSec", 0]],
        ["timeCargoSec", missionNamespace getVariable ["HRU_Stats_TimeCargoSec", 0]],
        ["tiresChanged", missionNamespace getVariable ["HRU_Stats_TiresChanged", 0]],
        ["tracksRepaired", missionNamespace getVariable ["HRU_Stats_TracksRepaired", 0]],
        ["vehiclesRepaired", missionNamespace getVariable ["HRU_Stats_VehiclesRepaired", 0]],
        ["fuelRefueledLiters", round (missionNamespace getVariable ["HRU_Stats_FuelRefueledLiters", 0])],
        ["minesDefused", missionNamespace getVariable ["HRU_Stats_MinesDefused", 0]],
        ["fortificationsBuilt", missionNamespace getVariable ["HRU_Stats_FortificationsBuilt", 0]],
        ["cargoLoaded", missionNamespace getVariable ["HRU_Stats_CargoLoaded", 0]],
        ["medActions", missionNamespace getVariable ["HRU_Stats_MedActions", 0]],
        ["revivesGiven", missionNamespace getVariable ["HRU_Stats_RevivesGiven", 0]],
        ["bandagesApplied", missionNamespace getVariable ["HRU_Stats_BandagesApplied", 0]],
        ["fluidsInfusedMl", missionNamespace getVariable ["HRU_Stats_FluidsInfusedMl", 0]],
        ["injectionsGiven", missionNamespace getVariable ["HRU_Stats_InjectionsGiven", 0]],
        ["cprPerformed", missionNamespace getVariable ["HRU_Stats_CprPerformed", 0]],
        ["patientsCarried", missionNamespace getVariable ["HRU_Stats_PatientsCarried", 0]],
        ["unconsciousCount", missionNamespace getVariable ["HRU_Stats_UnconsciousCount", 0]],
        ["timeUnconsciousSec", missionNamespace getVariable ["HRU_Stats_TimeUnconsciousSec", 0]],
        ["footKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_FootM", 0]) / 1000) toFixed 2)],
        ["driverKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_DriverM", 0]) / 1000) toFixed 2)],
        ["passengerKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_PassengerM", 0]) / 1000) toFixed 2)],
        ["airKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_AirM", 0]) / 1000) toFixed 2)],
        ["timeServedSec", _srvS],
        ["timeLeadingSec", missionNamespace getVariable ["HRU_Stats_TimeLeadingSec", 0]],
        ["timeZeusSec", _zeusS],
        ["timeNearLeaderSec", 0],
        ["soloWolfSec", 0],
        ["closestBuddy", createHashMapFromArray [["name",""],["timeTogetherSec",0]]],
        ["pingsPlaced", missionNamespace getVariable ["HRU_Stats_PingsPlaced", 0]],
        ["radioTalkTimeSec", round (missionNamespace getVariable ["HRU_Stats_RadioTalkTimeSec", 0])],
        ["radioTransmissions", missionNamespace getVariable ["HRU_Stats_RadioTransmissions", 0]],
        ["timeProneSec", missionNamespace getVariable ["HRU_Stats_TimeProneSec", 0]],
        ["shotsWithoutEarplugs", missionNamespace getVariable ["HRU_Stats_ShotsWithoutEarplugs", 0]],
        ["avgWeightKg", _avgKg]
    ];
};

// Naglowek okna
private _evType = missionNamespace getVariable ["HRU_Stats_Meta_EventType", "Operation"];
private _mType  = missionNamespace getVariable ["HRU_Stats_Meta_MissionType", "Conventional War"];
private _titleStr = if (_isLive) then { "PODGLĄD STATYSTYK // HRUSTAFF LIVE" } else { "RAPORT OPERACYJNY // ENDEX" };
private _totalRecs = count (missionNamespace getVariable ["HRU_Stats_AdminAllPlayers", []]);

(_disp displayCtrl 84801) ctrlSetStructuredText parseText format [
    "<t size='1.12' font='PuristaSemiBold' color='#E8DEC8'>%1</t><br/>" +
    "<t size='0.80' color='#b69971'>%2  |  %3 (%4)  |  Mapa: %5  |  %6 min%7</t>",
    _titleStr,
    if (briefingName != "") then { briefingName } else { missionName },
    _evType, _mType, worldName,
    round (CBA_missionTime / 60),
    if (_isAdmin && {_totalRecs > 0}) then { format ["  |  Zaliczonych graczy: %1", _totalRecs] } else { "" }
];

// Odczyt pol z wybranego rekordu
private _pName = _rec getOrDefault ["name", "Nieznany"];
private _pSqd  = _rec getOrDefault ["squad", "-"];
private _pRole = _rec getOrDefault ["role", "-"];
private _pArea = _rec getOrDefault ["combatArea", "Core Infantry"];

private _shots = _rec getOrDefault ["shots", 0];
private _hits  = _rec getOrDefault ["hits", 0];
private _acc   = _rec getOrDefault ["accuracyPct", 0];
private _ff    = _rec getOrDefault ["friendlyFireHits", 0];
private _ffCol = if (_ff > 0) then { "#FF8A65" } else { "#b69971" };

private _hb    = _rec getOrDefault ["hitbox", [0,0,0,0,0,0]];
private _hbSum = ((_hb param [0,0]) + (_hb param [1,0]) + (_hb param [2,0]) + (_hb param [3,0]) + (_hb param [4,0]) + (_hb param [5,0])) max 1;
private _fncPct = { params ["_n"]; format ["%1 (%2%%)", _n, round ((_n / _hbSum) * 100)] };

private _kbc   = _rec getOrDefault ["killsByCategory", createHashMap];
private _bud   = _rec getOrDefault ["closestBuddy", createHashMap];
private _budNm = _bud getOrDefault ["name", ""];
private _budMn = ((_bud getOrDefault ["timeTogetherSec", 0]) / 60) toFixed 1;
private _budStr = if (_budNm != "") then { format ["%1 (%2 min)", _budNm, _budMn] } else { "Brak (solo)" };

private _fncMin = { params ["_s"]; format ["%1 min", (_s / 60) toFixed 1] };

// === LEWA KOLUMNA: PROFIL, WALKA, HITBOX, MEDYCYNA ===
private _leftHtml = format [
    "<t size='0.92' font='PuristaSemiBold' color='#b69971'>%1</t> <t size='0.76' color='#A89F91'>[%2]</t><br/>" +
    "<t size='0.74' color='#E0D8CC'>%3  •  <t color='#b69971'>%4</t></t><br/><br/>" +

    "<t size='0.82' font='PuristaSemiBold' color='#b69971'>WALKA I UZBROJENIE</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Strzały / Trafienia:</t><t align='right' size='0.78' color='#FFFFFF'>%5 / %6 (%7%%)</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Zabójstwa (Piechota / Pojazdy):</t><t align='right' size='0.78' color='#FFFFFF'>%8 / %9</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Zgony / Friendly Fire:</t><t align='right' size='0.78' color='%11'>%10 / %12</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Najdalsze trafienie / zabójstwo:</t><t align='right' size='0.78' color='#b69971'>%13 m / %14 m</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Granaty / Dymy / Rakiety / C4:</t><t align='right' size='0.78' color='#CFD8DC'>%15 / %16 / %17 / %18</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Przeładowania / Usunięte zacięcia:</t><t align='right' size='0.78' color='#CFD8DC'>%19 / %20</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Strzały bez zatyczek ACE:</t><t align='right' size='0.78' color='#CFD8DC'>%21</t><br/><br/>" +

    "<t size='0.82' font='PuristaSemiBold' color='#b69971'>HITBOX (TRAFIENIA WROGÓW)</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Głowa / Klatka / Brzuch:</t><t align='right' size='0.76' color='#ECEFF1'>%22  |  %23  |  %24</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Ramiona / Nogi / Inne:</t><t align='right' size='0.76' color='#CFD8DC'>%25  |  %26  |  %27</t><br/><br/>" +

    "<t size='0.82' font='PuristaSemiBold' color='#b69971'>MEDYCYNA (ACE3 / KAT)</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Zabiegi łącznie / Reanimacje:</t><t align='right' size='0.78' color='#b69971'>%28 / %29</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Opatrunki / Zastrzyki / RKO:</t><t align='right' size='0.78' color='#CFD8DC'>%30 / %31 / %32</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Przetoczone płyny / Przeniesieni:</t><t align='right' size='0.78' color='#CFD8DC'>%33 ml / %34</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Nieprzytomność (razy / czas):</t><t align='right' size='0.78' color='#E0D8CC'>%35× (%36)</t>",
    _pName, _pSqd, _pRole, _pArea,
    _shots, _hits, _acc,
    _rec getOrDefault ["killsInf", 0], _rec getOrDefault ["killsVeh", 0],
    _rec getOrDefault ["deaths", 0], _ffCol, _ff,
    _rec getOrDefault ["longestHitM", 0], _rec getOrDefault ["longestKillM", 0],
    _rec getOrDefault ["grenades", 0], _rec getOrDefault ["smokesThrown", 0], _rec getOrDefault ["rocketsFired", 0], _rec getOrDefault ["explosivesPlanted", 0],
    _rec getOrDefault ["magazinesReloaded", 0], _rec getOrDefault ["weaponJamsCleared", 0],
    _rec getOrDefault ["shotsWithoutEarplugs", 0],
    [_hb param [0,0]] call _fncPct, [_hb param [1,0]] call _fncPct, _hb param [2,0],
    _hb param [3,0], _hb param [4,0], _hb param [5,0],
    _rec getOrDefault ["medActions", 0], _rec getOrDefault ["revivesGiven", 0],
    _rec getOrDefault ["bandagesApplied", 0], _rec getOrDefault ["injectionsGiven", 0], _rec getOrDefault ["cprPerformed", 0],
    _rec getOrDefault ["fluidsInfusedMl", 0], _rec getOrDefault ["patientsCarried", 0],
    _rec getOrDefault ["unconsciousCount", 0], [_rec getOrDefault ["timeUnconsciousSec", 0]] call _fncMin
];

// === PRAWA KOLUMNA: POJAZDY, LOGISTYKA ACE3, DYSTANS, DRUZYNA, TFAR & FOR FUN ===
private _rightHtml = format [
    "<t size='0.82' font='PuristaSemiBold' color='#b69971'>POJAZDY — ZNISZCZENIA I STANOWISKA</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Auta / BWP-APC / Czołgi:</t><t align='right' size='0.78' color='#FFFFFF'>%1 / %2 / %3</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Śmigłowce / Samoloty / Drony:</t><t align='right' size='0.78' color='#FFFFFF'>%4 / %5 / %6</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Łodzie / Stacjonarne:</t><t align='right' size='0.78' color='#CFD8DC'>%7 / %8</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Uszkodzone (>=25%%) / Mobility Kills:</t><t align='right' size='0.78' color='#b69971'>%9 / %10</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Stracone własne poj. (kierowca/pilot):</t><t align='right' size='0.78' color='#FF8A65'>%11</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Kierowca / Pilot:</t><t align='right' size='0.76' color='#CFD8DC'>%12 / %13</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Strzelec / Dowódca / Desant:</t><t align='right' size='0.76' color='#CFD8DC'>%14 / %15 / %16</t><br/><br/>" +

    "<t size='0.82' font='PuristaSemiBold' color='#b69971'>LOGISTYKA I INŻYNIERIA (ACE3)</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Koła / Gąsienice / Naprawy:</t><t align='right' size='0.78' color='#CFD8DC'>%17 / %18 / %19</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Paliwo / Cargo / Umocnienia / Miny:</t><t align='right' size='0.78' color='#CFD8DC'>%20 L / %21 / %22 / %23</t><br/><br/>" +

    "<t size='0.82' font='PuristaSemiBold' color='#b69971'>DYSTANS, DRUŻYNA I KOMUNIKACJA</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Pieszo / Lotnictwo:</t><t align='right' size='0.78' color='#FFFFFF'>%24 km / %25 km</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Pojazdy (Kierowca / Pasażer):</t><t align='right' size='0.78' color='#FFFFFF'>%26 km / %27 km</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Służba / Dowodzenie / Zeus:</t><t align='right' size='0.78' color='#b69971'>%28 / %29 / %30</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Przy dowódcy (50m) / Solo (>150m):</t><t align='right' size='0.76' color='#CFD8DC'>%31 / %32</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Najbliższy sojusznik (<=25m):</t><t align='right' size='0.76' color='#b69971'>%33</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Radio TFAR (PTT / czas) | Pingi 3D:</t><t align='right' size='0.76' color='#CFD8DC'>%34× (%35 s) | %36</t><br/>" +
    "<t size='0.76' color='#90A4AE'>Czołganie / Średnia waga:</t><t align='right' size='0.76' color='#CFD8DC'>%37 / %38 kg</t>",
    _kbc getOrDefault ["cars", 0], _kbc getOrDefault ["apc_ifv", 0], _kbc getOrDefault ["tanks", 0],
    _kbc getOrDefault ["helicopters", 0], _kbc getOrDefault ["planes", 0], _kbc getOrDefault ["drones", 0],
    _kbc getOrDefault ["boats", 0], _kbc getOrDefault ["statics", 0],
    _rec getOrDefault ["vehDamaged", 0], _rec getOrDefault ["vehMobilityKills", 0],
    _rec getOrDefault ["friendlyVehLostAsDriver", 0],
    [_rec getOrDefault ["timeDriverSec", 0]] call _fncMin, [_rec getOrDefault ["timePilotSec", 0]] call _fncMin,
    [_rec getOrDefault ["timeGunnerSec", 0]] call _fncMin, [_rec getOrDefault ["timeCommanderSec", 0]] call _fncMin, [_rec getOrDefault ["timeCargoSec", 0]] call _fncMin,
    _rec getOrDefault ["tiresChanged", 0], _rec getOrDefault ["tracksRepaired", 0], _rec getOrDefault ["vehiclesRepaired", 0],
    _rec getOrDefault ["fuelRefueledLiters", 0], _rec getOrDefault ["cargoLoaded", 0], _rec getOrDefault ["fortificationsBuilt", 0], _rec getOrDefault ["minesDefused", 0],
    _rec getOrDefault ["footKm", 0], _rec getOrDefault ["airKm", 0],
    _rec getOrDefault ["driverKm", 0], _rec getOrDefault ["passengerKm", 0],
    [_rec getOrDefault ["timeServedSec", 0]] call _fncMin, [_rec getOrDefault ["timeLeadingSec", 0]] call _fncMin, [_rec getOrDefault ["timeZeusSec", 0]] call _fncMin,
    [_rec getOrDefault ["timeNearLeaderSec", 0]] call _fncMin, [_rec getOrDefault ["soloWolfSec", 0]] call _fncMin,
    _budStr,
    _rec getOrDefault ["radioTransmissions", 0], _rec getOrDefault ["radioTalkTimeSec", 0], _rec getOrDefault ["pingsPlaced", 0],
    [_rec getOrDefault ["timeProneSec", 0]] call _fncMin, _rec getOrDefault ["avgWeightKg", 0]
];

private _cLeft  = _disp displayCtrl 84802;
private _cRight = _disp displayCtrl 84803;
_cLeft ctrlSetStructuredText parseText _leftHtml;
_cRight ctrlSetStructuredText parseText _rightHtml;

private _hMax = ((ctrlTextHeight _cLeft) max (ctrlTextHeight _cRight)) + (0.025 * safezoneH);
_cLeft ctrlSetPosition [0.002 * safezoneW, 0.004 * safezoneH, 0.278 * safezoneW, _hMax];
_cRight ctrlSetPosition [0.286 * safezoneW, 0.004 * safezoneH, 0.278 * safezoneW, _hMax];
_cLeft ctrlCommit 0;
_cRight ctrlCommit 0;

(_disp displayCtrl 84804) ctrlSetStructuredText parseText (
    if (_isLive) then {
        "<t size='0.74' color='#b69971'>Tryb podglądu LIVE (HRUSTAFF) — operacja trwa nadal, statystyki aktualizują się na bieżąco.</t>"
    } else {
        "<t size='0.74' color='#b69971'>Pełny raport UNISTATS (JSON Schema v3) został zapisany w logu serwera.</t>"
    }
);
