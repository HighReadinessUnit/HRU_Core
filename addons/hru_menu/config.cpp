#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_menu {
        name = "HRU Core - Main Menu Slideshow & Branded Loading Screens";
        author = "HRU Team";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {
            "hru_main",
            "A3_UI_F",
            "A3_Data_F_Enoch_Loadorder",
            "A3_Data_F_AoW_Loadorder",
            "cba_xeh"
        };
    };
};

#include "media_list.hpp"
#include "CfgORBAT_HRU.hpp"

// Ustawienie lekkiego swiata VR w tle menu glownego dla blyskawicznego uruchamiania gry
class CfgWorlds {
    initWorld = "VR";
    demoWorld = "VR";
};

class RscText;
class RscPicture;
class RscActivePicture;
class RscStandardDisplay;

// 1. Menu Glowne: dwuwarstwowe tlo pelnoekranowe + klikalny herb HRU zamiast logo Arma 3 na gorze (otwiera ORBAT)
class RscDisplayMain: RscStandardDisplay {
    class controlsBackground {
        class HRU_MenuBg_Back: RscPicture {
            idc = 84901;
            text = "\hru_menu\data\menu\menu_01.jpg";
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
            colorText[] = {1, 1, 1, 1};
        };
        class HRU_MenuBg_Front: RscPicture {
            idc = 84902;
            text = "\hru_menu\data\menu\menu_02.jpg";
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
            colorText[] = {1, 1, 1, 1};
        };
    };
    class controls {
        class BackgroundCenter: RscText {
            show = 0;
            colorBackground[] = {0, 0, 0, 0};
        };
        // Wygaszenie natywnych kontrolek Logo / LogoApex (ktore Bohemia lub inne mody podmieniaja podczas wyprzedazy Steam)
        class Logo: RscActivePicture {
            idc = 1202;
            show = 0;
            text = "";
            x = 0; y = 0; w = 0; h = 0;
            color[] = {0, 0, 0, 0};
            colorActive[] = {0, 0, 0, 0};
        };
        class LogoApex: Logo {
            idc = 1203;
            show = 0;
            text = "";
            x = 0; y = 0; w = 0; h = 0;
        };
        // Dedykowana, niepodmienialna kontrolka herbu High Readiness Unit (IDC 84905)
        class HRU_BrandLogoCrest: RscActivePicture {
            idc = 84905;
            text = "\hru_main\data\logo_hru_ca.paa";
            tooltip = "High Readiness Unit — Kliknij, aby otworzyć strukturę ORBAT grupy";
            color[] = {0.95, 0.95, 0.95, 1};
            colorActive[] = {1, 1, 1, 1};
            colorBackground[] = {0, 0, 0, 0};
            x = "0.5 - 2.8 * (pixelW * pixelGrid * 2)";
            y = "safezoneY + 0.1 * (pixelH * pixelGrid * 2)";
            w = "5.6 * (pixelW * pixelGrid * 2)";
            h = "5.6 * (pixelH * pixelGrid * 2)";
            onButtonClick = "playSound 'Click'; private _cfgRoot = configFile >> 'CfgORBAT' >> 'HRU_ORBAT' >> 'HRUSTAFF'; if (isClass _cfgRoot) then { [_cfgRoot, ctrlParent (_this select 0)] call BIS_fnc_ORBATOpen; };";
        };
    };
};

// 2. Natywne losowe warianty RscDisplayLoading (wszystkie 21 zdjec z herbem HRU)
#include "loading_variants.hpp"

// 3. Warstwy tla dla ekranow ladowania misji, polaczenia MP oraz startu gry
class RscDisplayLoadMission: RscStandardDisplay {
    class controlsBackground {
        class HRU_LoadBg: RscPicture {
            idc = 84910;
            text = "\hru_menu\data\loading\load_01.jpg";
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
        };
    };
};

class RscDisplayClient: RscStandardDisplay {
    class controlsBackground {
        class HRU_LoadBg: RscPicture {
            idc = 84910;
            text = "\hru_menu\data\loading\load_02.jpg";
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
        };
    };
};

class RscDisplayStart: RscStandardDisplay {
    class controlsBackground {
        class HRU_LoadBg: RscPicture {
            idc = 84910;
            text = "\hru_menu\data\loading\load_03.jpg";
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
        };
    };
};

class CfgFunctions {
    class HRU_menu {
        tag = "HRU_menu";
        class Menu {
            file = "\hru_menu\functions";
            class pickRandomMedia {};
            class menuWatchdog { preStart = 1; };
            class onMainMenuLoad {};
            class onLoadingScreen {};
            class onPauseMenuLoad {};
        };
    };
};

class Extended_DisplayLoad_EventHandlers {
    class RscDisplayMain {
        HRU_menu = "_this spawn HRU_menu_fnc_onMainMenuLoad;";
    };
    class RscDisplayInterrupt {
        HRU_menu = "_this call HRU_menu_fnc_onPauseMenuLoad;";
    };
    class RscDisplayMPInterrupt {
        HRU_menu = "_this call HRU_menu_fnc_onPauseMenuLoad;";
    };
    class RscDisplayLoading {
        HRU_menu = "_this call HRU_menu_fnc_onLoadingScreen;";
    };
    class RscDisplayLoadMission {
        HRU_menu = "_this call HRU_menu_fnc_onLoadingScreen;";
    };
    class RscDisplayClient {
        HRU_menu = "_this call HRU_menu_fnc_onLoadingScreen;";
    };
    class RscDisplayStart {
        HRU_menu = "_this call HRU_menu_fnc_onLoadingScreen;";
    };
    class RscDisplayNotFreeze {
        HRU_menu = "_this call HRU_menu_fnc_onLoadingScreen;";
    };
};
