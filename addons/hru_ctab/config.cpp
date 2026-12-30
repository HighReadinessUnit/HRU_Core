#include "\hru_main\script_macros.hpp"

class CfgPatches {
    class hru_ctab {
        name = "HRU Core - HRUTAB & cTab Rebranding + Admin Suite";
        author = "HRU Team";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"hru_main", "cba_keybinding"};
    };
};

class RscPicture;
class RscPictureKeepAspect;
class RscControlsGroupNoScrollbars;
class HRU_RscPanel;
class HRU_RscAccentLine;
class HRU_RscLabel;
class HRU_RscStructured;
class HRU_RscButtonDark;

class HRU_CtabAppHotspot: HRU_RscButtonDark {
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {0.714, 0.600, 0.443, 0.18};
    colorFocused[] = {0, 0, 0, 0};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
};

#include "ui\hrutabDialog.hpp"

class CfgFunctions {
    class HRU_ctab {
        tag = "HRU_ctab";
        class Ctab {
            file = "\hru_ctab\functions";
            class initPost { postInit = 1; };
            class onCtabDisplayLoad {};
            class openHruTab {};
            class returnToCtab {};
            class isAdminUser {};
            class switchTabPage {};
            class giveEquipmentItem {};
            class adminExecuteAction {};
            class serverAdminCommand {};
            class serverLogiAction {};
        };
    };
};

// Automatyczne podpiecie brandingu HRU i ikony HRU OS do oryginalnego tabletu @cTAB Advanced (gdy jest zaladowany!)
class Extended_DisplayLoad_EventHandlers {
    class cTab_Tablet_dlg {
        HRU_ctab = "_this spawn HRU_ctab_fnc_onCtabDisplayLoad;";
    };
};
