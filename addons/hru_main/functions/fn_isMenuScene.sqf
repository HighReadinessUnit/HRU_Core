/*
    HRU_main_fnc_isMenuScene
    Zwraca true, gdy skrypt dziala w tle Menu Glownego (scena intro / world scene), a nie w prawdziwej misji.
    Zapobiega wyswietlaniu karty SafeStart, Stagingu itp. w Menu Glownym i w oknie wyboru mapy edytora.
*/

if (!hasInterface) exitWith { false };
if (is3DEN || {is3DENPreview} || {isMultiplayer}) exitWith { false };

!isNull (uiNamespace getVariable ["RscDisplayMain", displayNull]) && {isNull (findDisplay 46)}
