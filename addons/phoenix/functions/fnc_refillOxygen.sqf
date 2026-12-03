#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Incrementally increase oxygen saturation of a patient.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_refillOxygen;
 *
 * Public: No
 */

params ["_patient"];

#define CHANGE_PER_TICK 1

#ifdef DEBUG_MODE_FULL
	systemChat "Refill oxygen"; 
#endif

private _targetOxygenSaturation = _patient getVariable [QEGVAR(core,TargetVitals_OxygenSaturation), 99.9];
private _currentOxygenSaturation = GET_OXYGEN(_patient);

// Refill one percent per second/tick
private _newOxygenSaturation = (_currentOxygenSaturation + CHANGE_PER_TICK) min _targetOxygenSaturation;
_patient setVariable [VAR_SPO2, _newOxygenSaturation, true];

// If we are within 2.5 percent points of the target we continue
(_targetOxygenSaturation - _currentOxygenSaturation) > 2.5
