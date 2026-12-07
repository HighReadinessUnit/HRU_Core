// Interfejs Garażu / Spawnera Pojazdów i Dronów (IDD 84600) oparty na fotorealistycznej ramce 2048x2048 cTab + wyszukiwarka na zywo!

#define HRU_GAR_GRID_H  (safezoneH * 1.15)
#define HRU_GAR_GRID_W  (HRU_GAR_GRID_H * 3 / 4)
#define HRU_GAR_GRID_X  (safezoneX + (safezoneW - HRU_GAR_GRID_W) / 2 + (HRU_GAR_GRID_W * 96.5 / 2048))
#define HRU_GAR_GRID_Y  (safezoneY + (safezoneH - HRU_GAR_GRID_H) / 2)

#define HRU_GPX_X(P)    QUOTE(((P) / 2048) * HRU_GAR_GRID_W + HRU_GAR_GRID_X)
#define HRU_GPX_Y(P)    QUOTE(((P) / 2048) * HRU_GAR_GRID_H + HRU_GAR_GRID_Y)
#define HRU_GPX_W(P)    QUOTE(((P) / 2048) * HRU_GAR_GRID_W)
#define HRU_GPX_H(P)    QUOTE(((P) / 2048) * HRU_GAR_GRID_H)

class HRU_SpawnerDialog {
    idd = 84600;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HRU_SpawnerDisplay', _this select 0]; [] spawn HRU_spawner_fnc_populateDialog;";
    onUnload = "uiNamespace setVariable ['HRU_SpawnerDisplay', displayNull];";

    class controlsBackground {
        // Ciemne tlo ekranu matrycy wewnatrz fotorealistycznego tabletu 2048x2048
        class ScreenBlackBg: RscText {
            idc = -1;
            x = HRU_GPX_X(257);
            y = HRU_GPX_Y(491);
            w = HRU_GPX_W(1341);
            h = HRU_GPX_H(993);
            colorBackground[] = {0.03, 0.04, 0.05, 0.98};
        };
    };

    class controls {
        // Gorny pasek terminala logistycznego z herbem HRU
        class HeaderBg: RscText {
            idc = -1;
            x = HRU_GPX_X(257);
            y = HRU_GPX_Y(491);
            w = HRU_GPX_W(1341);
            h = HRU_GPX_H(58);
            colorBackground[] = {0.05, 0.08, 0.10, 0.98};
        };
        class HeaderLogo: RscPictureKeepAspect {
            idc = -1;
            text = "\hru_main\data\logo_hru_ca.paa";
            x = HRU_GPX_X(270);
            y = HRU_GPX_Y(496);
            w = HRU_GPX_W(48);
            h = HRU_GPX_H(48);
        };
        class HeaderTitle: HRU_RscStructured {
            idc = -1;
            text = "<t size='0.95' font='PuristaSemiBold' color='#b69971'>HRU LOGISTYKA // TERMINAL GARAŻOWY POJAZDÓW I DRONÓW</t>";
            x = HRU_GPX_X(328);
            y = HRU_GPX_Y(503);
            w = HRU_GPX_W(1200);
            h = HRU_GPX_H(40);
        };

        // Wybor kategorii pojazdow
        class CategoryCombo: RscCombo {
            idc = 84601;
            x = HRU_GPX_X(285);
            y = HRU_GPX_Y(568);
            w = HRU_GPX_W(640);
            h = HRU_GPX_H(56);
            colorBackground[] = {0.06, 0.08, 0.10, 0.98};
            colorText[] = {0.92, 0.56, 0.26, 1.0};
            colorSelect[] = {1.0, 1.0, 1.0, 1.0};
            colorSelectBackground[] = {0.12, 0.42, 0.48, 0.95};
            onLBSelChanged = "_this call HRU_spawner_fnc_onCategoryChanged;";
        };

        // Wyszukiwarka pojazdow na zywo (filtruje po nazwie oraz klasie podczas pisania!)
        class SearchLabel: HRU_RscStructured {
            idc = -1;
            text = "<t size='0.78' color='#90A4AE'>Szukaj:</t>";
            x = HRU_GPX_X(285);
            y = HRU_GPX_Y(640);
            w = HRU_GPX_W(110);
            h = HRU_GPX_H(46);
        };
        class SearchEdit: RscEdit {
            idc = 84609;
            text = "";
            tooltip = "Wpisz fragment nazwy pojazdu lub klasy (np. M1151, UH-60, Mavic, Hunter, Tank)...";
            x = HRU_GPX_X(398);
            y = HRU_GPX_Y(636);
            w = HRU_GPX_W(527);
            h = HRU_GPX_H(48);
            colorBackground[] = {0.06, 0.09, 0.11, 0.98};
            colorText[] = {1, 1, 1, 1};
            onKeyUp = "call HRU_spawner_fnc_filterVehicles;";
        };

