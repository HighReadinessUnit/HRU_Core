// Okno Podsumowania Statystyk UNISTATS (Schema v3) + Adminowy Podglad Graczy z Wyszukiwarka (IDD 84800)

class HRU_EndexDialog {
    idd = 84800;
    movingEnable = 1;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HRU_EndexDisplay', _this select 0]; call HRU_stats_fnc_renderEndexDialog; if (!isNil 'HRU_ctab_fnc_isAdminUser' && {call HRU_ctab_fnc_isAdminUser}) then { [player] remoteExecCall ['HRU_stats_fnc_serverSendAllStatsToAdmin', 2]; };";
    onUnload = "uiNamespace setVariable ['HRU_EndexDisplay', displayNull]; missionNamespace setVariable ['HRU_Stats_AdminLiveMode', false];";

    class controlsBackground {
        class MainBg: HRU_RscPanel {
            idc = -1;
            x = "0.20 * safezoneW + safezoneX";
            y = "0.09 * safezoneH + safezoneY";
            w = "0.60 * safezoneW";
            h = "0.82 * safezoneH";
            colorBackground[] = {0.05, 0.05, 0.06, 0.96};
        };
        class GoldTopBar: RscText {
            idc = -1;
            x = "0.20 * safezoneW + safezoneX";
            y = "0.09 * safezoneH + safezoneY";
            w = "0.60 * safezoneW";
            h = "0.004 * safezoneH";
            colorBackground[] = {0.714, 0.600, 0.443, 1.0};
        };
    };

    class controls {
        class LogoPic: RscPictureKeepAspect {
            idc = -1;
            text = "\hru_main\data\logo_hru_ca.paa";
            x = "0.212 * safezoneW + safezoneX";
            y = "0.104 * safezoneH + safezoneY";
            w = "0.048 * safezoneW";
            h = "0.072 * safezoneH";
        };

        class HeaderText: HRU_RscStructured {
            idc = 84801;
            x = "0.266 * safezoneW + safezoneX";
            y = "0.108 * safezoneH + safezoneY";
            w = "0.520 * safezoneW";
            h = "0.066 * safezoneH";
        };

        // --- Pasek Admina: Wyszukiwarka graczy + Przelaczanie < Poprzedni | Lista | Nastepny > | Odswiez ---
        class AdminSearchEdit: RscEdit {
            idc = 84810;
            text = "";
            tooltip = "Wpisz nick, drużynę lub rolę, aby przefiltrować graczy";
            colorBackground[] = {0.09, 0.09, 0.10, 0.96};
            colorText[] = {0.95, 0.93, 0.89, 1.0};
            x = "0.214 * safezoneW + safezoneX";
            y = "0.184 * safezoneH + safezoneY";
            w = "0.145 * safezoneW";
            h = "0.032 * safezoneH";
            onKeyUp = "call HRU_stats_fnc_filterAdminStats;";
        };

        class AdminBtnPrev: HRU_RscButtonDark {
            idc = 84811;
            text = "<";
            tooltip = "Poprzedni gracz";
            x = "0.364 * safezoneW + safezoneX";
            y = "0.184 * safezoneH + safezoneY";
            w = "0.026 * safezoneW";
            h = "0.032 * safezoneH";
            onButtonClick = "private _c = (findDisplay 84800) displayCtrl 84812; if (!isNull _c && {lbSize _c > 0}) then { private _i = ((lbCurSel _c) - 1) max 0; _c lbSetCurSel _i; };";
        };

        class AdminPlayerCombo: RscCombo {
            idc = 84812;
            colorBackground[] = {0.09, 0.09, 0.10, 0.96};
            colorSelectBackground[] = {0.32, 0.26, 0.17, 0.95};
            x = "0.394 * safezoneW + safezoneX";
            y = "0.184 * safezoneH + safezoneY";
            w = "0.282 * safezoneW";
            h = "0.032 * safezoneH";
            onLBSelChanged = "call HRU_stats_fnc_renderEndexDialog;";
        };

        class AdminBtnNext: HRU_RscButtonDark {
            idc = 84813;
            text = ">";
            tooltip = "Następny gracz";
            x = "0.680 * safezoneW + safezoneX";
            y = "0.184 * safezoneH + safezoneY";
            w = "0.026 * safezoneW";
            h = "0.032 * safezoneH";
            onButtonClick = "private _c = (findDisplay 84800) displayCtrl 84812; if (!isNull _c && {lbSize _c > 0}) then { private _i = ((lbCurSel _c) + 1) min ((lbSize _c) - 1); _c lbSetCurSel _i; };";
        };

        class AdminBtnRefresh: HRU_RscButtonTeal {
            idc = 84814;
            text = "Odśwież";
            tooltip = "Pobierz świeże statystyki wszystkich graczy z serwera";
            x = "0.712 * safezoneW + safezoneX";
            y = "0.184 * safezoneH + safezoneY";
            w = "0.074 * safezoneW";
            h = "0.032 * safezoneH";
            onButtonClick = "playSound 'Click'; [player] remoteExecCall ['HRU_stats_fnc_serverSendAllStatsToAdmin', 2];";
        };

        // --- Przewijany dwukolumnowy kontener pelnych statystyk Schema v3 ---
        class StatsScrollGroup: RscControlsGroup {
            idc = 84820;
            x = "0.212 * safezoneW + safezoneX";
            y = "0.226 * safezoneH + safezoneY";
            w = "0.576 * safezoneW";
            h = "0.614 * safezoneH";

            class Controls {
                class ColLeft: HRU_RscStructured {
                    idc = 84802;
                    x = "0.002 * safezoneW";
                    y = "0.004 * safezoneH";
                    w = "0.278 * safezoneW";
                    h = "0.600 * safezoneH";
                    colorBackground[] = {0.035, 0.04, 0.045, 0.90};
                };
                class ColRight: HRU_RscStructured {
                    idc = 84803;
                    x = "0.286 * safezoneW";
                    y = "0.004 * safezoneH";
                    w = "0.278 * safezoneW";
                    h = "0.600 * safezoneH";
                    colorBackground[] = {0.035, 0.04, 0.045, 0.90};
                };
            };
        };

        class FooterNote: HRU_RscStructured {
            idc = 84804;
            x = "0.212 * safezoneW + safezoneX";
            y = "0.846 * safezoneH + safezoneY";
            w = "0.390 * safezoneW";
            h = "0.042 * safezoneH";
        };

        class BtnClose: HRU_RscButtonTeal {
            idc = -1;
            text = "Zamknij podsumowanie";
            x = "0.616 * safezoneW + safezoneX";
            y = "0.850 * safezoneH + safezoneY";
            w = "0.170 * safezoneW";
            h = "0.042 * safezoneH";
            onButtonClick = "closeDialog 0;";
        };
    };
};
