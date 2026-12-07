#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_aar {
        name = "HRU Core - AAR Server Telemetry Logger";
        author = "HRU Team";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main"};
    };
};

class CfgFunctions {
    class HRU_aar {
        tag = "HRU_aar";
        class AAR {
            file = "\hru_aar\functions";
            class initAAR { postInit = 1; };
        };
    };
};
