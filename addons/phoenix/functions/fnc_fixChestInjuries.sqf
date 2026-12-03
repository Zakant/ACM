#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Fix all chest injuries of a patient.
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

#define TICKS_BEFORE_ATTEMPT 5

#ifdef DEBUG_MODE_FULL
	systemChat "Fixing chest injuries"; 
#endif

private _hasPneumothorax = (_patient getVariable [QEGVAR(breathing,Pneumothorax_State), 0] isNotEqualTo 0);
private _hasTensionPneumothorax = (_patient getVariable [QEGVAR(breathing,TensionPneumothorax_State), false]);
private _hasHemothorax = (_patient getVariable [QEGVAR(breathing,Hemothorax_State), 0] isNotEqualTo 0);

private _ticks = _patient getVariable [QGVAR(chestInjuryCounter), 0];
if ((_hasPneumothorax || _hasTensionPneumothorax || _hasHemothorax) && (_ticks < TICKS_BEFORE_ATTEMPT)) exitWith {
	_patient setVariable [QGVAR(chestInjuryCounter), _ticks+1];
	true
};

// Pneumothorax
if _hasPneumothorax exitWith {
	_patient setVariable [QEGVAR(breathing,Pneumothorax_State), 0, true];
	_patient setVariable [QGVAR(chestInjuryCounter), 0];
	true
};

// Tension pneumothorax
if _hasTensionPneumothorax exitWith {
	_patient setVariable [QEGVAR(breathing,TensionPneumothorax_State), false, true];
	_patient setVariable [QGVAR(chestInjuryCounter), 0];
	true
};

// Hemothorax
if _hasHemothorax exitWith {
	_patient setVariable [QEGVAR(breathing,Hemothorax_State), 0, true];
	_patient setVariable [QGVAR(chestInjuryCounter), 0];
	true
};

// If we reach this state, no chest injuries are present and we reset the counter - the next run will still land here
_patient setVariable [QGVAR(chestInjuryCounter), 0];

// Drain 50 ml per tick - max total time 30s
private _currentFluid = _patient getVariable [QEGVAR(breathing,Hemothorax_Fluid), 0];
private _newFluid = (_currentFluid - 0.05 * PHOENIX_TICK_INTERVAL) max 0;
_patient setVariable [QEGVAR(breathing,Hemothorax_Fluid), _newFluid, true];

// Wait for a full drain
_currentFluid > 0
