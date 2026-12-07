// Pelnoekranowy podglad Ekranu Taktycznego / Drona LIVE (PiP) oraz zdjec z Briefingu (IDD 84250)

class HRU_ScreenViewerDialog {
    idd = 84250;
    movingEnable = 1;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HRU_ScreenViewerDisp', _this select 0];";
    onUnload = "uiNamespace setVariable ['HRU_ScreenViewerDisp', displayNull];";

    class controlsBackground {
        class Bg: HRU_RscPanel {
            idc = -1;
            x = "0.14 * safezoneW + safezoneX";
            y = "0.08 * safezoneH + safezoneY";
            w = "0.72 * safezoneW";
            h = "0.84 * safezoneH";
            colorBackground[] = {0.04, 0.04, 0.05, 0.96};
        };
        class TopBar: HRU_RscAccentLine {
            idc = -1;
            x = "0.14 * safezoneW + safezoneX";
            y = "0.08 * safezoneH + safezoneY";
            w = "0.72 * safezoneW";
            h = "0.004 * safezoneH";
        };
    };

    class controls {
        class TitleTxt: HRU_RscStructured {
            idc = 84251;
            x = "0.152 * safezoneW + safezoneX";
            y = "0.092 * safezoneH + safezoneY";
            w = "0.520 * safezoneW";
            h = "0.040 * safezoneH";
            text = "";
        };

        class FeedPicture: RscPictureKeepAspect {
            idc = 84252;
            text = "";
            x = "0.155 * safezoneW + safezoneX";
            y = "0.140 * safezoneH + safezoneY";
            w = "0.690 * safezoneW";
            h = "0.710 * safezoneH";
        };

        class BtnVision: HRU_RscButtonDark {
            idc = 84253;
            text = "Tryb wizji (Dzień / NVG / TI)";
            x = "0.155 * safezoneW + safezoneX";
            y = "0.862 * safezoneH + safezoneY";
            w = "0.180 * safezoneW";
            h = "0.042 * safezoneH";
            onButtonClick = "private _fn = missionNamespace getVariable ['HRU_Screen_CycleVisionFn', {}]; call _fn;";
        };

        class BtnNextImg: HRU_RscButtonDark {
            idc = 84254;
            text = "Następny slajd >";
            x = "0.345 * safezoneW + safezoneX";
            y = "0.862 * safezoneH + safezoneY";
            w = "0.140 * safezoneW";
            h = "0.042 * safezoneH";
            onButtonClick = "private _fn = missionNamespace getVariable ['HRU_Screen_NextSlideFn', {}]; call _fn;";
        };

        class BtnClose: HRU_RscButtonTeal {
            idc = -1;
            text = "Zamknij podgląd";
            x = "0.705 * safezoneW + safezoneX";
            y = "0.862 * safezoneH + safezoneY";
            w = "0.140 * safezoneW";
            h = "0.042 * safezoneH";
            onButtonClick = "closeDialog 0;";
        };
    };
};
