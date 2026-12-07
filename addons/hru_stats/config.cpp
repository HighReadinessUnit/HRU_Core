#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_stats {
        name = "HRU Core - UTFN Telemetry, Hitbox Stats & Operation Metadata";
        author = "HRU Team";
        units[] = {"HRU_Module_OperationMeta"};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F"};
    };
};

class RscText;
class RscEdit;
class RscCombo;
class RscControlsGroup;
class RscPictureKeepAspect;
class RscControlsGroupNoScrollbars;
class HRU_RscPanel;
class HRU_RscStructured;
class HRU_RscButtonDark;
class HRU_RscButtonTeal;

#include "ui\endexDialog.hpp"

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Combo;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    class HRU_Module_OperationMeta: Module_F {
        scope = 2;
        displayName = "HRU: Metadane Operacji (UNISTATS / WWW)";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\documents_ca.paa";
        category = "HRU_Modules";
        function = "HRU_stats_fnc_moduleInitMeta";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class EventType: Combo {
                property = "HRU_Stats_EventType";
                displayName = "Typ wydarzenia (eventType)";
                tooltip = "Rozbija aktywnosc na stronie WWW na operacje glowne, treningi i eventy spolecznosciowe.";
                typeName = "STRING";
                defaultValue = """Operation""";
                class Values {
                    class Operation      { name = "Operation (Operacja)"; value = "Operation"; };
                    class Training       { name = "Training (Szkolenie / Trening)"; value = "Training"; };
                    class CommunityEvent { name = "Community Event (Event specjalny)"; value = "Community Event"; };
                };
            };
            class CampaignName: Edit {
                property = "HRU_Stats_CampaignName";
                displayName = "Nazwa kampanii (puste = one-shot / null)";
                tooltip = "Nazwa cyklu/kampanii pod zakladke Campaigns na stronie WWW. Zostaw puste dla pojedynczej misji.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class MissionType: Combo {
                property = "HRU_Stats_MissionType";
                displayName = "Rodzaj misji (missionType)";
                tooltip = "Kategoria taktyczna misji wyswietlana na wykresach UNISTATS.";
                typeName = "STRING";
                defaultValue = """Conventional War""";
                class Values {
                    class ConvWar   { name = "Conventional War"; value = "Conventional War"; };
                    class COIN      { name = "Counter-Insurgency"; value = "Counter-Insurgency"; };
                    class Patrol    { name = "Combat Patrol"; value = "Combat Patrol"; };
                    class Recon     { name = "Recon"; value = "Recon"; };
                    class DirectAct { name = "Direct Action"; value = "Direct Action"; };
                    class Hostage   { name = "Hostage Rescue"; value = "Hostage Rescue"; };
                    class Peacekeep { name = "Peacekeeping"; value = "Peacekeeping"; };
                    class Training  { name = "Training Exercise"; value = "Training Exercise"; };
                };
            };
            class FactionName: Edit {
                property = "HRU_Stats_FactionName";
                displayName = "Frakcja graczy (puste = auto z CfgFactionClasses)";
                tooltip = "Np. US Army Rangers, JW GROM, PMC. Zostaw puste, aby automatycznie pobrac nazwe frakcji z jednostek graczy.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Opcjonalny modul konfigurujacy metadane operacji (typ wydarzenia, nazwa kampanii, rodzaj misji, frakcja) eksportowane w raporcie JSON po ENDEX pod strone statystyk WWW.";
        };
    };
};

class CfgFunctions {
    class HRU_stats {
        tag = "HRU_stats";
        class Stats {
            file = "\hru_stats\functions";
            class initPost { postInit = 1; };
            class moduleInitMeta {};
            class classifyCombatArea {};
            class classifyVehicle {};
            class syncMyStats {};
            class serverReceiveStats {};
            class serverTriggerEndex {};
            class serverReceiveRating {};
            class serverExportJson {};
            class serverSendAllStatsToAdmin {};
            class clientReceiveAllStats {};
            class filterAdminStats {};
            class renderEndexDialog {};
            class submitRating {};
        };
    };
};
