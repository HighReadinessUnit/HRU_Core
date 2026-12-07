/*
    HRU_stats_fnc_initPost
    Pelna telemetria operacyjna UNISTATS (JSON Schema v3):
    - Stale mapowanie hitbox: [0:head, 1:chest, 2:abdomen, 3:arms, 4:legs, 5:other]
    - Poprawka unconsciousCount (detekcja przejscia stanu ACE_isUnconscious + event ace_unconscious)
    - Poprawka HitPart (deduplikacja per [pocisk, cel], czysty podzial hits/hitbox vs friendlyFireHits)
    - Serwerowe: operationId, killsByCategory (8 kat.), vehDamaged, vehMobilityKills, friendlyVehLostAsDriver,
      longestKillM, timeNearLeaderSec, closestBuddy, soloWolfSec (lekka petla co 10s)
    - Klienckie: stanowiska pojazdow, ACE Repair/Refuel/Fortify/Cargo/Explosives/Overheating/Medical/Carry,
      przeladowania, rakiety, dymy, TFAR PTT, czolganie, strzaly bez zatyczek, srednia waga kg
*/

if (is3DEN) exitWith {};
if (call HRU_main_fnc_isMenuScene) exitWith {};

if (isServer) then {
    missionNamespace setVariable ["HRU_Stats_PlayerRecords", createHashMap];
    missionNamespace setVariable ["HRU_Stats_Ratings", []];
    missionNamespace setVariable ["HRU_Stats_BuddyPairs", createHashMap];
    missionNamespace setVariable ["HRU_Stats_UidNames", createHashMap];

    private _utc = systemTimeUTC;
    missionNamespace setVariable ["HRU_Stats_SessionStartDate", _utc];

    // Unikalne operationId generowane raz na starcie sesji (pod UPSERT w bazie danych WWW!)
    private _pad2 = { params ["_n"]; if (_n < 10) then { format ["0%1", _n] } else { str _n } };
    private _opId = format [
        "%1%2%3_%4%5%6_%7",
        _utc select 0, [_utc select 1] call _pad2, [_utc select 2] call _pad2,
        [_utc select 3] call _pad2, [_utc select 4] call _pad2, [_utc select 5] call _pad2,
        missionName
    ];
    missionNamespace setVariable ["HRU_Stats_OperationId", _opId, true];

    // Pomocnicza inicjalizacja rekordu serwerowego gracza
    HRU_stats_fnc_getServerRec = {
        params ["_uid"];
        private _records = missionNamespace getVariable ["HRU_Stats_PlayerRecords", createHashMap];
        private _rec = _records getOrDefault [_uid, createHashMap];
        if !("killsByCategory" in _rec) then {
            _rec set ["killsByCategory", createHashMapFromArray [
                ["cars", 0], ["apc_ifv", 0], ["tanks", 0], ["helicopters", 0],
                ["planes", 0], ["drones", 0], ["boats", 0], ["statics", 0]
            ]];
        };
        _records set [_uid, _rec];
        _rec
    };

    [] spawn {
        waitUntil { !isNil "CBA_missionTime" && {CBA_missionTime > 0.5} };
        private _slots = (count playableUnits) max (count allPlayers) max 1;
        missionNamespace setVariable ["HRU_Stats_SlotsOffered", _slots, true];
    };

    // 1. Zliczanie eliminacji (piechota + 8 kategorii pojazdow), najdalszego zabojstwa, zgonow i straconych pojazdow wlasnych
    addMissionEventHandler ["EntityKilled", {
        params ["_killed", "_killer", "_instigator"];
        if (isNull _instigator) then { _instigator = (UAVControl (vehicle _killer)) param [0, objNull]; };
        if (isNull _instigator) then { _instigator = _killer; };

        // Zgon gracza
        if (isPlayer _killed) then {
            private _kUid = getPlayerUID _killed;
            if (_kUid == "") then { _kUid = name _killed; };
            private _rec = [_kUid] call HRU_stats_fnc_getServerRec;
            _rec set ["deaths", (_rec getOrDefault ["deaths", 0]) + 1];
        };

        // Strata wlasnego pojazdu jako kierowca lub pilot (friendlyVehLostAsDriver)
        if (_killed isKindOf "AllVehicles" && {!(_killed isKindOf "CAManBase")}) then {
            private _drv = driver _killed;
            private _drvUid = if (!isNull _drv && {isPlayer _drv}) then {
                getPlayerUID _drv
            } else {
                private _lastInfo = _killed getVariable ["HRU_Stats_LastDriver", []];
                if (count _lastInfo == 2 && {(CBA_missionTime - (_lastInfo select 1)) <= 30}) then {
                    _lastInfo select 0
                } else { "" }
            };
            if (_drvUid != "") then {
                private _dRec = [_drvUid] call HRU_stats_fnc_getServerRec;
                _dRec set ["friendlyVehLostAsDriver", (_dRec getOrDefault ["friendlyVehLostAsDriver", 0]) + 1];
            };
        };

        // Eliminacja wroga przez gracza
        if (!isNull _instigator && {isPlayer _instigator} && {_instigator != _killed}) then {
            private _sUid = getPlayerUID _instigator;
            if (_sUid == "") then { _sUid = name _instigator; };
            private _rec = [_sUid] call HRU_stats_fnc_getServerRec;

            if (_killed isKindOf "CAManBase") then {
                if (side group _killed != side group _instigator) then {
                    _rec set ["killsInf", (_rec getOrDefault ["killsInf", 0]) + 1];
                    private _kDist = round (_instigator distance _killed);
                    if (_kDist > (_rec getOrDefault ["longestKillM", 0])) then {
                        _rec set ["longestKillM", _kDist];
                    };
                };
            } else {
                if (_killed isKindOf "AllVehicles") then {
                    private _isFriendlyVeh = (side group _killed == side group _instigator) && {count crew _killed > 0};
                    if (!_isFriendlyVeh) then {
                        _rec set ["killsVeh", (_rec getOrDefault ["killsVeh", 0]) + 1];
                        private _vCat = [_killed] call HRU_stats_fnc_classifyVehicle;
                        private _kbc = _rec get "killsByCategory";
                        _kbc set [_vCat, (_kbc getOrDefault [_vCat, 0]) + 1];
                        private _kDist = round (_instigator distance _killed);
                        if (_kDist > (_rec getOrDefault ["longestKillM", 0])) then {
                            _rec set ["longestKillM", _kDist];
                        };
                    };
                };
            };
        };
    }];

    // 2. Serwerowy nasluch uszkodzen pojazdow wroga (vehDamaged >= 25% oraz vehMobilityKills)
    ["AllVehicles", "Hit", {
        params ["_veh", "_source", "_damage", "_instigator"];
        if (!isServer || {!alive _veh} || {_veh isKindOf "CAManBase"}) exitWith {};
        if (isNull _instigator) then { _instigator = _source; };
        if (isNull _instigator || {!isPlayer _instigator}) exitWith {};
        if (side group _veh == side group _instigator && {count crew _veh > 0}) exitWith {};

        private _uid = getPlayerUID _instigator;
        if (_uid == "") then { _uid = name _instigator; };

        // a) Uszkodzenie pojazdu wroga (>= 25% damage, liczone raz per [pojazd, gracz])
        if (damage _veh >= 0.25) then {
            private _credited = _veh getVariable ["HRU_Stats_DmgCredited", []];
            if !(_uid in _credited) then {
                _credited pushBack _uid;
                _veh setVariable ["HRU_Stats_DmgCredited", _credited];
                private _rec = [_uid] call HRU_stats_fnc_getServerRec;
                _rec set ["vehDamaged", (_rec getOrDefault ["vehDamaged", 0]) + 1];
            };
        };

        // b) Mobility Kill: unieruchomienie pojazdu ladowego wroga (silnik/gasienice/kola) bez jego wysadzenia
        if (_veh isKindOf "LandVehicle" && {!(_veh getVariable ["HRU_Stats_MobKillDone", false])}) then {
            private _mobDead = (!canMove _veh) ||
                {(_veh getHitPointDamage "HitEngine") >= 0.9} ||
                {(_veh getHitPointDamage "HitLTrack") >= 0.9} ||
                {(_veh getHitPointDamage "HitRTrack") >= 0.9};
            if (_mobDead) then {
                _veh setVariable ["HRU_Stats_MobKillDone", true];
                private _rec = [_uid] call HRU_stats_fnc_getServerRec;
                _rec set ["vehMobilityKills", (_rec getOrDefault ["vehMobilityKills", 0]) + 1];
            };
        };
    }, true, [], true] call CBA_fnc_addClassEventHandler;

    // 3. Lekka petla zgrania druzyny i Social (co 10s na serwerze: timeNearLeaderSec, closestBuddy, soloWolfSec, LastDriver)
    [{
        if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
        private _plrs = allPlayers select {alive _x && {!(_x isKindOf "HeadlessClient_F")}};
        if (count _plrs == 0) exitWith {};

        private _pairs = missionNamespace getVariable ["HRU_Stats_BuddyPairs", createHashMap];
        private _uidNames = missionNamespace getVariable ["HRU_Stats_UidNames", createHashMap];

        // Zapamietaj nicki i aktualnych kierowcow pojazdow (pod friendlyVehLostAsDriver)
        {
            private _u = getPlayerUID _x;
            if (_u == "") then { _u = name _x; };
            _uidNames set [_u, name _x];
            private _v = vehicle _x;
            if (_v != _x && {driver _v == _x}) then {
                _v setVariable ["HRU_Stats_LastDriver", [_u, CBA_missionTime]];
            };
        } forEach _plrs;

        {
            private _p = _x;
            private _pUid = getPlayerUID _p;
            if (_pUid == "") then { _pUid = name _p; };
            private _rec = [_pUid] call HRU_stats_fnc_getServerRec;
            private _pSide = side group _p;

            // Czas w promieniu 50m od dowodcy druzyny
            private _ldr = leader (group _p);
            if (!isNull _ldr && {_ldr != _p} && {alive _ldr} && {(_p distance _ldr) <= 50}) then {
                _rec set ["timeNearLeaderSec", (_rec getOrDefault ["timeNearLeaderSec", 0]) + 10];
            };

            // Najblizszy sojusznik (<= 25m -> closestBuddy) oraz samotny wilk (> 150m od kazdego -> soloWolfSec)
            private _minFriendlyDist = 999999;
            private _hasAnyFriendly = false;
            private _myBudMap = _pairs getOrDefault [_pUid, createHashMap];

            {
                if (_x != _p && {side group _x == _pSide}) then {
                    _hasAnyFriendly = true;
                    private _d = _p distance _x;
                    if (_d < _minFriendlyDist) then { _minFriendlyDist = _d; };
                    if (_d <= 25) then {
                        private _oUid = getPlayerUID _x;
                        if (_oUid == "") then { _oUid = name _x; };
                        _myBudMap set [_oUid, (_myBudMap getOrDefault [_oUid, 0]) + 10];
                    };
                };
            } forEach _plrs;

            _pairs set [_pUid, _myBudMap];

            if (_hasAnyFriendly && {_minFriendlyDist > 150}) then {
                _rec set ["soloWolfSec", (_rec getOrDefault ["soloWolfSec", 0]) + 10];
            };
        } forEach _plrs;
    }, 10.0, []] call CBA_fnc_addPerFrameHandler;

    // Auto-zapis migawki JSON co 5 minut (z tym samym operationId -> UPSERT w bazie!)
    [{
        if (count (missionNamespace getVariable ["HRU_Stats_PlayerRecords", createHashMap]) > 0) then {
            [false] call HRU_stats_fnc_serverExportJson;
        };
    }, 300.0, []] call CBA_fnc_addPerFrameHandler;

    // Automatyczny finalny eksport JSON przy zakonczeniu misji przez Zeusa (End Mission) lub trigger z Edytora 3DEN!
    {
        addMissionEventHandler [_x, {
            if !(missionNamespace getVariable ["HRU_Stats_FinalExported", false]) then {
                if (count (missionNamespace getVariable ["HRU_Stats_PlayerRecords", createHashMap]) > 0) then {
                    missionNamespace setVariable ["HRU_Stats_FinalExported", true];
                    [true] call HRU_stats_fnc_serverExportJson;
                };
            };
        }];
    } forEach ["MPEnded", "Ended"];
};

