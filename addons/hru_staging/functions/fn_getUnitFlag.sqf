/*
    HRU_staging_fnc_getUnitFlag
    Zwraca 2-3 literowy kod flagi narodowej operatora na ekranie Stagingu (w stylu Medal of Honor: Warfighter):
    1. Priorytet 1: Centralny rejestr grupy w ustawieniu serwera HRU_staging_memberFlags (np. "76561198274336815:PL,Nick:NO")
    2. Priorytet 2: Flaga wybrana osobiscie przez gracza w Addon Options (synchronizowana przez zmienna HRU_Staging_Flag)
    3. Priorytet 3: Dla botow AI / wolnych slotow w testach rotuje miedzy narodowosciami koalicji (PL, US, UK, NO, SE, DE, CA, CZ, UA, FR, AU, HRU)
*/

params [
    ["_unit", objNull, [objNull]],
    ["_slotIndex", 0, [0]]
];

private _validCodes = ["PL", "US", "UK", "DE", "NO", "SE", "CA", "CZ", "UA", "FR", "AU", "HRU"];
private _code = "";

if (!isNull _unit) then {
    private _uid  = if (isPlayer _unit) then { getPlayerUID _unit } else { "" };
    private _uName = toLower (name _unit);

    // 1. Sprawdzenie centralnej listy przypisan SteamID64 / Nickname -> Flaga
    private _rosterStr = missionNamespace getVariable ["HRU_staging_memberFlags", ""];
    if (_rosterStr != "") then {
        {
            private _pair = _x splitString ":=";
            if (count _pair >= 2) then {
                private _k = toLower ((_pair select 0) call CBA_fnc_trim);
                private _v = toUpper ((_pair select 1) call CBA_fnc_trim);
                if ((_k != "" && {(_uid != "" && {_k == toLower _uid}) || {_k == _uName}}) && {_v in _validCodes}) exitWith {
                    _code = _v;
                };
            };
        } forEach (_rosterStr splitString ",;");
    };

    // 2. Sprawdzenie flagi wybranej lokalnie przez gracza w Addon Options
    if (_code == "" && {isPlayer _unit}) then {
        private _plrFlag = toUpper (_unit getVariable ["HRU_Staging_Flag", ""]);
        if (_plrFlag in _validCodes) then {
            _code = _plrFlag;
        } else {
            _code = "PL";
        };
    };
};

// 3. Dla jednostek AI i pustych slotow na poligonie -> efektowna sciana flag koalicji jak w MoH: Warfighter
if (_code == "") then {
    _code = _validCodes select (_slotIndex mod (count _validCodes));
};

private _texPath = format ["\hru_staging\data\flags\flag_%1_ca.paa", toLower _code];
[_code, _texPath]
