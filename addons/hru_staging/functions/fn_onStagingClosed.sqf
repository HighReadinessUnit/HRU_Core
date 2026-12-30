/*
    HRU_staging_fnc_onStagingClosed
    Wywolywane automatycznie przy zamknieciu okna HRU_StagingDialog (np. klawiszem ESC).
    Jesli gracz przechodzi na chwile do ACE Arsenal, zatrzymujemy scene w pamieci lub ja odtwarzamy po powrocie.
*/

if (missionNamespace getVariable ["HRU_Staging_ReopeningArsenal", false]) exitWith {
    call HRU_staging_fnc_cleanupScene;
};

// Jesli SafeStart juz nie trwa, zamkniecie okna klawiszem ESC zamyka jednorazowe okno wejscia JIP (blokuje otwarcie Arsenalu w trakcie misji)
if !(missionNamespace getVariable ["HRU_SafeStart_Active", false]) then {
    player setVariable ["HRU_Staging_Deployed", true, true];
};

call HRU_staging_fnc_cleanupScene;
