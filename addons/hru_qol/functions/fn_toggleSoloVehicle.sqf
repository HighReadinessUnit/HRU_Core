/*
    HRU_qol_fnc_toggleSoloVehicle
    Pozwala jednemu operatorowi jednocześnie kierować pojazdem bojowym (WASD) oraz obsługiwać stanowisko strzelca
    (identycznie jak podczas przejęcia kontroli nad obsadzonym pojazdem jako Zeus!):
    - Dla pojazdów lądowych (czołgi, BWP, KTO, MRAP z wieżyczką): sadza gracza na stanowisku strzelca,
      tworzy lokalnego, całkowicie niewidzialnego i niemego wirtualnego kierowcę AI na fotelu kierowcy
      i ustawia effectiveCommander na gracza -> klawisze WASD kierują pojazdem bez opóźnień sieciowych,
      podczas gdy gracz korzysta z pełnej optyki, stabilizacji i uzbrojenia wieży!
    - Dla śmigłowców / samolotów z uzbrojeniem strzelca: przełącza natywny tryb Manual Fire z fotela pilota.
    - Wirtualny kierowca jest natychmiast usuwany przy wyjściu, zgonie, nieprzytomności, rozłączeniu
      lub gdy inny żywy gracz chce zająć miejsce kierowcy.
*/

if (!hasInterface || {isNull player} || {!alive player}) exitWith {};

if !(missionNamespace getVariable ["HRU_qol_allowSoloVehicle", true]) exitWith {
    hintSilent "Tryb Solo (Kierowca + Strzelec) jest wyłączony w ustawieniach tej misji.";
};

private _veh = vehicle player;
if (_veh == player || {!alive _veh}) exitWith {
    hintSilent "Musisz znajdować się wewnątrz pojazdu, aby włączyć Tryb Solo.";
};

// --- TRYB LOTNICZY (Śmigłowce / Samoloty): natywny Manual Fire z fotela pilota ---
if (_veh isKindOf "Air") exitWith {
    if (driver _veh != player) exitWith {
        hintSilent "W statku powietrznym Tryb Solo (Manual Fire) włącza się z fotela pilota.";
    };
    if (isManualFire _veh) then {
        player action ["ManualFireCancel", _veh];
        systemChat "[HRU] Tryb Solo (Manual Fire) WYŁĄCZONY.";
    } else {
        player action ["ManualFire", _veh];
        systemChat "[HRU] Tryb Solo (Manual Fire) AKTYWNY — sterujesz lotem i uzbrojeniem jednocześnie.";
    };
    playSound "ReadoutClick";
};

// --- TRYB POJAZDÓW LĄDOWYCH I WODNYCH (Czołgi, BWP, APC, MRAP, Łodzie uzbrojone) ---
private _existingDrv = _veh getVariable ["HRU_SoloDriver_Unit", objNull];
private _existingCtl = _veh getVariable ["HRU_SoloDriver_Controller", objNull];

// Funkcja bezpiecznego sprzątania wirtualnego kierowcy (lokalnie lub na serwerze)
private _fncCleanupSolo = {
    params ["_targetVeh", ["_moveBackToDriver", false]];
    if (isNull _targetVeh) exitWith {};
    private _vDrv = _targetVeh getVariable ["HRU_SoloDriver_Unit", objNull];
    if (!isNull _vDrv) then {
        private _vGrp = group _vDrv;
        moveOut _vDrv;
        deleteVehicle _vDrv;
        if (!isNull _vGrp && {count (units _vGrp) == 0}) then {
            deleteGroup _vGrp;
        };
    };
    _targetVeh setVariable ["HRU_SoloDriver_Unit", objNull, true];
    _targetVeh setVariable ["HRU_SoloDriver_Controller", objNull, true];

    if (_moveBackToDriver && {alive player} && {vehicle player == _targetVeh} && {isNull (driver _targetVeh)}) then {
        moveOut player;
        player moveInDriver _targetVeh;
    };
};

// Jesli Tryb Solo jest juz aktywny w tym pojezdzie -> WYLACZ i opcjonalnie wroc na fotel kierowcy
if (!isNull _existingDrv && {_existingCtl == player}) exitWith {
    [_veh, true] call _fncCleanupSolo;
    playSound "ReadoutClick";
    systemChat "[HRU] Tryb Solo (Kierowca + Strzelec) WYŁĄCZONY — powrót na stanowisko kierowcy.";
};

// Jesli w fotelu kierowcy siedzi inny ZYWY gracz, nie przerywamy mu jazdy
private _curDrv = driver _veh;
if (!isNull _curDrv && {_curDrv != player} && {isPlayer _curDrv}) exitWith {
    hintSilent format ["Fotel kierowcy jest zajęty przez gracza %1.", name _curDrv];
};

// Znajdz wolna uzbrojona wiezyczke / stanowisko strzelca (lub pozostan na obecnym jesli gracz juz jest strzelcem)
private _amGunner = (gunner _veh == player) || {
    private _myRole = assignedVehicleRole player;
    (count _myRole > 0) && {(_myRole select 0) == "Turret"}
};

