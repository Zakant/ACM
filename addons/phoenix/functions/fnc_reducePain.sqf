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
 * [player] call ACM_phoenix_fnc_reducePain;
 *
 * Public: No
 */

params ["_patient"];

private _currentPain = GET_PAIN(_patient);

// Remove 0.25 pain over 10 seconds
private _newPain = (_currentPain - 0.25/10.0 * PHOENIX_TICK_INTERVAL) max 0;

// Update the units true pain
_patient setVariable [VAR_PAIN, _newPain, true];

// Continue if the pain before the step was at or below 0.1
_currentPain > 0.1
