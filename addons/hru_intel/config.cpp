#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_intel {
        name = "HRU Core - Map Intel, Live ORBAT, Tactical Screens & Dispatch Journal";
        author = "HRU Team";
        units[] = {"HRU_Module_IntelEntry", "HRU_Module_ZeusAddIntel", "HRU_Module_TacticalScreen"};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "A3_Modules_F"};
    };
};

class RscEdit;
class RscCombo;
class RscPicture;
class RscPictureKeepAspect;
class HRU_RscPanel;
class HRU_RscAccentLine;
class HRU_RscLabel;
class HRU_RscLabelMuted;
class HRU_RscStructured;
class HRU_RscButtonDark;
class HRU_RscButtonTeal;

#include "ui\zeusIntelDialog.hpp"
#include "ui\screenViewerDialog.hpp"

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

    // Modul 3DEN do predefiniowania celow i danych wywiadowczych (z obsluga zdjec rozpoznania!)
    class HRU_Module_IntelEntry: Module_F {
        scope = 2;
        displayName = "HRU: Wpis Objectives / Intel (ze zdjeciem)";
        icon = "\a3\Modules_F_Curator\Data\iconIntel_ca.paa";
        category = "HRU_Modules";
        function = "HRU_intel_fnc_moduleInitIntel";
        functionPriority = 2;
        isGlobal = 0;
        isTriggerActivated = 1;

        class Attributes: AttributesBase {
            class IntelTitle: Edit {
                property = "HRU_Intel_Title";
                displayName = "Tytul celu / obiektu";
                typeName = "STRING";
                defaultValue = """Punkt Obserwacyjny / Site 1""";
            };
            class IntelBody: Edit {
                property = "HRU_Intel_Body";
                displayName = "Opis wywiadowczy";
                typeName = "STRING";
                defaultValue = """Potwierdzona obecnosc personelu i pojazdow w sektorze.""";
            };
            class ImagePath: Edit {
                property = "HRU_Intel_ImagePath";
                displayName = "Zdjecie rozpoznania / mapka (opcjonalnie)";
                tooltip = "Sciezka do pliku .jpg/.paa z folderu misji (np. pics\obj1.jpg) lub moda.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class CreateMarker: Checkbox {
                property = "HRU_Intel_CreateMarker";
                displayName = "Utworz taktyczny marker celu na mapie";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Dodaje cel / raport wywiadowczy (opcjonalnie ze zdjeciem rozpoznania i powiekszeniem!) do panelu Objectives / Intel na mapie [M].";
        };
    };

    // Modul 3DEN: Ekran Taktyczny / Podglad Drona LIVE (PiP) lub Pokaz Zdjec na monitorach, laptopach i billboardach!
    class HRU_Module_TacticalScreen: Module_F {
        scope = 2;
        displayName = "HRU: Ekran Taktyczny / Podglad Drona LIVE";
        icon = "\a3\Modules_F_Curator\Data\iconCamera_ca.paa";
        category = "HRU_Modules";
        function = "HRU_intel_fnc_moduleInitScreen";
        functionPriority = 2;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class ScreenTitle: Edit {
                property = "HRU_Screen_Title";
                displayName = "Naglowek ekranu / transmisji";
                typeName = "STRING";
                defaultValue = """HRU TOC // LIVE ISR FEED""";
            };
            class ScreenMode: Combo {
                property = "HRU_Screen_Mode";
                displayName = "Tryb wyswietlania";
                typeName = "STRING";
                defaultValue = """CAMERA_LIVE""";
                class Values {
                    class CamLive   { name = "Kamera / Dron LIVE (PiP)"; value = "CAMERA_LIVE"; };
                    class Slideshow { name = "Pokaz zdjec rozpoznania (Slideshow)"; value = "SLIDESHOW"; };
                };
            };
            class VisionMode: Combo {
                property = "HRU_Screen_Vision";
                displayName = "Domyslny tryb wizji (dla Kamery LIVE)";
                typeName = "NUMBER";
                defaultValue = "2";
                class Values {
                    class Normal { name = "Dzien (Normal)"; value = 0; };
                    class NVG    { name = "Noktowizja (NVG)"; value = 1; };
                    class TiW    { name = "Termowizja (White Hot)"; value = 2; };
                    class TiB    { name = "Termowizja (Black Hot)"; value = 7; };
                };
            };
            class CameraAltitude: Edit {
                property = "HRU_Screen_Alt";
                displayName = "Wysokosc orbity wirtualnego drona (metry)";
                tooltip = "Uzywane gdy nie zsynchronizowano fizycznego drona UAV — kamera wirtualna krazy nad punktem modulu lub celem.";
                typeName = "NUMBER";
                defaultValue = "140";
            };
            class ImageList: Edit {
                property = "HRU_Screen_Images";
                displayName = "Lista zdjec po przecinku (dla trybu Slideshow)";
                tooltip = "Np. pics\briefing_1.jpg, pics\obj_a.jpg (z folderu misji lub moda).";
                typeName = "STRING";
                defaultValue = """""";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Zsynchronizuj (Sync To) z monitorem, laptopem lub billboardem w bazie (oraz opcjonalnie z dronem UAV lub celem). Wyswietla zywy podglad PiP z drona/kamery lub zdjecia rozpoznania + pelnoekranowy podglad przez ACE.";
        };
    };

    // Modul Zeusa (Curator) pozwalajacy w locie wysylac wpisy Intel + Dispatch Journal
    class HRU_Module_ZeusAddIntel: Module_F {
        scope = 1;
        scopeCurator = 2;
        displayName = "HRU: Wyslij Intel / Dispatch";
        icon = "\a3\Modules_F_Curator\Data\iconIntel_ca.paa";
        category = "HRU_Modules";
        function = "HRU_intel_fnc_moduleZeusIntel";
        isGlobal = 1;
        isTriggerActivated = 0;
        curatorCanAttach = 1;
    };
};

class CfgFunctions {
    class HRU_intel {
        tag = "HRU_intel";
        class Intel {
            file = "\hru_intel\functions";
            class initPost { postInit = 1; };
            class initMapOverlay {};
            class toggleMapDrawer {};
            class renderDrawerContent {};
            class addIntelEntry {};
            class addDispatchLog {};
            class moduleInitIntel {};
            class moduleInitScreen {};
            class initScreenClient {};
            class openScreenViewer {};
            class moduleZeusIntel {};
            class submitZeusIntel {};
        };
    };
};
