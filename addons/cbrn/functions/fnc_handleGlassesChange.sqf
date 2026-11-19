#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Handle glass change of the player unit.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: New glasses classname <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "G_AirPurifyingRespirator_01_base_F"] call ACM_CBRN_fnc_handleGlassesChange;
 *
 * Public: No
 */

params ["_unit", "_glasses"];

// Try to start the breathing sound
[_unit, _glasses] call FUNC(breathingStart);

// Update the duty factor
[_unit, _glasses] call FUNC(updateDutyFactor);

// Set the TFAR flag for modified voices
private _isWearingGasmask = _glasses in (GVAR(PPE_List) get "gasmask");
_unit setVariable ["TFAR_wearingGasmask", _isWearingGasmask, true];