        // Lista pojazdow z ikonami
        class VehicleList: RscListBox {
            idc = 84602;
            x = HRU_GPX_X(285);
            y = HRU_GPX_Y(698);
            w = HRU_GPX_W(640);
            h = HRU_GPX_H(755);
            rowHeight = HRU_GPX_H(52);
            colorBackground[] = {0.04, 0.05, 0.06, 0.94};
            colorText[] = {0.90, 0.92, 0.94, 1.0};
            colorSelect[] = {0.04, 0.05, 0.06, 1.0};
            colorSelect2[] = {0.04, 0.05, 0.06, 1.0};
            colorSelectBackground[] = {0.94, 0.95, 0.96, 0.98};
            colorSelectBackground2[] = {0.94, 0.95, 0.96, 0.98};
            colorPicture[] = {0.95, 0.95, 0.95, 1.0};
            colorPictureSelected[] = {0.08, 0.09, 0.10, 1.0};
            onLBSelChanged = "_this call HRU_spawner_fnc_onVehicleSelected;";
        };

        // Prawa kolumna podgladu: gorna sylwetka + opis + editorPreview + przyciski
        class TopIconPreview: RscPictureKeepAspect {
            idc = 84603;
            text = "";
            x = HRU_GPX_X(1110);
            y = HRU_GPX_Y(568);
            w = HRU_GPX_W(280);
            h = HRU_GPX_H(110);
        };

        class VehicleTitleText: HRU_RscStructured {
            idc = 84604;
            x = HRU_GPX_X(955);
            y = HRU_GPX_Y(688);
            w = HRU_GPX_W(615);
            h = HRU_GPX_H(110);
        };

        class PreviewBg: RscText {
            idc = -1;
            x = HRU_GPX_X(955);
            y = HRU_GPX_Y(805);
            w = HRU_GPX_W(615);
            h = HRU_GPX_H(420);
            colorBackground[] = {0.46, 0.50, 0.50, 0.85};
        };

        class PreviewPic: RscPictureKeepAspect {
            idc = 84605;
            text = "";
            x = HRU_GPX_X(962);
            y = HRU_GPX_Y(812);
            w = HRU_GPX_W(601);
            h = HRU_GPX_H(406);
        };

        class BtnClearPad: HRU_RscButtonDark {
            idc = 84607;
            text = "Oczysc plyte";
            x = HRU_GPX_X(955);
            y = HRU_GPX_Y(1255);
            w = HRU_GPX_W(295);
            h = HRU_GPX_H(74);
            onButtonClick = "call HRU_spawner_fnc_clearPad;";
        };

        class BtnSpawn: HRU_RscButtonTeal {
            idc = 84606;
            text = "Spawnuj pojazd";
            x = HRU_GPX_X(1275);
            y = HRU_GPX_Y(1255);
            w = HRU_GPX_W(295);
            h = HRU_GPX_H(74);
            onButtonClick = "call HRU_spawner_fnc_spawnSelected;";
        };

        class BtnClose: HRU_RscButtonDark {
            idc = 84608;
            text = "Zamknij terminal";
            x = HRU_GPX_X(1275);
            y = HRU_GPX_Y(1355);
            w = HRU_GPX_W(295);
            h = HRU_GPX_H(74);
            onButtonClick = "closeDialog 0;";
        };

        // Fotorealistyczna obudowa tabletu 2048x2048 cTab na wierzchu
        class RuggedBezelFrame: RscPicture {
            idc = -1;
            text = "\hru_spawner\data\ctab_tablet_2048_ca.paa";
            x = QUOTE(HRU_GAR_GRID_X);
            y = QUOTE(HRU_GAR_GRID_Y);
            w = QUOTE(HRU_GAR_GRID_W);
            h = QUOTE(HRU_GAR_GRID_H);
            colorText[] = {1, 1, 1, 1};
        };

        // Fizyczny przycisk Power zamykajacy terminal
        class BezelPowerBtn: HRU_RscButtonDark {
            idc = -1;
            text = "";
            tooltip = "Zamknij terminal garażowy";
            colorBackground[] = {0,0,0,0};
            colorBackgroundActive[] = {1,1,1,0.14};
            colorFocused[] = {0,0,0,0};
            x = HRU_GPX_X(1034);
            y = HRU_GPX_Y(1545);
            w = HRU_GPX_W(52);
            h = HRU_GPX_H(52);
            onButtonClick = "closeDialog 0;";
        };
    };
};
