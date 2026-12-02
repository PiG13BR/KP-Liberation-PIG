/*
    File: fn_doRecycle.sqf
    Author: KP Liberation Dev Team - https://github.com/KillahPotatoes
    Date: 22/11/2025
    Last Update: 02/12/2026
    License: MIT License - http://www.opensource.org/licenses/MIT

    Description:
        Recycle object

    Parameter(s):
        _vehToRecycle - vehicle to recycle [OBJECT]

    Returns:
        -
*/
params ["_vehToRecycle"];

private _gains = localNamespace getVariable ["KPLIB_recycleGain", []];
if (_gains isEqualTo []) exitWith {};

private _fob = [] call KPLIB_fnc_getNearestFob;
_fobData = [_fob] call KPLIB_fnc_getBaseResources;
(_fobData) params ["", "_fobSupplies", "_fobAmmo", "_fobFuel", "_hasAir", "_hasRecycling", "_hasMedical"];

_gains params ["_vehToRecycle", "_price_s", "_price_a", "_price_f"];

if (!(isnull _vehToRecycle) && {alive _vehToRecycle}) then {
    if (!(_hasRecycling) && ((_price_s + _price_a + _price_f) > 0)) exitWith {
        [localize "STR_NORECBUILDING_ERROR", true, 2] call KPLIB_fnc_hint;
    };

    // If build position is in an airport area, take resources from the nearest FOB only
    private _fobPos = [] call KPLIB_fnc_getNearestFob;
    private _inAirport = (KPLIB_sectors_airport findIf {_fobPos inArea _x});
    
    // Get storage areas
    private _storageAreas = if (_inAirport >= 0) then {
        private _airportArea = KPLIB_sectors_airport # _inAirport;
        (vehicles inAreaArray _airportArea) select {_x getVariable ["KPLIB_fobStorage", false] && {((getPosATL _x) # 2) < 1}};
    } else {
        (_fobPos nearobjects (KPLIB_range_fob * 1.2)) select {_x getVariable ["KPLIB_fobStorage", false] && {((getPosATL _x) # 2) < 1}};
    };

    private _sum = (_price_s + _price_a + _price_f);

    private _storages = [];
    {
        if ([_x] call KPLIB_fnc_isStorageFull) then {continue}; // Skip iteration

        private _storageLimit = [_x] call KPLIB_fnc_getStorageLimit;
        if (_sum >= _storageLimit) then {continue}; // Skip iteration

        // Pushback storage with space
        _storages pushBack _x;
    } forEach _storageAreas;

    if (_storages isEqualTo [] && (_sum > 0)) then {
        [localize "STR_CANCEL_ERROR", true, 2] call KPLIB_fnc_hint;
    } else {
        ["KPLIB_recycleResources", [_vehToRecycle, _price_s, _price_a, _price_f, _storages]] call CBA_fnc_serverEvent;
    };
};
