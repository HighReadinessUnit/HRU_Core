/*
    HRU_stats_fnc_classifyCombatArea
    Klasyfikuje role gracza do ustandaryzowanej kategorii UTFN (combatArea) pod wykresy
    "Where the hours go" oraz "Slots by combat area" na stronie WWW.
*/

params [
    ["_unit", player, [objNull]],
    ["_roleName", "", [""]],
    ["_timeZeusSec", 0, [0]],
    ["_timeServedSec", 0, [0]]
];

if (isNull _unit) exitWith { "Core Infantry" };

private _r = toLower _roleName;

// 1. Zeus / Game Master (jesli wiekszosc sesji lub >10 min jako Kurator)
if (_timeZeusSec > 0 && {_timeZeusSec >= (_timeServedSec * 0.45) || {_timeZeusSec >= 600}}) exitWith {
    "Zeus / Game Master"
};

// 2. Medical
if (
    (_r find "med" >= 0) || {_r find "doc" >= 0} || {_r find "corpsman" >= 0} || {_r find "sanitar" >= 0} ||
    {_unit getUnitTrait "medic"} || {(_unit getVariable ["ace_medical_medicClass", 0]) >= 1}
) exitWith { "Medical" };

// 3. Rotary / Fixed-Wing Aircrew
if ((_r find "jet" >= 0) || {_r find "fighter" >= 0} || {_r find "fixed" >= 0}) exitWith { "Fixed-Wing Aircrew" };
if ((_r find "pilot" >= 0) || {_r find "heli" >= 0} || {_r find "aircrew" >= 0} || {_r find "lotni" >= 0} || {_r find "crew chief" >= 0}) exitWith { "Rotary Aircrew" };

// 4. Armor / Mechanized Crew
if ((_r find "tank" >= 0) || {_r find "crew" >= 0} || {_r find "armor" >= 0} || {_r find "czolg" >= 0} || {_r find "czołg" >= 0} || {_r find "zalog" >= 0} || {_r find "załog" >= 0}) exitWith {
    "Armor / Mechanized"
};

// 5. Combat Leadership
if (
    (_r find "dowodc" >= 0) || {_r find "dowódc" >= 0} || {_r find "leader" >= 0} || {_r find "commander" >= 0} ||
    {_r find "officer" >= 0} || {_r find "(tl)" >= 0} || {_r find "(sl)" >= 0} || {_r find "sql" >= 0} ||
    {_r find "hq" >= 0} || {_r find "jtac" >= 0} || {_r find "rto" >= 0} ||
    {leader (group _unit) == _unit && {count (units group _unit) > 1}}
) exitWith { "Combat Leadership" };

// 6. Marksmanship / Recon
if (
    (_r find "sniper" >= 0) || {_r find "dmr" >= 0} || {_r find "marksman" >= 0} ||
    {_r find "wyborow" >= 0} || {_r find "spotter" >= 0} || {_r find "recon" >= 0} || {_r find "zwiad" >= 0}
) exitWith { "Marksmanship" };

// 7. Anti-Vehicle (AT / AA)
if (
    (_r find "anti-tank" >= 0) || {_r find "anti-air" >= 0} || {_r find "(at)" >= 0} || {_r find "ppanc" >= 0} ||
    {_r find "javelin" >= 0} || {_r find "missile" >= 0} || {secondaryWeapon _unit != ""}
) exitWith { "Anti-Vehicle" };

// 8. Engineering / UAV / Logistics
if (
    (_r find "eng" >= 0) || {_r find "saper" >= 0} || {_r find "eod" >= 0} || {_r find "uav" >= 0} ||
    {_r find "dron" >= 0} || {_r find "logi" >= 0} || {_unit getUnitTrait "engineer"}
) exitWith { "Engineering / Logistics" };

// 9. Support Weapons (AR / MG / Mortar)
if (
    (_r find "rkm" >= 0) || {_r find "(ar)" >= 0} || {_r find "autorifle" >= 0} ||
    {_r find "machinegun" >= 0} || {_r find "mmg" >= 0} || {_r find "hmg" >= 0} || {_r find "mortar" >= 0}
) exitWith { "Support Weapons" };

"Core Infantry"