// Event otwierajacy ekran podsumowania na ENDEX u kazdego gracza
["HRU_stats_openEndexUI", {
    if (!hasInterface || {isNull player}) exitWith {};
    missionNamespace setVariable ["HRU_Stats_AdminLiveMode", false];
    call HRU_stats_fnc_syncMyStats;
    [] spawn {
        uiSleep 0.35;
        if (isNull (findDisplay 84800)) then {
            createDialog "HRU_EndexDialog";
        };
    };
}] call CBA_fnc_addEventHandler;

// Event natychmiastowej synchronizacji (wywolywany na zadanie Admina przy podgladzie LIVE)
["HRU_stats_syncNow", {
    if (!hasInterface || {isNull player}) exitWith {};
    call HRU_stats_fnc_syncMyStats;
}] call CBA_fnc_addEventHandler;

// --- MEDYCYNA ACE3 / KAT (rozbicie: bandagesApplied, fluidsInfusedMl, injectionsGiven, cprPerformed, revivesGiven) ---
["ace_treatmentSucceded", {
    params ["_caller", "_target", "_selectionName", "_className"];
    if (!hasInterface || {_caller != player}) exitWith {};
    missionNamespace setVariable ["HRU_Stats_MedActions", (missionNamespace getVariable ["HRU_Stats_MedActions", 0]) + 1];

    private _cls = toLower _className;
    if ((_cls find "cpr") >= 0) then {
        missionNamespace setVariable ["HRU_Stats_CprPerformed", (missionNamespace getVariable ["HRU_Stats_CprPerformed", 0]) + 1];
    } else {
        if ((_cls find "bloodiv") >= 0 || {(_cls find "plasmaiv") >= 0} || {(_cls find "salineiv") >= 0}) then {
            private _ml = if ((_cls find "250") >= 0) then { 250 } else { if ((_cls find "500") >= 0) then { 500 } else { 1000 } };
            missionNamespace setVariable ["HRU_Stats_FluidsInfusedMl", (missionNamespace getVariable ["HRU_Stats_FluidsInfusedMl", 0]) + _ml];
        } else {
            if (
                (_cls find "morphine") >= 0 || {(_cls find "epinephrine") >= 0} || {(_cls find "adenosine") >= 0} ||
                {(_cls find "atropine") >= 0} || {(_cls find "ketamine") >= 0} || {(_cls find "fentanyl") >= 0} ||
                {(_cls find "naloxone") >= 0} || {(_cls find "txa") >= 0} || {(_cls find "lidocaine") >= 0} ||
                {(_cls find "amiodarone") >= 0} || {(_cls find "autoinjector") >= 0} || {(_cls find "inject") >= 0}
            ) then {
                missionNamespace setVariable ["HRU_Stats_InjectionsGiven", (missionNamespace getVariable ["HRU_Stats_InjectionsGiven", 0]) + 1];
            } else {
                if (
                    (_cls find "bandage") >= 0 || {(_cls find "dressing") >= 0} || {(_cls find "quikclot") >= 0} ||
                    {(_cls find "packing") >= 0} || {(_cls find "elastic") >= 0} || {(_cls find "tourniquet") >= 0} ||
                    {(_cls find "splint") >= 0} || {(_cls find "sutur") >= 0}
                ) then {
                    missionNamespace setVariable ["HRU_Stats_BandagesApplied", (missionNamespace getVariable ["HRU_Stats_BandagesApplied", 0]) + 1];
                };
            };
        };
    };

    if (!isNull _target && {_target != player}) then {
        if ((_target getVariable ["ACE_isUnconscious", false]) || {lifeState _target == "INCAPACITATED"}) then {
            _target setVariable ["HRU_Stats_LastTreater", [player, CBA_missionTime], true];
        };
    };
}] call CBA_fnc_addEventHandler;

