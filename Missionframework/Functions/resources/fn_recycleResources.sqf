/*
    File: fn_recycleResources.sqf
    Author: KP Liberation Dev Team - https://github.com/KillahPotatoes, PiG13BR (https://github.com/PiG13BR)
    Date: 10/09/2025
    Last update: 02/12/2026

    Description:
        Return resources to storage areas when an asset is recycled

    Parameter(s):
        _objectRecycled - Object recycled [OBJECT]
        _priceSupplies - Supplies value to return [NUMBER]
        _priceAmmo - Ammo value to return [NUMBER]
        _priceFuel - Fuel value to return [NUMBER]
        _storageAreas - Fob storages [ARRAY]
    
    Returns:
        -
*/
if (!isServer) exitWith {};

params ["_objectRecycled", "_priceSupplies", "_priceAmmo", "_priceFuel", "_storageAreas"];

if (isNull _objectRecycled) exitWith {};
if (!(alive _objectRecycled)) exitWith {};

[_priceSupplies, _priceAmmo, _priceFuel, _storageAreas] call KPLIB_fnc_restoreResources;

deleteVehicle _objectRecycled;

stats_vehicles_recycled = stats_vehicles_recycled + 1;