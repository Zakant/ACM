#include "..\script_component.hpp"
/*
* Author: Zakant
*
* Start the breathing sound for gasMasks
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* NONE
*
* Example:
* [player] call acm_cbrn_fnc_breathingStart;
*
* Public: No
*
*/
params ["_unit"];

if (isNull _unit) exitWith {};

// Increment generation to invalidate any previous breathing loop.
private _generation = (_unit getVariable [QGVAR(breathingGeneration), 0]) + 1;
_unit setVariable [QGVAR(breathingGeneration), _generation];

// Only start breathing if wearing a gas mask.
if !([_unit] call FUNC(isWearingGasMask)) exitWith {};

// Start breathing loop.
[
    LINKFUNC(breathingPlay),
    [_unit, _generation],
    0
] call CBA_fnc_waitAndExecute;