// Nasluch utraty przytomnosci i wybudzenia (zabezpieczony flaga HRU_Stats_WasUnconscious przed duplikatami)
["ace_unconscious", {
    params [["_unit", objNull], ["_state", false]];
    if (!hasInterface || {isNull _unit}) exitWith {};

    if (_unit == player) then {
        if (_state && {!(missionNamespace getVariable ["HRU_Stats_WasUnconscious", false])}) then {
            missionNamespace setVariable ["HRU_Stats_WasUnconscious", true];
            missionNamespace setVariable ["HRU_Stats_UnconsciousCount", (missionNamespace getVariable ["HRU_Stats_UnconsciousCount", 0]) + 1];
        };
        if (!_state) then {
            missionNamespace setVariable ["HRU_Stats_WasUnconscious", false];
        };
    };

    if (!_state && {alive _unit} && {_unit != player}) then {
        private _last = _unit getVariable ["HRU_Stats_LastTreater", []];
        if (count _last == 2) then {
            _last params ["_medicUnit", "_treatTime"];
            if (_medicUnit == player && {(CBA_missionTime - _treatTime) <= 45}) then {
                missionNamespace setVariable ["HRU_Stats_RevivesGiven", (missionNamespace getVariable ["HRU_Stats_RevivesGiven", 0]) + 1];
                _unit setVariable ["HRU_Stats_LastTreater", [], true];
            };
        };
    };
}] call CBA_fnc_addEventHandler;