private _targetTurret = [];
if (!_amGunner) then {
    private _allTurrets = allTurrets [_veh, false];
    {
        private _occ = _veh turretUnit _x;
        if (isNull _occ || {!alive _occ}) exitWith {
            _targetTurret = _x;
        };
    } forEach _allTurrets;

    if (count _targetTurret == 0 && {isNull (gunner _veh)}) then {
        _targetTurret = [0];
    };

    if (count _targetTurret == 0) exitWith {
        hintSilent "Ten pojazd nie posiada wolnego stanowiska strzelca / wieżyczki.";
    };

    // Przesadz gracza ze stanowiska kierowcy / pasazera na stanowisko strzelca
    moveOut player;
    if (_targetTurret isEqualTo [0] && {isNull (gunner _veh)}) then {
        player moveInGunner _veh;
    } else {
        player moveInTurret [_veh, _targetTurret];
    };
};

// Jesli z jakiegos powodu nie udalo sie wejsc na strzelca, przerwij bezpiecznie
if (vehicle player != _veh || {driver _veh == player}) exitWith {
    hintSilent "Nie udało się zająć stanowiska strzelca w tym pojeździe.";
};

// Usun ewentualnego starego wirtualnego kierowce przed utworzeniem nowego
if (!isNull _existingDrv) then {
    [_veh, false] call _fncCleanupSolo;
};

// Stworz w pelni LOKALNEGO (zero opoznien WASD!), niewidzialnego i niemego wirtualnego kierowce AI
private _drvGrp = createGroup [side group player, true];
_drvGrp deleteGroupWhenEmpty true;

private _unitClass = switch (side group player) do {
    case east:       { "O_Soldier_F" };
    case resistance: { "I_Soldier_F" };
    default          { "B_Soldier_F" };
};

private _aiDrv = _drvGrp createUnit [_unitClass, [0, 0, 50], [], 0, "CAN_COLLIDE"];
_aiDrv allowDamage false;
_aiDrv setRank "PRIVATE";
_aiDrv setSpeaker "NoVoice";
_aiDrv setVariable ["HRU_SoloDriver_Virtual", true, true];
_aiDrv setVariable ["HRU_SoloDriver_OwnerUID", getPlayerUID player, true];

// Usun caly ekwipunek i ukryj model globalnie, zeby nie bylo widac "ducha" w kabinie
removeAllWeapons _aiDrv;
removeAllItems _aiDrv;
removeAllAssignedItems _aiDrv;
removeUniform _aiDrv;
removeVest _aiDrv;
removeBackpack _aiDrv;
removeHeadgear _aiDrv;
removeGoggles _aiDrv;
[_aiDrv, true] remoteExecCall ["hideObjectGlobal", 2];

// Zablokuj walke, radio i autonomiczne decyzje AI, zostawiajac wylacznie MOVE / PATH dla rozkazow WASD gracza!
_aiDrv disableAI "TARGET";
_aiDrv disableAI "AUTOTARGET";
_aiDrv disableAI "AUTOCOMBAT";
_aiDrv disableAI "FSM";
_aiDrv disableAI "RADIOPROTOCOL";
_aiDrv disableAI "WEAPONAIM";
_aiDrv setBehaviour "CARELESS";
_aiDrv setCombatMode "BLUE";

_aiDrv moveInDriver _veh;
_veh setEffectiveCommander player;
_veh engineOn true;

_veh setVariable ["HRU_SoloDriver_Unit", _aiDrv, true];
_veh setVariable ["HRU_SoloDriver_Controller", player, true];

playSound "ReadoutClick";
systemChat "[HRU] Tryb Solo AKTYWNY — kierujesz pojazdem (WASD) i obsługujesz wieżę/strzelca jednocześnie!";

// Straznik cyklu zycia: utrzymuje effectiveCommander na graczu oraz natychmiast usuwa wirtualnego kierowce
// przy wyjsciu z pojazdu, zgonie, nieprzytomnosci (ACE/ACM) lub zniszczeniu pojazdu!
[_veh, _aiDrv, _drvGrp] spawn {
    params ["_v", "_drv", "_grp"];
    while { !isNull _v && {alive _v} && {!isNull _drv} && {alive _drv} } do {
        private _uncon = (player getVariable ["ACE_isUnconscious", false]) || {(lifeState player) == "INCAPACITATED"};
        if (!alive player || _uncon || {vehicle player != _v} || {driver _v != _drv}) exitWith {};

        if (effectiveCommander _v != player) then {
            _v setEffectiveCommander player;
        };
        uiSleep 0.35;
    };

    if (!isNull _drv) then {
        moveOut _drv;
        deleteVehicle _drv;
    };
    if (!isNull _grp && {count (units _grp) == 0}) then {
        deleteGroup _grp;
    };
    if (!isNull _v && {(_v getVariable ["HRU_SoloDriver_Unit", objNull]) == _drv}) then {
        _v setVariable ["HRU_SoloDriver_Unit", objNull, true];
        _v setVariable ["HRU_SoloDriver_Controller", objNull, true];
    };
};
