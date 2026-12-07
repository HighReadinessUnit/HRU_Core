/*
    HRU_staging_fnc_onStagingClosed
    Wywolywane automatycznie przy zamknieciu okna HRU_StagingDialog (np. klawiszem ESC).
    Jesli gracz przechodzi na chwile do ACE Arsenal, zatrzymujemy scene w pamieci lub ja odtwarzamy po powrocie.
*/

if (missionNamespace getVariable ["HRU_Staging_ReopeningArsenal", false]) exitWith {
    call HRU_staging_fnc_cleanupScene;
};

call HRU_staging_fnc_cleanupScene;
