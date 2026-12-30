#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_staging {
        name = "HRU Core - 3D Squad & Vehicle Staging";
        author = "HRU Team";
        units[] = {"HRU_Module_Staging"};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F"};
    };
};

class RscText;
class RscPicture;
class RscStructuredText;
class RscPictureKeepAspect;
class RscButton;
class RscControlsGroup;
class RscControlsGroupNoScrollbars;
class HRU_RscPanel;
class HRU_RscAccentLine;
class HRU_RscLabel;
class HRU_RscLabelMuted;
class HRU_RscStructured;
class HRU_RscButtonDark;
class HRU_RscButtonTeal;
class HRU_RscPicKeepAspect;

#include "ui\stagingDialog.hpp"

class RscTitles {
    class HRU_LeaderReadinessHud {
        idd = -1;
        fadein = 0.15;
        fadeout = 0.2;
        duration = 999999;
        movingEnable = 0;
        onLoad = "uiNamespace setVariable ['HRU_LeaderReadyDisp', _this select 0];";
        onUnload = "uiNamespace setVariable ['HRU_LeaderReadyDisp', displayNull];";

        class controlsBackground {
            class PanelBg: HRU_RscPanel {
                idc = 84191;
                x = "0.805 * safezoneW + safezoneX";
                y = "0.220 * safezoneH + safezoneY";
                w = "0.182 * safezoneW";
                h = "0.220 * safezoneH";
                colorBackground[] = {0.04, 0.04, 0.04, 0.80};
            };
            class TopBar: HRU_RscAccentLine {
                idc = -1;
                x = "0.805 * safezoneW + safezoneX";
                y = "0.220 * safezoneH + safezoneY";
                w = "0.182 * safezoneW";
                h = "0.0025 * safezoneH";
            };
        };

        class controls {
            class BodyText: HRU_RscStructured {
                idc = 84192;
                x = "0.810 * safezoneW + safezoneX";
                y = "0.226 * safezoneH + safezoneY";
                w = "0.172 * safezoneW";
                h = "0.210 * safezoneH";
                text = "";
            };
        };
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription {
            class AnyBrain;
        };
    };

    class HRU_Module_Staging: Module_F {
        scope = 2;
        displayName = "HRU: Scena Spawna 3D (Staging + Pojazdy)";
        icon = "\a3\Modules_F_Curator\Data\iconRespawnPosition_ca.paa";
        category = "HRU_Modules";
        function = "HRU_staging_fnc_moduleInitStaging";
        functionPriority = 1;
        isGlobal = 1;
        isTriggerActivated = 0;
        isDisposable = 0;

        class Attributes: AttributesBase {
            class VehicleClass: Edit {
                property = "HRU_Staging_VehicleClass";
                displayName = "Klasy pojazdow (gdy nie zsynchronizowano fizycznych aut)";
                tooltip = "Zsynchronizuj (Sync To) od 1 do 3 postawionych w 3DEN pojazdow z tym modulem ALBO wpisz tutaj 1-3 klasy po przecinku (np. B_MRAP_01_F). Puste = brak dodatkowego spawnu pojazdow.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class DeployMarker: Edit {
                property = "HRU_Staging_DeployMarker";
                displayName = "Marker punktu zrzutu (Deploy)";
                tooltip = "Nazwa markera na mapie, gdzie druzyna i jej pojazd zostana przeniesieni po kliknieciu Deploy. Puste = oryginalna pozycja startowa dowodcy.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class MoveInVehicle: Checkbox {
                property = "HRU_Staging_MoveInVehicle";
                displayName = "Obsadz druzyne od razu w pojezdzie";
                tooltip = "Jesli wlaczone, po kliknieciu Deploy czlonkowie druzyny pojawia sie bezposrednio na fotelach swojego pojazdu.";
                typeName = "BOOL";
                defaultValue = "false";
            };
            class ArsenalWhitelist: Edit {
                property = "HRU_Staging_ArsenalWhitelist";
                displayName = "ACE Arsenal: Whitelist (dozwolone klasy po przecinku)";
                tooltip = "Jesli wpiszesz klasy (np. optic_Hamr, optic_Holosight_blk_F, acc_pointer_IR), gracze w Arsenale ze Stagingu beda mogli wybierac WYLACZNIE te przedmioty. Puste = pelny arsenal (minus Blacklist).";
                typeName = "STRING";
                defaultValue = """""";
            };
            class ArsenalBlacklist: Edit {
                property = "HRU_Staging_ArsenalBlacklist";
                displayName = "ACE Arsenal: Blacklist (zablokowane klasy po przecinku)";
                tooltip = "Lista klas usunietych z ACE Arsenal otwieranego ze Stagingu (np. optic_Nightstalker, launch_B_Titan_F).";
                typeName = "STRING";
                defaultValue = """""";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Zsynchronizuj (Sync To) ten modul z Dowodca Druzyny oraz z 1-3 pojazdami postawionymi na mapie, aby przypisac je tej druzynie i wyswietlic w tle ekranu Spawna 3D (w stylu MoH: Warfighter).";
        };
    };
};

class CfgFunctions {
    class HRU_staging {
        tag = "HRU_staging";
        class Staging {
            file = "\hru_staging\functions";
            class moduleInitStaging {};
            class initPost { postInit = 1; };
            class getUnitFlag {};
            class openStaging {};
            class refreshStagingUI {};
            class selectRole {};
            class toggleTeamGadget {};
            class openArsenalFromStaging {};
            class toggleReadyStatus {};
            class onDeployClicked {};
            class onStagingClosed {};
            class cleanupScene {};
            class serverDeploySquad {};
        };
    };
};