// --- LOGISTYKA I INZYNIERIA ACE3 (soft dependency — bez bledow bez ACE3!) ---
["ace_cargoLoaded", {
    params [["_item", objNull], ["_veh", objNull]];
    if (!hasInterface || {isNull player} || {isNull _veh}) exitWith {};
    if ((player distance _veh) < 10) then {
        missionNamespace setVariable ["HRU_Stats_CargoLoaded", (missionNamespace getVariable ["HRU_Stats_CargoLoaded", 0]) + 1];
    };
}] call CBA_fnc_addEventHandler;

["ace_refuel_tick", {
    params [["_source", objNull], ["_target", objNull], ["_amount", 0], ["_container", objNull], ["_nozzle", objNull]];
    if (!hasInterface || {isNull player} || {_amount <= 0}) exitWith {};
    if ((player getVariable ["ace_refuel_isConnected", false]) || {!isNull _nozzle && {(player distance _nozzle) < 5}}) then {
        missionNamespace setVariable ["HRU_Stats_FuelRefueledLiters", (missionNamespace getVariable ["HRU_Stats_FuelRefueledLiters", 0]) + _amount];
    };
}] call CBA_fnc_addEventHandler;

{
    [_x, {
        params [["_unit", objNull]];
        if (!hasInterface || {_unit != player}) exitWith {};
        missionNamespace setVariable ["HRU_Stats_FortificationsBuilt", (missionNamespace getVariable ["HRU_Stats_FortificationsBuilt", 0]) + 1];
    }] call CBA_fnc_addEventHandler;
} forEach ["acex_fortify_objectPlaced", "ace_fortify_objectPlaced"];

["ace_explosives_place", {
    params [["_explosive", objNull], ["_dir", 0], ["_pitch", 0], ["_unit", objNull]];
    if (!hasInterface || {_unit != player}) exitWith {};
    missionNamespace setVariable ["HRU_Stats_LastExplTime", diag_tickTime];
    missionNamespace setVariable ["HRU_Stats_ExplosivesPlanted", (missionNamespace getVariable ["HRU_Stats_ExplosivesPlanted", 0]) + 1];
}] call CBA_fnc_addEventHandler;

["ace_explosives_defuse", {
    params [["_explosive", objNull], ["_unit", objNull]];
    if (!hasInterface || {_unit != player}) exitWith {};
    missionNamespace setVariable ["HRU_Stats_MinesDefused", (missionNamespace getVariable ["HRU_Stats_MinesDefused", 0]) + 1];
}] call CBA_fnc_addEventHandler;

