#include "script_macros.hpp"

class CfgPatches {
    class hru_main {
        name = "HRU Core - Main Framework";
        author = "HRU Team";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"A3_UI_F", "A3_Modules_F", "cba_main", "cba_xeh"};
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class HRU_Modules: NO_CATEGORY {
        displayName = "HRU Operations";
        priority = 2;
        side = 7;
    };
    class HRU_Defender_Modules: NO_CATEGORY {
        displayName = "HRU Defender / Manhunt";
        priority = 3;
        side = 7;
    };
};

#include "ui_base.hpp"
#include "CfgHRUPresets.hpp"

class CfgUnitInsignia {
    class HRU_Insignia {
        displayName = "High Readiness Unit (HRU)";
        author = "HRU Team";
        texture = "\hru_main\data\insignia_hru_ca.paa";
        textureVehicle = "";
    };
};

class CfgFunctions {
    class HRU_main {
        tag = "HRU_main";
        class Core {
            file = "\hru_main\functions";
            class initSettings {};
            class initPost { postInit = 1; };
            class isMenuScene {};
            class getPresetsData {};
            class loadOrbatFromJson {};
            class applyAceTfarGear {};
            class applyUnitInsignia {};
            class applyVehicleInsignia {};
            class extractWeaponStats {};
        };
    };
};

class Extended_PreInit_EventHandlers {
    class hru_main {
        init = "call HRU_main_fnc_initSettings;";
    };
};

// Wbudowana misja poligonowa dostepna od razu w Multiplayer -> Host Server -> Virtual Reality oraz Singleplayer -> Scenarios!
class CfgMissions {
    class MPMissions {
        class HRU_TestGround_VR {
            briefingName = "HRU Mod Suite - Poligon Testowy (Staging 3D / Intel / Defender)";
            directory = "hru_main\missions\HRU_TestGround.VR";
        };
    };
    class Missions {
        class HRU_TestGround_VR {
            briefingName = "HRU Mod Suite - Poligon Testowy (SP)";
            directory = "hru_main\missions\HRU_TestGround.VR";
        };
    };
};
