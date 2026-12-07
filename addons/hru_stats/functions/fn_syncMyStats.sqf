/*
    HRU_stats_fnc_syncMyStats
    Wysyla kompletny pakiet statystyk klienta (JSON Schema v3) na serwer.
*/

if (!hasInterface || {isNull player}) exitWith {};

private _uid = getPlayerUID player;
if (_uid == "") then { _uid = name player; };

private _roleName   = player getVariable ["HRU_Staging_RoleName", getText (configFile >> "CfgVehicles" >> typeOf player >> "displayName")];
private _servedSec  = missionNamespace getVariable ["HRU_Stats_TimeServedSec", 0];
private _zeusSec    = missionNamespace getVariable ["HRU_Stats_TimeZeusSec", 0];
private _combatArea = [player, _roleName, _zeusSec, _servedSec] call HRU_stats_fnc_classifyCombatArea;

private _wSum = missionNamespace getVariable ["HRU_Stats_WeightSumKg", 0];
private _wCnt = missionNamespace getVariable ["HRU_Stats_WeightSamples", 0];
private _avgKg = if (_wCnt > 0) then {
    parseNumber ((_wSum / _wCnt) toFixed 1)
} else {
    parseNumber (((loadAbs player) * 0.0453592) toFixed 1)
};

private _payload = createHashMapFromArray [
    ["steamId", _uid],
    ["name", name player],
    ["squad", groupId (group player)],
    ["side", str (side group player)],
    ["role", _roleName],
    ["combatArea", _combatArea],
    ["primaryWeapon", getText (configFile >> "CfgWeapons" >> (primaryWeapon player) >> "displayName")],

    // Walka i uzbrojenie
    ["shots", missionNamespace getVariable ["HRU_Stats_Shots", 0]],
    ["hits", missionNamespace getVariable ["HRU_Stats_Hits", 0]],
    ["friendlyFireHits", missionNamespace getVariable ["HRU_Stats_FriendlyFireHits", 0]],
    ["grenades", missionNamespace getVariable ["HRU_Stats_Grenades", 0]],
    ["smokesThrown", missionNamespace getVariable ["HRU_Stats_SmokesThrown", 0]],
    ["rocketsFired", missionNamespace getVariable ["HRU_Stats_RocketsFired", 0]],
    ["explosivesPlanted", missionNamespace getVariable ["HRU_Stats_ExplosivesPlanted", 0]],
    ["magazinesReloaded", missionNamespace getVariable ["HRU_Stats_MagazinesReloaded", 0]],
    ["weaponJamsCleared", missionNamespace getVariable ["HRU_Stats_WeaponJamsCleared", 0]],
    ["longestHitM", missionNamespace getVariable ["HRU_Stats_LongestHitM", 0]],
    // [head, chest, abdomen, arms, legs, other]
    ["hitbox", missionNamespace getVariable ["HRU_Stats_Hitbox", [0,0,0,0,0,0]]],

    // Ruch i stanowiska w pojazdach
    ["footKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_FootM", 0]) / 1000) toFixed 2)],
    ["driverKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_DriverM", 0]) / 1000) toFixed 2)],
    ["passengerKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_PassengerM", 0]) / 1000) toFixed 2)],
    ["airKm", parseNumber (((missionNamespace getVariable ["HRU_Stats_AirM", 0]) / 1000) toFixed 2)],
    ["timeDriverSec", missionNamespace getVariable ["HRU_Stats_TimeDriverSec", 0]],
    ["timePilotSec", missionNamespace getVariable ["HRU_Stats_TimePilotSec", 0]],
    ["timeGunnerSec", missionNamespace getVariable ["HRU_Stats_TimeGunnerSec", 0]],
    ["timeCommanderSec", missionNamespace getVariable ["HRU_Stats_TimeCommanderSec", 0]],
    ["timeCargoSec", missionNamespace getVariable ["HRU_Stats_TimeCargoSec", 0]],

    // Logistyka, inzynieria i ACE3
    ["tiresChanged", missionNamespace getVariable ["HRU_Stats_TiresChanged", 0]],
    ["tracksRepaired", missionNamespace getVariable ["HRU_Stats_TracksRepaired", 0]],
    ["vehiclesRepaired", missionNamespace getVariable ["HRU_Stats_VehiclesRepaired", 0]],
    ["fuelRefueledLiters", round (missionNamespace getVariable ["HRU_Stats_FuelRefueledLiters", 0])],
    ["minesDefused", missionNamespace getVariable ["HRU_Stats_MinesDefused", 0]],
    ["fortificationsBuilt", missionNamespace getVariable ["HRU_Stats_FortificationsBuilt", 0]],
    ["cargoLoaded", missionNamespace getVariable ["HRU_Stats_CargoLoaded", 0]],

    // Medycyna ACE3 / KAT
    ["medActions", missionNamespace getVariable ["HRU_Stats_MedActions", 0]],
    ["revivesGiven", missionNamespace getVariable ["HRU_Stats_RevivesGiven", 0]],
    ["bandagesApplied", missionNamespace getVariable ["HRU_Stats_BandagesApplied", 0]],
    ["fluidsInfusedMl", missionNamespace getVariable ["HRU_Stats_FluidsInfusedMl", 0]],
    ["injectionsGiven", missionNamespace getVariable ["HRU_Stats_InjectionsGiven", 0]],
    ["cprPerformed", missionNamespace getVariable ["HRU_Stats_CprPerformed", 0]],
    ["patientsCarried", missionNamespace getVariable ["HRU_Stats_PatientsCarried", 0]],
    ["unconsciousCount", missionNamespace getVariable ["HRU_Stats_UnconsciousCount", 0]],
    ["timeUnconsciousSec", missionNamespace getVariable ["HRU_Stats_TimeUnconsciousSec", 0]],

    // Czas, Social, TFAR i For Fun
    ["timeServedSec", _servedSec],
    ["timeLeadingSec", missionNamespace getVariable ["HRU_Stats_TimeLeadingSec", 0]],
    ["timeZeusSec", _zeusSec],
    ["pingsPlaced", missionNamespace getVariable ["HRU_Stats_PingsPlaced", 0]],
    ["radioTalkTimeSec", round (missionNamespace getVariable ["HRU_Stats_RadioTalkTimeSec", 0])],
    ["radioTransmissions", missionNamespace getVariable ["HRU_Stats_RadioTransmissions", 0]],
    ["timeProneSec", missionNamespace getVariable ["HRU_Stats_TimeProneSec", 0]],
    ["shotsWithoutEarplugs", missionNamespace getVariable ["HRU_Stats_ShotsWithoutEarplugs", 0]],
    ["avgWeightKg", _avgKg]
];

[_payload] remoteExecCall ["HRU_stats_fnc_serverReceiveStats", 2];
