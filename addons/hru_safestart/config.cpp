#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_safestart {
        name = "HRU Core - SafeStart, Ready Check & Cinematic Intro";
        author = "HRU Team";
        units[] = {"HRU_Module_SafeStart"};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F"};
    };
};

class RscText;
class RscStructuredText;

class RscTitles {
    class HRU_SafeStartOverlay {
        idd = -1;
        fadein = 0.25;
        fadeout = 0.35;
        duration = 999999;
        movingEnable = 0;
        onLoad = "uiNamespace setVariable ['HRU_SafeStartHudDisp', _this select 0];";
        onUnload = "uiNamespace setVariable ['HRU_SafeStartHudDisp', displayNull];";

        class controlsBackground {
            class CardBg: RscText {
                idc = 84501;
                x = "0.012 * safezoneW + safezoneX";
                y = "0.145 * safezoneH + safezoneY";
                w = "0.215 * safezoneW";
                h = "0.420 * safezoneH";
                colorBackground[] = {0.04, 0.05, 0.05, 0.76};
            };
        };

        class controls {
            class CardContent: RscStructuredText {
                idc = 84502;
                x = "0.017 * safezoneW + safezoneX";
                y = "0.152 * safezoneH + safezoneY";
                w = "0.205 * safezoneW";
                h = "0.406 * safezoneH";
                size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.78)";
                colorBackground[] = {0, 0, 0, 0};
            };
        };
    };

    class HRU_CinematicIntroOverlay {
        idd = -1;
        fadein = 0.4;
        fadeout = 1.2;
        duration = 12;
        movingEnable = 0;
        onLoad = "uiNamespace setVariable ['HRU_IntroHudDisp', _this select 0];";

        class controls {
            class IntroText: RscStructuredText {
                idc = 84510;
                x = "0.56 * safezoneW + safezoneX";
                y = "0.78 * safezoneH + safezoneY";
                w = "0.41 * safezoneW";
                h = "0.16 * safezoneH";
                size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.90)";
                colorBackground[] = {0, 0, 0, 0};
            };
        };
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    class HRU_Module_SafeStart: Module_F {
        scope = 2;
        displayName = "HRU: SafeStart i Ready Check";
        icon = "\a3\ui_f\data\IGUI\Cfg\Actions\settimer_ca.paa";
        category = "HRU_Modules";
        function = "HRU_safestart_fnc_moduleInit";
        functionPriority = 1;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class DurationMinutes: Edit {
                property = "HRU_SafeStart_Minutes";
                displayName = "Czas odliczania w minutach (0 = reczny start Admina)";
                typeName = "NUMBER";
                defaultValue = "0";
            };
            class PlayIntro: Checkbox {
                property = "HRU_SafeStart_PlayIntro";
                displayName = "Wyswietl Cinematic Intro po starcie operacji";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Wlacza na starcie misji blokade uzbrojenia SafeStart, karte odprawy z wyposazeniem i waga druzyny (wzorowana na ShackTac/TMF), Ready Check dowodcow oraz Cinematic Intro.";
        };
    };
};

class CfgFunctions {
    class HRU_safestart {
        tag = "HRU_safestart";
        class SafeStart {
            file = "\hru_safestart\functions";
            class moduleInit {};
            class initPost { postInit = 1; };
            class serverSetSafeStart {};
            class toggleSquadReady {};
            class updateBriefingCard {};
            class playCinematicIntro {};
        };
    };
};
