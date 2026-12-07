#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_spawner {
        name = "HRU Core - Durabook Vehicle Spawner & Service Pad";
        author = "HRU Team";
        units[] = {"HRU_Module_VehicleSpawner", "HRU_Module_ServicePad"};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F"};
    };
};

class RscText;
class RscEdit;
class RscPicture;
class RscPictureKeepAspect;
class RscCombo;
class RscListBox;
class HRU_RscStructured;
class HRU_RscButtonDark;
class HRU_RscButtonTeal;

#include "ui\spawnerDialog.hpp"

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    class HRU_Module_VehicleSpawner: Module_F {
        scope = 2;
        displayName = "HRU: Spawner Pojazdow i Dronow (Laptop Durabook)";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\car_ca.paa";
        category = "HRU_Modules";
        function = "HRU_spawner_fnc_moduleInitSpawner";
        functionPriority = 2;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class SpawnMarker: Edit {
                property = "HRU_Spawner_Marker";
                displayName = "Marker lub ladowisko spawnu";
                tooltip = "Nazwa markera na mapie, gdzie maja pojawiac sie pojazdy (lub zsynchronizuj modul z ladowiskiem Helipad). Puste = 10m przed terminalem.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class CustomWhitelist: Edit {
                property = "HRU_Spawner_Whitelist";
                displayName = "Wlasna lista klas pojazdow (opcjonalnie, po przecinku)";
                tooltip = "Zostaw puste, aby automatycznie wykryc wszystkie pojazdy i drony z gry oraz modow (RHS/USAF/Vanilla).";
                typeName = "STRING";
                defaultValue = """""";
            };
            class AccessLevel: Combo {
                property = "HRU_Spawner_Access";
                displayName = "Uprawnienia dostepu";
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class Everyone { name = "Wszyscy gracze"; value = 0; };
                    class LeadersAndCrew { name = "Dowodcy druzyn, Piloci i Inzynierowie"; value = 1; };
                    class AdminOnly { name = "Tylko Admin / Zeus"; value = 2; };
                };
            };
            class CreateLaptopProp: Checkbox {
                property = "HRU_Spawner_CreateProp";
                displayName = "Postaw automatycznie obiekt laptopa (gdy brak synchronizacji)";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Tworzy w bazie terminal Durabook do pobierania pojazdow ladowych, smiglowcow, lodzi oraz dronow UAV. Mozesz zsynchronizowac modul z dowolnym laptopem/skrzynia oraz ladowiskiem Helipad.";
        };
    };

    class HRU_Module_ServicePad: Module_F {
        scope = 2;
        displayName = "HRU: Punkt Serwisowy Pojazdow i Smiglowcow";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\repair_ca.paa";
        category = "HRU_Modules";
        function = "HRU_spawner_fnc_moduleInitServicePad";
        functionPriority = 2;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class ServiceRadius: Edit {
                property = "HRU_Service_Radius";
                displayName = "Promien strefy serwisowej (metry)";
                typeName = "NUMBER";
                defaultValue = "18";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Umozliwia kierowcom i pilotom w promieniu punktu przeprowadzenie pelnej naprawy, tankowania i przezbrojenia pojazdu przez menu ACE3 Self-Interaction.";
        };
    };
};

class CfgFunctions {
    class HRU_spawner {
        tag = "HRU_spawner";
        class Spawner {
            file = "\hru_spawner\functions";
            class moduleInitSpawner {};
            class moduleInitServicePad {};
            class openSpawner {};
            class populateDialog {};
            class onCategoryChanged {};
            class filterVehicles {};
            class onVehicleSelected {};
            class spawnSelected {};
            class clearPad {};
            class serverSpawnVehicle {};
            class serviceVehicle {};
        };
    };
};
