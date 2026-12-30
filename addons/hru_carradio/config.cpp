#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_carradio {
        name = "HRU Core - Muffled Vehicle Radio (ACE3)";
        author = "HRU Team";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main"};
    };
};

/*
    Lista utworow radia samochodowego HRU (zarzadzana przez add_radio_track.bat / tools\add_radio_track.py).
    Kazdy utwor posiada sciezke czysta (wewnatrz zamknietego pojazdu) oraz wygluszona filtrem LPF (na zewnatrz).
*/
#include "radio_tracks.hpp"

class CfgFunctions {
    class HRU_carradio {
        tag = "HRU_carradio";
        class CarRadio {
            file = "\hru_carradio\functions";
            class initPost { postInit = 1; };
            class toggleRadio {};
            class switchTrack {};
            class updateClientAudio {};
            class getTracks {};
        };
    };
};
