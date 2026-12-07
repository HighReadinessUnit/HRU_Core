/*
    HRU_spawner_fnc_serviceVehicle
    Przeprowadza 10-sekundowa obsluge techniczna pojazdu na plycie serwisowej w bazie.
*/

params [["_veh", objNull, [objNull]]];
if (isNull _veh || {!alive _veh}) exitWith {};
if (_veh getVariable ["HRU_Servicing", false]) exitWith {};

_veh setVariable ["HRU_Servicing", true];
systemChat "[Punkt Serwisowy HRU] Rozpoczęto przegląd, naprawę poszycia, tankowanie i uzupełnianie amunicji (10 s)...";
playSound "FD_Start_F";

for "_i" from 1 to 10 do {
    if (!alive _veh || {abs (speed _veh) > 4}) exitWith {
        systemChat "[Punkt Serwisowy HRU] Przerwano obsługę — pojazd opuścił stanowisko!";
        _veh setVariable ["HRU_Servicing", false];
    };
    hintSilent format ["Obsługa serwisowa pojazdu: %1%%", _i * 10];
    sleep 1;
};

if !(_veh getVariable ["HRU_Servicing", false]) exitWith {};
_veh setVariable ["HRU_Servicing", false];

[_veh, 0] remoteExecCall ["setDamage", _veh];
[_veh, 1] remoteExecCall ["setFuel", _veh];
[_veh, 1] remoteExecCall ["setVehicleAmmo", 0];

playSound "FD_Finish_F";
hint "Obsługa zakończona: Pojazd sprawny w 100%, zatankowany i przezbrojony.";
