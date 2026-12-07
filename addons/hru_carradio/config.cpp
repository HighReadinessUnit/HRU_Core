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
    Lista utworow radia samochodowego HRU.
    Kazdy utwor posiada sciezke czysta (wewnatrz zamknietego pojazdu) oraz wygluszona filtrem LPF (na zewnatrz / przy otwartym wlazie).
    Nowe utwory (.ogg lub .wss) mozna dopisac ponizej lub wygenerowac skryptem tools\convert_radio_music.py.
*/
class CfgHRUCarRadioTracks {
    class Track_01_SynthDrive {
        title = "HRU FM 104.2 - Night Patrol (Demo LPF)";
        soundClean = "HRU_CarRadio_Track01_Clean";
        soundMuffled = "HRU_CarRadio_Track01_Muffled";
        duration = 16.0;
    };
};

class CfgSounds {
    sounds[] = {};

    class HRU_CarRadio_Track01_Clean {
        name = "HRU Car Radio - Track 01 (Inside)";
        sound[] = {"\hru_carradio\sounds\demo_synth_clean.wss", 2.2, 1.0, 35};
        titles[] = {};
    };

    class HRU_CarRadio_Track01_Muffled {
        name = "HRU Car Radio - Track 01 (Outside Muffled)";
        sound[] = {"\hru_carradio\sounds\demo_synth_muffled.wss", 1.5, 1.0, 65};
        titles[] = {};
    };
};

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
