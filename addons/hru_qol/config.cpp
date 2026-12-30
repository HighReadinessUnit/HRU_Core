#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_qol {
        name = "HRU Core - Crash Recovery, JIP, Audio Ducking, Headcam, Ping & GC";
        author = "HRU Team";
        units[] = {"HRU_Module_GarbageCollector"};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F", "cba_keybinding"};
    };
};

class RscText;
class RscStructuredText;

class RscTitles {
    class HRU_AudioDuckBanner {
        idd = -1;
        fadein = 0.12;
        fadeout = 0.18;
        duration = 999999;
        movingEnable = 0;

        class controls {
            class Badge: RscStructuredText {
                idc = -1;
                x = "0.922 * safezoneW + safezoneX";
                y = "0.892 * safezoneH + safezoneY";
                w = "0.068 * safezoneW";
                h = "0.024 * safezoneH";
                colorBackground[] = {0.04, 0.04, 0.04, 0.62};
                text = "<t align='center' size='0.72' color='#b69971'><img image='\a3\ui_f\data\IGUI\Cfg\Actions\ico_OFF_ca.paa' size='0.85' color='#b69971'/> 15%</t>";
            };
        };
    };

    class HRU_RespawnHeadcamHud {
        idd = -1;
        fadein = 0.2;
        fadeout = 0.2;
        duration = 999999;
        movingEnable = 0;
        onLoad = "uiNamespace setVariable ['HRU_HeadcamHudDisp', _this select 0];";
        onUnload = "uiNamespace setVariable ['HRU_HeadcamHudDisp', displayNull];";

        class controls {
            class TopInfo: RscStructuredText {
                idc = 84960;
                x = "0.015 * safezoneW + safezoneX";
                y = "0.018 * safezoneH + safezoneY";
                w = "0.45 * safezoneW";
                h = "0.055 * safezoneH";
                colorBackground[] = {0.03, 0.04, 0.05, 0.72};
            };
        };
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    class HRU_Module_GarbageCollector: Module_F {
        scope = 2;
        displayName = "HRU: Inteligentny Garbage Collector (Czyszczenie mapy)";
        icon = "\a3\ui_f\data\IGUI\Cfg\Actions\clear_empty_ca.paa";
        category = "HRU_Modules";
        function = "HRU_qol_fnc_moduleInitGC";
        functionPriority = 2;
        isGlobal = 0;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class IntervalSec: Edit {
                property = "HRU_GC_Interval";
                displayName = "Interwal czyszczenia (sekundy)";
                typeName = "NUMBER";
                defaultValue = "180";
            };
            class SafeRadius: Edit {
                property = "HRU_GC_Radius";
                displayName = "Bezpieczny dystans od graczy (metry)";
                tooltip = "Obiekty blizej niz podany promien od jakiegokolwiek gracza nie zostana usuniete.";
                typeName = "NUMBER";
                defaultValue = "300";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Konfiguruje serwerowy Garbage Collector usuwajacy porzucone bronie, wraki i martwe AI poza zasiegiem wzroku graczy. Mozna go rowniez uruchomic recznie z zakladki Admin w HRUTAB.";
        };
    };
};

class CfgFunctions {
    class HRU_qol {
        tag = "HRU_qol";
        class QoL {
            file = "\hru_qol\functions";
            class initPost { postInit = 1; };
            class moduleInitGC {};
            class runGarbageCollector {};
            class toggleAudioDucking {};
            class jipTeleportToLeader {};
            class serverSavePlayerState {};
            class serverRequestRecovery {};
            class startRespawnHeadcam {};
            class sendTacticalPing {};
            class toggleCinematicHud {};
            class toggleSoloVehicle {};
        };
    };
};

// Atrybut grupy bezposrednio w Edytorze 3DEN (dwuklik na ikone druzyny Alpha/Bravo -> HRU Operations -> Kolor Pingu Taktycznego)
class Cfg3DEN {
    class Group {
        class AttributeCategories {
            class HRU_GroupSettings {
                displayName = "HRU Operations — Ustawienia Drużyny";
                collapsed = 0;

                class Attributes {
                    class HRU_GroupPingColor {
                        displayName = "Kolor Pingu Taktycznego (Shift+T)";
                        tooltip = "Ustawia dedykowany kolor kolka i podpisu Pingu Taktycznego 3D dla wszystkich czlonkow tej druzyny.";
                        property = "HRU_Group_PingColor";
                        control = "Combo";
                        expression = "_this setVariable ['HRU_Group_PingColor', _value, true];";
                        defaultValue = "0";
                        typeName = "NUMBER";

                        class Values {
                            class Auto      { name = "Automatyczny (wg nazwy grupy / Buddy Team)"; value = 0; };
                            class CreamHRU  { name = "Kremowy HRU (#b69971)"; value = 1; };
                            class GreenTac  { name = "Zielony Taktyczny"; value = 2; };
                            class BlueTac   { name = "Niebieski Taktyczny"; value = 3; };
                            class RedTac    { name = "Czerwony Taktyczny"; value = 4; };
                            class YellowTac { name = "Żółty / Złoty"; value = 5; };
                            class OrangeTac { name = "Pomarańczowy"; value = 6; };
                            class PurpleTac { name = "Fioletowy"; value = 7; };
                        };
                    };
                };
            };
        };
    };
};
