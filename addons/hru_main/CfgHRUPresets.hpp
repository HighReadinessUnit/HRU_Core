/*
    Domyslna baza presetow ORBAT i rol HRU (100% kompatybilna z podstawowa wersja Arma 3 bez blokad Apex/Marksmen DLC
    oraz gotowa pod przyszly JSON ze strony WWW grupy).
*/

class CfgHRUPresets {
    missionPackageTitle = "PAKIET OPERACYJNY HRU // ZWIAD DALEKIEGO ZASIEGU";
    missionPackagePerks[] = {
        {"Nasluch Radiowy", "Dostep do przechwytywanych meldunkow w zakladce Dispatch journal."},
        {"Cichy Przerzut", "Przydzielony pojazd taktyczny z zapasem amunicji i pakietow medycznych ACE3."},
        {"Lacznosc Taktyczna", "Automatyczna konfiguracja sieci SR/LR w TFAR po desancie."}
    };
    teamGadgetTitle = "Wyposazenie specjalne druzyny: Zestaw wylomowy + Ladunki";
    teamGadgetTooltip = "Jeden operator w druzynie (poza Operatorem UAV) moze pobrac dodatkowy pakiet specjalny druzyny.";

    class DefaultSquads {
        class Alpha_1 {
            callsign = "ALPHA 1-1";
            vehicleClass = "B_MRAP_01_F";
            vehicleSkin = "";
            srFreq = "60.0";
            lrFreq = "50.0";
            vehicleCargo[] = {
                {"30Rnd_65x39_caseless_black_mag", 20},
                {"100Rnd_65x39_caseless_black_mag", 6},
                {"HandGrenade", 10},
                {"SmokeShell", 12},
                {"SmokeShellGreen", 6},
                {"Toolkit", 1}
            };
        };
    };

    class Roles {
        // --- ROLE LIMITOWANE (LIMITED ROLES jak na zdj. 3) ---
        class Medic {
            displayName = "Medyk Polowy";
            category = "LIMITED";
            maxCount = 1;
            aceMedic = 2;
            aceEngineer = 0;
            canTakeTeamGadget = 1;
            loadout[] = {
                {"arifle_MX_Black_F","muzzle_snds_H","acc_pointer_IR","optic_Holosight_blk_F",{"30Rnd_65x39_caseless_black_mag",30},{},""},
                {},
                {"hgun_P07_F","muzzle_snds_L","","",{"16Rnd_9x21_Mag",16},{},""},
                {"U_B_CombatUniform_mcam",{{"FirstAidKit",4},{"16Rnd_9x21_Mag",2,16},{"SmokeShell",2,1}}},
                {"V_PlateCarrier2_rgr",{{"30Rnd_65x39_caseless_black_mag",8,30},{"SmokeShellGreen",2,1},{"HandGrenade",2,1}}},
                {"B_Kitbag_rgr",{{"FirstAidKit",10},{"SmokeShell",4,1}}},
                "H_HelmetB_light_black",
                "G_Tactical_Clear",
                {"Binocular","","","",{},{},""},
                {"ItemMap","ItemGPS","ItemRadio","ItemCompass","ItemWatch","NVGoggles_OPFOR"}
            };
        };

        class UAV_Operator {
            displayName = "Operator UAV";
            category = "LIMITED";
            maxCount = 1;
            aceMedic = 0;
            aceEngineer = 1;
            canTakeTeamGadget = 0;
            loadout[] = {
                {"arifle_MXC_Black_F","muzzle_snds_H","acc_pointer_IR","optic_Arco_blk_F",{"30Rnd_65x39_caseless_black_mag",30},{},""},
                {},
                {"hgun_P07_F","muzzle_snds_L","","",{"16Rnd_9x21_Mag",16},{},""},
                {"U_B_CombatUniform_mcam_vest",{{"FirstAidKit",2},{"16Rnd_9x21_Mag",2,16}}},
                {"V_PlateCarrier1_rgr",{{"30Rnd_65x39_caseless_black_mag",8,30},{"HandGrenade",2,1},{"SmokeShell",2,1}}},
                {"B_UAV_01_backpack_F",{}},
                "H_Booniehat_khk_hs",
                "G_Bandanna_blk",
                {"Laserdesignator","","","",{"Laserbatteries",1},{},""},
                {"ItemMap","B_UavTerminal","ItemRadio","ItemCompass","ItemWatch","NVGoggles_OPFOR"}
            };
        };

