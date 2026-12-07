/*
    HRU_qol_fnc_jipTeleportToLeader
    Bezpiecznie rozmieszcza gracza przy jego Dowodcy Druzyny po potwierdzeniu w oknie dialogowym.
*/

if (isNull player || {!alive player}) exitWith {};

private _ldr = leader (group player);
if (isNull _ldr || {!alive _ldr}) exitWith {
    hint "Twój Dowódca Drużyny jest obecnie niezdolny do walki — poczekaj na jego powrót.";
};
if (_ldr == player) exitWith {
    hint "Sam jesteś Dowódcą swojej sekcji.";
};
if ((player distance _ldr) < 25) exitWith {
    hint "Znajdujesz się już w pobliżu swojego Dowódcy.";
};

private _confirmed = [
    format ["Czy na pewno chcesz rozmieścić się przy dowódcy swojej drużyny (%1)?", name _ldr],
    "HRU — Rozmieszczenie przy dowódcy",
    "Rozmieść",
    "Anuluj"
] call BIS_fnc_guiMessage;

if (!_confirmed) exitWith {};

_ldr = leader (group player);
if (isNull _ldr || {!alive _ldr}) exitWith {};

private _ldrVeh = vehicle _ldr;
if (_ldrVeh != _ldr) exitWith {
    if ((_ldrVeh emptyPositions "cargo") == 0 && {(_ldrVeh emptyPositions "gunner") == 0} && {(_ldrVeh emptyPositions "commander") == 0}) exitWith {
        hint "Pojazd Twojego Dowódcy nie ma obecnie wolnych miejsc — poczekaj aż drużyna opuści pojazd.";
    };
    cutText ["", "BLACK OUT", 0.3];
    sleep 0.35;
    player moveInAny _ldrVeh;
    sleep 0.25;
    cutText ["", "BLACK IN", 0.5];
    systemChat format ["[HRU] Rozmieszczono w pojeździe dowódcy (%1).", name _ldr];
};

if (((getPosATL _ldr) select 2) > 12) exitWith {
    hint "Dowódca znajduje się w powietrzu — poczekaj aż wyląduje.";
};

cutText ["", "BLACK OUT", 0.3];
sleep 0.35;
private _dest = _ldr getPos [2.5, (getDir _ldr) + 180];
player setPosATL [_dest select 0, _dest select 1, 0];
player setDir (getDir _ldr);
sleep 0.25;
cutText ["", "BLACK IN", 0.5];
systemChat format ["[HRU] Rozmieszczono przy dowódcy sekcji (%1).", name _ldr];
