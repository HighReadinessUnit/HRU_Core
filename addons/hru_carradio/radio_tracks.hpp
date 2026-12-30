// Automatycznie zarzadzana lista utworow radia samochodowego HRU (tools\add_radio_track.py / add_radio_track.bat)
// Kazdy utwor ma pare sciezek: czysta (wewnatrz pojazdu) + wygluszona LPF (na zewnatrz).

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
