// Deklaracje klas bazowych z A3_UI_F oraz wspolne kontrolki stylu Clandestine Dark Teal

class RscText;
class RscStructuredText;
class RscPicture;
class RscPictureKeepAspect;
class RscButton;
class RscListBox;
class RscEdit;
class RscCombo;
class RscControlsGroup;
class RscControlsGroupNoScrollbars;
class RscMapControl;

class HRU_RscPanel: RscText {
    idc = -1;
    text = "";
    colorBackground[] = HRU_COL_BG_PANEL;
    colorText[] = {0, 0, 0, 0};
};

class HRU_RscHeaderBar: RscText {
    idc = -1;
    font = "PuristaSemiBold";
    sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9)";
    colorBackground[] = HRU_COL_BG_HEADER;
    colorText[] = HRU_COL_TEXT_MAIN;
};

class HRU_RscAccentLine: RscText {
    idc = -1;
    text = "";
    colorBackground[] = HRU_COL_ACCENT_CYAN;
};

class HRU_RscLabel: RscText {
    idc = -1;
    font = "RobotoCondensed";
    sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9)";
    colorBackground[] = {0, 0, 0, 0};
    colorText[] = HRU_COL_TEXT_MAIN;
    shadow = 0;
};

class HRU_RscLabelMuted: HRU_RscLabel {
    sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.78)";
    colorText[] = HRU_COL_TEXT_MUTED;
};

class HRU_RscStructured: RscStructuredText {
    idc = -1;
    size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.85)";
    colorBackground[] = {0, 0, 0, 0};
    class Attributes {
        font = "RobotoCondensed";
        color = "#EDEFF2";
        colorLink = "#b69971";
        align = "left";
        shadow = 0;
    };
};

class HRU_RscButtonDark: RscButton {
    idc = -1;
    font = "RobotoCondensed";
    sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9)";
    colorText[] = HRU_COL_TEXT_MAIN;
    colorDisabled[] = {0.45, 0.48, 0.50, 0.7};
    colorBackground[] = HRU_COL_BTN_DARK;
    colorBackgroundDisabled[] = {0.06, 0.07, 0.08, 0.6};
    colorBackgroundActive[] = HRU_COL_BTN_HOVER;
    colorFocused[] = HRU_COL_BTN_DARK;
    colorShadow[] = {0, 0, 0, 0};
    colorBorder[] = {0, 0, 0, 0};
    borderSize = 0;
    shadow = 0;
    offsetPressedX = 0.001;
    offsetPressedY = 0.001;
};

class HRU_RscButtonTeal: HRU_RscButtonDark {
    font = "PuristaMedium";
    colorBackground[] = HRU_COL_TEAL_BTN;
    colorBackgroundActive[] = HRU_COL_TEAL_ACTIVE;
    colorFocused[] = HRU_COL_TEAL_BTN;
};

class HRU_RscButtonAmber: HRU_RscButtonDark {
    font = "PuristaMedium";
    colorBackground[] = HRU_COL_AMBER_BTN;
    colorBackgroundActive[] = {0.62, 0.36, 0.12, 1.0};
    colorFocused[] = HRU_COL_AMBER_BTN;
};

class HRU_RscPicKeepAspect: RscPictureKeepAspect {
    idc = -1;
    colorText[] = {1, 1, 1, 0.95};
};