["ace_repair_setWheelHitPointDamage", {
    params [["_veh", objNull], ["_hp", ""], ["_dmg", 1]];
    if (!hasInterface || {isNull player} || {isNull _veh}) exitWith {};
    if (_dmg < 0.15 && {(player distance _veh) < 7}) then {
        missionNamespace setVariable ["HRU_Stats_TiresChanged", (missionNamespace getVariable ["HRU_Stats_TiresChanged", 0]) + 1];
    };
}] call CBA_fnc_addEventHandler;

["ace_repair_setHitPointDamage", {
    params [["_veh", objNull], ["_hp", ""], ["_dmg", 1]];
    if (!hasInterface || {isNull player} || {isNull _veh}) exitWith {};
    if (_dmg < 0.2 && {(player distance _veh) < 7}) then {
        private _low = toLower _hp;
        if ((_low find "track") >= 0) then {
            missionNamespace setVariable ["HRU_Stats_TracksRepaired", (missionNamespace getVariable ["HRU_Stats_TracksRepaired", 0]) + 1];
        } else {
            if ((_low find "wheel") >= 0) then {
                missionNamespace setVariable ["HRU_Stats_TiresChanged", (missionNamespace getVariable ["HRU_Stats_TiresChanged", 0]) + 1];
            } else {
                missionNamespace setVariable ["HRU_Stats_VehiclesRepaired", (missionNamespace getVariable ["HRU_Stats_VehiclesRepaired", 0]) + 1];
            };
        };
    };
}] call CBA_fnc_addEventHandler;

// --- KOMUNIKACJA TFAR (soft dependency — radioTalkTimeSec oraz radioTransmissions) ---
["TFAR_event_OnTangent", {
    params [["_unit", objNull], ["_radio", ""], ["_radioType", 0], ["_additional", false], ["_buttonDown", false]];
    if (!hasInterface || {_unit != player}) exitWith {};
    if (_buttonDown) then {
        missionNamespace setVariable ["HRU_Stats_PttStart", diag_tickTime];
        missionNamespace setVariable ["HRU_Stats_RadioTransmissions", (missionNamespace getVariable ["HRU_Stats_RadioTransmissions", 0]) + 1];
    } else {
        private _st = missionNamespace getVariable ["HRU_Stats_PttStart", -1];
        if (_st > 0) then {
            private _dur = (diag_tickTime - _st) max 0 min 120;
            missionNamespace setVariable ["HRU_Stats_RadioTalkTimeSec", (missionNamespace getVariable ["HRU_Stats_RadioTalkTimeSec", 0]) + _dur];
            missionNamespace setVariable ["HRU_Stats_PttStart", -1];
        };
    };
}] call CBA_fnc_addEventHandler;

if (!hasInterface) exitWith {};

// Inicjalizacja wszystkich licznikow lokalnych klienta (Schema v3)
missionNamespace setVariable ["HRU_Stats_Shots", 0];
missionNamespace setVariable ["HRU_Stats_Hits", 0];
missionNamespace setVariable ["HRU_Stats_FriendlyFireHits", 0];
missionNamespace setVariable ["HRU_Stats_Grenades", 0];
missionNamespace setVariable ["HRU_Stats_SmokesThrown", 0];
missionNamespace setVariable ["HRU_Stats_RocketsFired", 0];
missionNamespace setVariable ["HRU_Stats_ExplosivesPlanted", 0];
missionNamespace setVariable ["HRU_Stats_MagazinesReloaded", 0];
missionNamespace setVariable ["HRU_Stats_WeaponJamsCleared", 0];
missionNamespace setVariable ["HRU_Stats_LongestHitM", 0];
missionNamespace setVariable ["HRU_Stats_MedActions", 0];
missionNamespace setVariable ["HRU_Stats_RevivesGiven", 0];
missionNamespace setVariable ["HRU_Stats_BandagesApplied", 0];
missionNamespace setVariable ["HRU_Stats_FluidsInfusedMl", 0];
missionNamespace setVariable ["HRU_Stats_InjectionsGiven", 0];
missionNamespace setVariable ["HRU_Stats_CprPerformed", 0];
missionNamespace setVariable ["HRU_Stats_PatientsCarried", 0];
missionNamespace setVariable ["HRU_Stats_UnconsciousCount", 0];
missionNamespace setVariable ["HRU_Stats_TimeUnconsciousSec", 0];
missionNamespace setVariable ["HRU_Stats_WasUnconscious", false];
// Stala kolejnosc indeksow Hitbox (Schema v3): [0:head, 1:chest, 2:abdomen, 3:arms, 4:legs, 5:other]
missionNamespace setVariable ["HRU_Stats_Hitbox", [0, 0, 0, 0, 0, 0]];
missionNamespace setVariable ["HRU_Stats_FootM", 0.0];
missionNamespace setVariable ["HRU_Stats_DriverM", 0.0];
missionNamespace setVariable ["HRU_Stats_PassengerM", 0.0];
missionNamespace setVariable ["HRU_Stats_AirM", 0.0];
missionNamespace setVariable ["HRU_Stats_TimeServedSec", 0];
missionNamespace setVariable ["HRU_Stats_TimeLeadingSec", 0];
missionNamespace setVariable ["HRU_Stats_TimeZeusSec", 0];
missionNamespace setVariable ["HRU_Stats_TimeDriverSec", 0];
missionNamespace setVariable ["HRU_Stats_TimePilotSec", 0];
missionNamespace setVariable ["HRU_Stats_TimeGunnerSec", 0];
missionNamespace setVariable ["HRU_Stats_TimeCommanderSec", 0];
missionNamespace setVariable ["HRU_Stats_TimeCargoSec", 0];
missionNamespace setVariable ["HRU_Stats_TiresChanged", 0];
missionNamespace setVariable ["HRU_Stats_TracksRepaired", 0];
missionNamespace setVariable ["HRU_Stats_VehiclesRepaired", 0];
missionNamespace setVariable ["HRU_Stats_FuelRefueledLiters", 0.0];
missionNamespace setVariable ["HRU_Stats_MinesDefused", 0];
missionNamespace setVariable ["HRU_Stats_FortificationsBuilt", 0];
missionNamespace setVariable ["HRU_Stats_CargoLoaded", 0];
missionNamespace setVariable ["HRU_Stats_PingsPlaced", 0];
missionNamespace setVariable ["HRU_Stats_RadioTalkTimeSec", 0.0];
missionNamespace setVariable ["HRU_Stats_RadioTransmissions", 0];
missionNamespace setVariable ["HRU_Stats_TimeProneSec", 0];
missionNamespace setVariable ["HRU_Stats_ShotsWithoutEarplugs", 0];
missionNamespace setVariable ["HRU_Stats_WeightSumKg", 0.0];
missionNamespace setVariable ["HRU_Stats_WeightSamples", 0];

