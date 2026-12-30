// Dialog tabletu HRUTAB (IDD 84700) zbudowany 1:1 na oryginalnej teksturze 2048x2048 cTab (credits: Riouken / cTab)

#define HRU_TAB_GRID_H  (safezoneH * 1.15)
#define HRU_TAB_GRID_W  (HRU_TAB_GRID_H * 3 / 4)
#define HRU_TAB_GRID_X  (safezoneX + (safezoneW - HRU_TAB_GRID_W) / 2 + (HRU_TAB_GRID_W * 96.5 / 2048))
#define HRU_TAB_GRID_Y  (safezoneY + (safezoneH - HRU_TAB_GRID_H) / 2)

#define HRU_PX_X(P)     QUOTE(((P) / 2048) * HRU_TAB_GRID_W + HRU_TAB_GRID_X)
#define HRU_PX_Y(P)     QUOTE(((P) / 2048) * HRU_TAB_GRID_H + HRU_TAB_GRID_Y)
#define HRU_PX_W(P)     QUOTE(((P) / 2048) * HRU_TAB_GRID_W)
#define HRU_PX_H(P)     QUOTE(((P) / 2048) * HRU_TAB_GRID_H)

class HRU_TabletDialog {
    idd = 84700;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HRU_TabletDisplay', _this select 0]; [missionNamespace getVariable ['HRU_Ctab_InitialPage', 'OPERATOR']] call HRU_ctab_fnc_switchTabPage;";
    onUnload = "uiNamespace setVariable ['HRU_TabletDisplay', displayNull];";

    class controlsBackground {
        // Tapeta ciemnej mapy taktycznej z wodnym herbem HRU dokladnie w oknie LCD tabletu cTab [257, 491, 1341, 993]
        class TabletWallpaper: RscPicture {
            idc = 84701;
            text = "\hru_ctab\data\hrutab_desktop.jpg";
            x = HRU_PX_X(257);
            y = HRU_PX_Y(491);
            w = HRU_PX_W(1341);
            h = HRU_PX_H(993);
            colorText[] = {1, 1, 1, 1};
        };
    };

    class controls {
        // Gorny pasek statusu wewnatrz ekranu tabletu
        class ScreenHeaderBg: HRU_RscPanel {
            idc = -1;
            x = HRU_PX_X(257);
            y = HRU_PX_Y(491);
            w = HRU_PX_W(1341);
            h = HRU_PX_H(52);
            colorBackground[] = {0.03, 0.05, 0.06, 0.92};
        };
        class ScreenHeaderLogo: RscPictureKeepAspect {
            idc = -1;
            text = "\hru_main\data\logo_hru_ca.paa";
            x = HRU_PX_X(268);
            y = HRU_PX_Y(495);
            w = HRU_PX_W(44);
            h = HRU_PX_H(44);
        };
        class ScreenHeaderTitle: HRU_RscLabel {
            idc = 84705;
            text = "HRUTAB // HIGH READINESS UNIT";
            font = "PuristaSemiBold";
            colorText[] = {0.714, 0.600, 0.443, 1};
            x = HRU_PX_X(322);
            y = HRU_PX_Y(497);
            w = HRU_PX_W(640);
            h = HRU_PX_H(40);
        };
        class ScreenHeaderTelemetry: HRU_RscStructured {
            idc = 84706;
            text = "";
            x = HRU_PX_X(965);
            y = HRU_PX_Y(501);
            w = HRU_PX_W(618);
            h = HRU_PX_H(36);
        };
        class ScreenHeaderAccent: HRU_RscAccentLine {
            idc = -1;
            x = HRU_PX_X(257);
            y = HRU_PX_Y(541);
            w = HRU_PX_W(1341);
            h = HRU_PX_H(3);
            colorBackground[] = {0.714, 0.600, 0.443, 0.78};
        };

        // Kontener dynamiczny na zawartosc ekranu (Strona 1: HRUTAB / Strona 2: HRUSTAFF)
        class ScreenContentGroup: RscControlsGroupNoScrollbars {
            idc = 84710;
            x = HRU_PX_X(265);
            y = HRU_PX_Y(548);
            w = HRU_PX_W(1325);
            h = HRU_PX_H(930);
            class Controls {};
        };

        // Oryginalna, bezstratna ramka tabletu cTab 2048x2048 (fotorealistyczna obudowa 1:1)
        class BezelFrame: RscPicture {
            idc = -1;
            text = "\hru_ctab\data\ctab_tablet_2048_ca.paa";
            x = QUOTE(HRU_TAB_GRID_X);
            y = QUOTE(HRU_TAB_GRID_Y);
            w = QUOTE(HRU_TAB_GRID_W);
            h = QUOTE(HRU_TAB_GRID_H);
            colorText[] = {1, 1, 1, 1};
        };

        // Niewidoczne hotspoty na fizycznych przyciskach dolnej ramki tabletu cTab (F1-F4 cTab, F5-F6 HRUTAB)
        class BezelBtnF1: HRU_RscButtonDark {
            idc = -1;
            text = "";
            tooltip = "F1: cTab — Mapa Taktyczna (BFT)";
            colorBackground[] = {0,0,0,0};
            colorBackgroundActive[] = {1,1,1,0.14};
            colorFocused[] = {0,0,0,0};
            x = HRU_PX_X(506);
            y = HRU_PX_Y(1545);
            w = HRU_PX_W(52);
            h = HRU_PX_H(52);
            onButtonClick = "['BFT'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnF2: BezelBtnF1 {
            tooltip = "F2: cTab — Drony / Bezzałogowce (UAV)";
            x = HRU_PX_X(569);
            onButtonClick = "['UAV'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnF3: BezelBtnF1 {
            tooltip = "F3: cTab — Kamery Hełmowe (Headcam)";
            x = HRU_PX_X(639);
            onButtonClick = "['HCAM'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnF4: BezelBtnF1 {
            tooltip = "F4: cTab — Wiadomości (Messaging)";
            x = HRU_PX_X(703);
            onButtonClick = "['MESSAGE'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnF5: BezelBtnF1 {
            tooltip = "F5: Narzędzia mapy cTab";
            x = HRU_PX_X(768);
            onButtonClick = "['BFT'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnF6: BezelBtnF1 {
            tooltip = "F6: Tryb mapy cTab";
            x = HRU_PX_X(833);
            onButtonClick = "['BFT'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnHome: BezelBtnF1 {
            tooltip = "Home: Pulpit tabletu cTab (Desktop)";
            x = HRU_PX_X(897);
            y = HRU_PX_Y(1534);
            w = HRU_PX_W(61);
            h = HRU_PX_H(49);
            onButtonClick = "['DESKTOP'] call HRU_ctab_fnc_returnToCtab;";
        };

        class BezelBtnPower: BezelBtnF1 {
            tooltip = "Power: Zamknij tablet";
            x = HRU_PX_X(1034);
            y = HRU_PX_Y(1545);
            w = HRU_PX_W(52);
            h = HRU_PX_H(52);
            onButtonClick = "closeDialog 0;";
        };
    };
};
