#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Incrementally reduce the pain of a patient.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_reducePain;
 *
 * Public: No
 */

params ["_patient"];

#define CHANGE_PER_TICK (0.5/10.0)

#ifdef DEBUG_MODE_FULL
	systemChat "Reducing pain"; 
#endif

private _currentPain = GET_PAIN(_patient);

// Remove 0.25 pain over 10 seconds
private _newPain = (_currentPain - CHANGE_PER_TICK) max 0;

// Update the units true pain
_patient setVariable [VAR_PAIN, _newPain, true];

// Continue if the pain before the step was at or below 0.1
_currentPain > 0.1