        // --- ROLE NIELIMITOWANE (UNLIMITED ROLES jak na zdj. 3) ---
        class Leader {
            displayName = "Dowodca Druzyny (TL)";
            category = "UNLIMITED";
            maxCount = -1;
            aceMedic = 0;
            aceEngineer = 0;
            canTakeTeamGadget = 1;
            loadout[] = {
                {"arifle_MX_GL_Black_F","muzzle_snds_H","acc_pointer_IR","optic_Hamr",{"30Rnd_65x39_caseless_black_mag",30},{"1Rnd_HE_Grenade_shell",1},""},
                {},
                {"hgun_P07_F","muzzle_snds_L","","",{"16Rnd_9x21_Mag",16},{},""},
                {"U_B_CombatUniform_mcam",{{"FirstAidKit",2},{"16Rnd_9x21_Mag",2,16}}},
                {"V_PlateCarrier2_rgr",{{"30Rnd_65x39_caseless_black_mag",7,30},{"1Rnd_HE_Grenade_shell",6,1},{"HandGrenade",2,1},{"SmokeShellGreen",2,1}}},
                {"B_AssaultPack_rgr",{{"1Rnd_SmokeRed_Grenade_shell",4,1},{"SmokeShell",2,1}}},
                "H_HelmetSpecB_blk",
                "G_Balaclava_blk",
                {"Rangefinder","","","",{},{},""},
                {"ItemMap","ItemGPS","ItemRadio","ItemCompass","ItemWatch","NVGoggles_INDEP"}
            };
        };

        class Autorifleman {
            displayName = "Strzelec RKM (AR)";
            category = "UNLIMITED";
            maxCount = -1;
            aceMedic = 0;
            aceEngineer = 0;
            canTakeTeamGadget = 1;
            loadout[] = {
                {"arifle_MX_SW_Black_F","muzzle_snds_H","acc_pointer_IR","optic_Holosight_blk_F",{"100Rnd_65x39_caseless_black_mag",100},{},"bipod_01_F_blk"},
                {},
                {"hgun_P07_F","muzzle_snds_L","","",{"16Rnd_9x21_Mag",16},{},""},
                {"U_B_CombatUniform_mcam_vest",{{"FirstAidKit",2},{"16Rnd_9x21_Mag",2,16}}},
                {"V_PlateCarrier2_rgr",{{"100Rnd_65x39_caseless_black_mag",4,100},{"HandGrenade",2,1},{"SmokeShell",2,1}}},
                {"B_Kitbag_rgr",{{"100Rnd_65x39_caseless_black_mag",3,100}}},
                "H_HelmetSpecB_snakeskin",
                "G_Balaclava_blk",
                {"Binocular","","","",{},{},""},
                {"ItemMap","ItemGPS","ItemRadio","ItemCompass","ItemWatch","NVGoggles_INDEP"}
            };
        };

        class Sniper {
            displayName = "Strzelec Wyborowy (DMR)";
            category = "UNLIMITED";
            maxCount = -1;
            aceMedic = 0;
            aceEngineer = 0;
            canTakeTeamGadget = 1;
            loadout[] = {
                {"arifle_MXM_Black_F","muzzle_snds_H","acc_pointer_IR","optic_SOS",{"30Rnd_65x39_caseless_black_mag",30},{},"bipod_01_F_blk"},
                {},
                {"hgun_P07_F","muzzle_snds_L","","",{"16Rnd_9x21_Mag",16},{},""},
                {"U_B_FullGhillie_sard",{{"FirstAidKit",2},{"16Rnd_9x21_Mag",2,16}}},
                {"V_PlateCarrier1_rgr",{{"30Rnd_65x39_caseless_black_mag",7,30},{"HandGrenade",2,1},{"SmokeShell",2,1}}},
                {"B_AssaultPack_rgr",{{"30Rnd_65x39_caseless_black_mag",4,30},{"ClaymoreDirectionalMine_Remote_Mag",1,1}}},
                "H_Booniehat_oli",
                "G_Balaclava_oli",
                {"Rangefinder","","","",{},{},""},
                {"ItemMap","ItemGPS","ItemRadio","ItemCompass","ItemWatch","NVGoggles_INDEP"}
            };
        };

        class Scout {
            displayName = "Zwiadowca / Saper";
            category = "UNLIMITED";
            maxCount = -1;
            aceMedic = 0;
            aceEngineer = 2;
            canTakeTeamGadget = 1;
            loadout[] = {
                {"arifle_MX_Black_F","muzzle_snds_H","acc_pointer_IR","optic_MRCO",{"30Rnd_65x39_caseless_black_mag",30},{},""},
                {"launch_NLAW_F","","","",{},{},""},
                {"hgun_P07_F","muzzle_snds_L","","",{"16Rnd_9x21_Mag",16},{},""},
                {"U_B_CombatUniform_mcam",{{"FirstAidKit",2},{"16Rnd_9x21_Mag",2,16}}},
                {"V_PlateCarrier2_rgr",{{"30Rnd_65x39_caseless_black_mag",8,30},{"HandGrenade",3,1},{"SmokeShell",2,1}}},
                {"B_AssaultPack_blk",{{"DemoCharge_Remote_Mag",2,1},{"MineDetector",1}}},
                "H_HelmetB_camo",
                "G_Bandanna_oli",
                {"Binocular","","","",{},{},""},
                {"ItemMap","ItemGPS","ItemRadio","ItemCompass","ItemWatch","NVGoggles_INDEP"}
            };
        };
    };
};
