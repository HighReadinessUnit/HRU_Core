// Plik wygenerowany automatycznie z orbat_config.json (tools\generate_orbat.py)
// Aby zmienic strukture druzyn lub czlonkow, edytuj orbat_config.json i uruchom update_orbat.bat!

class CfgORBAT {
    class HRU_ORBAT {
        class HRUSTAFF {
            id = 1;
            idType = 0;
            side = "West";
            size = "Regiment";
            type = "HQ";
            insignia = "\hru_main\data\logo_hru_ca.paa";
            colorInsignia[] = {0.714, 0.6, 0.443, 1};
            commander = "ShadOw";
            commanderRank = "Colonel";
            text = "HRUSTAFF — Sztab Główny High Readiness Unit";
            textShort = "HRUSTAFF";
            description = "Sztab Główny / Dowódca Grupy<br/>Najwyższe dowództwo grupy milsim High Readiness Unit. Odpowiada za kierunek rozwoju jednostki, kampanie oraz strategię operacyjną.";
            class HRUCOM {
                id = 1;
                idType = 0;
                side = "West";
                size = "Battalion";
                type = "HQ";
                insignia = "\hru_main\data\logo_hru_ca.paa";
                commander = "Dowódca Operacyjny";
                commanderRank = "Major";
                text = "HRUCOM — Administracja i Dowództwo Operacyjne";
                textShort = "HRUCOM";
                description = "Administracja HRU / Koordynacja Operacji<br/>Administracja grupy i koordynacja pionów bojowych High Readiness Unit (Piechota, Pancerne/Zmech, Lotnictwo).";
                class InfantryCmd {
                    id = 1;
                    idType = 0;
                    side = "West";
                    size = "Company";
                    type = "Infantry";
                    insignia = "\hru_main\data\logo_hru_ca.paa";
                    commander = "Dowódca Piechoty";
                    commanderRank = "Captain";
                    text = "Dowództwo Piechoty";
                    textShort = "INF CMD";
                    description = "Dowódca Pionu Piechoty<br/>Pion piechoty lekkiej i szturmowej HRU (drużyny Viper oraz Reaper).";
                    class Viper {
                        id = 1;
                        idType = 0;
                        side = "West";
                        size = "Squad";
                        type = "Infantry";
                        insignia = "\hru_main\data\logo_hru_ca.paa";
                        commander = "Viper-1";
                        commanderRank = "Sergeant";
                        text = "Viper — 1. Drużyna Piechoty";
                        textShort = "VIPER";
                        description = "Dowódca Drużyny (SL)<br/>1. Drużyna Piechoty Szturmowej HRU.";
                        class Viper_M1 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "FireTeam";
                            type = "Infantry";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Operator #1";
                            commanderRank = "Corporal";
                            text = "Viper 1-1 — Operator";
                            textShort = "VIPER 1-1";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Z-ca Dowódcy / Team Leader<br/>Członek aktywny 1. Drużyny Piechoty Viper.";
                        };
                        class Viper_M2 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "FireTeam";
                            type = "Infantry";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Operator #2";
                            commanderRank = "Private";
                            text = "Viper 1-2 — Operator";
                            textShort = "VIPER 1-2";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Operator / Rekrut<br/>Członek 1. Drużyny Piechoty Viper.";
                        };
                    };
                    class Reaper {
                        id = 1;
                        idType = 0;
                        side = "West";
                        size = "Squad";
                        type = "Recon";
                        insignia = "\hru_main\data\logo_hru_ca.paa";
                        commander = "Reaper-1";
                        commanderRank = "Sergeant";
                        text = "Reaper — 2. Drużyna Piechoty";
                        textShort = "REAPER";
                        description = "Dowódca Drużyny (SL)<br/>2. Drużyna Piechoty i Rozpoznania HRU.";
                        class Reaper_M1 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "FireTeam";
                            type = "Recon";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Operator #3";
                            commanderRank = "Corporal";
                            text = "Reaper 2-1 — Operator";
                            textShort = "REAPER 2-1";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Z-ca Dowódcy / Zwiad<br/>Członek aktywny 2. Drużyny Piechoty Reaper.";
                        };
                        class Reaper_M2 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "FireTeam";
                            type = "Recon";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Operator #4";
                            commanderRank = "Private";
                            text = "Reaper 2-2 — Operator";
                            textShort = "REAPER 2-2";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Operator / Rekrut<br/>Członek 2. Drużyny Piechoty Reaper.";
                        };
                    };
                };
                class ArmorCmd {
                    id = 1;
                    idType = 0;
                    side = "West";
                    size = "Company";
                    type = "Armored";
                    insignia = "\hru_main\data\logo_hru_ca.paa";
                    commander = "Dowódca Pancerne";
                    commanderRank = "Captain";
                    text = "Dowództwo Pancerne / Zmech";
                    textShort = "ARMOR CMD";
                    description = "Dowódca Pionu Pancerno-Zmech<br/>Pion wsparcia pancernego, zmechanizowanego i ciężkiej logistyki pola walki.";
                    class Wolverine {
                        id = 1;
                        idType = 0;
                        side = "West";
                        size = "Platoon";
                        type = "MechanizedInfantry";
                        insignia = "\hru_main\data\logo_hru_ca.paa";
                        commander = "Wolverine-1";
                        commanderRank = "Sergeant";
                        text = "Wolverine — Drużyna Pancerna / Zmech";
                        textShort = "WOLVERINE";
                        description = "Dowódca Wozu / Drużyny<br/>Załogi czołgów podstawowych, BWP i wozów wsparcia ogniowego.";
                        class Wolverine_M1 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "Section";
                            type = "Armored";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Załogant #1";
                            commanderRank = "Corporal";
                            text = "Wolverine-1 (Załoga MBT/BWP)";
                            textShort = "WOLV-1";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Działonowy / Kierowca<br/>Załoga wozu bojowego Wolverine.";
                        };
                        class Wolverine_M2 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "Section";
                            type = "Support";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Załogant #2";
                            commanderRank = "Private";
                            text = "Wolverine-2 (Logistyka)";
                            textShort = "WOLV-2";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Inżynier / Logistyk<br/>Wsparcie techniczne, amunicja i paliwo.";
                        };
                    };
                };
                class AviationCmd {
                    id = 1;
                    idType = 0;
                    side = "West";
                    size = "Squadron";
                    type = "Helicopter";
                    insignia = "\hru_main\data\logo_hru_ca.paa";
                    commander = "Dowódca Lotnictwa";
                    commanderRank = "Captain";
                    text = "Dowództwo Lotnictwa";
                    textShort = "AIR CMD";
                    description = "Dowódca Pionu Lotniczego<br/>Pion lotniczy HRU: transport taktyczny, MEDEVAC, CAS i rozpoznanie powietrzne.";
                    class Falcon {
                        id = 1;
                        idType = 0;
                        side = "West";
                        size = "Section";
                        type = "Helicopter";
                        insignia = "\hru_main\data\logo_hru_ca.paa";
                        commander = "Falcon-1";
                        commanderRank = "Lieutenant";
                        text = "Falcon — Skrzydło Lotnicze";
                        textShort = "FALCON";
                        description = "Pilot Dowódca<br/>Śmigłowce transportowe (UH-60 / MH-6), bojowe (AH-6 / AH-64) oraz bliskie wsparcie CAS.";
                        class Falcon_M1 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "FireTeam";
                            type = "Helicopter";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Pilot #1";
                            commanderRank = "Lieutenant";
                            text = "Falcon-1 (Transport / MEDEVAC)";
                            textShort = "FALCON-1";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Pilot Transportowy<br/>Transport drużyn, desant i MEDEVAC.";
                        };
                        class Falcon_M2 {
                            id = 1;
                            idType = 0;
                            side = "West";
                            size = "FireTeam";
                            type = "Fighter";
                            insignia = "\hru_main\data\logo_hru_ca.paa";
                            commander = "Pilot #2";
                            commanderRank = "Sergeant";
                            text = "Falcon-2 (Wsparcie CAS)";
                            textShort = "FALCON-2";
                            description = "<img size='0.90' image='\a3\ui_f\data\map\markers\flags\Poland_ca.paa'/> PL — Pilot CAS / Strzelec<br/>Bliskie wsparcie lotnicze i rozpoznanie.";
                        };
                    };
                };
            };
        };
    };
};
