#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_safestart {
        name = "HRU Core - SafeStart, Ready Check & Modular 3DEN Cinematic Intro";
        author = "HRU Team";
        units[] = {
            "HRU_Module_SafeStart",
            "HRU_Module_IntroShot",
            "HRU_Module_IntroMapMove",
            "HRU_Module_IntroFrontline"
        };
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
        fadeout = 1.8;
        duration = 60;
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
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    // 1. MODUL SAFESTART (z obsluga strefy ZoneRadius oraz blokady AI z 3DEN i Zeusa!)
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
            class ZoneRadius: Edit {
                property = "HRU_SafeStart_ZoneRadius";
                displayName = "Promien strefy SafeStart w metrach (0 = cala mapa)";
                tooltip = "Ustaw np. 150 aby blokada dotyczyla tylko bazy (poza strefa moga trwac animacje/scenki Intro). 0 = cala mapa.";
                typeName = "NUMBER";
                defaultValue = "0";
            };
            class FreezeAI: Checkbox {
                property = "HRU_SafeStart_FreezeAI";
                displayName = "Blokuj walke i obrazenia botow AI (3DEN + Zeus)";
                tooltip = "Uniemozliwia botom strzelanie i ginięcie w strefie SafeStart (obejmuje rowniez boty zespawnowane przez Zeusa).";
                typeName = "BOOL";
                defaultValue = "true";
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
            description = "Wlacza blokade uzbrojenia SafeStart dla graczy i AI (3DEN + Zeus), opcjonalna strefe SafeStart (ZoneRadius), Ready Check oraz Cinematic Intro.";
        };
    };

    // 2. MODUL UJECIA FILMOWEGO INTRO (bez skryptowania!)
    class HRU_Module_IntroShot: Module_F {
        scope = 2;
        displayName = "HRU: Intro — Ujecie Kamery / Mapa Taktyczna";
        icon = "\a3\Modules_F_Curator\Data\iconCamera_ca.paa";
        category = "HRU_Modules";
        function = "HRU_safestart_fnc_moduleInitIntroShot";
        functionPriority = 2;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class ShotOrder: Edit {
                property = "HRU_IntroShot_Order";
                displayName = "Kolejnosc ujecia (1, 2, 3...)";
                typeName = "NUMBER";
                defaultValue = "1";
            };
            class ShotType: Combo {
                property = "HRU_IntroShot_Type";
                displayName = "Typ ujecia";
                typeName = "STRING";
                defaultValue = """CAMERA_PAN""";
                class Values {
                    class Pan    { name = "Przelot kamery (Pan + Zoom)"; value = "CAMERA_PAN"; };
                    class Orbit  { name = "Oblot 360 wokol celu (Orbit)"; value = "CAMERA_ORBIT"; };
                    class Static { name = "Statyczne ujecie kinowe (Zoom)"; value = "CAMERA_STATIC"; };
                    class Map    { name = "Animowana Mapa Taktyczna (Znaczniki frontu)"; value = "MAP_OVERVIEW"; };
                };
            };
            class DurationSec: Edit {
                property = "HRU_IntroShot_Duration";
                displayName = "Czas trwania ujecia (sekundy)";
                typeName = "NUMBER";
                defaultValue = "7";
            };
            class CameraHeight: Edit {
                property = "HRU_IntroShot_Height";
                displayName = "Wysokosc kamery nad ziemia (m)";
                typeName = "NUMBER";
                defaultValue = "12";
            };
            class TitleText: Edit {
                property = "HRU_IntroShot_Title";
                displayName = "Duzy napis kinowy (opcjonalnie)";
                typeName = "STRING";
                defaultValue = """""";
            };
            class SubtitleText: Edit {
                property = "HRU_IntroShot_Subtitle";
                displayName = "Podtytul / Data / Sektor (opcjonalnie)";
                typeName = "STRING";
                defaultValue = """""";
            };
            class VisionMode: Combo {
                property = "HRU_IntroShot_Vision";
                displayName = "Tryb obrazu kamery";
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class Normal { name = "Normalny (Dzien)"; value = 0; };
                    class NVG    { name = "Noktowizja (NVG)"; value = 1; };
                    class FLIR   { name = "Termowizja (FLIR)"; value = 2; };
                };
            };
            class MusicTrack: Edit {
                property = "HRU_IntroShot_Music";
                displayName = "Muzyka z CfgMusic (np. LeadTrack01_F)";
                typeName = "STRING";
                defaultValue = """""";
            };
            class AutoTrigger: Combo {
                property = "HRU_IntroShot_Trigger";
                displayName = "Kiedy uruchomic sekwencje Intro";
                typeName = "STRING";
                defaultValue = """ON_SAFESTART_END""";
                class Values {
                    class OnEnd   { name = "Po zakonczeniu SafeStartu (lub na starcie)"; value = "ON_SAFESTART_END"; };
                    class OnStart { name = "Od razu na starcie misji"; value = "ON_MISSION_START"; };
                    class Manual  { name = "Tylko recznie (Zeus / HRUSTAFF)"; value = "MANUAL_ONLY"; };
                };
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Tworzy ujecie filmowego Intro bez pisania skryptow! Postaw 1..N modulow (ShotOrder 1, 2, 3...), opcjonalnie zsynchronizuj (F5) obiekt celu/oddzialu. Dla ujecia 'Animowana Mapa Taktyczna' dodaj moduly HRU: Intro — Ruch Znacznika na Mapie.";
        };
    };

    // 3. MODUL ANIMOWANEGO ZNACZNIKA FRONTU / NATARCIA NA MAPIE TAKTYCZNEJ
    class HRU_Module_IntroMapMove: Module_F {
        scope = 2;
        displayName = "HRU: Intro — Ruch Znacznika na Mapie";
        icon = "\a3\ui_f\data\map\markers\military\arrow2_CA.paa";
        category = "HRU_Modules";
        function = "HRU_safestart_fnc_moduleInitMapMove";
        functionPriority = 2;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class MarkerText: Edit {
                property = "HRU_MapMove_Text";
                displayName = "Etykieta znacznika (np. VIPER 1-1 / FRONT)";
                typeName = "STRING";
                defaultValue = """VIPER 1-1""";
            };
            class MarkerIcon: Combo {
                property = "HRU_MapMove_Icon";
                displayName = "Ikona jednostki NATO APP-6";
                typeName = "STRING";
                defaultValue = """b_inf""";
                class Values {
                    class BInf   { name = "NATO: Piechota"; value = "b_inf"; };
                    class BMech  { name = "NATO: Piechota Zmechanizowana"; value = "b_mech_inf"; };
                    class BMot   { name = "NATO: Piechota Zmotoryzowana"; value = "b_motor_inf"; };
                    class BArm   { name = "NATO: Pancerne (MBT)"; value = "b_armor"; };
                    class BRec   { name = "NATO: Rozpoznanie (Recon)"; value = "b_recon"; };
                    class BArt   { name = "NATO: Artyleria"; value = "b_art"; };
                    class BAir   { name = "NATO: Lotnictwo / Smiglowce"; value = "b_air"; };
                    class BPln   { name = "NATO: Samoloty CAS"; value = "b_plane"; };
                    class BHQ    { name = "NATO: Sztab / HQ"; value = "b_hq"; };
                    class BSup   { name = "NATO: Logistyka / Wsparcie"; value = "b_support"; };
                    class BMed   { name = "NATO: Medyczna / MEDEVAC"; value = "b_med"; };
                    class OInf   { name = "OPFOR: Piechota"; value = "o_inf"; };
                    class OMech  { name = "OPFOR: Zmechanizowana"; value = "o_mech_inf"; };
                    class OArm   { name = "OPFOR: Pancerne"; value = "o_armor"; };
                    class OArt   { name = "OPFOR: Artyleria"; value = "o_art"; };
                    class OAir   { name = "OPFOR: Lotnictwo"; value = "o_air"; };
                    class OHQ    { name = "OPFOR: Sztab / HQ"; value = "o_hq"; };
                    class NInf   { name = "INDEP: Piechota"; value = "n_inf"; };
                    class NArm   { name = "INDEP: Pancerne"; value = "n_armor"; };
                    class None   { name = "Brak (tylko symbol taktyczny NATO)"; value = ""; };
                };
            };
            class TacticalSymbol: Combo {
                property = "HRU_MapMove_TacSym";
                displayName = "Symbol taktyczny NATO (Mission Verb)";
                tooltip = "Rysuje wektorowy symbol operacyjny NATO APP-6 wzdloz trasy / na pozycji modulu.";
                typeName = "STRING";
                defaultValue = """AXIS_ATTACK""";
                class Values {
                    class Axis   { name = "Axis of Advance (Os natarcia NATO)"; value = "AXIS_ATTACK"; };
                    class Catk   { name = "Counter-Attack (CATK — kontratak)"; value = "COUNTER_ATTACK"; };
                    class Abf    { name = "Attack by Fire (Wsparcie ogniowe)"; value = "ATTACK_BY_FIRE"; };
                    class Clear  { name = "Clear (Oczyszczenie sektora — 3 strzalki)"; value = "CLEAR"; };
                    class Block  { name = "Block (Blokada odcinka — T)"; value = "BLOCK"; };
                    class Fix    { name = "Fix (Wiazanie przeciwnika — zygzak)"; value = "FIX"; };
                    class Dest   { name = "Destroy (Zniszczenie celu — X)"; value = "DESTROY"; };
                    class Sec    { name = "Secure (Zabezpieczenie — luk)"; value = "SECURE"; };
                    class Iso    { name = "Isolate (Izolacja — pierscien z zabkami)"; value = "ISOLATE"; };
                    class Sbf    { name = "Support by Fire (Stanowisko wsparcia)"; value = "SUPPORT_BY_FIRE"; };
                    class Withd  { name = "Withdraw / Disengage (Wycofanie)"; value = "WITHDRAW"; };
                    class None   { name = "Brak symbolu (tylko ikona jednostki)"; value = "NONE"; };
                };
            };
            class MarkerColor: Combo {
                property = "HRU_MapMove_Color";
                displayName = "Kolor znacznika";
                typeName = "STRING";
                defaultValue = """ColorWEST""";
                class Values {
                    class Blue   { name = "Niebieski (NATO / BLUFOR)"; value = "ColorWEST"; };
                    class Red    { name = "Czerwony (OPFOR)"; value = "ColorEAST"; };
                    class Orange { name = "Pomaranczowy (Front / Natarcie)"; value = "ColorOrange"; };
                    class Green  { name = "Zielony (Sojusznik)"; value = "ColorGreen"; };
                    class Yellow { name = "Zolty (Cel / Uwaga)"; value = "ColorYellow"; };
                };
            };
            class MoveDistance: Edit {
                property = "HRU_MapMove_Dist";
                displayName = "Dystans przesuniecia w metrach (wg obrotu modulu!)";
                tooltip = "Obroc ten modul w 3DEN w kierunku natarcia — znacznik plynnie przesunie sie o tyle metrow podczas ujecia mapy.";
                typeName = "NUMBER";
                defaultValue = "350";
            };
            class DelaySec: Edit {
                property = "HRU_MapMove_Delay";
                displayName = "Opoznienie startu ruchu (sekundy)";
                typeName = "NUMBER";
                defaultValue = "0.5";
            };
            class MoveDuration: Edit {
                property = "HRU_MapMove_Dur";
                displayName = "Czas plynnego przesuniecia (sekundy)";
                typeName = "NUMBER";
                defaultValue = "5";
            };
            class DrawArrowTrail: Checkbox {
                property = "HRU_MapMove_Trail";
                displayName = "Rysuj linie / strzalke natarcia na mapie";
                typeName = "BOOL";
                defaultValue = "true";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Tworzy plynnie przesuwany znacznik jednostki NATO z wektorowym symbolem taktycznym APP-6 (Axis of Advance, Clear, Block, Fix, Secure, Destroy, CATK...) podczas ujecia mapy Intro.";
        };
    };

    // 4. MODUL LINII FRONTU (FLOT) — STALA LUB ANIMOWANA PODCZAS INTRO!
    class HRU_Module_IntroFrontline: Module_F {
        scope = 2;
        displayName = "HRU: Intro — Linia Frontu (FLOT)";
        icon = "\a3\ui_f\data\map\markers\military\join_CA.paa";
        category = "HRU_Modules";
        function = "HRU_safestart_fnc_moduleInitFrontline";
        functionPriority = 2;
        isGlobal = 1;
        isTriggerActivated = 0;

        class Attributes: AttributesBase {
            class FrontLabel: Edit {
                property = "HRU_FLOT_Label";
                displayName = "Etykieta linii frontu (np. FLOT / LINIA STYCZNOSCI)";
                typeName = "STRING";
                defaultValue = """LINIA FRONTU (FLOT)""";
            };
            class FrontWidth: Edit {
                property = "HRU_FLOT_Width";
                displayName = "Dlugosc odcinka linii frontu (metry)";
                typeName = "NUMBER";
                defaultValue = "700";
            };
            class MoveDistance: Edit {
                property = "HRU_FLOT_MoveDist";
                displayName = "Przesuniecie frontu w metrach (0 = staly front)";
                tooltip = "0 = stala linia frontu. Wartosc > 0 = front plynnie przesuwa sie w kierunku obrotu modulu w 3DEN!";
                typeName = "NUMBER";
                defaultValue = "0";
            };
            class DelaySec: Edit {
                property = "HRU_FLOT_Delay";
                displayName = "Opoznienie startu ruchu frontu (sekundy)";
                typeName = "NUMBER";
                defaultValue = "0.5";
            };
            class MoveDuration: Edit {
                property = "HRU_FLOT_Dur";
                displayName = "Czas przesuniecia frontu (sekundy)";
                typeName = "NUMBER";
                defaultValue = "5";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Rysuje na mapie taktycznej prawdziwa linie frontu (niebieski pas wlasny + czerwony pas wroga + zabki FLOT). Ustaw MoveDistance = 0 dla stalego frontu lub > 0 dla animowanego przesuniecia linii frontu.";
        };
    };
};

class CfgFunctions {
    class HRU_safestart {
        tag = "HRU_safestart";
        class SafeStart {
            file = "\hru_safestart\functions";
            class moduleInit {};
            class moduleInitIntroShot {};
            class moduleInitMapMove {};
            class moduleInitFrontline {};
            class initPost { postInit = 1; };
            class serverSetSafeStart {};
            class toggleSquadReady {};
            class updateBriefingCard {};
            class playCinematicIntro {};
            class playIntroSequence {};
        };
    };
};