[] spawn {
    waitUntil { !isNull player };
    missionNamespace setVariable ["HRU_Stats_LastPos", getPosASL player];

    // Przeladowania magazynkow
    player addEventHandler ["Reloaded", {
        if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
        missionNamespace setVariable ["HRU_Stats_MagazinesReloaded", (missionNamespace getVariable ["HRU_Stats_MagazinesReloaded", 0]) + 1];
    }];

    // Precyzyjny nasluch strzalow, rakiet, dymow, ladunkow, strzalow bez zatyczek oraz HitPart z deduplikacja
    player addEventHandler ["FiredMan", {
        params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile"];
        if (missionNamespace getVariable ["HRU_SafeStart_Active", false]) exitWith {};
        if (isNull _projectile) exitWith {};

        if (_weapon == "Throw") exitWith {
            if (_ammo isKindOf "SmokeShell") then {
                missionNamespace setVariable ["HRU_Stats_SmokesThrown", (missionNamespace getVariable ["HRU_Stats_SmokesThrown", 0]) + 1];
            } else {
                missionNamespace setVariable ["HRU_Stats_Grenades", (missionNamespace getVariable ["HRU_Stats_Grenades", 0]) + 1];
            };
        };

        if (_weapon == "Put") exitWith {
            if ((diag_tickTime - (missionNamespace getVariable ["HRU_Stats_LastExplTime", -10])) > 1.0) then {
                missionNamespace setVariable ["HRU_Stats_ExplosivesPlanted", (missionNamespace getVariable ["HRU_Stats_ExplosivesPlanted", 0]) + 1];
            };
        };

        if (_weapon != "" && {_weapon == secondaryWeapon _unit}) then {
            missionNamespace setVariable ["HRU_Stats_RocketsFired", (missionNamespace getVariable ["HRU_Stats_RocketsFired", 0]) + 1];
        };

        if !(player getVariable ["ace_hearing_earplugsIn", false]) then {
            missionNamespace setVariable ["HRU_Stats_ShotsWithoutEarplugs", (missionNamespace getVariable ["HRU_Stats_ShotsWithoutEarplugs", 0]) + 1];
        };

        missionNamespace setVariable ["HRU_Stats_Shots", (missionNamespace getVariable ["HRU_Stats_Shots", 0]) + 1];

        _projectile addEventHandler ["HitPart", {
            params ["_proj", "_hitEntity", "_owner", "_pos", "_vel", "_normal", "_components"];
            if (_proj getVariable ["HRU_HitCounted", false]) exitWith {};
            if (isNull _hitEntity || {_hitEntity == _owner}) exitWith {};
            if !(_hitEntity isKindOf "CAManBase" || {_hitEntity isKindOf "AllVehicles"}) exitWith {};
            if (!alive _hitEntity && {!(_hitEntity isKindOf "CAManBase")}) exitWith {};

            // Maksymalnie 1 zaliczone trafienie na 1 wystrzelony pocisk (chroni przed celnoscia >100% przy przebiciu pojazdu/zalogi i rykoszetach!)
            _proj setVariable ["HRU_HitCounted", true];

            // Jasne rozdzielenie: trafienia sojusznikow -> wylacznie friendlyFireHits; trafienia wrogow -> hits + hitbox
            if (_hitEntity isKindOf "CAManBase") then {
                if (alive _hitEntity && {side group _hitEntity == side group _owner}) exitWith {
                    missionNamespace setVariable ["HRU_Stats_FriendlyFireHits", (missionNamespace getVariable ["HRU_Stats_FriendlyFireHits", 0]) + 1];
                };

                missionNamespace setVariable ["HRU_Stats_Hits", (missionNamespace getVariable ["HRU_Stats_Hits", 0]) + 1];

                private _dist = round (_owner distance _hitEntity);
                if (_dist > (missionNamespace getVariable ["HRU_Stats_LongestHitM", 0])) then {
                    missionNamespace setVariable ["HRU_Stats_LongestHitM", _dist];
                };

                // Stale mapowanie Schema v3: [0:head, 1:chest, 2:abdomen, 3:arms, 4:legs, 5:other]
                private _compStr = toLower ((_components param [0, "body"]));
                private _hb = missionNamespace getVariable ["HRU_Stats_Hitbox", [0,0,0,0,0,0]];
                private _zoneIdx = 5;
                if ((_compStr find "head") != -1 || {(_compStr find "neck") != -1} || {(_compStr find "face") != -1}) then {
                    _zoneIdx = 0;
                } else {
                    if ((_compStr find "chest") != -1 || {(_compStr find "spine2") != -1} || {(_compStr find "spine3") != -1} || {(_compStr find "body") != -1} || {(_compStr find "torso") != -1}) then {
                        _zoneIdx = 1;
                    } else {
                        if ((_compStr find "abdomen") != -1 || {(_compStr find "pelvis") != -1} || {(_compStr find "spine1") != -1} || {(_compStr find "diaphragm") != -1} || {(_compStr find "stomach") != -1}) then {
                            _zoneIdx = 2;
                        } else {
                            if ((_compStr find "hand") != -1 || {(_compStr find "arm") != -1} || {(_compStr find "forearm") != -1} || {(_compStr find "shoulder") != -1}) then {
                                _zoneIdx = 3;
                            } else {
                                if ((_compStr find "leg") != -1 || {(_compStr find "foot") != -1} || {(_compStr find "thigh") != -1} || {(_compStr find "knee") != -1}) then {
                                    _zoneIdx = 4;
                                };
                            };
                        };
                    };
                };
                _hb set [_zoneIdx, (_hb select _zoneIdx) + 1];
                missionNamespace setVariable ["HRU_Stats_Hitbox", _hb];
            } else {
                // Trafienie w pojazd (pomijamy pojazdy obsadzone przez wlasna strone)
                if (!(side group _hitEntity == side group _owner && {count crew _hitEntity > 0})) then {
                    missionNamespace setVariable ["HRU_Stats_Hits", (missionNamespace getVariable ["HRU_Stats_Hits", 0]) + 1];
                    private _dist = round (_owner distance _hitEntity);
                    if (_dist > (missionNamespace getVariable ["HRU_Stats_LongestHitM", 0])) then {
                        missionNamespace setVariable ["HRU_Stats_LongestHitM", _dist];
                    };
                };
            };
        }];
    }];

    // Petla klienta co 5s: ruch, stanowiska pojazdow, czas nieprzytomnosci + fallback unconsciousCount, zaciecia, niesienie rannych, waga, czolganie, Zeus
    [{
        if (isNull player) exitWith {};
        if (call HRU_main_fnc_isMenuScene) exitWith {};

        if (!isNull (findDisplay 312) || {!isNull curatorCamera}) then {
            missionNamespace setVariable ["HRU_Stats_TimeZeusSec", (missionNamespace getVariable ["HRU_Stats_TimeZeusSec", 0]) + 5];
        };

        if (!alive player) exitWith {
            missionNamespace setVariable ["HRU_Stats_LastPos", getPosASL player];
            missionNamespace setVariable ["HRU_Stats_WasUnconscious", false];
        };

        // Fallback detekcji przejscia stanu nieprzytomnosci (gwarantuje zgodnosc unconsciousCount z timeUnconsciousSec!)
        private _isUnc  = (player getVariable ["ACE_isUnconscious", false]) || {lifeState player == "INCAPACITATED"};
        private _wasUnc = missionNamespace getVariable ["HRU_Stats_WasUnconscious", false];
        if (_isUnc && {!_wasUnc}) then {
            missionNamespace setVariable ["HRU_Stats_UnconsciousCount", (missionNamespace getVariable ["HRU_Stats_UnconsciousCount", 0]) + 1];
        };
        missionNamespace setVariable ["HRU_Stats_WasUnconscious", _isUnc];
        if (_isUnc) then {
            missionNamespace setVariable ["HRU_Stats_TimeUnconsciousSec", (missionNamespace getVariable ["HRU_Stats_TimeUnconsciousSec", 0]) + 5];
        };

        // Detekcja usuniecia zaciecia broni (ACE Overheating) przez spadek liczby zacietych broni
        private _jamCnt  = count (player getVariable ["ace_overheating_jammedWeapons", []]);
        private _prevJam = missionNamespace getVariable ["HRU_Stats_PrevJamCnt", 0];
        if (_jamCnt < _prevJam) then {
            missionNamespace setVariable ["HRU_Stats_WeaponJamsCleared", (missionNamespace getVariable ["HRU_Stats_WeaponJamsCleared", 0]) + (_prevJam - _jamCnt)];
        };
        missionNamespace setVariable ["HRU_Stats_PrevJamCnt", _jamCnt];

        // Detekcja przenoszenia / przeciagania rannego (ACE Dragging / Carrying)
        private _carried = player getVariable ["ace_dragging_carriedObject", objNull];
        if (isNull _carried) then { _carried = player getVariable ["ace_dragging_draggedObject", objNull]; };
        private _lastCarried = missionNamespace getVariable ["HRU_Stats_LastCarriedPatient", objNull];
        if (!isNull _carried && {_carried isKindOf "CAManBase"} && {_carried != _lastCarried}) then {
            missionNamespace setVariable ["HRU_Stats_PatientsCarried", (missionNamespace getVariable ["HRU_Stats_PatientsCarried", 0]) + 1];
        };
        missionNamespace setVariable ["HRU_Stats_LastCarriedPatient", _carried];

        // Pomiar przebytego dystansu
        private _curPos  = getPosASL player;
        private _lastPos = missionNamespace getVariable ["HRU_Stats_LastPos", _curPos];
        missionNamespace setVariable ["HRU_Stats_LastPos", _curPos];

        private _d = _curPos distance _lastPos;
        private _veh = vehicle player;

        if (_veh == player) then {
            if (_d > 0.2 && {_d < 80}) then {
                missionNamespace setVariable ["HRU_Stats_FootM", (missionNamespace getVariable ["HRU_Stats_FootM", 0]) + _d];
            };
        } else {
            if (_d > 0.5 && {_d < 900}) then {
                if (_veh isKindOf "Air") then {
                    missionNamespace setVariable ["HRU_Stats_AirM", (missionNamespace getVariable ["HRU_Stats_AirM", 0]) + _d];
                } else {
                    if (driver _veh == player) then {
                        missionNamespace setVariable ["HRU_Stats_DriverM", (missionNamespace getVariable ["HRU_Stats_DriverM", 0]) + _d];
                    } else {
                        missionNamespace setVariable ["HRU_Stats_PassengerM", (missionNamespace getVariable ["HRU_Stats_PassengerM", 0]) + _d];
                    };
                };
            };
        };

        // Czas sluzby, dowodzenia, stanowisk w pojazdach, czolgania i sredniej wagi (po zdjeciu SafeStartu)
        if !(missionNamespace getVariable ["HRU_SafeStart_Active", false]) then {
            missionNamespace setVariable ["HRU_Stats_TimeServedSec", (missionNamespace getVariable ["HRU_Stats_TimeServedSec", 0]) + 5];

            if (leader (group player) == player && {count (units group player) > 1}) then {
                missionNamespace setVariable ["HRU_Stats_TimeLeadingSec", (missionNamespace getVariable ["HRU_Stats_TimeLeadingSec", 0]) + 5];
            };

            if (stance player == "PRONE") then {
                missionNamespace setVariable ["HRU_Stats_TimeProneSec", (missionNamespace getVariable ["HRU_Stats_TimeProneSec", 0]) + 5];
            };

            // Probkowanie wagi ekwipunku w kg
            private _kgNow = (loadAbs player) * 0.0453592;
            missionNamespace setVariable ["HRU_Stats_WeightSumKg", (missionNamespace getVariable ["HRU_Stats_WeightSumKg", 0]) + _kgNow];
            missionNamespace setVariable ["HRU_Stats_WeightSamples", (missionNamespace getVariable ["HRU_Stats_WeightSamples", 0]) + 1];

            // Czas na stanowiskach w pojazdach
            if (_veh != player) then {
                if (driver _veh == player) then {
                    if (_veh isKindOf "Air") then {
                        missionNamespace setVariable ["HRU_Stats_TimePilotSec", (missionNamespace getVariable ["HRU_Stats_TimePilotSec", 0]) + 5];
                    } else {
                        missionNamespace setVariable ["HRU_Stats_TimeDriverSec", (missionNamespace getVariable ["HRU_Stats_TimeDriverSec", 0]) + 5];
                    };
                } else {
                    if (commander _veh == player) then {
                        missionNamespace setVariable ["HRU_Stats_TimeCommanderSec", (missionNamespace getVariable ["HRU_Stats_TimeCommanderSec", 0]) + 5];
                    } else {
                        private _vRole = (assignedVehicleRole player) param [0, ""];
                        if (gunner _veh == player || {toLower _vRole == "turret"}) then {
                            missionNamespace setVariable ["HRU_Stats_TimeGunnerSec", (missionNamespace getVariable ["HRU_Stats_TimeGunnerSec", 0]) + 5];
                        } else {
                            missionNamespace setVariable ["HRU_Stats_TimeCargoSec", (missionNamespace getVariable ["HRU_Stats_TimeCargoSec", 0]) + 5];
                        };
                    };
                };
            };
        };
    }, 5.0, []] call CBA_fnc_addPerFrameHandler;

    // Synchronizacja statystyk klienta do serwera co 30 sekund + natychmiastowy zapis przy zakonczeniu misji
    [{
        call HRU_stats_fnc_syncMyStats;
    }, 30.0, []] call CBA_fnc_addPerFrameHandler;

    addMissionEventHandler ["Ended", {
        call HRU_stats_fnc_syncMyStats;
    }];
};
