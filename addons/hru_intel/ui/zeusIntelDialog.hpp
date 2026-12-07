// Okno szybkiego wysylania wywiadu / komunikatu Dispatch dla Zeusa (IDD 84250)

class HRU_ZeusIntelDialog {
    idd = 84250;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class MainBg: HRU_RscPanel {
            idc = -1;
            x = "0.33 * safezoneW + safezoneX";
            y = "0.28 * safezoneH + safezoneY";
            w = "0.34 * safezoneW";
            h = "0.40 * safezoneH";
            colorBackground[] = HRU_COL_BG_DARK;
        };
        class TopAccent: HRU_RscAccentLine {
            idc = -1;
            x = "0.33 * safezoneW + safezoneX";
            y = "0.28 * safezoneH + safezoneY";
            w = "0.34 * safezoneW";
            h = "0.003 * safezoneH";
        };
    };

    class controls {
        class TitleHdr: HRU_RscLabel {
            idc = -1;
            text = "ZEUS // WYSLIJ NOWY DOKUMENT INTEL / DISPATCH";
            font = "PuristaSemiBold";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.295 * safezoneH + safezoneY";
            w = "0.31 * safezoneW";
            h = "0.03 * safezoneH";
        };

        class LblTitle: HRU_RscLabelMuted {
            idc = -1;
            text = "Naglowek celu / meldunku:";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.335 * safezoneH + safezoneY";
            w = "0.31 * safezoneW";
            h = "0.022 * safezoneH";
        };
        class EditTitle: RscEdit {
            idc = 84251;
            text = "Wykryta aktywnosc wroga";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.360 * safezoneH + safezoneY";
            w = "0.31 * safezoneW";
            h = "0.032 * safezoneH";
            colorBackground[] = {0.04, 0.05, 0.06, 0.95};
            colorText[] = {1, 1, 1, 1};
        };

        class LblDesc: HRU_RscLabelMuted {
            idc = -1;
            text = "Tresc wywiadowcza (trafi do Objectives / Intel oraz Dispatch journal):";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.405 * safezoneH + safezoneY";
            w = "0.31 * safezoneW";
            h = "0.022 * safezoneH";
        };
        class EditDesc: RscEdit {
            idc = 84252;
            style = 16;
            text = "Zwiad potwierdzil obecnosc celu w zaznaczonym sektorze.";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.430 * safezoneH + safezoneY";
            w = "0.31 * safezoneW";
            h = "0.115 * safezoneH";
            colorBackground[] = {0.04, 0.05, 0.06, 0.95};
            colorText[] = {1, 1, 1, 1};
        };

        class ComboMarker: RscCombo {
            idc = 84253;
            x = "0.345 * safezoneW + safezoneX";
            y = "0.560 * safezoneH + safezoneY";
            w = "0.31 * safezoneW";
            h = "0.030 * safezoneH";
        };

        class BtnSend: HRU_RscButtonTeal {
            idc = 84254;
            text = "Wyslij do graczy";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.612 * safezoneH + safezoneY";
            w = "0.15 * safezoneW";
            h = "0.042 * safezoneH";
            onButtonClick = "call HRU_intel_fnc_submitZeusIntel;";
        };

        class BtnCancel: HRU_RscButtonDark {
            idc = -1;
            text = "Anuluj";
            x = "0.505 * safezoneW + safezoneX";
            y = "0.612 * safezoneH + safezoneY";
            w = "0.15 * safezoneW";
            h = "0.042 * safezoneH";
            onButtonClick = "closeDialog 0;";
        };
    };
};
