// Dialog Ekranu Spawna 3D (IDD 84100) - odwzorowanie 1:1 ukladu z Clandestine 2 + Pojazd druzyny

class HRU_StagingDialog {
    idd = 84100;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HRU_StagingDisplay', _this select 0]; (_this select 0) displayAddEventHandler ['KeyDown', { params ['_d','_k']; if (_k in [30, 203]) exitWith { if ((missionNamespace getVariable ['HRU_Staging_CamMode', 'LINEUP']) == 'VEHICLES') then { missionNamespace setVariable ['HRU_Staging_VehIdx', ((missionNamespace getVariable ['HRU_Staging_VehIdx', 0]) - 1) max 0]; } else { missionNamespace setVariable ['HRU_Staging_StartSlot', ((missionNamespace getVariable ['HRU_Staging_StartSlot', 0]) - 1) max 0]; }; playSound 'Click'; [true] spawn HRU_staging_fnc_refreshStagingUI; true }; if (_k in [32, 205]) exitWith { if ((missionNamespace getVariable ['HRU_Staging_CamMode', 'LINEUP']) == 'VEHICLES') then { missionNamespace setVariable ['HRU_Staging_VehIdx', (missionNamespace getVariable ['HRU_Staging_VehIdx', 0]) + 1]; } else { missionNamespace setVariable ['HRU_Staging_StartSlot', (missionNamespace getVariable ['HRU_Staging_StartSlot', 0]) + 1]; }; playSound 'Click'; [true] spawn HRU_staging_fnc_refreshStagingUI; true }; false }]; [] spawn HRU_staging_fnc_refreshStagingUI;";
    onUnload = "uiNamespace setVariable ['HRU_StagingDisplay', displayNull]; call HRU_staging_fnc_onStagingClosed;";

    class controlsBackground {
        // Gorny pasek MISSION PACKAGE + Pojazdy Druzyny
        class TopPackageBg: HRU_RscPanel {
            idc = 84101;
            x = "0.30 * safezoneW + safezoneX";
            y = "0.025 * safezoneH + safezoneY";
            w = "0.46 * safezoneW";
            h = "0.058 * safezoneH";
            colorBackground[] = {0.05, 0.07, 0.08, 0.88};
        };

        // Lewy glowny panel wyboru roli (Select loadout)
        class LeftPanelBg: HRU_RscPanel {
            idc = -1;
            x = "0.022 * safezoneW + safezoneX";
            y = "0.175 * safezoneH + safezoneY";
            w = "0.245 * safezoneW";
            h = "0.635 * safezoneH";
            colorBackground[] = HRU_COL_BG_DARK;
        };

        class LeftPanelTopAccent: HRU_RscAccentLine {
            idc = -1;
            x = "0.022 * safezoneW + safezoneX";
            y = "0.175 * safezoneH + safezoneY";
            w = "0.245 * safezoneW";
            h = "0.003 * safezoneH";
        };
    };

    class controls {
        // Tresc gornego paska MISSION PACKAGE + Pojazd druzyny
        class TopPackageText: HRU_RscStructured {
            idc = 84102;
            x = "0.305 * safezoneW + safezoneX";
            y = "0.030 * safezoneH + safezoneY";
            w = "0.45 * safezoneW";
            h = "0.050 * safezoneH";
            text = "";
        };

        // Naglowki lewego panelu
        class HeaderSub: HRU_RscLabelMuted {
            idc = 84103;
            text = "HRU / STAGING";
            x = "0.036 * safezoneW + safezoneX";
            y = "0.195 * safezoneH + safezoneY";
            w = "0.215 * safezoneW";
            h = "0.022 * safezoneH";
        };

        class HeaderMain: HRU_RscLabel {
            idc = -1;
            text = "Wybierz wyposazenie";
            font = "PuristaSemiBold";
            sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1.35)";
            x = "0.035 * safezoneW + safezoneX";
            y = "0.218 * safezoneH + safezoneY";
            w = "0.215 * safezoneW";
            h = "0.038 * safezoneH";
        };

        class ReadyCounterText: HRU_RscLabelMuted {
            idc = 84104;
            text = "0 / 1 gotowych | Wybierz zestaw";
            x = "0.036 * safezoneW + safezoneX";
            y = "0.268 * safezoneH + safezoneY";
            w = "0.215 * safezoneW";
            h = "0.024 * safezoneH";
        };

        // Kontener przewijany na liste rol (LIMITED ROLES + UNLIMITED ROLES generowane dynamicznie)
        class RolesGroup: RscControlsGroup {
            idc = 84110;
            x = "0.035 * safezoneW + safezoneX";
            y = "0.302 * safezoneH + safezoneY";
            w = "0.220 * safezoneW";
            h = "0.312 * safezoneH";
            class Controls {};
        };

        // Przycisk oznaczenia wlasnej GOTOWOSCI (ptaszek ✓) — niezalezny od wyjscia z ekranu!
        class BtnReadyToggle: HRU_RscButtonDark {
            idc = 84119;
            text = "☐ Oznacz gotowość (Ready)";
            x = "0.036 * safezoneW + safezoneX";
            y = "0.622 * safezoneH + safezoneY";
            w = "0.217 * safezoneW";
            h = "0.038 * safezoneH";
            onButtonClick = "call HRU_staging_fnc_toggleReadyStatus;";
        };

        // Glowny przycisk WEJDZ DO GRY (kazdy operator moze wyjsc ze Stagingu i poruszac sie bez czekania na reszte!)
        class BtnDeploy: HRU_RscButtonTeal {
            idc = 84120;
            text = "Wejdź do gry (Poruszaj się)";
            sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1.00)";
            x = "0.036 * safezoneW + safezoneX";
            y = "0.666 * safezoneH + safezoneY";
            w = "0.217 * safezoneW";
            h = "0.044 * safezoneH";
            onButtonClick = "call HRU_staging_fnc_onDeployClicked;";
        };

        // Przycisk pakietu specjalnego druzyny (Team Gadget)
        class BtnTeamGadget: HRU_RscButtonDark {
            idc = 84121;
            text = "Pobierz pakiet specjalny drużyny";
            x = "0.036 * safezoneW + safezoneX";
            y = "0.716 * safezoneH + safezoneY";
            w = "0.217 * safezoneW";
            h = "0.034 * safezoneH";
            onButtonClick = "call HRU_staging_fnc_toggleTeamGadget;";
        };

        // Opcjonalny przycisk ACE Arsenal (kontrolowany przez CBA Setting HRU_staging_allowArsenal)
        class BtnArsenal: HRU_RscButtonDark {
            idc = 84122;
            text = "Dostosuj w ACE Arsenal";
            x = "0.036 * safezoneW + safezoneX";
            y = "0.756 * safezoneH + safezoneY";
            w = "0.217 * safezoneW";
            h = "0.034 * safezoneH";
            onButtonClick = "call HRU_staging_fnc_openArsenalFromStaging;";
        };

        // Kontener na dynamiczne tabliczki imienne nad postaciami i dolne karty broni (5-8 slotow)
        class OverlayCardsGroup: RscControlsGroupNoScrollbars {
            idc = 84130;
            x = "0.28 * safezoneW + safezoneX";
            y = "0.10 * safezoneH + safezoneY";
            w = "0.71 * safezoneW";
            h = "0.86 * safezoneH";
            class Controls {};
        };
    };
};
