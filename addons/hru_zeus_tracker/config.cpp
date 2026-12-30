#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_zeus_tracker {
        name = "HRU Core - Multi-Zeus Camera & Map Tracker";
        author = "HRU Team";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F_Curator", "cba_main"};
    };
};

class CfgFunctions {
    class HRU_zeus_tracker {
        tag = "HRU_zeus_tracker";
        class ZeusTracker {
            file = "\hru_zeus_tracker\functions";
            class initPost { postInit = 1; };
        };
    };
};
