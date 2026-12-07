/*
    HRU_ctab_fnc_returnToCtab
    Przelacza z ekranu HRUTAB bezposrednio do wybranego trybu natywnego tabletu cTab
    (F1: BFT Mapa, F2: UAV Drony, F3: HCAM Headcam, F4: MESSAGE Wiadomosci, Home: DESKTOP).
    Jesli mod @cTAB Advanced nie jest zaladowany, F1/Home otwiera mape taktyczna [M].
*/

params [["_targetMode", "DESKTOP", [""]]];

closeDialog 0;

[_targetMode] spawn {
    params ["_mode"];
    uiSleep 0.05;
    if (!isNil "cTab_fnc_open") then {
        [0, "cTab_Tablet_dlg", player, vehicle player] call cTab_fnc_open;
        if (!isNil "cTab_fnc_setSettings" && {_mode != ""}) then {
            uiSleep 0.06;
            ["cTab_Tablet_dlg", [["mode", _mode]]] call cTab_fnc_setSettings;
        };
    } else {
        if (_mode in ["BFT", "DESKTOP"]) then {
            openMap [true, false];
        } else {
            hint format ["Tryb %1 wymaga załadowanego moda @cTAB Advanced.", _mode];
        };
    };
};
