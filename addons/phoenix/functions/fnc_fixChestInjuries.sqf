#include "..\script_component.hpp"
/*
 * Author: Zakant
 * XXX
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_fixChestInjuries;
 *
 * Public: No
 */

params ["_patient"];

// Pneumothorax
if !(_patient getVariable [QEGVAR(breathing,Pneumothorax_State), 0] isEqualTo 0) exitWith {
	_patient setVariable [QEGVAR(breathing,Pneumothorax_State), 0, true];
	true
};

// Tension pneumothorax
if (_patient getVariable [QEGVAR(breathing,TensionPneumothorax_State), false]) exitWith {
	_patient setVariable [QEGVAR(breathing,TensionPneumothorax_State), false, true];
	true
};

// Hemothorax
if !(_patient getVariable [QEGVAR(breathing,Hemothorax_State), 0] isEqualTo 0) exitWith {
	_patient setVariable [QEGVAR(breathing,Hemothorax_State), 0, true];
	true
};
// Drain 50 ml per tick - max total time 30s
private _currentFluid = _patient getVariable [QEGVAR(breathing,Hemothorax_Fluid), 0];
private _newFluid = (_currentFluid - 0.05 * PHOENIX_TICK_INTERVAL) max 0;
_patient setVariable [QEGVAR(breathing,Hemothorax_Fluid), _newFluid, true];

// Wait for a full drain
_currentFluid > 0
